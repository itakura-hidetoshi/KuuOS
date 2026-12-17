/- Synthetic observations and pathways, not an interpretation proved in Lean. -/
namespace MMK1733

structure World where
  cue : Bool
  responseEnabled : Bool
  fulfilled : Option Bool

def Appears (w : World) : Prop := w.cue = true
def Acts (w : World) : Prop := w.cue = true ∧ w.responseEnabled = true
def Fulfilled (w : World) : Prop := w.fulfilled = some true

def seeming : World := ⟨true, true, none⟩
def answered : World := ⟨true, true, some true⟩
def blocked : World := ⟨true, false, none⟩

theorem same_appearance_distinct_evidence :
    Appears seeming ∧ Appears answered ∧ Fulfilled answered ∧ ¬ Fulfilled seeming := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  intro h
  change none = some true at h
  cases h

theorem action_without_fulfillment_record : Acts seeming ∧ ¬ Fulfilled seeming :=
  ⟨⟨rfl, rfl⟩, same_appearance_distinct_evidence.2.2.2⟩

theorem same_cue_distinct_action_support :
    Appears blocked ∧ Acts seeming ∧ ¬ Acts blocked := by
  refine ⟨rfl, ⟨rfl, rfl⟩, ?_⟩
  intro ⟨_, h⟩
  change false = true at h
  cases h

theorem missing_is_not_negative_record : seeming.fulfilled ≠ some false := by
  intro h
  change none = some false at h
  cases h

-- Transfer requires an explicit link; observation is not that link.
def Preserves (source target : World) : Prop := Acts source → Acts target

theorem transfer_with_explicit_preservation {source target : World}
    (witness : Preserves source target) (h : Acts source) : Acts target := witness h

theorem same_appearance_does_not_supply_preservation : ¬ Preserves seeming blocked := by
  intro h
  exact same_cue_distinct_action_support.2.2 (h ⟨rfl, rfl⟩)

-- A structural bridge identifies cue and support, not just the conclusion.
structure Bridge (source target : World) : Prop where
  cueEq : source.cue = target.cue
  supportEq : source.responseEnabled = target.responseEnabled

theorem explicit_bridge_preserves {source target : World} (b : Bridge source target) :
    Preserves source target := by
  intro h
  exact ⟨b.cueEq.symm.trans h.1, b.supportEq.symm.trans h.2⟩

theorem cue_match_is_not_bridge : seeming.cue = blocked.cue ∧ ¬ Bridge seeming blocked := by
  refine ⟨rfl, ?_⟩
  intro b
  have h := b.supportEq
  change true = false at h
  cases h

-- Time-indexed reports: a forecast is not a later receipt.
structure History where
  pastResponse : Bool
  presentAccepts : Bool
  forecast : Bool
  laterOutcome : Option Bool

def openHistory : History := ⟨true, false, true, none⟩
def confirmedHistory : History := ⟨true, false, true, some true⟩

theorem refusal_and_forecast_not_confirmation :
    openHistory.presentAccepts = false ∧ openHistory.forecast = true ∧
      openHistory.laterOutcome ≠ some true := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  change none = some true at h
  cases h

theorem same_forecast_distinct_later_receipts :
    openHistory.forecast = confirmedHistory.forecast ∧
      openHistory.laterOutcome ≠ confirmedHistory.laterOutcome := by
  refine ⟨rfl, ?_⟩
  intro h
  change none = some true at h
  cases h

def removeSupport (w : World) : World := { w with responseEnabled := false }

theorem support_intervention_keeps_cue_but_stops_action :
    (removeSupport seeming).cue = seeming.cue ∧ ¬ Acts (removeSupport seeming) :=
  ⟨rfl, same_cue_distinct_action_support.2.2⟩

def NotFulfilledRecorded (w : World) : Prop := w.fulfilled = some false

theorem missing_establishes_neither_side : ¬ Fulfilled seeming ∧ ¬ NotFulfilledRecorded seeming :=
  ⟨same_appearance_distinct_evidence.2.2.2, missing_is_not_negative_record⟩

#print axioms same_appearance_distinct_evidence
#print axioms action_without_fulfillment_record
#print axioms same_cue_distinct_action_support
#print axioms missing_is_not_negative_record
#print axioms transfer_with_explicit_preservation
#print axioms same_appearance_does_not_supply_preservation
#print axioms explicit_bridge_preserves
#print axioms cue_match_is_not_bridge
#print axioms refusal_and_forecast_not_confirmation
#print axioms same_forecast_distinct_later_receipts
#print axioms support_intervention_keeps_cue_but_stops_action
#print axioms missing_establishes_neither_side
end MMK1733
