import KUOS.Architecture.QiC60ZhouyiV7_140

/-! Orbit inclusion and local five-phase / six-line coverage.
Copyright Hidetoshi Itakura / 板倉英俊. -/
namespace KUOS.Architecture.MandalaInclusionV1
open KUOS.Architecture.QiC60SharedEdgeV7140
set_option autoImplicit false
set_option warningAsError true
set_option maxHeartbeats 2000000

section
variable {X : Type*} (T : X → X) (C : Set X)

def Covered : Prop := ∀ x : X, ∃ k : ℕ, T^[k] x ∈ C

def NoTrap : Prop :=
  ¬ ∃ A : Set X, A.Nonempty ∧ (∀ x ∈ A, x ∉ C) ∧ ∀ x ∈ A, T x ∈ A

def Ranked : Prop := ∃ r : X → ℕ, ∀ x ∉ C, r (T x) < r x

theorem noTrapIff : NoTrap T C ↔ Covered T C := by
  constructor
  · intro h x
    by_contra hx
    let A : Set X := {y | ¬ ∃ k : ℕ, T^[k] y ∈ C}
    refine h ⟨A, ⟨x,hx⟩, ?_, ?_⟩
    · intro y hy e
      exact hy ⟨0,e⟩
    · intro y hy e
      obtain ⟨n,hn⟩ := e
      exact hy ⟨n+1, by rw [Function.iterate_succ_apply]; exact hn⟩
  · rintro h ⟨A,⟨x,hx⟩,outside,step⟩
    obtain ⟨k,hk⟩ := h x
    refine outside _ ?_ hk
    clear hk
    induction k with
    | zero => exact hx
    | succ k ih =>
      rw [Function.iterate_succ_apply']
      exact step _ ih

theorem rankOfCover (h : Covered T C) : Ranked T C := by
  classical
  refine ⟨fun x => Nat.find (h x), ?_⟩
  intro x hx
  have hit : T^[Nat.find (h x)] x ∈ C := Nat.find_spec (h x)
  change Nat.find (h (T x)) < Nat.find (h x)
  cases e : Nat.find (h x) with
  | zero =>
    rw [e] at hit
    exact (hx hit).elim
  | succ k =>
    rw [e, Function.iterate_succ_apply] at hit
    exact Nat.lt_succ_of_le (Nat.find_min' (h (T x)) hit)

theorem boundedHit (r : X → ℕ) (hr : ∀ x ∉ C, r (T x) < r x)
    (n : ℕ) (x : X) (hx : r x ≤ n) : ∃ k ≤ n, T^[k] x ∈ C := by
  induction n generalizing x with
  | zero =>
    refine ⟨0,le_rfl,?_⟩
    change x ∈ C
    by_contra e
    have := hr x e
    omega
  | succ n ih =>
    by_cases e : x ∈ C
    · exact ⟨0,Nat.zero_le _,e⟩
    have := hr x e
    obtain ⟨k,hk,hit⟩ := ih (T x) (by omega)
    exact ⟨k+1,Nat.succ_le_succ hk,by rw [Function.iterate_succ_apply]; exact hit⟩

theorem rankIff : Ranked T C ↔ Covered T C := by
  refine ⟨?_,rankOfCover T C⟩
  rintro ⟨r,hr⟩ x
  obtain ⟨k,_,hit⟩ := boundedHit T C r hr (r x) x le_rfl
  exact ⟨k,hit⟩

theorem inclusionIff :
    (Covered T C ↔ NoTrap T C) ∧ (NoTrap T C ↔ Ranked T C) ∧
    (Ranked T C ↔ Covered T C) :=
  ⟨(noTrapIff T C).symm,(noTrapIff T C).trans (rankIff T C).symm,rankIff T C⟩
end

def readPair (n : ℕ) : Fin 5 × Fin 64 :=
  (⟨n % 5,Nat.mod_lt _ (by decide)⟩,⟨n % 64,Nat.mod_lt _ (by decide)⟩)

theorem sameReading (m n : ℕ) : readPair m = readPair n ↔ m % 320 = n % 320 := by
  constructor
  · intro h
    have a : m % 5 = n % 5 := congrArg (fun z => z.1.val) h
    have b : m % 64 = n % 64 := congrArg (fun z => z.2.val) h
    have d : (m : ℤ) - n = 320 *
        (13 * (↑(m/64) - ↑(n/64)) - (↑(m/5) - ↑(n/5))) := by omega
    have e : (↑(m % 320) : ℤ) - ↑(n % 320) = 320 *
        (13 * (↑(m/64) - ↑(n/64)) - (↑(m/5) - ↑(n/5)) - (↑(m/320) - ↑(n/320))) := by omega
    omega
  · intro h
    apply Prod.ext
    · apply Fin.ext
      change m % 5 = n % 5
      rw [← Nat.mod_mod_of_dvd m (show 5 ∣ 320 by decide),h,Nat.mod_mod_of_dvd _ (by decide : 5 ∣ 320)]
    · apply Fin.ext
      change m % 64 = n % 64
      rw [← Nat.mod_mod_of_dvd m (show 64 ∣ 320 by decide),h,Nat.mod_mod_of_dvd _ (by decide : 64 ∣ 320)]

theorem fullCycle : Function.Bijective (fun t : Fin 320 => readPair t.val) := by
  apply (Fintype.bijective_iff_injective_and_card _).mpr
  refine ⟨?_,by simp⟩
  intro x y h
  have e := (sameReading x.val y.val).mp h
  rw [Nat.mod_eq_of_lt x.isLt,Nat.mod_eq_of_lt y.isLt] at e
  exact Fin.ext e

theorem uniquePair (a : Fin 5) (b : Fin 64) :
    ∃! n : ℕ, n < 320 ∧ n % 5 = a.val ∧ n % 64 = b.val := by
  obtain ⟨t,ht⟩ := fullCycle.2 (a,b)
  change readPair t.val = (a,b) at ht
  refine ⟨t.val,⟨t.isLt,congrArg (fun z => z.1.val) ht,congrArg (fun z => z.2.val) ht⟩,?_⟩
  rintro n ⟨hn,ha,hb⟩
  have en : readPair n = (a,b) := Prod.ext (Fin.ext ha) (Fin.ext hb)
  have eq : (⟨n,hn⟩ : Fin 320) = t := fullCycle.1 (en.trans ht.symm)
  exact congrArg Fin.val eq

local notation "Y₆" => (Bool × Bool × Bool) × (Bool × Bool × Bool)

theorem sixLineOrders : Nonempty ((Y₆) ≃ Fin 64) :=
  ⟨Fintype.equivFinOfCardEq selectedV7140SixtyFour.1⟩

theorem localCoverage {P : Type} (frame : P ≃ Fin 5) (order : (Y₆) ≃ Fin 64) :
    Function.Bijective (fun t : Fin 320 =>
      (frame.symm (readPair t.val).1,SelectedV7140Lines (order.symm (readPair t.val).2))) :=
  (Equiv.prodCongr frame.symm (order.symm.trans SelectedV7140Lines)).bijective.comp fullCycle

theorem halfObstruction :
    readPair 2 = readPair 322 ∧ readPair (2/2) ≠ readPair (322/2) := by decide

#print axioms Covered
#print axioms NoTrap
#print axioms Ranked
#print axioms noTrapIff
#print axioms rankOfCover
#print axioms boundedHit
#print axioms rankIff
#print axioms inclusionIff
#print axioms readPair
#print axioms sameReading
#print axioms fullCycle
#print axioms uniquePair
#print axioms sixLineOrders
#print axioms localCoverage
#print axioms halfObstruction
end KUOS.Architecture.MandalaInclusionV1
