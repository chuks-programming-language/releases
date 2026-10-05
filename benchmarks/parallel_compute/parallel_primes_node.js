// Parallel Prime Counting Benchmark — Node.js (worker_threads)
const { Worker, isMainThread, parentPort, workerData } = require("worker_threads");
const { performance } = require("perf_hooks");

function isPrime(n) {
  if (n < 2) return false;
  if (n < 4) return true;
  if (n % 2 === 0 || n % 3 === 0) return false;
  for (let i = 5; i * i <= n; i += 6) {
    if (n % i === 0 || n % (i + 2) === 0) return false;
  }
  return true;
}

function countPrimesRange(start, end) {
  let count = 0;
  let i = start;
  if (i % 2 === 0) i++;
  for (; i < end; i += 2) {
    if (isPrime(i)) count++;
  }
  if (start <= 2 && end > 2) count++;
  return count;
}

if (!isMainThread) {
  // Worker mode
  const { start, end } = workerData;
  const result = countPrimesRange(start, end);
  parentPort.postMessage(result);
} else {
  // Main thread
  const N = 5_000_000;
  const WORKERS = 4;
  const chunkSize = Math.floor(N / WORKERS);

  // Sequential
  const seqStart = performance.now();
  const seqCount = countPrimesRange(0, N);
  const seqMs = Math.round(performance.now() - seqStart);

  // Parallel (4 worker threads)
  const parStart = performance.now();
  const promises = [];
  for (let w = 0; w < WORKERS; w++) {
    const s = w * chunkSize;
    const e = w === WORKERS - 1 ? N : s + chunkSize;
    promises.push(
      new Promise((resolve, reject) => {
        const worker = new Worker(__filename, { workerData: { start: s, end: e } });
        worker.on("message", resolve);
        worker.on("error", reject);
      })
    );
  }
  Promise.all(promises).then((results) => {
    const parCount = results.reduce((a, b) => a + b, 0);
    const parMs = Math.round(performance.now() - parStart);

    console.log(`Node.js Parallel Prime Count (N=${N})`);
    console.log(`Sequential: ${seqCount} primes in ${seqMs}ms`);
    console.log(`Parallel:   ${parCount} primes in ${parMs}ms`);
    if (parMs > 0) console.log(`Speedup:    ${Math.floor(seqMs / parMs)}x`);
  });
}
