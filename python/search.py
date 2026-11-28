#!/usr/bin/env python3
"""
Brute-force search for "good examples" of Hall's conjecture:

    (x, y) with  0 < |x^3 - y^2| < sqrt(x).

For each x it is enough to test the two squares closest to x^3 (y = isqrt(x^3) and
y = isqrt(x^3)+1), because |x^3 - y^2| < sqrt(x) forces y to be one of them.

Usage:  python search.py [N]
"""
import csv
import math
import sys
import time
from math import gcd, isqrt, sqrt
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def search(nmax: int):
    found = []
    best = None  # (ratio, x, y, k) minimal |k|/sqrt(x)
    t0 = time.time()
    for x in range(2, nmax + 1):
        x3 = x * x * x
        s = isqrt(x3)
        k1 = x3 - s * s
        k2 = (s + 1) * (s + 1) - x3
        if k1 <= k2:
            k, y = k1, s
        else:
            k, y = k2, s + 1
        if k == 0:
            continue
        kk = k * k
        # ratio = k/sqrt(x); compare squares: k^2/x
        if best is None or kk * best[0][1] < best[0][0] * x:
            best = ((kk, x), x, y, k)
        if kk < x:
            found.append((x, y, k, sqrt(x) / k, gcd(x, y)))
        if x % 10_000_000 == 0:
            print(f"  ... x = {x:,}  ({time.time()-t0:.1f}s, {len(found)} examples, "
                  f"min |k|/sqrt(x) = {math.sqrt(best[0][0]/best[0][1]):.4f})", flush=True)
    return found, best, time.time() - t0


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 10**7
    print(f"Searching x <= {N:,}")
    found, best, dt = search(N)
    print(f"\nDone in {dt:.1f}s.  Found {len(found)} good examples:")
    for x, y, k, r, g in found:
        print(f"  x = {x:>12}  y = {y:>22}  k = {k:>8}  r = {r:>10.6f}  gcd = {g}")

    print("\nCross-check against the published table (data/hall_good_examples.csv):")
    published = {}
    with open(ROOT / "data" / "hall_good_examples.csv", newline="", encoding="utf-8") as f:
        for rec in csv.DictReader(f):
            published[int(rec["x"])] = (int(rec["y"]), int(rec["k"]))
    expected = {x: v for x, v in published.items() if 2 <= x <= N}
    got = {t[0]: (t[1], t[2]) for t in found}
    missing = sorted(set(expected) - set(got))
    extra = sorted(set(got) - set(expected))
    wrong = [x for x in expected if x in got and got[x] != (expected[x][0], abs(expected[x][1]))]
    if missing:
        print(f"  MISSING (published but not found): {missing}")
    if extra:
        print(f"  EXTRA (found but not published): {extra}")
    if wrong:
        print(f"  MISMATCH in (y, |k|) at x = {wrong}")
    if not (missing or extra or wrong):
        print(f"  exact match: all {len(expected)} published examples with x <= {N:,} reproduced, "
              f"and no others found.")
    else:
        print("  PROBLEMS ABOVE.")

    (kn, xn), x, y, k = best
    print(f"\nHall constant C = min |x^3-y^2|/sqrt(x) for 2 <= x <= {N:,}:")
    print(f"  C = {math.sqrt(kn/xn):.6f}  at x = {x}, y = {y}, k = {k}")
