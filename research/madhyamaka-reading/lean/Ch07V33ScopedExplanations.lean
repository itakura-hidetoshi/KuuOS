/- Synthetic model: a scoped observation gate and two explanation labels. -/
namespace Ch07V33ScopedExplanations

structure Case where
  registered : Bool
  supportReleased : Bool
  observedEnded : Bool
  selfLabel : Bool
  otherLabel : Bool

def Qualified (c : Case) : Prop :=
  c.registered = true ∧ c.supportReleased = true ∧ c.observedEnded = true

def Labeled (c : Case) : Prop := c.selfLabel = true ∨ c.otherLabel = true

theorem no_qualification_if_labels_exhaust (c : Case)
    (exhaust : Qualified c → Labeled c)
    (hs : c.selfLabel ≠ true) (ho : c.otherLabel ≠ true) : ¬ Qualified c :=
  fun h => (exhaust h).elim hs ho

-- This theorem is about grounds, not about the record's labels.
theorem no_transition_if_grounds_exhaust (Transition SelfGround OtherGround : Prop)
    (exhaust : Transition → SelfGround ∨ OtherGround)
    (hs : ¬ SelfGround) (ho : ¬ OtherGround) : ¬ Transition :=
  fun h => (exhaust h).elim hs ho

def conditionalCase : Case := ⟨true, true, true, false, false⟩
def labelsOnly : Case := ⟨true, true, false, true, true⟩

theorem qualified_without_either_label :
    Qualified conditionalCase ∧ ¬ Labeled conditionalCase := by
  unfold Qualified Labeled conditionalCase
  decide

theorem both_labels_do_not_qualify :
    labelsOnly.selfLabel = true ∧ labelsOnly.otherLabel = true ∧
    ¬ Qualified labelsOnly := by
  unfold Qualified labelsOnly
  decide

theorem scope_requires_observed_result (c : Case) (h : Qualified c) :
    c.observedEnded = true := h.2.2

#print axioms no_qualification_if_labels_exhaust
#print axioms no_transition_if_grounds_exhaust
#print axioms qualified_without_either_label
#print axioms both_labels_do_not_qualify
#print axioms scope_requires_observed_result

end Ch07V33ScopedExplanations
