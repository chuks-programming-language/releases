fun runOnce(n: Int): Long {
    val a = LongArray(n * n)
    val b = LongArray(n * n)
    val c = LongArray(n * n)
    for (i in 0 until n * n) {
        a[i] = (i % 100).toLong()
        b[i] = ((i * 3 + 7) % 100).toLong()
    }
    for (i in 0 until n) {
        for (j in 0 until n) {
            var sum = 0L
            for (k in 0 until n) {
                sum += a[i * n + k] * b[k * n + j]
            }
            c[i * n + j] = sum
        }
    }
    var checksum = 0L
    for (i in 0 until n) {
        checksum += c[i * n + i]
    }
    return checksum
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0L
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += runOnce(200)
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
