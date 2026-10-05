// OOP Benchmark
// Tests: class instantiation, inheritance, method calls, constructor chaining, polymorphism.
// The Shape base class, the kind field set through the super() call, and the
// overridden methods are the point: without them this measures neither
// inheritance nor polymorphism, and the languages are not doing the same work.

public class Oop {
    static class Shape {
        String kind;
        Shape(String kind) { this.kind = kind; }
        int area() { return 0; }
        int perimeter() { return 0; }
    }

    static class Circle extends Shape {
        int radius;
        Circle(int r) { super("circle"); this.radius = r; }
        @Override int area() { return 314 * radius * radius / 100; }
        @Override int perimeter() { return 628 * radius / 100; }
    }

    static class Rectangle extends Shape {
        int width, height;
        Rectangle(int w, int h) { super("rectangle"); this.width = w; this.height = h; }
        @Override int area() { return width * height; }
        @Override int perimeter() { return 2 * (width + height); }
    }

    public static void main(String[] args) {
        int N = 100000;
        long totalArea = 0;
        long totalPerimeter = 0;

        for (int i = 0; i < N; i++) {
            int r = 1 + i % 100;

            // Held as the base type, so the calls dispatch rather than bind statically.
            Shape s;
            if (i % 3 == 0) {
                s = new Circle(r);
            } else if (i % 3 == 1) {
                s = new Rectangle(r, r * 2);
            } else {
                s = new Rectangle(r, r);
            }
            totalArea += s.area();
            totalPerimeter += s.perimeter();
        }

        System.out.println(totalArea);
        System.out.println(totalPerimeter);
    }
}
