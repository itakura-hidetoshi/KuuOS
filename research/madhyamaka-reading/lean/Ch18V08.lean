/- MMK 18.8: a finite model of scoped evaluation, not of the four koṭis. -/
namespace MMK.Ch18V08

inductive Result where
  | hold | separate | agree | conflict
  deriving DecidableEq

structure Claim where
  target : Nat
  criterion : Option Nat
  positive : Bool

def compare (a b : Claim) : Result :=
  match a.criterion, b.criterion with
  | some x, some y =>
    if a.target = b.target ∧ x = y then
      if a.positive = b.positive then .agree else .conflict
    else .separate
  | _, _ => .hold

theorem missing_left (t : Nat) (p : Bool) (b : Claim) :
    compare ⟨t, none, p⟩ b = .hold := by
  cases b with
  | mk u c q => cases c <;> rfl

theorem missing_right (a : Claim) (t : Nat) (p : Bool) :
    compare a ⟨t, none, p⟩ = .hold := by
  cases a with
  | mk u c q => cases c <;> rfl

theorem different_criteria (t x y : Nat) (p q : Bool) (h : x ≠ y) :
    compare ⟨t, some x, p⟩ ⟨t, some y, q⟩ = .separate :=
  ite_eq_right (fun e : t = t ∧ x = y => h e.2)

theorem different_targets (t u x y : Nat) (p q : Bool) (h : t ≠ u) :
    compare ⟨t, some x, p⟩ ⟨u, some y, q⟩ = .separate :=
  ite_eq_right (fun e : t = u ∧ x = y => h e.1)

theorem same_scope_opposite (t x : Nat) (p q : Bool) (h : p ≠ q) :
    compare ⟨t, some x, p⟩ ⟨t, some x, q⟩ = .conflict :=
  (ite_eq_left ⟨rfl, rfl⟩).trans (ite_eq_right h)

theorem same_scope_same (t x : Nat) (p : Bool) :
    compare ⟨t, some x, p⟩ ⟨t, some x, p⟩ = .agree :=
  (ite_eq_left ⟨rfl, rfl⟩).trans (ite_eq_left rfl)

structure LessonObservation where
  contextFit : Bool
  effect : Option Bool

theorem fit_without_observed_effect :
    ∃ s : LessonObservation, s.contextFit = true ∧ s.effect = none :=
  ⟨⟨true, none⟩, rfl, rfl⟩

theorem fit_with_observed_failure :
    ∃ s : LessonObservation, s.contextFit = true ∧ s.effect = some false :=
  ⟨⟨true, some false⟩, rfl, rfl⟩

#print axioms missing_left
#print axioms missing_right
#print axioms different_criteria
#print axioms different_targets
#print axioms same_scope_opposite
#print axioms same_scope_same
#print axioms fit_without_observed_effect
#print axioms fit_with_observed_failure

/- ID equality is not a criterion certificate. Here predicates are already
   normalized in one toy domain. Real criterion/provenance identity is open. -/
structure Report where
  target : Nat
  revision : Nat
  criterion : Option (Bool → Bool)
  positive : Bool

def compareScoped (a b : Report) (equivalent : Bool) : Result :=
  match a.criterion, b.criterion with
  | some x, some y =>
    if a.target = b.target ∧ a.revision = b.revision then
      if equivalent && (x false == y false) && (x true == y true) then
        if a.positive == b.positive then .agree else .conflict
      else .separate
    else .separate
  | _, _ => .hold

def criterionA : Bool → Bool := id
def criterionB (p : Bool) : Bool := !(!p)

theorem distinct_labels_same_test : ∀ p, criterionA p = criterionB p := by
  intro p
  cases p <;> rfl

theorem matched_tests_opposite_conflict :
    compareScoped ⟨2, 1, some criterionA, true⟩
      ⟨2, 1, some criterionB, false⟩ true = .conflict := rfl

theorem missing_alignment_stays_separate :
    compareScoped ⟨2, 1, some criterionA, true⟩
      ⟨2, 1, some criterionB, false⟩ false = .separate := rfl

theorem false_alignment_rejected_by_test :
    compareScoped ⟨2, 1, some criterionA, true⟩
      ⟨2, 1, some Bool.not, false⟩ true = .separate := rfl

theorem same_test_wrong_revision :
    compareScoped ⟨2, 1, some criterionA, true⟩
      ⟨2, 2, some criterionA, false⟩ true = .separate := rfl

theorem agreement_not_truth :
    compareScoped ⟨2, 1, some criterionA, true⟩
      ⟨2, 1, some criterionB, true⟩ true = .agree ∧
    criterionA false = false ∧ criterionB false = false := ⟨rfl, rfl, rfl⟩

#print axioms distinct_labels_same_test
#print axioms matched_tests_opposite_conflict
#print axioms missing_alignment_stays_separate
#print axioms false_alignment_rejected_by_test
#print axioms same_test_wrong_revision
#print axioms agreement_not_truth
end MMK.Ch18V08
