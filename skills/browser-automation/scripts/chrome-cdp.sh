#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "usage: $0 start|status|stop [port]" >&2
	exit 2
}

ACTION=${1:-status}
PORT=${2:-${PORT:-9222}}
PROFILE=${PROFILE:-/tmp/opencode/chrome-cdp-$PORT}
PIDFILE="$PROFILE/chrome.pid"
LOG="$PROFILE/chrome.log"

find_chrome() {
	local candidate
	for candidate in "${CHROME_BIN:-}" chromium chromium-browser google-chrome google-chrome-stable; do
		[ -n "$candidate" ] || continue
		if command -v "$candidate" >/dev/null 2>&1; then
			command -v "$candidate"
			return 0
		fi
	done
	return 1
}

status() {
	if curl -fsS -m 3 "http://127.0.0.1:$PORT/json/version" 2>/dev/null; then
		[ -f "$PIDFILE" ] && echo "pid: $(cat "$PIDFILE")"
		return 0
	fi
	echo "cdp not responding on 127.0.0.1:$PORT" >&2
	return 1
}

start() {
	if status >/dev/null 2>&1; then
		status
		return 0
	fi

	local chrome
	chrome=$(find_chrome) || {
		echo "chromium binary not found" >&2
		return 1
	}

	mkdir -p "$PROFILE"
	local args=(
		--no-sandbox
		--disable-dev-shm-usage
		--disable-gpu
		--disable-background-networking
		--remote-debugging-port="$PORT"
		--user-data-dir="$PROFILE"
	)
	if [ "${HEADFUL:-0}" != "1" ]; then
		args+=(--headless=new)
	fi
	args+=(about:blank)

	setsid "$chrome" "${args[@]}" >"$LOG" 2>&1 &
	echo "$!" >"$PIDFILE"

	local i
	for i in $(seq 1 60); do
		if curl -fsS -m 2 "http://127.0.0.1:$PORT/json/version" >/dev/null 2>&1; then
			status
			return 0
		fi
		sleep 0.25
	done

	echo "chromium did not open CDP on port $PORT; log:" >&2
	tail -20 "$LOG" >&2 || true
	return 1
}

stop() {
	if [ ! -f "$PIDFILE" ]; then
		echo "no pidfile at $PIDFILE" >&2
		return 1
	fi
	local pid
	pid=$(cat "$PIDFILE")
	if kill -0 "$pid" 2>/dev/null; then
		kill -- "-$pid" 2>/dev/null || kill "$pid" 2>/dev/null || true
	fi
	rm -f "$PIDFILE"
	echo "stopped pid $pid"
}

case "$ACTION" in
start) start ;;
status) status ;;
stop) stop ;;
*) usage ;;
esac
