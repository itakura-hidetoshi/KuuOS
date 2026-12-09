/- A synthetic model, not a formalization of MMK 4.4 as a whole. -/
namespace PriorColorScope

structure Frame where
  wholeBefore : Bool
  inCandidate : Bool
  enabling : Bool
  fallback : Bool
  deriving DecidableEq

def newChannel (f : Frame) (input : Bool) : Bool := input && f.enabling

def after (f : Frame) (input : Bool) : Bool :=
  f.wholeBefore || newChannel f input || f.fallback

def onset (f : Frame) (input : Bool) : Bool := !f.wholeBefore && after f input

def difference (f : Frame) : Bool := after f true && !after f false

def realizedFrame : Frame := ⟨false, false, true, false⟩
def disabledFrame : Frame := ⟨false, false, false, false⟩
def redundantFrame : Frame := ⟨false, false, true, true⟩
def embeddedFrame : Frame := ⟨false, true, true, false⟩
def alreadyFrame : Frame := ⟨true, false, true, false⟩

theorem already_excludes_same_interval_onset (f : Frame) (x : Bool)
    (h : f.wholeBefore = true) : onset f x = false := by
  unfold onset
  rw [h]
  cases after f x <;> rfl

theorem not_in_candidate_can_be_new :
    realizedFrame.inCandidate = false ∧ onset realizedFrame true = true ∧
      difference realizedFrame = true := by decide

theorem same_prior_different_enabling :
    realizedFrame.wholeBefore = disabledFrame.wholeBefore ∧
    realizedFrame.inCandidate = disabledFrame.inCandidate ∧
    onset realizedFrame true ≠ onset disabledFrame true := by decide

theorem same_onset_different_difference :
    onset realizedFrame true = onset redundantFrame true ∧
    newChannel redundantFrame true = true ∧
    difference realizedFrame ≠ difference redundantFrame := by decide

theorem holding_context_fixed_embedding_not_outcome :
    realizedFrame.inCandidate ≠ embeddedFrame.inCandidate ∧
    after realizedFrame true = after embeddedFrame true := by decide

theorem holding_embedding_fixed_presence_can_vary :
    alreadyFrame.inCandidate = realizedFrame.inCandidate ∧
    alreadyFrame.wholeBefore ≠ realizedFrame.wholeBefore := by decide

-- An existing same token can depend on an input for maintenance.
def afterWithMaintenance (f : Frame) (input sustain : Bool) : Bool :=
  if f.wholeBefore then input && sustain else newChannel f input || f.fallback

theorem no_onset_does_not_exclude_maintenance_dependency :
    alreadyFrame.wholeBefore = true ∧ onset alreadyFrame true = false ∧
      afterWithMaintenance alreadyFrame true true = true ∧
      afterWithMaintenance alreadyFrame false true = false := by decide

-- Independent environmental selector, not the realized outcome as input.
inductive Token where
  | a | b
  deriving DecidableEq

def withSelector (t : Token) (choose : Token) : Frame :=
  ⟨false, false, decide (t = choose), false⟩

theorem same_unembedded_candidates_distinct_selected_outcome :
    (withSelector .a .a).inCandidate = false ∧
    (withSelector .b .a).inCandidate = false ∧
    onset (withSelector .a .a) true = true ∧
    onset (withSelector .b .a) true = false ∧
    onset (withSelector .a .b) true = false ∧
    onset (withSelector .b .b) true = true := by decide

-- A fixed mechanism can restrict admissible outcomes without uniquely
-- selecting one. Control stages are supplied separately from the effect.
inductive PossibleToken where
  | a | b | outside
  deriving DecidableEq

def eligible (t : PossibleToken) : Bool :=
  match t with
  | .a | .b => true
  | .outside => false

def withGate (actual : PossibleToken) (selector : PossibleToken) : Frame :=
  ⟨false, false, eligible actual && decide (actual = selector), false⟩

theorem selective_without_unique_outcome :
    eligible .a = true ∧ eligible .b = true ∧ eligible .outside = false ∧
    onset (withGate .a .a) true = true ∧
    onset (withGate .b .b) true = true ∧
    onset (withGate .outside .outside) true = false := by decide

-- Changing only the material can change the eligible set.
def materialGate (alternate : Bool) (target : PossibleToken) : Bool :=
  if alternate then
    match target with | .b | .outside => true | .a => false
  else eligible target

def withMaterial (alternate : Bool) (t selector : PossibleToken) : Frame :=
  ⟨false, false, materialGate alternate t && decide (t = selector), false⟩

theorem equal_non_inherence_different_eligible_sets :
    (withMaterial false .a .a).inCandidate = false ∧
    (withMaterial true .a .a).inCandidate = false ∧
    onset (withMaterial false .a .a) true = true ∧
    onset (withMaterial true .a .a) true = false ∧
    onset (withMaterial false .b .b) true = true ∧
    onset (withMaterial true .b .b) true = true ∧
    onset (withMaterial false .outside .outside) true = false ∧
    onset (withMaterial true .outside .outside) true = true := by decide

-- Comparing the existential display loses token identity.
def someToken (x : Option Token) : Bool := x.isSome

theorem equal_display_does_not_identify_retained_token :
    someToken (some .a) = someToken (some .b) ∧
    (some .a : Option Token) ≠ some .b := by decide

end PriorColorScope

#print axioms PriorColorScope.already_excludes_same_interval_onset
#print axioms PriorColorScope.not_in_candidate_can_be_new
#print axioms PriorColorScope.same_prior_different_enabling
#print axioms PriorColorScope.same_onset_different_difference
#print axioms PriorColorScope.holding_context_fixed_embedding_not_outcome
#print axioms PriorColorScope.holding_embedding_fixed_presence_can_vary
#print axioms PriorColorScope.no_onset_does_not_exclude_maintenance_dependency
#print axioms PriorColorScope.same_unembedded_candidates_distinct_selected_outcome
#print axioms PriorColorScope.selective_without_unique_outcome
#print axioms PriorColorScope.equal_non_inherence_different_eligible_sets
#print axioms PriorColorScope.equal_display_does_not_identify_retained_token
