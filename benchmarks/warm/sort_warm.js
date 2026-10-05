function quicksort(arr, lo, hi) {
  if (lo >= hi) return;
  const pivot = arr[hi];
  let i = lo;
  for (let j = lo; j < hi; j++) {
    if (arr[j] <= pivot) {
      const t = arr[i];
      arr[i] = arr[j];
      arr[j] = t;
      i++;
    }
  }
  const t = arr[i];
  arr[i] = arr[hi];
  arr[hi] = t;
  quicksort(arr, lo, i - 1);
  quicksort(arr, i + 1, hi);
}
function runOnce(N) {
  const arr = new Array(N);
  let seed = 42;
  for (let i = 0; i < N; i++) {
    seed = (seed * 1103515245 + 12345) % 2147483648;
    arr[i] = seed % 1000000;
  }
  quicksort(arr, 0, N - 1);
  return arr[0] + arr[N - 1];
}
const ITERS = 12;
const times = new Array(ITERS);
let sink = 0;
for (let i = 0; i < ITERS; i++) {
  const t0 = performance.now();
  sink += runOnce(100000);
  times[i] = performance.now() - t0;
}
let minV = Infinity,
  sum = 0;
for (let i = 3; i < ITERS; i++) {
  if (times[i] < minV) minV = times[i];
  sum += times[i];
}
console.log("min=" + minV + " mean=" + sum / (ITERS - 3) + " sink=" + sink);
