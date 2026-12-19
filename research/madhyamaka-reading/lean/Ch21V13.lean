namespace Madhyamaka.Ch21V13

inductive Thing where
  | target | condition

def ExistsAt (x : Thing) (ready : Bool) : Prop :=
  match x with
  | .target => ready = true
  | .condition => True

def OtherFor (x y : Thing) (ready : Bool) : Prop :=
  ExistsAt x ready ∧ ExistsAt y ready ∧ x ≠ y

theorem no_role_for_unready_target (x : Thing) : ¬ OtherFor x .target false := by
  intro h
  have impossible : false = true := h.2.1
  cases impossible

theorem candidate_exists_without_role :
    ExistsAt .condition false ∧ ¬ OtherFor .condition .target false :=
  ⟨True.intro, no_role_for_unready_target .condition⟩

-- A prospective role uses a declared relation, not a realized target.
def ProposedFor (x y : Thing) : Prop := x = .condition ∧ y = .target

theorem candidate_for_unready_target :
    ProposedFor .condition .target ∧ ¬ ExistsAt .target false := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  change false ≠ true
  intro h
  cases h

def jointGate (a b : Bool) : Bool := a && b

theorem joint_can_work_without_either_alone :
    jointGate true false = false ∧ jointGate false true = false ∧
    jointGate true true = true := ⟨rfl, rfl, rfl⟩

theorem solo_failure_not_requirement_failure :
    let enabled : Bool := true
    jointGate enabled false = false ∧ enabled = true := ⟨rfl, rfl⟩

theorem joint_eliminated_with_bridge {SelfReq OtherReq Joint : Prop}
    (bridge : Joint → SelfReq ∧ OtherReq)
    (missing : ¬ SelfReq ∨ ¬ OtherReq) : ¬ Joint := by
  intro j
  rcases missing with h | h
  · exact h (bridge j).1
  · exact h (bridge j).2

theorem three_eliminated_with_coverage {G S O J : Prop}
    (cover : G → S ∨ O ∨ J) (hs : ¬ S) (ho : ¬ O) (hj : ¬ J) : ¬ G := by
  intro g
  rcases cover g with h | h | h
  · exact hs h
  · exact ho h
  · exact hj h

inductive Route where
  | self | other | joint | unclassified

inductive Candidate : Route → Prop where
  | uncategorized : Candidate .unclassified

theorem missing_coverage_counterexample :
    ¬ Candidate .self ∧ ¬ Candidate .other ∧ ¬ Candidate .joint ∧
    ∃ r, Candidate r := by
  refine ⟨?_, ?_, ?_, ⟨.unclassified, .uncategorized⟩⟩
  all_goals intro h; cases h

theorem transport_requires_compatibility {Old New : Type}
    (f : New → Old) (P : Old → Prop) (Q : New → Prop)
    (old : ∀ x, ¬ P x) (compatible : ∀ y, Q y → P (f y)) : ∀ y, ¬ Q y :=
  fun y h => old (f y) (compatible y h)

#print axioms candidate_for_unready_target
#print axioms solo_failure_not_requirement_failure
#print axioms no_role_for_unready_target
#print axioms candidate_exists_without_role
#print axioms joint_can_work_without_either_alone
#print axioms joint_eliminated_with_bridge
#print axioms three_eliminated_with_coverage
#print axioms missing_coverage_counterexample
#print axioms transport_requires_compatibility

end Madhyamaka.Ch21V13
