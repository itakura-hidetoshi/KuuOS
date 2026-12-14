/- Synthetic model: pairwise compatibility, shared context, and an observation. -/
namespace Ch14V1Contact

inductive Role where
  | faculty | object | knower

inductive Context where
  | fo | ok | kf

def Present : Role → Context → Prop
  | .faculty, .ok => False
  | .object, .kf => False
  | .knower, .fo => False
  | _, _ => True

def Pair (a b : Role) : Prop := ∃ c, Present a c ∧ Present b c

def Triple (c : Context) : Prop :=
  Present .faculty c ∧ Present .object c ∧ Present .knower c

theorem three_pairs : Pair .faculty .object ∧ Pair .object .knower ∧ Pair .knower .faculty :=
  ⟨⟨.fo, trivial, trivial⟩, ⟨.ok, trivial, trivial⟩, ⟨.kf, trivial, trivial⟩⟩

theorem no_shared_context : ¬ ∃ c, Triple c := by
  intro ⟨c, h⟩
  cases c with
  | fo => exact h.2.2
  | ok => exact h.1
  | kf => exact h.2.1

theorem triple_gives_pairs (c : Context) (h : Triple c) :
    Pair .faculty .object ∧ Pair .object .knower ∧ Pair .knower .faculty :=
  ⟨⟨c, h.1, h.2.1⟩, ⟨c, h.2.1, h.2.2⟩, ⟨c, h.2.2, h.1⟩⟩

theorem no_shared_context_not_no_report :
    (¬ ∃ c, Triple c) ∧ (∃ report : Context → Prop, report .fo) :=
  ⟨no_shared_context, ⟨fun _ => True, trivial⟩⟩

#print axioms three_pairs
#print axioms no_shared_context
#print axioms triple_gives_pairs
#print axioms no_shared_context_not_no_report
end Ch14V1Contact
