# AI disclosure

This repository was produced in a human–AI collaboration. This file states exactly what
was done by the AI, what was checked independently, and what was not.

## Who did what

* **Human (repository owner).** Chose the subject and the direction, decided to work on
  the Danilov–Elkies family, decided to publish, obtained the two primary sources
  (Danilov 1982, Elkies 2000), commissioned an independent adversarial review, reviewed
  the output, and is responsible for the content.
* **AI agent.** A DeepSeek-based coding agent running in the DeepSeek Harness (DSH),
  session of 2026-11-28. It did the literature search, wrote all Python and Lean code,
  ran the computations, and drafted the prose (including this file).
* **Second AI (reviewer).** A different model, given only the repository and the prompt
  in `docs/REVIEW_PROMPT.md`, produced an adversarial review. Its findings, and what was
  done about each of them, are recorded in `docs/REVIEW_RESPONSE.md`.

No other AI systems were involved in producing this repository.

## What was checked mechanically

These claims are backed by code in this repository and can be re-run:

* **The 79-row dataset.** Every row is re-checked from scratch: `x³ − y² = k` exactly,
  `0 < |k| < √x`, `y` is a nearest integer to `x^{3/2}`, and the published `r` matches
  (`python/analysis.py`).
* **The exhaustive search to `10^8`.** Independent of the dataset; reproduces the 9
  known examples and finds no others (`python/search.py`).
* **The Lean files.** `lean/Hall.lean` is checked by Lean's kernel and uses only the
  core library. `lean/HallMathlib.lean` is checked by Lean 4.37.0-rc1 against Mathlib
  revision `8db25d8`; it imports only three Mathlib modules (`Ring`, `Linarith`,
  `Analysis.SpecialFunctions.Pow.Real`). It contains 9 theorems, including
  `candidate_int` (the elementary reduction that was the stated gap in the first
  version), `hall_C_one_fifth_small` (Hall's `C = 1/5` for every `x ≤ 10^6`, with no
  unformalised step) and `family_ratio_tendsto` (the limit `54/(25√5)` along the
  family). The checks are not decorative: appending a false statement makes Lean fail.
* **The family limit.** `python/families.py` checks the Elkies identity (37) exactly at
  ten integer points; both sides are polynomials of degree ≤ 6, so seven points already
  force the identity, and the limit `|k|/√x → 54/(25√5)` then follows from the identity
  rather than from numerics. Separately, the rational deviation
  `|k_n²/x_n − 54²/5⁵|` is computed exactly and is `< 10^{-58}` at `n = 10`.

## What was *not* checked

Be careful with the following. They are plausible but unverified.

1. **Literature.** Danilov 1982, Danilov 1984 (the "letter to the editor", read from
   page renders), Elkies 2000, the AKR preliminary report (arXiv:1401.4345) and
   Zannier 1995 were read in the original. The published Math. Comp. version of AKR,
   Davenport 1965 itself, and Griffith's method paper were **not** read; statements
   resting on them come from secondary sources. In particular, Davenport's bound is
   quoted from Zannier's Acta Arithmetica paper, which states it verbatim on its first
   page. Two attempts to reach further primary sources failed: the *Collected Works of
   Harold Davenport* scan at archive.org is access-restricted (the OCR text returns 401),
   and the full text of AKR behind `hdl.handle.net/11250/4044010` resolves to a
   JavaScript archive (`nva.sikt.no`) from which the PDF could not be retrieved.
2. **The heuristic model.** `N(X) ≈ c·ln X` is a heuristic; the empirical fit gives
   `c ≈ 0.75` while the model itself gives `c = 1`. The "probability of no new record
   ≈ 24%" is a consequence of the model only.
3. **What the model needs is not equidistribution.** `{n^α}` *is* uniformly distributed
   mod 1 for non-integer `α > 0` (Fejér, Csillag — a theorem). What the heuristic needs
   is much stronger: a local, shrinking-target statement about `‖x^{3/2}‖ < 1/(2tx)`
   with independence across `x`. That is not known, and the model is structurally false
   at `x = n²`, where `‖x^{3/2}‖ = 0` exactly.
4. **The "no other family" statement.** It is the output of a deliberately crude scan
   (`x = a·s² + b` with `a ≤ 30`, `|b| ≤ 30`). It is not a systematic search over
   Pell-type families and should not be read as one.
5. **The elementary reduction lemma** used to interpret `certificate_1e6` is stated in a
   comment but not formalised.

## Known failure modes of the AI part

The agent can produce confident, well-formatted, and wrong text. In particular it may
misattribute results, misquote constants, or silently strengthen a theorem. This is not
hypothetical: the first version of this repository had a wrong count (54 instead of 44
examples below `10^29`), an invented attribution ("according to D'Mello's survey"),
a wrong claim that equidistribution of `x^{3/2}` is unknown, a statement about the
`x ≤ 10^6` range that quoted a value attained at `x = 2.8·10^7`, and a column-filter bug
that made four scripts include a row they meant to exclude. All were found by the
independent review and are documented in `docs/REVIEW_RESPONSE.md`.

The second review round found two more, in the *rewritten* §2.1: it claimed that
Danilov's 1982 construction "really gives `432√2`" (it gives `216√2`; the printed (9)
has a factor-2 slip that Danilov himself corrected in 1984), and it explained the sharp
constant `0.966` as an unstated method behind Elkies' identity, when in fact both the
identity and the constant are stated in Danilov's 1984 letter. The evidence for the
second point was in a paper already in the repository (Zannier 1995, p. 108) — that is,
the mistake was not a lack of sources but a failure to read one that was already cited.

The mechanical checks above are the only defence offered here, and they cover arithmetic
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
4. Re-run the review with `docs/REVIEW_PROMPT.md` and compare with
   `docs/REVIEW_RESPONSE.md` — keeping in mind that an LLM review is weak evidence
   compared to Lean and to independent recomputation.
