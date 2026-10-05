function runOnce(N) {
  const A = new Array(N * N),
    B = new Array(N * N),
    C = new Array(N * N);
  for (let i = 0; i < N * N; i++) {
    A[i] = i % 100;
    B[i] = (i * 3 + 7) % 100;
    C[i] = 0;
  }
  for (let i = 0; i < N; i++) {
    for (let j = 0; j < N; j++) {
      let sum = 0;
      for (let k = 0; k < N; k++) sum += A[i * N + k] * B[k * N + j];
      C[i * N + j] = sum;
    }
  }
  let checksum = 0;
  for (let i = 0; i < N; i++) checksum += C[i * N + i];
  return checksum;
}
const ITERS = 12;
const times = new Array(ITERS);
let sink = 0;
for (let i = 0; i < ITERS; i++) {
  const t0 = performance.now();
  sink += runOnce(200);
  times[i] = performance.now() - t0;
}
let minV = Infinity,
  sum = 0;
for (let i = 3; i < ITERS; i++) {
  if (times[i] < minV) minV = times[i];
  sum += times[i];
}
console.log("min=" + minV + " mean=" + sum / (ITERS - 3) + " sink=" + sink);
