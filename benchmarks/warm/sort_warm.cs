using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

void Quicksort(long[] arr, int lo, int hi)
{
    if (lo >= hi) return;
    long pivot = arr[hi];
    int i = lo;
    for (int j = lo; j < hi; j++)
    {
        if (arr[j] <= pivot)
        {
            (arr[i], arr[j]) = (arr[j], arr[i]);
            i++;
        }
    }
    (arr[i], arr[hi]) = (arr[hi], arr[i]);
    Quicksort(arr, lo, i - 1);
    Quicksort(arr, i + 1, hi);
}

long RunOnce(int n)
{
    long[] arr = new long[n];
    long seed = 42;
    for (int i = 0; i < n; i++)
    {
        seed = (seed * 1103515245 + 12345) % 2147483648;
        arr[i] = seed % 1000000;
    }
    Quicksort(arr, 0, n - 1);
    return arr[0] + arr[n - 1];
}

const int iters = 12;
long[] times = new long[iters];
long sink = 0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += RunOnce(100000);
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
