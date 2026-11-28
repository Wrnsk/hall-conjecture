#!/usr/bin/env python3
"""
Brute-force search for "good examples" of Hall's conjecture:

    (x, y) with  0 < |x^3 - y^2| < sqrt(x).

For each x it is enough to test the two squares closest to x^3 (y = isqrt(x^3) and
y = isqrt(x^3)+1), because |x^3 - y^2| < sqrt(x) forces y to be one of them.

Usage:  python search.py [N]
"""
import math
import sys
import time
from math import gcd, isqrt, sqrt

CSV_EXPECTED = {
    2: (3, -1),
    5234: (378661, -17),
    8158: (736844, -24),
    93844: (28748141, -297),
    367806: (223063347, 207),
    421351: (273505487, -618),
    720114: (611085363, -225),
    939787: (911054064, 307),
    28187351: (149651610621, -1090),
    110781386: (1166004406095, -8569),
}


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

    print("\nCross-check against the published table:")
    ok = True
    for x, (y, k) in CSV_EXPECTED.items():
        if x > N:
            continue
        hit = [t for t in found if t[0] == x]
        if not hit:
            ok = False
            print(f"  MISSING: published example x = {x} was not found!")
        elif hit[0][1] != y or hit[0][2] != abs(k):
            ok = False
            print(f"  MISMATCH at x = {x}: got {hit[0][1:3]}, expected {(y, abs(k))}")
    print("  all published examples below N reproduced." if ok else "  PROBLEMS ABOVE.")

    print(f"\nNo published example below N was missed."
          if len([1 for x in CSV_EXPECTED if x <= N]) == len(found)
          else f"\nNOTE: found {len(found)} but published has {len([1 for x in CSV_EXPECTED if x <= N])} below N.")

    (kn, xn), x, y, k = best
    print(f"\nHall constant C = min |x^3-y^2|/sqrt(x) for 2 <= x <= {N:,}:")
    print(f"  C = {math.sqrt(kn/xn):.6f}  at x = {x}, y = {y}, k = {k}")
