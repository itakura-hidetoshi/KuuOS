/- MMK 16.5: a synthetic provenance model, not a theory of liberation. -/
namespace Madhyamaka.Ch16V05

structure Trace where
  beforeId : Nat
  afterId : Nat
  beforeLimited : Bool
  afterLimited : Bool
  linked : Bool

def Seen (t : Trace) : Bool × Bool := (t.beforeLimited, t.afterLimited)
def Change (t : Trace) : Prop := Seen t = (true, false)
def ViaLink (t : Trace) : Prop := Change t ∧ t.linked = true
def SameIdChange (t : Trace) : Prop := Change t ∧ t.beforeId = t.afterId

def joined : Trace := ⟨0, 1, true, false, true⟩
def separate : Trace := ⟨0, 1, true, false, false⟩
def repeatedId : Trace := ⟨0, 0, true, false, false⟩

theorem equal_display_does_not_supply_link :
    Seen joined = Seen separate ∧ ViaLink joined ∧ ¬ ViaLink separate :=
  ⟨rfl, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

theorem linked_change_without_same_id : ViaLink joined ∧ ¬ SameIdChange joined :=
  ⟨⟨rfl, rfl⟩, fun h => Nat.noConfusion h.2⟩

theorem same_id_without_link : SameIdChange repeatedId ∧ ¬ ViaLink repeatedId :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2⟩

theorem certify_via_explicit_bridge {t : Trace}
    (bridge : Change t → t.linked = true) (observed : Change t) : ViaLink t :=
  ⟨observed, bridge observed⟩

structure Alignment where
  beforeConstraint : Nat
  afterConstraint : Nat
  comparable : Bool

def ScopedRelease (t : Trace) (a : Alignment) : Prop :=
  ViaLink t ∧ a.beforeConstraint = a.afterConstraint ∧ a.comparable = true

theorem linked_but_wrong_constraint :
    ViaLink joined ∧ ¬ ScopedRelease joined ⟨0, 1, true⟩ :=
  ⟨⟨rfl, rfl⟩, fun h => Nat.noConfusion h.2.1⟩

theorem same_constraint_but_changed_criterion :
    ViaLink joined ∧ ¬ ScopedRelease joined ⟨0, 0, false⟩ :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩

theorem aligned_case : ScopedRelease joined ⟨0, 0, true⟩ :=
  ⟨⟨rfl, rfl⟩, rfl, rfl⟩

#print axioms linked_but_wrong_constraint
#print axioms same_constraint_but_changed_criterion
def Appears (t : Trace) : Prop := Seen t = (false, true) ∧ t.linked = true

theorem local_release_allows_other_constraint :
    ScopedRelease joined ⟨0, 0, true⟩ ∧ Appears ⟨0, 1, false, true, true⟩ :=
  ⟨aligned_case, ⟨rfl, rfl⟩⟩

theorem local_release_allows_recurrence :
    ScopedRelease joined ⟨0, 0, true⟩ ∧
      Appears ⟨1, 2, false, true, true⟩ :=
  ⟨aligned_case, ⟨rfl, rfl⟩⟩

#print axioms local_release_allows_other_constraint
#print axioms local_release_allows_recurrence
#print axioms aligned_case
#print axioms equal_display_does_not_supply_link
#print axioms linked_change_without_same_id
#print axioms same_id_without_link
#print axioms certify_via_explicit_bridge

end Madhyamaka.Ch16V05
