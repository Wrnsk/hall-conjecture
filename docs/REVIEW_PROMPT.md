# Prompt for an independent, adversarial review

Paste everything below into a *different* model (one that did not produce the material),
together with a copy of the repository. The point is to get a reviewer that tries to
break the work, not one that agrees with it.

---

You are an independent reviewer with a hostile brief. Your job is **not** to be
agreeable: it is to find errors, overclaims, and gaps in the material you are given.
Assume the authors (a human and an AI agent) are competent but can be wrong, and that
the AI in particular may have produced confident, well-formatted nonsense.

**Important limitation, state it in your answer:** you are a language model. Your review
is not a proof. You must distinguish clearly between (a) things you actually recomputed
or compiled, (b) things you checked against a primary source, and (c) things you merely
read and found plausible.

## Materials

A repository on Hall's conjecture. Read these first:

* `README.md` — the summary table of claims; this is what you are auditing.
* `docs/REPORT.md` — the long write-up (in Russian). If you do not read Russian, say so
  and audit only the README, the code, and the Lean file.
* `python/analysis.py`, `python/search.py`, `python/empirics.py`, `python/families.py`
* `lean/Hall.lean`
* `AI_DISCLOSURE.md` — what the authors say is and is not verified. Check that it is
  accurate and complete.

## Tasks

1. **Recompute independently.** Do not just run their scripts — write your own short
   program. At minimum:
   * for `2 ≤ x ≤ 10^6`, find `min |x³ − y²|/√x` and the `x` where it occurs;
   * count the "good examples" (`0 < |x³ − y²| < √x`) with `x ≤ 10^7`;
   * verify Elkies' pair `(x, y) = (5853886516781223, 447884928428402042307918)`:
     compute `x³ − y²`, `gcd(x, y)`, and `√x/|x³ − y²|`;
   * verify that `54/(25√5) = 0.9659813662...` and that it is the limit claimed in
     `python/families.py`.
   Report any disagreement with the repository's numbers.

2. **Attack the Lean file.** `lean/Hall.lean` claims eight machine-checked theorems.
   * Do the definitions actually say what the README says they say? In particular, is
     `HallStrong p q` really equivalent to `|x³ − y²| > (p/q)√x`, and is the
     coprimality variant handled honestly?
   * Is `native_decide` being used only on closed, decidable propositions? (It trusts
     the compiler; that is standard, but check nothing else is smuggled in.)
   * Construct a *false* variant of one of the theorems and confirm Lean rejects it. If
     Lean accepts it, that is a serious finding.
   * Check the `certificate_1e6` section: the reduction from "two candidate squares" to
     "all `y`" is claimed in a comment but not formalised. Is the comment's argument
     correct as stated? Try to find a counterexample to the reduction.

3. **Check the literature.** Every historical or bibliographic claim in the README and
   the report is a candidate error. For each one, try to find the primary source
   (Danilov 1982; Elkies 1998/2000; Davenport 1965; Aanderaa–Kristiansen–Ruud 2018;
   Griffith 2026). Flag anything you cannot confirm, and say explicitly when a claim
   rests only on Wikipedia or on an AI-generated source.

4. **Audit the heuristic.** The report derives `#{x ≤ X : r > t} ≈ (ln X)/t` from the
   assumption that `‖x^{3/2}‖` is equidistributed. Re-derive it. Check the numerical
   consequence used in the README (probability ≈ 24% that no record beats `r = 46.6005`
   between `10^16` and `10^45`). Is the constant `2f x^{3/2}` formula exact? Is the
   approximation `r ≈ 1/(2fx)` legitimate where it is used?

5. **Look for overclaiming.** Compare `README.md`, `docs/REPORT.md` and
   `AI_DISCLOSURE.md`. Is anything presented as a result that is only a computation,
   a heuristic, or a guess? Is the "no new theorem" framing consistent throughout?

## Output format

1. **Verdict table.** One row per claim from the README summary table:
   `claim | verified / refuted / unverifiable | what you did`.
2. **Errors found.** Numbered, each with file and line, and a minimal reproduction.
3. **Things that are fine.** Short — do not pad this section.
4. **What you could not check.** Especially anything requiring the original papers.
5. **Your confidence.** One paragraph, honest, on how much of the above you actually
   verified mechanically versus read.

Rules: do not edit any files. Do not propose improvements unless asked. If a claim is
ambiguous, quote it and say why it is ambiguous. Prefer "I could not verify this" over
a guess.
