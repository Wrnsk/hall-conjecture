# AI disclosure

This repository was produced in a human–AI collaboration. This file states exactly what
was done by the AI, what was checked independently, and what was not.

## Who did what

* **Human (repository owner).** Chose the subject and the direction, decided to work on
  the Danilov–Elkies family, decided to publish, reviewed the output, and is responsible
  for the content.
* **AI agent.** A DeepSeek-based coding agent running in the DeepSeek Harness (DSH),
  session of 2026-11-28. It did the literature search, wrote all Python and Lean code,
  ran the computations, and drafted the prose (including this file).

No other AI systems were involved in producing this repository.

## What was checked mechanically

These claims are backed by code in this repository and can be re-run:

* **The 79-row dataset.** Every row is re-checked from scratch: `x³ − y² = k` exactly,
  `0 < |k| < √x`, `y` is a nearest integer to `x^{3/2}`, and the published `r` matches
  (`python/analysis.py`).
* **The exhaustive search to `10^8`.** Independent of the dataset; reproduces the 9
  known examples and finds no others (`python/search.py`).
* **The Lean file.** `lean/Hall.lean` is checked by Lean's kernel. It contains 8
  theorems. The check is not decorative: appending a false statement makes Lean fail.
* **The family limit.** The convergence of `|k|/√x` to `54/(25√5)` is computed with exact
  rational arithmetic (`fractions.Fraction`) to more than 58 digits, and the error is
  observed to decay geometrically with ratio `L(30) = 1860498` (`python/families.py`).

## What was *not* checked

Be careful with the following. They are plausible but unverified.

1. **Literature claims.** Statements about what Danilov, Elkies, Davenport, Aanderaa–
   Kristiansen–Ruud, or Griffith proved were taken from secondary sources reachable on
   the web (Wikipedia, arXiv preprints, survey slides, OEIS, Zenodo). The original
   papers were not consulted. In particular, attributions and constants may be
   imprecise.
2. **The heuristic model.** "`N(X) ≈ 0.75 ln X`" and "the probability of no new record
   is ≈ 24%" are consequences of assuming `‖x^{3/2}‖` is equidistributed. That assumption
   is *not* proved here (and equidistribution of `x^{3/2}` is itself not known).
3. **The limit constant.** `r → 25√5/54` is verified numerically to high precision, not
   proved. The claimed geometric rate is an observation over `n ≤ 10`.
4. **The "no other family" statement.** It is the output of a deliberately crude scan
   (`x = a·s² + b` with `a ≤ 30`, `|b| ≤ 30`). It is not a systematic search over
   Pell-type families and should not be read as one.
5. **The elementary reduction lemma** used to interpret `certificate_1e6` is stated in a
   comment but not formalised.

## Known failure modes of the AI part

The agent can produce confident, well-formatted, and wrong text. In particular it may
misattribute results, misquote constants, or silently strengthen a theorem. The
mechanical checks above are the only defence offered here, and they cover arithmetic
and formal statements only — not the prose and not the literature.

## Third-party data, itself AI-assisted

`data/hall_good_examples.csv` comes from a 2026 Zenodo release whose own README states
that the algorithm, implementation, computation, audit and literature checks were
carried out by AI systems (Anthropic Claude and OpenAI Codex) under the direction of the
author. That dataset is redistributed here unchanged, under CC BY 4.0, with attribution
to H. Griffith. Its correctness is *not* guaranteed by this repository: only the 79 rows
it contains were re-verified here, not the completeness claim for `x < 10^45`.

## How to check this repository yourself

1. Run the four Python scripts; compare with the tables in the README.
2. Compile `lean/Hall.lean` with a Lean 4 toolchain; then try to break it.
3. Pick any literature claim and check it against the original paper.
4. Use `docs/REVIEW_PROMPT.md` to run an independent adversarial review with another
   model — keeping in mind that an LLM review is weak evidence compared to Lean and to
   independent recomputation.
