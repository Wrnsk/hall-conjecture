# Hall's conjecture — an exploration

[![check](https://github.com/Wrnsk/hall-conjecture/actions/workflows/check.yml/badge.svg)](https://github.com/Wrnsk/hall-conjecture/actions/workflows/check.yml)

Hall's conjecture (M. Hall Jr., 1971) is about the gap between a perfect cube and a
perfect square: with `k = x³ − y²` and `r = √x / |k|`,

* **strong form:** there is `C > 0` with `|x³ − y²| > C√x` for all `x³ ≠ y²` (i.e. `r` bounded);
* **weak form:** for every `ε > 0` there is `C(ε)` with `|x³ − y²| > C(ε)·x^{1/2−ε}`.

Both are open. The weak form would follow from the abc conjecture; the strong form would
not, and is nowadays generally expected to be *false*.

> ## Status: this repository contains no new theorem about Hall's conjecture.
>
> It is a reproducible exploration: exact verification of the published data, an
> exhaustive search in a small range, an empirical test of the standard heuristic,
> a machine-checked Lean dossier of known facts, and an analysis of the one known
> infinite family. Please read [What is *not* here](#what-is-not-here) before citing
> anything from this repository.

The long-form write-up (in Russian) is [`docs/REPORT.md`](docs/REPORT.md).

## What is in here

| result | how it was obtained |
|---|---|
| All 79 rows of the published dataset (`0 < |x³−y²| < √x`; 78 of them complete below `10^45`, the last one above) re-verified from scratch | exact integer arithmetic, `python/analysis.py` |
| Exhaustive search for `2 ≤ x ≤ 10^8`: exactly the 9 examples already in the literature; `min |x³−y²|/√x = 0.205305` at `x = 28187351` (and `0.234981` at `x = 5234` for `x ≤ 10^6`) | `python/search.py` |
| Hall's own constant `C = 1/5` holds up to `10^8` (with 2.6% to spare) and dies at `x = 5853886516781223`, where `r = 46.6005` | `python/search.py`, `lean/Hall.lean` |
| `N(X)` is close to `c·ln X` with `c ≈ 0.75` (empirical fit; the equidistribution heuristic itself predicts `c = 1`) | `python/empirics.py` |
| The absence of a record since 1998 is *not* evidence for boundedness: under the heuristic the probability is ≈ 24% | `python/empirics.py` |
| The Danilov–Elkies family is `x = 5s² − 1` with `s = (L(30n−15) + 6(−1)^{n+1})/10`; along it `\|k\|/√x → 54/(25√5)` and `r → 25√5/54 = 1.035216656...`, so the family cannot disprove the strong form | `python/families.py`; the limit follows from Elkies' identity (37), not just from numerics |
| No second parametric family is visible: the only shape shared by ≥ 3 published examples is `x = 5s² − 1` | `python/families.py` |
| A machine-checked Lean 4 dossier, in two tiers: `Hall.lean` (core only, no Mathlib, 8 theorems, 10–20 s) and `HallMathlib.lean` (needs Mathlib; proves the Danilov–Elkies identity, the reduction lemma, the limit `54/(25√5)`, and **Hall's `C = 1/5` for all `x ≤ 10^6` with no gap**) | `lean/` |

The Lean file proves, among other things, that `C = 1/5` and `C = 1/46` both fail
(counterexample: Elkies' pair, announced 1998 and published in 2000), that `C = 1/47` is consistent with all 79 rows,
and a finite arithmetic certificate for `x ≤ 10^6`.

## Layout

```
data/     published dataset (79 rows) and the log of the 10^8 search
python/   analysis.py, search.py, empirics.py, families.py, plot.py
lean/     Hall.lean            (Lean 4 core only, no Mathlib)
          HallMathlib.lean     (needs Mathlib; see lean/README.md)
docs/     REPORT.md            long write-up, in Russian
          REVIEW_PROMPT.md     prompt for an independent adversarial review
figures/  hall_record.png
```

## Reproduce

No build system, no dependencies beyond Python 3 and (optionally) Pillow for the plot.

```
python python/analysis.py        # exact verification of the published table
python python/search.py 100000000  # exhaustive search, ~3 minutes
python python/empirics.py        # heuristic vs data
python python/families.py        # the Danilov-Elkies family
python python/plot.py            # needs Pillow; writes figures/hall_record.png
```

Lean (tested with 4.36.0, x86_64 Windows). The toolchain is *not* included in the
repository; install it from <https://lean-lang.org/> or download a release from
<https://github.com/leanprover/lean4/releases>.

```
lean --version
lean lean/Hall.lean
```

`Hall.lean` only imports the Lean core, so no `lake` project is needed. To convince
yourself that the checks are real, append a deliberately false statement (for example,
that `C = 1/5` passes for Elkies' pair) and watch Lean reject it.

## Data

`data/hall_good_examples.csv` is the published list of good examples: complete for
`x < 10^45`, from

> H. Griffith, *Good examples of Hall's conjecture: the complete list below 10^45 and
> 24 new examples*, Zenodo (2026), doi:[10.5281/zenodo.23870667](https://doi.org/10.5281/zenodo.23870667),
> CC BY 4.0.

It extends the complete list below `10^29` of

> S. Aanderaa, L. Kristiansen, H. K. Ruud, *Search for good examples of Hall's
> conjecture*, Math. Comp. 87 (2018), 2903–2914.

The dataset is redistributed here under its original licence (CC BY 4.0) with
attribution; see `AI_DISCLOSURE.md` for the part of that dataset that was itself
produced with AI assistance.

## What is *not* here

* No proof, disproof, or partial result about Hall's conjecture itself.
* No improvement of the counting bound `O(√X·log^{O(1)}X)` that follows from Elkies' algorithm.
* The `0.75` in "`N(X) ≈ 0.75·ln X`" is an **empirical fit**, not a prediction of the
  heuristic (which gives coefficient 1). The "24%" figure rests on the heuristic model
  (uniform `‖x^{3/2}‖`), not on a theorem.
* The limit `54/(25√5)` along the family is *derived* from Elkies' identity (37), and the
  identity is checked at ten integer points with the degree argument (both sides have
  degree ≤ 6, so seven points suffice). The rational deviation `|k²/x − 54²/5⁵| < 10^-58`
  is exact arithmetic; the limit value itself is irrational and is only printed.
* Literature: the two primary sources (Danilov 1982, Elkies 2000) were read for this
  version, but Aanderaa–Kristiansen–Ruud 2018, Davenport 1965 and Griffith's method
  paper were not. Claims resting only on Wikipedia or on a dataset README are flagged.
* Nothing here proves Hall's conjecture for *all* `x`: `hall_C_one_fifth_small` covers
  `x ≤ 10^6` only. The reduction lemma it uses is fully formalised, so the range could be
  extended by more computation, not by more mathematics.

An independent adversarial review of the first version found several real errors
(a wrong count, a wrong attribution, a column-filter bug in four scripts, and two
misleading sentences). All of them were reproduced and fixed; see
[`docs/REVIEW_RESPONSE.md`](docs/REVIEW_RESPONSE.md).

## License

* Text, data, figures: [CC BY 4.0](LICENSE).
* Code (`python/`, `lean/`): [MIT](LICENSE-CODE).

## AI disclosure

See [`AI_DISCLOSURE.md`](AI_DISCLOSURE.md). Short version: an AI agent wrote most of
the code and prose; a human chose the direction and is responsible for the content.
Everything machine-checkable was machine-checked; everything else is flagged.
