import KUOS.Architecture.DependentOriginationEtaV58

/-! Site reversal and a comparison square for the original contextual unit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV59
open KUOS.Architecture.DependentOriginationEtaV45
open KUOS.Architecture.DependentOriginationEtaV44
open KUOS.Architecture.DependentOriginationEtaV43
open KUOS.Architecture.DependentOriginationEtaV33
open KUOS.Architecture.DependentOriginationEtaV22
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61
open KUOS.DependentOriginationExactLiftableActualLiftQuasiInverseTriangleCounitV5_54
open KUOS.Architecture.DependentOriginationEtaV42
open KUOS.Architecture.DependentOriginationEtaV27
open KUOS.DependentOriginationCoherentBiadjunctionMathlibAdjunctionBridgeV5_102.Generic
open KUOS.DependentOriginationNativeAdjunctionLosslessReturnV5_103.Generic
open KUOS.DependentOriginationStrongTransModificationPostcompositionV5_62
open KUOS.DependentOriginationStrongTransPostcompositionIdentityTriangulatorV5_63
open KUOS.Architecture.DependentOriginationEtaV41
open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV40
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV30
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV32
open KUOS.Architecture.DependentOriginationEtaV39

open KUOS.Architecture.DependentOriginationEtaV26
open KUOS.Architecture.DependentOriginationEtaV25
open KUOS.Architecture.DependentOriginationEtaV24
open KUOS.Architecture.DependentOriginationEtaV23
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum

open KUOS.Architecture.DependentOriginationEtaV46
open KUOS.Architecture.DependentOriginationEtaV48
open KUOS.Architecture.DependentOriginationEtaV49
open KUOS.Architecture.DependentOriginationEtaV50
open KUOS.Architecture.DependentOriginationEtaV52 (diagram unitsIffNerves emptyGeneratorTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves admissibleIff yonedaRecovery)
open KUOS.Architecture.DependentOriginationEtaV51
open KUOS.Architecture.DependentOriginationEtaV56
open KUOS.Architecture.DependentOriginationEtaV57
open KUOS.Architecture.DependentOriginationEtaV19
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFaithfulSplitV4_93
open KUOS.DependentOriginationExactUniversalAmbientRestrictionFullV4_94
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
open KUOS.Architecture.DependentOriginationEtaV58
open KUOS.Architecture.DependentOriginationEtaV5 (pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w

section Sites
variable {L : Type u} [Category.{u} L] (J : GrothendieckTopology L)
  (hi : ∀ {X Y : L} (f : X ⟶ Y), IsIso f) (A : RefinementAtlas.{u,u,w} L)

def matchesAtlas : Prop := ∀ x : L,
  (⊥ : Sieve x) ∈ J x ↔ (⊥ : Sieve (op x)) ∈ A.generatedTopology (op x)

include hi in
theorem matchesIff : matchesAtlas J A ↔ ∀ x : L,
    (⊥ : Sieve x) ∈ J x ↔ ∃ y : L, (¬ Nonempty (A.Index y)) ∧ Nonempty (y ⟶ x) := by
  unfold matchesAtlas
  apply forall_congr'
  intro x
  rw [emptyCoverIff A hi x]

include hi in
theorem matchesNonempty (hn : ∀ x, Nonempty (A.Index x)) :
    matchesAtlas J A ↔ ∀ x : L, (⊥ : Sieve x) ∉ J x := by
  rw [matchesIff J hi A]
  constructor
  · intro h x hx
    obtain ⟨y, hy, _⟩ := (h x).mp hx
    exact hy (hn y)
  · intro h x
    refine ⟨fun hx => (h x hx).elim, ?_⟩
    rintro ⟨y, hy, _⟩
    exact (hy (hn y)).elim

theorem reverseStack (m : matchesAtlas J A)
    (F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u}) :
    F.IsStack A.generatedTopology ↔
      (((reverseFunctor hi).op).toPseudofunctor.comp F).IsStack J := by
  rw [atlasStackTest A hi F, groupoidStackTest _ J hi]
  constructor
  · intro h x hx
    obtain ⟨y, hy, ⟨f⟩⟩ := ((matchesIff J hi A).mp m x).mp hx
    exact h y hy x f
  · intro h y hy x f
    exact h x (((matchesIff J hi A).mp m x).mpr ⟨y, hy, ⟨f⟩⟩)

theorem forwardStack (m : matchesAtlas J A)
    (F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u}) :
    ((undoDoubleOpposite ⋙ reverseFunctor hi).toPseudofunctor.comp F).IsStack A.generatedTopology ↔
      F.IsStack J := by
  rw [atlasStackTest A hi _, groupoidStackTest _ J hi]
  constructor
  · intro h x hx
    obtain ⟨y, hy, ⟨f⟩⟩ := ((matchesIff J hi A).mp m x).mp hx
    exact h y hy x f
  · intro h y hy x f
    exact h x (((matchesIff J hi A).mp m x).mpr ⟨y, hy, ⟨f⟩⟩)
end Sites

section Square
universe a b c d e f g h i
variable {L : Type a} [Bicategory.{c,b} L]
  {M : Type d} [Bicategory.{f,e} M]
  {N : Type g} [Bicategory.{i,h} N]

theorem rightIdentity (F : Pseudofunctor L M) : F.comp (Pseudofunctor.id M) = F := by
  apply pseudoDataEq
  · rfl
  · apply heq_of_eq
    funext x
    apply Iso.ext
    exact Category.comp_id _
  · apply heq_of_eq
    funext x y z p q
    apply Iso.ext
    exact Category.comp_id _

def precomposeEquivalence (F : Pseudofunctor L M) {G H : Pseudofunctor M N}
    (e : Bicategory.Equivalence G H) : Bicategory.Equivalence (F.comp G) (F.comp H) :=
  assemble ((probeRestriction F G H).obj e.hom) (fun x => ⟨atObject e (F.obj x), rfl⟩)

def comparisonSquare (F : Pseudofunctor L M) (G : Pseudofunctor M N) (H : Pseudofunctor N M)
    (e : Bicategory.Equivalence (G.comp H) (Pseudofunctor.id M)) :
    Bicategory.Equivalence ((F.comp G).comp H) F := by
  rw [pseudoAssocEq]
  have t := precomposeEquivalence F e
  rw [rightIdentity] at t
  exact t
end Square

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hn : ∀ x, Nonempty (A.Index x))

def siteEta := (higherPresentationUnitFunctor W).toPseudofunctor.comp
  ((diagram (LocalizedContext W)ᵒᵖ).comp (reflector.{u,u,u,u} J hi))

theorem siteRestriction (T : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) Cat.{u,u} => NativeCocont R) => x.val))) :
    (siteEta W J hi).comp T.val = ((stackToRaw W J hi).obj T).val := by
  unfold siteEta
  rw [pseudoAssocEq, pseudoAssocEq]
  rfl

theorem rawMove (R S : RawHigherContextualSystem.{u,u,u,u} (Context := C))
    (e : Bicategory.Equivalence R S) (h : rawAdmissible W J R) : rawAdmissible W J S := by
  obtain ⟨b, P, hw⟩ := h
  let z := chain (liftComparison W R P) e
  exact ⟨(boundaryTransport W J R S e).mp b,
    ⟨P.lift, z.hom, fun x => componentEquivalence z ⟨x⟩⟩, hw⟩

def etaDomain (V : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u}) : Prop :=
  PreservesAllInternal W A V ∧ rawAdmissible W J ((eta W A hi hn).comp V)

theorem etaDomainIff (V : Pseudofunctor (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A) Cat.{u,u})
    (m : matchesAtlas J A)
    (hw : ∀ P : HigherLocalizationFactorization (W := W) ((eta W A hi hn).comp V),
      HasWeights P.lift) :
    etaDomain W J hi A hn V ↔ PreservesAllInternal W A V := by
  refine ⟨And.left, fun h => ⟨h, ?_, ?_⟩⟩
  · intro Y x hx
    exact ((matchesNonempty J hi A hn).mp m (W.Q.obj x) hx).elim
  · exact ⟨KUOS.Architecture.DependentOriginationEtaV5.unrestrictEta W A hi hn V,
      hw _⟩

variable (X Y : (InducedBicategory _ (fun x : Subtype (etaDomain W J hi A hn) => x.val))) (Z : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)))

def etaValue : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) :=
  ⟨(eta W A hi hn).comp X.val, X.property.2⟩

def etaAction : (X ⟶ Y) ⥤ (etaValue W J hi A hn X ⟶ etaValue W J hi A hn Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction (eta W A hi hn) X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction (eta W A hi hn) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem etaActionLocal : (etaAction W J hi A hn X Y).IsEquivalence := by
  let L := forgetHom (etaDomain W J hi A hn) X Y
  let N := forgetHom (rawAdmissible W J) (etaValue W J hi A hn X) (etaValue W J hi A hn Y)
  letI := L.isEquivalence_functor
  letI := N.isEquivalence_functor
  letI := etaLocal W A X.val Y.val hi hn X.property.1
  letI : (etaAction W J hi A hn X Y ⋙ N.functor).IsEquivalence :=
    (inferInstance : (L.functor ⋙ probeRestriction (eta W A hi hn) X.val Y.val).IsEquivalence)
  exact Functor.isEquivalence_of_comp_right (etaAction W J hi A hn X Y) N.functor

def originalRestriction : Pseudofunctor (InducedBicategory _ (fun x : Subtype (etaDomain W J hi A hn) => x.val)) (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) where
  obj X := etaValue W J hi A hn X
  map {X Y} := (etaAction W J hi A hn X Y).obj
  map₂ {X Y} := (etaAction W J hi A hn X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl

theorem originalEssential :
    ∃ T : (InducedBicategory _ (fun x : Subtype (etaDomain W J hi A hn) => x.val)), Nonempty (Bicategory.Equivalence ((originalRestriction W J hi A hn).obj T) Z) := by
  obtain ⟨V, hv, ⟨e⟩⟩ := (essentialImage W A hi hn Z.val).mpr (rawFactor W J Z.val Z.property)
  let k := Bicategory.Equivalence.mkOfAdjointifyCounit (f := e.inv) (g := e.hom)
    e.counit.symm e.unit.symm
  refine ⟨⟨V, hv, rawMove W J _ _ k Z.property⟩, ⟨?_⟩⟩
  apply liftEquivalence (rawAdmissible W J)
  exact e

theorem originalCriterion : LocalAndEssential (originalRestriction W J hi A hn) :=
  ⟨etaActionLocal W J hi A hn, originalEssential W J hi A hn⟩

def originalWhitehead := whiteheadOfCriterion (originalRestriction W J hi A hn) (originalCriterion W J hi A hn)
def originalReverse := reversePseudo (originalWhitehead W J hi A hn)
def originalCoherent := coherent (originalWhitehead W J hi A hn)

def comparisonFunctor := (stackToRaw W J hi).comp (originalReverse W J hi A hn)

theorem comparisonCriterion : LocalAndEssential (comparisonFunctor W J hi A hn) :=
  compositeCriterion _ _ (stackToRawCriterion W J hi) (reverseCriterion (originalWhitehead W J hi A hn))

def comparisonWhitehead := whiteheadOfCriterion (comparisonFunctor W J hi A hn) (comparisonCriterion W J hi A hn)
def comparisonCoherent := coherent (comparisonWhitehead W J hi A hn)

def etaSquare : Bicategory.Equivalence
    ((comparisonFunctor W J hi A hn).comp (originalRestriction W J hi A hn)) (stackToRaw W J hi) :=
  comparisonSquare (stackToRaw W J hi) (originalReverse W J hi A hn)
    (originalRestriction W J hi A hn) (counitEquivalence (originalWhitehead W J hi A hn))

theorem etaComparison :
    LocalAndEssential (originalRestriction W J hi A hn) ∧
    LocalAndEssential (comparisonFunctor W J hi A hn) ∧
    Nonempty (Bicategory.Equivalence
      ((comparisonFunctor W J hi A hn).comp (originalRestriction W J hi A hn)) (stackToRaw W J hi)) :=
  ⟨originalCriterion W J hi A hn, comparisonCriterion W J hi A hn, ⟨etaSquare W J hi A hn⟩⟩

end
#print axioms matchesAtlas
#print axioms matchesIff
#print axioms matchesNonempty
#print axioms reverseStack
#print axioms forwardStack
#print axioms rightIdentity
#print axioms precomposeEquivalence
#print axioms comparisonSquare
#print axioms siteEta
#print axioms siteRestriction
#print axioms rawMove
#print axioms etaDomain
#print axioms etaDomainIff
#print axioms etaValue
#print axioms etaAction
#print axioms etaActionLocal
#print axioms originalRestriction
#print axioms originalEssential
#print axioms originalCriterion
#print axioms originalWhitehead
#print axioms originalReverse
#print axioms originalCoherent
#print axioms comparisonFunctor
#print axioms comparisonCriterion
#print axioms comparisonWhitehead
#print axioms comparisonCoherent
#print axioms etaSquare
#print axioms etaComparison
end KUOS.Architecture.DependentOriginationEtaV59
