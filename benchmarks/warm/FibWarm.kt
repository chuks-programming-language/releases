fun fib(n: Int): Long {
    if (n <= 1) return n.toLong()
    return fib(n - 1) + fib(n - 2)
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0L
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += fib(36)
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
