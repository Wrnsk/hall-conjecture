/-
  Hall's conjecture: a small machine-checked dossier.

  Statement (M. Hall Jr., 1971):
      exists C > 0,  for all integers x, y with x^3 != y^2,
          |x^3 - y^2| > C * sqrt(x).
  This is the "strong" form.  Its "weak" form replaces sqrt(x) by x^(1/2-eps).
  The weak form follows from the abc conjecture; the strong form does not, and
  is nowadays generally expected to be *false* (the minimal ratio seems to decay
  like a constant over log x).

  References
    * M. Hall Jr., The Diophantine equation x^3 - y^2 = k, 1971.
    * L. V. Danilov, The Diophantine equation x^3 - y^2 = k and Hall's
      conjecture, Math. Notes 32 (1982), 617-618.
    * N. D. Elkies, Rational points near curves and small nonzero |x^3-y^2|
      via lattice reduction, ANTS-IV, LNCS 1838 (2000), 33-63; arXiv:math/0005139
    * S. Aanderaa, L. Kristiansen, H. K. Ruud, Search for good examples of
      Hall's conjecture, Math. Comp. 87 (2018), 2903-2914.
    * H. Griffith, Good examples of Hall's conjecture: the complete list below
      10^45 and 24 new examples, Zenodo (2026), doi:10.5281/zenodo.23870667

  This file uses Lean 4 core only (no Mathlib) and is checked by `native_decide`.
-/

namespace Hall

/-- `k = x^3 - y^2`, computed in `Int` so that no truncating subtraction occurs. -/
def diff (x y : Nat) : Int := (x : Int) ^ 3 - (y : Int) ^ 2

/-! ## The two forms of the conjecture -/

/-- **Strong (original) form**, with the rational constant `C = p/q`, `p, q > 0`.

For `p, q > 0` the inequality `|x^3 - y^2| > (p/q) * sqrt x` (both sides are
non-negative) is equivalent to the purely integral inequality
`q^2 * (x^3-y^2)^2 > p^2 * x`, which is what the definition below states.
Only `x > 0` is quantified over; `x <= 0` is irrelevant for the conjecture. -/
def HallStrong (p q : Nat) : Prop :=
  forall x y : Nat, 0 < x -> y ^ 2 ≠ x ^ 3 ->
    (q : Int) ^ 2 * (diff x y) ^ 2 > (p : Int) ^ 2 * (x : Int)

/-- The same with the extra hypothesis `gcd(x,y) = 1`, as some authors state it. -/
def HallStrongCoprime (p q : Nat) : Prop :=
  forall x y : Nat, 0 < x -> Nat.Coprime x y -> y ^ 2 ≠ x ^ 3 ->
    (q : Int) ^ 2 * (diff x y) ^ 2 > (p : Int) ^ 2 * (x : Int)

/-- **Weak form** (Stark--Trotter): for every `eps > 0` there is `C(eps) > 0`
with `|x^3-y^2| > C(eps) * x^(1/2-eps)`.

Taking `eps = 1/(2m)` and `C = p/q`, the inequality is equivalent to
`q^(2m) * (x^3-y^2)^(2m) > p^(2m) * x^(m-1)`. -/
def HallWeak : Prop :=
  forall m : Nat, 2 ≤ m -> exists p q : Nat, 0 < p ∧ 0 < q ∧
    forall x y : Nat, 0 < x -> y ^ 2 ≠ x ^ 3 ->
      (q : Int) ^ (2 * m) * (diff x y) ^ (2 * m) >
        (p : Int) ^ (2 * m) * (x : Int) ^ (m - 1)

/-! ## Elkies' record example, and the death of Hall's own constant -/

/-- Elkies (announced 1998, published in ANTS-IV 2000): `x = 5853886516781223`,
`y = 447884928428402042307918`
satisfy `x^3 - y^2 = 1641843`.  Hence the Hall ratio `sqrt(x)/|x^3-y^2|` equals
`46.60049...`, still the record.  (Note: `gcd(x,y) = 3`, so this is a
counterexample to the non-coprime form only.) -/
theorem elkies_diff :
    diff 5853886516781223 447884928428402042307918 = 1641843 := by
  native_decide

/-- Hall suggested `C = 1/5`.  Elkies' example kills `C = 1/5`:
`5 * 1641843 = 8209215 < sqrt(5853886516781223) = 76510695.44...`. -/
theorem hall_C_eq_one_fifth_is_false : ¬ HallStrong 1 5 := by
  intro h
  have h1 := h 5853886516781223 447884928428402042307918 (by decide) (by native_decide)
  have h2 : ¬ ((5 : Int) ^ 2 * (diff 5853886516781223 447884928428402042307918) ^ 2 >
      (1 : Int) ^ 2 * (5853886516781223 : Int)) := by
    native_decide
  exact h2 h1

/-- Much stronger: `C = 1/46` already fails, since
`46 * 1641843 = 75524778 < sqrt(5853886516781223)`.
So any valid constant satisfies `C < 1/46.6004...`. -/
theorem hall_C_eq_one_46_is_false : ¬ HallStrong 1 46 := by
  intro h
  have h1 := h 5853886516781223 447884928428402042307918 (by decide) (by native_decide)
  have h2 : ¬ ((46 : Int) ^ 2 * (diff 5853886516781223 447884928428402042307918) ^ 2 >
      (1 : Int) ^ 2 * (5853886516781223 : Int)) := by
    native_decide
  exact h2 h1

/-! ## The published data, checked row by row

79 "good examples" (`0 < |x^3-y^2| < sqrt x`) are listed in
`data/hall_good_examples.csv`; the list is complete for `x < 10^45`.  Below we
check all of them from scratch, and then check that `C = 1/47` is consistent
with every one of them. -/

/-- The published good examples `(x, y)`, sorted by `x`. -/
def publishedExamples : List (Nat × Nat) :=
  [
  (2, 3),
  (5234, 378661),
  (8158, 736844),
  (93844, 28748141),
  (367806, 223063347),
  (421351, 273505487),
  (720114, 611085363),
  (939787, 911054064),
  (28187351, 149651610621),
  (110781386, 1166004406095),
  (154319269, 1917035856801),
  (384242766, 7531969451458),
  (390620082, 7720258643465),
  (3790689201, 233387325399875),
  (65589428378, 16797736678114635),
  (952764389446, 929989991784733049),
  (12438517260105, 43868513629203032816),
  (35495694227489, 211477180624706647625),
  (53197086958290, 388000045789691815013),
  (5853886516781223, 447884928428402042307918),
  (12813608766102806, 1450464785804241566052031),
  (23415546067124892, 3583079427427216338463344),
  (38115991067861271, 7441505802879036345061579),
  (322001299796379844, 182720147509505842286585077),
  (471477085999389882, 323735917730141272082452675),
  (810574762403977064, 729776066875686841903714597),
  (9870884617163518770, 31012309752051601656131750312),
  (42532374580189966073, 277382747164996776244709473092),
  (44648329463517920535, 298337482964268699552903650896),
  (51698891432429706382, 371725065005153455971974971439),
  (231411667627225650649, 3520285428968457987270549269046),
  (601724682280310364065, 14760352846222715769526264252072),
  (4996798823245299750533, 353213908876168890581997585147033),
  (5592930378182848874404, 418272314745537750878459937455541),
  (14038790674256691230847, 1663391767720728095981445941214642),
  (77148032713960680268604, 21428278586677413909680099639409148),
  (180179004295105849668818, 76481478321162047742936744491996450),
  (372193377967238474960883, 227066446200113436877250329023430080),
  (664947779818324205678136, 542227213657330994270217986765950483),
  (2028871373185892500636155, 2889893057066362606885134208084778066),
  (10747835083471081268825856, 35235585373909771093395629910293233497),
  (37223900078734215181946587, 227108197597477158354073675549689240926),
  (69586951610485633367491417, 580485956840055298243897234120309242222),
  (3690445383173227306376634720, 224190999688829620147085483831005803500865),
  (133545763574262054617147641349, 48802848722682804459375378682647344404141905),
  (162921297743817207342396140787, 65760755072208686883350108704282076469294815),
  (374192690896219210878121645171, 228898501878382928220812305035880493762279705),
  (401844774500818781164623821177, 254734335867914069214885957403178086208912335),
  (500859224588646106403669009291, 354465127306145941254842024268713599379999552),
  (1114592308630995805123571151844, 1176722513851727970194784616032383058302343205),
  (39739590925054773507790363346813, 250515780595813121159570482265776894494367196625),
  (40051506089150188728215344192683, 253470999741245708711579294328539764237536866098),
  (124804573930147586798428879560417, 1394266372422384241533192049619408683705073092122),
  (186492358476674064876749472802896, 2546780769824183143978585169295297798051262190471),
  (862611143810724763613366116643858, 25335098466671949144333881652710390910673829348417),
  (1062521751024771376590062279975859, 34634326278079440059697495108987559220558998514272),
  (1384619688346124471831134214905499, 51522360737302894875747499086025359106405417264285),
  (2516808508419441462696886722377267, 126262754707669331078373591094636270792502856989771),
  (4208247585970479255226286326805309, 272993259800086101638471246937170815162016280668132),
  (6078673043126084065007902175846955, 473928882491000966028828671876527456070714790264145),
  (13092243162577542143677389272699404, 1498032012857596351407409160774731503432919183272239),
  (66306936849703236970328895588349721, 17074124671384906882258100065053415998416093540007920),
  (357827163916285274279692274480914145, 214047401260095315920095521503955275466928589190984224),
  (759633455495182253123802839538155831, 662073378079739372182485934946632848102310676187077056),
  (942368485033553721537394499930095941, 914810479185554601334834248053841792116287838541809037),
  (2625885741993734519989814357110129707, 4255138863975570139347693478494786529587923853347249461),
  (219734121073233672211966142837728230311, 3257213689259051735002727357169504901354463490112637250236),
  (49458885913401561685582583618022188422999, 10999336642639134025173287651163017368486413455317913387977875),
  (49690307841310766436747090663862618874623, 11076626990761507733229689244205227905755843966838960266194238),
  (344053857346813136220190991883769059760837, 201808589466769488050726987114282665438956204208199728762502640),
  (1256152261502738603686711913060014966806928, 1407872827127917984131814346749872275159382308232209321259042500),
  (3858108676488182444301031186675778188809844, 7578123615032687003769196301877008424487234722410713810234126013),
  (6962140013989261416217453080937885652380254, 18370210361835417144093633700815627503287392348934366126936840176),
  (15312143198130175366208667465398282665201278, 59917539784521802622823858997823585321658603481318034976973928371),
  (19516231837448405896602419783515656523859920, 86217207597961030472376656583360075178563353240540612835603748154),
  (133223853456511063579654802109883325769152664, 1537704860053345519447674262335444095274088571035033142613793140949),
  (292166714630201392986058291197808675835941850, 4993972028422145975196567680475585321621784057704122206510860121293),
  (562310600718172147313449529645850360240806592, 13334121448479714051133493985143147518718339944531848219942916405087),
  (3321781524237513364358862762496492885536883069, 191450540963596910480438796618435589487157614360720358786508048349006),
  ]

/-- Every published pair really is a good example. -/
theorem published_are_good :
    (publishedExamples.all fun p =>
      decide (0 < (diff p.1 p.2) ^ 2 ∧ (diff p.1 p.2) ^ 2 < (p.1 : Int))) = true := by
  native_decide

/-- `C = 1/47` is consistent with all 79 published examples:
`47 * |x^3-y^2| > sqrt(x)`, i.e. `47^2 * (x^3-y^2)^2 > x`. -/
theorem published_consistent_with_C_eq_one_47 :
    (publishedExamples.all fun p =>
      decide ((47 : Int) ^ 2 * (diff p.1 p.2) ^ 2 > (p.1 : Int))) = true := by
  native_decide

/-- Read off the previous computation for a single published pair. -/
theorem published_C_eq_one_47 {p : Nat × Nat} (hp : p ∈ publishedExamples) :
    (47 : Int) ^ 2 * (diff p.1 p.2) ^ 2 > (p.1 : Int) := by
  have h := published_consistent_with_C_eq_one_47
  rw [List.all_eq_true] at h
  exact of_decide_eq_true (h p hp)

/-- Sanity check: the smallest member of Danilov's infinite family
(OEIS A200216), `x = 93844`, is a good example (both `0 < |k|` and `|k| < sqrt x`). -/
theorem danilov_family_starts_good :
    0 < (diff 93844 28748141) ^ 2 ∧ (diff 93844 28748141) ^ 2 < (93844 : Int) := by
  native_decide

/-! ## A computational certificate for `x <= 10^6`

For a given `x` the only two squares that can come within `sqrt x` of `x^3` are
those with `y = s` or `y = s+1`, where `s = isqrt(x^3)`: if `y <= s-1` then
`x^3 - y^2 >= 2s-1 > sqrt x`, and if `y >= s+2` then `y^2 - x^3 > 2s+3 > sqrt x`.
(This one-line reduction is *not* formalised below -- it needs a little
monotonicity/ring bookkeeping that would normally come from Mathlib.)

What *is* formalised is the finite arithmetic certificate itself: for every
`x <= 10^6`, the better of the two candidates satisfies `k = 0` or `25 k^2 > x`,
i.e. `|k| > sqrt(x)/5` unless `x` is a perfect square.  Together with the
reduction this gives Hall's `C = 1/5` for all `x <= 10^6`.  (The true constant
on that range is much better: the minimum of `|k|/sqrt x` for `x <= 10^6` is
`0.23498...`, attained at `x = 5234`.  The value `0.20530...` at
`x = 28187351` is the minimum for `x <= 10^8`, not for `x <= 10^6`.) -/

/-- The check performed for a single `x`: look at the two squares closest to `x^3`
and ask whether the better one already beats `sqrt(x)/5` (or gives `k = 0`,
which happens exactly when `x` is a perfect square). -/
def checkX (x : Nat) : Bool :=
  let s := Nat.sqrt (x ^ 3)
  let k1 : Int := (x : Int) ^ 3 - (s : Int) ^ 2
  let k2 : Int := ((s + 1 : Nat) : Int) ^ 2 - (x : Int) ^ 3
  let k : Int := if k1.natAbs ≤ k2.natAbs then k1 else k2
  k = 0 || decide ((25 : Int) * k ^ 2 > (x : Int))

/-- Machine-checked certificate: the check passes for every `x` from `1` to `10^6`. -/
theorem certificate_1e6 : ((List.range 1000000).all fun i => checkX (i + 1)) = true := by
  native_decide

end Hall
