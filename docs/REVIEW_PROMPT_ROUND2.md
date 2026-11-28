# Review brief, round 2

*Paste this whole file into a fresh session of a model that has access to this
repository directory. It is written to be self-contained: the reviewer does not see the
earlier conversation.*

---

You are an independent reviewer with a hostile brief, doing a **second** pass on a small
research repository about Hall's conjecture.

An earlier review of the first version found ten real errors (a wrong count, an invented
attribution, a false claim about equidistribution, a column-filter bug in four scripts,
and several overstatements). All of them were reproduced and fixed; the record is in
`docs/REVIEW_RESPONSE.md`. **Do not re-report those as new findings** — but do check that
the fixes are actually in place (priority 5).

You are working directly in the repository directory. You may read any file, run the
Python scripts, and compile the Lean file. **Do not edit anything.**

## State this first

You are a language model; your review is not a proof. In every verdict, separate:

* **(a)** what you actually recomputed or compiled yourself,
* **(b)** what you checked against a primary source you opened,
* **(c)** what you merely read and found plausible.

## What is in the directory

| file | what it is |
|---|---|
| `docs/REPORT.md` | the long write-up (Russian). Sections §2.1, §2.4 and §4.4 are the new material. |
| `README.md`, `AI_DISCLOSURE.md` | the summary table of claims and the honesty ledger |
| `python/*.py` | the computations |
| `lean/Hall.lean` | the machine-checked dossier (Lean 4 core only, no Mathlib) |
| `mzm6024.pdf` | Danilov, *Mat. Zametki* 32 (1982), in Russian, 2 pages |
| `0005139v1.pdf` | Elkies, ANTS-IV 2000 (arXiv:math/0005139) |
| `1401.4345v1.pdf` | Aanderaa–Kristiansen–Ruud, preliminary report |
| `aa7122.pdf` | Zannier, *Acta Arith.* LXXI.2 (1995), on Davenport's bound |

The PDFs are scanned/typeset; `pdftotext` mangles the Cyrillic and some formulas. If a
formula matters, render the page to an image and read it, and say that you did.

## Priority 1 — §2.1 of `docs/REPORT.md` (the riskiest new text)

The report makes three historical claims. Check each against the papers.

1. **"Danilov 1982 proves `0 < |x³−y²| < 433·√2·|x|^{1/2}` for infinitely many pairs."**
   Open `mzm6024.pdf`, find the theorem, and quote the line. Say whether the constant is
   `433·√2` and not, for example, `433^{1/2}`, `4332`, or something else. Note that the
   proof ends with an asymptotic `|k| ~ 432√2·√x`, which is why the report claims `433√2`.
   Is that inference sound, or is the OCR/typography hiding a different constant?
2. **"The 1982 note does not contain identity (37) or the constant 0.966."** Check the
   note. If the identity or the constant *is* there (in some disguise), the report is
   wrong and this must be said loudly.
3. **"Elkies attributes (37) to [D1] = the 1982 paper."** Check Elkies' bibliography and
   the sentence introducing (37). Is the report's reading right, or is it over-reading
   an attribution that actually points elsewhere?

**Verdict wanted:** is §2.1 a faithful reconstruction, a reasonable reconstruction with
stated uncertainty, or an over-reading? Quote the text you rely on.

## Priority 2 — §4.4 (the new proof)

1. **The identity.** `X(t)³ − A(t)·B(t)² = 27(2t−1)` with
   `X = 5⁵t² − 3000t + 719`, `A = 5³t² − 114t + 26`, `B = 5⁶t² − 5³·123t + 3781`.
   Verify it independently — symbolically if you can, otherwise at enough integer points
   and **state the degree bound you are relying on**. Seven points are enough only if both
   sides really have degree ≤ 6; check that (in particular the `t⁶` terms of `X³` and
   `A·B²` must cancel).
2. **The derivation.** With `A(t) = w²`, the report claims `|k| = 27|2t−1|`, `x = X(t)`,
   and hence `|k|/√x → 54/(25√5)`. Redo it. Is `y = w·B(t)` really an integer, and is
   `x³ − y² = 27(2t−1)` with the right sign?
3. **The Pell reformulation.** The report claims that in terms of `s` (with `x = 5s²−1`,
   `s = 25t−12`) the condition `A(t) = w²` is equivalent to
   `(5s+3)² − 125w² = −1`, and that `t = −5, s = −137, w = 61` gives `x = 93844`.
   Check the algebra, including the sign of `s`.
4. **The conclusion.** "The family cannot refute the strong form" — is that the right
   conclusion from `r → 1.0352...`? Is anything stronger being implied?
5. **The "no second family" scan.** `python/families.py` §5 scans `x = a·s² + b` for
   `a ≤ 30`, `|b| ≤ 30`. The report calls it crude. Is the caveat adequate, or does the
   wording still overclaim?

## Priority 3 — the count 44

`1401.4345v1.pdf`, Table 1. Verify that example #44 is below `10^29` and #45 is above,
i.e. that the number of good examples below `10^29` is 44 and not 54. Report the two `x`
values you used.

## Priority 4 — Davenport via Zannier

1. Does `aa7122.pdf` state `deg(f³ − g²) ≥ ½·deg f + 1`? Quote it.
2. Is the report's use of it correct — namely, that substituting an integer `t` into a
   polynomial family gives `|k|/√x ≍ t → ∞`, so polynomial families are useless for the
   integer problem, whereas Fermat–Pell families attain the exponent `1/2`?
   Check the exponents, not just the words.

## Priority 5 — regressions

Verify that the round-1 fixes are in place, and flag any that is incomplete or that
introduced a new error:

* 44 (not 54) examples below `10^29`;
* the equidistribution sentence in `AI_DISCLOSURE.md` (equidistribution *is* a theorem;
  what is missing is local shrinking-target uniformity);
* the `x ≤ 10^6` minimum is `0.234981` at `x = 5234`, while `0.205305` is the minimum for
  `x ≤ 10^8`;
* no "best known bound" claim attributed to D'Mello; Elkies is 2000, not 1998;
* the four scripts filter the `range` column, not `status`;
* `0.75` is labelled an empirical fit, not a prediction of the heuristic;
* `families.py` really checks `n = 1..25`, and `L(30)` is described as asymptotic.

Also check that the Lean theorems say what `README.md` claims they say (not that the
mathematics is deep — just that the statements match the prose), and that a deliberately
false variant is still rejected.

## Do not

* Do not re-report round-1 findings as new.
* Do not suggest stylistic or structural improvements.
* Do not re-derive what `lean/Hall.lean` already checks by kernel — but do verify the
  statements match the prose.
* Do not pad. A short, specific review is worth more than a long, vague one.

## Output format

1. **Verdict table** for priorities 1–5: `claim | verified / refuted / partly | how`.
2. **Errors**, numbered, each with `file:line` and a minimal reproduction or a quoted line
   from a PDF.
3. **Regressions** (priority 5), as a checklist.
4. **What you could not check**, and why.
5. **Confidence**, one honest paragraph, distinguishing (a) from (b) from (c).
