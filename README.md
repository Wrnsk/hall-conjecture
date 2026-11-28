# Hall's conjecture — an exploration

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
| All 79 published "good examples" (`0 < |x³−y²| < √x`, complete for `x < 10^45`) re-verified from scratch | exact integer arithmetic, `python/analysis.py` |
| Exhaustive search for `2 ≤ x ≤ 10^8`: exactly the 9 examples already in the literature; `min |x³−y²|/√x = 0.205305` at `x = 28187351` | `python/search.py` |
| Hall's own constant `C = 1/5` holds up to `10^8` (with 2.6% to spare) and dies at `x = 5853886516781223`, where `r = 46.6005` | `python/search.py`, `lean/Hall.lean` |
| Counting function `N(X)` grows like `c·ln X` with `c ≈ 0.75`, as the equidistribution heuristic predicts | `python/empirics.py` |
| The absence of a record since 1998 is *not* evidence for boundedness: under the same heuristic the probability is ≈ 24% | `python/empirics.py` |
| The Danilov–Elkies family is `x = 5s² − 1` with `s = (L(30n−15) + 6(−1)^{n+1})/10`; along it `|k|/√x → 54/(25√5)` and `r → 25√5/54 = 1.035216656...`, so the family cannot disprove the strong form | `python/families.py`, exact rationals |
| No second parametric family is visible: the only shape shared by ≥ 3 published examples is `x = 5s² − 1` | `python/families.py` |
| A machine-checked Lean 4 dossier: 8 theorems, no Mathlib, compiles in ~9 s | `lean/Hall.lean` |

The Lean file proves, among other things, that `C = 1/5` and `C = 1/46` both fail
(counterexample: Elkies 1998), that `C = 1/47` is consistent with all 79 published
examples, and a finite arithmetic certificate for `x ≤ 10^6`.

## Layout

```
data/     published dataset (79 rows) and the log of the 10^8 search
python/   analysis.py, search.py, empirics.py, families.py, plot.py
lean/     Hall.lean            (Lean 4 core only, no Mathlib)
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

* No proof, disproof, or partial result about Hall's conjecture.
* No improvement of Elkies' counting bound `O(√X log X)`.
* The "`N(X) ≈ 0.75·ln X`" and "24%" figures come from a **heuristic model**
  (uniform distribution of `‖x^{3/2}‖`), not from a theorem.
* The limit `54/(25√5)` is verified numerically to > 58 digits with exact rational
  arithmetic, not proved.
* Literature statements were taken from secondary sources (Wikipedia, arXiv preprints,
  survey slides, OEIS). They were not independently checked against the original papers.
* No general finite verification in Lean: `certificate_1e6` checks the two candidate
  squares for every `x ≤ 10^6`, but the elementary reduction lemma that turns this into
  a statement about *all* `y` is not formalised (it is one paragraph of monotonicity
  and ring bookkeeping, much easier with Mathlib).

## License

* Text, data, figures: [CC BY 4.0](LICENSE).
* Code (`python/`, `lean/`): [MIT](LICENSE-CODE).

## AI disclosure

See [`AI_DISCLOSURE.md`](AI_DISCLOSURE.md). Short version: an AI agent wrote most of
the code and prose; a human chose the direction and is responsible for the content.
Everything machine-checkable was machine-checked; everything else is flagged.
