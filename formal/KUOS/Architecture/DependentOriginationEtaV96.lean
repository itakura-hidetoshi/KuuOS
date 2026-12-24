import KUOS.Architecture.DependentOriginationEtaV95
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Relative descent of comparisons between eta presentations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV96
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


variable {Y : Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} =>
        F.IsStack (liveAtlas J).generatedTopology) => x.val))}

theorem traceProduct (p r : (chartEta W J hi) ⟶ (chartEta W J hi)) (x : C) :
    traceAt W J hi (p ≫ r) x = traceAt W J hi p x ≫ traceAt W J hi r x := by
  by_cases v : Visible W J x
  · let i : Live J ⟨op (W.Q.obj x)⟩ := ⟨v⟩
    let z : LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ := ⟨op (op (W.Q.obj x))⟩
    let a := ((p.app ⟨x⟩).hom.app z).toFunctor.obj
      (fun _ => Discrete.mk (𝟙 (op (W.Q.obj x))))
    rw [traceLive W J hi (p ≫ r) x i, traceLive W J hi p x i]
    exact congrArg (fun d => d.as.unop) (sampleAll W J hi r x z a i)
  · rw [traceSupported W J hi (p ≫ r) x v, traceSupported W J hi p x v,
      traceSupported W J hi r x v, Category.id_comp]

def coord (p b : Bicategory.Equivalence (chartEta W J hi) Y) := traceAt W J hi (defect p b).hom

theorem coordIff (p r b : Bicategory.Equivalence (chartEta W J hi) Y) :
    Nonempty (p.hom ≅ r.hom) ↔ coord W J hi p b = coord W J hi r b :=
  (completeInvariant p r b).trans (traceIff W J hi _ _)

theorem coordChain (p b d : Bicategory.Equivalence (chartEta W J hi) Y) (x : C) :
    coord W J hi p d x = coord W J hi p b x ≫ coord W J hi b d x := by
  have e := (traceIff W J hi _ _).mp ⟨defectPaste p b d⟩
  exact (congrFun e.symm x).trans (traceProduct W J hi _ _ x)

theorem coordSelf (b : Bicategory.Equivalence (chartEta W J hi) Y) :
    coord W J hi b b = fun x => 𝟙 (W.Q.obj x) :=
  ((traceIff W J hi _ _).mp ⟨b.unit.symm⟩).trans (traceId W J hi)

theorem coordTwist (a : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi)) (b : Bicategory.Equivalence (chartEta W J hi) Y) :
    coord W J hi (KUOS.Architecture.DependentOriginationEtaV93.chain a b) b = traceAt W J hi a.hom :=
  (traceIff W J hi _ _).mp ⟨recoverTwist a b⟩

variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (inc : ∀ i x, Visible (V i) (K i) x → Visible W J x)
  {Z : ∀ i, Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext (V i))ᵒᵖ)ᵒᵖ) Cat.{u,u} =>
        F.IsStack (liveAtlas (K i)).generatedTopology) => x.val))}
  (b : Bicategory.Equivalence (chartEta W J hi) Y)
  (d q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i))

def restricted (p : Bicategory.Equivalence (chartEta W J hi) Y) (i : I) :=
  KUOS.Architecture.DependentOriginationEtaV93.chain (restrictSym W J hi (V i) (K i) (hj i) (defect p b).hom) (d i)

def Matches (p : Bicategory.Equivalence (chartEta W J hi) Y) : Prop :=
  ∀ i, Nonempty ((restricted W J hi V K hj b d p i).hom ≅ (q i).hom)

def Overlap : Prop :=
  Compatible W hi V K hj (fun i => (defect (q i) (d i)).hom)

theorem relativeIff (p : Bicategory.Equivalence (chartEta W J hi) Y) :
    Matches W J hi V K hj b d q p ↔
      Glued W J hi V K hj (fun i => (defect (q i) (d i)).hom) (defect p b).hom :=
  forall_congr' fun i => twistUnique _ (q i) (d i)

theorem coordinateTest (p : Bicategory.Equivalence (chartEta W J hi) Y) :
    Matches W J hi V K hj b d q p ↔ ∀ i x, Visible (V i) (K i) x →
      coord W J hi p b x = moveCentre (V i) (hj i) W hi
        (coord (V i) (K i) (hj i) (q i) (d i)) x :=
  (relativeIff W J hi V K hj b d q p).trans (glueValues W J hi V K hj _ _)

theorem baseChange (p b' : Bicategory.Equivalence (chartEta W J hi) Y)
    (d' : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i))
    (h : Matches W J hi V K hj b' d' d b) :
    Matches W J hi V K hj b d q p ↔ Matches W J hi V K hj b' d' q p := by
  rw [coordinateTest, coordinateTest]
  have e := (coordinateTest W J hi V K hj b' d' d b).mp h
  apply forall_congr'
  intro i
  apply forall_congr'
  intro x
  apply forall_congr'
  intro v
  let G := (shift (V i) W (hj i) hi).functor
  let t := coord W J hi b b' x
  letI := hi t
  rw [coordChain W J hi p b b' x]
  have u := e i x v
  unfold moveCentre at u ⊢
  rw [coordChain (V i) (K i) (hj i) (q i) (d i) (d' i) x, G.map_comp, ← u]
  exact (cancel_mono t).symm

theorem twistGlued (a : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi)) :
    Matches W J hi V K hj b d q (KUOS.Architecture.DependentOriginationEtaV93.chain a b) ↔
      Glued W J hi V K hj (fun i => (defect (q i) (d i)).hom) a.hom := by
  rw [coordinateTest, glueValues, coordTwist]
  rfl

include inc in
theorem comparisonDescent :
    (∃ p : Bicategory.Equivalence (chartEta W J hi) Y, Matches W J hi V K hj b d q p) ↔
      Overlap W hi V K hj d q := by
  constructor
  · rintro ⟨p,h⟩
    exact necessary W J hi V K hj _ _ ((relativeIff W J hi V K hj b d q p).mp h)
  · intro h
    obtain ⟨a,t⟩ := (descentIff W J hi V K hj inc
      (fun i => (defect (q i) (d i)).hom)).mpr h
    exact ⟨KUOS.Architecture.DependentOriginationEtaV93.chain a b,(twistGlued W J hi V K hj b d q a).mpr t⟩

theorem comparisonUnique (h : GapRigid W J V K) (p r : Bicategory.Equivalence (chartEta W J hi) Y)
    (hp : Matches W J hi V K hj b d q p) (hr : Matches W J hi V K hj b d q r) :
    Nonempty (p.hom ≅ r.hom) :=
  (completeInvariant p r b).mpr (glueUnique W J hi V K hj _ h _ _
    ((relativeIff W J hi V K hj b d q p).mp hp) ((relativeIff W J hi V K hj b d q r).mp hr))

theorem sameRestrictions (p r : Bicategory.Equivalence (chartEta W J hi) Y) :
    (∀ i, Nonempty ((restricted W J hi V K hj b d p i).hom ≅
      (restricted W J hi V K hj b d r i).hom)) ↔
    ∀ i x, Visible (V i) (K i) x → coord W J hi p b x = coord W J hi r b x := by
  apply forall_congr'
  intro i
  let a := restrictSym W J hi (V i) (K i) (hj i) (defect p b).hom
  let c := restrictSym W J hi (V i) (K i) (hj i) (defect r b).hom
  refine Iff.trans ?_ (restrictKernel W J hi (V i) (K i) (hj i) (defect p b).hom (defect r b).hom)
  constructor
  · intro t
    obtain ⟨u⟩ := (twistUnique a (KUOS.Architecture.DependentOriginationEtaV93.chain c (d i)) (d i)).mp t
    exact ⟨u ≪≫ recoverTwist c (d i)⟩
  · rintro ⟨u⟩
    exact ⟨whiskerRightIso u (d i).hom⟩

theorem referenceMatches : Matches W J hi V K hj b d d b := by
  apply (coordinateTest W J hi V K hj b d d b).mpr
  intro i x _
  rw [coordSelf, coordSelf]
  exact ((shift (V i) W (hj i) hi).functor.map_id ((V i).Q.obj x)).symm

theorem hiddenComparison (x : C) (v : Visible W J x) (n : ¬ Seen V K x)
    (c : W.Q.obj x ⟶ W.Q.obj x) (h : ∀ f : W.Q.obj x ⟶ W.Q.obj x, f ≫ c = c ≫ f) :
    ∃ p : Bicategory.Equivalence (chartEta W J hi) Y, Matches W J hi V K hj b d d p ∧
      coord W J hi p b x = c := by
  obtain ⟨a,e,t⟩ := gapWitness W J hi V K hj x v n c h
  refine ⟨KUOS.Architecture.DependentOriginationEtaV93.chain a b,?_,congrFun (coordTwist W J hi a b) x |>.trans e⟩
  apply (coordinateTest W J hi V K hj b d d _).mpr
  intro i y u
  rw [coordTwist]
  have k := (restrictKernel W J hi (V i) (K i) (hj i) a.hom (𝟙 _)).mp (t i) y u
  rw [traceId] at k
  have g := (coordinateTest W J hi V K hj b d d b).mp
    (referenceMatches W J hi V K hj b d) i y u
  rw [coordSelf] at g
  exact k.trans g

include inc in
theorem effectiveComparison :
    (∀ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i),
      Overlap W hi V K hj d s →
      ∃ p : Bicategory.Equivalence (chartEta W J hi) Y, Matches W J hi V K hj b d s p ∧
        ∀ r : Bicategory.Equivalence (chartEta W J hi) Y, Matches W J hi V K hj b d s r →
          Nonempty (p.hom ≅ r.hom)) ↔ GapRigid W J V K := by
  constructor
  · intro t x v n c h
    have u := referenceMatches W J hi V K hj b d
    obtain ⟨p,_,k⟩ := t d ((comparisonDescent W J hi V K hj inc b d d).mp ⟨b,u⟩)
    obtain ⟨r,l,e⟩ := hiddenComparison W J hi V K hj b d x v n c h
    have i := (coordIff W J hi r b b).mp ⟨(k r l).some.symm ≪≫ (k b u).some⟩
    rw [← e,i,coordSelf]
  · intro h s t
    obtain ⟨p,l⟩ := (comparisonDescent W J hi V K hj inc b d s).mpr t
    exact ⟨p,l,fun r => comparisonUnique W J hi V K hj b d s h p r l⟩

include inc in
theorem overlapChange (b' : Bicategory.Equivalence (chartEta W J hi) Y)
    (d' : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i)) (Z i))
    (h : Matches W J hi V K hj b' d' d b) :
    Overlap W hi V K hj d q ↔ Overlap W hi V K hj d' q := by
  rw [← comparisonDescent W J hi V K hj inc b d q,
      ← comparisonDescent W J hi V K hj inc b' d' q]
  exact exists_congr fun p => baseChange W J hi V K hj b d q p b' d' h

section Presented
variable (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
  (e : T = (liveAtlas J).generatedTopology)
  {R : Pseudofunctor (LocallyDiscrete C)
    (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor
      (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack T) => x.val))}

def atPresentation (a p : Bicategory.Equivalence (presentedEta W J hi T e) R) : Prop := by
  subst T
  exact Matches W J hi V K hj a d q p

include inc in
theorem presentedDescent (a : Bicategory.Equivalence (presentedEta W J hi T e) R) :
    (∃ p : Bicategory.Equivalence (presentedEta W J hi T e) R,
      atPresentation W J hi V K hj d q T e a p) ↔ Overlap W hi V K hj d q := by
  subst T
  exact comparisonDescent W J hi V K hj inc a d q
end Presented

universe l
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,l} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext U))
  (ma : matchesAtlas J A) (mb : matchesAtlas D B)
  (h : UniversalComparison W U J D hi hk A B ma mb)

include inc in
theorem universalDescent :
    (LocalAndEssential (pullBody W U J D hi hk A B ma mb h) ∧
      NativeCocont (pullBody W U J D hi hk A B ma mb h) ∧
      ∃ p : Bicategory.Equivalence (atlasEta W J hi A ma)
        ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)),
        atPresentation W J hi V K hj d q _ ((matchesGenerated J hi A).mp ma)
          (atlasExplicit W U J D hi hk A B ma mb h) p ∧
        ComponentTests (atlasEta W J hi A ma)
          ((atlasEta U D hk B mb).comp (pullBody W U J D hi hk A B ma mb h)) p.hom) ↔
    Overlap W hi V K hj d q := by
  have t := presentedDescent W J hi V K hj inc d q _ ((matchesGenerated J hi A).mp ma)
    (atlasExplicit W U J D hi hk A B ma mb h)
  constructor
  · rintro ⟨_,_,p,k,_⟩
    exact t.mp ⟨p,k⟩
  · intro o
    obtain ⟨p,k⟩ := t.mpr o
    have a := bodyUniversal W U J D hi hk A B ma mb h
    exact ⟨a.1,a.2,p,k,(testsIff _ _ _).mpr ⟨p,rfl⟩⟩

end
#print axioms traceProduct
#print axioms coord
#print axioms coordIff
#print axioms coordChain
#print axioms coordSelf
#print axioms coordTwist
#print axioms restricted
#print axioms Matches
#print axioms Overlap
#print axioms relativeIff
#print axioms coordinateTest
#print axioms baseChange
#print axioms twistGlued
#print axioms comparisonDescent
#print axioms comparisonUnique
#print axioms sameRestrictions
#print axioms referenceMatches
#print axioms hiddenComparison
#print axioms effectiveComparison
#print axioms overlapChange
#print axioms atPresentation
#print axioms presentedDescent
#print axioms universalDescent
end KUOS.Architecture.DependentOriginationEtaV96
