namespace MMK17V24

def outcome (existing work : Bool) : Bool := existing || work

theorem same_target_no_gain : outcome true false = outcome true true := rfl

theorem another_target_can_gain :
    outcome true false = true ∧ outcome false false = false ∧ outcome false true = true :=
  ⟨rfl, rfl, rfl⟩

inductive Act where
  | give | take

inductive Tag where
  | merit | fault

def classify : Act → Tag
  | .give => .merit
  | .take => .fault

structure Record where
  agent : Nat
  act : Act

def display (r : Record) : Nat := r.agent

theorem same_agent_two_classifications : ∃ a b : Record,
    display a = display b ∧ classify a.act = .merit ∧ classify b.act = .fault :=
  ⟨⟨0, .give⟩, ⟨0, .take⟩, rfl, rfl, rfl⟩

theorem actor_only_cannot_recover : ¬ ∃ f : Nat → Tag,
    ∀ r : Record, f (display r) = classify r.act := by
  rintro ⟨f, hf⟩
  have a : f 0 = Tag.merit := hf ⟨0, .give⟩
  have b : f 0 = Tag.fault := hf ⟨0, .take⟩
  have bad := a.symm.trans b
  cases bad

def classifyRecord : Option Act → Option Tag
  | none => none
  | some a => some (classify a)

theorem missing_act_no_tag : classifyRecord none = none := rfl

#print axioms same_target_no_gain
#print axioms another_target_can_gain
#print axioms same_agent_two_classifications
#print axioms actor_only_cannot_recover
#print axioms missing_act_no_tag

structure Job where
  preexisting : Bool
  started : Bool
  repaired : Bool

def Produced (j : Job) : Prop := j.preexisting = false ∧ j.started = true
def RepairGoal (j : Job) : Prop := j.repaired = true

theorem repair_not_new_production : ∃ j : Job,
    j.preexisting = true ∧ j.started = true ∧ RepairGoal j ∧ ¬ Produced j := by
  refine ⟨⟨true, true, true⟩, rfl, rfl, rfl, ?_⟩
  intro h
  cases h.1

theorem prior_property_can_coexist_with_classification : ∃ (prior : Nat → Bool) (a b : Record),
    prior (display a) = true ∧ prior (display b) = true ∧
    classify a.act = .merit ∧ classify b.act = .fault := by
  exact ⟨fun _ => true, ⟨0, .give⟩, ⟨1, .take⟩, rfl, rfl, rfl, rfl⟩

#print axioms repair_not_new_production
#print axioms prior_property_can_coexist_with_classification
end MMK17V24
