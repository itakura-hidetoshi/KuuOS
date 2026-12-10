namespace Madhyamaka.Ch06V09

theorem absentNecessaryCondition {H N : Prop} (needs : H → N) (noN : ¬ N) : ¬ H :=
  fun h => noN (needs h)

structure World where
  endpoints : Bool
  independent : Bool
  joint : Bool
  observedNecessary : Option Bool

def Narrow (w : World) : Prop := w.endpoints = true ∧ w.independent = true
def Joint (w : World) : Prop := w.endpoints = true ∧ w.joint = true

def positive : World := ⟨true, true, false, none⟩
def negative : World := ⟨true, false, false, none⟩
def assembled : World := ⟨true, false, true, none⟩

theorem sameUnverifiedRecord : positive.observedNecessary = negative.observedNecessary := rfl

theorem oppositeNarrowStatus : Narrow positive ∧ ¬ Narrow negative := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  have bad : false = true := h.2
  cases bad

theorem noRecordOnlyClassifier :
    ¬ ∃ f : Option Bool → Prop, ∀ w : World, f w.observedNecessary ↔ Narrow w := by
  rintro ⟨f, accurate⟩
  have h := (accurate positive).2 oppositeNarrowStatus.1
  rw [sameUnverifiedRecord] at h
  exact oppositeNarrowStatus.2 ((accurate negative).1 h)

theorem jointWithoutIndependence : Joint assembled ∧ ¬ Narrow assembled := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  have bad : false = true := h.2
  cases bad

theorem emptyEndpointNoPair (R : Empty → Bool → Prop) : ¬ ∃ x y, R x y := by
  rintro ⟨x, _, _⟩
  exact nomatch x

inductive Role : Bool → Type where
  | left : Role true
  | right : Role true

inductive Link : {on : Bool} → Role on → Role on → Prop where
  | joined : Link Role.left Role.right

theorem linkedDistinctRoles : Link Role.left Role.right ∧ Role.left ≠ Role.right := by
  refine ⟨.joined, ?_⟩
  intro h
  cases h

theorem noRoleOffContext : ¬ Nonempty (Role false) := by
  rintro ⟨r⟩
  cases r

theorem noLinkOffContext : ¬ ∃ x y : Role false, Link x y := by
  rintro ⟨x, _, _⟩
  exact noRoleOffContext ⟨x⟩

end Madhyamaka.Ch06V09

#print axioms Madhyamaka.Ch06V09.absentNecessaryCondition
#print axioms Madhyamaka.Ch06V09.sameUnverifiedRecord
#print axioms Madhyamaka.Ch06V09.oppositeNarrowStatus
#print axioms Madhyamaka.Ch06V09.noRecordOnlyClassifier
#print axioms Madhyamaka.Ch06V09.jointWithoutIndependence
#print axioms Madhyamaka.Ch06V09.emptyEndpointNoPair
#print axioms Madhyamaka.Ch06V09.linkedDistinctRoles
#print axioms Madhyamaka.Ch06V09.noRoleOffContext
#print axioms Madhyamaka.Ch06V09.noLinkOffContext
