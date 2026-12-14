namespace Ch12V1

inductive Claim where
  | self | other | both | none

def classify : Bool → Bool → Claim
  | true, false => .self
  | false, true => .other
  | true, true => .both
  | false, false => .none

theorem closedTable (p : Claim → Prop)
    (hs : ¬ p .self) (ho : ¬ p .other)
    (hb : ¬ p .both) (hn : ¬ p .none) :
    ∀ s o, ¬ p (classify s o) := by
  intro s o
  cases s <;> cases o
  · exact hn
  · exact ho
  · exact hs
  · exact hb

structure Record where
  distressReported : Bool
  contextPresent : Bool

def linkedReport (r : Record) : Prop :=
  r.distressReported = true ∧ r.contextPresent = true

theorem reportSurvivesRejection (p : Claim → Prop)
    (h : ∀ s o, ¬ p (classify s o)) :
    (∀ s o, ¬ p (classify s o)) ∧ ∃ r, linkedReport r :=
  ⟨h, ⟨⟨true, true⟩, rfl, rfl⟩⟩

theorem neitherBitWithContext :
    classify false false = .none ∧ linkedReport ⟨true, true⟩ :=
  ⟨rfl, rfl, rfl⟩

#print axioms closedTable
#print axioms reportSurvivesRejection
#print axioms neitherBitWithContext

end Ch12V1
