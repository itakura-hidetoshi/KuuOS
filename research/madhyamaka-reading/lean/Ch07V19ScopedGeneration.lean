/- Synthetic scoped generation; background support is a different role. -/
namespace Ch07V19

inductive Node where
  | effect | operation | background

def rank : Node → Nat
  | .effect => 2
  | .operation => 1
  | .background => 0

inductive Generates : Node → Node → Prop where
  | execution : Generates .operation .effect

def Supports (base act : Node) : Prop :=
  base = .background ∧ act = .operation

theorem first_generation : Generates .operation .effect := .execution

theorem generation_requires_a_prior_rank {a b : Node} (h : Generates a b) :
    rank a < rank b := by
  cases h
  decide

theorem no_same_kind_generator_for_operation :
    ¬ ∃ a, Generates a .operation := by
  rintro ⟨_, h⟩
  cases h

theorem support_is_not_generation : Supports .background .operation ∧
    ¬ Generates .background .operation := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  cases h

theorem uniform_prior_demand_fails_at_zero (r : Node → Nat)
    (z : Node) (h0 : r z = 0) : ¬ (∀ e, ∃ a, r a < r e) := by
  intro demand
  obtain ⟨a, lt⟩ := demand z
  rw [h0] at lt
  exact Nat.not_lt_zero _ lt

theorem chosen_requirement_has_a_model :
    ∀ e : Node, e = .effect → ∃ a, Generates a e := by
  intro e h
  cases h
  exact ⟨.operation, .execution⟩

inductive Description where
  | started | effectProducing

def describedEvent (_ : Description) : Node := .operation

theorem two_descriptions_do_not_require_two_events :
    describedEvent .started = describedEvent .effectProducing := rfl

end Ch07V19

#print axioms Ch07V19.first_generation
#print axioms Ch07V19.generation_requires_a_prior_rank
#print axioms Ch07V19.no_same_kind_generator_for_operation
#print axioms Ch07V19.support_is_not_generation
#print axioms Ch07V19.uniform_prior_demand_fails_at_zero
#print axioms Ch07V19.chosen_requirement_has_a_model
#print axioms Ch07V19.two_descriptions_do_not_require_two_events
