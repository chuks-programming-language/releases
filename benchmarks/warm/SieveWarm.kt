fun runOnce(n: Int): Long {
    val sieve = BooleanArray(n) { true }
    sieve[0] = false
    sieve[1] = false
    var i = 2
    while (i * i < n) {
        if (sieve[i]) {
            var j = i * i
            while (j < n) {
                sieve[j] = false
                j += i
            }
        }
        i++
    }
    var count = 0L
    for (v in sieve) {
        if (v) count++
    }
    return count
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0L
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += runOnce(1000000)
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
