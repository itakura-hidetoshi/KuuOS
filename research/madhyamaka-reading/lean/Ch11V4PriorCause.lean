namespace Ch11V4

structure Event where
  subject : Nat
  ref : Nat
  occurred : Nat
  reported : Nat

def Eligible (designated : Nat) (birth decay : Event) : Prop :=
  birth.subject = decay.subject ∧ birth.ref = designated ∧
  birth.occurred < decay.occurred

theorem laterOccurrenceBlocks (designated : Nat) (birth decay : Event)
    (h : decay.occurred < birth.occurred) : ¬ Eligible designated birth decay :=
  fun he => Nat.lt_asymm h he.2.2

theorem wrongRefBlocks (designated : Nat) (birth decay : Event)
    (h : birth.ref ≠ designated) : ¬ Eligible designated birth decay :=
  fun he => h he.2.1

theorem laterReportCompatible :
    Eligible 8 ⟨1, 8, 0, 4⟩ ⟨1, 9, 2, 3⟩ ∧ (3 : Nat) < 4 := by
  change ((1 : Nat) = 1 ∧ (8 : Nat) = 8 ∧ (0 : Nat) < 2) ∧ (3 : Nat) < 4
  decide

theorem earlierOtherSubjectInsufficient :
    (0 : Nat) < 2 ∧ ¬ Eligible 8 ⟨0, 8, 0, 0⟩ ⟨1, 9, 2, 3⟩ := by
  change (0 : Nat) < 2 ∧ ¬ ((0 : Nat) = 1 ∧ (8 : Nat) = 8 ∧ (0 : Nat) < 2)
  decide

-- Another earlier event can meet a different, stipulated cause criterion.
def OtherCriterion (e outcome : Event) : Prop :=
  e.subject = outcome.subject ∧ e.ref = 7 ∧ e.occurred < outcome.occurred

theorem designatedFailureWithOtherCriterion :
    ¬ Eligible 8 ⟨1, 8, 4, 4⟩ ⟨1, 9, 2, 3⟩ ∧
    OtherCriterion ⟨1, 7, 0, 0⟩ ⟨1, 9, 2, 3⟩ := by
  refine ⟨laterOccurrenceBlocks 8 _ _ (by decide), ?_⟩
  change (1 : Nat) = 1 ∧ (7 : Nat) = 7 ∧ (0 : Nat) < 2
  decide

#print axioms designatedFailureWithOtherCriterion
#print axioms laterOccurrenceBlocks
#print axioms wrongRefBlocks
#print axioms laterReportCompatible
#print axioms earlierOtherSubjectInsufficient

end Ch11V4
