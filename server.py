#!/usr/bin/env python3
"""Zero-dependency static HTTP server for p4jb (PS4 Exploit Host by TANIN).

Works on iPhone (a-Shell), Android (Termux), Windows, Linux, and macOS.
"""

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import os
import socket
import sys

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))

MIME_TYPES = {
    ".html": "text/html; charset=utf-8",
    ".htm": "text/html; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".mjs": "application/javascript; charset=utf-8",
    ".json": "application/json; charset=utf-8",
    ".manifest": "text/cache-manifest; charset=utf-8",
    ".appcache": "text/cache-manifest; charset=utf-8",
    ".bin": "application/octet-stream",
    ".elf": "application/octet-stream",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".png": "image/png",
    ".gif": "image/gif",
    ".svg": "image/svg+xml",
    ".ico": "image/x-icon",
    ".txt": "text/plain; charset=utf-8",
    ".md": "text/markdown; charset=utf-8",
    ".webm": "video/webm",
    ".mp4": "video/mp4",
    ".ttf": "font/ttf",
    ".woff": "font/woff",
    ".woff2": "font/woff2",
}

CACHEABLE_MEDIA_EXTS = {
    ".webm",
    ".mp4",
    ".jpg",
    ".jpeg",
    ".png",
    ".gif",
    ".svg",
    ".ico",
    ".bin",
    ".elf",
    ".ttf",
    ".woff",
    ".woff2",
}


class PS4HostHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT_DIR, **kwargs)

    def guess_type(self, path):
        ext = os.path.splitext(path)[1].lower()
        if ext in MIME_TYPES:
            return MIME_TYPES[ext]
        return super().guess_type(path)

    def end_headers(self):
        clean_path = self.path.split("?", 1)[0].split("#", 1)[0]
        ext = os.path.splitext(clean_path)[1].lower()
        if ext in CACHEABLE_MEDIA_EXTS:
            self.send_header("Cache-Control", "public, max-age=3600")
        else:
            self.send_header("Cache-Control", "no-cache")
        super().end_headers()


def detect_lan_ip():
    # UDP connect trick sends no packets and works on local Wi-Fi/Hotspot without internet
    for target in ("192.168.1.1", "10.255.255.255", "8.8.8.8"):
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        try:
            sock.connect((target, 80))
            ip = sock.getsockname()[0]
            if ip and not ip.startswith("127."):
                return ip
        except OSError:
            pass
        finally:
            sock.close()
    try:
        ip = socket.gethostbyname(socket.gethostname())
        if ip and not ip.startswith("127."):
            return ip
    except OSError:
        pass
    return None


def main():
    explicit_port = os.environ.get("PORT")
    start_port = int(explicit_port) if explicit_port else 8080
    max_port = start_port if explicit_port else start_port + 19
    host = os.environ.get("HOST", "0.0.0.0")

    httpd = None
    bound_port = start_port
    for port in range(start_port, max_port + 1):
        try:
            httpd = ThreadingHTTPServer((host, port), PS4HostHandler)
            bound_port = port
            break
        except OSError:
            if port == max_port:
                print(f"Error: Could not bind to port {start_port}..{max_port}", file=sys.stderr)
                sys.exit(1)

    lan_ip = detect_lan_ip()
    print("", flush=True)
    print("==================================================", flush=True)
    print("  PS4 Exploit Host (TANIN) - Local Server Ready", flush=True)
    print("==================================================", flush=True)
    print(f"  Local:    http://localhost:{bound_port}/", flush=True)
    if lan_ip:
        print(f"  PS4 URL:  http://{lan_ip}:{bound_port}/", flush=True)
        print(f"  g2all:    http://{lan_ip}:{bound_port}/g2all/", flush=True)
    else:
        print(f"  Listening on http://{host}:{bound_port}/ (check your Wi-Fi IP)", flush=True)
    print("==================================================", flush=True)
    print("  Press Ctrl+C to stop.", flush=True)
    print("", flush=True)

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nServer stopped.")
    finally:
        httpd.server_close()


if __name__ == "__main__":
    main()
