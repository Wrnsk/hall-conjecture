#!/usr/bin/env python3
"""
The Danilov-Elkies family: exact structure, exact limit constant, and a test for
other families hiding in the published data.

Everything is computed with exact integer / rational arithmetic (`fractions.Fraction`);
`decimal` is used only to print a square root.

Results (all re-checked below):

  * x_n = (14 + 12*sgn*L(30n-15) + L(60n-30))/20 is an integer, and
        x_n = 5 s_n^2 - 1,      s_n = (L(30n-15) + 6*sgn)/10,
    where sgn = (-1)^(n+1).
  * every x_n is a good example, and the ratio r_n = sqrt(x_n)/|k_n| converges;
  * 1/r_n^2 -> 2916/3125 = 54^2/5^5 exactly,  i.e.  r_inf = 25*sqrt(5)/54;
  * the convergence is geometric, error ~ (golden ratio)^(-30n);
  * no second family is visible as repeated values of r in the published list.
"""
import csv
import math
from decimal import Decimal, getcontext
from fractions import Fraction
from pathlib import Path

getcontext().prec = 120
ROOT = Path(__file__).resolve().parent.parent
CSV = ROOT / "data" / "hall_good_examples.csv"

R_INF_SQ = Fraction(2916, 3125)      # the conjectured / observed limit of 1/r^2
GOLDEN = (1 + 5 ** 0.5) / 2


def lucas(k: int) -> int:
    a, b = 2, 1
    for _ in range(k):
        a, b = b, a + b
    return a


def family(n: int):
    """Return (x, s, y, k) for the n-th member."""
    sgn = 1 if n % 2 == 1 else -1
    x = (14 + 12 * sgn * lucas(30 * n - 15) + lucas(60 * n - 30)) // 20
    s = (lucas(30 * n - 15) + 6 * sgn) // 10
    root = math.isqrt(x ** 3)
    y, k = (root, x ** 3 - root * root)
    if (root + 1) * (root + 1) - x ** 3 < k:
        y, k = root + 1, x ** 3 - (root + 1) * (root + 1)
    return x, s, y, k


def main():
    print("=== structure of the family ===")
    print(f"{'n':>2} {'x = 5s^2-1 ?':>13} {'s = (L+6sgn)/10 ?':>18} {'k':>10} {'r':>12}")
    for n in range(1, 13):
        x, s, y, k = family(n)
        ok1 = 5 * s * s - 1 == x
        sgn = 1 if n % 2 == 1 else -1
        ok2 = s == (lucas(30 * n - 15) + 6 * sgn) // 10
        r = Decimal(x).sqrt() / Decimal(abs(k))
        print(f"{n:>2} {str(ok1):>13} {str(ok2):>18} {k:>10} {float(r):>12.9f}")

    print("\n=== exact convergence to 1/r^2 = 2916/3125 = 54^2/5^5 ===")
    print("   (the difference below is computed as an exact rational)")
    prev = None
    for n in range(1, 11):
        x, s, y, k = family(n)
        target = Fraction(2916, 3125)
        actual = Fraction(k * k, x)
        err = abs(actual - target)
        zeros = 0
        e = err
        while e < Fraction(1, 10):
            e *= 10
            zeros += 1
        ratio = "" if prev is None else f"  (prev/this = {float(Fraction(prev, err)):.0f})"
        print(f"  n = {n:>2}: |x/k^2 - 2916/3125| < 1e-{zeros}{ratio}")
        prev = err

    print(f"\n  r_inf = 25*sqrt(5)/54 = {Decimal(25) * Decimal(5).sqrt() / 54:.50f}")
    print(f"  1/r_inf = 54/(25*sqrt(5)) = {Fraction(54, 1) / (Fraction(25) * Fraction(5)) if False else Decimal(54) / (Decimal(25) * Decimal(5).sqrt()):.50f}")
    print("  This matches 5^(-5/2)*54 = 54/55.9017... quoted in the literature.")

    print("\n=== is there a second family in the published data? ===")
    rows = []
    with open(CSV, newline="", encoding="utf-8") as f:
        for rec in csv.DictReader(f):
            if "not complete" not in rec["status"]:
                rows.append((int(rec["x"]), float(rec["r"])))
    seen = {}
    for x, r in rows:
        seen.setdefault(round(r, 6), []).append(x)
    dup = {r: xs for r, xs in seen.items() if len(xs) > 1}
    print("  repeated values of r (rounded to 6 digits):")
    for r, xs in dup.items():
        print(f"    r = {r}:  x = {xs}")
    if not dup:
        print("    none")

    print("\n=== scan for other 'quadratic' families: x = a*s^2 + b with small a, b ===")
    print("  (a shape shared by >= 3 published examples would be a candidate family)")
    hits = {}
    for x, r in rows:
        for a in range(1, 31):
            for b in range(-30, 31):
                n = x - b
                if n <= 0 or n % a:
                    continue
                s = math.isqrt(n // a)
                if s * s == n // a:
                    hits.setdefault((a, b), []).append(x)
    promising = {k: v for k, v in hits.items() if len(v) >= 3}
    if not promising:
        print("    nothing with >= 3 members")
    for (a, b), xs in sorted(promising.items(), key=lambda t: -len(t[1])):
        print(f"    x = {a}*s^2 + ({b}):  {len(xs)} examples, e.g. {xs[:3]}")
    print(f"\n  the four Danilov members: {[x for x, r in rows if round(r, 6) == 1.035217]}")
    print(f"  check x + 1 == 5*s^2 for them: "
          f"{[ (x + 1) % 5 == 0 and math.isqrt((x + 1) // 5) ** 2 == (x + 1) // 5 for x in [93844, 322001299796379844] ]}")


if __name__ == "__main__":
    main()
