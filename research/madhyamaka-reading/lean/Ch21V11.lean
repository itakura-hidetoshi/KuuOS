namespace Madhyamaka.Ch21V11

-- A synthetic observation channel, not a formalization of the verse itself.
inductive World where
  | actual | appearance

def display (_ : World) : Bool := true

def change : World → Bool
  | .actual => true
  | .appearance => false

inductive Independent : World → Prop where

inductive Check where
  | noData | refuted | verified

structure Report where
  seen : Bool
  check : Check

def confirms (r : Report) : Prop := r.check = .verified

def evidenceSound (w : World) (r : Report) : Prop :=
  (confirms r → change w = true) ∧ (r.check = .refuted → change w = false)

theorem indistinguishable : display .actual = display .appearance := rfl

theorem observation_not_sufficient : ¬ (∀ w, display w = true → change w = true) := by
  intro h
  have h' : false = true := h .appearance rfl
  cases h'

theorem true_observation_exists : ∃ w, display w = true ∧ change w = true :=
  ⟨.actual, rfl, rfl⟩

theorem no_display_reconstruction : ¬ ∃ f : Bool → Bool, ∀ w, f (display w) = change w := by
  rintro ⟨f, h⟩
  have h' : true = false := (h .actual).symm.trans ((congrArg f indistinguishable).trans (h .appearance))
  cases h'

theorem conventional_not_independent : ∃ w, change w = true ∧ ¬ Independent w := by
  exact ⟨.actual, rfl, fun h => nomatch h⟩

theorem verified_requires_bridge (w : World) (r : Report)
    (hs : evidenceSound w r) (hv : confirms r) : change w = true :=
  hs.1 hv

theorem refuted_requires_bridge (w : World) (r : Report)
    (hs : evidenceSound w r) (hn : r.check = .refuted) : change w = false :=
  hs.2 hn

theorem hold_distinct : Check.noData ≠ Check.refuted ∧ Check.noData ≠ Check.verified := by
  constructor <;> intro h <;> cases h

theorem no_data_can_be_actual : evidenceSound .actual ⟨true, .noData⟩ := by
  constructor
  · intro _; rfl
  · intro h; cases h

theorem no_data_can_be_appearance : evidenceSound .appearance ⟨true, .noData⟩ := by
  constructor
  · intro h; change Check.noData = Check.verified at h; cases h
  · intro _; rfl

#print axioms indistinguishable
#print axioms observation_not_sufficient
#print axioms true_observation_exists
#print axioms no_display_reconstruction
#print axioms conventional_not_independent
#print axioms verified_requires_bridge
#print axioms refuted_requires_bridge
#print axioms hold_distinct
#print axioms no_data_can_be_actual
#print axioms no_data_can_be_appearance

end Madhyamaka.Ch21V11
