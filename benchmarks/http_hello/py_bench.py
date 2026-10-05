import http.server
import socketserver

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(b"Hello, World!")
        elif self.path == "/json":
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(b'{"message":"Hello, World!"}')
        else:
            self.send_response(404)
            self.end_headers()
            self.wfile.write(b"not found")
    def log_message(self, format, *args):
        pass

socketserver.TCPServer.request_queue_size = 1024  # listen backlog; the default is 5
socketserver.TCPServer.allow_reuse_address = True  # rebind over the last server's TIME_WAIT sockets
with socketserver.TCPServer(("", 9090), H) as httpd:
    httpd.serve_forever()
