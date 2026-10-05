const http = require("http");
const server = http.createServer((req, res) => {
  if (req.url === "/") {
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("Hello, World!");
  } else if (req.url === "/json") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end('{"message":"Hello, World!"}');
  } else {
    res.writeHead(404);
    res.end("not found");
  }
});
server.listen(9090);
