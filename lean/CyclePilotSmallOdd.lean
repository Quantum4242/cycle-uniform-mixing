import CyclePilotOddAxisPhysical

/-! C45 exact strict group certificate found by modular elimination over F43.
23 reflection representatives, 11 independent fibre equations, 12 free
coordinates. Every requirement below is checked by ordinary kernel decide. -/
namespace CyclePilotSmallOdd
open scoped BigOperators
open CyclePilotAxis CyclePilotProjection

def tag45 (j : ZMod 45) : ZMod 43 :=
  (![7,4,30,38,16,27,20,26,37,22,28,8,9,15,5,18,34,41,39,19,31,1,23,23,1,31,19,39,41,34,18,5,15,9,8,28,22,37,26,20,27,16,38,30,4] : Fin 45→ZMod 43) ⟨j.val,ZMod.val_lt j⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 5000000 in
theorem tag45_reflect : ∀ j,tag45 (-j)=tag45 j := by decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 5000000 in
theorem tag45_fibre_three : ∀ j : ZMod 45,
    ∑ l : Fin 3,tag45 (j+(l:ℕ) • (15:ZMod 45))=0 := by decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 5000000 in
theorem tag45_fibre_five : ∀ j : ZMod 45,
    ∑ l : Fin 5,tag45 (j+(l:ℕ) • (9:ZMod 45))=0 := by decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 10000000 in
theorem tag45_separates : ∀ x y,tag45 x=tag45 y → y=x ∨ y= -x := by decide

theorem finiteUniform45 :
    ∃ (T : List ℝ) (w : ℝ→ℝ), T≠[] ∧ (∀t∈T,0<t) ∧
      (∀t∈T,0≤w t) ∧ (T.map w).sum=1 ∧
      ∀ i j : ZMod 45,
        (T.map (fun t=>w t*Complex.normSq
          (CyclePilotMatrix.evolution CyclePilotFourier.adj t i j))).sum = 1/45 := by
  apply finiteUniform_odd_reflection_label (by decide) (by decide) tag45
  · intro v hv
    apply real_relation_all_orders (by decide) v tag45 hv
    · exact tag45_reflect
    · intro p hp hd j
      have he : p∣3*(3*5) := hd
      rcases hp.dvd_mul.mp he with h₃|h35
      · have hp3 := (Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 3)).1 h₃
        subst p
        exact tag45_fibre_three j
      · rcases hp.dvd_mul.mp h35 with h₃|h₅
        · have hp3 := (Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 3)).1 h₃
          subst p
          exact tag45_fibre_three j
        · have hp5 := (Nat.prime_dvd_prime_iff_eq hp (by decide : Nat.Prime 5)).1 h₅
          subst p
          exact tag45_fibre_five j
    · intro j hj
      exact False.elim (odd_eigenvalue_ne_zero (by decide : Odd 45) j hj)
  · exact tag45_separates
  · rw [ZMod.card]; decide
  · rw [ZMod.card]; decide

#print axioms tag45_reflect
#print axioms tag45_fibre_three
#print axioms tag45_fibre_five
#print axioms tag45_separates
#print axioms finiteUniform45
end CyclePilotSmallOdd

