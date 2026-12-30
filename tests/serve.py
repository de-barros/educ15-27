# A local web server for the checks in this folder. Run it from the project root:
#   python tests/serve.py          (http://localhost:8815)
# `python -m http.server` queues only 5 connections and drops the rest, so a deck
# full of pictures reports "broken image" and missing styles that aren't real.
import sys
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer


class Handler(SimpleHTTPRequestHandler):
    protocol_version = "HTTP/1.1"  # reuse connections

    def log_message(self, *args):
        pass


class Server(ThreadingHTTPServer):
    request_queue_size = 256
    daemon_threads = True


port = int(sys.argv[1]) if len(sys.argv) > 1 else 8815
Server(("127.0.0.1", port), Handler).serve_forever()
