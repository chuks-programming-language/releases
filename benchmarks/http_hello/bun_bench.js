const server = Bun.serve({
  port: 9090,
  fetch(req) {
    const url = new URL(req.url);
    if (url.pathname === "/") return new Response("Hello, World!");
    if (url.pathname === "/json") return Response.json({ message: "Hello, World!" });
    return new Response("not found", { status: 404 });
  },
});
