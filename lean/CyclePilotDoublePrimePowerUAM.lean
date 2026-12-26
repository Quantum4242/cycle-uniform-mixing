import CyclePilotDoublePrimePowerPhase

/-! Exact finite positive-time mixing for every twice-odd prime power. -/
noncomputable section
set_option maxHeartbeats 800000
namespace CyclePilotDoublePrimePowerUAM
open scoped BigOperators
open Finset AddChar CyclePilotFourier CyclePilotCorrelation CyclePilotOddGapCount
open CyclePilotPrimePowerPhysical CyclePilotDoubleOddSpectrum CyclePilotEvenGapCount CyclePilotDoublePrimePowerPhase
open CyclePilotCharacterWindow CyclePilotPhaseSynthesis CyclePilotCosineAlgebra CyclePilotCorrection CyclePilotMomentInterface

variable {h k : ℕ} [NeZero ((2*h+1)^(k+1))] [NeZero (2*((2*h+1)^(k+1)))]

local notation "m" => (2*h+1)^(k+1)
local notation "p" => (2*h+1)
local notation "M" => (m-1)

def signedLabel (x : ZMod (2*m)) : ZMod M × ZMod p :=
    paritySign x • (primePowerLabel (oddPart x), (1 : ZMod p))

theorem phase_pair (hp : Nat.Prime p) [NeZero M]
    (hm : 3 ≤ m) (x y : ZMod (2*m)) (hxy : lam x ≠ lam y) :
    (∑ j : PhaseIndex M p, phaseWeight M p *
      (ch (productCircle j.1.val j.2) (signedLabel x - signedLabel y)).re) =
      if x.val % 2 = y.val % 2 then -1/(((M:ℕ):ℝ)-1) else 0 := by
  classical
  have hp3 : 3 ≤ p := by have := hp.two_le; omega
  have hodd : Odd m := (show Odd p from ⟨h, by ring⟩).pow
  have hM : 2 ≤ M := by omega
  letI : Fact (Nat.Prime p) := ⟨hp⟩
  have htwo : (2 : ZMod p) ≠ 0 := by
    have hu : IsUnit (2 : ZMod p) :=
      (ZMod.isUnit_iff_coprime 2 p).2 (show Odd p from ⟨h, by ring⟩).coprime_two_left
    exact hu.ne_zero
  by_cases he : x.val % 2 = y.val % 2
  · rw [if_pos he]
    apply phase_mean_same hM
    · have hn : primePowerLabel (oddPart x) ≠ primePowerLabel (oddPart y) := by
        intro heq
        have hl := (prime_power_label_eq_iff_lam_eq hp _ _).mp heq
        apply hxy
        rw [lam_signed hodd x, lam_signed hodd y, hl]
        simp [paritySign,he]
      unfold signedLabel paritySign
      by_cases hx : x.val % 2 = 0
      · have hy : y.val % 2 = 0 := he.symm.trans hx
        simpa [hx,hy,sub_ne_zero] using hn
      · have hy : y.val % 2 ≠ 0 := fun hy => hx (he.trans hy)
        simp only [hx,hy,ite_false,neg_smul,one_zsmul,Prod.fst_sub,Prod.fst_neg]
        intro hz
        apply hn
        linear_combination -hz
    · unfold signedLabel paritySign
      by_cases hx : x.val % 2 = 0
      · have hy : y.val % 2 = 0 := he.symm.trans hx
        simp [hx,hy]
      · have hy : y.val % 2 ≠ 0 := fun hy => hx (he.trans hy)
        simp [hx,hy]
  · rw [if_neg he]
    apply phase_mean_cross
    unfold signedLabel paritySign
    by_cases hx : x.val % 2 = 0
    · have hy : y.val % 2 ≠ 0 := by omega
      simpa [hx,hy,sub_neg_eq_add,one_add_one_eq_two] using htwo
    · have hy : y.val % 2 = 0 := by omega
      simp [hx,hy]
      intro heq
      apply htwo
      linear_combination -heq

theorem finiteUniform_doublePrimePower (hp : Nat.Prime p) :
    ∃ (T : List ℝ) (w : ℝ → ℝ), T ≠ [] ∧ (∀ t ∈ T, 0 < t) ∧
      (∀ t ∈ T, 0 ≤ w t) ∧ (T.map w).sum = 1 ∧
      ∀ i j : ZMod (2*m),
        (T.map (fun t => w t * Complex.normSq (CyclePilotMatrix.evolution CyclePilotFourier.adj t i j))).sum =
          1 / (2*m : ℕ) := by
  classical
  have hp3 : 3 ≤ p := by have := hp.two_le; omega
  have hm : 3 ≤ m := by
    rw [pow_succ]
    exact hp3.trans (Nat.le_mul_of_pos_left _ (pow_pos (by omega) _))
  have hn : 3 ≤ 2*m := by omega
  have hM : 2 ≤ M := by omega
  letI : NeZero M := ⟨by omega⟩
  let a : ZMod (2*m) → ℝ := lam
  let g : ZMod (2*m) → ZMod M × ZMod p := signedLabel
  have hs : sound a g := doublePrimePower_sound hp
  let Ω := gapFrequencies (2*m)
  have hwords : ∀ v ∈ Ω, ∃ w : ZMod (2*m) → ℤ, freq a w = v := by
    intro v hv
    unfold Ω gapFrequencies at hv
    obtain ⟨himage, hpos⟩ := Finset.mem_filter.mp hv
    obtain ⟨d, _, rfl⟩ := Finset.mem_image.mp himage
    by_cases h : 0 ≤ lam (d.2+d.1)-lam d.2
    · refine ⟨differenceWord (d.2+d.1) d.2, ?_⟩
      rw [abs_of_nonneg h]
      simpa [freq,a,zsmul_eq_mul] using differenceWord_sum lam (d.2+d.1) d.2
    · refine ⟨differenceWord d.2 (d.2+d.1), ?_⟩
      rw [abs_of_neg (lt_of_not_ge h), neg_sub]
      simpa [freq,a,zsmul_eq_mul] using differenceWord_sum lam d.2 (d.2+d.1)
  choose w hw using hwords
  let words : ℝ → ZMod (2*m) → ℤ := fun v => if hv : v∈Ω then w v hv else 0
  have hwf (v : ℝ) (hv : v ∈ Ω) : freq a (words v) = v := by simpa [words,hv] using hw v hv
  let J := PhaseIndex M p
  let χ : J → AddChar (ZMod M × ZMod p) Circle := fun j => productCircle j.1.val j.2
  let q : J → ℝ := fun _ => phaseWeight M p
  let ε : ℝ := 1/((M:ℕ):ℝ)
  have hMR : (2:ℝ) ≤ ((M:ℕ):ℝ) := Nat.cast_le.mpr hM
  have hpR : (0:ℝ) < ((p:ℕ):ℝ) := Nat.cast_pos.mpr (by omega : 0<p)
  have hq : ∀ j, 0 ≤ q j := by
    intro j
    dsimp [q,phaseWeight]
    exact div_nonneg (by norm_num) (mul_nonneg (by linarith) hpR.le)
  have hqm : ∑ j, q j = 1 := phaseWeight_mass hM
  have hε : 0 < ε := by dsimp [ε]; positivity
  have hε1 : ε ≤ 1 := by dsimp [ε]; apply (div_le_iff₀ (by linarith : (0:ℝ)<((M:ℕ):ℝ))).2; nlinarith
  obtain ⟨P,hPct,hPpos,hPmom⟩ :=
    positive_phase_density a g hs χ q hq hqm ε hε hε1 Ω words gapFrequencies_pos hwf
  have hpair (x y : ZMod (2*m)) (hz : lam x ≠ lam y) :
      moment P (lam x-lam y) = if x.val % 2 = y.val % 2 then -1/((M:ℕ):ℝ) else 0 := by
    have hv : |lam x-lam y| ∈ Ω := by
      unfold Ω gapFrequencies
      apply Finset.mem_filter.mpr
      refine ⟨Finset.mem_image.mpr ⟨(x-y,y),Finset.mem_univ _,?_⟩,abs_pos.mpr (sub_ne_zero.mpr hz)⟩
      simp [sub_add_cancel]
    rw [← moment_abs, hPmom _ hv]
    by_cases h : 0 ≤ lam x-lam y
    · have hf : freq a (differenceWord x y) = |lam x-lam y| := by
        rw [abs_of_nonneg h]
        simpa [freq,a,zsmul_eq_mul] using differenceWord_sum lam x y
      have ht := label_eq_of_freq_eq a g hs (words |lam x-lam y|) (differenceWord x y) ((hwf _ hv).trans hf.symm)
      rw [target,ht]
      change (1-ε)*∑ j : J, q j * (ch (χ j) (∑ i,differenceWord x y i • g i)).re = _
      rw [differenceWord_sum]
      change (1-ε)* (∑ j : PhaseIndex M p, phaseWeight M p *
        (ch (productCircle j.1.val j.2) (signedLabel x-signedLabel y)).re) = _
      rw [phase_pair hp hm x y hz]
      by_cases he : x.val % 2 = y.val % 2
      · rw [if_pos he,if_pos he]
        exact slack_identity _ (by linarith)
      · rw [if_neg he,if_neg he,mul_zero]
    · have hf : freq a (differenceWord y x) = |lam x-lam y| := by
        rw [abs_of_neg (lt_of_not_ge h),neg_sub]
        simpa [freq,a,zsmul_eq_mul] using differenceWord_sum lam y x
      have ht := label_eq_of_freq_eq a g hs (words |lam x-lam y|) (differenceWord y x) ((hwf _ hv).trans hf.symm)
      rw [target,ht]
      change (1-ε)*∑ j : J, q j * (ch (χ j) (∑ i,differenceWord y x i • g i)).re = _
      rw [differenceWord_sum]
      change (1-ε)* (∑ j : PhaseIndex M p, phaseWeight M p *
        (ch (productCircle j.1.val j.2) (signedLabel y-signedLabel x)).re) = _
      rw [phase_pair hp hm y x (Ne.symm hz)]
      by_cases he : x.val % 2 = y.val % 2
      · rw [if_pos he,if_pos he.symm]
        exact slack_identity _ (by linarith)
      · rw [if_neg he,if_neg (Ne.symm he),mul_zero]
  apply finiteUniform_corrected hn P Ω (moment P) 0
    (by rw [hPct]; norm_num) gapFrequencies_pos hPpos
    (by simp) (fun d _ q hq hz => gapFrequencies_cover d q hq hz)
  intro d hd
  unfold correlationTerms
  simp only [List.map_map,Function.comp_def,one_mul]
  have hsum : (Finset.univ.toList.map (fun x : ZMod (2*m) =>
      if lam (x+d)-lam x=0 then ct P else moment P |lam (x+d)-lam x|)).sum =
      ∑ x : ZMod (2*m), if lam (x+d)-lam x=0 then ct P else moment P |lam (x+d)-lam x| := by
    conv => rhs; rw [← Finset.univ.toList_toFinset,List.sum_toFinset _ Finset.univ.nodup_toList]
  rw [hsum]
  have ht (x : ZMod (2*m)) :
      (if lam (x+d)-lam x=0 then ct P else moment P |lam (x+d)-lam x|) =
        (if lam (x+d)=lam x then 1 else if (x+d).val%2=x.val%2 then -1/((M:ℕ):ℝ) else 0) := by
    by_cases hh : lam (x+d)=lam x
    · simp [hh,hPct]
    · rw [if_neg (sub_ne_zero.mpr hh),if_neg hh,moment_abs,hpair _ _ hh]
  simp_rw [ht]
  rw [parity_target_sum d hd]
  split_ifs
  · have hnum : ((2*m:ℕ):ℝ)-2 = 2*((M:ℕ):ℝ) := by
      rw [Nat.cast_mul, Nat.cast_sub (by omega : 1≤m)]
      norm_num
      <;> ring
    rw [hnum]
    field_simp [show ((M:ℕ):ℝ) ≠ 0 by linarith]
    <;> ring
  · rfl

#print axioms phase_pair
#print axioms finiteUniform_doublePrimePower
end CyclePilotDoublePrimePowerUAM
