import shutil
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen


UPSTREAM = "https://models.opencode.ai"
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
