class TreeNode {
  constructor(value) {
    this.value = value;
    this.left = null;
    this.right = null;
  }
  check() {
    if (this.left === null) return this.value;
    return this.value + this.left.check() - this.right.check();
  }
}
function buildTree(depth) {
  if (depth === 0) return new TreeNode(1);
  const n = new TreeNode(depth);
  n.left = buildTree(depth - 1);
  n.right = buildTree(depth - 1);
  return n;
}
function runOnce() {
  const c = buildTree(16).check();
  let sum = 0;
  for (let i = 0; i < 1000; i++) sum += buildTree(10).check();
  return c + sum;
}
const ITERS = 12;
const times = new Array(ITERS);
let sink = 0;
for (let i = 0; i < ITERS; i++) {
  const t0 = performance.now();
  sink += runOnce();
  times[i] = performance.now() - t0;
}
let minV = Infinity,
  sum = 0;
for (let i = 3; i < ITERS; i++) {
  if (times[i] < minV) minV = times[i];
  sum += times[i];
}
console.log("min=" + minV + " mean=" + sum / (ITERS - 3) + " sink=" + sink);
