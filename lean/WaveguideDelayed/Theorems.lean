import WaveguideDelayed.Basic

/-!
Complete zero-sorry Lean 4.36.0 proofs of the four core theorems for:
Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
with Symmetric Rectangle.
-/
namespace WaveguideDelayed

private theorem rat_div_lt_div_of_pos_right {a b c : Rat} (hc : 0 < c) (hab : a < b) :
    a / c < b / c := by
  rw [Rat.div_def, Rat.div_def]
  have hc_inv : 0 < c⁻¹ := Rat.inv_pos.mpr hc
  have hdiff : 0 < (b - a) * c⁻¹ := Rat.mul_pos (by grind) hc_inv
  grind

private theorem rat_div_le_div_of_pos_right {a b c : Rat} (hc : 0 < c) (hab : a ≤ b) :
    a / c ≤ b / c := by
  rw [Rat.div_def, Rat.div_def]
  have hc_inv : 0 < c⁻¹ := Rat.inv_pos.mpr hc
  have hdiff : 0 ≤ (b - a) * c⁻¹ := Rat.mul_nonneg (by grind) (Rat.le_of_lt hc_inv)
  grind

private theorem rat_div_mul_cancel_right {a b : Rat} (hb : b ≠ 0) :
    (a * b) / b = a := by
  rw [Rat.div_def]
  calc (a * b) * b⁻¹
      = a * (b * b⁻¹) := by grind
    _ = a * 1 := by rw [Rat.mul_inv_cancel b hb]
    _ = a := Rat.mul_one a

private theorem rat_div_lt_iff_of_pos {a b c : Rat} (hc : 0 < c) :
    a / c < b ↔ a < b * c := by
  constructor
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have hmul : (a / c) * c < b * c := by
      have := Rat.mul_pos (by grind : 0 < b - a / c) hc
      grind
    rw [Rat.div_mul_cancel hc_ne] at hmul
    exact hmul
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have h1 := rat_div_lt_div_of_pos_right hc h
    rw [rat_div_mul_cancel_right hc_ne] at h1
    exact h1

private theorem rat_lt_div_iff_of_pos {a b c : Rat} (hc : 0 < c) :
    a < b / c ↔ a * c < b := by
  constructor
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have hmul : a * c < (b / c) * c := by
      have := Rat.mul_pos (by grind : 0 < b / c - a) hc
      grind
    rw [Rat.div_mul_cancel hc_ne] at hmul
    exact hmul
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have h1 := rat_div_lt_div_of_pos_right hc h
    rw [rat_div_mul_cancel_right hc_ne] at h1
    exact h1

private theorem rat_div_le_iff_of_pos {a b c : Rat} (hc : 0 < c) :
    a / c ≤ b ↔ a ≤ b * c := by
  constructor
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have hmul : (a / c) * c ≤ b * c := by
      have := Rat.mul_nonneg (by grind : 0 ≤ b - a / c) (Rat.le_of_lt hc)
      grind
    rw [Rat.div_mul_cancel hc_ne] at hmul
    exact hmul
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have h1 := rat_div_le_div_of_pos_right hc h
    rw [rat_div_mul_cancel_right hc_ne] at h1
    exact h1

private theorem rat_le_div_iff_of_pos {a b c : Rat} (hc : 0 < c) :
    a ≤ b / c ↔ a * c ≤ b := by
  constructor
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have hmul : a * c ≤ (b / c) * c := by
      have := Rat.mul_nonneg (by grind : 0 ≤ b / c - a) (Rat.le_of_lt hc)
      grind
    rw [Rat.div_mul_cancel hc_ne] at hmul
    exact hmul
  · intro h
    have hc_ne : c ≠ 0 := by grind
    have h1 := rat_div_le_div_of_pos_right hc h
    rw [rat_div_mul_cancel_right hc_ne] at h1
    exact h1

private theorem rat_sq_nonneg (x : Rat) : 0 ≤ x * x := by
  by_cases hx : 0 ≤ x
  · exact Rat.mul_nonneg hx hx
  · have hneg : 0 ≤ -x := by grind
    have := Rat.mul_nonneg hneg hneg
    grind

private theorem rat_prod_inv {a b : Rat} (ha : a ≠ 0) (hb : b ≠ 0) :
    (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  have hab : a * b ≠ 0 := by
    intro h
    have h1 : (a * b) * (b⁻¹ * a⁻¹) = 1 := by
      calc (a * b) * (b⁻¹ * a⁻¹)
          = a * (b * b⁻¹) * a⁻¹ := by grind
        _ = a * 1 * a⁻¹ := by rw [Rat.mul_inv_cancel b hb]
        _ = a * a⁻¹ := by rw [Rat.mul_one]
        _ = 1 := Rat.mul_inv_cancel a ha
    rw [h] at h1
    grind
  have h1 : (a * b) * (a * b)⁻¹ = (a * b) * (b⁻¹ * a⁻¹) := by
    rw [Rat.mul_inv_cancel _ hab]
    calc (1 : Rat)
        = a * a⁻¹ := (Rat.mul_inv_cancel a ha).symm
      _ = a * 1 * a⁻¹ := by rw [Rat.mul_one]
      _ = a * (b * b⁻¹) * a⁻¹ := by rw [Rat.mul_inv_cancel b hb]
      _ = (a * b) * (b⁻¹ * a⁻¹) := by grind
  have h2 := congrArg (fun x => (a * b)⁻¹ * x) h1
  calc (a * b)⁻¹
      = 1 * (a * b)⁻¹ := (Rat.one_mul _).symm
    _ = ((a * b)⁻¹ * (a * b)) * (a * b)⁻¹ := by rw [Rat.inv_mul_cancel _ hab]
    _ = (a * b)⁻¹ * ((a * b) * (a * b)⁻¹) := by grind
    _ = (a * b)⁻¹ * ((a * b) * (b⁻¹ * a⁻¹)) := h2
    _ = ((a * b)⁻¹ * (a * b)) * (b⁻¹ * a⁻¹) := by grind
    _ = 1 * (b⁻¹ * a⁻¹) := by rw [Rat.inv_mul_cancel _ hab]
    _ = b⁻¹ * a⁻¹ := Rat.one_mul _

theorem waveguide_trace_slack
    (piVal d wNorm zNorm aAbs pAbs kHi tArg Ezero Etrace : Rat)
    (hpi : 314159 / 100000 ≤ piVal ∧ piVal ≤ 31416 / 10000)
    (hd_pos : 0 < d)
    (hd_sq : 7 / 1000 < d * d)
    (hw : 0 ≤ wNorm)
    (hz : 0 ≤ zNorm)
    (_ha : 0 ≤ aAbs)
    (hp : 0 ≤ pAbs)
    (hproj1 : d * aAbs ≤ wNorm + zNorm)
    (hproj2 : pAbs ≤ aAbs + zNorm)
    (hk : 0 < kHi ∧ kHi ≤ 15708 / 10000)
    (ht : 0 ≤ tArg ∧ tArg ≤ 16 / 10000)
    (hEz : 0 ≤ Ezero)
    (hEtr : 2 * (zNorm * zNorm + wNorm * wNorm) ≤ Etrace) :
    7 / 1000 < traceSlackSq piVal ∧
    5 / 1000 < traceFactor d ∧
    traceFactor d * (pAbs * pAbs) ≤ 2 * (zNorm * zNorm + wNorm * wNorm) ∧
    kHi * tanUpperRat tArg < 3 / 1000 ∧
    0 ≤ Ezero + Etrace - (kHi * tanUpperRat tArg) * (pAbs * pAbs) ∧
    (0 < pAbs → 0 < Ezero + Etrace - (kHi * tanUpperRat tArg) * (pAbs * pAbs)) := by
  have hpi_lo : (314159 / 100000 : Rat) ≤ piVal := hpi.1
  have hpi_pos : 0 < piVal := by grind
  have hpi_ne : piVal ≠ 0 := by grind
  have hpi2_pos : 0 < piVal * piVal := Rat.mul_pos hpi_pos hpi_pos
  have hpi2_ne : piVal * piVal ≠ 0 := by grind
  -- 1. 7/1000 < traceSlackSq piVal
  have h_slack : 7 / 1000 < traceSlackSq piVal := by
    unfold traceSlackSq
    have h_pi_diff : 0 ≤ piVal - 314159 / 100000 := by grind
    have h_lo_nonneg : (0 : Rat) ≤ 314159 / 100000 := by grind
    have h_sq_lo : (314159 / 100000 : Rat) * (314159 / 100000) ≤ piVal * piVal := by
      have h1 : 0 ≤ (314159 / 100000 : Rat) * (piVal - 314159 / 100000) :=
        Rat.mul_nonneg h_lo_nonneg h_pi_diff
      have h2 : 0 ≤ piVal * (piVal - 314159 / 100000) :=
        Rat.mul_nonneg (Rat.le_of_lt hpi_pos) h_pi_diff
      grind
    have h_at_lo : (0 : Rat) < 493 * ((314159 / 100000 : Rat) * (314159 / 100000)) + 1000 * (314159 / 100000) - 8000 := by
      grind
    have h_num : (0 : Rat) < 493 * (piVal * piVal) + 1000 * piVal - 8000 := by
      grind
    have h_id : (1 / 2 + 1 / piVal - 8 / (piVal * piVal) - 7 / 1000) * (1000 * (piVal * piVal))
        = 493 * (piVal * piVal) + 1000 * piVal - 8000 := by
      have hinv1 : (1 / piVal) * (1000 * (piVal * piVal)) = 1000 * piVal := by
        rw [Rat.div_def, Rat.one_mul]
        calc piVal⁻¹ * (1000 * (piVal * piVal))
            = (piVal⁻¹ * piVal) * (1000 * piVal) := by grind
          _ = 1 * (1000 * piVal) := by rw [Rat.inv_mul_cancel piVal hpi_ne]
          _ = 1000 * piVal := Rat.one_mul _
      have hinv2 : (8 / (piVal * piVal)) * (1000 * (piVal * piVal)) = 8000 := by
        rw [Rat.div_def]
        calc (8 * (piVal * piVal)⁻¹) * (1000 * (piVal * piVal))
            = 8000 * ((piVal * piVal)⁻¹ * (piVal * piVal)) := by grind
          _ = 8000 * 1 := by rw [Rat.inv_mul_cancel _ hpi2_ne]
          _ = 8000 := Rat.mul_one _
      grind
    have h_prod_pos : 0 < (1 / 2 + 1 / piVal - 8 / (piVal * piVal) - 7 / 1000) * (1000 * (piVal * piVal)) := by
      rw [h_id]; exact h_num
    have h_den_pos : 0 < 1000 * (piVal * piVal) := Rat.mul_pos (by grind) hpi2_pos
    by_cases hgt : 7 / 1000 < 1 / 2 + 1 / piVal - 8 / (piVal * piVal)
    · exact hgt
    · have hle : 0 ≤ -(1 / 2 + 1 / piVal - 8 / (piVal * piVal) - 7 / 1000) := by grind
      have hnp := Rat.mul_nonneg hle (Rat.le_of_lt h_den_pos)
      grind
  -- 2. 5/1000 < traceFactor d
  have hd_gt : (83 / 1000 : Rat) < d := by
    by_cases hlt : (83 / 1000 : Rat) < d
    · exact hlt
    · have ha1 : 0 ≤ (83 / 1000 : Rat) - d := by grind
      have hb1 : (0 : Rat) ≤ 83 / 1000 + d := by grind
      have hm := Rat.mul_nonneg ha1 hb1
      have h2 : (83 / 1000 : Rat) * (83 / 1000) < 7 / 1000 := by grind
      grind
  have h1d_pos : 0 < 1 + d := by grind
  have h_fac_ratio : (83 / 1083 : Rat) < d / (1 + d) := by
    rw [rat_lt_div_iff_of_pos h1d_pos]
    have hmul : (0 : Rat) < 1000 * (d - 83 / 1000) := Rat.mul_pos (by grind) (by grind)
    grind
  have h_factor : 5 / 1000 < traceFactor d := by
    unfold traceFactor
    have h_diff_pos : 0 < d / (1 + d) - 83 / 1083 := by grind
    have h_sum_pos : 0 < d / (1 + d) + 83 / 1083 := by grind
    have hm := Rat.mul_pos h_diff_pos h_sum_pos
    have h_c : (5 / 1000 : Rat) < (83 / 1083) * (83 / 1083) := by grind
    grind
  -- 3. traceFactor d * (pAbs * pAbs) <= 2 * (zNorm^2 + wNorm^2)
  have h_proj_comb : d * pAbs ≤ (1 + d) * (wNorm + zNorm) := by
    have h1 : 0 ≤ d * (aAbs + zNorm - pAbs) :=
      Rat.mul_nonneg (Rat.le_of_lt hd_pos) (by grind)
    have h2 : 0 ≤ d * zNorm := Rat.mul_nonneg (Rat.le_of_lt hd_pos) hz
    have h3 : 0 ≤ d * wNorm := Rat.mul_nonneg (Rat.le_of_lt hd_pos) hw
    grind
  have h_ratio_p : (d / (1 + d)) * pAbs ≤ wNorm + zNorm := by
    have h1d_ne : 1 + d ≠ 0 := by grind
    have hlhs : ((d / (1 + d)) * pAbs) * (1 + d) = d * pAbs := by
      rw [Rat.div_def]
      calc (d * (1 + d)⁻¹ * pAbs) * (1 + d)
          = (d * pAbs) * ((1 + d)⁻¹ * (1 + d)) := by grind
        _ = (d * pAbs) * 1 := by rw [Rat.inv_mul_cancel _ h1d_ne]
        _ = d * pAbs := Rat.mul_one _
    by_cases hle : (d / (1 + d)) * pAbs ≤ wNorm + zNorm
    · exact hle
    · have hgt : 0 < (d / (1 + d)) * pAbs - (wNorm + zNorm) := by grind
      have hm := Rat.mul_pos hgt h1d_pos
      grind
  have h_quad : traceFactor d * (pAbs * pAbs) ≤ 2 * (zNorm * zNorm + wNorm * wNorm) := by
    unfold traceFactor
    have hd_diff : 0 ≤ (wNorm + zNorm) - (d / (1 + d)) * pAbs := by grind
    have hd_sum : 0 ≤ (wNorm + zNorm) + (d / (1 + d)) * pAbs := by
      have h_d1_nonneg : 0 ≤ d / (1 + d) := by
        rw [Rat.div_def]
        exact Rat.mul_nonneg (Rat.le_of_lt hd_pos) (Rat.le_of_lt (Rat.inv_pos.mpr h1d_pos))
      have h_dp : 0 ≤ (d / (1 + d)) * pAbs := Rat.mul_nonneg h_d1_nonneg hp
      grind
    have hm := Rat.mul_nonneg hd_diff hd_sum
    have h_zw : 0 ≤ (zNorm - wNorm) * (zNorm - wNorm) := rat_sq_nonneg (zNorm - wNorm)
    grind
  -- 4. kHi * tanUpperRat tArg < 3 / 1000
  have h_tan : kHi * tanUpperRat tArg < 3 / 1000 := by
    unfold tanUpperRat
    have ht0 : 0 ≤ tArg := ht.1
    have ht1 : tArg ≤ 16 / 10000 := ht.2
    have h1 : 0 ≤ (16 / 10000 : Rat) - tArg := by grind
    have h2 : 0 ≤ (16 / 10000 : Rat) + tArg := by grind
    have hm_t := Rat.mul_nonneg h1 h2
    have h_num_c : (16 / 10000 : Rat) * (16 / 10000) < 1 / 100 := by grind
    have hden_lo : (99 / 100 : Rat) < 1 - tArg * tArg := by grind
    have hden_pos : 0 < 1 - tArg * tArg := by grind
    have htan_le : tArg / (1 - tArg * tArg) ≤ (16 / 10000) / (99 / 100) := by
      rw [rat_div_le_iff_of_pos hden_pos]
      have h_ub_nonneg : 0 ≤ (16 / 10000 : Rat) / (99 / 100) := by grind
      have h_r1 := Rat.mul_nonneg h_ub_nonneg (by grind : 0 ≤ (1 - tArg * tArg) - 99 / 100)
      have h_r2 : ((16 / 10000 : Rat) / (99 / 100)) * (99 / 100) = 16 / 10000 := by grind
      grind
    have hk_pos : 0 ≤ kHi := Rat.le_of_lt hk.1
    have hk_le : 0 ≤ (15708 / 10000 : Rat) - kHi := by grind
    have ht_nonneg : 0 ≤ tArg / (1 - tArg * tArg) := by
      rw [Rat.div_def]
      exact Rat.mul_nonneg ht0 (Rat.le_of_lt (Rat.inv_pos.mpr hden_pos))
    have h_ub_nonneg : 0 ≤ (16 / 10000 : Rat) / (99 / 100) := by grind
    have hm1 := Rat.mul_nonneg hk_pos (by grind : 0 ≤ (16 / 10000 : Rat) / (99 / 100) - tArg / (1 - tArg * tArg))
    have hm2 := Rat.mul_nonneg hk_le h_ub_nonneg
    have h_c : (15708 / 10000 : Rat) * ((16 / 10000) / (99 / 100)) < 3 / 1000 := by grind
    grind
  -- 5 & 6. Positivity of full quadratic form lower bound
  have h_gap_pos : 0 < traceFactor d - kHi * tanUpperRat tArg := by grind
  have h_p2_nonneg : 0 ≤ pAbs * pAbs := rat_sq_nonneg pAbs
  have h_term_nonneg : 0 ≤ (traceFactor d - kHi * tanUpperRat tArg) * (pAbs * pAbs) :=
    Rat.mul_nonneg (Rat.le_of_lt h_gap_pos) h_p2_nonneg
  refine ⟨h_slack, h_factor, h_quad, h_tan, ?_, ?_⟩
  · grind
  · intro hp_pos
    have hp2_pos : 0 < pAbs * pAbs := Rat.mul_pos hp_pos hp_pos
    have h_strict : 0 < (traceFactor d - kHi * tanUpperRat tArg) * (pAbs * pAbs) :=
      Rat.mul_pos h_gap_pos hp2_pos
    grind

theorem waveguide_zero_trace_count
    (m : Nat) (s : Rat)
    (hs : 0 < s ∧ s < 1) :
    zeroTraceNeumannCount m + zeroTraceDirichletCount m = m ∧
    (∀ j : Nat, 1 ≤ j → (2 * (j : Rat) - 1 < (m : Rat) + s ↔ j ≤ zeroTraceNeumannCount m)) ∧
    (∀ j : Nat, 1 ≤ j → (2 * (j : Rat) < (m : Rat) + s ↔ j ≤ zeroTraceDirichletCount m)) ∧
    (m % 2 = 0 → zeroTraceNeumannCount m = m / 2 ∧ zeroTraceDirichletCount m = m / 2) ∧
    (m % 2 = 1 → zeroTraceNeumannCount m = m / 2 + 1 ∧ zeroTraceDirichletCount m = m / 2) := by
  unfold zeroTraceNeumannCount zeroTraceDirichletCount
  have hsum : (m + 1) / 2 + m / 2 = m := by omega
  have hs0 : 0 < s := hs.1
  have hs1 : s < 1 := hs.2
  refine ⟨hsum, ?_, ?_, ?_, ?_⟩
  · intro j _hj
    constructor
    · intro hlt
      by_cases hle : j ≤ (m + 1) / 2
      · exact hle
      · have hnat : m + 2 ≤ 2 * j := by omega
        have hrat : ((m + 2 : Nat) : Rat) ≤ ((2 * j : Nat) : Rat) := by exact_mod_cast hnat
        grind
    · intro hle
      have hnat : 2 * j ≤ m + 1 := by omega
      have hrat : ((2 * j : Nat) : Rat) ≤ ((m + 1 : Nat) : Rat) := by exact_mod_cast hnat
      grind
  · intro j _hj
    constructor
    · intro hlt
      by_cases hle : j ≤ m / 2
      · exact hle
      · have hnat : m + 1 ≤ 2 * j := by omega
        have hrat : ((m + 1 : Nat) : Rat) ≤ ((2 * j : Nat) : Rat) := by exact_mod_cast hnat
        grind
    · intro hle
      have hnat : 2 * j ≤ m := by omega
      have hrat : ((2 * j : Nat) : Rat) ≤ (m : Rat) := by exact_mod_cast hnat
      grind
  · intro heven
    omega
  · intro hodd
    omega

theorem waveguide_unique_crossing
    (m : Nat) (hm : 1 ≤ m)
    (lhs rhs : Rat → Rat)
    (sStar : Rat) (hsStar : 0 < sStar ∧ sStar < 1) :
    ((∀ s1 s2 : Rat, 0 ≤ s1 → s1 < s2 → s2 < 1 → lhs s1 < lhs s2) →
      (∀ s1 s2 : Rat, 0 ≤ s1 → s1 < s2 → s2 < 1 → rhs s2 ≤ rhs s1) →
      lhs sStar = rhs sStar →
      (∀ s : Rat, 0 ≤ s → s < 1 → lhs s = rhs s → s = sStar) ∧
      (∀ s : Rat, 0 ≤ s → s ≤ sStar → lhs s ≤ rhs s) ∧
      (∀ s : Rat, sStar < s → s < 1 → rhs s < lhs s)) ∧
    ((∀ s1 s2 : Rat, 0 ≤ s1 → s1 < s2 → s2 < 1 →
        lhs s1 / ((m : Rat) + s1) < lhs s2 / ((m : Rat) + s2)) →
      (∀ s1 s2 : Rat, 0 ≤ s1 → s1 < s2 → s2 < 1 →
        rhs s2 / ((m : Rat) + s2) ≤ rhs s1 / ((m : Rat) + s1)) →
      lhs sStar = rhs sStar →
      (∀ s : Rat, 0 ≤ s → s < 1 → lhs s = rhs s → s = sStar) ∧
      (∀ s : Rat, 0 ≤ s → s ≤ sStar → lhs s ≤ rhs s) ∧
      (∀ s : Rat, sStar < s → s < 1 → rhs s < lhs s)) ∧
    (∀ s1 s2 : Rat, 0 ≤ s1 → s1 < s2 → s2 < 1 →
      s1 / ((m : Rat) + s1) < s2 / ((m : Rat) + s2)) := by
  have hm_pos : (0 : Rat) < (m : Rat) := by exact_mod_cast hm
  refine ⟨?_, ?_, ?_⟩
  · intro hlhs hrhs heq
    have hs0 : 0 ≤ sStar := Rat.le_of_lt hsStar.1
    have hs1 : sStar < 1 := hsStar.2
    refine ⟨?_, ?_, ?_⟩
    · intro s hs_lo hs_hi hseq
      by_cases hlt : s < sStar
      · have h1 := hlhs s sStar hs_lo hlt hs1
        have h2 := hrhs s sStar hs_lo hlt hs1
        grind
      · by_cases hgt : sStar < s
        · have h1 := hlhs sStar s hs0 hgt hs_hi
          have h2 := hrhs sStar s hs0 hgt hs_hi
          grind
        · grind
    · intro s hs_lo hs_le
      by_cases hlt : s < sStar
      · have h1 := hlhs s sStar hs_lo hlt hs1
        have h2 := hrhs s sStar hs_lo hlt hs1
        grind
      · have hseq : s = sStar := by grind
        rw [hseq, heq]
        exact Rat.le_refl
    · intro s hs_gt hs_hi
      have h1 := hlhs sStar s hs0 hs_gt hs_hi
      have h2 := hrhs sStar s hs0 hs_gt hs_hi
      grind
  · intro hlhs hrhs heq
    have hs0 : 0 ≤ sStar := Rat.le_of_lt hsStar.1
    have hs1 : sStar < 1 := hsStar.2
    have h_ratio_eq : lhs sStar / ((m : Rat) + sStar) = rhs sStar / ((m : Rat) + sStar) := by
      rw [heq]
    refine ⟨?_, ?_, ?_⟩
    · intro s hs_lo hs_hi hseq
      by_cases hlt : s < sStar
      · have h1 := hlhs s sStar hs_lo hlt hs1
        have h2 := hrhs s sStar hs_lo hlt hs1
        have h3 : lhs s / ((m : Rat) + s) = rhs s / ((m : Rat) + s) := by rw [hseq]
        grind
      · by_cases hgt : sStar < s
        · have h1 := hlhs sStar s hs0 hgt hs_hi
          have h2 := hrhs sStar s hs0 hgt hs_hi
          have h3 : lhs s / ((m : Rat) + s) = rhs s / ((m : Rat) + s) := by rw [hseq]
          grind
        · grind
    · intro s hs_lo hs_le
      have hms : 0 < (m : Rat) + s := by grind
      by_cases hlt : s < sStar
      · have h1 := hlhs s sStar hs_lo hlt hs1
        have h2 := hrhs s sStar hs_lo hlt hs1
        have h3 : lhs s / ((m : Rat) + s) ≤ rhs s / ((m : Rat) + s) := by grind
        rw [Rat.div_def, Rat.div_def] at h3
        have h_diff_nonneg : 0 ≤ (rhs s - lhs s) * ((m : Rat) + s)⁻¹ := by grind
        have h_mul := Rat.mul_nonneg h_diff_nonneg (Rat.le_of_lt hms)
        have h_cancel : ((rhs s - lhs s) * ((m : Rat) + s)⁻¹) * ((m : Rat) + s) = rhs s - lhs s := by
          calc ((rhs s - lhs s) * ((m : Rat) + s)⁻¹) * ((m : Rat) + s)
              = (rhs s - lhs s) * (((m : Rat) + s)⁻¹ * ((m : Rat) + s)) := by grind
            _ = (rhs s - lhs s) * 1 := by rw [Rat.inv_mul_cancel _ (by grind)]
            _ = rhs s - lhs s := Rat.mul_one _
        rw [h_cancel] at h_mul
        grind
      · have hseq : s = sStar := by grind
        rw [hseq, heq]
        exact Rat.le_refl
    · intro s hs_gt hs_hi
      have hms : 0 < (m : Rat) + s := by grind
      have h1 := hlhs sStar s hs0 hs_gt hs_hi
      have h2 := hrhs sStar s hs0 hs_gt hs_hi
      have h3 : rhs s / ((m : Rat) + s) < lhs s / ((m : Rat) + s) := by grind
      rw [Rat.div_def, Rat.div_def] at h3
      have h_diff_pos : 0 < (lhs s - rhs s) * ((m : Rat) + s)⁻¹ := by grind
      have h_mul := Rat.mul_pos h_diff_pos hms
      have h_cancel : ((lhs s - rhs s) * ((m : Rat) + s)⁻¹) * ((m : Rat) + s) = lhs s - rhs s := by
        calc ((lhs s - rhs s) * ((m : Rat) + s)⁻¹) * ((m : Rat) + s)
            = (lhs s - rhs s) * (((m : Rat) + s)⁻¹ * ((m : Rat) + s)) := by grind
          _ = (lhs s - rhs s) * 1 := by rw [Rat.inv_mul_cancel _ (by grind)]
          _ = lhs s - rhs s := Rat.mul_one _
      rw [h_cancel] at h_mul
      grind
  · intro s1 s2 hs1_lo hs12 _hs2_hi
    have hd1 : 0 < (m : Rat) + s1 := by grind
    have hd2 : 0 < (m : Rat) + s2 := by grind
    have hd1_ne : (m : Rat) + s1 ≠ 0 := by grind
    have hd2_ne : (m : Rat) + s2 ≠ 0 := by grind
    have h_diff : s2 / ((m : Rat) + s2) - s1 / ((m : Rat) + s1) =
        ((m : Rat) * (s2 - s1)) / (((m : Rat) + s2) * ((m : Rat) + s1)) := by
      rw [Rat.div_def, Rat.div_def, Rat.div_def]
      rw [rat_prod_inv hd2_ne hd1_ne]
      have h1 : s2 * (((m : Rat) + s1)⁻¹ * ((m : Rat) + s1)) = s2 := by
        rw [Rat.inv_mul_cancel _ hd1_ne, Rat.mul_one]
      have h2 : s1 * (((m : Rat) + s2)⁻¹ * ((m : Rat) + s2)) = s1 := by
        rw [Rat.inv_mul_cancel _ hd2_ne, Rat.mul_one]
      calc s2 * ((m : Rat) + s2)⁻¹ - s1 * ((m : Rat) + s1)⁻¹
          = s2 * (((m : Rat) + s1)⁻¹ * ((m : Rat) + s1)) * ((m : Rat) + s2)⁻¹
            - s1 * (((m : Rat) + s2)⁻¹ * ((m : Rat) + s2)) * ((m : Rat) + s1)⁻¹ := by rw [h1, h2]
        _ = (s2 * ((m : Rat) + s1) - s1 * ((m : Rat) + s2)) *
            (((m : Rat) + s1)⁻¹ * ((m : Rat) + s2)⁻¹) := by grind
        _ = (m : Rat) * (s2 - s1) * (((m : Rat) + s1)⁻¹ * ((m : Rat) + s2)⁻¹) := by grind
    have h_num_pos : 0 < (m : Rat) * (s2 - s1) := Rat.mul_pos hm_pos (by grind)
    have h_den_pos : 0 < ((m : Rat) + s2) * ((m : Rat) + s1) := Rat.mul_pos hd2 hd1
    have h_pos : 0 < ((m : Rat) * (s2 - s1)) / (((m : Rat) + s2) * ((m : Rat) + s1)) := by
      rw [Rat.div_def]
      exact Rat.mul_pos h_num_pos (Rat.inv_pos.mpr h_den_pos)
    grind

theorem waveguide_exp_offset
    (k u u0 Finf Feven Fodd sInf sEven sOdd : Rat)
    (hk : 0 < k)
    (hu : 0 < u ∧ u ≤ u0 ∧ u0 < 1)
    (hFinf : 0 < Finf)
    (hFeven : tanhRat u * Finf ≤ Feven ∧ Feven < Finf)
    (hFodd : Finf < Fodd ∧ Fodd ≤ cothRat u * Finf)
    (hs_even_order : sEven < sInf ∧ k * k * (sInf - sEven) ≤ Finf - Feven)
    (hs_odd_order : sInf < sOdd ∧ k * k * (sOdd - sInf) ≤ Fodd - Finf) :
    0 < tanhRat u ∧ tanhRat u < 1 ∧ 1 < cothRat u ∧
    1 - tanhRat u = (2 * u) / (1 + u) ∧ 1 - tanhRat u < 2 * u ∧
    cothRat u - 1 = (2 * u) / (1 - u) ∧ cothRat u - 1 ≤ (2 / (1 - u0)) * u ∧
    0 < Finf - Feven ∧ Finf - Feven ≤ 2 * Finf * u ∧
    0 < Fodd - Finf ∧ Fodd - Finf ≤ (2 * Finf / (1 - u0)) * u ∧
    sEven < sInf ∧ sInf - sEven ≤ (2 * Finf / (k * k)) * u ∧
    sInf < sOdd ∧ sOdd - sInf ≤ (2 * Finf / ((k * k) * (1 - u0))) * u := by
  have hu_pos : 0 < u := hu.1
  have hu_le : u ≤ u0 := hu.2.1
  have hu0_lt : u0 < 1 := hu.2.2
  have hu_lt : u < 1 := by grind
  have h1pu_pos : 0 < 1 + u := by grind
  have h1mu_pos : 0 < 1 - u := by grind
  have h1mu0_pos : 0 < 1 - u0 := by grind
  have h1pu_ne : 1 + u ≠ 0 := by grind
  have h1mu_ne : 1 - u ≠ 0 := by grind
  have h1mu0_ne : 1 - u0 ≠ 0 := by grind
  have htanh_pos : 0 < tanhRat u := by
    unfold tanhRat
    rw [Rat.div_def]
    exact Rat.mul_pos h1mu_pos (Rat.inv_pos.mpr h1pu_pos)
  have htanh_lt1 : tanhRat u < 1 := by
    unfold tanhRat
    rw [rat_div_lt_iff_of_pos h1pu_pos]
    grind
  have hcoth_gt1 : 1 < cothRat u := by
    unfold cothRat
    rw [rat_lt_div_iff_of_pos h1mu_pos]
    grind
  have h_one_sub_tanh : 1 - tanhRat u = (2 * u) / (1 + u) := by
    unfold tanhRat
    rw [Rat.div_def, Rat.div_def]
    have h1 : (1 + u) * (1 + u)⁻¹ = 1 := Rat.mul_inv_cancel _ h1pu_ne
    calc 1 - (1 - u) * (1 + u)⁻¹
        = (1 + u) * (1 + u)⁻¹ - (1 - u) * (1 + u)⁻¹ := by rw [h1]
      _ = (2 * u) * (1 + u)⁻¹ := by grind
  have h_one_sub_tanh_lt : 1 - tanhRat u < 2 * u := by
    rw [h_one_sub_tanh, rat_div_lt_iff_of_pos h1pu_pos]
    have hu2 : 0 < 2 * (u * u) := Rat.mul_pos (by grind) (Rat.mul_pos hu_pos hu_pos)
    grind
  have h_coth_sub_one : cothRat u - 1 = (2 * u) / (1 - u) := by
    unfold cothRat
    rw [Rat.div_def, Rat.div_def]
    have h1 : (1 - u) * (1 - u)⁻¹ = 1 := Rat.mul_inv_cancel _ h1mu_ne
    calc (1 + u) * (1 - u)⁻¹ - 1
        = (1 + u) * (1 - u)⁻¹ - (1 - u) * (1 - u)⁻¹ := by rw [h1]
      _ = (2 * u) * (1 - u)⁻¹ := by grind
  have h_coth_sub_one_le : cothRat u - 1 ≤ (2 / (1 - u0)) * u := by
    rw [h_coth_sub_one]
    have h_diff_nonneg : 0 ≤ (1 - u) - (1 - u0) := by grind
    have h_rhs_eq : (2 / (1 - u0)) * u = (2 * u) / (1 - u0) := by
      rw [Rat.div_def, Rat.div_def]; grind
    rw [h_rhs_eq, rat_div_le_iff_of_pos h1mu_pos]
    rw [Rat.div_def]
    have h_eq : (2 * u) * (1 - u0)⁻¹ * (1 - u) - (2 * u) =
        (2 * u) * (1 - u0)⁻¹ * ((1 - u) - (1 - u0)) := by
      have h1 : (1 - u0) * (1 - u0)⁻¹ = 1 := Rat.mul_inv_cancel _ h1mu0_ne
      calc (2 * u) * (1 - u0)⁻¹ * (1 - u) - (2 * u)
          = (2 * u) * (1 - u0)⁻¹ * (1 - u) - (2 * u) * 1 := by rw [Rat.mul_one]
        _ = (2 * u) * (1 - u0)⁻¹ * (1 - u) - (2 * u) * ((1 - u0) * (1 - u0)⁻¹) := by rw [h1]
        _ = (2 * u) * (1 - u0)⁻¹ * ((1 - u) - (1 - u0)) := by grind
    have hp1 : 0 ≤ (2 * u) * (1 - u0)⁻¹ :=
      Rat.mul_nonneg (by grind) (Rat.le_of_lt (Rat.inv_pos.mpr h1mu0_pos))
    have hp2 := Rat.mul_nonneg hp1 h_diff_nonneg
    grind
  have h_Feven_pos_gap : 0 < Finf - Feven := by grind
  have h_Feven_le : Finf - Feven ≤ 2 * Finf * u := by
    have h3 := Rat.mul_nonneg (by grind : 0 ≤ 2 * u - (1 - tanhRat u)) (Rat.le_of_lt hFinf)
    grind
  have h_Fodd_pos_gap : 0 < Fodd - Finf := by grind
  have h_Fodd_le : Fodd - Finf ≤ (2 * Finf / (1 - u0)) * u := by
    have h3 := Rat.mul_nonneg (by grind : 0 ≤ (2 / (1 - u0)) * u - (cothRat u - 1)) (Rat.le_of_lt hFinf)
    have h4 : ((2 / (1 - u0)) * u) * Finf = (2 * Finf / (1 - u0)) * u := by
      rw [Rat.div_def, Rat.div_def]; grind
    grind
  have hk2_pos : 0 < k * k := Rat.mul_pos hk hk
  have hk2_ne : k * k ≠ 0 := by grind
  have hsEven_bound : sInf - sEven ≤ (2 * Finf / (k * k)) * u := by
    have h1 : k * k * (sInf - sEven) ≤ 2 * Finf * u := by grind
    have h2 : sInf - sEven ≤ (2 * Finf * u) / (k * k) := by
      rw [rat_le_div_iff_of_pos hk2_pos]
      grind
    have h3 : (2 * Finf * u) / (k * k) = (2 * Finf / (k * k)) * u := by
      rw [Rat.div_def, Rat.div_def]; grind
    grind
  have hsOdd_bound : sOdd - sInf ≤ (2 * Finf / ((k * k) * (1 - u0))) * u := by
    have h1 : k * k * (sOdd - sInf) ≤ (2 * Finf / (1 - u0)) * u := by grind
    have h2 : sOdd - sInf ≤ ((2 * Finf / (1 - u0)) * u) / (k * k) := by
      rw [rat_le_div_iff_of_pos hk2_pos]
      grind
    have h3 : ((2 * Finf / (1 - u0)) * u) / (k * k) = (2 * Finf / ((k * k) * (1 - u0))) * u := by
      rw [Rat.div_def, Rat.div_def, Rat.div_def, rat_prod_inv hk2_ne h1mu0_ne]
      grind
    grind
  refine ⟨htanh_pos, htanh_lt1, hcoth_gt1, h_one_sub_tanh, h_one_sub_tanh_lt,
    h_coth_sub_one, h_coth_sub_one_le, h_Feven_pos_gap, h_Feven_le,
    h_Fodd_pos_gap, h_Fodd_le, hs_even_order.1, hsEven_bound,
    hs_odd_order.1, hsOdd_bound⟩

/-- Regression checks for the active/complementary parity counts at m = 1, 2, 3:
    complementary parity is ceil(m/2) = zeroTraceNeumannCount (odd m) or
    zeroTraceDirichletCount (even m), while active parity is floor(m/2). -/
theorem waveguide_parity_regression :
    (zeroTraceNeumannCount 1 = 1 ∧ zeroTraceDirichletCount 1 = 0) ∧
    (zeroTraceNeumannCount 2 = 1 ∧ zeroTraceDirichletCount 2 = 1) ∧
    (zeroTraceNeumannCount 3 = 2 ∧ zeroTraceDirichletCount 3 = 1) := by
  decide

end WaveguideDelayed
