#!/usr/bin/env python3
"""
Hall's conjecture: exact verification of the published "good examples"
and a comparison of the counting function with the random (equidistribution) model.

A "good example" is a pair (x, y) of positive integers with
    0 < |x^3 - y^2| < sqrt(x).
Its Hall ratio is  r = sqrt(x) / |x^3 - y^2|  (> 1 by definition).

Everything below uses exact integer arithmetic only.
"""
import csv
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV = ROOT / "data" / "hall_good_examples.csv"


def isqrt(n: int) -> int:
    return math.isqrt(n)


def load_rows(path=CSV):
    rows = []
    with open(path, newline="", encoding="utf-8") as f:
        for rec in csv.DictReader(f):
            rows.append(
                dict(
                    n=int(rec["n"]),
                    x=int(rec["x"]),
                    y=int(rec["y"]),
                    k=int(rec["k"]),
                    r_pub=float(rec["r"]),
                    status=rec["status"],
                    range=rec["range"],
                )
            )
    return rows


def verify(rows):
    """Re-check every row from scratch: x^3 - y^2 = k, |k| < sqrt(x), y nearest to x^{3/2}."""
    problems = []
    out = []
    for row in rows:
        x, y, k = row["x"], row["y"], row["k"]
        kk = x**3 - y**2
        if kk != k:
            problems.append(f"n={row['n']}: x^3-y^2={kk} but csv says {k}")
        if x <= 0 or y <= 0:
            problems.append(f"n={row['n']}: non-positive x or y")
        if not (0 < abs(k)) or not (k * k < x):
            problems.append(f"n={row['n']}: |k| < sqrt(x) fails")
        # y must be the nearest integer to x^{3/2}
        s = isqrt(x**3)
        if y not in (s, s + 1):
            problems.append(f"n={row['n']}: y={y} is not a nearest integer to x^(3/2) (isqrt={s})")
        # ratio, computed exactly as a float from exact integers
        r = math.sqrt(x) / abs(k)
        if abs(r - row["r_pub"]) > 2e-5 * max(1.0, r):
            problems.append(f"n={row['n']}: r={r:.6f} but csv says {row['r_pub']}")
        # gcd
        g = math.gcd(x, y)
        out.append(dict(row, r=r, gcd=g, r_pub=row["r_pub"]))
    return out, problems


def counting(rows):
    """N(X) = #{good examples with x <= X} versus the random-model prediction ln X."""
    print("\n=== counting function vs ln X (random model) ===")
    print(f"{'X':>8} {'N(X) exact':>11} {'ln X':>8} {'N/ln X':>8}")
    for e in (6, 7, 8, 9, 12, 15, 18, 21, 24, 27, 29, 32, 36, 39, 42, 45):
        X = 10**e
        n = sum(1 for r in rows if r["x"] <= X and "not complete" not in r["range"])
        # the last row is beyond 10^45; only count rows marked complete
        print(f"1e{e:<6} {n:>11} {math.log(X):>8.2f} {n/math.log(X):>8.3f}")


def records(rows):
    print("\n=== record values of r, in order of x ===")
    best = 0.0
    for r in rows:
        if r["r"] > best:
            best = r["r"]
            print(f"  x = {r['x']}  (10^{math.log10(r['x']):.2f})  r = {r['r']:.4f}  |k| = {abs(r['k'])}")


def summary(rows):
    print("\n=== summary ===")
    n_complete = sum(1 for r in rows if "not complete" not in r["range"])
    print(f"rows: {len(rows)}  ({n_complete} complete below 10^45, {len(rows) - n_complete} above)")
    print(f"max r    : {max(r['r'] for r in rows):.4f}  at x = {max(rows, key=lambda t: t['r'])['x']}")
    print(f"min |k|  : {min(abs(r['k']) for r in rows)}")
    print(f"non-coprime (gcd>1): {[r['x'] for r in rows if r['gcd'] > 1][:5]}")
    print(f"log10 of largest x: {math.log10(max(r['x'] for r in rows)):.3f}")


def nearest_square_gap(rows):
    """Every good example sits close to a perfect square: x = n^2 + a.  How close?"""
    print("\n=== distance to the nearest square ===")
    print(f"{'x':>10} {'n=isqrt(x)':>10} {'a=x-n^2':>9} {'a/n':>8}")
    for r in rows[:12]:
        x = r["x"]
        n = isqrt(x)
        a = x - n * n
        print(f"{x:>10} {n:>10} {a:>9} {a/n:>8.3f}")


if __name__ == "__main__":
    rows = load_rows()
    checked, problems = verify(rows)
    print("=== exact verification of the published table ===")
    if problems:
        print("PROBLEMS:")
        for p in problems:
            print("  !!", p)
        sys.exit(1)
    print(f"all {len(checked)} rows verified: x^3 - y^2 = k exactly, 0 < |k| < sqrt(x), y nearest to x^(3/2).")
    summary(checked)
    counting(checked)
    records(checked)
    nearest_square_gap(checked)
