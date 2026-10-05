fun runOnce(steps: Int): Double {
    val n = 5
    val x = doubleArrayOf(0.0, 4.841431, 8.343367, 12.894369, 15.379697)
    val y = doubleArrayOf(0.0, -1.160320, 4.124799, -15.201544, -25.632172)
    val z = doubleArrayOf(0.0, -0.103860, -0.403093, -0.223581, 0.179258)
    val vx = doubleArrayOf(0.0, 0.001660, 0.007699, 0.002965, 0.002681)
    val vy = doubleArrayOf(0.0, 0.007699, 0.006286, 0.002378, 0.001628)
    val vz = doubleArrayOf(0.0, -0.000069, -0.000169, -0.000030, -0.000015)
    val mass = doubleArrayOf(39.478418, 0.037694, 0.011287, 0.001724, 0.000203)
    val dt = 0.01
    for (s in 0 until steps) {
        for (i in 0 until n) {
            for (j in i + 1 until n) {
                val dx = x[i] - x[j]
                val dy = y[i] - y[j]
                val dz = z[i] - z[j]
                val dist2 = dx * dx + dy * dy + dz * dz
                val mag = dt / (dist2 * 100.0 + 0.001)
                val fx = dx * mag
                val fy = dy * mag
                val fz = dz * mag
                vx[i] -= fx * mass[j]
                vy[i] -= fy * mass[j]
                vz[i] -= fz * mass[j]
                vx[j] += fx * mass[i]
                vy[j] += fy * mass[i]
                vz[j] += fz * mass[i]
            }
        }
        for (i in 0 until n) {
            x[i] += dt * vx[i]
            y[i] += dt * vy[i]
            z[i] += dt * vz[i]
        }
    }
    var energy = 0.0
    for (i in 0 until n) {
        energy += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i])
    }
    return energy
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0.0
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += runOnce(500000)
        times[i] = (System.nanoTime() - t0) / 1_000_000
    }
    var minV = Long.MAX_VALUE
    var sum = 0L
    for (i in 3 until iters) {
        if (times[i] < minV) minV = times[i]
        sum += times[i]
    }
    val mean = sum.toDouble() / (iters - 3)
    println("min=$minV mean=$mean sink=$sink")
}
