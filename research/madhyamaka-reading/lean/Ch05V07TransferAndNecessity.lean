/- Synthetic reasoning model for MMK 5.7; no claim about Sanskrit,
   the historical commentary, cosmology, or production runtime. -/
namespace Ch05V07

inductive Kind where
  | space | earth | water | fire | wind | awareness

-- Transfer a rule only where its own premise is supplied.
theorem commonRule (P A : Kind → Prop)
    (rule : ∀ k, P k → ¬ A k) (covered : ∀ k, P k) : ∀ k, ¬ A k :=
  fun k => rule k (covered k)

theorem spaceOnlyCounterexample :
    (∀ k : Kind, k = .space → k ≠ .earth) ∧
    Kind.space = .space ∧ Kind.space ≠ .earth ∧ Kind.earth = .earth :=
  ⟨(fun _ hs he => Kind.noConfusion (hs.symm.trans he)), rfl,
    (fun h => Kind.noConfusion h), rfl⟩

-- This necessity arrow points from the target to its required root.
theorem denyThrough (R X : Prop) (need : X → R) (noRoot : ¬ R) : ¬ X :=
  fun x => noRoot (need x)

theorem denyTwoSteps (R M X : Prop) (needM : M → R)
    (needX : X → M) (noRoot : ¬ R) : ¬ X :=
  fun x => noRoot (needM (needX x))

theorem aloneSufficientIsNotNecessary :
    ∃ R B X : Prop, (R → X) ∧ (B → X) ∧ ¬ R ∧ B ∧ X :=
  ⟨False, True, True, (fun _ => True.intro), (fun b => b),
    (fun h => h), True.intro, True.intro⟩

theorem differentLevelCounterexample :
    ∃ Rconv Rself X : Prop, (X → Rconv) ∧ ¬ Rself ∧ Rconv ∧ X :=
  ⟨True, False, True, (fun x => x), (fun h => h), True.intro, True.intro⟩

theorem literalComplementCannotBothBeDenied (P : Prop)
    (nonPos : ¬ P) (nonNeg : ¬ (¬ P)) : False := nonNeg nonPos

theorem twoRejectedNoThirdWitness :
    ∃ Pos Neg Third : Prop, ¬ Pos ∧ ¬ Neg ∧ ¬ Third :=
  ⟨False, False, False, (fun h => h), (fun h => h), (fun h => h)⟩

theorem twoRejectedCanLeaveConventionalStatus :
    ∃ Pos Neg Ordinary : Prop, ¬ Pos ∧ ¬ Neg ∧ Ordinary :=
  ⟨False, False, True, (fun h => h), (fun h => h), True.intro⟩

inductive Evidence where
  | noData | refuted | supported

theorem noDataNotRefuted : Evidence.noData ≠ Evidence.refuted :=
  fun h => Evidence.noConfusion h

theorem observedEqualityNotRequiredForCommonRule (P A : Kind → Prop)
    (rule : ∀ k, P k → ¬ A k) (here : P .space) (there : P .awareness) :
    (¬ A .space ∧ ¬ A .awareness) ∧ Kind.space ≠ Kind.awareness :=
  ⟨⟨rule .space here, rule .awareness there⟩, fun h => Kind.noConfusion h⟩

#print axioms commonRule
#print axioms spaceOnlyCounterexample
#print axioms denyThrough
#print axioms denyTwoSteps
#print axioms aloneSufficientIsNotNecessary
#print axioms differentLevelCounterexample
#print axioms literalComplementCannotBothBeDenied
#print axioms twoRejectedNoThirdWitness
#print axioms twoRejectedCanLeaveConventionalStatus
#print axioms noDataNotRefuted
#print axioms observedEqualityNotRequiredForCommonRule

inductive Mode where
  | conventional | autonomous

def checks (mode : Mode) : Prop :=
  match mode with
  | .conventional => True
  | .autonomous => False

theorem sameModeRequired (R X : Mode → Prop) (m : Mode)
    (need : X m → R m) (noRoot : ¬ R m) : ¬ X m :=
  denyThrough (R m) (X m) need noRoot

theorem alternateModeCannotCompleteChain :
    ∃ R M X : Mode → Prop,
      (M .conventional → R .conventional) ∧
      (X .conventional → M .conventional) ∧
      ¬ R .autonomous ∧ X .conventional :=
  ⟨checks, checks, checks, (fun x => x), (fun x => x),
    (fun h => h), True.intro⟩

theorem independentTargetWithActualDependence (D I : Prop)
    (incompatible : I → ¬ D) (depends : D) : ¬ I :=
  fun i => incompatible i depends

#print axioms sameModeRequired
#print axioms alternateModeCannotCompleteChain
#print axioms independentTargetWithActualDependence

-- A necessary disjunction does not make either disjunct necessary.
theorem alternativeRootCounterexample :
    ∃ R B X : Prop, (X → R ∨ B) ∧ ¬ R ∧ B ∧ X :=
  ⟨False, True, True, (fun x => Or.inr x), (fun h => h), True.intro, True.intro⟩

theorem denyAllAlternatives (R B X : Prop)
    (need : X → R ∨ B) (noR : ¬ R) (noB : ¬ B) : ¬ X :=
  fun x => (need x).elim noR noB

theorem bothDownstreamFail (R M X : Prop)
    (needM : M → R) (needX : X → M) (noR : ¬ R) : ¬ M ∧ ¬ X :=
  ⟨denyThrough R M needM noR, denyTwoSteps R M X needM needX noR⟩

#print axioms alternativeRootCounterexample
#print axioms denyAllAlternatives
#print axioms bothDownstreamFail

end Ch05V07
