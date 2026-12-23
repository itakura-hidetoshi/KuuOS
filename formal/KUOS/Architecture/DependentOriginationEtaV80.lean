import KUOS.Architecture.DependentOriginationEtaV79
import KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Obstructions to descent of iso-valued transport. No paths or cells are identified.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV80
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

open KUOS.Architecture.DependentOriginationEtaV79
section Paths
variable {I : Type w} [Quiver.{v} I] (X : I → C)
  (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j))

def BadLoop (r : I) : Prop :=
  ∃ p : Quiver.Path r r, pathIso X S p ≠ Iso.refl (X r)

def Conflict : Prop :=
  ∃ (i j : I) (p q : Quiver.Path i j), pathIso X S p ≠ pathIso X S q

def NoFrame : Prop := ∀ (N : C) (a : ∀ i, X i ≅ N), ¬ Glues X S a

theorem badLoopIff (r : I) : BadLoop X S r ↔ ¬ LoopTrivial X S r :=
  by unfold BadLoop LoopTrivial; simp only [not_forall]

theorem conflictIff : Conflict X S ↔ ¬ PathAgreement X S := by
  unfold Conflict PathAgreement
  simp only [not_forall]

theorem conflictBlocks (h : Conflict X S) : NoFrame X S := by
  obtain ⟨i,j,p,q,hpq⟩ := h
  exact fun _ a ha => hpq ((recoverComparison X S a ha p).trans
    (recoverComparison X S a ha q).symm)

theorem loopBlocks (r : I) (h : BadLoop X S r) : NoFrame X S := by
  obtain ⟨p,hp⟩ := h
  exact conflictBlocks X S ⟨r,r,p,.nil,hp⟩

theorem loopConflict (via : ∀ i j : I, Quiver.Path i j) (r : I) :
    BadLoop X S r ↔ Conflict X S :=
  (badLoopIff X S r).trans ((not_congr (loopIffAgreement X S via r)).trans
    (conflictIff X S).symm)

theorem obstructionIff (via : ∀ i j : I, Quiver.Path i j) (r : I) :
    BadLoop X S r ↔ NoFrame X S := by
  refine ⟨loopBlocks X S r, fun hn => (badLoopIff X S r).mpr ?_⟩
  intro h
  obtain ⟨a,ha,_⟩ := (normalizedDescentIff X S via r).mpr h
  exact hn _ a ha.1

theorem residualConjugation {A B P Q : C} (u : A ≅ P) (v : Q ≅ B) (p q : P ≅ Q) :
    residual (u ≪≫ p ≪≫ v) (u ≪≫ q ≪≫ v) = u ≪≫ residual p q ≪≫ u.symm := by
  rw [residualPasting u u (p ≪≫ v) (q ≪≫ v), (residualIff u u).mpr rfl]
  apply Iso.ext
  simp [KUOS.Architecture.DependentOriginationEtaV78.residual]

theorem localComparison {N : C} (a : ∀ i, X i ≅ N)
    {i j k : I} (p : Quiver.Path i j) (q : Quiver.Path j k)
    (hp : pathIso X S p ≪≫ a j = a i) (hq : pathIso X S q ≪≫ a k = a j) :
    pathIso X S (p.comp q) ≪≫ a k = a i := by
  rw [pathAppend]
  calc
    _ = pathIso X S p ≪≫ (pathIso X S q ≪≫ a k) := Iso.ext (Category.assoc _ _ _)
    _ = _ := by rw [hq, hp]

/-- A local chart indexed by J only requires comparisons on J. -/
theorem localChange {J : Type t} (f : J → I) (r : J) {M N : C}
    (a : ∀ i, X (f i) ≅ M) (b : ∀ i, X (f i) ≅ N)
    (p : ∀ i j, Quiver.Path (f i) (f j))
    (ha : ∀ i j, pathIso X S (p i j) = through (a i) (a j))
    (hb : ∀ i j, pathIso X S (p i j) = through (b i) (b j)) :
    ∃! u : M ≅ N, ∀ i, a i ≪≫ u = b i :=
  (commonTransitionIff (F := fun i => X (f i)) a b r).mp
    fun i j => (ha i j).symm.trans (hb i j)

end Paths

section C60
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV658

variable (X : Edge → C) (S : ∀ i j : Edge, (i ⟶ j) → (X i ≅ X j))

def BadGenerator (r : Edge) : Prop :=
  ∃ g : SelectedV658Generator, residual
    (S g.1 g.2.1 g.2.2 ≪≫ pathIso X S (selectedV656NBetween g.2.1 r))
    (pathIso X S (selectedV656NBetween g.1 r)) ≠ Iso.refl (X g.1)

theorem badGeneratorIff (r : Edge) : BadGenerator X S r ↔ ¬ PhysicalTest X S r :=
  by unfold BadGenerator PhysicalTest; simp only [not_forall]

theorem finiteObstruction (r : Edge) :
    Fintype.card SelectedV658Generator = 1200 ∧
    (BadGenerator X S r ↔ BadLoop X S r) ∧
    (BadGenerator X S r ↔ NoFrame X S) := by
  have h := (badGeneratorIff X S r).trans
    ((not_congr (physicalLoop X S r)).trans (badLoopIff X S r).symm)
  exact ⟨(physicalDescent X S r).1, h, h.trans (obstructionIff X S selectedV656NBetween r)⟩

theorem generatorConflict (r : Edge) : BadGenerator X S r ↔ Conflict X S :=
  (finiteObstruction X S r).2.1.trans (loopConflict X S selectedV656NBetween r)

theorem jointFailure {a b : Fin 9} (w : Edge → SelectedV613Three a b)
    (T : SelectedV656NStepData w) (r x : Edge) (i j : Bool) :
    (BadGenerator X S r ∨ ¬ SelectedV658FiniteCheck w T r x i j) ↔
    (Conflict X S ∨ ¬ SelectedV658PathIndependent w T x i j) := by
  rw [badGeneratorIff, conflictIff]
  have h := jointCriterion X S w T r x i j
  constructor
  · intro e
    by_cases k : PathAgreement X S
    · exact Or.inr fun l => e.elim (fun u => u (h.mpr ⟨k,l⟩).1) (fun u => u (h.mpr ⟨k,l⟩).2)
    · exact Or.inl k
  · intro e
    by_cases k : PhysicalTest X S r
    · exact Or.inr fun l => e.elim (fun u => u (h.mp ⟨k,l⟩).1) (fun u => u (h.mp ⟨k,l⟩).2)
    · exact Or.inl k

end C60

variable (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

theorem obstructedBC (L : LocalizedContext W ⥤ LocalizedContext U)
    {I : Type w} [Quiver.{v} I] (X : I → LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j)) (r : I) (q : Quiver.Path r r)
    (e : (X r) ≅ changeParameter W V U L) (h : pathIso X S q ≠ Iso.refl (X r)) :
    NoFrame X S ∧
    (∃! p : (X r) ≅ changeParameter W V U L, residual p e = pathIso X S q) ∧
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L := by
  exact ⟨loopBlocks X S r ⟨q,h⟩,
    KUOS.Architecture.DependentOriginationEtaV79.localizedProjectionBC W V U hi hj hk L X S r q e⟩

end
#print axioms BadLoop
#print axioms Conflict
#print axioms NoFrame
#print axioms badLoopIff
#print axioms conflictIff
#print axioms conflictBlocks
#print axioms loopBlocks
#print axioms loopConflict
#print axioms obstructionIff
#print axioms residualConjugation
#print axioms localComparison
#print axioms localChange
#print axioms BadGenerator
#print axioms badGeneratorIff
#print axioms finiteObstruction
#print axioms generatorConflict
#print axioms jointFailure
#print axioms obstructedBC
end KUOS.Architecture.DependentOriginationEtaV80
