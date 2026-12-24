import KUOS.Architecture.DependentOriginationEtaV92
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Classification relative to a chosen comparison, up to invertible modification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV93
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

section Relative
variable {B : Type v} [Bicategory.{u,u} B] {X Y Z : B}

def collapsePair (f : X ⟶ Y) (g : Y ⟶ Z) (h : Z ⟶ Y) {T : B}
    (k : Y ⟶ T) (a : g ≫ h ≅ 𝟙 Y) :
    (f ≫ g) ≫ (h ≫ k) ≅ f ≫ k :=
  (α_ f g (h ≫ k)) ≪≫ whiskerLeftIso f
    ((α_ g h k).symm ≪≫ whiskerRightIso a k ≪≫ (λ_ k))

def chain (p : Bicategory.Equivalence X Y) (q : Bicategory.Equivalence Y Z) :
    Bicategory.Equivalence X Z :=
  Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := p.hom ≫ q.hom) (g := q.inv ≫ p.inv)
    (p.unit ≪≫ (collapsePair p.hom q.hom q.inv p.inv q.unit.symm).symm)
    (collapsePair q.inv p.inv p.hom q.hom p.counit ≪≫ q.counit)

def reverseChoice (q : Bicategory.Equivalence X Y) : Bicategory.Equivalence Y X :=
  Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := q.inv) (g := q.hom) q.counit.symm q.unit.symm

def defect (p q : Bicategory.Equivalence X Y) : Bicategory.Equivalence X X :=
  chain p (reverseChoice q)

def restore (p q : Bicategory.Equivalence X Y) :
    (chain (defect p q) q).hom ≅ p.hom :=
  (α_ p.hom q.inv q.hom) ≪≫ whiskerLeftIso p.hom q.counit ≪≫ (ρ_ p.hom)

def recoverTwist (a : Bicategory.Equivalence X X) (q : Bicategory.Equivalence X Y) :
    (defect (chain a q) q).hom ≅ a.hom :=
  (α_ a.hom q.hom q.inv) ≪≫ whiskerLeftIso a.hom q.unit.symm ≪≫ (ρ_ a.hom)

theorem completeInvariant (p r q : Bicategory.Equivalence X Y) :
    Nonempty (p.hom ≅ r.hom) ↔ Nonempty ((defect p q).hom ≅ (defect r q).hom) := by
  constructor
  · rintro ⟨a⟩
    exact ⟨whiskerRightIso a q.inv⟩
  · rintro ⟨a⟩
    exact ⟨(restore p q).symm ≪≫ whiskerRightIso a q.hom ≪≫ restore r q⟩

theorem twistUnique (a : Bicategory.Equivalence X X) (p q : Bicategory.Equivalence X Y) :
    Nonempty ((chain a q).hom ≅ p.hom) ↔ Nonempty (a.hom ≅ (defect p q).hom) := by
  rw [completeInvariant (chain a q) p q]
  exact ⟨fun ⟨i⟩ => ⟨(recoverTwist a q).symm ≪≫ i⟩,
    fun ⟨i⟩ => ⟨recoverTwist a q ≪≫ i⟩⟩

theorem zeroIff (p q : Bicategory.Equivalence X Y) :
    Nonempty ((defect p q).hom ≅ 𝟙 X) ↔ Nonempty (p.hom ≅ q.hom) := by
  constructor
  · rintro ⟨a⟩
    exact ⟨(restore p q).symm ≪≫ whiskerRightIso a q.hom ≪≫ (λ_ q.hom)⟩
  · rintro ⟨a⟩
    exact ⟨whiskerRightIso a q.inv ≪≫ q.unit.symm⟩

theorem independentIff (q : Bicategory.Equivalence X Y) :
    (∀ p : Bicategory.Equivalence X Y, Nonempty (p.hom ≅ q.hom)) ↔
      ∀ a : Bicategory.Equivalence X X, Nonempty (a.hom ≅ 𝟙 X) := by
  constructor
  · intro h a
    obtain ⟨i⟩ := (zeroIff (chain a q) q).mpr (h _)
    exact ⟨(recoverTwist a q).symm ≪≫ i⟩
  · exact fun h p => (zeroIff p q).mp (h _)

def defectPaste (p q r : Bicategory.Equivalence X Y) :
    (defect p q).hom ≫ (defect q r).hom ≅ (defect p r).hom :=
  collapsePair p.hom q.inv q.hom r.inv q.counit

def defectInverse (p q : Bicategory.Equivalence X Y) :
    (defect p q).hom ≫ (defect q p).hom ≅ 𝟙 X :=
  defectPaste p q p ≪≫ p.unit.symm

theorem reverseIff (p q : Bicategory.Equivalence X Y) :
    Nonempty (p.inv ≅ q.inv) ↔ Nonempty (p.hom ≅ q.hom) := by
  constructor
  · rintro ⟨i⟩
    apply (zeroIff p q).mp
    exact ⟨whiskerLeftIso p.hom i.symm ≪≫ p.unit.symm⟩
  · rintro ⟨i⟩
    have a : Nonempty ((reverseChoice p).hom ≅ (reverseChoice q).hom) :=
      (zeroIff (reverseChoice p) (reverseChoice q)).mp
        ⟨whiskerLeftIso p.inv i.symm ≪≫ p.counit⟩
    exact a
end Relative

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (b : SameBoundary W V J K)



local notation "Idx" => LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ
variable (k : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
  F.IsStack (liveAtlas K).generatedTopology →
    ((indexMap W V hj).comp F).IsStack (liveAtlas J).generatedTopology)




def sameValues {I : Type} {Y : Type u} {A : Cat.{u,u}} (F G : A ⟶ Cat.of (I → Discrete Y)) : Prop :=
  ∀ a i, F.toFunctor.obj a i = G.toFunctor.obj a i

theorem readValues {I : Type} {Y : Type u} {A : Cat.{u,u}}
    {F G : A ⟶ Cat.of (I → Discrete Y)} (m : F ⟶ G) : sameValues F G := by
  intro a i
  have aux {x y : Discrete Y} (f : x ⟶ y) : x = y := by
    cases x
    cases y
    exact congrArg Discrete.mk (Discrete.eq_of_hom f)
  exact aux (m.toNatTrans.app a i)

def agrees (p q : (chartEta W J hi) ⟶ ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))) : Prop :=
  ∀ (x : C) (z : Idx),
    sameValues ((p.app ⟨x⟩).hom.app z) ((q.app ⟨x⟩).hom.app z)

def compareGenerators (p q : (chartEta W J hi) ⟶ ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)))
    (h : agrees W V J K hi hj k p q) (x : C) :
    (p.app ⟨x⟩).hom ≅ (q.app ⟨x⟩).hom :=
  Pseudofunctor.StrongTrans.isoMk (fun z => fibreIso (h x z)) (by intros; apply fibreThin)

def compareEta (p q : (chartEta W J hi) ⟶ ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)))
    (h : agrees W V J K hi hj k p q) : p ≅ q := by
  refine Pseudofunctor.StrongTrans.isoMk (fun x => ?_) ?_
  · let a := compareGenerators W V J K hi hj k p q h x.as
    exact { hom := ⟨a.hom⟩
            inv := ⟨a.inv⟩
            hom_inv_id := by apply InducedBicategory.hom₂_ext; exact a.hom_inv_id
            inv_hom_id := by apply InducedBicategory.hom₂_ext; exact a.inv_hom_id }
  · intros
    apply InducedBicategory.hom₂_ext
    apply modThin W V K hj

theorem valuesIff (p q : (chartEta W J hi) ⟶ ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))) :
    Nonempty (p ≅ q) ↔ agrees W V J K hi hj k p q := by
  constructor
  · rintro ⟨a⟩ x z
    exact readValues (((a.hom.as.app ⟨x⟩).hom.as.app z))
  · exact fun h => ⟨compareEta W V J K hi hj k p q h⟩

theorem uniqueWitness (p q : (chartEta W J hi) ⟶ ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)))
    (h : agrees W V J K hi hj k p q) (a : p ≅ q) :
    a = compareEta W V J K hi hj k p q h :=
  etaCoherence W V J K hi hj k a _

theorem explicitHom :
    (explicitEquiv W V J K hi hj b k).hom = explicitEta W V J K hi hj b k := by
  unfold explicitEquiv
  exact assembleHom _ _

theorem generatorTest (p : Bicategory.Equivalence (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))) :
    Nonempty ((defect p (explicitEquiv W V J K hi hj b k)).hom ≅ 𝟙 _) ↔
       ∀ (x : C) (z : Idx), sameValues ((p.hom.app ⟨x⟩).hom.app z)
         ((generatorMap W V J K hi hj b x).app z) := by
  rw [zeroIff, explicitHom, valuesIff W V J K hi hj k]
  rfl

theorem detectDifference (p q : Bicategory.Equivalence (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))) :
    ¬ Nonempty ((defect p q).hom ≅ 𝟙 _) ↔
      ∃ (x : C) (z : Idx), ¬ sameValues ((p.hom.app ⟨x⟩).hom.app z)
        ((q.hom.app ⟨x⟩).hom.app z) := by
  rw [zeroIff, valuesIff W V J K hi hj k]
  simp only [agrees, not_forall]

theorem fourDefects (p q r s : Bicategory.Equivalence (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))) :
    whiskerRightIso (defectPaste p q r) (defect r s).hom ≪≫ defectPaste p r s =
      (α_ (defect p q).hom (defect q r).hom (defect r s).hom) ≪≫
        whiskerLeftIso (defect p q).hom (defectPaste q r s) ≪≫ defectPaste p q s := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  apply InducedBicategory.hom₂_ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro z
  apply fibreThin

section Presentation
variable (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
  (D : GrothendieckTopology (LocalizedContext V)ᵒᵖ)
  (e : T = (liveAtlas J).generatedTopology) (d : D = (liveAtlas K).generatedTopology)
  (m : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
      F.IsStack D → ((indexMap W V hj).comp F).IsStack T)

def transported : Bicategory.Equivalence (presentedEta W J hi T e)
      ((presentedEta V K hj D d).comp (restrictedPull
        (fun F => F.IsStack T) (fun F => F.IsStack D) (indexMap W V hj) m)) := by
  subst T
  subst D
  exact explicitEquiv W V J K hi hj b m

def observation (p : Bicategory.Equivalence (presentedEta W J hi T e)
      ((presentedEta V K hj D d).comp (restrictedPull
        (fun F => F.IsStack T) (fun F => F.IsStack D) (indexMap W V hj) m))) : Prop := by
  subst T
  subst D
  exact agrees W V J K hi hj m p.hom (explicitEta W V J K hi hj b m)

theorem transportedTest (p : Bicategory.Equivalence (presentedEta W J hi T e)
      ((presentedEta V K hj D d).comp (restrictedPull
        (fun F => F.IsStack T) (fun F => F.IsStack D) (indexMap W V hj) m))) :
    Nonempty ((defect p (transported W V J K hi hj b T D e d m)).hom ≅ 𝟙 _) ↔
      observation W V J K hi hj b T D e d m p := by
  subst T
  subst D
  exact generatorTest W V J K hi hj b m p

theorem transportedUnique (p q : Bicategory.Equivalence (presentedEta W J hi T e)
      ((presentedEta V K hj D d).comp (restrictedPull
        (fun F => F.IsStack T) (fun F => F.IsStack D) (indexMap W V hj) m))) (i j : p.hom ≅ q.hom) : i = j := by
  subst T
  subst D
  exact etaCoherence W V J K hi hj m i j
end Presentation

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)
  (h : UniversalComparison W V J K hi hj A B ma mb)

def profile : SameBoundary W V J K :=
  (KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W V J K hi hj A B ma mb).mp h

def atlasExplicit : Bicategory.Equivalence (atlasEta W J hi A ma)
    ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h)) :=
  transported W V J K hi hj (profile W V J K hi hj A B ma mb h) _ _
    ((matchesGenerated J hi A).mp ma) ((matchesGenerated K hj B).mp mb)
      (indexStack W V J K hi hj A B ma mb h)

def oldResidual := defect (reverseChoice (etaShift W V J K hi hj A B ma mb h)) (atlasExplicit W V J K hi hj A B ma mb h)

def oldAgrees := observation W V J K hi hj (profile W V J K hi hj A B ma mb h) _ _
    ((matchesGenerated J hi A).mp ma) ((matchesGenerated K hj B).mp mb)
      (indexStack W V J K hi hj A B ma mb h) (reverseChoice (etaShift W V J K hi hj A B ma mb h))

theorem oldTest : Nonempty ((oldResidual W V J K hi hj A B ma mb h).hom ≅ 𝟙 _) ↔
    oldAgrees W V J K hi hj A B ma mb h :=
  transportedTest W V J K hi hj (profile W V J K hi hj A B ma mb h) _ _
    ((matchesGenerated J hi A).mp ma) ((matchesGenerated K hj B).mp mb)
      (indexStack W V J K hi hj A B ma mb h) (reverseChoice (etaShift W V J K hi hj A B ma mb h))

theorem choiceIff :
    Nonempty ((etaShift W V J K hi hj A B ma mb h).hom ≅ (atlasExplicit W V J K hi hj A B ma mb h).inv) ↔ oldAgrees W V J K hi hj A B ma mb h := by
  exact (reverseIff (reverseChoice (etaShift W V J K hi hj A B ma mb h)) (atlasExplicit W V J K hi hj A B ma mb h)).trans
    ((zeroIff (reverseChoice (etaShift W V J K hi hj A B ma mb h)) (atlasExplicit W V J K hi hj A B ma mb h)).symm.trans (oldTest W V J K hi hj A B ma mb h))

theorem choiceUnique (i j : (etaShift W V J K hi hj A B ma mb h).inv ≅ (atlasExplicit W V J K hi hj A B ma mb h).hom) : i = j :=
  transportedUnique W V J K hi hj _ _ ((matchesGenerated J hi A).mp ma) ((matchesGenerated K hj B).mp mb)
      (indexStack W V J K hi hj A B ma mb h) (reverseChoice (etaShift W V J K hi hj A B ma mb h)) (atlasExplicit W V J K hi hj A B ma mb h) i j

theorem atlasIndependence :
    (∀ p : Bicategory.Equivalence (atlasEta W J hi A ma)
      ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h)),
        Nonempty (p.hom ≅ (atlasExplicit W V J K hi hj A B ma mb h).hom)) ↔
      ∀ r : Bicategory.Equivalence (atlasEta W J hi A ma) (atlasEta W J hi A ma),
        Nonempty (r.hom ≅ 𝟙 _) :=
  independentIff (atlasExplicit W V J K hi hj A B ma mb h)

end
#print axioms collapsePair
#print axioms chain
#print axioms reverseChoice
#print axioms defect
#print axioms restore
#print axioms recoverTwist
#print axioms completeInvariant
#print axioms twistUnique
#print axioms zeroIff
#print axioms independentIff
#print axioms defectPaste
#print axioms defectInverse
#print axioms reverseIff
#print axioms sameValues
#print axioms readValues
#print axioms agrees
#print axioms compareGenerators
#print axioms compareEta
#print axioms valuesIff
#print axioms uniqueWitness
#print axioms explicitHom
#print axioms generatorTest
#print axioms detectDifference
#print axioms fourDefects
#print axioms transported
#print axioms observation
#print axioms transportedTest
#print axioms transportedUnique
#print axioms profile
#print axioms atlasExplicit
#print axioms oldResidual
#print axioms oldAgrees
#print axioms oldTest
#print axioms choiceIff
#print axioms choiceUnique
#print axioms atlasIndependence
end KUOS.Architecture.DependentOriginationEtaV93
