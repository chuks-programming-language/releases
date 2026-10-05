fun quicksort(arr: LongArray, lo: Int, hi: Int) {
    if (lo >= hi) return
    val pivot = arr[hi]
    var i = lo
    for (j in lo until hi) {
        if (arr[j] <= pivot) {
            val tmp = arr[i]; arr[i] = arr[j]; arr[j] = tmp
            i++
        }
    }
    val tmp = arr[i]; arr[i] = arr[hi]; arr[hi] = tmp
    quicksort(arr, lo, i - 1)
    quicksort(arr, i + 1, hi)
}

fun runOnce(n: Int): Long {
    val arr = LongArray(n)
    var seed = 42L
    for (i in 0 until n) {
        seed = (seed * 1103515245 + 12345) % 2147483648
        arr[i] = seed % 1000000
    }
    quicksort(arr, 0, n - 1)
    return arr[0] + arr[n - 1]
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0L
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += runOnce(100000)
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
