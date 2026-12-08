import Lean

namespace Madhyamaka.Ch02V20

structure Snapshot where
  present : Nat → Prop
  active : Nat → Prop
  edge : Nat → Nat → Prop
  archived : Nat → Prop

def Bound (s : Snapshot) (p a : Nat) : Prop :=
  s.present p ∧ s.active a ∧ s.edge p a

def HasRole (s : Snapshot) (p : Nat) : Prop := ∃ a, Bound s p a

def Attributed (s : Snapshot) (a : Nat) : Prop := ∃ p, Bound s p a

def cut (s : Snapshot) (p a : Nat) : Snapshot :=
  { s with edge := fun q b => s.edge q b ∧ ¬ (q = p ∧ b = a) }

def clear (s : Snapshot) (p : Nat) : Snapshot :=
  { s with edge := fun q b => s.edge q b ∧ q ≠ p }

theorem cut_exact (s : Snapshot) (p a q b : Nat) :
    Bound (cut s p a) q b ↔ Bound s q b ∧ ¬ (q = p ∧ b = a) :=
  ⟨fun h => ⟨⟨h.1, h.2.1, h.2.2.1⟩, h.2.2.2⟩,
   fun h => ⟨h.1.1, h.1.2.1, h.1.2.2, h.2⟩⟩

theorem cut_same_pair (s : Snapshot) (p a : Nat) : ¬ Bound (cut s p a) p a :=
  fun h => ((cut_exact s p a p a).mp h).2 ⟨rfl, rfl⟩

theorem cut_alternative (s : Snapshot) (p a b : Nat)
    (hne : b ≠ a) (hb : Bound s p b) : HasRole (cut s p a) p :=
  ⟨b, (cut_exact s p a p b).mpr ⟨hb, fun h => hne h.2⟩⟩

theorem cut_other_actor (s : Snapshot) (p q a : Nat)
    (hne : q ≠ p) (hq : Bound s q a) : Attributed (cut s p a) a :=
  ⟨q, (cut_exact s p a q a).mpr ⟨hq, fun h => hne h.1⟩⟩

theorem clear_no_current_role (s : Snapshot) (p : Nat) : ¬ HasRole (clear s p) p :=
  fun ⟨_, h⟩ => h.2.2.2 rfl

theorem clear_keeps_person_and_history (s : Snapshot) (p a : Nat)
    (hp : s.present p) (ha : s.archived a) :
    (clear s p).present p ∧ (clear s p).archived a ∧ ¬ HasRole (clear s p) p :=
  ⟨hp, ha, clear_no_current_role s p⟩

def toy : Snapshot :=
  { present := fun p => p = 0, active := fun a => a = 1 ∨ a = 2,
    edge := fun p _ => p = 0, archived := fun a => a = 1 }

theorem distinct_but_dependence_in_scope :
    (0 : Nat) ≠ 1 ∧ Bound toy 0 1 ∧ ¬ Bound (cut toy 0 1) 0 1 ∧
    HasRole (cut toy 0 1) 0 ∧ ¬ Attributed (cut toy 0 1) 1 := by
  refine ⟨Nat.noConfusion, ⟨rfl, Or.inl rfl, rfl⟩, cut_same_pair toy 0 1, ?_, ?_⟩
  · exact cut_alternative toy 0 1 2 (by decide) ⟨rfl, Or.inr rfl, rfl⟩
  · intro ⟨q, hq⟩
    have h : q = 0 := hq.1
    subst q
    exact cut_same_pair toy 0 1 hq

#print axioms cut_exact
#print axioms cut_same_pair
#print axioms cut_alternative
#print axioms cut_other_actor
#print axioms clear_no_current_role
#print axioms clear_keeps_person_and_history
#print axioms distinct_but_dependence_in_scope

end Madhyamaka.Ch02V20
