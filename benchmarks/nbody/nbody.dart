void main() {
  const int N = 5;
  const int steps = 500000;
  final x = <double>[0.0, 4.841431, 8.343367, 12.894369, 15.379697];
  final y = <double>[0.0, -1.16032, 4.124799, -15.201544, -25.632172];
  final z = <double>[0.0, -0.10386, -0.403093, -0.223581, 0.179258];
  final vx = <double>[0.0, 0.00166, 0.007699, 0.002965, 0.002681];
  final vy = <double>[0.0, 0.007699, 0.006286, 0.002378, 0.001628];
  final vz = <double>[0.0, -0.000069, -0.000169, -0.00003, -0.000015];
  final mass = <double>[39.478418, 0.037694, 0.011287, 0.001724, 0.000203];
  const double dt = 0.01;
  for (int step = 0; step < steps; step++) {
    for (int i = 0; i < N; i++) {
      for (int j = i + 1; j < N; j++) {
        final dx = x[i] - x[j];
        final dy = y[i] - y[j];
        final dz = z[i] - z[j];
        final dist2 = dx * dx + dy * dy + dz * dz;
        final mag = dt / (dist2 * 100.0 + 0.001);
        final fx = dx * mag;
        final fy = dy * mag;
        final fz = dz * mag;
        vx[i] -= fx * mass[j];
        vy[i] -= fy * mass[j];
        vz[i] -= fz * mass[j];
        vx[j] += fx * mass[i];
        vy[j] += fy * mass[i];
        vz[j] += fz * mass[i];
      }
    }
    for (int i = 0; i < N; i++) {
      x[i] += dt * vx[i];
      y[i] += dt * vy[i];
      z[i] += dt * vz[i];
    }
  }
  double energy = 0.0;
  for (int i = 0; i < N; i++) {
    energy += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
  }
  print(energy);
}
