import time, sys
sys.setrecursionlimit(100000)
class TreeNode:
    __slots__ = ('left', 'right', 'value')
    def __init__(self, v):
        self.value = v; self.left = None; self.right = None
    def check(self):
        if self.left is None: return self.value
        return self.value + self.left.check() - self.right.check()
def buildTree(depth):
    if depth == 0: return TreeNode(1)
    n = TreeNode(depth)
    n.left = buildTree(depth - 1)
    n.right = buildTree(depth - 1)
    return n
def runOnce():
    c = buildTree(16).check()
    s = 0
    for _ in range(1000):
        s += buildTree(10).check()
    return c + s
ITERS = 12
times = []
sink = 0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += runOnce()
    times.append((time.perf_counter() - t0) * 1000.0)
print(f"min={min(times[3:])} mean={sum(times[3:]) / (ITERS - 3)} sink={sink}")
