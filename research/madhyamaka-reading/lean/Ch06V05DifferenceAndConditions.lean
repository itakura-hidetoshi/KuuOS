namespace Madhyamaka.Ch06V05

-- A gate abstracts additional conditions; distance is not that gate.
def Joined (ready a b : Bool) : Prop := a ≠ b ∧ ready = true

theorem join_requires_difference {a b ready : Bool} (h : Joined ready a b) : a ≠ b := h.1

theorem join_requires_gate {a b ready : Bool} (h : Joined ready a b) : ready = true := h.2

theorem same_endpoint_not_joined (a ready : Bool) : ¬ Joined ready a a :=
  fun h => h.1 rfl

theorem difference_not_sufficient :
    ¬ (∀ a b : Bool, a ≠ b → Joined false a b) := by
  intro h
  have ne : (false : Bool) ≠ true := by intro he; cases he
  have bad := (h false true ne).2
  cases bad

structure Scene where
  far : Bool
  gate : Bool

def SceneJoin (s : Scene) : Prop := Joined s.gate false true

theorem far_with_gate_joins :
    (⟨true, true⟩ : Scene).far = true ∧ SceneJoin ⟨true, true⟩ := by
  have ne : (false : Bool) ≠ true := by intro he; cases he
  exact ⟨rfl, ne, rfl⟩

theorem near_without_gate_does_not_join :
    (⟨false, false⟩ : Scene).far = false ∧ ¬ SceneJoin ⟨false, false⟩ := by
  refine ⟨rfl, ?_⟩
  intro h
  have bad : (false : Bool) = true := h.2
  cases bad

def referent (_ : Bool) : Unit := ()

theorem two_labels_do_not_force_two_referents :
    (false : Bool) ≠ true ∧ referent false = referent true :=
  ⟨(fun h => by cases h), rfl⟩

-- Sufficiency does not supply the existence of a second endpoint.
theorem difference_suffices_without_partner_existence :
    (∀ a b : Unit, a ≠ b → a ≠ b) ∧ ¬ (∃ a b : Unit, a ≠ b) := by
  constructor
  · intro _ _ h; exact h
  · intro h
    obtain ⟨a, b, ne⟩ := h
    cases a
    cases b
    exact ne rfl

#print axioms difference_suffices_without_partner_existence
#print axioms join_requires_difference
#print axioms join_requires_gate
#print axioms same_endpoint_not_joined
#print axioms difference_not_sufficient
#print axioms far_with_gate_joins
#print axioms near_without_gate_does_not_join
#print axioms two_labels_do_not_force_two_referents

end Madhyamaka.Ch06V05
