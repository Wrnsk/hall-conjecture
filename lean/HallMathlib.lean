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

end Hall
