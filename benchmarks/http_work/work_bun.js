Bun.serve({
  port: 9090,
  fetch(req) {
    let sum = 0;
    for (let i = 0; i < 10000; i++) {
      sum += (i * i) % 7;
    }
    return new Response(`{"result":${sum}}`);
  },
});
