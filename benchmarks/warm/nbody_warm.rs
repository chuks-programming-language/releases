use std::time::Instant;

fn run_once(steps: i64) -> f64 {
    const N: usize = 5;
    let mut x = [0.0, 4.841431, 8.343367, 12.894369, 15.379697];
    let mut y = [0.0, -1.160320, 4.124799, -15.201544, -25.632172];
    let mut z = [0.0, -0.103860, -0.403093, -0.223581, 0.179258];
    let mut vx = [0.0, 0.001660, 0.007699, 0.002965, 0.002681];
    let mut vy = [0.0, 0.007699, 0.006286, 0.002378, 0.001628];
    let mut vz = [0.0, -0.000069, -0.000169, -0.000030, -0.000015];
    let mass = [39.478418, 0.037694, 0.011287, 0.001724, 0.000203];
    let dt = 0.01;
    for _s in 0..steps {
        for i in 0..N {
            for j in i + 1..N {
                let dx = x[i] - x[j];
                let dy = y[i] - y[j];
                let dz = z[i] - z[j];
                let dist2 = dx * dx + dy * dy + dz * dz;
                let mag = dt / (dist2 * 100.0 + 0.001);
                let fx = dx * mag;
                let fy = dy * mag;
                let fz = dz * mag;
                vx[i] -= fx * mass[j];
                vy[i] -= fy * mass[j];
                vz[i] -= fz * mass[j];
                vx[j] += fx * mass[i];
                vy[j] += fy * mass[i];
                vz[j] += fz * mass[i];
            }
        }
        for i in 0..N {
            x[i] += dt * vx[i];
            y[i] += dt * vy[i];
            z[i] += dt * vz[i];
        }
    }
    let mut energy = 0.0;
    for i in 0..N {
        energy += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
    }
    energy
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: f64 = 0.0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += run_once(500000);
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
