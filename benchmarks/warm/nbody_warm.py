import time
def runOnce(steps):
    N = 5
    x = [0.0, 4.841431, 8.343367, 12.894369, 15.379697]
    y = [0.0, -1.160320, 4.124799, -15.201544, -25.632172]
    z = [0.0, -0.103860, -0.403093, -0.223581, 0.179258]
    vx = [0.0, 0.001660, 0.007699, 0.002965, 0.002681]
    vy = [0.0, 0.007699, 0.006286, 0.002378, 0.001628]
    vz = [0.0, -0.000069, -0.000169, -0.000030, -0.000015]
    mass = [39.478418, 0.037694, 0.011287, 0.001724, 0.000203]
    dt = 0.01
    for _ in range(steps):
        for i in range(N):
            for j in range(i+1, N):
                dx = x[i] - x[j]; dy = y[i] - y[j]; dz = z[i] - z[j]
                dist2 = dx*dx + dy*dy + dz*dz
                mag = dt / (dist2*100.0 + 0.001)
                fx = dx*mag; fy = dy*mag; fz = dz*mag
                vx[i] -= fx*mass[j]; vy[i] -= fy*mass[j]; vz[i] -= fz*mass[j]
                vx[j] += fx*mass[i]; vy[j] += fy*mass[i]; vz[j] += fz*mass[i]
        for i in range(N):
            x[i] += dt*vx[i]; y[i] += dt*vy[i]; z[i] += dt*vz[i]
    return sum(0.5*mass[i]*(vx[i]*vx[i] + vy[i]*vy[i] + vz[i]*vz[i]) for i in range(N))
ITERS = 12
times = []
sink = 0.0
for _ in range(ITERS):
    t0 = time.perf_counter()
    sink += runOnce(500000)
    times.append((time.perf_counter() - t0) * 1000.0)
print(f"min={min(times[3:])} mean={sum(times[3:]) / (ITERS - 3)} sink={sink}")
