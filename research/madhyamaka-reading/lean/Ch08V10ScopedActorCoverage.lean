namespace MMK0810

/-- Synthetic actor-axis coverage at a fixed work item and context. -/
theorem excludeActorsByCover {K A W : Type}
    {InScope X Y Z : K → A → Prop} {Acts : K → A → W → Prop}
    (k : K) (w : W) (cover : ∀ a, InScope k a → X k a ∨ Y k a ∨ Z k a)
    (nx : ∀ a, X k a → ¬ Acts k a w)
    (ny : ∀ a, Y k a → ¬ Acts k a w)
    (nz : ∀ a, Z k a → ¬ Acts k a w) :
    ∀ a, InScope k a → ¬ Acts k a w := by
  intro a hs ha
  rcases cover a hs with hx | hy | hz
  · exact nx a hx ha
  · exact ny a hy ha
  · exact nz a hz ha

theorem workCoverageNotActorCoverage :
    ∃ (Acts : Bool → Unit → Prop) (ActorListed : Bool → Prop)
      (WorkListed : Unit → Prop),
      (∀ w, WorkListed w) ∧ (∀ a, ActorListed a → ¬ Acts a ()) ∧
      ¬ ActorListed true ∧ Acts true () := by
  refine ⟨fun a _ => a = true, fun a => a = false, fun _ => True,
    fun _ => True.intro, ?_, ?_, rfl⟩
  · intro a ha h
    cases ha
    cases h
  · intro h
    cases h

theorem unobservedActorCanAct :
    ∃ (Observed Acts : Unit → Unit → Prop), ¬ Observed () () ∧ Acts () () :=
  ⟨fun _ _ => False, fun _ _ => True, fun h => h, True.intro⟩

theorem failedExplanationNotFailedAct :
    ∃ (Explains Acts : Unit → Unit → Prop), ¬ Explains () () ∧ Acts () () :=
  ⟨fun _ _ => False, fun _ _ => True, fun h => h, True.intro⟩

/-- Coverage is needed only for admissible explanations, not all labels. -/
theorem noAdmissibleExplanation {K A W : Type}
    {Scope Admissible X Y Z : K → A → W → Prop} (k : K) (w : W)
    (cover : ∀ a, Scope k a w → Admissible k a w → X k a w ∨ Y k a w ∨ Z k a w)
    (nx : ∀ a, X k a w → ¬ Admissible k a w)
    (ny : ∀ a, Y k a w → ¬ Admissible k a w)
    (nz : ∀ a, Z k a w → ¬ Admissible k a w) :
    ∀ a, Scope k a w → ¬ Admissible k a w := by
  intro a hs had
  rcases cover a hs had with hx | hy | hz
  · exact nx a hx had
  · exact ny a hy had
  · exact nz a hz had

theorem transportRefutation {OldPremise OldClaim NewPremise NewClaim : Prop}
    (refute : OldPremise → ¬ OldClaim) (premise : NewPremise → OldPremise)
    (claim : NewClaim → OldClaim) : NewPremise → ¬ NewClaim :=
  fun hp hc => refute (premise hp) (claim hc)

theorem fixedWorkNeedNotGeneralize :
    ∃ Acts : Unit → Bool → Prop, ¬ Acts () false ∧ Acts () true :=
  ⟨fun _ w => w = true, fun h => Bool.noConfusion h, rfl⟩

#print axioms noAdmissibleExplanation
#print axioms transportRefutation
#print axioms fixedWorkNeedNotGeneralize
#print axioms excludeActorsByCover
#print axioms workCoverageNotActorCoverage
#print axioms unobservedActorCanAct
#print axioms failedExplanationNotFailedAct

end MMK0810
