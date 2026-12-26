import CyclePilotExcessThreeRoot
import CyclePilotSmallOdd

/-! All odd cyclic orders with the single finite C45 case isolated.
Prime-power, squarefree, radical excess≥5 and excess-three mixed classes
are disjoint and collectively exhaustive. -/
noncomputable section
open scoped BigOperators
namespace CyclePilotPrimeList
open CyclePilotAxis CyclePilotTuple CyclePilotRadical
variable {N : ℕ} [NeZero N]

theorem finiteUniform_all_odd_except45 (hn : 1<N) (ho : Odd N)
    (h45 : N≠45) : residueLaw N := by
  classical
  by_cases h3 : 3∣N
  · by_cases hother : ∃p : ℕ,Nat.Prime p ∧ p∣N ∧ 5≤p
    · by_cases hM1 : excess N=1
      · have hs := excess_mul_radical N
        rw [hM1,one_mul] at hs
        exact finiteUniform_all_odd_squarefree hn ho (hs ▸ radical_squarefree N)
      · have hMpos : 0<excess N := by
          have h := excess_mul_radical N
          by_contra! hz
          rw [Nat.eq_zero_of_le_zero hz,zero_mul] at h
          omega
        have hModd := excess_odd ho
        by_cases hM3 : excess N=3
        · by_cases h7 : ∃p : ℕ,Nat.Prime p ∧ p∣N ∧ 7≤p
          · exact finiteUniform_ternary_excess_three hn ho h3 hM3 h7
          · exfalso
            obtain ⟨p,hp,hd,hp5⟩ := hother
            obtain ⟨lo,r,he,hlo,hr,hord,hlt⟩ := ordered_ternary_split (N:=radical N)
              (radical_odd ho) (radical_prime_cover (NeZero.ne N) (by decide) h3)
              ⟨p,hp,radical_prime_cover (NeZero.ne N) hp hd,hp5⟩
            have hrD : r.val∣radical N := (prime_mem _ r).mp
              (he ▸ List.mem_cons_of_mem _ (List.mem_append_right lo (by simp)))
            have hr7 : ¬ 7≤r.val := fun h=>h7 ⟨r.val,r.property,hrD.trans (radical_dvd N),h⟩
            have hr5 : r.val=5 := by
              by_contra! h
              have h6 : r.val=6 := by omega
              have hp := r.property
              rw [h6] at hp
              exact (by decide : ¬Nat.Prime 6) hp
            have hlo0 : lo=[] := by
              cases lo with
              | nil => rfl
              | cons p ps =>
                have h := hlo p (List.mem_cons_self ..)
                have h' := hlt p (List.mem_cons_self ..)
                omega
            have hN := ordered_product (N:=radical N) (radical_squarefree N)
            rw [he,hlo0] at hN
            change 3*(r.val*1)=radical N at hN
            rw [hr5] at hN
            have hprod := excess_mul_radical N
            rw [hM3] at hprod
            exact h45 (by omega)
        · have hM5 : 5≤excess N := by obtain ⟨k,hk⟩ := hModd; omega
          exact finiteUniform_ternary_mixed_excess hn ho h3 hother hM5
    · have hN : N=3^N.primeFactorsList.length := by
        apply Nat.eq_prime_pow_of_unique_prime_dvd (NeZero.ne N)
        intro p hp hd
        rcases odd_prime_ge_five_or_three ho ⟨p,hp⟩ hd with h|h
        · exact h
        · exact False.elim (hother ⟨p,hp,hd,h⟩)
      cases hk : N.primeFactorsList.length with
      | zero => rw [hk,pow_zero] at hN; omega
      | succ k =>
        rw [hk] at hN
        letI : NeZero (3^(k+1)) := ⟨pow_ne_zero _ (by decide)⟩
        have hC : residueLaw (3^(k+1)) :=
          CyclePilotPrimePowerCharacterUAM.finiteUniform_primePower (h:=1) (k:=k) (by decide)
        exact residueLaw_congr hN.symm hC
  · exact finiteUniform_all_large_primes hn ho (fun p hp hd=>by
      rcases odd_prime_ge_five_or_three ho ⟨p,hp⟩ hd with h|h
      · change p=3 at h
        exact False.elim (h3 (h ▸ hd))
      · exact h)

theorem finiteUniform_all_odd_of45 (h45 : residueLaw 45) (hn : 1<N) (ho : Odd N) :
    residueLaw N := by
  by_cases h : N=45
  · exact residueLaw_congr h.symm h45
  · exact finiteUniform_all_odd_except45 hn ho h

theorem finiteUniform_all_odd (hn : 1<N) (ho : Odd N) : residueLaw N :=
  finiteUniform_all_odd_of45 CyclePilotSmallOdd.finiteUniform45 hn ho

#print axioms finiteUniform_all_odd
#print axioms finiteUniform_all_odd_except45
#print axioms finiteUniform_all_odd_of45
end CyclePilotPrimeList

