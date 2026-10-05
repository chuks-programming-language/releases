using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

long Fib(int n)
{
    if (n <= 1) return n;
    return Fib(n - 1) + Fib(n - 2);
}

const int iters = 12;
long[] times = new long[iters];
long sink = 0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += Fib(36);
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
