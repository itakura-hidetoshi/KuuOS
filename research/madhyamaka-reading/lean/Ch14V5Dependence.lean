namespace Ch14V5Dependence

variable {C : Type}

-- needsSupport is an input, not a discovered dependency.
theorem withdrawal_blocks (Supported TargetPresent : C → Prop)
    (needsSupport : ∀ c, TargetPresent c → Supported c)
    (c : C) (unsupported : ¬ Supported c) : ¬ TargetPresent c :=
  fun target => unsupported (needsSupport c target)

-- Two contexts alone specify neither a temporal order nor an intervention.
theorem no_invariant_affirmation (Present : C → Prop) (positive negative : C)
    (seen : Present positive) (blocked : ¬ Present negative) :
    ¬ (∀ a b, Present a → Present b) :=
  fun propagate => blocked (propagate positive negative seen)

-- Even full co-variation in this two-context model does not identify roles.
def attached (c : Bool) (_role : Bool) : Prop := c = true

theorem same_availability_distinct_roles :
    (∀ c, attached c false ↔ attached c true) ∧ false ≠ true :=
  ⟨fun _ => Iff.rfl, fun h => nomatch h⟩

-- The description needs a comparison term; the target need not.
def comparativeLabelAvailable (otherSupplied : Bool) : Prop := otherSupplied = true
def targetExists (_otherSupplied : Bool) : Prop := True

theorem label_loss_does_not_entail_target_loss :
    comparativeLabelAvailable true ∧
    ¬ comparativeLabelAvailable false ∧ targetExists false :=
  ⟨rfl, (fun h => nomatch h), True.intro⟩

#print axioms label_loss_does_not_entail_target_loss
#print axioms withdrawal_blocks
#print axioms no_invariant_affirmation
#print axioms same_availability_distinct_roles
end Ch14V5Dependence
