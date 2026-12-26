import KUOS.Architecture.DependentOriginationEtaV142

/-! Raw descent, change of base and extension of boundary diagrams.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV143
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


open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV59 (precomposeEquivalence rightIdentity)
open KUOS.Architecture.DependentOriginationEtaV62 (leftIdentityEq)
open KUOS.Architecture.DependentOriginationEtaV63 (restrictedPull restrictedComp restrictedId)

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





open KUOS.Architecture.DependentOriginationEtaV58 (rawBoundary)
open KUOS.DependentOriginationGeneratedPointwiseChoiceV2_68
open KUOS.DependentOriginationGeneratedFactorizationV2_68
open KUOS.DependentOriginationCoherenceDefectsV2_65
open KUOS.DependentOriginationCoherentComparisonFactorizationV2_60

def evaluated (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (f : GeneratedHolonomyTrivial W R D) : HigherLocalizationFactorization (W := W) R :=
  let H := coherentGeneralWFactorizationDataOfFiveTrivialDefects W R D
    (generatedPointwiseGeneralWChoiceData W R D)
    (generatedFiveCoherenceDefectsTrivialOfHolonomyTrivial W R D f)
  coherentQuotientHigherLocalizationFactorization W R D H.transport H.comparison

def passes (D : PointwiseWAdjointEquivalenceData (W := W) R) : Prop :=
  ∃ f : GeneratedHolonomyTrivial W R D, rawBoundary W J R ∧
    ∀ Y : Cat.{u,u}, intermediateDescent J (targetLegs (evaluated W R D f).lift Y)

theorem passesIff (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    passes W J R D ↔ rawAdmissible W J R := by
  constructor
  · rintro ⟨f,h⟩
    exact (boundaryTest W J R (evaluated W R D f)).mpr h
  · intro h
    let f : GeneratedHolonomyTrivial W R D := ((holonomyTest W J R D).mp h).1
    exact ⟨f,(boundaryTest W J R (evaluated W R D f)).mp h⟩

theorem independent (D D' : PointwiseWAdjointEquivalenceData (W := W) R) :
    passes W J R D ↔ passes W J R D' :=
  (passesIff W J R D).trans (passesIff W J R D').symm

def comparisonOfChoices (D D' : PointwiseWAdjointEquivalenceData (W := W) R)
    (f : GeneratedHolonomyTrivial W R D) :
    Bicategory.Equivalence (evaluated W R D f).lift
      (evaluated W R D' ((flatChoiceIndependent W R D D').mp f)).lift :=
  compareLifts W R _ _

def intrinsic : Prop :=
  ∃ h : IsHigherWAdmissible W R, passes W J R (pointwiseWAdjointEquivalenceDataOfAdmissible W h)

theorem intrinsicIff : intrinsic W J R ↔ rawAdmissible W J R := by
  constructor
  · rintro ⟨h,k⟩
    exact (passesIff W J R _).mp k
  · intro h
    obtain ⟨k,_⟩ := (factorizationCriterion W R).mp ((rawTest W J R).mp h).1
    exact ⟨k,(passesIff W J R _).mpr h⟩

theorem rawUniversal : intrinsic W J R ↔
    ∃ A : Extensions J Cat.{u,u}, Nonempty (Bicategory.Equivalence ((rawEta W J).comp A.val) R) :=
  (intrinsicIff W J R).trans (rawImage W J R)

theorem rejection (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    ¬ intrinsic W J R ↔ (¬ GeneratedHolonomyTrivial W R D) ∨ (¬ rawBoundary W J R) ∨
      ∃ (f : GeneratedHolonomyTrivial W R D) (Y : Cat.{u,u}),
        ¬ intermediateDescent J (targetLegs (evaluated W R D f).lift Y) := by
  classical
  rw [intrinsicIff, ← passesIff W J R D]
  constructor
  · intro k
    by_cases f : GeneratedHolonomyTrivial W R D
    · by_cases b : rawBoundary W J R
      · exact Or.inr (Or.inr ⟨f,not_forall.mp (fun h => k ⟨f,b,h⟩)⟩)
      · exact Or.inr (Or.inl b)
    · exact Or.inl f
  · rintro (k|k|⟨f,Y,k⟩) ⟨g,b,h⟩
    · exact k g
    · exact k b
    · exact k (h Y)
end Raw

section Comparison
universe a b c d e f g i j
variable {U : Type a} [Bicategory.{c,b} U] {V : Type d} [Bicategory.{f,e} V]
  {Z : Type g} [Bicategory.{j,i} Z]

def postEquiv {P Q : Pseudofunctor U V} (z : Bicategory.Equivalence P Q) (H : Pseudofunctor V Z) :
    Bicategory.Equivalence (P.comp H) (Q.comp H) :=
  assemble (StrongTransPostcomposition.strongTrans H z.hom)
    (fun x => mapInverse H _ ⟨atObject z x,rfl⟩)
end Comparison

section Sites
variable {K L M : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  (J : GrothendieckTopology K) (T : GrothendieckTopology L) (S : GrothendieckTopology M)
  (E : Type w) [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

abbrev Index (X : Type u) [Category.{u} X] := LocallyDiscrete (Xᵒᵖ)ᵒᵖ
def compatible (D : Pseudofunctor (Index K) (Index L)) : Prop :=
  ∀ F : Pseudofunctor (Index L) E, admissible F T → admissible (D.comp F) J

variable (D : Pseudofunctor (Index K) (Index L)) (h : compatible J T E D)
  (G : Pseudofunctor (Index L) (Index M)) (k : compatible T S E G)

def baseMap (F : K ⥤ L) : Pseudofunctor (Index K) (Index L) := F.op.op.toPseudofunctor

def pull : Pseudofunctor (AdmissibleOnly T E) (AdmissibleOnly J E) :=
  restrictedPull (fun F => admissible F J) (fun F => admissible F T) D h

theorem compatibleId : compatible J J E (Pseudofunctor.id (Index K)) := by
  intro F a
  rw [leftIdentityEq]
  exact a

include h k in
theorem compatibleComp : compatible J S E (D.comp G) := by
  intro F a
  rw [pseudoAssocEq]
  exact h _ (k F a)

theorem pullId :
    pull J J E _ (compatibleId J E) = Pseudofunctor.id _ :=
  restrictedId _ _ rfl _

theorem pullComp :
    (pull T S E G k).comp (pull J T E D h) =
      pull J S E (D.comp G) (compatibleComp J T S E D h G k) :=
  restrictedComp _ _ _ _ _ _ _ _

theorem pullTriple {N : Type u} [Category.{u} N] (R : GrothendieckTopology N)
    (H : Pseudofunctor (Index M) (Index N)) (l : compatible S R E H) :
    (pull S R E H l).comp (pull J S E (D.comp G) (compatibleComp J T S E D h G k)) =
      (pull T R E (G.comp H) (compatibleComp T S R E G k H l)).comp (pull J T E D h) := by
  rw [← pullComp J T S E D h G k, ← pullComp T S R E G k H l, pseudoAssocEq]

theorem pullUnits :
    (pull T T E _ (compatibleId T E)).comp (pull J T E D h) = pull J T E D h ∧
      (pull J T E D h).comp (pull J J E _ (compatibleId J E)) = pull J T E D h := by
  rw [pullId,pullId]
  exact ⟨leftIdentityEq _,rightIdentity _⟩

def route := (restriction T E).comp (pull J T E D h)
def transfer := (route J T E D h).comp (inverseRestriction J E (supply J E hc))

def baseSquare : Bicategory.Equivalence
    ((transfer J T E hc D h).comp (restriction J E)) (route J T E D h) :=
  comparisonSquare _ _ _ (counitEquivalence (completePresentation J E hc))

def transferUnit : Bicategory.Equivalence (Pseudofunctor.id (Extensions J E))
    (transfer J J E hc _ (compatibleId J E)) := by
  unfold transfer route
  rw [pullId,rightIdentity]
  exact unitEquivalence (completePresentation J E hc)

def transferComp : Bicategory.Equivalence
    ((transfer T S E hc G k).comp (transfer J T E hc D h))
    (transfer J S E hc (D.comp G) (compatibleComp J T S E D h G k)) := by
  let z := postEquiv (postEquiv (baseSquare T S E hc G k) (pull J T E D h))
    (inverseRestriction J E (supply J E hc))
  unfold transfer route
  simp only [transfer, route, pseudoAssocEq] at z
  rw [← pullComp J T S E D h G k]
  simp only [pseudoAssocEq]
  exact z

theorem integrated (F : Pseudofunctor (Index K) E) :
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E (supply J E hc)) ∧
    (admissible F J ↔ ∃ A : Extensions J E, Nonempty (Bicategory.Equivalence
      ((generators J (constructed J)).comp A.val) F)) ∧
    ForwardSwallowtailPredicate (completeComparison J E hc).datum
      (completeComparison J E hc).forwardInterchanger ∧
    ReverseSwallowtailPredicate (completeComparison J E hc).datum
      (completeComparison J E hc).reverseInterchanger :=
  ⟨(completeUniversal J E hc).1,(completeUniversal J E hc).2,imageIff J E hc F,
    (completeComparison J E hc).forward_swallowtail,(completeComparison J E hc).reverse_swallowtail⟩
end Sites

section Boundaries
universe a b c d e f g i
variable {B : Type a} [Category.{b} B] {A : Type c} [Category.{d} A]
  {U : Type e} [Category.{f} U] {V : Type g} [Category.{i} V]
  (j : B ⥤ A) (P : B ⥤ U) (H : U ⥤ V)

def fills : Prop := ∃ X : A ⥤ U, Nonempty (j ⋙ X ≅ P)

theorem mapFill (h : fills j P) : fills j (P ⋙ H) := by
  obtain ⟨X,⟨p⟩⟩ := h
  exact ⟨X ⋙ H,⟨(Functor.associator j X H).symm ≪≫ Functor.isoWhiskerRight p H⟩⟩

theorem reflectFill (G : V ⥤ U) (r : H ⋙ G ≅ 𝟭 U) :
    fills j (P ⋙ H) ↔ fills j P := by
  refine ⟨?_,mapFill j P H⟩
  intro h
  obtain ⟨X,⟨p⟩⟩ := mapFill j _ G h
  exact ⟨X,⟨p ≪≫ Functor.associator P H G ≪≫ Functor.isoWhiskerLeft P r ≪≫ P.rightUnitor⟩⟩

theorem allTestsIff :
    (∀ (B' : Type e) [Category.{f} B'] (A' : Type g) [Category.{i} A']
      (j' : B' ⥤ A') (P' : B' ⥤ U), fills j' (P' ⋙ H) → fills j' P') ↔
      ∃ G : V ⥤ U, Nonempty (H ⋙ G ≅ 𝟭 U) := by
  constructor
  · intro test
    apply test U V H (𝟭 U)
    exact ⟨𝟭 V,⟨H.rightUnitor ≪≫ H.leftUnitor.symm⟩⟩
  · rintro ⟨G,⟨r⟩⟩ B' _ A' _ j' P'
    exact (reflectFill j' P' H G r).mp

theorem universalLoss :
    (¬ ∃ G : V ⥤ U, Nonempty (H ⋙ G ≅ 𝟭 U)) ↔
      (¬ fills H (𝟭 U)) ∧ fills H ((𝟭 U) ⋙ H) :=
  ⟨fun h => ⟨h,⟨𝟭 V,⟨H.rightUnitor ≪≫ H.leftUnitor.symm⟩⟩⟩,fun h => h.1⟩

theorem splitNecessary (h : ¬ fills j P) (k : fills j (P ⋙ H)) (G : V ⥤ U) :
    ¬ Nonempty (H ⋙ G ≅ 𝟭 U) :=
  fun ⟨r⟩ => h ((reflectFill j P H G r).mp k)

variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  (E : Type w) [Bicategory.{u,u} E] (X Y : Extensions J E)

theorem allShapes (Q : B ⥤ (X ⟶ Y)) :
    fills j (Q ⋙ (restriction J E).mapFunctor X Y) ↔ fills j Q := by
  let H := (restriction J E).mapFunctor X Y
  letI : H.IsEquivalence := restrictionLocal J E X Y
  exact reflectFill j Q H H.asEquivalence.inverse H.asEquivalence.unitIso.symm

theorem stackShapes (X Y : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})
    (Q : B ⥤ (X ⟶ Y)) :
    fills j (Q ⋙ (reflectD J (constructed J)).mapFunctor X Y) ↔
      fills j ((Q ⋙ (reflectD J (constructed J)).mapFunctor X Y) ⋙
        (KUOS.Architecture.DependentOriginationEtaV32.inclusion J).mapFunctor
          ((reflectD J (constructed J)).obj X) ((reflectD J (constructed J)).obj Y)) := by
  let Z := (reflectD J (constructed J)).obj X
  let W := (reflectD J (constructed J)).obj Y
  let e := forgetHom (fun F : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u} => F.IsStack J) Z W
  exact (reflectFill j _ e.functor e.inverse e.unitIso.symm).symm
end Boundaries
end

#print axioms evaluated
#print axioms passes
#print axioms passesIff
#print axioms independent
#print axioms comparisonOfChoices
#print axioms intrinsic
#print axioms intrinsicIff
#print axioms rawUniversal
#print axioms rejection
#print axioms postEquiv
#print axioms Index
#print axioms compatible
#print axioms baseMap
#print axioms pull
#print axioms compatibleId
#print axioms compatibleComp
#print axioms pullId
#print axioms pullComp
#print axioms pullTriple
#print axioms pullUnits
#print axioms route
#print axioms transfer
#print axioms baseSquare
#print axioms transferUnit
#print axioms transferComp
#print axioms integrated
#print axioms fills
#print axioms mapFill
#print axioms reflectFill
#print axioms allTestsIff
#print axioms universalLoss
#print axioms splitNecessary
#print axioms allShapes
#print axioms stackShapes
end KUOS.Architecture.DependentOriginationEtaV143
