use std::time::Instant;

fn run_once(n: usize) -> i64 {
    let mut a = vec![0i64; n * n];
    let mut b = vec![0i64; n * n];
    let mut c = vec![0i64; n * n];
    for i in 0..n * n {
        a[i] = (i % 100) as i64;
        b[i] = ((i * 3 + 7) % 100) as i64;
    }
    for i in 0..n {
        for j in 0..n {
            let mut sum: i64 = 0;
            for k in 0..n {
                sum += a[i * n + k] * b[k * n + j];
            }
            c[i * n + j] = sum;
        }
    }
    let mut checksum: i64 = 0;
    for i in 0..n {
        checksum += c[i * n + i];
    }
    checksum
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: i64 = 0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += run_once(200);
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
