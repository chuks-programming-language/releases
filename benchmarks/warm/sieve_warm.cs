using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

long RunOnce(int n)
{
    bool[] sieve = new bool[n];
    for (int i = 0; i < n; i++) sieve[i] = true;
    sieve[0] = false;
    sieve[1] = false;
    for (int i = 2; i * i < n; i++)
    {
        if (sieve[i])
        {
            for (int j = i * i; j < n; j += i)
            {
                sieve[j] = false;
            }
        }
    }
    long count = 0;
    for (int i = 0; i < n; i++)
    {
        if (sieve[i]) count++;
    }
    return count;
}

const int iters = 12;
long[] times = new long[iters];
long sink = 0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += RunOnce(1000000);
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
