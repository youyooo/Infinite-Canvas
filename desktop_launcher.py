import socket
import threading
import time
import webbrowser
from http.client import HTTPConnection

import uvicorn

from main import app


APP_HOST = "127.0.0.1"
APP_PORT = 3000
APP_URL = f"http://{APP_HOST}:{APP_PORT}/"


def port_is_open(host: str, port: int) -> bool:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.settimeout(0.25)
        return sock.connect_ex((host, port)) == 0


def wait_for_server(url: str, timeout: float = 20.0) -> bool:
    deadline = time.time() + timeout
    while time.time() < deadline:
        conn = None
        try:
            conn = HTTPConnection(APP_HOST, APP_PORT, timeout=0.5)
            conn.request("GET", "/")
            response = conn.getresponse()
            response.read(1)
            if 200 <= response.status < 500:
                return True
        except Exception:
            time.sleep(0.2)
        finally:
            if conn is not None:
                conn.close()
    return False


def start_server() -> uvicorn.Server | None:
    if port_is_open(APP_HOST, APP_PORT):
        return None

    config = uvicorn.Config(app, host=APP_HOST, port=APP_PORT, log_level="warning")
    server = uvicorn.Server(config)
    thread = threading.Thread(target=server.run, daemon=True)
    thread.start()
    wait_for_server(APP_URL)
    return server


def open_desktop_window(server: uvicorn.Server | None) -> None:
    try:
        import webview
    except Exception:
        webbrowser.open(APP_URL)
        if server is not None:
            try:
                while True:
                    time.sleep(1)
            except KeyboardInterrupt:
                server.should_exit = True
        return

    webview.create_window("Infinite-Canvas", APP_URL, width=1440, height=960, min_size=(960, 640))
    try:
        webview.start()
    finally:
        if server is not None:
            server.should_exit = True


def main() -> int:
    server = start_server()
    open_desktop_window(server)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
