// N-Body Simulation Benchmark
// Tests: floating-point arithmetic, loops, array access, complex math
//
// The float64(...) wrappers are rounding barriers. Without them Go is free to
// contract `a*b + c` into a single fused multiply-add, which rounds once
// instead of twice and produces a different answer from the other four
// languages, whose specs forbid the fusion. The barriers are what the Chuks
// compiler emits for the same reason, so all five compute the same thing.

package main

import "fmt"

func main() {
	N := 5
	steps := 500000

	x := []float64{0.0, 4.841431, 8.343367, 12.894369, 15.379697}
	y := []float64{0.0, -1.160320, 4.124799, -15.201544, -25.632172}
	z := []float64{0.0, -0.103860, -0.403093, -0.223581, 0.179258}

	vx := []float64{0.0, 0.001660, 0.007699, 0.002965, 0.002681}
	vy := []float64{0.0, 0.007699, 0.006286, 0.002378, 0.001628}
	vz := []float64{0.0, -0.000069, -0.000169, -0.000030, -0.000015}

	mass := []float64{39.478418, 0.037694, 0.011287, 0.001724, 0.000203}

	dt := 0.01

	for step := 0; step < steps; step++ {
		for i := 0; i < N; i++ {
			for j := i + 1; j < N; j++ {
				dx := x[i] - x[j]
				dy := y[i] - y[j]
				dz := z[i] - z[j]
				dist2 := float64(dx*dx) + float64(dy*dy) + float64(dz*dz)
				mag := dt / (float64(dist2*100.0) + 0.001)

				fx := float64(dx * mag)
				fy := float64(dy * mag)
				fz := float64(dz * mag)

				vx[i] -= float64(fx * mass[j])
				vy[i] -= float64(fy * mass[j])
				vz[i] -= float64(fz * mass[j])
				vx[j] += float64(fx * mass[i])
				vy[j] += float64(fy * mass[i])
				vz[j] += float64(fz * mass[i])
			}
		}

		for i := 0; i < N; i++ {
			x[i] += float64(dt * vx[i])
			y[i] += float64(dt * vy[i])
			z[i] += float64(dt * vz[i])
		}
	}

	energy := 0.0
	for i := 0; i < N; i++ {
		energy += float64(float64(0.5*mass[i]) * (float64(vx[i]*vx[i]) + float64(vy[i]*vy[i]) + float64(vz[i]*vz[i])))
	}
	fmt.Println(energy)
}
