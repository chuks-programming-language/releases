use std::time::Instant;

fn quicksort(arr: &mut [i64], lo: i64, hi: i64) {
    if lo >= hi {
        return;
    }
    let pivot = arr[hi as usize];
    let mut i = lo;
    let mut j = lo;
    while j < hi {
        if arr[j as usize] <= pivot {
            arr.swap(i as usize, j as usize);
            i += 1;
        }
        j += 1;
    }
    arr.swap(i as usize, hi as usize);
    quicksort(arr, lo, i - 1);
    quicksort(arr, i + 1, hi);
}

fn run_once(n: usize) -> i64 {
    let mut arr = vec![0i64; n];
    let mut seed: i64 = 42;
    for i in 0..n {
        seed = (seed * 1103515245 + 12345) % 2147483648;
        arr[i] = seed % 1000000;
    }
    quicksort(&mut arr, 0, (n - 1) as i64);
    arr[0] + arr[n - 1]
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: i64 = 0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += run_once(100000);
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
