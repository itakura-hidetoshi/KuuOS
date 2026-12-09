/- A synthetic model of criteria, not a proof of MMK 4.6. -/
namespace SimilarityCriteria

inductive Fiber where
  | a | b
  deriving DecidableEq

inductive Form where
  | strand | sheet
  deriving DecidableEq

structure Sample where
  fiber : Fiber
  form : Form
  parts : Nat
  strong : Bool
  deriving DecidableEq

def materialMatch (x y : Sample) : Bool := decide (x.fiber = y.fiber)
def formMatch (x y : Sample) : Bool := decide (x.form = y.form)
def countMatch (x y : Sample) : Bool := decide (x.parts = y.parts)
def strengthMatch (x y : Sample) : Bool := decide (x.strong = y.strong)

-- These are model rules, not facts about textile manufacture.
def feasible (x y : Sample) : Bool :=
  materialMatch x y && decide (x.form = .strand ∧ y.form = .sheet) &&
    decide (x.parts = y.parts ∧ 1 < x.parts)

def produced (x y : Sample) (executed : Bool) : Bool := feasible x y && executed

def input : Sample := ⟨.a, .strand, 4, false⟩
def output : Sample := ⟨.a, .sheet, 4, true⟩
def otherFiber : Sample := ⟨.b, .sheet, 4, true⟩
def tooSmall : Sample := ⟨.a, .strand, 1, false⟩

theorem one_pair_different_similarity_verdicts :
    materialMatch input output = true ∧ formMatch input output = false ∧
    countMatch input output = true ∧ strengthMatch input output = false := by decide

theorem similar_in_two_axes_does_not_imply_feasible :
    materialMatch input tooSmall = true ∧ formMatch input tooSmall = true ∧
    feasible input tooSmall = false := by decide

theorem formal_difference_does_not_preclude_generation :
    formMatch input output = false ∧ produced input output true = true := by decide

theorem matching_output_form_and_strength_do_not_transfer_generation :
    formMatch output otherFiber = true ∧ strengthMatch output otherFiber = true ∧
    feasible input output = true ∧ feasible input otherFiber = false := by decide

theorem compatibility_not_symmetric :
    materialMatch input output = materialMatch output input ∧
    feasible input output = true ∧ feasible output input = false := by decide

theorem feasibility_and_execution_are_separate :
    feasible input output = true ∧ produced input output true = true ∧
    produced input output false = false := by decide

theorem one_unit_and_batch_not_substitutable :
    materialMatch tooSmall input = true ∧ formMatch tooSmall input = true ∧
    feasible tooSmall output = false ∧ feasible input output = true := by decide

inductive Axis where
  | material | form | count | strength
  deriving DecidableEq

def agrees (x y : Sample) : Axis → Bool
  | .material => materialMatch x y
  | .form => formMatch x y
  | .count => countMatch x y
  | .strength => strengthMatch x y

theorem fixed_axis_cannot_both_agree_and_disagree
    (x y : Sample) (axis : Axis) (yes : agrees x y axis = true)
    (no : agrees x y axis = false) : False := by
  rw [yes] at no
  cases no

theorem changing_axes_does_not_create_contradiction :
    agrees input output .material = true ∧ agrees input output .form = false :=
  ⟨rfl, rfl⟩

-- The same available target can arise from an independent route.
structure Trial where
  ready : Bool
  ran : Bool
  alternative : Bool

def localEffect (x y : Sample) (trial : Trial) : Bool :=
  feasible x y && trial.ready && trial.ran

def seen (x y : Sample) (trial : Trial) : Bool :=
  localEffect x y trial || trial.alternative

theorem matched_inputs_need_process_condition :
    localEffect input output ⟨true, true, false⟩ = true ∧
    localEffect input output ⟨false, true, false⟩ = false := by decide

theorem matching_output_does_not_identify_route :
    seen input output ⟨true, true, false⟩ = seen input output ⟨true, false, true⟩ ∧
    localEffect input output ⟨true, true, false⟩ = true ∧
    localEffect input output ⟨true, false, true⟩ = false := by decide

-- The four agreement bits can coincide without fixing feasibility.
def tooSmallOutput : Sample := ⟨.a, .sheet, 1, true⟩

def profile (x y : Sample) : Bool × Bool × Bool × Bool :=
  (materialMatch x y, formMatch x y, countMatch x y, strengthMatch x y)

theorem same_agreement_profile_different_feasibility :
    profile input output = profile tooSmall tooSmallOutput ∧
    feasible input output = true ∧ feasible tooSmall tooSmallOutput = false := by decide

-- Counting constituents and counting presented objects use different units.
def objectCount (x : Sample) : Nat :=
  match x.form with | .strand => x.parts | .sheet => 1

theorem matching_constituents_not_matching_object_count :
    input.parts = output.parts ∧ objectCount input ≠ objectCount output := by decide

structure Run where
  conditionMet : Bool
  invoked : Bool
  succeeded : Bool
  boundToResult : Bool

def attributed (x y : Sample) (r : Run) : Bool :=
  feasible x y && r.conditionMet && r.invoked && r.succeeded && r.boundToResult

theorem feasible_and_invoked_need_success_and_binding :
    feasible input output = true ∧
    attributed input output ⟨true, true, false, false⟩ = false ∧
    attributed input output ⟨true, true, true, false⟩ = false ∧
    attributed input output ⟨true, true, true, true⟩ = true := by decide

end SimilarityCriteria

#print axioms SimilarityCriteria.one_pair_different_similarity_verdicts
#print axioms SimilarityCriteria.similar_in_two_axes_does_not_imply_feasible
#print axioms SimilarityCriteria.formal_difference_does_not_preclude_generation
#print axioms SimilarityCriteria.matching_output_form_and_strength_do_not_transfer_generation
#print axioms SimilarityCriteria.compatibility_not_symmetric
#print axioms SimilarityCriteria.feasibility_and_execution_are_separate
#print axioms SimilarityCriteria.one_unit_and_batch_not_substitutable
#print axioms SimilarityCriteria.fixed_axis_cannot_both_agree_and_disagree
#print axioms SimilarityCriteria.changing_axes_does_not_create_contradiction
#print axioms SimilarityCriteria.matched_inputs_need_process_condition
#print axioms SimilarityCriteria.matching_output_does_not_identify_route
#print axioms SimilarityCriteria.same_agreement_profile_different_feasibility
#print axioms SimilarityCriteria.matching_constituents_not_matching_object_count
#print axioms SimilarityCriteria.feasible_and_invoked_need_success_and_binding
