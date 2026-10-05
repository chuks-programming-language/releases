import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.util.concurrent.Executors;

public class Work {
    public static void main(String[] args) throws Exception {
        HttpServer s = HttpServer.create(new InetSocketAddress(9090), 0);
        s.createContext("/", ex -> {
            int sum = 0;
            for (int i = 0; i < 10000; i++) sum += (i * i) % 7;
            byte[] r = ("{\"result\":" + sum + "}").getBytes();
            ex.sendResponseHeaders(200, r.length);
            ex.getResponseBody().write(r);
            ex.getResponseBody().close();
        });
        s.setExecutor(Executors.newFixedThreadPool(16));
        s.start();
    }
}
