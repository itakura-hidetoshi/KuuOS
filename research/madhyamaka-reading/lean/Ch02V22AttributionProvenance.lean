import Lean

namespace Madhyamaka.Ch02V22

inductive Stage where
  | observed | role | attributed

structure Record (s : Stage) where
  event : Nat
  root : Nat

def recognize (o : Record .observed) : Record .role := ⟨o.event, o.root⟩
def recordAttribution (r : Record .role) : Record .attributed := ⟨r.event, r.root⟩

def Comparable {s t : Stage} (a : Record s) (b : Record t) : Prop :=
  a.event = b.event

def SeparateListedRoots {s t : Stage} (a : Record s) (b : Record t) : Prop :=
  Comparable a b ∧ a.root ≠ b.root

theorem same_event_and_root (o : Record .observed) :
    Comparable o (recordAttribution (recognize o)) ∧
    o.root = (recordAttribution (recognize o)).root := ⟨rfl, rfl⟩

theorem return_adds_no_listed_root (o : Record .observed) (p : Nat → Prop) :
    (p o.root ∨ p (recordAttribution (recognize o)).root) ↔ p o.root := by
  change (p o.root ∨ p o.root) ↔ p o.root
  exact ⟨fun h => h.elim id id, Or.inl⟩

theorem same_event_not_second_root (o : Record .observed) :
    ¬ SeparateListedRoots o (recordAttribution (recognize o)) := by
  intro h
  exact h.2 (same_event_and_root o).2

theorem mismatched_events_block {s t : Stage} (a : Record s) (b : Record t)
    (h : a.event ≠ b.event) : ¬ SeparateListedRoots a b :=
  fun h' => h h'.1

theorem matching_different_listed_roots :
    SeparateListedRoots (⟨2, 10⟩ : Record .observed) (⟨2, 11⟩ : Record .observed) :=
  ⟨rfl, by decide⟩

theorem different_roots_cannot_fix_wrong_event :
    ¬ SeparateListedRoots (⟨2, 10⟩ : Record .observed) (⟨3, 11⟩ : Record .observed) :=
  mismatched_events_block _ _ (by decide)

inductive Instant where
  | before | during

def personPresent (_ : Instant) : Prop := True

def sameEventOccurs : Instant → Prop
  | .before => False
  | .during => True

def roleForEvent (t : Instant) : Prop := personPresent t ∧ sameEventOccurs t

def ordinaryAttribution (t : Instant) : Prop := roleForEvent t ∧ sameEventOccurs t

theorem no_prior_role_but_ordinary_attribution :
    personPresent .before ∧ ¬ roleForEvent .before ∧ ordinaryAttribution .during :=
  ⟨True.intro, fun h => h.2, ⟨⟨True.intro, True.intro⟩, True.intro⟩⟩

theorem prior_role_requirement_excludes_this_case :
    ¬ (roleForEvent .before ∧ ordinaryAttribution .during) :=
  fun h => no_prior_role_but_ordinary_attribution.2.1 h.1

#print axioms no_prior_role_but_ordinary_attribution
#print axioms prior_role_requirement_excludes_this_case
#print axioms same_event_and_root
#print axioms return_adds_no_listed_root
#print axioms same_event_not_second_root
#print axioms mismatched_events_block
#print axioms matching_different_listed_roots
#print axioms different_roots_cannot_fix_wrong_event

end Madhyamaka.Ch02V22
