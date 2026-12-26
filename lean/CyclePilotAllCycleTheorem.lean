import CyclePilotAllCycles
import CyclePilotOutsideCoreAll
import CyclePilotCorePhysicalAll

/-! All ordinary cycles have an exact finite positive-time uniform
average mixing law. The sole numerical hypothesis is n ≥ 3. -/
noncomputable section
namespace CyclePilotAllCycles
open scoped BigOperators
open CyclePilotRadical CyclePilotCoreEnvelope CyclePilotCycleStartFactor

theorem finiteUniform_double_all : OddDoubleClass := by
  intro m _ hm ho
  by_cases hc : 15∣m ∨ 21∣m
  · exact finiteUniform_double_core ho hc
  · exact finiteUniform_double_outside_core ho hm hc

theorem finiteUniform_all (n : ℕ) [NeZero n] (hn : 3≤n) : residueLaw n :=
  finiteUniform_all_of_double finiteUniform_double_all n hn

/-- This exported theorem needs no additional typeclass hypothesis. -/
theorem finiteUniform_all_order (n : ℕ) (hn : 3≤n) :
    @residueLaw n ⟨by omega⟩ := by
  letI : NeZero n := ⟨by omega⟩
  exact finiteUniform_all n hn

theorem finiteUniform_all_bounded (n : ℕ) [NeZero n] (hn : 3≤n) :
    ∃ S : Finset ℝ, ∃ q : ℝ → ℝ,
      S.Nonempty ∧ S.card ≤ n/2+1 ∧ (∀ t ∈ S, 0<t ∧ 0<q t) ∧
      ∑ t ∈ S, q t = 1 ∧ ∀ i j : ZMod n,
        ∑ t ∈ S, q t * Complex.normSq
          (CyclePilotMatrix.evolution CyclePilotFourier.adj t i j) = 1/(n:ℝ) :=
  finiteUniform_all_bounded_of_double finiteUniform_double_all n hn

#print axioms finiteUniform_double_all
#print axioms finiteUniform_all
#print axioms finiteUniform_all_order
#print axioms finiteUniform_all_bounded
end CyclePilotAllCycles
