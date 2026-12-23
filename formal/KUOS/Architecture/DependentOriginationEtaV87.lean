import KUOS.Architecture.DependentOriginationEtaV86
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Joint reconstruction from the full admissible family. Empty covers can hide nonunits.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV87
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

variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))

theorem emptyEquivalence {A B : Type u} [Category.{u} A] [Category.{u} B]
    (F : A ⥤ B) (ha : IsEmpty A) (hb : IsEmpty B) : F.IsEquivalence where
  faithful := ⟨fun {X _ _ _} _ => (ha.false X).elim⟩
  full := ⟨fun {X _} _ => (ha.false X).elim⟩
  essSurj := ⟨fun Y => (hb.false Y).elim⟩

theorem observedIff {x y : C} (f : x ⟶ y) :
    observed (rawAdmissible W J) f ↔ localizedMarks W f ∨
      (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y) := by
  constructor
  · intro h
    by_cases hy : (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y)
    · exact Or.inr hy
    have dy := (detectorIff W J y).mpr hy
    let G := ((detector W y).map f.toLoc).toFunctor
    haveI : G.IsEquivalence := h _ dy
    have hx : (⊥ : Sieve (W.Q.obj x)) ∉ J (W.Q.obj x) := by
      intro k
      exact ((evaluatedEmpty W J x).mpr k _ dy).false (G.objPreimage (detected W y).some)
    exact Or.inl ((endpointTest W f).mpr ⟨h _ ((detectorIff W J x).mpr hx),h _ dy⟩)
  · rintro (hf|hy) R r
    · exact factorSound W f hf R (rawFactor W J R r)
    · have hx : (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) := by
        simpa only [Sieve.pullback_bot] using J.pullback_stable (W.Q.map f) hy
      exact emptyEquivalence _ ((evaluatedEmpty W J x).mpr hx R r)
        ((evaluatedEmpty W J y).mpr hy R r)

def SilentInverted : Prop :=
  ∀ ⦃x y : C⦄ (f : x ⟶ y), (⊥ : Sieve (W.Q.obj y)) ∈ J (W.Q.obj y) → localizedMarks W f

theorem saturationRecovery :
    observed (rawAdmissible W J) = localizedMarks W ↔ SilentInverted W J := by
  constructor
  · intro h x y f hy
    have e := (observedIff W J f).mpr (Or.inr hy)
    rwa [h] at e
  · intro k
    apply le_antisymm
    · intro x y f hf
      exact ((observedIff W J f).mp hf).elim id (k f)
    · intro x y f hf
      exact (observedIff W J f).mpr (Or.inl hf)

theorem presentationRecovery :
    observed (rawAdmissible W J) = W ↔ localizedMarks W = W ∧ SilentInverted W J := by
  constructor
  · intro h
    have e : localizedMarks W = W := by
      refine le_antisymm ?_ (marksIncluded W)
      intro x y f hf
      have t := (observedIff W J f).mpr (Or.inl hf)
      rwa [h] at t
    exact ⟨e,(saturationRecovery W J).mp (h.trans e.symm)⟩
  · exact fun ⟨e,k⟩ => ((saturationRecovery W J).mpr k).trans e

theorem profileReconstruction (x : C) :
    (⊥ : Sieve (W.Q.obj x)) ∈ reconstruct W (rawAdmissible W J) (W.Q.obj x) ↔
    (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) := by
  rw [reconstructedEmpty]
  constructor
  · exact fun h => (evaluatedEmpty W J x).mp (h x (𝟙 _))
  · intro h y f
    apply (evaluatedEmpty W J y).mpr
    simpa only [Sieve.pullback_bot] using J.pullback_stable f h

theorem siteRecoveryIff :
    reconstruct W (rawAdmissible W J) = J ↔
    ∀ z : LocalizedContext W, ∀ S ∈ J z, S = ⊤ ∨ (⊥ : Sieve z) ∈ J z := by
  have p (z : LocalizedContext W) :
      silentAt W (rawAdmissible W J) z ↔ (⊥ : Sieve z) ∈ J z := by
    obtain ⟨x,hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
    have e : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
    subst z
    exact (reconstructedEmpty W _ _).symm.trans (profileReconstruction W J x)
  constructor
  · intro h z S hs
    have k : S ∈ reconstruct W (rawAdmissible W J) z := by rwa [h]
    exact Or.imp_right (p z).mp (show S = ⊤ ∨ silentAt W (rawAdmissible W J) z from k)
  · intro h
    apply le_antisymm
    · intro z S hs
      rcases (show S = ⊤ ∨ silentAt W (rawAdmissible W J) z from hs) with rfl|a
      · exact J.top_mem z
      · exact J.superset_covering bot_le ((p z).mp a)
    · intro z S hs
      exact Or.imp_right (p z).mpr (h z S hs)

variable (P : RawHigherContextualSystem.{u,u,u,u} (Context := C) → Prop)

def inferredSite := reconstruct (observed P) P

def rebuilt := rawAdmissible (observed P) (inferredSite P)

theorem familyFixed :
    rawAdmissible W (reconstruct W (rawAdmissible W J)) = rawAdmissible W J :=
  funext fun Z => propext ((admissibleIffProfile W W _ J rfl).mpr (profileReconstruction W J) Z)

theorem jointRecovery (V : MorphismProperty C) (e : V = localizedMarks W) :
    (∀ x : C, (⊥ : Sieve (V.Q.obj x)) ∈ reconstruct V (rawAdmissible W J) (V.Q.obj x) ↔
      (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x)) ∧
    rawAdmissible V (reconstruct V (rawAdmissible W J)) = rawAdmissible W J ∧
    (∀ Z, Supports V Z ↔ Supports W Z) := by
  have s : localizedMarks V = localizedMarks W := by rw [e,saturationFixed]
  have h : V ≤ localizedMarks W := e.le
  let G := changeQ V W h
  let K := alongProfile G J
  have q (x : C) : (⊥ : Sieve (V.Q.obj x)) ∈ K (V.Q.obj x) ↔
      (⊥ : Sieve (W.Q.obj x)) ∈ J (W.Q.obj x) := by
    have a : G.obj (V.Q.obj x) = W.Q.obj x :=
      congrArg (fun F => F.obj x) (changeQFac V W h)
    exact (alongEmpty G J _).trans (by rw [a])
  have fam : rawAdmissible V K = rawAdmissible W J :=
    funext fun Z => propext ((admissibleIffProfile V W K J s).mpr q Z)
  refine ⟨?_,?_,(transferIff V W).mpr s⟩
  · intro x
    rw [← fam]
    exact (profileReconstruction V K x).trans (q x)
  · rw [← fam,familyFixed]

theorem jointIff :
    (observed (rawAdmissible W J) = localizedMarks W ∧
      rebuilt (rawAdmissible W J) = rawAdmissible W J ∧
      ∀ Z, rawAdmissible W J Z →
        ∃ D : PointwiseWAdjointEquivalenceData (W := observed (rawAdmissible W J)) Z,
          ∃! H : Comparisons (observed (rawAdmissible W J)) Z D,
            LocalLaws (observed (rawAdmissible W J)) Z D H) ↔ SilentInverted W J := by
  refine ⟨fun t => (saturationRecovery W J).mp t.1, fun k => ?_⟩
  have e := (saturationRecovery W J).mpr k
  obtain ⟨_,b,t⟩ := jointRecovery W J _ e
  exact ⟨e,b,fun Z z => (t Z).mpr (((compatibleIff W Z J).mpr z).1)⟩

theorem groupoidRecovery (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f) :
    reconstruct W (rawAdmissible W J) = J ∧
    observed (rawAdmissible W J) = localizedMarks W ∧
    rebuilt (rawAdmissible W J) = rawAdmissible W J := by
  have k : SilentInverted W J := fun _ _ f _ => hi (W.Q.map f)
  have e := (saturationRecovery W J).mpr k
  exact ⟨reconstructAdmissible W J hi,e,(jointRecovery W J _ e).2.1⟩

open Kuu.F112.Physical

theorem physicalJoint (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (E : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) :
    observed (extendsAtlas physicalMarks physicalIso localizedFaceAtlas) = physicalMarks ∧
    (∃! K : GrothendieckTopology (LocalizedContext physicalMarks),
      ∀ Z, extendsAtlas physicalMarks physicalIso localizedFaceAtlas Z ↔ rawAdmissible physicalMarks K Z) ∧
    (extendsAtlas physicalMarks physicalIso localizedFaceAtlas S ↔ Recoverable physicalMarks S E) :=
  ⟨physicalRecoveryMarks,uniqueSite physicalMarks physicalIso localizedFaceAtlas,physicalRecoveryH S E⟩

end
#print axioms emptyEquivalence
#print axioms observedIff
#print axioms SilentInverted
#print axioms saturationRecovery
#print axioms presentationRecovery
#print axioms profileReconstruction
#print axioms siteRecoveryIff
#print axioms inferredSite
#print axioms rebuilt
#print axioms familyFixed
#print axioms jointRecovery
#print axioms jointIff
#print axioms groupoidRecovery
#print axioms physicalJoint
end KUOS.Architecture.DependentOriginationEtaV87
