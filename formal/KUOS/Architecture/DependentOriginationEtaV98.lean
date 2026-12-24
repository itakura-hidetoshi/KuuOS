import KUOS.Architecture.DependentOriginationEtaV97
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Reselection of local eta comparisons with an arbitrary fixed subfamily.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV98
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

open KUOS.Architecture.DependentOriginationEtaV97
variable {I : Type w} (V : I → MorphismProperty C)
  (K : ∀ i, GrothendieckTopology (LocalizedContext (V i)))
  (hj : ∀ i, ∀ {x y : LocalizedContext (V i)} (f : x ⟶ y), IsIso f)
  (S : I → MorphismProperty C)
  (N : ∀ i, GrothendieckTopology (LocalizedContext (S i)))
  (hs : ∀ i, ∀ {x y : LocalizedContext (S i)} (f : x ⟶ y), IsIso f)
  (loc : ∀ i, SameBoundary (V i) (S i) (K i) (N i))
  (q : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)))

variable (r : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)))

def difference (i : I) :=
  moveCentre (V i) (hj i) W hi (coord (V i) (K i) (hj i) (r i) (q i))

theorem valueChange (i : I) (x : C) :
    valueAt W hi V K hj S N hs loc r i x =
      difference W hi V K hj S N hs loc q r i x ≫ valueAt W hi V K hj S N hs loc q i x := by
  let G := (shift (V i) W (hj i) hi).functor
  let b := refs V K hj S N hs loc i
  have a := congrArg G.map (coordChain (V i) (K i) (hj i) (r i) (q i) b x)
  rw [G.map_comp] at a
  exact a

theorem differenceComp (s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i))) (i : I) (x : C) :
    difference W hi V K hj S N hs loc q s i x =
      difference W hi V K hj S N hs loc r s i x ≫ difference W hi V K hj S N hs loc q r i x := by
  let G := (shift (V i) W (hj i) hi).functor
  have a := congrArg G.map (coordChain (V i) (K i) (hj i) (s i) (r i) (q i) x)
  rw [G.map_comp] at a
  exact a

theorem jumpAct (i j : I) (x : C) :
    jump W hi V K hj S N hs loc q i j x ≫ valueAt W hi V K hj S N hs loc q j x =
      valueAt W hi V K hj S N hs loc q i x := by
  letI := hi (valueAt W hi V K hj S N hs loc q j x)
  unfold jump
  simp

theorem jumpChange (i j : I) (x : C) :
    jump W hi V K hj S N hs loc r i j x ≫ difference W hi V K hj S N hs loc q r j x =
      difference W hi V K hj S N hs loc q r i x ≫ jump W hi V K hj S N hs loc q i j x := by
  let a := valueAt W hi V K hj S N hs loc q j x
  letI := hi a
  apply (cancel_mono a).mp
  unfold a
  rw [Category.assoc, ← valueChange, jumpAct, Category.assoc, jumpAct, valueChange W hi V K hj S N hs loc q r]

def Trivializes : Prop := ∀ i j x, Visible (V i) (K i) x → Visible (V j) (K j) x →
  difference W hi V K hj S N hs loc q r i x ≫ jump W hi V K hj S N hs loc q i j x =
    difference W hi V K hj S N hs loc q r j x

theorem trivializesIff :
    Trivializes W hi V K hj S N hs loc q r ↔ ¬ Mismatch W hi V K hj S N hs loc r := by
  constructor
  · rintro h ⟨i,j,x,v,u,n⟩
    let a := difference W hi V K hj S N hs loc q r j x
    letI := hi a
    apply n
    apply (cancel_mono a).mp
    rw [Category.id_comp]
    exact (jumpChange W hi V K hj S N hs loc q r i j x).trans (h i j x v u)
  · intro h i j x v u
    have e : jump W hi V K hj S N hs loc r i j x = 𝟙 _ :=
      Classical.byContradiction fun n => h ⟨i,j,x,v,u,n⟩
    rw [← jumpChange W hi V K hj S N hs loc q r i j x, e, Category.id_comp]

theorem canonicalCorrection :
    Trivializes W hi V K hj S N hs loc q (refs V K hj S N hs loc) :=
  (trivializesIff W hi V K hj S N hs loc q _).mpr fun h =>
    (mismatchIff W hi V K hj S N hs loc _).mp h (defaultOverlap W hi V K hj S N hs loc)

theorem valueIso (i : I) (h : Nonempty ((q i).hom ≅ (r i).hom)) (x : C) :
    valueAt W hi V K hj S N hs loc q i x = valueAt W hi V K hj S N hs loc r i x := by
  have e := (coordIff (V i) (K i) (hj i) (q i) (r i) (refs V K hj S N hs loc i)).mp h
  exact congrArg (fun a => moveCentre (V i) (hj i) W hi a x) e

def FixedConflict (P : I → Prop) : Prop :=
  ∃ i j x, P i ∧ P j ∧ Visible (V i) (K i) x ∧ Visible (V j) (K j) x ∧
    jump W hi V K hj S N hs loc q i j x ≠ 𝟙 _

theorem fixedNecessary (P : I → Prop)
    (same : ∀ i, P i → Nonempty ((q i).hom ≅ (r i).hom))
    (ok : ¬ Mismatch W hi V K hj S N hs loc r) :
    ¬ FixedConflict W hi V K hj S N hs loc q P := by
  rintro ⟨i,j,x,a,b,v,u,n⟩
  apply n
  apply (jumpIff W hi V K hj S N hs loc q i j x).mpr
  rw [valueIso W hi V K hj S N hs loc q r i (same i a) x,
    valueIso W hi V K hj S N hs loc q r j (same j b) x]
  apply (jumpIff W hi V K hj S N hs loc r i j x).mp
  exact Classical.byContradiction fun t => ok ⟨i,j,x,v,u,t⟩

def fromGlobal (a : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi)) (i : I) :=
  KUOS.Architecture.DependentOriginationEtaV93.chain
    (restrictSym W J hi (V i) (K i) (hj i) a.hom) (refs V K hj S N hs loc i)

theorem fromGlobalValue (a : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi))
    (i : I) (x : C) (v : Visible (V i) (K i) x) :
    traceAt W J hi a.hom x =
      valueAt W hi V K hj S N hs loc (fromGlobal W J hi V K hj S N hs loc a) i x := by
  let t := restrictSym W J hi (V i) (K i) (hj i) a.hom
  let b := refs V K hj S N hs loc i
  exact (restrictTest W J hi (V i) (K i) (hj i) a.hom (defect
    (fromGlobal W J hi V K hj S N hs loc a i) b).hom).mp ⟨(recoverTwist t b).symm⟩ x v

variable (left : ∀ i x, Visible (V i) (K i) x → Visible W J x)

include left in
theorem extendFixed (P : I → Prop) (h : ¬ FixedConflict W hi V K hj S N hs loc q P) :
    ∃ a : Bicategory.Equivalence (chartEta W J hi) (chartEta W J hi),
      ∀ i, P i → ∀ x, Visible (V i) (K i) x →
        traceAt W J hi a.hom x = valueAt W hi V K hj S N hs loc q i x := by
  let F := fun i : Subtype P => V i.val
  let T := fun i : Subtype P => K i.val
  let H : ∀ i : Subtype P, ∀ {x y : LocalizedContext (F i)} (f : x ⟶ y), IsIso f :=
    fun i => hj i.val
  let d := fun i : Subtype P => (defect (q i.val) (refs V K hj S N hs loc i.val)).hom
  have k : KUOS.Architecture.DependentOriginationEtaV95.Compatible W hi F T H d := by
    intro i j x v u
    apply (jumpIff W hi V K hj S N hs loc q i.val j.val x).mp
    exact Classical.byContradiction fun n => h ⟨i.val,j.val,x,i.property,j.property,v,u,n⟩
  obtain ⟨a,g⟩ := (descentIff W J hi F T H (fun i => left i.val) d).mpr k
  exact ⟨a,fun i p => (glueValues W J hi F T H d a.hom).mp g ⟨i,p⟩⟩

include left in
theorem correctionIff (P : I → Prop) :
    (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      (∀ i, P i → s i = q i) ∧ Trivializes W hi V K hj S N hs loc q s) ↔
    ¬ FixedConflict W hi V K hj S N hs loc q P := by
  classical
  constructor
  · rintro ⟨s,f,k⟩
    refine fixedNecessary W hi V K hj S N hs loc q s P ?_
      ((trivializesIff W hi V K hj S N hs loc q s).mp k)
    intro i p
    rw [f i p]
    exact ⟨Iso.refl _⟩
  · intro h
    obtain ⟨a,t⟩ := extendFixed W J hi V K hj S N hs loc q left P h
    let s := fun i => if P i then q i else fromGlobal W J hi V K hj S N hs loc a i
    have e (i : I) (x : C) (v : Visible (V i) (K i) x) :
        traceAt W J hi a.hom x = valueAt W hi V K hj S N hs loc s i x := by
      change _ = moveCentre (V i) (hj i) W hi
        (coord (V i) (K i) (hj i) (s i) (refs V K hj S N hs loc i)) x
      unfold s
      by_cases p : P i
      · simp only [if_pos p]
        exact t i p x v
      · simp only [if_neg p]
        exact fromGlobalValue W J hi V K hj S N hs loc a i x v
    refine ⟨s,fun i p => if_pos p,(trivializesIff W hi V K hj S N hs loc q s).mpr ?_⟩
    rintro ⟨i,j,x,v,u,n⟩
    exact n ((jumpIff W hi V K hj S N hs loc s i j x).mpr ((e i x v).symm.trans (e j x u)))

universe l
variable (U : MorphismProperty C) (D : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,l} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext U))
  (ma : matchesAtlas J A) (mb : matchesAtlas D B)
  (right : ∀ i x, Visible (S i) (N i) x → Visible U D x)


include left right in
theorem correctedDescent :
    Solution W J hi V K hj S N hs loc r U D hk A B ma mb ↔
      ¬ BoundaryFault W J V K U D ∧ Trivializes W hi V K hj S N hs loc q r := by
  rw [descentCriterion W J hi V K hj S N hs loc r U D hk A B ma mb left right,
    trivializesIff]

include left right in
theorem partialReselection (P : I → Prop) :
    (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      (∀ i, P i → s i = q i) ∧ Solution W J hi V K hj S N hs loc s U D hk A B ma mb) ↔
      ¬ BoundaryFault W J V K U D ∧ ¬ FixedConflict W hi V K hj S N hs loc q P := by
  constructor
  · rintro ⟨s,f,h⟩
    obtain ⟨n,t⟩ := (correctedDescent W J hi V K hj S N hs loc q s left U D hk A B ma mb right).mp h
    exact ⟨n,(correctionIff W J hi V K hj S N hs loc q left P).mp ⟨s,f,t⟩⟩
  · rintro ⟨n,h⟩
    obtain ⟨s,f,t⟩ := (correctionIff W J hi V K hj S N hs loc q left P).mpr h
    exact ⟨s,f,(correctedDescent W J hi V K hj S N hs loc q s left U D hk A B ma mb right).mpr ⟨n,t⟩⟩

include left right in
theorem isoReselection (P : I → Prop) :
    (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      (∀ i, P i → Nonempty ((q i).hom ≅ (s i).hom)) ∧
        Solution W J hi V K hj S N hs loc s U D hk A B ma mb) ↔
      ¬ BoundaryFault W J V K U D ∧ ¬ FixedConflict W hi V K hj S N hs loc q P := by
  constructor
  · rintro ⟨s,f,h⟩
    obtain ⟨n,t⟩ := (descentCriterion W J hi V K hj S N hs loc s U D hk A B ma mb left right).mp h
    exact ⟨n,fixedNecessary W hi V K hj S N hs loc q s P f t⟩
  · intro h
    obtain ⟨s,f,t⟩ := (partialReselection W J hi V K hj S N hs loc q left U D hk A B ma mb right P).mpr h
    refine ⟨s,?_,t⟩
    intro i p
    rw [f i p]
    exact ⟨Iso.refl _⟩

include left right in
theorem freeReselection :
    (∃ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      Solution W J hi V K hj S N hs loc s U D hk A B ma mb) ↔
      ¬ BoundaryFault W J V K U D := by
  constructor
  · rintro ⟨s,h⟩
    exact ((descentCriterion W J hi V K hj S N hs loc s U D hk A B ma mb left right).mp h).1
  · intro n
    let d := refs V K hj S N hs loc
    exact ⟨d,(correctedDescent W J hi V K hj S N hs loc d d left U D hk A B ma mb right).mpr
      ⟨n,canonicalCorrection W hi V K hj S N hs loc d⟩⟩

include left right in
theorem persistentObstruction :
    (∀ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      ¬ Solution W J hi V K hj S N hs loc s U D hk A B ma mb) ↔
      BoundaryFault W J V K U D := by
  classical
  rw [← not_exists, freeReselection W J hi V K hj S N hs loc left U D hk A B ma mb right,
    not_not]

include left right in
theorem persistentWitness
    (k : ∀ s : ∀ i, Bicategory.Equivalence (chartEta (V i) (K i) (hj i))
    (destination (V i) (K i) (hj i) (S i) (N i) (hs i) (loc i)),
      ¬ Solution W J hi V K hj S N hs loc s U D hk A B ma mb) :
    ∃ x, ¬ Seen V K x ∧
      ((rawAdmissible W J (detector W x) ∧ ¬ rawAdmissible U D (detector W x)) ∨
       (rawAdmissible U D (detector U x) ∧ ¬ rawAdmissible W J (detector U x))) :=
  boundaryWitness W J V K U D
    ((persistentObstruction W J hi V K hj S N hs loc left U D hk A B ma mb right).mp k)

end
#print axioms difference
#print axioms valueChange
#print axioms differenceComp
#print axioms jumpAct
#print axioms jumpChange
#print axioms Trivializes
#print axioms trivializesIff
#print axioms canonicalCorrection
#print axioms valueIso
#print axioms FixedConflict
#print axioms fixedNecessary
#print axioms fromGlobal
#print axioms fromGlobalValue
#print axioms extendFixed
#print axioms correctionIff
#print axioms correctedDescent
#print axioms partialReselection
#print axioms isoReselection
#print axioms freeReselection
#print axioms persistentObstruction
#print axioms persistentWitness
end KUOS.Architecture.DependentOriginationEtaV98
