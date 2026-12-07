/- Synthetic model only: neither a definition of Buddhist conditions nor a proof of MMK. -/
set_option autoImplicit false
set_option warningAsError true

namespace Madhyamaka.Ch01V03

inductive Kind where
  | k1 | k2 | k3 | k4

-- Membership is fixed across worlds and deliberately not a partition.
def member : Bool → Kind → Prop
  | false, .k1 | false, .k3 | true, .k2 | true, .k4 => True
  | _, _ => False

def Covered : Prop := ∀ c : Bool, ∃ k : Kind, member c k

def Populated : Prop := ∀ k : Kind, ∃ c : Bool, member c k

theorem classification : Covered ∧ Populated ∧ (∃ c : Bool, member c .k1 ∧ member c .k3) := by
  refine ⟨?_, ?_, ⟨false, True.intro, True.intro⟩⟩
  · intro c
    cases c with
    | false => exact ⟨.k1, True.intro⟩
    | true => exact ⟨.k2, True.intro⟩
  · intro k
    cases k with
    | k1 => exact ⟨false, True.intro⟩
    | k2 => exact ⟨true, True.intro⟩
    | k3 => exact ⟨false, True.intro⟩
    | k4 => exact ⟨true, True.intro⟩

structure World where
  left : Option Nat
  right : Option Nat

def Present (w : World) : Prop :=
  (∃ t : Nat, w.left = some t) ∧ (∃ t : Nat, w.right = some t)

inductive Fired (w : World) : Prop where
  | sync (t : Nat) (hL : w.left = some t) (hR : w.right = some t) : Fired w

theorem matched_time_suffices (w : World) (t : Nat)
    (hL : w.left = some t) (hR : w.right = some t) : Fired w :=
  Fired.sync t hL hR

theorem fired_requires_presence (w : World) (h : Fired w) : Present w := by
  cases h with
  | sync t hL hR => exact ⟨⟨t, hL⟩, ⟨t, hR⟩⟩

theorem classification_and_presence_do_not_suffice :
    Covered ∧ Populated ∧
    (∃ w : World, Present w ∧ Fired w) ∧
    (∃ w : World, Present w ∧ ¬ Fired w) := by
  refine ⟨classification.1, classification.2.1, ?_, ?_⟩
  · exact ⟨⟨some 0, some 0⟩, ⟨⟨0, rfl⟩, ⟨0, rfl⟩⟩, Fired.sync 0 rfl rfl⟩
  · refine ⟨⟨some 0, some 1⟩, ⟨⟨0, rfl⟩, ⟨1, rfl⟩⟩, ?_⟩
    intro h
    cases h with
    | sync t hL hR =>
      have h0 : 0 = t := Option.some.inj hL
      have h1 : 1 = t := Option.some.inj hR
      exact Nat.noConfusion (h0.trans h1.symm)

theorem covered_but_missing_input :
    Covered ∧ (∃ w : World, ¬ Present w ∧ ¬ Fired w) := by
  refine ⟨classification.1, ⟨⟨none, some 0⟩, ?_, ?_⟩⟩
  · intro h
    obtain ⟨⟨t, ht⟩, _⟩ := h
    change (none : Option Nat) = some t at ht
    cases ht
  · intro h
    cases h with
    | sync t hL _ =>
      change (none : Option Nat) = some t at hL
      cases hL

#print axioms classification
#print axioms matched_time_suffices
#print axioms fired_requires_presence
#print axioms classification_and_presence_do_not_suffice
#print axioms covered_but_missing_input

end Madhyamaka.Ch01V03
