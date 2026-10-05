function runOnce(N) {
  const sieve = new Array(N);
  for (let i = 0; i < N; i++) sieve[i] = true;
  sieve[0] = false;
  sieve[1] = false;
  for (let i = 2; i * i < N; i++) {
    if (sieve[i]) {
      for (let j = i * i; j < N; j += i) sieve[j] = false;
    }
  }
  let count = 0;
  for (let k = 0; k < N; k++) if (sieve[k]) count++;
  return count;
}
const ITERS = 12;
const times = new Array(ITERS);
let sink = 0;
for (let i = 0; i < ITERS; i++) {
  const t0 = performance.now();
  sink += runOnce(1000000);
  times[i] = performance.now() - t0;
}
let minV = Infinity,
  sum = 0;
for (let i = 3; i < ITERS; i++) {
  if (times[i] < minV) minV = times[i];
  sum += times[i];
}
console.log("min=" + minV + " mean=" + sum / (ITERS - 3) + " sink=" + sink);
