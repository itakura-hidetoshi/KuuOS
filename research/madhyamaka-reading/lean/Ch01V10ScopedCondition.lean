namespace KuuOS.Madhyamaka.Ch01V10

/-- A stipulated Boolean mechanism, not a claim about all dependency. -/
def result (trigger background : Bool) : Bool :=
  trigger && background

theorem fixedBackgroundConditional (trigger : Bool) :
    result trigger true = trigger := by
  cases trigger <;> rfl

theorem triggerNotSufficientWithoutBackground :
    result true false = false := rfl

theorem triggerNecessary (trigger background : Bool)
    (h : result trigger background = true) : trigger = true := by
  cases trigger with
  | false => contradiction
  | true => rfl

theorem noUnscopedOutcome :
    ¬ ∃ f : Bool → Bool, ∀ t b, f t = result t b := by
  intro h
  obtain ⟨f, hf⟩ := h
  have bad : true = false := (hf true true).symm.trans (hf true false)
  cases bad

/-- Another stipulated mechanism agrees only at the chosen background. -/
def alternative (trigger background : Bool) : Bool :=
  trigger || !background

theorem agreeInSourceButNotTarget :
    (∀ t, result t true = alternative t true) ∧
    result true false ≠ alternative true false := by
  constructor
  · intro t
    cases t <;> rfl
  · decide

/-- A mechanism which does not require the advertised trigger. -/
def backgroundOnly (_trigger background : Bool) : Bool := background

theorem positiveTriggerSliceDoesNotEstablishNecessity :
    (∀ b, result true b = backgroundOnly true b) ∧
    result false true = false ∧ backgroundOnly false true = true := by
  exact ⟨fun _ => rfl, rfl, rfl⟩

#print axioms positiveTriggerSliceDoesNotEstablishNecessity
#print axioms agreeInSourceButNotTarget
#print axioms fixedBackgroundConditional
#print axioms triggerNotSufficientWithoutBackground
#print axioms triggerNecessary
#print axioms noUnscopedOutcome

end KuuOS.Madhyamaka.Ch01V10
