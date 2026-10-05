from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

class H(BaseHTTPRequestHandler):
    def do_GET(self):
        s = sum((i * i) % 7 for i in range(10000))
        b = ('{"result":%d}' % s).encode()
        self.send_response(200); self.end_headers(); self.wfile.write(b)
    def log_message(self, format, *args): pass

ThreadingHTTPServer.request_queue_size = 1024  # listen backlog; the default is 5
ThreadingHTTPServer(("", 9090), H).serve_forever()
