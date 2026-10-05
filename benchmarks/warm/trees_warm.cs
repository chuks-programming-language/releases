using System;
using System.Diagnostics;
using System.Globalization;

var inv = CultureInfo.InvariantCulture;

long RunOnce()
{
    long c = TreeNode.BuildTree(16).Check();
    long sum = 0;
    for (int i = 0; i < 1000; i++)
    {
        sum += TreeNode.BuildTree(10).Check();
    }
    return c + sum;
}

const int iters = 12;
long[] times = new long[iters];
long sink = 0;
for (int i = 0; i < iters; i++)
{
    var sw = Stopwatch.StartNew();
    sink += RunOnce();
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

class TreeNode
{
    public TreeNode? Left;
    public TreeNode? Right;
    public int Value;

    public long Check()
    {
        if (Left == null) return Value;
        return Value + Left.Check() - Right!.Check();
    }

    public static TreeNode BuildTree(int depth)
    {
        if (depth == 0) return new TreeNode { Value = 1 };
        return new TreeNode
        {
            Value = depth,
            Left = BuildTree(depth - 1),
            Right = BuildTree(depth - 1)
        };
    }
}
