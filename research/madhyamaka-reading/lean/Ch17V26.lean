namespace MMK17V26

def Stable (f : Bool → Bool) : Prop := f false = f true
def Depends (f : Bool → Bool) : Prop := f false ≠ f true

theorem dependence_blocks_stability {f : Bool → Bool} (h : Depends f) : ¬ Stable f := h

def upstream (condition : Bool) : Bool := condition
def output (c other : Bool) : Bool := c && other

theorem conditioned_cause_can_contribute :
    Depends upstream ∧ Depends (fun c => output c true) ∧ output (upstream true) true = true := by
  refine ⟨?_, ?_, rfl⟩
  · intro h
    cases h
  · intro h
    cases h

theorem cause_alone_not_sufficient : output true false = false := rfl

def access (target condition : Bool) : Option Bool := if condition then some target else none

theorem changed_access_stable_target :
    Stable (fun _ => true) ∧ access true false = none ∧ access true true = some true :=
  ⟨rfl, rfl, rfl⟩

theorem unknown_target_not_recoverable :
    access true false = access false false ∧ (true : Bool) ≠ false := by
  refine ⟨rfl, ?_⟩
  intro h
  cases h

#print axioms dependence_blocks_stability
#print axioms conditioned_cause_can_contribute
#print axioms cause_alone_not_sufficient
#print axioms changed_access_stable_target
#print axioms unknown_target_not_recoverable

theorem necessary_not_sufficient :
    (∀ c d : Bool, output c d = true → c = true) ∧ output true false = false := by
  refine ⟨?_, rfl⟩
  intro c d h
  cases c with
  | false => cases h
  | true => rfl

theorem invariant_in_one_slice_not_all :
    Stable (fun c => output c false) ∧ Depends (fun c => output c true) := by
  refine ⟨rfl, ?_⟩
  intro h
  cases h

theorem same_observed_separate_target :
    (∀ c : Bool, access (output c true) c = access true c) ∧
      Depends (fun c => output c true) ∧ Stable (fun _ => true) := by
  refine ⟨?_, ?_, rfl⟩
  · intro c
    cases c <;> rfl
  · intro h
    cases h

#print axioms necessary_not_sufficient
#print axioms invariant_in_one_slice_not_all
#print axioms same_observed_separate_target
end MMK17V26
