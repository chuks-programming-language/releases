using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

long RunOnce(int n)
{
    long[] a = new long[n * n];
    long[] b = new long[n * n];
    long[] c = new long[n * n];
    for (int i = 0; i < n * n; i++)
    {
        a[i] = i % 100;
        b[i] = (i * 3 + 7) % 100;
    }
    for (int i = 0; i < n; i++)
    {
        for (int j = 0; j < n; j++)
        {
            long s = 0;
            for (int k = 0; k < n; k++)
            {
                s += a[i * n + k] * b[k * n + j];
            }
            c[i * n + j] = s;
        }
    }
    long checksum = 0;
    for (int i = 0; i < n; i++)
    {
        checksum += c[i * n + i];
    }
    return checksum;
}

const int iters = 12;
long[] times = new long[iters];
long sink = 0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += RunOnce(200);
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
Console.WriteLine($"min={minV} mean={mean.ToString(inv)} sink={sink}");
