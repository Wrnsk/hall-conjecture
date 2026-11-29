#!/usr/bin/env python3
"""
How fast do good examples accumulate?

The naive model says the number of good examples (|x^3-y^2| < sqrt x) up to X is
    N(X) ~ ln X,
i.e. one example per e-fold (2.303 per decade).  The published data (complete below
10^45) give N(10^45) = 78, i.e. 1.71 per decade on average: a deficit of 25%.

Is the deficit a constant (the model is wrong), or does the local rate creep up
towards 1 per e-fold (the model is right but the asymptotics are slow)?

This script measures the *local* rate in windows of x.  With 78 points the noise is
large, but a trend should still be visible.
"""
import csv
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV = ROOT / "data" / "hall_good_examples.csv"


def load():
    rows = []
    with open(CSV, newline="", encoding="utf-8") as f:
        for rec in csv.DictReader(f):
            if "not complete" in rec["range"]:
                continue
            rows.append(int(rec["x"]))
    rows.sort()
    return rows


def main():
    xs = load()
    n = len(xs)
    print(f"{n} good examples below 10^45\n")

    print("local rate: examples per e-fold (1.000 = the naive model)")
    print(f"{'window':>14} {'count':>6} {'per e-fold':>11}")
    edges = [10 ** k for k in range(6, 46, 3)]
    for a, b in zip(edges, edges[1:]):
        c = sum(1 for x in xs if a < x <= b)
        print(f"1e{round(math.log10(a)):>2}-1e{round(math.log10(b)):>2} {c:>8} {c / math.log(b / a):>11.3f}")

    print("\ncumulative rate over the top:  N(10^45) - N(10^k)  divided by ln(10^45/10^k)")
    print(f"{'from':>8} {'count':>7} {'per e-fold':>11}")
    for k in (6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36, 39, 42):
        c = n - sum(1 for x in xs if x <= 10 ** k)
        span = math.log(10 ** 45 / 10 ** k)
        print(f"1e{k:>3} {c:>7} {c / span:>11.3f}")

    # least squares on N = c ln X + d
    lx = [math.log(x) for x in xs]
    m = len(lx)
    mx = sum(lx) / m
    my = sum(range(1, m + 1)) / m
    sxy = sum((lx[i] - mx) * (i + 1 - my) for i in range(m))
    sxx = sum((v - mx) ** 2 for v in lx)
    c = sxy / sxx
    d = my - c * mx
    print(f"\nleast squares: N(X) = {c:.3f} ln X + {d:.2f}")
    print(f"{'X':>7} {'fit':>6} {'actual':>7}")
    for k in (6, 15, 24, 33, 45):
        X = 10.0 ** k
        print(f"1e{k:<5} {c * math.log(X) + d:>6.1f} {sum(1 for x in xs if x <= X):>7}")


if __name__ == "__main__":
    main()
