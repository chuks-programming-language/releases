# OOP Benchmark
# Tests: class instantiation, inheritance, method calls, constructor chaining, polymorphism.
# The Shape base class, the kind field set through the super() call, and the
# overridden methods are the point: without them this measures neither
# inheritance nor polymorphism, and the languages are not doing the same work.

class Shape:
    def __init__(self, kind):
        self.kind = kind
    def area(self):
        return 0
    def perimeter(self):
        return 0

class Circle(Shape):
    def __init__(self, radius):
        super().__init__("circle")
        self.radius = radius
    def area(self):
        return 314 * self.radius * self.radius // 100
    def perimeter(self):
        return 628 * self.radius // 100

class Rectangle(Shape):
    def __init__(self, width, height):
        super().__init__("rectangle")
        self.width = width
        self.height = height
    def area(self):
        return self.width * self.height
    def perimeter(self):
        return 2 * (self.width + self.height)

N = 100000
total_area = 0
total_perimeter = 0

for i in range(N):
    r = 1 + i % 100

    # Held as the base type, so the calls dispatch rather than bind statically.
    s: Shape
    if i % 3 == 0:
        s = Circle(r)
    elif i % 3 == 1:
        s = Rectangle(r, r * 2)
    else:
        s = Rectangle(r, r)
    total_area += s.area()
    total_perimeter += s.perimeter()

print(total_area)
print(total_perimeter)
