import CyclePilotAllOdd
import CyclePilotDyadicAll
import CyclePilotInverseReadout
import CyclePilotDoubleDispatcher

/-! Dispatch the all-cycle existence theorem from the outstanding mixed
twice-odd class. The certified prime-power theorem is reused in the
double dispatcher. -/
noncomputable section
namespace CyclePilotAllCycles
open scoped BigOperators
open CyclePilotRadical

/-- The all-cycle theorem follows once the odd-double class is established.
The C4 witness is included in the four-divisible theorem. -/
theorem finiteUniform_all_of_double (D : OddDoubleClass)
    (n : ℕ) [NeZero n] (hn : 3≤n) : residueLaw n := by
  by_cases ho : Odd n
  · exact CyclePilotPrimeList.finiteUniform_all_odd (by omega) ho
  · obtain ⟨m,hm⟩ := Nat.not_odd_iff_even.mp ho
    have hnm : n=2*m := by omega
    by_cases hmo : Odd m
    · letI : NeZero m := ⟨by omega⟩
      have hm3 : 3≤m := by obtain ⟨k,hk⟩ := hmo; omega
      exact residueLaw_congr hnm.symm (D m hm3 hmo)
    · obtain ⟨k,hk⟩ := Nat.not_odd_iff_even.mp hmo
      exact CyclePilotDyadicAll.finiteUniform_four_dvd n ⟨k,by omega⟩

/-- Finite positive-time sampling with distinct positive-weight times and
the general Carathéodory upper bound. No assertion of minimal support. -/
theorem finiteUniform_all_bounded_of_double (D : OddDoubleClass)
    (n : ℕ) [NeZero n] (hn : 3≤n) :
    ∃ S : Finset ℝ, ∃ q : ℝ → ℝ,
      S.Nonempty ∧ S.card ≤ n/2+1 ∧ (∀ t ∈ S, 0<t ∧ 0<q t) ∧
      ∑ t ∈ S, q t = 1 ∧ ∀ i j : ZMod n,
        ∑ t ∈ S, q t * Complex.normSq
          (CyclePilotMatrix.evolution CyclePilotFourier.adj t i j) = 1/(n:ℝ) := by
  obtain ⟨T, w, _, ht, hw, hm, hu⟩ := finiteUniform_all_of_double D n hn
  obtain ⟨S,q,hs,hc,hpos,hmass,hu'⟩ :=
    CyclePilotCycleSupport.compress_physical_law hn T w hw ht hm hu
  exact ⟨S,q,hs,hc,fun t ht => (hpos t ht).2,hmass,hu'⟩

/-- Exact all-cycle existence, conditional only on the mixed
odd-double orders. -/
theorem finiteUniform_all_of_mixed (R : MixedDoubleClass)
    (n : ℕ) [NeZero n] (hn : 3≤n) : residueLaw n :=
  finiteUniform_all_of_double (oddDouble_of_mixed R) n hn

#print axioms finiteUniform_all_of_mixed
#print axioms finiteUniform_all_of_double
#print axioms finiteUniform_all_bounded_of_double
end CyclePilotAllCycles
