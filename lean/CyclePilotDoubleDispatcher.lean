import CyclePilotCanonicalRadicalLift
import CyclePilotDoublePrimePowerUAM

/-! Reduction of all twice-odd orders to mixed-prime half-orders,
reusing the certified prime-power physical theorem. -/
noncomputable section
namespace CyclePilotAllCycles
open CyclePilotRadical

/-- Odd-double random-time uniformity for all valid cycle orders. -/
def OddDoubleClass : Prop :=
  ∀ (m : ℕ) [NeZero m], 3≤m → Odd m → residueLaw (2*m)

/-- The mixed-prime half-order class. -/
def MixedDoubleClass : Prop :=
  ∀ (m : ℕ) [NeZero m], 3≤m → Odd m →
    ¬Nat.Prime (radical m) → residueLaw (2*m)

theorem oddDouble_of_mixed (R : MixedDoubleClass) : OddDoubleClass := by
  intro m _ hm ho
  by_cases hp : Nat.Prime (radical m)
  · have hpow : m=(radical m)^m.primeFactorsList.length :=
      Nat.eq_prime_pow_of_unique_prime_dvd (NeZero.ne m) (fun hq hd=>
        (Nat.prime_dvd_prime_iff_eq hq hp).mp (radical_prime_cover (NeZero.ne m) hq hd))
    obtain ⟨h,heq⟩ := radical_odd ho
    rw [heq] at hpow hp
    cases hk : m.primeFactorsList.length with
    | zero => rw [hk,pow_zero] at hpow; omega
    | succ k =>
      rw [hk] at hpow
      letI : NeZero ((2*h+1)^(k+1)) := ⟨pow_ne_zero _ (by omega)⟩
      have H : residueLaw (2*((2*h+1)^(k+1))) :=
        CyclePilotDoublePrimePowerUAM.finiteUniform_doublePrimePower hp
      exact residueLaw_congr (congrArg (2*·) hpow.symm) H
  · exact R m hm ho hp

#print axioms oddDouble_of_mixed
end CyclePilotAllCycles
