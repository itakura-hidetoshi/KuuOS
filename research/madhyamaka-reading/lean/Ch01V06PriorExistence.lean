import Init

namespace Madhyamaka.Ch01V06

/- A local transition, not a theory of the existence of conditions. The
   target is an index, not a prior inhabitant of a type of realized effects. -/
structure Inputs where
  before : Bool
  material : Bool
  enabling : Bool

def after (i : Inputs) : Bool := i.before || (i.material && i.enabling)

def arises (i : Inputs) : Prop := i.before = false ∧ after i = true

def persists (i : Inputs) : Prop := i.before = true ∧ after i = true

theorem alreadyPresent_noLocalArising (i : Inputs) (h : i.before = true) :
    ¬ arises i := by
  intro born
  have bad : true = false := h.symm.trans born.1
  cases bad

theorem missingTarget_notMissingInputs :
    arises ⟨false, true, true⟩ ∧ ¬ arises ⟨false, true, false⟩ := by
  simp [arises, after]

theorem disablingOneInput_distinguishesCreationFromMaintenance :
    after ⟨false, true, true⟩ = true ∧ after ⟨false, true, false⟩ = false ∧
    persists ⟨true, true, true⟩ ∧ persists ⟨true, true, false⟩ := by
  simp [persists, after]

theorem noArisingClassifierFromAfter :
    ¬ ∃ f : Bool → Prop, ∀ i : Inputs, f (after i) ↔ arises i := by
  intro ⟨f, hf⟩
  have created := missingTarget_notMissingInputs.1
  have predictsCreated := (hf ⟨false, true, true⟩).2 created
  have falselyPredicts : arises ⟨true, true, true⟩ :=
    (hf ⟨true, true, true⟩).1 predictsCreated
  exact alreadyPresent_noLocalArising ⟨true, true, true⟩ rfl falselyPredicts

inductive Key where
  | requested | other

def alternateTransition : Key → Inputs
  | .requested => ⟨false, true, false⟩
  | .other => ⟨false, true, true⟩

theorem anotherTargetDoesNotEstablishThisOne :
    arises (alternateTransition .other) ∧ ¬ arises (alternateTransition .requested) := by
  simp [alternateTransition, arises, after]

/- Equal pre-state and material input at each key are not a rule that
   identifies the effect. Here a synthetic selector supplies that rule. -/
def routedTransition (chosen : Bool) : Key → Inputs
  | .requested => ⟨false, true, chosen⟩
  | .other => ⟨false, true, !chosen⟩

def visiblePrior (chosen : Bool) (k : Key) : Bool × Bool :=
  let i := routedTransition chosen k
  (i.before, i.material)

theorem samePriorDifferentTarget :
    (∀ k, visiblePrior true k = visiblePrior false k) ∧
    arises (routedTransition true .requested) ∧ ¬ arises (routedTransition true .other) ∧
    arises (routedTransition false .other) ∧ ¬ arises (routedTransition false .requested) := by
  refine ⟨?_, ?_⟩
  · intro k
    cases k <;> rfl
  · simp [routedTransition, arises, after]

#print axioms samePriorDifferentTarget
#print axioms alreadyPresent_noLocalArising
#print axioms missingTarget_notMissingInputs
#print axioms disablingOneInput_distinguishesCreationFromMaintenance
#print axioms noArisingClassifierFromAfter
#print axioms anotherTargetDoesNotEstablishThisOne

end Madhyamaka.Ch01V06
