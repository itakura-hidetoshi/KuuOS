/- Synthetic distinctions for MMK 6.3, not a proof of the text. -/
namespace Ch06V03

def CoDependent (A B : Prop) : Prop := (A → B) ∧ (B → A)
def StrictProduction (sourceTime targetTime : Nat) : Prop := sourceTime < targetTime

theorem no_strict_production_at_same_time (a b : Nat) (h : a = b) :
    ¬ StrictProduction a b ∧ ¬ StrictProduction b a := by
  subst b
  exact ⟨Nat.lt_irrefl _, Nat.lt_irrefl _⟩

-- In this toy exchange both roles are constituted by one joint event.
inductive Role where | left | right

def Holds (joint : Bool) (_ : Role) : Prop := joint = true

theorem roles_depend_within_joint_event (joint : Bool) :
    CoDependent (Holds joint .left) (Holds joint .right) :=
  ⟨fun q => q, fun q => q⟩

theorem reciprocal_requirement_does_not_make_roles_exist :
    CoDependent (Holds false .left) (Holds false .right) ∧
      ¬ Holds false .left ∧ ¬ Holds false .right :=
  ⟨roles_depend_within_joint_event false, Bool.noConfusion, Bool.noConfusion⟩

theorem same_time_and_joint_roles_are_compatible :
    ∃ t u : Nat, t = u ∧ Holds true .left ∧ Holds true .right ∧
      CoDependent (Holds true .left) (Holds true .right) ∧
      ¬ StrictProduction t u ∧ ¬ StrictProduction u t :=
  ⟨1, 1, rfl, rfl, rfl, roles_depend_within_joint_event true,
    (no_strict_production_at_same_time 1 1 rfl).1,
    (no_strict_production_at_same_time 1 1 rfl).2⟩

-- Candidate explanation edges, distinct from constitution or time stamps.
inductive Input where | a | b | context

def Edge (source target : Input) : Bool :=
  match source with
  | .a => false
  | .b => false
  | .context =>
    match target with
    | .a => true
    | .b => true
    | .context => false

theorem no_pairwise_edge_does_not_exclude_shared_input :
    Edge .a .b = false ∧ Edge .b .a = false ∧
      Edge .context .a = true ∧ Edge .context .b = true :=
  ⟨rfl, rfl, rfl, rfl⟩

def At (n : Nat) : Prop := n = 1

theorem mere_birth_does_not_entail_persistence :
    At 1 ∧ ¬ At 0 ∧ ¬ At 2 :=
  ⟨rfl, Nat.noConfusion, fun h => Nat.noConfusion (Nat.succ.inj h)⟩

theorem permanence_blocks_release_if_release_requires_cessation
    (P : Nat → Prop) (Rel : Prop) (permanent : ∀ n, P n)
    (requiresCessation : Rel → ∃ n, ¬ P n) : ¬ Rel := by
  intro r
  obtain ⟨n, absent⟩ := requiresCessation r
  exact absent (permanent n)

theorem no_pair_to_permanence_without_additional_rule :
    (Edge .a .b = false ∧ Edge .b .a = false) ∧ At 1 ∧ ¬ (∀ n, At n) :=
  ⟨⟨rfl, rfl⟩, rfl, fun h => Nat.noConfusion (h 0)⟩

end Ch06V03

#print axioms Ch06V03.no_strict_production_at_same_time
#print axioms Ch06V03.roles_depend_within_joint_event
#print axioms Ch06V03.reciprocal_requirement_does_not_make_roles_exist
#print axioms Ch06V03.same_time_and_joint_roles_are_compatible
#print axioms Ch06V03.no_pairwise_edge_does_not_exclude_shared_input
#print axioms Ch06V03.mere_birth_does_not_entail_persistence
#print axioms Ch06V03.permanence_blocks_release_if_release_requires_cessation
#print axioms Ch06V03.no_pair_to_permanence_without_additional_rule
