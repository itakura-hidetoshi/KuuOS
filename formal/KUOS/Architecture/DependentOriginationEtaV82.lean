import KUOS.Architecture.DependentOriginationEtaV81
import KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Reversal-compatible C60 transport and the scope of formal Five comparisons.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV82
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
open KUOS.Architecture.DependentOriginationEtaV80
open KUOS.Architecture.DependentOriginationEtaV81
section C60
open Kuu.F112.Physical
open KUOS.F112ActualHistoricalF36F40BridgeP4.GenuineOriginalC60Geometry
open KUOS.DependentOriginationTruncatedIcosahedralEdgesV3_85
open KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223
open KUOS.DependentOriginationC60KuuActualIncidenceOverlapRefinementV5_260
open KUOS.Architecture.QiC60IncidenceV608Core
open KUOS.Architecture.QiC60SharedEdgeV612
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV620
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV656N
open KUOS.Architecture.QiC60SharedEdgeV657
open KUOS.Architecture.QiC60SharedEdgeV658

open KUOS.Architecture.QiC60SharedEdgeV655H

variable (X : Edge → C) (S : ∀ i j : Edge, (i ⟶ j) → (X i ≅ X j))

def Reversible : Prop :=
  ∀ (i j : Edge) (e : SharedSite i j), S j i (selectedV656NSwap e) = (S i j e).symm

theorem reversePath (h : Reversible X S) {i j : Edge} (p : Quiver.Path i j) :
    pathIso X S (selectedV656NReverse p) = (pathIso X S p).symm := by
  induction p with
  | nil => rfl
  | @cons j k p e ih =>
    change pathIso X S ((Quiver.Path.cons .nil (selectedV656NSwap e)).comp
      (selectedV656NReverse p)) = (pathIso X S p ≪≫ S j k e).symm
    rw [pathAppend, ih]
    change (Iso.refl (X k) ≪≫ S k j (selectedV656NSwap e)) ≪≫ (pathIso X S p).symm = _
    rw [h j k e]
    apply Iso.ext
    simp

theorem reverseCancel (h : Reversible X S) {i j : Edge} (p : Quiver.Path i j) :
    pathIso X S (p.comp (selectedV656NReverse p)) = Iso.refl (X i) := by
  rw [pathAppend, reversePath X S h]
  exact Iso.ext (Iso.hom_inv_id _)

theorem basedConjugation (h : Reversible X S) {i j : Edge}
    (p : Quiver.Path i j) (l : Quiver.Path j j) :
    pathIso X S (p.comp (l.comp (selectedV656NReverse p))) =
      pathIso X S p ≪≫ pathIso X S l ≪≫ (pathIso X S p).symm :=
  inverseReturn X S p _ l (reversePath X S h p)

theorem basedDetection (h : Reversible X S) {i j : Edge}
    (p : Quiver.Path i j) (l : Quiver.Path j j) :
    pathIso X S (p.comp (l.comp (selectedV656NReverse p))) = Iso.refl (X i) ↔
      pathIso X S l = Iso.refl (X j) := by
  have k := detourIff X S p (selectedV656NReverse p) l
  rw [reverseCancel X S h p] at k
  exact k

attribute [local instance] bitCategory

def northVertexOverlap : SharedSite (.around ⟨.north, .s0⟩) (.around ⟨.north, .s1⟩) where
  distinct := northPentagonOverlap.distinct
  common := .vertex (incidentDart .north .s1)
  first := Or.inl (Or.inr rfl)
  second := Or.inl (Or.inl rfl)

/-- Both directions use the very same site label. -/
def siteBit (i j : Edge) (e : SharedSite i j) : (() : Unit) ≅ () :=
  match e.common with
  | .face _ => bitFlip
  | _ => Iso.refl ()

theorem bitReversible : Reversible (fun _ : Edge => ()) siteBit := by
  intro i j e
  rcases e with ⟨hne,s,hi,hj⟩
  cases s <;> apply Iso.ext <;> rfl

def northCircuit : Quiver.Path (selectedV656NAnchor .north) (selectedV656NAnchor .north) :=
  Quiver.Path.cons (Quiver.Path.cons .nil northPentagonOverlap) (selectedV656NSwap northVertexOverlap)

theorem circuitValue : pathIso (fun _ : Edge => ()) siteBit northCircuit = bitFlip := by
  apply Iso.ext
  rfl

theorem reversibleObstruction (r : Edge) :
    BadLoop (fun _ : Edge => ()) siteBit r ∧
    BadGenerator (fun _ : Edge => ()) siteBit r ∧ NoFrame (fun _ : Edge => ()) siteBit := by
  let p := selectedV656NBetween r (selectedV656NAnchor .north)
  have h : BadLoop (fun _ : Edge => ()) siteBit r :=
    ⟨p.comp (northCircuit.comp (selectedV656NReverse p)), fun k =>
      bitFlipNe (circuitValue.symm.trans ((basedDetection _ _ bitReversible p northCircuit).mp k))⟩
  exact ⟨h, (finiteObstruction _ _ r).2.1.mpr h, loopBlocks _ _ r h⟩

variable {a b : Fin 9} (w : Edge → SelectedV613Three a b)
  (T : SelectedV656NStepData w) (x : Edge) (i j : Bool)

def Filled {e f : Edge} (p q : Quiver.Path e f) : Prop :=
  Nonempty (NativeV621Five
    (selectedV621RealizeFour x i j (selectedV656NPathFour w T p))
    (selectedV621RealizeFour x i j (selectedV656NPathFour w T q)))

/-- A hypothesis on the chosen interpretation, never an identification of paths. -/
def RespectsFive : Prop :=
  ∀ (e f : Edge) (p q : Quiver.Path e f), Filled w T x i j p q → pathIso X S p = pathIso X S q

theorem detectsMissing (h : RespectsFive X S w T x i j) {e f : Edge}
    (p q : Quiver.Path e f) (k : pathIso X S p ≠ pathIso X S q) :
    ¬ Filled w T x i j p q := fun z => k (h e f p q z)

theorem obstructionTransfer (h : RespectsFive X S w T x i j) (r : Edge)
    (k : BadGenerator X S r) : ¬ SelectedV658FiniteCheck w T r x i j := by
  obtain ⟨e,f,p,q,hpq⟩ := (generatorConflict X S r).mp k
  intro z
  exact detectsMissing X S w T x i j h p q hpq
    ((selectedV658Finite_iff w T r x i j).mp z e f p q)

theorem exactTransfer (h : RespectsFive X S w T x i j)
    (lift : ∀ (e f : Edge) (p q : Quiver.Path e f),
      pathIso X S p = pathIso X S q → Filled w T x i j p q) (r : Edge) :
    BadGenerator X S r ↔ ¬ SelectedV658FiniteCheck w T r x i j := by
  refine ⟨obstructionTransfer X S w T x i j h r, fun k => ?_⟩
  apply (generatorConflict X S r).mpr
  apply (conflictIff X S).mpr
  intro u
  exact k ((selectedV658Finite_iff w T r x i j).mpr fun e f p q => lift e f p q (u e f p q))

theorem circuitMissing (h : RespectsFive (fun _ : Edge => ()) siteBit w T x i j) :
    ¬ Filled w T x i j northCircuit .nil :=
  detectsMissing _ _ w T x i j h northCircuit .nil (fun k => bitFlipNe (circuitValue.symm.trans k))

theorem cycleSeparation (n : Edge → Nat) (r : Edge) :
    Reversible (fun _ : Edge => ()) siteBit ∧
    BadGenerator (fun _ : Edge => ()) siteBit r ∧
    SelectedV658FiniteCheck (fun e => selectedV655HLoop (n e)) (selectedV657CycleSteps n) r x i j ∧
    Filled (fun e => selectedV655HLoop (n e)) (selectedV657CycleSteps n) x i j northCircuit .nil ∧
    ¬ RespectsFive (fun _ : Edge => ()) siteBit
      (fun e => selectedV655HLoop (n e)) (selectedV657CycleSteps n) x i j := by
  have z : SelectedV658PathIndependent (fun e => selectedV655HLoop (n e))
      (selectedV657CycleSteps n) x i j :=
    fun _ _ p q => ⟨selectedV657CyclePathIndependent n x i j p q⟩
  exact ⟨bitReversible, (reversibleObstruction r).2.1,
    (selectedV658Finite_iff _ _ r x i j).mpr z, z _ _ northCircuit .nil,
    fun h => circuitMissing _ _ x i j h (z _ _ northCircuit .nil)⟩

end C60



variable (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

theorem transportedBC (L : LocalizedContext W ⥤ LocalizedContext U)
    {I : Type w} [Quiver.{v} I] (X : I → LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j)) (r : I) (q : Quiver.Path r r)
    (e : (X r) ≅ changeParameter W V U L) (h : pathIso X S q ≠ Iso.refl (X r))
    (t : I) (p : Quiver.Path t r) (s : Quiver.Path r t) :
    BadLoop X S t ∧
    BadLoop X S r ∧ NoFrame X S ∧
    (∃! p : (X r) ≅ changeParameter W V U L, residual p e = pathIso X S q) ∧
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L := by
  have k := basedBC W V U hi hj hk L X S r q e h
  exact ⟨transferLoop X S p s k.1, k⟩

end
#print axioms Reversible
#print axioms reversePath
#print axioms reverseCancel
#print axioms basedConjugation
#print axioms basedDetection
#print axioms northVertexOverlap
#print axioms siteBit
#print axioms bitReversible
#print axioms northCircuit
#print axioms circuitValue
#print axioms reversibleObstruction
#print axioms Filled
#print axioms RespectsFive
#print axioms detectsMissing
#print axioms obstructionTransfer
#print axioms exactTransfer
#print axioms circuitMissing
#print axioms cycleSeparation
#print axioms transportedBC
end KUOS.Architecture.DependentOriginationEtaV82
