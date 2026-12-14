namespace Ch13V6DirectedChange

inductive Phase where
  | young | old

def HasForwardTransition : Phase → Phase → Prop
  | .young, .old => True
  | _, _ => False

structure Snapshot where
  label : Nat
  phase : Phase

theorem same_phase_no_forward (p : Phase) :
    ¬ HasForwardTransition p p := by
  cases p <;> intro h <;> exact h

theorem different_phase_not_enough :
    ∃ a b : Phase, a ≠ b ∧ ¬ HasForwardTransition a b :=
  ⟨.old, .young, (fun h => nomatch h), (fun h => h)⟩

theorem same_label_with_forward (n : Nat) :
    ∃ a b : Snapshot, a.label = n ∧ b.label = n ∧
      HasForwardTransition a.phase b.phase :=
  ⟨⟨n, .young⟩, ⟨n, .old⟩, rfl, rfl, True.intro⟩

theorem same_label_without_forward (n : Nat) :
    ∃ a b : Snapshot, a.label = n ∧ b.label = n ∧
      a.phase ≠ b.phase ∧ ¬ HasForwardTransition a.phase b.phase :=
  ⟨⟨n, .old⟩, ⟨n, .young⟩, rfl, rfl, (fun h => nomatch h), (fun h => h)⟩

-- An observed receipt is a separate input indexed by both snapshots.
def BoundReceipt (log : Snapshot → Snapshot → Bool) (a b : Snapshot) : Prop :=
  HasForwardTransition a.phase b.phase ∧ log a b = true

theorem allowed_without_receipt (n : Nat) :
    ∃ a b : Snapshot, a.label = n ∧ b.label = n ∧
      HasForwardTransition a.phase b.phase ∧
      ¬ BoundReceipt (fun _ _ => false) a b :=
  ⟨⟨n, .young⟩, ⟨n, .old⟩, rfl, rfl, True.intro, (fun h => nomatch h.2)⟩

#print axioms allowed_without_receipt
#print axioms same_phase_no_forward
#print axioms different_phase_not_enough
#print axioms same_label_with_forward
#print axioms same_label_without_forward

end Ch13V6DirectedChange
