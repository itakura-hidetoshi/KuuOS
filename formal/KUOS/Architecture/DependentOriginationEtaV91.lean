import KUOS.Architecture.DependentOriginationEtaV90
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Change of markings on reflected Yoneda generators, including empty covers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV91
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

section Fibres
variable {I J : Type} {X Y : Type u}

theorem fibreThin {A : Cat.{u,u}} {F G : A ⟶ Cat.of (I → Discrete X)}
    (a b : F ⟶ G) : a = b := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext z i
  exact @Subsingleton.elim _ (Discrete.instSubsingletonDiscreteHom (α := X)
    (F.toFunctor.obj z i) (G.toFunctor.obj z i)) _ _

def fibreIso {A : Cat.{u,u}} {F G : A ⟶ Cat.of (I → Discrete X)}
    (h : ∀ z i, F.toFunctor.obj z i = G.toFunctor.obj z i) : F ≅ G :=
  Cat.Hom.isoMk (NatIso.ofComponents (fun z => eqToIso (funext (h z))) (by
    intro x y f
    funext i
    exact @Subsingleton.elim _ (Discrete.instSubsingletonDiscreteHom (α := X)
      (F.toFunctor.obj x i) (G.toFunctor.obj y i)) _ _))

def sendFamily (r : I ≃ J) (e : X ≃ Y) : Cat.of (I → Discrete X) ⟶ Cat.of (J → Discrete Y) :=
  familyMap r.symm (Discrete.functor (fun x : X => Discrete.mk (e x))).toCatHom

theorem sendEquivalence (r : I ≃ J) (e : X ≃ Y) :
    (sendFamily r e).toFunctor.IsEquivalence := by
  let F := sendFamily r e
  let G := sendFamily r.symm e.symm
  have a : 𝟙 _ ≅ F ≫ G := by
    apply fibreIso
    intro z i
    change z i = Discrete.mk (e.symm (e (z (r.symm (r i))).as))
    rw [r.symm_apply_apply,e.symm_apply_apply]
  have b : G ≫ F ≅ 𝟙 _ := by
    apply fibreIso
    intro z i
    change Discrete.mk (e (e.symm (z (r (r.symm i))).as)) = z i
    rw [r.apply_symm_apply,e.apply_symm_apply]
  exact (CategoryTheory.Equivalence.mk F.toFunctor G.toFunctor
    (Cat.Hom.toNatIso a) (Cat.Hom.toNatIso b)).isEquivalence_functor
end Fibres

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (b : SameBoundary W V J K)

def shift := changeEquiv W V (groupoidSame W V hi hj)

include b in
theorem boundaryAt (z : LocalizedContext W) :
    (⊥ : Sieve z) ∈ J z ↔
    (⊥ : Sieve ((shift W V hi hj).functor.obj z)) ∈ K ((shift W V hi hj).functor.obj z) := by
  obtain ⟨x,hx⟩ := higherPresentationUnitFunctor_obj_surjective (W := W) (op (op z))
  have e : W.Q.obj x = z := congrArg (fun t => t.unop.unop) hx
  subst z
  exact b x

def liveChange (z : LocalizedContext W) :
    Live J ⟨op z⟩ ≃ Live K ⟨op ((shift W V hi hj).functor.obj z)⟩ where
  toFun i := ⟨mt (boundaryAt W V J K hi hj b z).mpr i.down⟩
  invFun i := ⟨mt (boundaryAt W V J K hi hj b z).mp i.down⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem shiftGenerator {x y : C} (f : x ⟶ y) :
    (shift W V hi hj).functor.map (W.Q.map f) = V.Q.map f := by
  have a (F G : C ⥤ LocalizedContext V) (e : F = G) : HEq (F.map f) (G.map f) := by
    subst G
    rfl
  exact eq_of_heq (a _ _ (changeQFac W V (fun _ _ g _ => hj (V.Q.map g))))

local notation "Dom" => LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ

def sourceRep (x : C) := ((chartEta W J hi).obj ⟨x⟩).val
def targetRep (x : C) := (indexMap W V hj).comp (((chartEta V K hj).obj ⟨x⟩).val)

def arrowChange (x y : (LocalizedContext W)ᵒᵖ) :
    (x ⟶ y) ≃ ((shift W V hi hj).op.functor.obj x ⟶ (shift W V hi hj).op.functor.obj y) := by
  let F := (shift W V hi hj).op.functor
  exact { toFun := fun f => F.map f
          invFun := fun g => F.preimage g
          left_inv := fun f => F.map_injective (F.map_preimage (F.map f))
          right_inv := fun g => F.map_preimage g }

def generatorMap (x : C) : sourceRep W J hi x ⟶ targetRep W V K hj x where
  app z := sendFamily (liveChange W V J K hi hj b z.as.unop.unop)
    (arrowChange W V hi hj (op (W.Q.obj x)) (op z.as.unop.unop))
  naturality {z w} f := by
    apply fibreIso
    intro a i
    let G := (shift W V hi hj).functor
    let g := f.as.unop.unop
    letI := hi g
    letI := hj (G.map g)
    let k := (a ((liveChange W V J K hi hj b z.as.unop.unop).symm
      (back K ((undoDoubleOpposite ⋙ reverseFunctor hj).map
        (G.op.op.map f.as)).toLoc i))).as.unop
    change Discrete.mk (G.map (inv g ≫ k)).op =
      Discrete.mk (inv (G.map g) ≫ G.map k).op
    rw [G.map_comp,G.map_inv]
  naturality_naturality _ := by apply fibreThin
  naturality_id _ := by apply fibreThin
  naturality_comp _ _ := by apply fibreThin

theorem generatorEquiv (x : C) (z : Dom) :
    ((generatorMap W V J K hi hj b x).app z).toFunctor.IsEquivalence :=
  sendEquivalence (liveChange W V J K hi hj b z.as.unop.unop)
    (arrowChange W V hi hj (op (W.Q.obj x)) (op z.as.unop.unop))

theorem modThin {x : C} {P : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u}}
    {p q : P ⟶ targetRep W V K hj x} (m n : p ⟶ q) : m = n := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro z
  apply fibreThin

def generatorSquare {x y : C} (f : x ⟶ y) :
    ((chartEta W J hi).map f.toLoc).hom ≫ generatorMap W V J K hi hj b y ≅
    generatorMap W V J K hi hj b x ≫
      (probeRestriction (indexMap W V hj) _ _).obj (((chartEta V K hj).map f.toLoc).hom) := by
  refine Pseudofunctor.StrongTrans.isoMk (fun z => fibreIso ?_) ?_
  · intro a i
    let G := (shift W V hi hj).functor
    let k := (a ((liveChange W V J K hi hj b z.as.unop.unop).symm i)).as.unop
    change Discrete.mk (G.map (k ≫ W.Q.map f)).op =
      Discrete.mk (G.map k ≫ V.Q.map f).op
    rw [G.map_comp]
    have u : G.map (W.Q.map f) = V.Q.map f := shiftGenerator W V hi hj f
    rw [u]
  · intro z w g
    apply fibreThin

variable (T : GrothendieckTopology (LocalizedContext W)ᵒᵖ)
  (D : GrothendieckTopology (LocalizedContext V)ᵒᵖ)
  (e : T = (liveAtlas J).generatedTopology) (d : D = (liveAtlas K).generatedTopology)

include b in
theorem presentedComparison
    (k : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
      F.IsStack D → ((indexMap W V hj).comp F).IsStack T) :
    Nonempty (Bicategory.Equivalence (presentedEta W J hi T e)
      ((presentedEta V K hj D d).comp (restrictedPull
        (fun F => F.IsStack T) (fun F => F.IsStack D) (indexMap W V hj) k))) := by
  subst T
  subst D
  let R := restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
    (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k
  let t : Pseudofunctor.StrongTrans (chartEta W J hi) ((chartEta V K hj).comp R) := {
    app := fun x => InducedBicategory.mkHom (generatorMap W V J K hi hj b x.as)
    naturality := fun {x y} f => {
      hom := ⟨(generatorSquare W V J K hi hj b f.as).hom⟩
      inv := ⟨(generatorSquare W V J K hi hj b f.as).inv⟩
      hom_inv_id := by
        apply InducedBicategory.hom₂_ext
        exact (generatorSquare W V J K hi hj b f.as).hom_inv_id
      inv_hom_id := by
        apply InducedBicategory.hom₂_ext
        exact (generatorSquare W V J K hi hj b f.as).inv_hom_id }
    naturality_naturality := by
      intros
      apply InducedBicategory.hom₂_ext
      apply modThin W V K hj
    naturality_id := by
      intros
      apply InducedBicategory.hom₂_ext
      apply modThin W V K hj
    naturality_comp := by
      intros
      apply InducedBicategory.hom₂_ext
      apply modThin W V K hj }
  refine ⟨assemble t (fun x => ?_)⟩
  let a := promote (generatorMap W V J K hi hj b x.as) (generatorEquiv W V J K hi hj b x.as)
  exact ⟨liftEquivalence (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology)
    (X := (chartEta W J hi).obj x) (Y := ((chartEta V K hj).comp R).obj x) a,rfl⟩

variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B)
  (h : UniversalComparison W V J K hi hj A B ma mb)

def etaShift : Bicategory.Equivalence
    ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h))
    (atlasEta W J hi A ma) := by
  let a := (presentedComparison W V J K hi hj
    ((KUOS.Architecture.DependentOriginationEtaV89.boundaryIff W V J K hi hj A B ma mb).mp h)
    _ _ ((matchesGenerated J hi A).mp ma) ((matchesGenerated K hj B).mp mb)
    (indexStack W V J K hi hj A B ma mb h)).some
  exact Bicategory.Equivalence.mkOfAdjointifyCounit
    (f := a.inv) (g := a.hom) a.counit.symm a.unit.symm

theorem etaTests :
    ComponentTests ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h))
      (atlasEta W J hi A ma) (etaShift W V J K hi hj A B ma mb h).hom :=
  (testsIff _ _ _).mpr ⟨etaShift W V J K hi hj A B ma mb h,rfl⟩

include h in
theorem recoverBody : BodyComparison W V J K hi hj A B ma mb := by
  have k := bodyUniversal W V J K hi hj A B ma mb h
  exact ⟨_,k.1,k.2,⟨etaShift W V J K hi hj A B ma mb h⟩⟩

open Kuu.F112.Physical
theorem physicalEtaShift (U : MorphismProperty Site)
    (hu : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
    (L : RefinementAtlas.{0,0,w} (LocalizedContext U)) (n : ∀ x, Nonempty (L.Index x)) :
    BodyComparison U physicalMarks (readSite hu L.generatedTopology)
      (readSite physicalIso localizedFaceAtlas.generatedTopology) hu physicalIso L localizedFaceAtlas
      (readMatches hu L) (readMatches physicalIso localizedFaceAtlas) :=
  recoverBody _ _ _ _ hu physicalIso L localizedFaceAtlas _ _ ((physicalComparison U hu L).mpr n)

end
#print axioms fibreThin
#print axioms fibreIso
#print axioms sendFamily
#print axioms sendEquivalence
#print axioms shift
#print axioms boundaryAt
#print axioms liveChange
#print axioms shiftGenerator
#print axioms sourceRep
#print axioms targetRep
#print axioms arrowChange
#print axioms generatorMap
#print axioms generatorEquiv
#print axioms modThin
#print axioms generatorSquare
#print axioms presentedComparison
#print axioms etaShift
#print axioms etaTests
#print axioms recoverBody
#print axioms physicalEtaShift
end KUOS.Architecture.DependentOriginationEtaV91
