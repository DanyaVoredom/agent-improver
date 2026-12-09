import re
import shutil
import subprocess
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen


UPSTREAM = "https://models.opencode.ai"
ANDROID_NETWORKS = (
    "id -u; /system/bin/su -c '/system/bin/dumpsys -t 3 connectivity'"
    " | grep -E '^Active default network:|^  NetworkAgentInfo\\{network\\{'"
)


def uses_wifi(snapshot):
    uid = re.search(r"^(\d+)$", snapshot, re.MULTILINE)
    default = re.search(r"^Active default network: (\d+)$", snapshot, re.MULTILINE)
    if not uid or not default:
        return False
    uid = int(uid[1])
    networks = {}
    vpns = []
    for line in snapshot.splitlines():
        network = re.search(
            r"NetworkAgentInfo\{network\{(\d+)\}.*?Transports: ([A-Z_|&]+)", line
        )
        if not network:
            continue
        transports = set(re.split(r"[|&]", network[2]))
        networks[network[1]] = transports
        if "VPN" not in transports:
            continue
        ranges = re.search(r"Uids: <\{([\d,\s-]+)\}>", line)
        if ranges and not any(
            int(low) <= uid <= int(high or low)
            for low, high in re.findall(r"(\d+)(?:-(\d+))?", ranges[1])
        ):
            continue
        links = re.search(r"UnderlyingNetworks: \[([\d, ]*)\]", line)
        underlying = re.findall(r"\d+", links[1]) if links else [default[1]]
        vpns.append((transports, underlying))

    def wifi_only(transports):
        return "WIFI" in transports and "CELLULAR" not in transports

    if vpns:
        return all(
            wifi_only(transports)
            and underlying
            and all(wifi_only(networks.get(network, set())) for network in underlying)
            for transports, underlying in vpns
        )
    return wifi_only(networks.get(default[1], set()))


def wifi_available():
    try:
        snapshot = subprocess.run(
            ["/usr/local/bin/termux", ANDROID_NETWORKS],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=4,
            check=True,
        )
    except (OSError, subprocess.SubprocessError):
        return False
    return uses_wifi(snapshot.stdout)


class CatalogHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            self.send_response(204)
            self.end_headers()
            return
        url = urlsplit(self.path)
        if (
            url.scheme
            or url.netloc
            or url.path not in ("/experimental/v2.0/api.json", "/api.json")
        ):
            self.send_error(404)
            return
        if not wifi_available():
            # Keep OpenCode's existing catalog, or let it use its bundled snapshot.
            if self.headers.get("If-None-Match"):
                self.send_response(304)
                self.end_headers()
            else:
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", "2")
                self.end_headers()
                self.wfile.write(b"{}")
            return

        headers = {"Accept-Encoding": "gzip"}
        for name in ("If-None-Match", "User-Agent"):
            if self.headers.get(name):
                headers[name] = self.headers[name]
        try:
            response = urlopen(
                Request(UPSTREAM + self.path, headers=headers), timeout=7
            )
        except HTTPError as error:
            response = error
        except (URLError, OSError):
            self.send_error(502)
            return
        with response:
            self.send_response(response.status)
            for name in ("Content-Type", "Content-Encoding", "Content-Length", "ETag"):
                if response.headers.get(name):
                    self.send_header(name, response.headers[name])
            self.end_headers()
            if response.status != 304:
                shutil.copyfileobj(response, self.wfile)

    def log_message(self, format, *args):
        pass


if __name__ == "__main__":
    with ThreadingHTTPServer(("127.0.0.1", 49375), CatalogHandler) as server:
        server.serve_forever()
