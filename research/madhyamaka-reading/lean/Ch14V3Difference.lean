/- Synthetic model: readout, required distinction, and actual occurrence. -/
namespace Ch14V3Difference

structure Case where
  labelsDiffer : Bool
  distinction : Bool
  condition : Bool

def Admissible (c : Case) : Prop :=
  c.distinction = true ∧ c.condition = true

theorem no_join_without_distinction {A : Type} (J D : A → Prop)
    (need : ∀ x, J x → D x) {x : A} (h : ¬ D x) : ¬ J x :=
  fun j => h (need x j)

theorem distinction_not_sufficient :
    ∃ c : Case, c.distinction = true ∧ ¬ Admissible c := by
  refine ⟨⟨true, true, false⟩, rfl, ?_⟩
  intro h
  have impossible : false = true := h.2
  cases impossible

theorem one_readout_two_outcomes :
    ∃ c d : Case, c.labelsDiffer = d.labelsDiffer ∧
      Admissible c ∧ ¬ Admissible d := by
  refine ⟨⟨true, true, true⟩, ⟨true, false, true⟩, rfl, ⟨rfl, rfl⟩, ?_⟩
  intro h
  have impossible : false = true := h.1
  cases impossible

theorem same_label_can_be_admissible :
    ∃ c : Case, c.labelsDiffer = false ∧ Admissible c :=
  ⟨⟨false, true, true⟩, rfl, ⟨rfl, rfl⟩⟩

structure Event where
  input : Case
  occurred : Bool

theorem admissible_not_necessarily_occurred :
    ∃ e : Event, Admissible e.input ∧ e.occurred = false :=
  ⟨⟨⟨true, true, true⟩, false⟩, ⟨rfl, rfl⟩, rfl⟩

#print axioms no_join_without_distinction
#print axioms distinction_not_sufficient
#print axioms one_readout_two_outcomes
#print axioms same_label_can_be_admissible
#print axioms admissible_not_necessarily_occurred
end Ch14V3Difference
