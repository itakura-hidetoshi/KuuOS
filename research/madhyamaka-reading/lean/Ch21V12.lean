namespace Madhyamaka.Ch21V12

inductive Mark where
  | being | nonbeing

def ExcludesFour (R : Mark → Mark → Prop) : Prop :=
  ¬ R .being .being ∧ ¬ R .being .nonbeing ∧
  ¬ R .nonbeing .being ∧ ¬ R .nonbeing .nonbeing

theorem four_cover (R : Mark → Mark → Prop) (h : ExcludesFour R) :
    ∀ a b, ¬ R a b := by
  intro a b
  cases a <;> cases b
  · exact h.1
  · exact h.2.1
  · exact h.2.2.1
  · exact h.2.2.2

theorem transfer_requires_coverage {X : Type} (R : Mark → Mark → Prop)
    (Production : X → X → Prop) (tag : X → Mark)
    (h : ExcludesFour R) (covered : ∀ x y, Production x y → R (tag x) (tag y)) :
    ∀ x y, ¬ Production x y :=
  fun x y hp => four_cover R h (tag x) (tag y) (covered x y hp)

inductive Endpoint where
  | marked : Mark → Endpoint
  | outside

inductive Uncovered : Endpoint → Endpoint → Prop where
  | extra : Uncovered .outside (.marked .being)

theorem marked_four_can_miss_an_edge :
    ExcludesFour (fun a b => Uncovered (.marked a) (.marked b)) ∧
    ∃ x y, Uncovered x y := by
  constructor
  · unfold ExcludesFour
    refine ⟨?_, ?_, ?_, ?_⟩ <;> intro h <;> cases h
  · exact ⟨.outside, .marked .being, .extra⟩

inductive Action where
  | keep | openSwitch

def lit (supplied : Bool) : Action → Bool
  | .keep => supplied
  | .openSwitch => false

def reports (sampled : Bool) (actual : Bool) : Option Bool :=
  if sampled then some actual else none

theorem removal_changes_result_with_supply :
    lit true .keep = true ∧ lit true .openSwitch = false := ⟨rfl, rfl⟩

theorem effect_depends_on_context : lit false .keep = lit false .openSwitch := rfl

theorem hold_is_not_confirmed_off : reports false true ≠ reports true false := by
  change (none : Option Bool) ≠ some false
  intro h
  cases h

theorem same_missing_report_with_opposite_states :
    reports false (lit true .keep) = reports false (lit true .openSwitch) ∧
    lit true .keep ≠ lit true .openSwitch := by
  refine ⟨rfl, ?_⟩
  change true ≠ false
  intro h
  cases h

theorem labels_do_not_supply_an_edge :
    (∀ a : Mark, a = .being ∨ a = .nonbeing) ∧
    ¬ (∃ a b : Mark, (fun _ _ : Mark => False) a b) := by
  constructor
  · intro a
    cases a
    · exact Or.inl rfl
    · exact Or.inr rfl
  · rintro ⟨_, _, h⟩
    exact h

inductive Acts : Bool → Prop where
  | supplied : Acts true

theorem transition_without_endpoint_power :
    (lit true .keep = true ∧ lit true .openSwitch = false) ∧
    ¬ Acts (lit true .openSwitch) := by
  refine ⟨removal_changes_result_with_supply, ?_⟩
  intro h
  change Acts false at h
  cases h

#print axioms labels_do_not_supply_an_edge
#print axioms transition_without_endpoint_power
#print axioms four_cover
#print axioms transfer_requires_coverage
#print axioms marked_four_can_miss_an_edge
#print axioms removal_changes_result_with_supply
#print axioms effect_depends_on_context
#print axioms hold_is_not_confirmed_off
#print axioms same_missing_report_with_opposite_states

end Madhyamaka.Ch21V12
