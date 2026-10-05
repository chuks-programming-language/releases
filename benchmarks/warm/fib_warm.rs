use std::time::Instant;
use std::hint::black_box;

fn fib(n: i64) -> i64 {
    if n <= 1 {
        return n;
    }
    fib(n - 1) + fib(n - 2)
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: i64 = 0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += fib(black_box(36));
        times[i] = t0.elapsed().as_millis() as i64;
    }
    let mut min_v: i64 = 1 << 60;
    let mut sum: i64 = 0;
    for i in 3..ITERS {
        if times[i] < min_v {
            min_v = times[i];
        }
        sum += times[i];
    }
    let mean = sum as f64 / (ITERS - 3) as f64;
    println!("min={} mean={} sink={}", min_v, mean, sink);
}
