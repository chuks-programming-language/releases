use std::time::Instant;

struct TreeNode {
    left: Option<Box<TreeNode>>,
    right: Option<Box<TreeNode>>,
    value: i64,
}

impl TreeNode {
    fn check(&self) -> i64 {
        match &self.left {
            None => self.value,
            Some(l) => {
                self.value + l.check() - self.right.as_ref().unwrap().check()
            }
        }
    }
}

fn build_tree(depth: i64) -> Box<TreeNode> {
    if depth == 0 {
        return Box::new(TreeNode {
            left: None,
            right: None,
            value: 1,
        });
    }
    Box::new(TreeNode {
        value: depth,
        left: Some(build_tree(depth - 1)),
        right: Some(build_tree(depth - 1)),
    })
}

fn run_once() -> i64 {
    let c = build_tree(16).check();
    let mut sum: i64 = 0;
    for _i in 0..1000 {
        sum += build_tree(10).check();
    }
    c + sum
}

fn main() {
    const ITERS: usize = 12;
    let mut times = [0i64; ITERS];
    let mut sink: i64 = 0;
    for i in 0..ITERS {
        let t0 = Instant::now();
        sink += run_once();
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
