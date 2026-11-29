import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Hall

/-!
# Hall's conjecture: what Mathlib adds

`Hall.lean` is checked by Lean's kernel but uses only the core library, so it can only
verify finite computations.  With two light Mathlib imports (`ring`, `linarith`) we can
also

* prove the Danilov (1984) / Elkies (2000, eq. (37)) identity by `ring` — it is the
  input to the limit computation of `docs/REPORT.md` §4.4;
* formalise the elementary reduction "if `25 k^2 ≤ x` then `y` is one of the two
  integers closest to `x^{3/2}`";
* conclude Hall's `C = 1/5` for **all** `x ≤ 10^6`, with no gap left.

Only `Mathlib.Tactic.Ring` and `Mathlib.Tactic.Linarith` are imported (not all of
Mathlib), which keeps the file compilable on a small machine.
-/

namespace Hall

/-! ## The identities behind the family -/

/-- Elkies, ANTS-IV 2000, eq. (37). -/
theorem elkies_identity (t : ℤ) :
    (5 ^ 5 * t ^ 2 - 3000 * t + 719) ^ 3 -
        (5 ^ 3 * t ^ 2 - 114 * t + 26) * (5 ^ 6 * t ^ 2 - 5 ^ 3 * 123 * t + 3781) ^ 2
      = 27 * (2 * t - 1) := by
  ring

/-- Danilov, letter to the editor, Mat. Zametki 36:3 (1984), identity (1). -/
theorem danilov_identity (u : ℤ) :
    (u ^ 2 + 4 * u - 1) ^ 3 - ((u + 5) ^ 2 + 1) * (u ^ 2 + u - 1) ^ 2 = 54 * u - 27 := by
  ring

/-- The substitution `u = 125 t - 62` sends Danilov's identity to Elkies'. -/
theorem substitution_125 (t : ℤ) :
    (125 * t - 62) ^ 2 + 4 * (125 * t - 62) - 1 = 5 * (5 ^ 5 * t ^ 2 - 3000 * t + 719) ∧
    ((125 * t - 62) + 5) ^ 2 + 1 = 125 * (5 ^ 3 * t ^ 2 - 114 * t + 26) ∧
    (125 * t - 62) ^ 2 + (125 * t - 62) - 1 = (5 ^ 6 * t ^ 2 - 5 ^ 3 * 123 * t + 3781) ∧
    54 * (125 * t - 62) - 27 = 125 * (27 * (2 * t - 1)) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> ring

/-- **The family in one line.**  If `A(t) = 5³t² − 114t + 26` is a square, `w² = A(t)`,
then the pair `(X(t), w·B(t))` has `x³ − y² = 27(2t − 1)`, hence Hall ratio tending to
`25√5/54`.  This is the step from the identity to the pair. -/
theorem family_k (t w : ℤ) (hA : 5 ^ 3 * t ^ 2 - 114 * t + 26 = w ^ 2) :
    (5 ^ 5 * t ^ 2 - 3000 * t + 719) ^ 3 -
        (w * (5 ^ 6 * t ^ 2 - 5 ^ 3 * 123 * t + 3781)) ^ 2 = 27 * (2 * t - 1) := by
  have hw : w ^ 2 = 5 ^ 3 * t ^ 2 - 114 * t + 26 := hA.symm
  rw [mul_pow, hw]
  exact elkies_identity t

/-! ## The reduction to the two nearest squares -/

/-- `isqrt (x^3)` is at least `x`. -/
lemma le_sqrt_cube (x : ℕ) : x ≤ Nat.sqrt (x ^ 3) := by
  apply Nat.le_sqrt.mpr
  rcases Nat.eq_zero_or_pos x with h | h
  · subst h; simp
  · calc x * x = x ^ 2 := by ring
      _ = x ^ 2 * 1 := by ring
      _ ≤ x ^ 2 * x := Nat.mul_le_mul_left _ h
      _ = x ^ 3 := by ring

/-- **The reduction.**  If `25 k^2 ≤ x` (the negation of Hall's inequality for `C = 1/5`)
then `y` is one of the two integers closest to `x^{3/2}`.

Worked over `ℤ` to avoid truncating subtraction. -/
lemma candidate_int (X Y S : ℤ) (hY0 : 0 ≤ Y) (hX1 : 1 ≤ X) (hSX : X ≤ S)
    (h1 : S ^ 2 ≤ X ^ 3) (h2 : X ^ 3 < (S + 1) ^ 2)
    (h : 25 * (X ^ 3 - Y ^ 2) ^ 2 ≤ X) : Y = S ∨ Y = S + 1 := by
  have hS1 : 1 ≤ S := le_trans hX1 hSX
  rcases eq_or_lt_of_le hX1 with hX | hX
  · -- X = 1: then k = 0, so Y^2 = 1 and S = 1
    subst hX
    have ht : 1 - Y ^ 2 = 0 := by
      have h1 : (1 - Y ^ 2) * (1 - Y ^ 2) < 1 := by nlinarith
      have h2 : 0 ≤ (1 - Y ^ 2) * (1 - Y ^ 2) := mul_self_nonneg _
      have h3 : (1 - Y ^ 2) * (1 - Y ^ 2) = 0 := by omega
      exact mul_self_eq_zero.mp h3
    have hY2 : Y ^ 2 = 1 := by linarith
    have hYle : Y ≤ 1 := by nlinarith [sq_nonneg (Y - 1)]
    have hYne : Y ≠ 0 := by intro h0; rw [h0] at hY2; norm_num at hY2
    have hY : Y = 1 := by omega
    have hS : S = 1 := by
      have hSle : S ≤ 1 := by nlinarith [sq_nonneg (S - 1)]
      omega
    omega
  · have hX2 : 2 ≤ X := hX
    -- the two impossible ranges, each contradicting `h`
    have hlow : ¬ Y ≤ S - 1 := by
      intro hY
      have hYsq : Y ^ 2 ≤ (S - 1) ^ 2 := by
        nlinarith [mul_nonneg (by linarith : (0 : ℤ) ≤ S - 1 - Y)
            (by linarith : (0 : ℤ) ≤ S - 1 + Y)]
      have hkgt : X < X ^ 3 - Y ^ 2 := by nlinarith
      have hsq : X ^ 2 < (X ^ 3 - Y ^ 2) ^ 2 := by
        nlinarith [mul_pos (by linarith : (0 : ℤ) < X ^ 3 - Y ^ 2 - X)
            (by linarith : (0 : ℤ) < X ^ 3 - Y ^ 2 + X)]
      nlinarith
    have hhigh : ¬ (S + 2) ≤ Y := by
      intro hY
      have hYsq : (S + 2) ^ 2 ≤ Y ^ 2 := by
        nlinarith [mul_nonneg (by linarith : (0 : ℤ) ≤ Y - (S + 2))
            (by linarith : (0 : ℤ) ≤ Y + (S + 2))]
      have hklt : X ^ 3 - Y ^ 2 < -(X + 1) := by nlinarith
      have hsq : X ^ 2 < (X ^ 3 - Y ^ 2) ^ 2 := by
        nlinarith [mul_pos (by linarith : (0 : ℤ) < -(X ^ 3 - Y ^ 2) - X)
            (by linarith : (0 : ℤ) < -(X ^ 3 - Y ^ 2) + X)]
      nlinarith
    omega

/-! ## The finite verification, now without gaps -/

/-- `okCand x y` says: either Hall's inequality holds for this pair with `C = 1/5`,
or `y^2 = x^3` (in which case the pair is excluded by hypothesis). -/
def okCand (x y : ℕ) : Bool :=
  decide (25 * (diff x y) ^ 2 > (x : ℤ)) || decide (diff x y = 0)

/-- For every `x ≤ 10^6`, both candidates pass `okCand`. -/
theorem certificate_both :
    ((List.range 1000000).all fun i =>
      okCand (i + 1) (Nat.sqrt ((i + 1) ^ 3)) &&
      okCand (i + 1) (Nat.sqrt ((i + 1) ^ 3) + 1)) = true := by
  native_decide

/-- Unpack `okCand`. -/
lemma okCand_or {x y : ℕ} (h : okCand x y = true) :
    25 * (diff x y) ^ 2 > (x : ℤ) ∨ diff x y = 0 := by
  rw [okCand, Bool.or_eq_true] at h
  rcases h with h | h
  · exact Or.inl (of_decide_eq_true h)
  · exact Or.inr (of_decide_eq_true h)

/-- **Hall's `C = 1/5` for every `x ≤ 10^6`.** -/
theorem hall_C_one_fifth_small (x y : ℕ) (hx : 0 < x) (hN : x ≤ 10 ^ 6)
    (hne : y ^ 2 ≠ x ^ 3) : 25 * (diff x y) ^ 2 > (x : ℤ) := by
  set s := Nat.sqrt (x ^ 3) with hs
  have hs1 : (s : ℤ) ^ 2 ≤ (x : ℤ) ^ 3 := by
    have := Nat.sqrt_le' (x ^ 3)
    exact_mod_cast this
  have hs2 : (x : ℤ) ^ 3 < ((s : ℤ) + 1) ^ 2 := by
    have := Nat.lt_succ_sqrt' (x ^ 3)
    exact_mod_cast this
  have hsx : (x : ℤ) ≤ (s : ℤ) := by
    have := le_sqrt_cube x
    exact_mod_cast this
  have hcert := certificate_both
  rw [List.all_eq_true] at hcert
  have hmem : x - 1 ∈ List.range 1000000 := by
    simp only [List.mem_range]
    omega
  have hx' : x - 1 + 1 = x := by omega
  have hboth := hcert (x - 1) hmem
  rw [hx'] at hboth
  have hok1 : okCand x s = true := ((Bool.and_eq_true _ _).mp hboth).1
  have hok2 : okCand x (s + 1) = true := ((Bool.and_eq_true _ _).mp hboth).2
  have h1 := okCand_or hok1
  have h2 := okCand_or hok2
  by_contra hcon
  push Not at hcon
  have hcon' : 25 * ((x : ℤ) ^ 3 - (y : ℤ) ^ 2) ^ 2 ≤ (x : ℤ) := by
    simpa [diff] using hcon
  have hcand := candidate_int (x : ℤ) (y : ℤ) (s : ℤ) (by exact_mod_cast Nat.zero_le y)
    (by exact_mod_cast hx) hsx hs1 hs2 hcon'
  rcases hcand with h | h
  · have hy : y = s := Nat.cast_injective h
    rw [hy] at hcon
    rcases h1 with hA | h0
    · linarith
    · exfalso
      apply hne
      rw [hy]
      have h0' : (s : ℤ) ^ 2 = (x : ℤ) ^ 3 := by
        have hh : (x : ℤ) ^ 3 - (s : ℤ) ^ 2 = 0 := by simpa [diff] using h0
        linarith
      exact_mod_cast h0'
  · have hy : y = s + 1 := by
      have h' : (y : ℤ) = ((s + 1 : ℕ) : ℤ) := by push_cast; exact h
      exact Nat.cast_injective h'
    rw [hy] at hcon
    rcases h2 with hA | h0
    · linarith
    · exfalso
      apply hne
      rw [hy]
      have h0' : (((s + 1 : ℕ)) : ℤ) ^ 2 = (x : ℤ) ^ 3 := by
        have hh : (x : ℤ) ^ 3 - (((s + 1 : ℕ)) : ℤ) ^ 2 = 0 := by simpa [diff] using h0
        linarith
      exact_mod_cast h0'


/-- **The family in the Pell variable.**  If (5s+3)^2 - 125 w^2 = -1 then
x = 5s^2 - 1, y = w(25s^2 - 15s + 1) satisfy 25 (x^3 - y^2) = 27(2s-1). -/
theorem pell_family (s w : ℤ) (h : (5 * s + 3) ^ 2 - 125 * w ^ 2 = -1) :
    25 * ((5 * s ^ 2 - 1) ^ 3 - (w * (25 * s ^ 2 - 15 * s + 1)) ^ 2) = 27 * (2 * s - 1) := by
  have H := danilov_identity (5 * s - 2)
  have h1 : (5 * s - 2) ^ 2 + 4 * (5 * s - 2) - 1 = 5 * (5 * s ^ 2 - 1) := by ring
  have h2 : ((5 * s - 2) + 5) ^ 2 + 1 = 125 * w ^ 2 := by
    have : (5 * s - 2) + 5 = 5 * s + 3 := by ring
    rw [this]; linarith
  have h3 : (5 * s - 2) ^ 2 + (5 * s - 2) - 1 = 25 * s ^ 2 - 15 * s + 1 := by ring
  have h4 : 54 * (5 * s - 2) - 27 = 135 * (2 * s - 1) := by ring
  rw [h1, h2, h3, h4] at H
  nlinarith [H]

/-- For |s| ≥ 100 such a pair is a **good example**: |k| < sqrt x, in the integer
form (27(2s-1))^2 < 625 (5s^2 - 1). -/
theorem pell_good (s : ℤ) (hs : 100 ≤ |s|) :
    (27 * (2 * s - 1)) ^ 2 < 625 * (5 * s ^ 2 - 1) := by
  by_cases hpos : 0 ≤ s
  · have h1 : (100 : ℤ) ≤ s := by rwa [abs_of_nonneg hpos] at hs
    nlinarith
  · have hneg : s < 0 := by omega
    have h1 : s ≤ -100 := by
      have := abs_of_neg hneg
      omega
    nlinarith

/-- The unit `930249 + 83204√125`, of norm `1`. -/
def ua : ℤ := 930249
def ub : ℤ := 83204

lemma unit_norm : ua ^ 2 - 125 * ub ^ 2 = 1 := by unfold ua ub; norm_num

lemma ua_pos : (0:ℤ) < ua := by unfold ua; norm_num
lemma ub_pos : (0:ℤ) < ub := by unfold ub; norm_num

/-- The orbit of the solution `(682, 61)` of `X^2 - 125 W^2 = -1` under that unit. -/
def pellP : ℕ → ℤ × ℤ
  | 0 => (682, 61)
  | n + 1 =>
      let p := pellP n
      (ua * p.1 + 125 * ub * p.2, ub * p.1 + ua * p.2)

lemma norm_step (x w : ℤ) :
    (ua * x + 125 * ub * w) ^ 2 - 125 * (ub * x + ua * w) ^ 2
      = (x ^ 2 - 125 * w ^ 2) * (ua ^ 2 - 125 * ub ^ 2) := by
  unfold ua ub; ring

lemma pellP_norm : ∀ n, (pellP n).1 ^ 2 - 125 * (pellP n).2 ^ 2 = -1
  | 0 => by norm_num [pellP]
  | n + 1 => by
      have ih := pellP_norm n
      show (ua * (pellP n).1 + 125 * ub * (pellP n).2) ^ 2
          - 125 * (ub * (pellP n).1 + ua * (pellP n).2) ^ 2 = -1
      rw [norm_step, ih, unit_norm, mul_one]

lemma pellP_pos : ∀ n, 0 < (pellP n).1 ∧ 0 < (pellP n).2
  | 0 => by norm_num [pellP]
  | n + 1 => by
      have ih := pellP_pos n
      show 0 < ua * (pellP n).1 + 125 * ub * (pellP n).2 ∧
           0 < ub * (pellP n).1 + ua * (pellP n).2
      constructor <;> nlinarith [ih.1, ih.2, ua_pos, ub_pos]

lemma pellP_lt (n : ℕ) : (pellP n).1 < (pellP (n + 1)).1 := by
  have ih := pellP_pos n
  show (pellP n).1 < ua * (pellP n).1 + 125 * ub * (pellP n).2
  nlinarith [ih.1, ih.2, ua_pos, ub_pos]

lemma pellP_ge (n : ℕ) : (682:ℤ) + n ≤ (pellP n).1 := by
  induction n with
  | zero => simp [pellP]
  | succ k ih =>
      have := pellP_lt k
      push_cast
      linarith

/-- **The negative Pell equation `X^2 - 125 W^2 = -1` has infinitely many solutions.** -/
theorem pell_infinite (N : ℤ) : ∃ X W : ℤ, N ≤ X ∧ X ^ 2 - 125 * W ^ 2 = -1 := by
  obtain ⟨n, hn⟩ : ∃ n : ℕ, N - 682 < n := exists_nat_gt (N - 682)
  refine ⟨(pellP n).1, (pellP n).2, ?_, pellP_norm n⟩
  have := pellP_ge n
  linarith


/-- `X^2 ≡ -1 (mod 5)` forces `X ≡ ±2 (mod 5)`. -/
lemma five_dvd (X W : ℤ) (h : X ^ 2 - 125 * W ^ 2 = -1) :
    (5:ℤ) ∣ X - 2 ∨ (5:ℤ) ∣ X + 2 := by
  have h0 : 0 ≤ X % 5 := Int.emod_nonneg X (by norm_num)
  have h5 : X % 5 < 5 := Int.emod_lt_of_pos X (by norm_num)
  have hm : X ^ 2 - 4 = 5 * (25 * W ^ 2 - 1) := by linarith
  have hr : X % 5 = 0 ∨ X % 5 = 1 ∨ X % 5 = 2 ∨ X % 5 = 3 ∨ X % 5 = 4 := by omega
  rcases hr with h | h | h | h | h
  · exfalso
    have hd : (5:ℤ) ∣ X := by rw [Int.dvd_iff_emod_eq_zero]; omega
    obtain ⟨q, hq⟩ := hd
    rw [show X = 5 * q by omega] at hm
    ring_nf at hm
    omega
  · exfalso
    have hd : (5:ℤ) ∣ X - 1 := by rw [Int.dvd_iff_emod_eq_zero]; omega
    obtain ⟨q, hq⟩ := hd
    rw [show X = 5 * q + 1 by omega] at hm
    ring_nf at hm
    omega
  · left; omega
  · right; omega
  · exfalso
    have hd : (5:ℤ) ∣ X - 4 := by rw [Int.dvd_iff_emod_eq_zero]; omega
    obtain ⟨q, hq⟩ := hd
    rw [show X = 5 * q + 4 by omega] at hm
    ring_nf at hm
    omega

/-- One of `±X` is `≡ 3 (mod 5)`, so `s = (±X - 3)/5` is an integer. -/
lemma exists_s (X W : ℤ) (h : X ^ 2 - 125 * W ^ 2 = -1) :
    ∃ s : ℤ, (5 * s + 3 = X ∨ 5 * s + 3 = -X) := by
  rcases five_dvd X W h with ⟨k, hk⟩ | ⟨k, hk⟩
  · exact ⟨-k - 1, Or.inr (by omega)⟩
  · exact ⟨k - 1, Or.inl (by omega)⟩

/-- **Infinitely many solutions in the `s` variable.** -/
theorem pell_infinite_s (N : ℤ) :
    ∃ s w : ℤ, N ≤ |s| ∧ (5 * s + 3) ^ 2 - 125 * w ^ 2 = -1 := by
  obtain ⟨X, W, hX, h⟩ := pell_infinite (5 * N + 8)
  obtain ⟨s, hs⟩ := exists_s X W h
  refine ⟨s, W, ?_, ?_⟩
  · have h1 : s ≤ |s| := le_abs_self s
    have h2 : -s ≤ |s| := neg_le_abs s
    rcases hs with h3 | h3 <;> omega
  · rcases hs with h3 | h3 <;> rw [h3] <;> simpa using h

/-- **Infinitely many good examples.**  For every `N` there is a pair `(x, y)` with
`x ≥ N`, `x^3 ≠ y^2` and `|x^3 - y^2| < √x` (in the multiplied form
`(25 k)^2 < 625 x`). -/
theorem infinitely_many_good (N : ℤ) :
    ∃ x y : ℤ, N ≤ x ∧ x ^ 3 - y ^ 2 ≠ 0 ∧ (25 * (x ^ 3 - y ^ 2)) ^ 2 < 625 * x := by
  obtain ⟨s, w, hsN, hs⟩ := pell_infinite_s (max N 100)
  have hs100 : 100 ≤ |s| := le_trans (le_max_right _ _) hsN
  have hNs : N ≤ |s| := le_trans (le_max_left _ _) hsN
  have hA := pell_family s w hs
  have hB := pell_good s hs100
  refine ⟨5 * s ^ 2 - 1, w * (25 * s ^ 2 - 15 * s + 1), ?_, ?_, ?_⟩
  · nlinarith [hs100, hNs, sq_abs s]
  · intro hk
    have h0 : 27 * (2 * s - 1) = 0 := by rw [← hA, hk]; ring
    have hle : |s| ≤ 1 := by
      rw [abs_le]
      constructor <;> linarith
    linarith
  · nlinarith [hA, hB]

open Filter Topology

/-- **The limit along the family** (the asymptotic step of the report, 4.4):
27|2t-1| / sqrt(5^5 t^2 - 3000t + 719) -> 54/(25 sqrt 5) as 	 -> +inf. -/
theorem family_ratio_tendsto :
    Tendsto (fun t : ℝ => (27 * |2 * t - 1|) / Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719))
      atTop (𝓝 (54 / (25 * Real.sqrt 5))) := by
  have hs : Real.sqrt ((5:ℝ)^5) = 25 * Real.sqrt 5 := by
    rw [show ((5:ℝ)^5) = 625 * 5 by norm_num,
      Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 625),
      show (625:ℝ) = 25^2 by norm_num, Real.sqrt_sq (by norm_num : (0:ℝ) ≤ 25)]
  have hden : Tendsto (fun t : ℝ => Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719) / t)
      atTop (𝓝 (25 * Real.sqrt 5)) := by
    have heq : (fun t : ℝ => Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719) / t)
        =ᶠ[atTop] (fun t : ℝ => Real.sqrt (((5:ℝ)^5 * t^2 - 3000*t + 719) / t^2)) := by
      filter_upwards [Ioi_mem_atTop (1:ℝ)] with t ht
      have ht1 : (1:ℝ) < t := ht
      have ht0 : (0:ℝ) < t := by linarith
      have hq0 : (0:ℝ) ≤ (5:ℝ)^5 * t^2 - 3000*t + 719 := by nlinarith
      conv_rhs => rw [Real.sqrt_div hq0, Real.sqrt_sq (le_of_lt ht0)]
    rw [tendsto_congr' heq]
    have hq : Tendsto (fun t : ℝ => ((5:ℝ)^5 * t^2 - 3000*t + 719) / t^2)
        atTop (𝓝 ((5:ℝ)^5)) := by
      have hsub : (fun t : ℝ => ((5:ℝ)^5 * t^2 - 3000*t + 719) / t^2)
          =ᶠ[atTop] (fun t : ℝ => (5:ℝ)^5 - 3000 / t + 719 / t^2) := by
        filter_upwards [Ioi_mem_atTop (1:ℝ)] with t ht
        have ht1 : (1:ℝ) < t := ht
        have ht0 : t ≠ 0 := ne_of_gt (by linarith : (0:ℝ) < t)
        field_simp
      rw [tendsto_congr' hsub]
      have h1 : Tendsto (fun t : ℝ => (3000:ℝ) / t) atTop (𝓝 0) :=
        tendsto_const_nhds.div_atTop tendsto_id
      have ht2 : Tendsto (fun t : ℝ => t^2) atTop atTop := tendsto_pow_atTop (by norm_num)
      have h2 : Tendsto (fun t : ℝ => (719:ℝ) / t^2) atTop (𝓝 0) :=
        tendsto_const_nhds.div_atTop ht2
      have h3 := ((tendsto_const_nhds : Tendsto (fun _ : ℝ => (5:ℝ)^5) atTop (𝓝 ((5:ℝ)^5))).sub h1).add h2
      simpa using h3
    have h4 : Tendsto (fun t : ℝ => Real.sqrt (((5:ℝ)^5 * t^2 - 3000*t + 719) / t^2))
        atTop (𝓝 (Real.sqrt ((5:ℝ)^5))) :=
      (Real.continuous_sqrt.tendsto ((5:ℝ)^5)).comp hq
    rw [hs] at h4
    exact h4
  have hnum : Tendsto (fun t : ℝ => 27 * |2 * t - 1| / t) atTop (𝓝 54) := by
    have heq : (fun t : ℝ => 27 * |2 * t - 1| / t)
        =ᶠ[atTop] (fun t : ℝ => 27 * ((2 * t - 1) / t)) := by
      filter_upwards [Ioi_mem_atTop (1:ℝ)] with t ht
      have ht1 : (1:ℝ) < t := ht
      have hpos : (0:ℝ) < 2 * t - 1 := by linarith
      rw [abs_of_pos hpos]
      ring
    rw [tendsto_congr' heq]
    have hbase : Tendsto (fun t : ℝ => (2 * t - 1) / t) atTop (𝓝 2) := by
      have heq2 : (fun t : ℝ => (2 * t - 1) / t) =ᶠ[atTop] (fun t : ℝ => 2 - 1 / t) := by
        filter_upwards [Ioi_mem_atTop (1:ℝ)] with t ht
        have ht1 : (1:ℝ) < t := ht
        have ht0 : t ≠ 0 := ne_of_gt (by linarith : (0:ℝ) < t)
        field_simp
      rw [tendsto_congr' heq2]
      have h1 : Tendsto (fun t : ℝ => (1:ℝ) / t) atTop (𝓝 0) :=
        tendsto_const_nhds.div_atTop tendsto_id
      have h3 := (tendsto_const_nhds : Tendsto (fun _ : ℝ => (2:ℝ)) atTop (𝓝 2)).sub h1
      simpa using h3
    have h27 : Tendsto (fun t : ℝ => 27 * ((2 * t - 1) / t)) atTop (𝓝 (27 * 2)) :=
      hbase.const_mul 27
    have h54 : (27:ℝ) * 2 = 54 := by norm_num
    rw [h54] at h27
    simpa [mul_div_assoc] using h27
  have hne : (25:ℝ) * Real.sqrt 5 ≠ 0 := by positivity
  have hdiv := hnum.div hden hne
  have hfun : (fun t : ℝ => 27 * |2 * t - 1| / t) / (fun t : ℝ => Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719) / t)
      =ᶠ[atTop] (fun t : ℝ => (27 * |2 * t - 1|) / Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719)) := by
    filter_upwards [Ioi_mem_atTop (1:ℝ)] with t ht
    have ht1 : (1:ℝ) < t := ht
    have ht0 : (0:ℝ) < t := by linarith
    have hq0 : (0:ℝ) < Real.sqrt ((5:ℝ)^5 * t^2 - 3000*t + 719) := by
      apply Real.sqrt_pos.mpr
      nlinarith
    simp only [Pi.div_apply]
    field_simp
  exact hdiv.congr' hfun

end Hall
