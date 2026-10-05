using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

double RunOnce(int steps)
{
    int n = 5;
    double[] x = { 0.0, 4.841431, 8.343367, 12.894369, 15.379697 };
    double[] y = { 0.0, -1.160320, 4.124799, -15.201544, -25.632172 };
    double[] z = { 0.0, -0.103860, -0.403093, -0.223581, 0.179258 };
    double[] vx = { 0.0, 0.001660, 0.007699, 0.002965, 0.002681 };
    double[] vy = { 0.0, 0.007699, 0.006286, 0.002378, 0.001628 };
    double[] vz = { 0.0, -0.000069, -0.000169, -0.000030, -0.000015 };
    double[] mass = { 39.478418, 0.037694, 0.011287, 0.001724, 0.000203 };
    double dt = 0.01;
    for (int s = 0; s < steps; s++)
    {
        for (int i = 0; i < n; i++)
        {
            for (int j = i + 1; j < n; j++)
            {
                double dx = x[i] - x[j];
                double dy = y[i] - y[j];
                double dz = z[i] - z[j];
                double dist2 = dx * dx + dy * dy + dz * dz;
                double mag = dt / (dist2 * 100.0 + 0.001);
                double fx = dx * mag;
                double fy = dy * mag;
                double fz = dz * mag;
                vx[i] -= fx * mass[j];
                vy[i] -= fy * mass[j];
                vz[i] -= fz * mass[j];
                vx[j] += fx * mass[i];
                vy[j] += fy * mass[i];
                vz[j] += fz * mass[i];
            }
        }
        for (int i = 0; i < n; i++)
        {
            x[i] += dt * vx[i];
            y[i] += dt * vy[i];
            z[i] += dt * vz[i];
        }
    }
    double energy = 0.0;
    for (int i = 0; i < n; i++)
    {
        energy += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
    }
    return energy;
}

const int iters = 12;
long[] times = new long[iters];
double sink = 0.0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += RunOnce(500000);
    sw.Stop();
    times[i] = sw.ElapsedMilliseconds;
}
long minV = long.MaxValue;
long sum = 0;
for (int i = 3; i < iters; i++)
{
    if (times[i] < minV) minV = times[i];
    sum += times[i];
}
double mean = (double)sum / (iters - 3);
Console.WriteLine($"min={minV} mean={mean.ToString(inv)} sink={sink.ToString(inv)}");
