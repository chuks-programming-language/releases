const http = require("http");
http
  .createServer((req, res) => {
    let sum = 0;
    for (let i = 0; i < 10000; i++) {
      sum += (i * i) % 7;
    }
    res.end(`{"result":${sum}}`);
  })
  .listen(9090);
