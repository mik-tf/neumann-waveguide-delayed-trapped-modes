/-!
Compact statement-audit boundary (`MT-434`) for:
Exact Delayed Trapped-Mode Transitions in a 2D Neumann Waveguide
with Symmetric Rectangle.
-/
namespace WaveguideDelayed

def traceSlackSq (piVal : Rat) : Rat :=
  1 / 2 + 1 / piVal - 8 / (piVal * piVal)

def traceFactor (d : Rat) : Rat :=
  (d / (1 + d)) * (d / (1 + d))

def tanUpperRat (x : Rat) : Rat :=
  x / (1 - x * x)

def tanhRat (u : Rat) : Rat :=
  (1 - u) / (1 + u)

def cothRat (u : Rat) : Rat :=
  (1 + u) / (1 - u)

def zeroTraceNeumannCount (m : Nat) : Nat :=
  (m + 1) / 2

def zeroTraceDirichletCount (m : Nat) : Nat :=
  m / 2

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
  sorry

theorem waveguide_zero_trace_count
    (m : Nat) (s : Rat)
    (hs : 0 < s ∧ s < 1) :
    zeroTraceNeumannCount m + zeroTraceDirichletCount m = m ∧
    (∀ j : Nat, 1 ≤ j → (2 * (j : Rat) - 1 < (m : Rat) + s ↔ j ≤ zeroTraceNeumannCount m)) ∧
    (∀ j : Nat, 1 ≤ j → (2 * (j : Rat) < (m : Rat) + s ↔ j ≤ zeroTraceDirichletCount m)) ∧
    (m % 2 = 0 → zeroTraceNeumannCount m = m / 2 ∧ zeroTraceDirichletCount m = m / 2) ∧
    (m % 2 = 1 → zeroTraceNeumannCount m = m / 2 + 1 ∧ zeroTraceDirichletCount m = m / 2) := by
  sorry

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
  sorry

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
  sorry

end WaveguideDelayed
