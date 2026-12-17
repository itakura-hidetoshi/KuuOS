namespace MMK17V27

structure World where
  first : Bool
  other : Bool

def effect (w : World) : Bool := w.first || w.other

theorem same_effect_distinct_cause : ∃ a b : World,
    effect a = true ∧ effect a = effect b ∧ a.first ≠ b.first := by
  refine ⟨⟨true, false⟩, ⟨false, true⟩, rfl, rfl, ?_⟩
  intro h
  cases h

theorem infer_with_alternative_excluded (w : World)
    (h : effect w = true) (alt : w.other = false) : w.first = true := by
  unfold effect at h
  rw [alt] at h
  cases e : w.first with
  | false => rw [e] at h; cases h
  | true => rfl

def driven (up : Bool) : World := ⟨up, false⟩

theorem identifies_without_independence :
    (driven true).first = true ∧ effect (driven true) = true ∧
      (driven false).first = false ∧ effect (driven false) = false :=
  ⟨rfl, rfl, rfl, rfl⟩

def classify (observed alternative : Option Bool) : Option Bool :=
  match observed, alternative with
  | some true, some false => some true
  | _, _ => none

theorem missing_alternative_is_not_exclusion : classify (some true) none = none := rfl
theorem missing_result_cannot_attribute : classify none (some false) = none := rfl

#print axioms same_effect_distinct_cause
#print axioms infer_with_alternative_excluded
#print axioms identifies_without_independence
#print axioms missing_alternative_is_not_exclusion
#print axioms missing_result_cannot_attribute

structure History where
  past : World
  presentCause : Bool

theorem past_not_present : ∃ h : History,
    effect h.past = true ∧ h.past.first = true ∧ h.presentCause = false :=
  ⟨⟨⟨true, false⟩, false⟩, rfl, rfl, rfl⟩

def covered (w : World) (unlisted : Bool) : Bool := effect w || unlisted

theorem unlisted_route_defeats_inference : ∃ w : World,
    covered w true = true ∧ w.other = false ∧ w.first = false :=
  ⟨⟨false, false⟩, rfl, rfl, rfl⟩

#print axioms past_not_present
#print axioms unlisted_route_defeats_inference
end MMK17V27
