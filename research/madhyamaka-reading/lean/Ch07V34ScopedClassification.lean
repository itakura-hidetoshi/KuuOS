/- Synthetic warrant model. Not a theorem about Madhyamaka or existence. -/
namespace Ch07V34ScopedClassification

structure Warrants (X : Type) where
  marks : X → Prop
  positive : X → Prop
  contrast : X → Prop
  positiveNeedsMarks : ∀ x, positive x → marks x
  contrastNeedsPositiveWitness : ∀ x, contrast x → ∃ y, positive y

theorem no_positive_without_marks {X : Type} (w : Warrants X)
    (h : ¬ ∃ x, w.marks x) : ¬ ∃ x, w.positive x := by
  intro ⟨x, hx⟩
  exact h ⟨x, w.positiveNeedsMarks x hx⟩

theorem no_contrast_without_positive {X : Type} (w : Warrants X)
    (h : ¬ ∃ x, w.positive x) : ¬ ∃ x, w.contrast x := by
  intro ⟨x, hx⟩
  exact h (w.contrastNeedsPositiveWitness x hx)

theorem no_contrast_without_marks {X : Type} (w : Warrants X)
    (h : ¬ ∃ x, w.marks x) : ¬ ∃ x, w.contrast x :=
  no_contrast_without_positive w (no_positive_without_marks w h)

def noWarrants : Warrants Unit :=
  ⟨fun _ => False, fun _ => False, fun _ => False,
    fun _ h => h, fun _ h => False.elim h⟩

theorem complement_is_not_contrast :
    (∀ x, ¬ noWarrants.positive x) ∧ ¬ (∃ x, noWarrants.contrast x) :=
  ⟨fun _ h => h, fun ⟨_, h⟩ => h⟩

theorem no_data_is_not_a_negative_report :
    (none : Option Bool) ≠ some false := by decide

-- Failure of the whole bundle does not refute each of its three marks.
theorem bundle_failure_allows_some_marks :
    ∃ b s d : Bool, ¬ (b = true ∧ s = true ∧ d = true) ∧ b = true :=
  ⟨true, false, true, by decide, rfl⟩

#print axioms bundle_failure_allows_some_marks
#print axioms no_positive_without_marks
#print axioms no_contrast_without_positive
#print axioms no_contrast_without_marks
#print axioms complement_is_not_contrast
#print axioms no_data_is_not_a_negative_report

end Ch07V34ScopedClassification
