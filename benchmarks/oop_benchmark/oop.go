// OOP Benchmark
// Tests: class instantiation, inheritance, method calls, constructor chaining, polymorphism.
// The Shape base, the kind field set through the base constructor, and dispatch
// through the base type are the point: without them this measures neither
// inheritance nor polymorphism, and the languages are not doing the same work.

package main

import "fmt"

type Shape interface {
	Area() int
	Perimeter() int
}

// base carries what every shape has, the way the base class does elsewhere.
type base struct {
	Kind string
}

func newBase(kind string) base { return base{Kind: kind} }

func (b *base) Area() int      { return 0 }
func (b *base) Perimeter() int { return 0 }

type Circle struct {
	base
	Radius int
}

func NewCircle(radius int) *Circle {
	return &Circle{base: newBase("circle"), Radius: radius}
}

func (c *Circle) Area() int      { return 314 * c.Radius * c.Radius / 100 }
func (c *Circle) Perimeter() int { return 628 * c.Radius / 100 }

type Rectangle struct {
	base
	Width  int
	Height int
}

func NewRectangle(width, height int) *Rectangle {
	return &Rectangle{base: newBase("rectangle"), Width: width, Height: height}
}

func (r *Rectangle) Area() int      { return r.Width * r.Height }
func (r *Rectangle) Perimeter() int { return 2 * (r.Width + r.Height) }

func main() {
	N := 100000
	totalArea := 0
	totalPerimeter := 0

	for i := 0; i < N; i++ {
		r := 1 + i%100

		// Held as the base type, so the calls dispatch rather than bind statically.
		var s Shape
		if i%3 == 0 {
			s = NewCircle(r)
		} else if i%3 == 1 {
			s = NewRectangle(r, r*2)
		} else {
			s = NewRectangle(r, r)
		}
		totalArea += s.Area()
		totalPerimeter += s.Perimeter()
	}

	fmt.Println(totalArea)
	fmt.Println(totalPerimeter)
}
