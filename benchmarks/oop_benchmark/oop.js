// OOP Benchmark
// Tests: class instantiation, inheritance, method calls, constructor chaining, polymorphism.
// The Shape base class, the kind field set through the super() call, and the
// overridden methods are the point: without them this measures neither
// inheritance nor polymorphism, and the languages are not doing the same work.

class Shape {
  constructor(kind) {
    this.kind = kind;
  }
  area() {
    return 0;
  }
  perimeter() {
    return 0;
  }
}

class Circle extends Shape {
  constructor(radius) {
    super("circle");
    this.radius = radius;
  }
  area() {
    return Math.trunc((314 * this.radius * this.radius) / 100);
  }
  perimeter() {
    return Math.trunc((628 * this.radius) / 100);
  }
}

class Rectangle extends Shape {
  constructor(width, height) {
    super("rectangle");
    this.width = width;
    this.height = height;
  }
  area() {
    return this.width * this.height;
  }
  perimeter() {
    return 2 * (this.width + this.height);
  }
}

const N = 100000;
let totalArea = 0;
let totalPerimeter = 0;

for (let i = 0; i < N; i++) {
  const r = 1 + (i % 100);

  // Held as the base type, so the calls dispatch rather than bind statically.
  let s;
  if (i % 3 === 0) {
    s = new Circle(r);
  } else if (i % 3 === 1) {
    s = new Rectangle(r, r * 2);
  } else {
    s = new Rectangle(r, r);
  }
  totalArea += s.area();
  totalPerimeter += s.perimeter();
}

console.log(totalArea);
console.log(totalPerimeter);
