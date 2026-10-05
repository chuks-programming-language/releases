use std::time::Instant;

fn run_once(n: usize) -> i64 {
    let mut sieve = vec![true; n];
    sieve[0] = false;
    sieve[1] = false;
    let mut i = 2;
    while i * i < n {
        if sieve[i] {
            let mut j = i * i;
            while j < n {
                sieve[j] = false;
                j += i;
            }
        }
        i += 1;
    }
    let mut count: i64 = 0;
    for v in sieve.iter() {
        if *v {
            count += 1;
        }
    }
    count
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: i64 = 0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += run_once(1000000);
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
