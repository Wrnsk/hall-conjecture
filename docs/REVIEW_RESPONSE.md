# Response to the independent adversarial review

On 2026-11-28 a second model was given the repository and the prompt in
`docs/REVIEW_PROMPT.md`. Its review found ten numbered errors plus a list of
precision issues. This file records, item by item, what was reproduced, what was
fixed, and where the review itself was incomplete.

Everything below was re-checked by hand or by re-running code, not accepted on the
reviewer's word.

## Summary

| # | reviewer's finding | my verdict | action |
|---|---|---|---|
| E1 | "54 examples below `10^29`" is wrong; it is 44 | **confirmed** | fixed in `docs/REPORT.md` §2.3 |
| E2 | "equidistribution of `x^{3/2}` is not known" is false | **confirmed** — `{n^α}` is u.d. for non-integer `α>0` (Fejér, Csillag) | fixed in `AI_DISCLOSURE.md` |
| E3 | Lean comment quotes `0.2053` at `x = 28187351` for the range `x ≤ 10^6` | **confirmed** — `28187351 > 10^6`; the true minimum there is `0.234981` at `x = 5234` | fixed in `lean/Hall.lean` |
| E4 | D'Mello is not a survey and never says "best general bound"; the bound is from 2000, not 1998 | **confirmed** | fixed in `docs/REPORT.md` §2.3; attributions now cite Elkies 2000 directly |
| E5 | four scripts filter the `status` column instead of `range` | **confirmed** — real bug | fixed in `analysis.py`, `empirics.py`, `families.py`, `plot.py` |
| E6 | README "79 published, complete below `10^45`" is imprecise | **confirmed** (24 rows are marked `new`, 78 are below `10^45`) | fixed in `README.md` |
| E7 | `0.75` is an empirical fit, not what the heuristic predicts | **confirmed** — the model gives coefficient 1 | fixed in `README.md`, `AI_DISCLOSURE.md` |
| E8 | report claims `n = 1..25`, code did `1..12` / `1..10` | **confirmed** | code extended to 25; convergence loop kept at 12 and labelled |
| E9 | "ratio exactly `L(30)`" is wrong, it is asymptotic | **confirmed** | reworded |
| E10 | "therefore every family must be Pell-type" is a non sequitur | **confirmed** | reworded; now quotes Elkies' actual polynomial-vs-Fermat–Pell discussion |

## Details

**E1.** `data/hall_good_examples.csv` has 44 rows with `x < 10^29` and 78 with
`x < 10^45`. Since the list is complete below `10^45`, the AKR count below `10^29` is
44. The "54" is the total number of terms in OEIS A078933. My own table in the report
already said `N(10^29) = 44`, so the two statements contradicted each other and the
reviewer was right to flag the prose.

**E2.** The claim in `AI_DISCLOSURE.md` was wrong. Fejér's theorem (extended by
Csillag) gives uniform distribution of `{n^α}` mod 1 for every non-integer `α > 0`;
see Technau–Yesha, arXiv:2006.16629, which states it in the introduction. What the
heuristic actually needs is *local* uniformity with a shrinking target of length
`1/x`, plus independence across `x` — neither follows from equidistribution, and the
model is plainly wrong at `x = n²` (where `‖x^{3/2}‖ = 0`). The disclosure now says
this instead.

**E4.** I had written "according to D'Mello's survey, this is the best general bound
of this kind". D'Mello's paper is a research paper, not a survey, and does not make
that claim. Both were removed. The bound itself is now derived transparently: Elkies'
algorithm finds *all* solutions with `x ≤ X` in time `O(√X·log^{O(1)}X)`
(Elkies 2000, §1), so the number of solutions is bounded by that.

**E5.** Verified by reading the CSV header: the completeness note lives in the
`range` column, while `status` holds `new` / `published`. Fixing the filter changed
`empirics.py` from "79 examples" to "78", as it should be.

**E8/E9.** The reviewer is right that `families.py` did not reproduce the report's
`n = 1..25` claim. The loop now goes to 25 (and asserts the identities at every step),
and the geometric ratio is described as tending to `L(30)`, not equal to it.

**E10.** My sentence "therefore any family must be Pell-type" does not follow from
Davenport's theorem, which is about polynomial families. With the primary source in
hand the correct statement is sharper and better: Davenport rules out polynomial
families, and Elkies shows that Fermat–Pell families *do* attain the exponent `1/2`,
which is exactly why `1/2` is the end of the line. The report now says that.

## Where the review was incomplete or itself imprecise

* The reviewer used "the datum's `status`" and "the datum's `range`" correctly, but its
  E6 mixes two different issues (the count and the word "published"); the fix needed
  both.
* The reviewer's note that the model's median record at `10^45` is `149` while the
  observed value is `46.6` is correct and useful; it is a real tension in the
  heuristic that is now mentioned in the report (§5F), not resolved.
* The reviewer could not read Danilov 1982 or Elkies 2000. Both were obtained
  afterwards, and reading them changed the history in a way neither of us had:
  **Danilov's 1982 theorem states `|k| < 433·√2·√x`** (constant ≈ 612, and that is
  what his construction really gives), while the sharp constant `5^{-5/2}·54` comes
  from the different identity (37), which Elkies attributes to the same paper — though
  neither that identity nor the number `0.966` appears in the 1982 note as far as we
  can tell. The report previously conflated the two. This is now §2.1, and the whole
  family analysis in §4.4 was rewritten around the identity.

## What remains weak

1. `Davenport (1965)` and the method paper behind the 2026 dataset were still not read.
   The AKR preprint (arXiv:1401.4345) *was* obtained afterwards and settles E1 by
   inspection: its Table 1 has example #44 at `x = 3690445383173227306376634720 < 10^29`
   and #45 at `1.63·10^29` already above, so there are exactly 44 examples below
   `10^29`. (Only the preliminary report was read, not the published Math. Comp. version.)
   Davenport's two-page note is still unread, but its statement is now quoted verbatim
   from Zannier's Acta Arithmetica paper (1995), which opens with it: see §2.4.
2. The completeness claim for `x < 10^45` is taken from the dataset's own README.
3. The 24% figure is model-dependent; with the empirical `0.75` normalisation it would
   be 34%.
4. The "no other family" scan is crude by construction.

None of these affect the machine-checked parts (Lean, the 79 rows, the `10^8` search,
the identity check).

## Round 2: what the primary sources changed

After the review, three primary sources were obtained and read: Danilov 1982,
Elkies 2000, and the AKR preliminary report (arXiv:1401.4345). This produced one
correction of substance that neither the reviewer nor I had:

* **Danilov 1982 states `|k| < 433·√2·√x`**, not the sharp constant. The constant
  `5^{-5/2}·54 = 0.96598` belongs to the identity (37) that Elkies attributes to the
  same paper; neither that identity nor `0.966` appears in the 1982 note as far as we
  can tell. The report's §2.1 conflated the two and now separates them.
* Because identity (37) is in hand, the limit `54/(25√5)` along the family is now
  **derived** rather than measured (§4.4), and the family is identified with the
  negative Pell equation `(5s+3)² − 125w² = −1`.
* The AKR table independently confirms the count of 44 (E1).

The second review round therefore has a clear target: the new §2.1 and §4.4, and the
two claims that still rest on secondary sources (Davenport 1965, the completeness
statement for `x < 10^45`).

## Second review round (2026-11-29)

A second, targeted review (`docs/REVIEW_PROMPT_ROUND2.md`) attacked the new §2.1, §2.4
and §4.4. It found **two substantive errors, both in §2.1**, and both are confirmed here
after checking the sources myself.

| # | finding | my verdict | action |
|---|---|---|---|
| E1 | Danilov's 1982 construction gives `216√2 ≈ 305.5`, not `432√2 ≈ 610.9`: (9) is printed as `−432P+864`, but (8) divided by 8 is `−216P+432`, and Danilov's own 1984 erratum says exactly that | **confirmed** — the erratum is quoted on p. 457 of Mat. Zametki 36:3 | §2.1 rewritten |
| E2 | the identity (37) and the constant `0.97` are in Danilov's **1984** letter, not in the 1982 note; Elkies' `[D1]` points at the wrong Danilov paper | **confirmed** — the letter's (1) is `(t²+4t−1)³ − [(t+5)²+1](t²+t−1)² = 54t−27`, and `u = 125t−62` turns it into (37) | §2.1 and §4.4 rewritten |
| E3 | bibliographic slips: Danilov 1982 is pp. 273–275, Zannier's article is pp. 107–137 | **confirmed** | fixed |

Also fixed: three "Elkies 1998" labels (now "1998/2000"), the "under 10 s" Lean timing
claim, and the asserted `1.0353` bound in §4.4 (now stated as a numerical maximum over
the computed range, with the limit as the actual statement).

**What I should have caught.** Zannier 1995, p. 108 — an article that was already in the
repository and that I cited — says: "Danilov's result [Dan] … `0.97|x|^{1/2}` … (in fact
Schinzel has shown that one may take `54/(25√5)` in place of `0.97`)". The evidence that
should have stopped the §2.1 reconstruction was on my own desk. The reviewer's E2 is
correct, and the citation to the 1984 letter is now in §2.1.

Everything else in round 2 came out clean: §4.4 (identity, symbolic check, derivation,
Pell reformulation, limit), the count 44, Davenport via Zannier, and all round-1 fixes.
