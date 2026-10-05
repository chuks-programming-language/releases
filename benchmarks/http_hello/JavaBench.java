import com.sun.net.httpserver.HttpServer;
import java.io.OutputStream;
import java.net.InetSocketAddress;

public class JavaBench {
    public static void main(String[] args) throws Exception {
        HttpServer server = HttpServer.create(new InetSocketAddress(9090), 0);
        byte[] hello = "Hello, World!".getBytes();
        byte[] json = "{\"message\":\"Hello, World!\"}".getBytes();
        byte[] notFound = "not found".getBytes();

        server.createContext("/", exchange -> {
            String path = exchange.getRequestURI().getPath();
            byte[] response;
            int code = 200;
            String ct = "text/plain";
            if (path.equals("/")) {
                response = hello;
            } else if (path.equals("/json")) {
                response = json;
                ct = "application/json";
            } else {
                response = notFound;
                code = 404;
            }
            exchange.getResponseHeaders().set("Content-Type", ct);
            exchange.sendResponseHeaders(code, response.length);
            try (OutputStream os = exchange.getResponseBody()) { os.write(response); }
        });
        server.setExecutor(java.util.concurrent.Executors.newFixedThreadPool(
            Runtime.getRuntime().availableProcessors()));
        server.start();
    }
}
