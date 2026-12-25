import KUOS.Architecture.DependentOriginationEtaV141

/-! Directed localization, comparison along eta, refinement and filling tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV142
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
open KUOS.Architecture.DependentOriginationEtaV52 (diagram generatorNerve phiTest rep)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible HasWeights extension extensionPreserves yonedaRecovery nerve weighted injections weightedUniversal leftLift liftUnit leftCocont)
open KUOS.Architecture.DependentOriginationEtaV54 (restrictedHasWeights reextension)
open KUOS.Architecture.DependentOriginationEtaV55Recovery (explicitEquivalence explicitForward)
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w v t l
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV114 (descentIff)
open KUOS.Architecture.DependentOriginationEtaV115 (splitIntermediate effective arrows)

open KUOS.Architecture.DependentOriginationEtaV55 (changeLegs interchange)
open KUOS.Architecture.DependentOriginationEtaV57 (chain carry compositeCriterion)
open KUOS.Architecture.DependentOriginationEtaV117 (admRestriction admCriterion admLift admExtension stackNerveOf)
open KUOS.Architecture.DependentOriginationEtaV52 (evaluate evaluationSquareAt evaluationSquare evaluationEquivalence repEvaluation)
open KUOS.Architecture.DependentOriginationEtaV53 (extensionUnit)

open KUOS.Architecture.DependentOriginationEtaV118
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV127 (allStackWeights)
open KUOS.Architecture.DependentOriginationEtaV66 (catWeights)


open KUOS.Architecture.DependentOriginationEtaV5 (pseudoAssocEq)
open KUOS.Architecture.DependentOriginationEtaV59 (comparisonSquare)
open KUOS.Architecture.DependentOriginationEtaV65 (includeFull includeLocal includeCriterionIff)
open KUOS.Architecture.DependentOriginationEtaV114 (intermediateDescent)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions AdmissibleOnly restriction
  recoverContext extendContext presentation inverseRestriction universalCriterion
  restrictionLocal rawAdmissible)

section Directed
variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (E : Type w) [Bicategory.{u,u} E]

def SmallCocomplete : Prop :=
  ∀ (I : Type u) [Category.{u} I] (D : Pseudofunctor (LocallyDiscrete Iᵒᵖ) E), HasWeights D

theorem stackComplete : SmallCocomplete.{u} (StackObjects J) :=
  fun _ _ D => allStackWeights J D

theorem catComplete : SmallCocomplete.{u} Cat.{u,u} :=
  fun _ _ D => catWeights D

theorem moveAdm {D F : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E}
    (e : Bicategory.Equivalence D F) (h : admissible D J) : admissible F J := by
  intro Y
  apply stackOfPointwise (KUOS.Architecture.DependentOriginationEtaV117.changeLegs D F e.hom Y) _ J (h Y)
  intro a
  exact (densityPre (atObject e ⟨op a.as⟩) Y).isEquivalence_functor

theorem etaRestriction (A : Extensions J E) :
    (generators J (constructed J)).comp A.val = ((restriction J E).obj A).val := by
  unfold generators
  rw [pseudoAssocEq]
  rfl

variable (hc : SmallCocomplete.{u} E)

def supply (X : AdmissibleOnly J E) : HasWeights X.val := hc Kᵒᵖ X.val

def completePresentation := presentation J E (supply J E hc)
def completeComparison := coherent (completePresentation J E hc)

theorem completeUniversal :
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E (supply J E hc)) :=
  ⟨universalCriterion J E (supply J E hc),reverseCriterion (completePresentation J E hc)⟩

def directExtension := extendContext J E (supply J E hc)

def etaRecovery (X : AdmissibleOnly J E) :
    Bicategory.Equivalence ((generators J (constructed J)).comp (directExtension J E hc X).val) X.val := by
  rw [etaRestriction]
  exact carry (InducedBicategory.forget (F := fun x : Subtype
    (fun D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E => admissible D J) => x.val)).toPseudofunctor
    (recoverContext J E (supply J E hc) X)

include hc in
theorem imageIff (D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E) :
    admissible D J ↔ ∃ A : Extensions J E,
      Nonempty (Bicategory.Equivalence ((generators J (constructed J)).comp A.val) D) := by
  constructor
  · intro h
    exact ⟨directExtension J E hc ⟨D,h⟩,⟨etaRecovery J E hc ⟨D,h⟩⟩⟩
  · rintro ⟨A,⟨e⟩⟩
    rw [etaRestriction] at e
    exact moveAdm J E e ((restriction J E).obj A).property

variable (T : GrothendieckTopology K) (h : J ≤ T)

theorem weaken (D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E)
    (le : J ≤ T) (a : admissible D T) : admissible D J := by
  intro Y
  letI := a Y
  apply Pseudofunctor.IsStack.of_isStackFor
  intro x S hs
  exact (targetLegs D Y).isStackFor' S (le x hs)

def weakenContext : Pseudofunctor (AdmissibleOnly T E) (AdmissibleOnly J E) :=
  includeFull (fun D => admissible D T) (fun D => admissible D J) (fun D => weaken J E T D h)

theorem changeIff :
    LocalAndEssential (weakenContext J E T h) ↔
      ∀ D : Pseudofunctor (LocallyDiscrete (Kᵒᵖ)ᵒᵖ) E, admissible D J → admissible D T :=
  includeCriterionIff _ _ _ (fun _ _ e => moveAdm T E e)

def fineRestriction := (restriction T E).comp (weakenContext J E T h)

def changeSite := (fineRestriction J E T h).comp (inverseRestriction J E (supply J E hc))

def refinementSquare : Bicategory.Equivalence
    ((changeSite J E hc T h).comp (restriction J E)) (fineRestriction J E T h) :=
  comparisonSquare _ _ _ (counitEquivalence (completePresentation J E hc))

theorem obstructionIff (A B : Extensions J E) (p q : A ⟶ B) :
    (¬ Nonempty ((restriction J E).map p ⟶ (restriction J E).map q)) ↔
      ¬ Nonempty (p ⟶ q) := by
  let H := (restriction J E).mapFunctor A B
  letI : H.IsEquivalence := restrictionLocal J E A B
  exact not_congr ⟨fun ⟨m⟩ => ⟨H.preimage m⟩,fun ⟨m⟩ => ⟨H.map m⟩⟩

theorem squareIff {A B : Extensions J E} {p q r : A ⟶ B} (a : p ⟶ q) (b : p ⟶ r) :
    (∃ m : (restriction J E).map q ⟶ (restriction J E).map r,
      (restriction J E).map₂ a ≫ m = (restriction J E).map₂ b) ↔
      ∃ n : q ⟶ r, a ≫ n = b := by
  let H := (restriction J E).mapFunctor A B
  letI : H.IsEquivalence := restrictionLocal J E A B
  change (∃ m : H.obj q ⟶ H.obj r, H.map a ≫ m = H.map b) ↔ _
  constructor
  · rintro ⟨m,hm⟩
    refine ⟨H.preimage m,H.map_injective ?_⟩
    rw [H.map_comp,H.map_preimage,hm]
  · rintro ⟨n,rfl⟩
    exact ⟨H.map n,(H.map_comp a n).symm⟩

theorem diagonalIff {A B : Extensions J E} {p q r s : A ⟶ B}
    (a : p ⟶ q) (b : p ⟶ r) (c : r ⟶ s) (d : q ⟶ s) :
    (∃ m : (restriction J E).map q ⟶ (restriction J E).map r,
      (restriction J E).map₂ a ≫ m = (restriction J E).map₂ b ∧
      m ≫ (restriction J E).map₂ c = (restriction J E).map₂ d) ↔
      ∃ n : q ⟶ r, a ≫ n = b ∧ n ≫ c = d := by
  let H := (restriction J E).mapFunctor A B
  letI : H.IsEquivalence := restrictionLocal J E A B
  change (∃ m : H.obj q ⟶ H.obj r, H.map a ≫ m = H.map b ∧ m ≫ H.map c = H.map d) ↔ _
  constructor
  · rintro ⟨m,h,k⟩
    refine ⟨H.preimage m,H.map_injective ?_,H.map_injective ?_⟩
    · rw [H.map_comp,H.map_preimage,h]
    · rw [H.map_comp,H.map_preimage,k]
  · rintro ⟨n,rfl,rfl⟩
    exact ⟨H.map n,(H.map_comp a n).symm,(H.map_comp n c).symm⟩

theorem irreversibleIff {A B : Extensions J E} {p q : A ⟶ B} (m : p ⟶ q) :
    ¬ IsIso ((restriction J E).map₂ m) ↔ ¬ IsIso m := by
  let H := (restriction J E).mapFunctor A B
  letI : H.IsEquivalence := restrictionLocal J E A B
  change ¬ IsIso (H.map m) ↔ _
  exact not_congr ⟨fun _ => isIso_of_reflects_iso m H,fun _ => inferInstance⟩

variable {X Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
theorem reflectionObstruction (p q : X ⟶ Y) :
    (¬ Nonempty ((reflectD J (constructed J)).map p ⟶ (reflectD J (constructed J)).map q)) ↔
      ¬ Nonempty (p ≫ (constructed J).edge Y ⟶ q ≫ (constructed J).edge Y) :=
  not_congr (KUOS.Architecture.DependentOriginationEtaV117.directedIff J
    (constructed J).out (constructed J).edge (cmp J (constructed J)) p q)
end Directed

section Raw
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
open KUOS.Architecture.DependentOriginationEtaV58 (presentationLocal liftComparison)
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))

  (R : RawHigherContextualSystem.{u,u,u,u} (Context := C))




def rawEta := (higherPresentationUnitFunctor W).toPseudofunctor.comp
  (generators J (constructed J))

theorem rawRestrictionEq (A : Extensions J Cat.{u,u}) :
    (rawEta W J).comp A.val = ((stackToRaw W J (constructed J)).obj A).val := by
  unfold rawEta KUOS.Architecture.DependentOriginationEtaV118.generators
  rw [pseudoAssocEq,pseudoAssocEq]
  rfl

def compareLifts (P Q : HigherLocalizationFactorization (W := W) R) :
    Bicategory.Equivalence P.lift Q.lift := by
  let t := liftComparison W R Q
  let e := chain (liftComparison W R P)
    (Bicategory.Equivalence.mkOfAdjointifyCounit (f := t.inv) (g := t.hom)
      t.counit.symm t.unit.symm)
  let H := higherLocalizedRestrictionHomFunctor (W := W) P.lift Q.lift
  let G := higherLocalizedRestrictionHomFunctor (W := W) Q.lift P.lift
  let U := higherLocalizedRestrictionHomFunctor (W := W) P.lift P.lift
  let V := higherLocalizedRestrictionHomFunctor (W := W) Q.lift Q.lift
  letI : H.IsEquivalence := presentationLocal W _ _
  letI : G.IsEquivalence := presentationLocal W _ _
  letI : U.IsEquivalence := presentationLocal W _ _
  letI : V.IsEquivalence := presentationLocal W _ _
  let i := H.objObjPreimageIso e.hom
  let j := G.objObjPreimageIso e.inv
  apply Bicategory.Equivalence.mkOfAdjointifyCounit (f := H.objPreimage e.hom)
    (g := G.objPreimage e.inv)
  · apply U.preimageIso
    exact e.unit ≪≫ whiskerRightIso i.symm e.inv ≪≫ whiskerLeftIso _ j.symm
  · apply V.preimageIso
    change G.obj (G.objPreimage e.inv) ≫ H.obj (H.objPreimage e.hom) ≅ 𝟙 _
    exact whiskerRightIso j (H.obj (H.objPreimage e.hom)) ≪≫ whiskerLeftIso e.inv i ≪≫ e.counit

theorem anyPresentation (P : HigherLocalizationFactorization (W := W) R) :
    rawAdmissible W J R ↔ admissible P.lift J := by
  constructor
  · rintro ⟨Q,h⟩
    exact moveAdm J Cat.{u,u} (compareLifts W R Q P) h
  · exact fun h => ⟨P,h⟩

def coverTest : Prop :=
  ∀ (P : HigherLocalizationFactorization (W := W) R) (Y : Cat.{u,u}),
    (∀ x, (⊥ : Sieve x) ∈ J x →
      Nonempty ((targetLegs P.lift Y).obj ⟨op x⟩ ≌ Discrete Unit)) ∧
    intermediateDescent J (targetLegs P.lift Y)

theorem rawTest : rawAdmissible W J R ↔
    HasHigherLocalizationFactorization (W := W) R ∧ coverTest W J R := by
  constructor
  · intro h
    exact ⟨⟨h.choose⟩,fun P Y => (descentIff J _).mp ((anyPresentation W J R P).mp h Y)⟩
  · rintro ⟨⟨P⟩,h⟩
    exact ⟨P,fun Y => (descentIff J _).mpr (h P Y)⟩

theorem holonomyTest (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    rawAdmissible W J R ↔ GeneratedHolonomyTrivial W R D ∧ coverTest W J R :=
  (rawTest W J R).trans (and_congr_left fun _ => factorizationIffFlat W R D)

theorem rawImage : rawAdmissible W J R ↔
    ∃ A : Extensions J Cat.{u,u}, Nonempty (Bicategory.Equivalence ((rawEta W J).comp A.val) R) := by
  constructor
  · intro h
    obtain ⟨A,⟨e⟩⟩ := KUOS.Architecture.DependentOriginationEtaV141.rawEssential W J R h
    refine ⟨A,⟨?_⟩⟩
    rw [rawRestrictionEq]
    exact carry (InducedBicategory.forget (F := fun x : Subtype (rawDirected W J) => x.val)).toPseudofunctor e
  · rintro ⟨A,⟨e⟩⟩
    rw [rawRestrictionEq] at e
    let Z := (stackGen J (constructed J) Cat.{u,u}).obj A
    exact ⟨⟨Z.val,e.hom,fun x => componentEquivalence e ⟨x⟩⟩,Z.property.1⟩

open KUOS.Architecture.DependentOriginationEtaV58 (rawBoundary boundaryTransport)

theorem boundaryTest (P : HigherLocalizationFactorization (W := W) R) :
    rawAdmissible W J R ↔ rawBoundary W J R ∧
      ∀ Y : Cat.{u,u}, intermediateDescent J (targetLegs P.lift Y) := by
  rw [anyPresentation W J R P, ← boundaryTransport W J _ R (liftComparison W R P)]
  constructor
  · intro h
    exact ⟨fun Y x hx => ((descentIff J _).mp (h Y)).1 (W.Q.obj x) hx,
      fun Y => ((descentIff J _).mp (h Y)).2⟩
  · rintro ⟨b,k⟩ Y
    apply (descentIff J _).mpr
    refine ⟨?_,k Y⟩
    intro z hz
    obtain ⟨x,hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
    have eq : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
    subst z
    exact b Y x hz

theorem directTest (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    (∃ A : Extensions J Cat.{u,u}, Nonempty (Bicategory.Equivalence ((rawEta W J).comp A.val) R)) ↔
      GeneratedHolonomyTrivial W R D ∧ rawBoundary W J R ∧
        ∀ (P : HigherLocalizationFactorization (W := W) R) (Y : Cat.{u,u}),
          intermediateDescent J (targetLegs P.lift Y) := by
  rw [← rawImage]
  constructor
  · rintro h
    let P := h.choose
    exact ⟨((holonomyTest W J R D).mp h).1,((boundaryTest W J R P).mp h).1,
      fun Q => ((boundaryTest W J R Q).mp h).2⟩
  · rintro ⟨f,b,k⟩
    obtain ⟨P⟩ := (factorizationIffFlat W R D).mpr f
    exact (boundaryTest W J R P).mpr ⟨b,k P⟩
end Raw
end

#print axioms SmallCocomplete
#print axioms stackComplete
#print axioms catComplete
#print axioms moveAdm
#print axioms etaRestriction
#print axioms supply
#print axioms completePresentation
#print axioms completeComparison
#print axioms completeUniversal
#print axioms directExtension
#print axioms etaRecovery
#print axioms imageIff
#print axioms weaken
#print axioms weakenContext
#print axioms changeIff
#print axioms fineRestriction
#print axioms changeSite
#print axioms refinementSquare
#print axioms obstructionIff
#print axioms squareIff
#print axioms diagonalIff
#print axioms irreversibleIff
#print axioms reflectionObstruction
#print axioms rawEta
#print axioms rawRestrictionEq
#print axioms compareLifts
#print axioms anyPresentation
#print axioms coverTest
#print axioms rawTest
#print axioms holonomyTest
#print axioms rawImage
#print axioms boundaryTest
#print axioms directTest
end KUOS.Architecture.DependentOriginationEtaV142
