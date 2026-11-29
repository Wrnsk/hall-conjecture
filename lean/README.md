# Lean part

Two tiers, deliberately.

## Tier 1 — `Hall.lean` (no dependencies, seconds to check)

Uses only the Lean core library — no Mathlib, no `lake`, no downloads:

```
lean Hall.lean
```

It proves 8 things, all by `native_decide` on concrete integers: the exact value of
`x³ − y²` for Elkies' pair, that `C = 1/5` and `C = 1/46` both fail, that all 79 rows of
the published dataset are good examples, that `C = 1/47` is consistent with all of them,
a finite arithmetic certificate for `x ≤ 10^6`, and that `x = 93844` is a good example.

What it does **not** prove: the certificate checks the two integers closest to `x^{3/2}`
for each `x`; turning that into a statement about *all* `y` needs the elementary
reduction lemma. That is tier 2.

## Tier 2 — `HallMathlib.lean` (needs Mathlib)

Imports only `Mathlib.Tactic.Ring`, `Mathlib.Tactic.Linarith` and
`Mathlib.Analysis.SpecialFunctions.Pow.Real` (not all of Mathlib — this keeps the memory
footprint low enough to compile on a 6 GB machine). It proves:

| theorem | statement |
|---|---|
| `elkies_identity` | `X³ − A·B² = 27(2t−1)` for all `t : ℤ` (Elkies 2000, eq. (37)) |
| `danilov_identity` | `(u²+4u−1)³ − [(u+5)²+1](u²+u−1)² = 54u − 27` (Danilov 1984) |
| `substitution_125` | `u = 125t − 62` maps one to the other |
| `family_k` | if `A(t) = w²` then `(X(t), w·B(t))` has `x³ − y² = 27(2t−1)` |
| `pell_family` | if `(5s+3)² − 125w² = −1` then `(5s²−1, w(25s²−15s+1))` has `25(x³−y²) = 27(2s−1)` |
| `pell_good` | for `\|s\| ≥ 100` that pair satisfies `\|k\| < √x` |
| `pell_infinite` | `X² − 125W² = −1` has solutions with `X` arbitrarily large |
| `five_dvd` | `X² ≡ −1 (mod 5)` forces `X ≡ ±2 (mod 5)` |
| `exists_s` | some sign of `X` is `≡ 3 (mod 5)`, giving an integer `s = (±X−3)/5` |
| `pell_infinite_s` | the same with `(5s+3)² − 125w² = −1` and `\|s\|` arbitrarily large |
| **`infinitely_many_good`** | **for every `N` there is `(x, y)` with `x ≥ N`, `x³ ≠ y²` and `\|x³−y²\| < √x`** |
| `le_sqrt_cube` | `x ≤ Nat.sqrt (x³)` |
| `candidate_int` | if `25k² ≤ x` then `y` is one of the two integers closest to `x^{3/2}` |
| `certificate_both` | the finite check passes for both candidates, all `x ≤ 10^6` |
| **`hall_C_one_fifth_small`** | **`25(x³−y²)² > x` for all `x ≤ 10^6`, all `y` with `y² ≠ x³`** |
| `family_ratio_tendsto` | `27\|2t−1\| / √(5⁵t² − 3000t + 719) → 54/(25√5)` as `t → +∞` |

The last one is the statement `|x³ − y²| > √x / 5`, i.e. Hall's own `C = 1/5`, with no
gap and no unformalised step, for the whole range.

## Building tier 2

Requires `elan` / `lake`. The `lean-toolchain` file pins `leanprover/lean4:v4.37.0-rc1`
and `lakefile.toml` pins the Mathlib revision.

```
lake update              # clones Mathlib (pinned commit) and its dependencies
lake exe cache get       # downloads prebuilt Mathlib oleans (~6 GB on disk)
lake build
```

`lake exe cache get` takes a few minutes on a decent connection and saves roughly an hour
of compilation. Note that the *dependencies* (batteries, aesop, Qq, …) are cloned
separately; they are small.

### If `git clone` of Mathlib is slow

Downloading the tarball of the pinned commit is much faster than a git clone on slow
links:

```
https://codeload.github.com/leanprover-community/mathlib4/zip/8db25d8bb8397adf67fc37c545cded8e15c9ab26
```

Unzip it somewhere permanent (say `C:/Users/you/mathlib4`) and replace the `[[require]]`
block in `lakefile.toml` with

```toml
[[require]]
name = "mathlib"
path = "C:/Users/you/mathlib4"
```

With a path requirement, Lake builds Mathlib *inside that directory*, so the oleans are
shared by every project that points at it — this is the way to avoid downloading the
cache more than once. (With a `git` requirement, the cache goes into the project's
`.lake/` and is not shared.)

### Memory

Importing Mathlib needs roughly 2–4 GB of RAM. On a 6 GB machine with other applications
running, the compiler will thrash; the light imports above are chosen to make this
bearable, but if `lake build` seems to hang, close everything else first.
