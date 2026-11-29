#!/usr/bin/env python3
"""
The Danilov-Elkies family: exact structure, exact limit constant, and a test for
other families in the published data.

Everything is computed with exact integer / rational arithmetic (`fractions.Fraction`);
`decimal` is used only to print a square root.

Results, all re-checked below:

  * x_n = (14 + 12*sgn*L(30n-15) + L(60n-30))/20 is an integer, and
        x_n = 5 s_n^2 - 1,      s_n = (L(30n-15) + 6*sgn)/10,
    where sgn = (-1)^(n+1)  (checked for n = 1..25);
  * every x_n is a good example;
  * Elkies' identity (ANTS-IV 2000, eq. (37)) -- verified here, degree <= 6 both
    sides -- gives at once
        1/r_n^2 = k_n^2/x_n --> 2916/3125 = 54^2/5^5,
    i.e. |k|/sqrt(x) --> 54/(25*sqrt(5)) and r --> 25*sqrt(5)/54;
  * in terms of s the integrality condition is the negative Pell equation
        (5s+3)^2 - 125 w^2 = -1;
  * no second family shows up as repeated values of r, nor as a quadratic shape
    x = a s^2 + b shared by three or more published examples.
"""
import csv
import math
from decimal import Decimal, getcontext
from fractions import Fraction
from pathlib import Path

getcontext().prec = 120
ROOT = Path(__file__).resolve().parent.parent
CSV = ROOT / "data" / "hall_good_examples.csv"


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


# --- Elkies (2000), identity (37) -------------------------------------------
def X(t: int) -> int:
    return 5 ** 5 * t * t - 3000 * t + 719


def A(t: int) -> int:
    return 5 ** 3 * t * t - 114 * t + 26


def B(t: int) -> int:
    return 5 ** 6 * t * t - 5 ** 3 * 123 * t + 3781


def identity_lhs(t: int) -> int:
    return X(t) ** 3 - A(t) * B(t) ** 2


def identity_rhs(t: int) -> int:
    return 27 * (2 * t - 1)


def main():
    print("=== 1. structure of the family (n = 1..25) ===")
    print(f"{'n':>2} {'digits of x':>11} {'x = 5s^2-1':>11} {'s = (L+6sgn)/10':>16} {'good example':>12}")
    maxdigits = 0
    for n in range(1, 26):
        x, s, y, k = family(n)
        ok_shape = (5 * s * s - 1 == x)
        sgn = 1 if n % 2 == 1 else -1
        ok_s = (s == (lucas(30 * n - 15) + 6 * sgn) // 10)
        ok_good = 0 < abs(k) and k * k < x
        maxdigits = max(maxdigits, len(str(x)))
        assert ok_shape and ok_s and ok_good, n
        if n <= 4 or n == 25:
            print(f"{n:>2} {len(str(x)):>11} {str(ok_shape):>11} {str(ok_s):>16} {str(ok_good):>12}")
    print(f"  ... all 25 checked; largest x has {maxdigits} digits")

    print("\n=== 2. exact convergence to 1/r^2 = 2916/3125 = 54^2/5^5 ===")
    print("   (the deviation below is an exact rational, not a float)")
    prev = None
    for n in range(1, 13):
        x, s, y, k = family(n)
        err = abs(Fraction(k * k, x) - Fraction(2916, 3125))
        zeros = 0
        e = err
        while e < Fraction(1, 10):
            e *= 10
            zeros += 1
        ratio = "" if prev is None else f"   previous/this = {float(Fraction(prev, err)):.1f}"
        print(f"  n = {n:>2}: |k^2/x - 2916/3125| < 1e-{zeros}{ratio}")
        prev = err
    print(f"  deviation ratio tends to L(30) = {lucas(30)}; equality is only asymptotic.")

    print("\n=== 3. the identity behind the family (Elkies 2000, eq. (37)) ===")
    print("   X(t)^3 - A(t)*B(t)^2 = 27(2t-1)  for every integer t,")
    print("   X = 5^5 t^2 - 3000t + 719,  A = 5^3 t^2 - 114t + 26,")
    print("   B = 5^6 t^2 - 5^3*123 t + 3781.")
    pts = [-5, -2, -1, 0, 1, 2, 3, 7, 100, 10 ** 6]
    bad = [t for t in pts if identity_lhs(t) != identity_rhs(t)]
    print(f"   checked exactly at t = {pts}: {'all hold' if not bad else bad}")
    print("   both sides are polynomials of degree <= 6 (deg X^3 = 6, deg A*B^2 = 6),")
    print("   so equality at 7 distinct points is an identity.")

    # The same identity is Danilov's 1984 letter, eq. (1), in other variables.
    def danilov1984(u):
        return (u * u + 4 * u - 1) ** 3 - ((u + 5) ** 2 + 1) * (u * u + u - 1) ** 2

    bad2 = [t for t in pts if danilov1984(u := 125 * t - 62) != 54 * u - 27]
    subst_ok = all(
        (125 * t - 62) ** 2 + 4 * (125 * t - 62) - 1 == 5 * X(t)
        and ((125 * t - 62) + 5) ** 2 + 1 == 125 * A(t)
        and (125 * t - 62) ** 2 + (125 * t - 62) - 1 == B(t)
        for t in pts
    )
    print(f"   Danilov (1984), identity (1): (u^2+4u-1)^3 - [(u+5)^2+1](u^2+u-1)^2 = 54u-27")
    print(f"     checked at u = 125t-62 for the same t: {'all hold' if not bad2 else bad2}")
    print(f"     and the substitution maps it to (37): {subst_ok}")

    print("\n   Consequence.  If A(t) is a perfect square, w^2 = A(t), then")
    print("   (x, y) = (X(t), w*B(t)) is integral and  |k| = 27|2t-1|, so")
    print("        |k|/sqrt(x) = 27|2t-1| / sqrt(5^5 t^2 - 3000t + 719)  -->  54/(25*sqrt(5)).")
    print(f"   54/(25*sqrt(5)) = {Decimal(54) / (Decimal(25) * Decimal(5).sqrt()):.20f}")
    print(f"   r_inf = 25*sqrt(5)/54 = {Decimal(25) * Decimal(5).sqrt() / 54:.20f}")

    print("\n=== 4. the family as a negative Pell equation ===")
    print("   x = 5s^2 - 1 with s = 25t - 12, and A(t) = (5s^2 + 6s + 2)/25, so")
    print("   A(t) is a perfect square  <=>  (5s+3)^2 - 125 w^2 = -1  is solvable.")
    for t in (-5, 0, 3, -34):
        s = 25 * t - 12
        a = A(t)
        w = math.isqrt(a)
        ok = w * w == a
        extra = f", w = {w}, (5s+3)^2 - 125w^2 = {(5*s+3)**2 - 125*w*w}" if ok else ""
        print(f"     t = {t:>4}: s = {s:>7}, A = {a:>12}, square? {ok}{extra}")

    print("\n=== 5. is there a second family in the published data? ===")
    rows = []
    with open(CSV, newline="", encoding="utf-8") as f:
        for rec in csv.DictReader(f):
            if "not complete" in rec["range"]:
                continue
            rows.append((int(rec["x"]), float(rec["r"])))
    print(f"  {len(rows)} examples complete below 10^45")
    seen = {}
    for x, r in rows:
        seen.setdefault(round(r, 6), []).append(x)
    dup = {r: xs for r, xs in seen.items() if len(xs) > 1}
    print("  repeated values of r (rounded to 6 digits):")
    for r, xs in dup.items():
        print(f"    r = {r}:  {len(xs)} examples, smallest x = {min(xs)}")
    if not dup:
        print("    none")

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
    print("\n  quadratic shapes x = a*s^2 + b (a <= 30, |b| <= 30) shared by >= 3 examples:")
    for (a, b), xs in sorted(promising.items(), key=lambda t: -len(t[1])):
        print(f"    x = {a}*s^2 + ({b}):  {len(xs)} examples")
    print("  (the scan is crude and is not a systematic search over Pell families)")


if __name__ == "__main__":
    main()
