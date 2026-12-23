import KUOS.Architecture.DependentOriginationEtaV80
import KUOS.Architecture.QiC60FiniteWitnessedHolonomyV6_58
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Relative holonomy on directed paths and a witnessed C60 example.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV81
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
section Paths
variable {I : Type w} [Quiver.{v} I] (X : I → C)
  (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j))

/-- Compare a detour with the same round trip without the inserted loop. -/
theorem detourResidual {r t : I} (p : Quiver.Path r t) (q : Quiver.Path t r)
    (l : Quiver.Path t t) :
    residual (pathIso X S (p.comp (l.comp q))) (pathIso X S (p.comp q)) =
      pathIso X S p ≪≫ pathIso X S l ≪≫ (pathIso X S p).symm := by
  rw [pathAppend, pathAppend, pathAppend]
  have h := residualConjugation (pathIso X S p) (pathIso X S q)
    (pathIso X S l) (Iso.refl (X t))
  have leftId : Iso.refl (X t) ≪≫ pathIso X S q = pathIso X S q :=
    Iso.ext (Category.id_comp _)
  have rightId : residual (pathIso X S l) (Iso.refl (X t)) = pathIso X S l :=
    Iso.ext (Category.comp_id _)
  rw [leftId, rightId] at h
  exact h

theorem detourIff {r t : I} (p : Quiver.Path r t) (q : Quiver.Path t r)
    (l : Quiver.Path t t) :
    pathIso X S (p.comp (l.comp q)) = pathIso X S (p.comp q) ↔
      pathIso X S l = Iso.refl (X t) := by
  rw [← residualIff, detourResidual]
  constructor
  · intro h
    apply Iso.ext
    have k := congrArg (fun d : X r ≅ X r => (pathIso X S p).symm ≪≫ d ≪≫ pathIso X S p) h
    simpa using congrArg Iso.hom k
  · intro h
    rw [h]
    apply Iso.ext
    simp

theorem inverseReturn {r t : I} (p : Quiver.Path r t) (q : Quiver.Path t r)
    (l : Quiver.Path t t) (h : pathIso X S q = (pathIso X S p).symm) :
    pathIso X S (p.comp (l.comp q)) =
      pathIso X S p ≪≫ pathIso X S l ≪≫ (pathIso X S p).symm := by
  rw [pathAppend, pathAppend, h]

theorem transferLoop {r t : I} (p : Quiver.Path r t) (q : Quiver.Path t r)
    (h : BadLoop X S t) : BadLoop X S r := by
  obtain ⟨l,hl⟩ := h
  by_cases k : pathIso X S (p.comp q) = Iso.refl (X r)
  · exact ⟨p.comp (l.comp q), fun e => hl ((detourIff X S p q l).mp (e.trans k.symm))⟩
  · exact ⟨p.comp q,k⟩

end Paths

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

@[reducible]
def bitCategory : Category.{0} Unit where
  Hom _ _ := Bool → Bool
  id _ := fun x => x
  comp f g := fun x => g (f x)
  id_comp := by intros; rfl
  comp_id := by intros; rfl
  assoc := by intros; rfl

attribute [local instance] bitCategory

def bitFlip : (() : Unit) ≅ () where
  hom := fun x : Bool => !x
  inv := fun x : Bool => !x
  hom_inv_id := by funext x; cases x <;> rfl
  inv_hom_id := by funext x; cases x <;> rfl

theorem bitFlipNe : bitFlip ≠ Iso.refl () := by
  intro h
  have k := congrArg (fun f : Bool → Bool => f false) (congrArg Iso.hom h)
  exact Bool.noConfusion (show true = false from k)

def excursion (g : SelectedV658Generator) : Quiver.Path g.1 g.1 :=
  Quiver.Path.cons (Quiver.Path.cons .nil g.2.2)
    ⟨Ne.symm g.2.2.distinct, g.2.2.common, g.2.2.second, g.2.2.first⟩

variable {A : C} (d : A ≅ A)

def twist (r : Edge) (i _j : Edge) (_e : i ⟶ _j) : A ≅ A := by
  classical
  exact if i = r then d else Iso.refl A

theorem excursionValue (g : SelectedV658Generator) :
    pathIso (fun _ : Edge => A) (twist d g.1) (excursion g) = d := by
  change (Iso.refl A ≪≫ twist d g.1 g.1 g.2.1 g.2.2) ≪≫
    twist d g.1 g.2.1 g.1 ⟨Ne.symm g.2.2.distinct, g.2.2.common, g.2.2.second, g.2.2.first⟩ = d
  apply Iso.ext
  simp [twist, Ne.symm g.2.2.distinct]

theorem outsideAgreement {J : Type w} [Quiver.{v} J] (r : Edge) (f : J → Edge)
    (step : ∀ i j : J, (i ⟶ j) → (f i ⟶ f j)) (avoid : ∀ i, f i ≠ r) :
    PathAgreement (fun _ : J => A) (fun i j e => twist d r (f i) (f j) (step i j e)) := by
  apply gluesAgreement _ _ (fun _ => Iso.refl A)
  intro i j e
  apply Iso.ext
  simp [twist, avoid i]

theorem twistIff (g : SelectedV658Generator) :
    NoFrame (fun _ : Edge => A) (twist d g.1) ↔ d ≠ Iso.refl A := by
  constructor
  · intro h k
    apply h A (fun _ => Iso.refl A)
    intro i j e
    apply Iso.ext
    simp [twist, k]
  · intro h
    exact loopBlocks _ _ g.1 ⟨excursion g, fun k => h ((excursionValue d g).symm.trans k)⟩

theorem allRoots (g : SelectedV658Generator) (r : Edge) :
    BadGenerator (fun _ : Edge => A) (twist d g.1) r ↔ d ≠ Iso.refl A :=
  (finiteObstruction _ _ r).2.2.trans (twistIff d g)

theorem physicalExample :
    ∃ g : SelectedV658Generator, ∀ r : Edge,
      BadGenerator (fun _ : Edge => ()) (twist bitFlip g.1) r := by
  have h : Nonempty SelectedV658Generator := Fintype.card_pos_iff.mp
    (by rw [selectedV658GeneratorCount]; decide)
  obtain ⟨g⟩ := h
  exact ⟨g, fun r => (allRoots bitFlip g r).mpr bitFlipNe⟩

/-- Hold the formal step data fixed while varying only the iso transport. -/
theorem fixedFive {a b : Fin 9} (w : Edge → SelectedV613Three a b)
    (T : SelectedV656NStepData w) (g : SelectedV658Generator) (r x : Edge) (i j : Bool) :
    (PhysicalTest (fun _ : Edge => A) (twist d g.1) r ∧ SelectedV658FiniteCheck w T r x i j) ↔
      (d = Iso.refl A ∧ SelectedV658PathIndependent w T x i j) := by
  have h := (badGeneratorIff (fun _ : Edge => A) (twist d g.1) r).symm.trans (allRoots d g r)
  refine and_congr ⟨?_, ?_⟩ (selectedV658Finite_iff w T r x i j)
  · intro hp
    by_contra hn
    exact h.mpr hn hp
  · intro hd
    by_contra hn
    exact h.mp hn hd

theorem fiveFailureSplit {a b : Fin 9} (w : Edge → SelectedV613Three a b)
    (T : SelectedV656NStepData w) (g : SelectedV658Generator) (r x : Edge) (i j : Bool) :
    (Conflict (fun _ : Edge => A) (twist d g.1) ∨ ¬ SelectedV658PathIndependent w T x i j) ↔
      (d ≠ Iso.refl A ∨ ¬ SelectedV658FiniteCheck w T r x i j) :=
  (jointFailure _ _ w T r x i j).symm.trans (or_congr (allRoots d g r) Iff.rfl)

end C60


variable (W : MorphismProperty C) (V : MorphismProperty D) (U : MorphismProperty E)
  [W.ContainsIdentities] [V.ContainsIdentities] [U.ContainsIdentities]
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)

theorem basedBC (L : LocalizedContext W ⥤ LocalizedContext U)
    {I : Type w} [Quiver.{v} I] (X : I → LocalizedContext (W.prod V) ⥤ LocalizedContext (U.prod V))
    (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j)) (r : I) (q : Quiver.Path r r)
    (e : (X r) ≅ changeParameter W V U L) (h : pathIso X S q ≠ Iso.refl (X r)) :
    BadLoop X S r ∧ NoFrame X S ∧
    (∃! p : (X r) ≅ changeParameter W V U L, residual p e = pathIso X S q) ∧
    existsBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L ∧
    forallBC (W.prod V) (U.prod V) (productGroupoid W V hi hj) (productGroupoid U V hk hj)
      (X r) W U hi hk (leftProjection W V) (leftProjection U V) L := by
  exact ⟨⟨q,h⟩, obstructedBC W V U hi hj hk L X S r q e h⟩

end
#print axioms detourResidual
#print axioms detourIff
#print axioms inverseReturn
#print axioms transferLoop
#print axioms bitCategory
#print axioms bitFlip
#print axioms bitFlipNe
#print axioms excursion
#print axioms twist
#print axioms excursionValue
#print axioms outsideAgreement
#print axioms twistIff
#print axioms allRoots
#print axioms physicalExample
#print axioms fixedFive
#print axioms fiveFailureSplit
#print axioms basedBC
end KUOS.Architecture.DependentOriginationEtaV81
