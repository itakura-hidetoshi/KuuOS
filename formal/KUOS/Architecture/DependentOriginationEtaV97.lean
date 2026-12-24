import KUOS.Architecture.DependentOriginationEtaV96
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Descent without a supplied global comparison. Boundary defects and overlap witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV97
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
open KUOS.Architecture.DependentOriginationEtaV5 (ordinaryCompEq pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
open KUOS.Architecture.DependentOriginationEtaV61
open KUOS.Architecture.DependentOriginationEtaV62
open KUOS.Architecture.DependentOriginationEtaV60
open KUOS.Architecture.DependentOriginationEtaV63
open KUOS.Architecture.DependentOriginationEtaV64
universe u w v t
open KUOS.Architecture.DependentOriginationEtaV65
open KUOS.Architecture.DependentOriginationEtaV66
open KUOS.Architecture.DependentOriginationEtaV67

open KUOS.Architecture.DependentOriginationEtaV68
open KUOS.Architecture.DependentOriginationEtaV69
open KUOS.Architecture.DependentOriginationEtaV70
open KUOS.Architecture.DependentOriginationEtaV71

open KUOS.Architecture.DependentOriginationEtaV72

open KUOS.Architecture.DependentOriginationEtaV73

open KUOS.Architecture.DependentOriginationEtaV74

open KUOS.Architecture.DependentOriginationEtaV75

open KUOS.Architecture.DependentOriginationEtaV76
open CategoryTheory.Functor (isoWhiskerLeft isoWhiskerRight)

open KUOS.Architecture.DependentOriginationEtaV78


open KUOS.Architecture.DependentOriginationEtaV83
open KUOS.Architecture.DependentOriginationEtaV84
open KUOS.Architecture.DependentOriginationEtaV85
open KUOS.DependentOriginationFreePathEvaluatorV2_57

open KUOS.Architecture.DependentOriginationEtaV86

open KUOS.Architecture.DependentOriginationEtaV87

open KUOS.Architecture.DependentOriginationEtaV88

open KUOS.Architecture.DependentOriginationEtaV89

open KUOS.Architecture.DependentOriginationEtaV90

open KUOS.Architecture.DependentOriginationEtaV91
open KUOS.Architecture.DependentOriginationEtaV79

open KUOS.Architecture.DependentOriginationEtaV92

open KUOS.Architecture.DependentOriginationEtaV93

open KUOS.Architecture.DependentOriginationEtaV94

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

open KUOS.Architecture.DependentOriginationEtaV95


open KUOS.Architecture.DependentOriginationEtaV96

section Canonical
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (e : SameBoundary W U J D)

include e in
theorem liveUniversal : UniversalComparison W U J D hi hk
    (liveAtlas J) (liveAtlas D) (liveMatches J hi) (liveMatches D hk) :=
  (KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W U J D hi hk
    _ _ (liveMatches J hi) (liveMatches D hk)).mpr e

def destination := (chartEta U D hk).comp
  (pullBody W U J D hi hk (liveAtlas J) (liveAtlas D) (liveMatches J hi) (liveMatches D hk)
    (liveUniversal W J hi U D hk e))

def canonical : Bicategory.Equivalence (chartEta W J hi) (destination W J hi U D hk e) :=
  explicitEquiv W U J D hi hk e (indexStack W U J D hi hk
    (liveAtlas J) (liveAtlas D) (liveMatches J hi) (liveMatches D hk)
    (liveUniversal W J hi U D hk e))

theorem visibleProfile :
    SameBoundary W U J D ↔ ∀ x, Visible W J x ↔ Visible U D x := by
  classical
  unfold SameBoundary Visible
  exact ⟨fun h x => not_congr (h x), fun h x => by simpa using not_congr (h x)⟩
end Canonical

variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (S : I → MorphismProperty C)
  (N : ∀ i, GrothendieckTopology (LocalizedContext (S i)))
  (hs : ∀ i, ∀ {x y : LocalizedContext (S i)} (f : x ⟶ y), IsIso f)
  (loc : ∀ i, SameBoundary (V i) (S i) (K i) (N i))
  (q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)))

def refs (i : I) := canonical (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)

def valueAt (i : I) := localValue W hi V K hj
  (fun j => (defect (q j) (refs V K hj S N hs loc j)).hom) i

def jump (i j : I) (x : C) : W.Q.obj x ⟶ W.Q.obj x := by
  letI := hi (valueAt W hi V K hj S N hs loc q j x)
  exact valueAt W hi V K hj S N hs loc q i x ≫ inv (valueAt W hi V K hj S N hs loc q j x)

theorem triangle (i j k : I) (x : C) :
    jump W hi V K hj S N hs loc q i j x ≫ jump W hi V K hj S N hs loc q j k x =
      jump W hi V K hj S N hs loc q i k x := by
  letI := hi (valueAt W hi V K hj S N hs loc q j x)
  unfold jump
  simp [Category.assoc]

theorem jumpIff (i j : I) (x : C) :
    jump W hi V K hj S N hs loc q i j x = 𝟙 _ ↔
      valueAt W hi V K hj S N hs loc q i x = valueAt W hi V K hj S N hs loc q j x := by
  let b := valueAt W hi V K hj S N hs loc q j x
  letI := hi b
  change valueAt W hi V K hj S N hs loc q i x ≫ inv b = 𝟙 _ ↔ _ = b
  rw [← cancel_mono b]
  simp

def Mismatch : Prop := ∃ i j x, Visible (V i) (K i) x ∧ Visible (V j) (K j) x ∧
  jump W hi V K hj S N hs loc q i j x ≠ 𝟙 _

theorem mismatchIff :
    Mismatch W hi V K hj S N hs loc q ↔ ¬ Overlap W hi V K hj (refs V K hj S N hs loc) q := by
  classical
  constructor
  · rintro ⟨i,j,x,v,u,n⟩ h
    exact n ((jumpIff W hi V K hj S N hs loc q i j x).mpr (h i j x v u))
  · intro n
    apply Classical.byContradiction
    intro m
    apply n
    intro i j x v u
    apply (jumpIff W hi V K hj S N hs loc q i j x).mp
    exact Classical.byContradiction fun t => m ⟨i,j,x,v,u,t⟩

theorem defaultOverlap :
    Overlap W hi V K hj (refs V K hj S N hs loc) (refs V K hj S N hs loc) := by
  intro i j x _ _
  change moveCentre (V i) (hj i) W hi
      (coord (V i) (K i) (hj i) (refs V K hj S N hs loc i) (refs V K hj S N hs loc i)) x =
    moveCentre (V j) (hj j) W hi
      (coord (V j) (K j) (hj j) (refs V K hj S N hs loc j) (refs V K hj S N hs loc j)) x
  rw [coordSelf,coordSelf]
  exact ((shift (V i) W (hj i) hi).functor.map_id ((V i).Q.obj x)).trans
    ((shift (V j) W (hj j) hi).functor.map_id ((V j).Q.obj x)).symm

universe l
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,l} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext U))
  (ma : matchesAtlas J A) (mb : matchesAtlas D B)
  (left : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  (right : ∀ i x, Visible (S i) (N i) x → Visible U D x)

def BoundaryFault : Prop := ∃ x, ¬ Seen V K x ∧ ¬ (Visible W J x ↔ Visible U D x)

include loc left right in
theorem unseenIff : SameBoundary W U J D ↔ ¬ BoundaryFault W J V K U D := by
  rw [visibleProfile]
  constructor
  · exact fun r ⟨x,_,n⟩ => n (r x)
  · intro n x
    by_cases a : Seen V K x
    · obtain ⟨i,v⟩ := a
      have t := (visibleProfile (V i) (K i) (S i) (N i)).mp (loc i) x
      exact iff_of_true (left i x v) (right i x (t.mp v))
    · exact Classical.byContradiction fun k => n ⟨x,a,k⟩

include loc left right in
theorem existenceCriterion :
    UniversalComparison W U J D hi hk A B ma mb ↔ ¬ BoundaryFault W J V K U D :=
  (KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W U J D hi hk A B ma mb).trans
    (unseenIff W J V K S N loc U D left right)

def Solution : Prop :=
  ∃ h : UniversalComparison W U J D hi hk A B ma mb,
    LocalAndEssential (pullBody W U J D hi hk A B ma mb h) ∧
    NativeCocont (pullBody W U J D hi hk A B ma mb h) ∧
    ∃ p : Bicategory.Equivalence (atlasEta W J hi A ma)
      ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)),
      atPresentation W J hi V K hj (refs V K hj S N hs loc) q _ ((matchesGenerated J hi A).mp ma)
        (atlasExplicit W U J D hi hk A B ma mb h) p ∧
      ComponentTests (atlasEta W J hi A ma)
        ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)) p.hom

include left right in
theorem descentCriterion :
    Solution W J hi V K hj S N hs loc q U D hk A B ma mb ↔
      ¬ BoundaryFault W J V K U D ∧ ¬ Mismatch W hi V K hj S N hs loc q := by
  classical
  have a := existenceCriterion W J hi V K S N loc U D hk A B ma mb left right
  have r := mismatchIff W hi V K hj S N hs loc q
  constructor
  · rintro ⟨h,t⟩
    exact ⟨a.mp h,fun e => (r.mp e) ((universalDescent W J hi V K hj left
      (refs V K hj S N hs loc) q U D hk A B ma mb h).mp t)⟩
  · rintro ⟨n,k⟩
    have h := a.mpr n
    exact ⟨h,(universalDescent W J hi V K hj left (refs V K hj S N hs loc) q
      U D hk A B ma mb h).mpr (Classical.byContradiction fun e => k (r.mpr e))⟩

include left right in
theorem obstructions :
    ¬ Solution W J hi V K hj S N hs loc q U D hk A B ma mb ↔
      BoundaryFault W J V K U D ∨ Mismatch W hi V K hj S N hs loc q := by
  classical
  rw [descentCriterion W J hi V K hj S N hs loc q U D hk A B ma mb left right]
  tauto

def Covers : Prop := ∀ x, (Visible W J x ∨ Visible U D x) → Seen V K x

theorem coveredBoundary (c : Covers W J V K U D) : ¬ BoundaryFault W J V K U D := by
  rintro ⟨x,n,k⟩
  exact k ⟨fun v => (n (c x (.inl v))).elim,fun v => (n (c x (.inr v))).elim⟩

include hi hk loc left right in
theorem coveredAdmissible (c : Covers W J V K U D) :
    rawAdmissible W J = rawAdmissible U D := by
  have a := (unseenIff W J V K S N loc U D left right).mpr (coveredBoundary W J V K U D c)
  funext R
  exact propext ((admissibleIffProfile W U J D (groupoidSame W U hi hk)).mpr a R)

include left right in
theorem coveredDescent (c : Covers W J V K U D) :
    Solution W J hi V K hj S N hs loc q U D hk A B ma mb ↔
      ¬ Mismatch W hi V K hj S N hs loc q := by
  rw [descentCriterion W J hi V K hj S N hs loc q U D hk A B ma mb left right]
  exact and_iff_right (coveredBoundary W J V K U D c)

include left right in
theorem buildReference (c : Covers W J V K U D) :
    Solution W J hi V K hj S N hs loc (refs V K hj S N hs loc) U D hk A B ma mb := by
  apply (coveredDescent W J hi V K hj S N hs loc (refs V K hj S N hs loc)
    U D hk A B ma mb left right c).mpr
  exact fun t => (mismatchIff W hi V K hj S N hs loc (refs V K hj S N hs loc)).mp t
    (defaultOverlap W hi V K hj S N hs loc)

section Unique
variable (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
  (e : T = (liveAtlas J).generatedTopology)
  {R : Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack T) => x.val))}


theorem uniqueAt (g : GapRigid W J V K)
    (a p r : Bicategory.Equivalence (presentedEta W J hi T e) R)
    (hp : atPresentation W J hi V K hj (refs V K hj S N hs loc) q T e a p)
    (hr : atPresentation W J hi V K hj (refs V K hj S N hs loc) q T e a r) :
    Nonempty (p.hom ≅ r.hom) := by
  subst T
  exact comparisonUnique W J hi V K hj a (refs V K hj S N hs loc) q g p r hp hr
end Unique

include left right in
theorem coveredUnique (c : Covers W J V K U D) (m : ¬ Mismatch W hi V K hj S N hs loc q) :
    ∃ h : UniversalComparison W U J D hi hk A B ma mb,
    ∃ p : Bicategory.Equivalence (atlasEta W J hi A ma)
      ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)),
      atPresentation W J hi V K hj (refs V K hj S N hs loc) q _ ((matchesGenerated J hi A).mp ma)
        (atlasExplicit W U J D hi hk A B ma mb h) p ∧
      ∀ r : Bicategory.Equivalence (atlasEta W J hi A ma)
        ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)),
        atPresentation W J hi V K hj (refs V K hj S N hs loc) q _ ((matchesGenerated J hi A).mp ma)
          (atlasExplicit W U J D hi hk A B ma mb h) r → Nonempty (p.hom ≅ r.hom) := by
  obtain ⟨h,_,_,p,k,_⟩ := (coveredDescent W J hi V K hj S N hs loc q
    U D hk A B ma mb left right c).mpr m
  have g : GapRigid W J V K := fun x v n => (n (c x (.inl v))).elim
  exact ⟨h,p,k,fun r t => uniqueAt W J hi V K hj S N hs loc q _
    ((matchesGenerated J hi A).mp ma) g (atlasExplicit W U J D hi hk A B ma mb h) p r k t⟩

theorem boundaryWitness (f : BoundaryFault W J V K U D) :
    ∃ x, ¬ Seen V K x ∧
      ((rawAdmissible W J (detector W x) ∧ ¬ rawAdmissible U D (detector W x)) ∨
       (rawAdmissible U D (detector U x) ∧ ¬ rawAdmissible W J (detector U x))) := by
  classical
  obtain ⟨x,n,k⟩ := f
  refine ⟨x,n,?_⟩
  by_cases v : Visible W J x
  · have r : ¬ Visible U D x := fun t => k (iff_of_true v t)
    exact Or.inl (detectorLoss W U J D x v (not_not.mp r))
  · have t : Visible U D x := Classical.byContradiction fun r => k (iff_of_false v r)
    exact Or.inr (detectorLoss U W D J x t (not_not.mp v))

end
#print axioms liveUniversal
#print axioms destination
#print axioms canonical
#print axioms visibleProfile
#print axioms refs
#print axioms valueAt
#print axioms jump
#print axioms triangle
#print axioms jumpIff
#print axioms Mismatch
#print axioms mismatchIff
#print axioms defaultOverlap
#print axioms BoundaryFault
#print axioms unseenIff
#print axioms existenceCriterion
#print axioms Solution
#print axioms descentCriterion
#print axioms obstructions
#print axioms Covers
#print axioms coveredBoundary
#print axioms coveredAdmissible
#print axioms coveredDescent
#print axioms buildReference
#print axioms uniqueAt
#print axioms coveredUnique
#print axioms boundaryWitness
end KUOS.Architecture.DependentOriginationEtaV97
