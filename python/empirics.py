#!/usr/bin/env python3
"""
What the 79 known good examples say about the strong form of Hall's conjecture.

The random (equidistribution) model
-----------------------------------
Write ||t|| for the distance from t to the nearest integer.  From
x^3 - y^2 = k with y the nearest integer to x^{3/2} one gets, exactly,

    |k| = 2 * f * x^{3/2} -+ f^2,      f = ||x^{3/2}||,

so the Hall ratio r = sqrt(x)/|k| is, to first order, r = 1/(2 f x).
If f were uniformly distributed on [0, 1/2], then

    #{x <= X : r > t}  ~  (ln X)/t ,

so: (a) the number of good examples (r > 1) below X should grow like ln X,
and (b) the record value of r below X should grow like ln X, i.e. WITHOUT BOUND.
Under the strong form of Hall's conjecture r would instead stay bounded.

This script checks (a) and (b) against the complete list of examples below 10^45.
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
            if "not complete" in rec["status"]:
                continue
            rows.append((int(rec["x"]), int(rec["y"]), int(rec["k"]), float(rec["r"])))
    rows.sort()
    return rows


def main():
    rows = load()
    print(f"{len(rows)} examples, complete for x < 10^45\n")

    print("(a) counting function vs the model ln X")
    print(f"{'X':>8} {'N(X)':>6} {'ln X':>7} {'N/ln X':>7}")
    for e in (6, 9, 12, 15, 18, 21, 24, 27, 29, 33, 36, 39, 42, 45):
        X = 10**e
        n = sum(1 for r in rows if r[0] <= X)
        print(f"1e{e:<6} {n:>6} {math.log(X):>7.1f} {n/math.log(X):>7.3f}")

    print("\n(b) record values of r and what the model expected")
    best, best_x = 0.0, None
    for x, y, k, r in rows:
        if r > best:
            best, best_x = r, x
            print(f"  new record r = {r:9.4f}  at x = {x}  (ln x = {math.log(x):.1f})")

    # how surprising is it that Elkies' 46.6005 was not beaten up to 10^45?
    t = 46.600494
    A, B = 10.0**16, 10.0**45
    lam = math.log(B / A) / t
    print(f"\nModel: expected number of examples with r > {t} in [10^16, 10^45] = {lam:.2f}")
    print(f"       P(no new record in that whole range) = exp(-{lam:.2f}) = {math.exp(-lam):.3f}")
    print("       => the absence of a new record is NOT evidence that r is bounded.")

    # what the strong form would predict vs what we see
    print("\nIf the strong form held with constant C, then r <= 1/C forever.")
    print(f"Currently 1/C > {max(r[3] for r in rows):.3f}, i.e. C < {1/max(r[3] for r in rows):.5f}.")
    print(f"Model median of max r below 10^45 is ln(10^45)/ln 2 = {math.log(10**45)/math.log(2):.0f}.")

    # exact small-range constant
    print("\nExhaustive check (search.py, all x <= 10^8):")
    print("  min |x^3-y^2|/sqrt(x) = 0.205305 at x = 28187351, k = -1090.")
    print("  So Hall's own C = 1/5 survives up to 10^8, with only 2.6% to spare.")


if __name__ == "__main__":
    main()
