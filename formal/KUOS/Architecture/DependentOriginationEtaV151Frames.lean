import KUOS.Architecture.DependentOriginationEtaV150

/-! Exact reconstruction of the five exchange edges and three unit edges
in the original site-change frames.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV151Frames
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
open KUOS.Architecture.DependentOriginationEtaV25 (forwardModification reverseModification)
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
set_option maxHeartbeats 900000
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

open KUOS.Architecture.DependentOriginationEtaV143

open KUOS.Architecture.DependentOriginationEtaV144 (liftedIso liftedMap)
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146

open KUOS.Architecture.DependentOriginationEtaV147
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV25 (actualUnit actualCounit forwardUnit forwardCounit reverseCounit)

open KUOS.Architecture.DependentOriginationEtaV150

section Reconstruction
universe a b c
variable {B : Type a} [Bicategory.{c,b} B]
  {K : Type u} [Category.{u} K] {J : GrothendieckTopology K}
  {E : Type w} [Bicategory.{u,u} E]
  {F G : Pseudofunctor B (Extensions J E)}
  {p q r s t : F ⟶ G}

def trianglePicture (x : p ≅ q) (y : q ≅ r) (z : p ≅ r) : Prop :=
  ∃ (a : Frame p r) (b : Frame q r) (d : Frame r r),
    edge a b = x ∧ edge b d = y ∧ edge a d = z

theorem trianglePictureIff (x : p ≅ q) (y : q ≅ r) (z : p ≅ r) :
    trianglePicture x y z ↔ x.hom ≫ y.hom = z.hom := by
  constructor
  · rintro ⟨a,b,d,rfl,rfl,rfl⟩
    exact normalizedTriangle a b d
  · intro H
    refine ⟨canonicalFrame z,canonicalFrame y,canonicalFrame (Iso.refl r),?_,?_,?_⟩
    · rw [exactEdge]
      apply Iso.ext
      change z.hom ≫ y.inv = x.hom
      rw [← H,Category.assoc,Iso.hom_inv_id,Category.comp_id]
    · rw [exactEdge]
      apply Iso.ext
      simp
    · rw [exactEdge]
      apply Iso.ext
      simp

def pentagonPicture (x : p ≅ q) (y : q ≅ r) (z : r ≅ s) (u' : p ≅ t) (v' : t ≅ s) : Prop :=
  ∃ (a : Frame s p) (b : Frame r p) (d : Frame q p) (e : Frame p p) (k : Frame t p),
    edge e d = x ∧ edge d b = y ∧ edge b a = z ∧ edge e k = u' ∧ edge k a = v' ∧
    (edge a b).hom ≫ (edge b d).hom ≫ (edge d e).hom = (edge a k).hom ≫ (edge k e).hom

theorem pentagonPictureIff (x : p ≅ q) (y : q ≅ r) (z : r ≅ s) (u' : p ≅ t) (v' : t ≅ s) :
    pentagonPicture x y z u' v' ↔ x.hom ≫ y.hom ≫ z.hom = u'.hom ≫ v'.hom := by
  constructor
  · rintro ⟨a,b,d,e,k,rfl,rfl,rfl,rfl,rfl,_⟩
    exact normalizedPentagon e d b a k
  · intro H
    refine ⟨canonicalFrame (u' ≪≫ v').symm,canonicalFrame (x ≪≫ y).symm,
      canonicalFrame x.symm,canonicalFrame (Iso.refl p),canonicalFrame u'.symm,
      ?_,?_,?_,?_,?_,normalizedPentagon _ _ _ _ _⟩
    · rw [exactEdge]
      apply Iso.ext
      simp
    · rw [exactEdge]
      apply Iso.ext
      simp
    · rw [exactEdge]
      apply Iso.ext
      change (y.inv ≫ x.inv) ≫ u'.hom ≫ v'.hom = z.hom
      rw [Category.assoc]
      rw [← H]
      simp only [Iso.inv_hom_id_assoc,Iso.inv_hom_id]
    · rw [exactEdge]
      apply Iso.ext
      simp
    · rw [exactEdge]
      apply Iso.ext
      simp

theorem uniquelyRecovered (x : p ≅ q) :
    ∃! z : p ≅ q, restrictIso z = restrictIso x :=
  ⟨x,rfl,fun _ h => (observedEquiv p q).injective h⟩

theorem recoverFrame (a : Frame p q) :
    canonicalFrame (normalizePath p q a) = a := by
  apply Subtype.ext
  funext x
  apply Iso.ext
  exact realizesGlobal p q a.val a.property x

def frameEquiv (a b : F ⟶ G) : Frame a b ≃ (a ≅ b) where
  toFun := normalizePath a b
  invFun := canonicalFrame
  left_inv := recoverFrame
  right_inv := canonicalValue

theorem uniqueObserved (z : Observed p q) :
    ∃! j : p ≅ q, restrictIso j = z :=
  ⟨descend z,restrictDescend z,fun j hj => ((compareIff z j).mpr hj.symm).symm⟩

theorem uniqueFrame (z : Observed p q) :
    ∃! a : Frame p q, restrictIso (normalizePath p q a) = z := by
  refine ⟨fromObserved z,restrictDescend z,?_⟩
  intro a ha
  apply (frameEquiv p q).injective
  exact ((compareIff z (normalizePath p q a)).mpr ha.symm).symm

#print axioms trianglePicture
#print axioms trianglePictureIff
#print axioms pentagonPicture
#print axioms pentagonPictureIff
#print axioms uniquelyRecovered
#print axioms recoverFrame
#print axioms frameEquiv
#print axioms uniqueObserved
#print axioms uniqueFrame

end Reconstruction

section Paths
variable {K L M N O : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  [Category.{u} N] [Category.{u} O]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L} {S : GrothendieckTopology M}
  {R : GrothendieckTopology N} {V : GrothendieckTopology O}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)

variable (f : Change J T E) (g : Change T S E) (h : Change S R E) (i : Change R V E)

def unitFrames : Prop :=
  trianglePicture (along (compareLeft hc f g) (compareRight hc f g)
      (modelL hc f g ≪≫ (modelR hc f g).symm))
    (compareRight hc f g ≪≫ modelR hc f g) (compareLeft hc f g ≪≫ modelL hc f g)

def exchangeFrames : Prop :=
  pentagonPicture (transported32 hc f g h i)
    (transported21 hc f g h i)
    (transported10 hc f g h i)
    (transported34 hc f g h i)
    (transported40 hc f g h i)

theorem exactUnitFrames : unitFrames hc f g :=
  (trianglePictureIff (along (compareLeft hc f g) (compareRight hc f g)
      (modelL hc f g ≪≫ (modelR hc f g).symm))
    (compareRight hc f g ≪≫ modelR hc f g) (compareLeft hc f g ≪≫ modelL hc f g)).mpr (actualTriangle hc f g)

theorem exactExchangeFrames : exchangeFrames hc f g h i :=
  (pentagonPictureIff (transported32 hc f g h i)
    (transported21 hc f g h i)
    (transported10 hc f g h i)
    (transported34 hc f g h i)
    (transported40 hc f g h i)).mpr (actualPentagon hc f g h i)

theorem indexedUniversal (P : Pseudofunctor (Index L) E) :
    LocalAndEssential (restriction J E) ∧
    LocalAndEssential (inverseRestriction J E (supply J E hc)) ∧
    unitFrames hc f g ∧ exchangeFrames hc f g h i ∧
    (∀ (p q : FourPath hc f g h i) (z : Observed p q), ∃! j : p ≅ q, restrictIso j = z) ∧
    (∀ (p q : FourPath hc f g h i) (z : Observed p q),
      ∃! a : Frame p q, restrictIso (normalizePath p q a) = z) ∧
    triangleLaw hc f g ∧ pentagonLaw hc f g h i ∧
    (admissible P T ↔ ∃ A : Extensions T E, Nonempty (Bicategory.Equivalence
      ((generators T (constructed T)).comp A.val) P)) ∧
    (admissible P T → ∃ B : Extensions J E, Nonempty (Bicategory.Equivalence
      ((generators J (constructed J)).comp B.val) (f.val.comp P))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc f).comp (restriction J E))
      (route J T E f.val f.property)) ∧
    Nonempty (Bicategory.Equivalence (Pseudofunctor.id (Extensions J E))
      (trSite hc (stay J E))) ∧
    Nonempty (Bicategory.Equivalence ((trSite hc g).comp (trSite hc f))
      (trSite hc (joinSites f g))) :=
  ⟨(siteUniversal hc f).1,(siteUniversal hc f).2.1,
    exactUnitFrames hc f g,exactExchangeFrames hc f g h i,
    fun _ _ z => uniqueObserved z,fun _ _ z => uniqueFrame z,
    coherentSiteChange hc f g h i P⟩
#print axioms unitFrames
#print axioms exchangeFrames
#print axioms exactUnitFrames
#print axioms exactExchangeFrames
#print axioms indexedUniversal

end Paths
end
end KUOS.Architecture.DependentOriginationEtaV151Frames
