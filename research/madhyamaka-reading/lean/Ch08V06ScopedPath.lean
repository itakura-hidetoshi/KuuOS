namespace MMK0806

/-- Synthetic path/goal model, not a formalization of nirvana or karma. -/
def Viable {P G : Type} (Supports : P → G → Prop) (g : G) : Prop :=
  ∃ p, Supports p g

def Useful {P G : Type} (Supports : P → G → Prop)
    (Scope : G → Prop) (p : P) : Prop :=
  ∃ g, Scope g ∧ Supports p g

theorem noRouteAtGoal {P G : Type} {Supports : P → G → Prop} {g : G}
    (h : ¬ Viable Supports g) (p : P) : ¬ Supports p g := by
  intro hp
  exact h ⟨p, hp⟩

theorem noScopedUse {P G : Type} {Supports : P → G → Prop}
    {Scope : G → Prop} (h : ∀ g, Scope g → ¬ Viable Supports g)
    (p : P) : ¬ Useful Supports Scope p := by
  rintro ⟨g, hg, hp⟩
  exact h g hg ⟨p, hp⟩

theorem coveringScopeNoUse {P G : Type} {Supports : P → G → Prop}
    {Scope : G → Prop} (covers : ∀ g, (∃ p, Supports p g) → Scope g)
    (h : ∀ g, Scope g → ¬ Viable Supports g) :
    ∀ p g, ¬ Supports p g := by
  intro p g hp
  exact h g (covers g ⟨p, hp⟩) ⟨p, hp⟩

inductive Goal where
  | named | other

def OtherSupport (_ : Unit) (g : Goal) : Prop := g = .other

theorem otherGoalCanRetainRoute :
    (¬ Viable OtherSupport .named) ∧ Viable OtherSupport .other := by
  constructor
  · rintro ⟨p, hp⟩
    change Goal.named = Goal.other at hp
    cases hp
  · exact ⟨(), rfl⟩

theorem unobservedRoutePossible :
    ∃ Observed : Unit → Goal → Prop,
      (∀ p, ¬ Observed p .other) ∧ Viable OtherSupport .other :=
  ⟨fun _ _ => False, fun _ h => h, ⟨(), rfl⟩⟩

theorem unsuccessfulTrialCanHaveRoute :
    ∃ (Attempt : Unit → Prop) (Reached : Unit → Goal → Prop),
      Attempt () ∧ (¬ Reached () .other) ∧ OtherSupport () .other :=
  ⟨fun _ => True, fun _ _ => False, True.intro, fun h => h, rfl⟩

theorem outcomeNeedNotBelongToPath :
    ∃ Reached : Goal → Prop,
      Reached .named ∧ ¬ OtherSupport () .named := by
  refine ⟨fun _ => True, True.intro, ?_⟩
  intro h
  change Goal.named = Goal.other at h
  cases h

/-- A contribution needs the remaining prerequisites before it yields reachability. -/
theorem noEffectiveUnderBridges {P G : Type}
    (InScope Effective : P → Prop) (Target Ready Reachable : G → Prop)
    (Contributes : P → G → Prop)
    (bridge : ∀ p g, Contributes p g → Ready g → Reachable g)
    (cover : ∀ p, InScope p → Effective p →
      ∃ g, Target g ∧ Contributes p g ∧ Ready g)
    (noGoal : ∀ g, Target g → ¬ Reachable g)
    (p : P) (hs : InScope p) : ¬ Effective p := by
  intro he
  obtain ⟨g, ht, hc, hr⟩ := cover p hs he
  exact noGoal g ht (bridge p g hc hr)

theorem partialContributionWithoutReachability :
    ∃ (Contributes : Unit → Goal → Prop) (Ready Reachable : Goal → Prop),
      (∀ p g, Contributes p g → Ready g → Reachable g) ∧
      Contributes () .named ∧ (¬ Ready .named) ∧ ¬ Reachable .named :=
  ⟨fun _ _ => True, fun _ => False, fun _ => False,
    fun _ _ _ h => h, True.intro, fun h => h, fun h => h⟩

theorem trialWithoutEffectiveRoute :
    ∃ (Attempt Effective : Unit → Prop), Attempt () ∧ ¬ Effective () :=
  ⟨fun _ => True, fun _ => False, True.intro, fun h => h⟩

#print axioms noEffectiveUnderBridges
#print axioms partialContributionWithoutReachability
#print axioms trialWithoutEffectiveRoute
#print axioms noRouteAtGoal
#print axioms noScopedUse
#print axioms coveringScopeNoUse
#print axioms otherGoalCanRetainRoute
#print axioms unobservedRoutePossible
#print axioms unsuccessfulTrialCanHaveRoute
#print axioms outcomeNeedNotBelongToPath

end MMK0806
