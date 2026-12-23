import KUOS.Architecture.DependentOriginationEtaV78
import KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Loop holonomy and descent of comparison isomorphisms on directed paths.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV79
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
variable {C D E : Type u} [Category.{u} C] [Category.{u} D] [Category.{u} E]

section Paths
variable {I : Type w} [Quiver.{v} I] (X : I → C)
  (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j))

def pathIso {i j : I} (p : Quiver.Path i j) : X i ≅ X j := by
  induction p with
  | nil => exact Iso.refl _
  | cons p e ih => exact ih ≪≫ S _ _ e

theorem pathAppend {i j k : I} (p : Quiver.Path i j) (q : Quiver.Path j k) :
    pathIso X S (p.comp q) = pathIso X S p ≪≫ pathIso X S q := by
  induction q with
  | nil =>
    apply Iso.ext
    change (pathIso X S p).hom = (pathIso X S p).hom ≫ 𝟙 _
    exact (Category.comp_id _).symm
  | cons q e ih =>
    rw [Quiver.Path.comp_cons]
    change pathIso X S (p.comp q) ≪≫ S _ _ e =
      pathIso X S p ≪≫ (pathIso X S q ≪≫ S _ _ e)
    rw [ih]
    apply Iso.ext
    exact Category.assoc _ _ _

def Glues {N : C} (a : ∀ i, X i ≅ N) : Prop :=
  ∀ i j (e : i ⟶ j), S i j e ≪≫ a j = a i

def LoopTrivial (r : I) : Prop :=
  ∀ p : Quiver.Path r r, pathIso X S p = Iso.refl (X r)

def PathAgreement : Prop :=
  ∀ i j (p q : Quiver.Path i j), pathIso X S p = pathIso X S q

theorem propagate {N : C} (a : ∀ i, X i ≅ N) (h : Glues X S a)
    {i j : I} (p : Quiver.Path i j) : pathIso X S p ≪≫ a j = a i := by
  induction p with
  | nil =>
    apply Iso.ext
    exact Category.id_comp _
  | @cons j k p e ih =>
    change (pathIso X S p ≪≫ S j k e) ≪≫ a k = _
    calc
      _ = pathIso X S p ≪≫ (S j k e ≪≫ a k) := Iso.ext (Category.assoc _ _ _)
      _ = _ := by rw [h j k e, ih]

theorem recoverComparison {N : C} (a : ∀ i, X i ≅ N) (h : Glues X S a)
    {i j : I} (p : Quiver.Path i j) : pathIso X S p = through (a i) (a j) := by
  have k := congrArg (fun b : X i ≅ N => b ≪≫ (a j).symm) (propagate X S a h p)
  apply Iso.ext
  simpa [through, Category.assoc] using congrArg Iso.hom k

theorem gluesAgreement {N : C} (a : ∀ i, X i ≅ N) (h : Glues X S a) :
    PathAgreement X S :=
  fun _ _ p q => (recoverComparison X S a h p).trans (recoverComparison X S a h q).symm

theorem agreementLoop (r : I) (h : PathAgreement X S) : LoopTrivial X S r :=
  fun p => h r r p .nil

variable (via : ∀ i j : I, Quiver.Path i j)
include via

theorem loopIffAgreement (r : I) : LoopTrivial X S r ↔ PathAgreement X S := by
  refine ⟨?_, agreementLoop X S r⟩
  intro h i j p q
  have k := (h ((via r i).comp (p.comp (via j r)))).trans
    (h ((via r i).comp (q.comp (via j r)))).symm
  simp only [pathAppend] at k
  apply Iso.ext
  apply (cancel_mono (pathIso X S (via j r)).hom).mp
  apply (cancel_epi (pathIso X S (via r i)).hom).mp
  exact congrArg Iso.hom k

theorem generatorIff (r : I) :
    (∀ i j (e : i ⟶ j), residual (S i j e ≪≫ pathIso X S (via j r))
      (pathIso X S (via i r)) = Iso.refl (X i)) ↔ LoopTrivial X S r := by
  simp only [residualIff]
  constructor
  · intro h
    exact agreementLoop X S r (gluesAgreement X S (fun i => pathIso X S (via i r)) h)
  · intro h i j e
    have k := (loopIffAgreement X S via r).mp h i r
      ((Quiver.Path.cons .nil e).comp (via j r)) (via i r)
    rw [pathAppend] at k
    change (Iso.refl (X i) ≪≫ S i j e) ≪≫ pathIso X S (via j r) = _ at k
    apply Iso.ext
    simpa using congrArg Iso.hom k

theorem normalizedDescentIff (r : I) :
    (∃! a : ∀ i, X i ≅ X r, Glues X S a ∧ a r = Iso.refl (X r)) ↔ LoopTrivial X S r := by
  constructor
  · rintro ⟨a, ⟨h, _⟩, _⟩
    exact agreementLoop X S r (gluesAgreement X S a h)
  · intro h
    refine ⟨fun i => pathIso X S (via i r), ⟨?_, h (via r r)⟩, ?_⟩
    · intro i j e
      exact (residualIff _ _).mp ((generatorIff X S via r).mpr h i j e)
    · rintro a ⟨ha, hr⟩
      funext i
      have k := propagate X S a ha (via i r)
      rw [hr] at k
      apply Iso.ext
      simpa using congrArg Iso.hom k.symm

theorem globalChange {M N : C} (r : I) (a : ∀ i, X i ≅ M) (b : ∀ i, X i ≅ N)
    (ha : Glues X S a) (hb : Glues X S b) : ∃! t : M ≅ N, ∀ i, a i ≪≫ t = b i :=
  (commonTransitionIff (F := X) a b r).mp fun i j =>
    (recoverComparison X S a ha (via i j)).symm.trans (recoverComparison X S b hb (via i j))

end Paths

section C60
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV658

variable (X : Edge → C) (S : ∀ i j : Edge, (i ⟶ j) → (X i ≅ X j))

def PhysicalTest (r : Edge) : Prop :=
  ∀ g : SelectedV658Generator, residual
    (S g.1 g.2.1 g.2.2 ≪≫ pathIso X S (selectedV656NBetween g.2.1 r))
    (pathIso X S (selectedV656NBetween g.1 r)) = Iso.refl (X g.1)

theorem physicalLoop (r : Edge) : PhysicalTest X S r ↔ LoopTrivial X S r := by
  rw [← generatorIff X S selectedV656NBetween r]
  exact ⟨fun h i j e => h ⟨i,j,e⟩, fun h g => h g.1 g.2.1 g.2.2⟩

theorem physicalDescent (r : Edge) :
    Fintype.card SelectedV658Generator = 1200 ∧
    (PhysicalTest X S r ↔ ∃! a : ∀ i, X i ≅ X r, Glues X S a ∧ a r = Iso.refl (X r)) :=
  ⟨selectedV658GeneratorCount, (physicalLoop X S r).trans
    (normalizedDescentIff X S selectedV656NBetween r).symm⟩

theorem physicalRoot (r t : Edge) : PhysicalTest X S r ↔ PhysicalTest X S t :=
  ((physicalLoop X S r).trans (loopIffAgreement X S selectedV656NBetween r)).trans
    ((physicalLoop X S t).trans (loopIffAgreement X S selectedV656NBetween t)).symm

/-- Formal five-cell existence remains a separate conjunct. -/
theorem jointCriterion {a b : Fin 9} (w : Edge → SelectedV613Three a b)
    (T : SelectedV656NStepData w) (r x : Edge) (i j : Bool) :
    (PhysicalTest X S r ∧ SelectedV658FiniteCheck w T r x i j) ↔
    (PathAgreement X S ∧ SelectedV658PathIndependent w T x i j) :=
  and_congr ((physicalLoop X S r).trans (loopIffAgreement X S selectedV656NBetween r))
    (selectedV658Finite_iff w T r x i j)

end C60

variable (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

theorem localizedProjectionBC (L : LocalizedContext W ⥤ LocalizedContext U)
    {I : Type w} [Quiver.{v} I] (X : I → LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j)) (r : I) (q : Quiver.Path r r)
    (e : (X r) ≅ changeParameter W V U L) :
    (∃! p : (X r) ≅ changeParameter W V U L, residual p e = pathIso X S q) ∧
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L := by
  exact KUOS.Architecture.DependentOriginationEtaV78.localizedProjectionBC
    W V U hi hj hk L (X r) e (pathIso X S q)

end
#print axioms pathIso
#print axioms pathAppend
#print axioms Glues
#print axioms LoopTrivial
#print axioms PathAgreement
#print axioms propagate
#print axioms recoverComparison
#print axioms gluesAgreement
#print axioms agreementLoop
#print axioms loopIffAgreement
#print axioms generatorIff
#print axioms normalizedDescentIff
#print axioms globalChange
#print axioms PhysicalTest
#print axioms physicalLoop
#print axioms physicalDescent
#print axioms physicalRoot
#print axioms jointCriterion
#print axioms localizedProjectionBC
end KUOS.Architecture.DependentOriginationEtaV79
