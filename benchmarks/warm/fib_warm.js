function fib(n) {
  if (n <= 1) return n;
  return fib(n - 1) + fib(n - 2);
}
const ITERS = 12;
const times = new Array(ITERS);
let sink = 0;
for (let i = 0; i < ITERS; i++) {
  const t0 = performance.now();
  sink += fib(36);
  times[i] = performance.now() - t0;
}
let minV = Infinity,
  sum = 0;
for (let i = 3; i < ITERS; i++) {
  if (times[i] < minV) minV = times[i];
  sum += times[i];
}
console.log("min=" + minV + " mean=" + sum / (ITERS - 3) + " sink=" + sink);
