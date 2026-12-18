namespace Ch20V09

-- Synthetic records, not an ontology of matter or a proof of the verse.
-- A batch token tracks provenance; form and observation time are separate.
structure Record where
  batch : Nat
  artifact : Nat
  formedAs : Bool
  time : Nat

def visible (r : Record) : Bool × Nat := (r.formedAs, r.time)

def lump : Record := ⟨0, 0, false, 1⟩
def pot : Record := ⟨0, 1, true, 2⟩
def reshapedLump : Record := ⟨0, 0, true, 2⟩
def retainedLump : Record := ⟨0, 0, false, 2⟩
def otherPot : Record := ⟨1, 2, true, 2⟩

theorem lineage_with_changed_form :
    lump.batch = pot.batch ∧ lump.formedAs ≠ pot.formedAs ∧
      lump.time < pot.time := by
  exact ⟨rfl, Bool.noConfusion, Nat.lt_succ_self 1⟩

theorem same_batch_distinct_artifacts :
    lump.batch = pot.batch ∧ lump.artifact ≠ pot.artifact := by
  exact ⟨rfl, fun h => Nat.noConfusion h⟩

theorem changed_form_can_retain_artifact :
    lump.artifact = reshapedLump.artifact ∧
      lump.formedAs ≠ reshapedLump.formedAs :=
  ⟨rfl, Bool.noConfusion⟩

theorem same_batch_can_lack_target_form :
    lump.batch = retainedLump.batch ∧ retainedLump.formedAs ≠ pot.formedAs :=
  ⟨rfl, Bool.noConfusion⟩

theorem form_change_excludes_record_identity (a b : Record)
    (h : a.formedAs ≠ b.formedAs) : a ≠ b := by
  intro e
  exact h (congrArg Record.formedAs e)

theorem no_batch_recovery_from_visible :
    ¬ ∃ recover : Bool × Nat → Nat, ∀ r, recover (visible r) = r.batch := by
  intro ⟨recover, h⟩
  have same : visible pot = visible otherPot := rfl
  have conflict : pot.batch = otherPot.batch :=
    (h pot).symm.trans ((congrArg recover same).trans (h otherPot))
  have e : (0 : Nat) = 1 := conflict
  exact Nat.noConfusion e

-- A version-bound check has no exact match at a distinct version.
inductive ReceiptMatch : Nat → Nat → Prop where
  | exact (version : Nat) : ReceiptMatch version version

theorem receipt_needs_matching_version (checked current : Nat)
    (accepted : ReceiptMatch checked current) : checked = current := by
  cases accepted
  rfl

#print axioms changed_form_can_retain_artifact
#print axioms same_batch_can_lack_target_form
#print axioms same_batch_distinct_artifacts
#print axioms lineage_with_changed_form
#print axioms form_change_excludes_record_identity
#print axioms no_batch_recovery_from_visible
#print axioms receipt_needs_matching_version
end Ch20V09
