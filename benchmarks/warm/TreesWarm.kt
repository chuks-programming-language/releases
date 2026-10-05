class TreeNode(
    val value: Int,
    val left: TreeNode? = null,
    val right: TreeNode? = null
) {
    fun check(): Long {
        if (left == null) return value.toLong()
        return value.toLong() + left.check() - right!!.check()
    }
}

fun buildTree(depth: Int): TreeNode {
    if (depth == 0) return TreeNode(1)
    return TreeNode(depth, buildTree(depth - 1), buildTree(depth - 1))
}

fun runOnce(): Long {
    val c = buildTree(16).check()
    var sum = 0L
    for (i in 0 until 1000) {
        sum += buildTree(10).check()
    }
    return c + sum
}

fun main() {
    val iters = 12
    val times = LongArray(iters)
    var sink = 0L
    for (i in 0 until iters) {
        val t0 = System.nanoTime()
        sink += runOnce()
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
