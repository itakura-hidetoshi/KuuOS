import KUOS.Architecture.DependentOriginationEtaV91
import Mathlib.CategoryTheory.Products.Associator
import Mathlib.CategoryTheory.Products.Unitor
import Mathlib.CategoryTheory.Localization.Prod
import Mathlib.CategoryTheory.Products.Basic
import Mathlib.Order.Atoms
import Mathlib.CategoryTheory.ConnectedComponents
import Mathlib.Order.CompleteBooleanAlgebra
import Mathlib.Order.Hom.CompleteLattice

/-! Coherent changes of reflected generators. Normalization uses the direct target.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV92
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

section Paths
variable {D : Type u} [Category.{u} D] {I : Type w} [Quiver.{v} I]
  (X : I → D) (S : ∀ i j : I, (i ⟶ j) → (X i ≅ X j))

theorem residualLoops (via : ∀ i j : I, Quiver.Path i j) (r : I) :
    (∀ i j (p q : Quiver.Path i j),
      residual (pathIso X S p) (pathIso X S q) = Iso.refl (X i)) ↔ LoopTrivial X S r := by
  rw [loopIffAgreement X S via r]
  exact ⟨fun h i j p q => (residualIff _ _).mp (h i j p q),
    fun h i j p q => (residualIff _ _).mpr (h i j p q)⟩
end Paths

variable {C : Type u} [Category.{u} C] (W V : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (K : GrothendieckTopology (LocalizedContext V))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hj : ∀ {x y : LocalizedContext V} (f : x ⟶ y), IsIso f)
  (b : SameBoundary W V J K)


universe l
variable (U : MorphismProperty C) (L : GrothendieckTopology (LocalizedContext U))
  (hk : ∀ {x y : LocalizedContext U} (f : x ⟶ y), IsIso f)
  (c : SameBoundary V U K L)

theorem changeComp (a : W ≤ localizedMarks V) (d : V ≤ localizedMarks U)
    (e : W ≤ localizedMarks U) :
    changeQ W V a ⋙ changeQ V U d = changeQ W U e := by
  apply Localization.Construction.uniq (W := W)
  change (W.Q ⋙ changeQ W V a) ⋙ changeQ V U d = W.Q ⋙ changeQ W U e
  rw [changeQFac, changeQFac, changeQFac]

theorem changeId (a : W ≤ localizedMarks W) : changeQ W W a = 𝟭 _ := by
  apply Localization.Construction.uniq (W := W)
  exact changeQFac W W a

theorem indexComp :
    (indexMap W V hj).comp (indexMap V U hk) = indexMap W U hk := by
  unfold indexMap
  rw [ordinaryCompEq]
  exact congrArg (fun F : LocalizedContext W ⥤ LocalizedContext U => F.op.op.toPseudofunctor)
    (changeComp W V U (fun _ _ f _ => hj (V.Q.map f)) (fun _ _ f _ => hk (U.Q.map f))
      (fun _ _ f _ => hk (U.Q.map f)))

theorem indexId : indexMap W W hi = Pseudofunctor.id _ := by
  unfold indexMap
  rw [changeId]
  apply KUOS.Architecture.DependentOriginationEtaV5.discretePseudoEq
  rfl

section Bodies
variable (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (B : RefinementAtlas.{u,u,v} (LocalizedContext V))
  (D : RefinementAtlas.{u,u,l} (LocalizedContext U))
  (ma : matchesAtlas J A) (mb : matchesAtlas K B) (md : matchesAtlas L D)
  (h : UniversalComparison W V J K hi hj A B ma mb)
  (k : UniversalComparison V U K L hj hk B D mb md)

include h k in
theorem universalTrans : UniversalComparison W U J L hi hk A D ma md :=
  (universalIff W U J L hi hk A D ma md).mpr
    (((universalIff W V J K hi hj A B ma mb).mp h).trans
      ((universalIff V U K L hj hk B D mb md).mp k))

theorem bodyComp (p : UniversalComparison W U J L hi hk A D ma md) :
    (pullBody V U K L hj hk B D mb md k).comp (pullBody W V J K hi hj A B ma mb h) =
      pullBody W U J L hi hk A D ma md p := by
  have m : ∀ T, StackObjects U D T →
      StackObjects W A (((indexMap W V hj).comp (indexMap V U hk)).comp T) := by
    rw [indexComp]
    exact indexStack W U J L hi hk A D ma md p
  refine (restrictedComp _ _ _ _ (indexStack W V J K hi hj A B ma mb h) _
    (indexStack V U K L hj hk B D mb md k) m).trans ?_
  revert m
  rw [indexComp]
  intro m
  rfl

theorem bodyId (p : UniversalComparison W W J J hi hi A A ma ma) :
    pullBody W W J J hi hi A A ma ma p = Pseudofunctor.id _ :=
  restrictedId _ _ (indexId W hi) (indexStack W W J J hi hi A A ma ma p)

theorem roundTrip :
    (pullBody V W K J hj hi B A mb ma (reverseUniversal W V J K hi hj A B ma mb h)).comp
      (pullBody W V J K hi hj A B ma mb h) = Pseudofunctor.id _ ∧
    ComponentTests ((atlasEta V K hj B mb).comp (pullBody W V J K hi hj A B ma mb h))
      (atlasEta W J hi A ma) (etaShift W V J K hi hj A B ma mb h).hom :=
  ⟨bodyReturn W V J K hi hj A B ma mb h _, etaTests W V J K hi hj A B ma mb h⟩
end Bodies

local notation "Dom" => LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ

theorem mapCompAt {x y : LocalizedContext W} (f : x ⟶ y) :
    (shift V U hj hk).functor.map ((shift W V hi hj).functor.map f) =
      (shift W U hi hk).functor.map f := by
  have a (F G : LocalizedContext W ⥤ LocalizedContext U) (e : F = G) :
      HEq (F.map f) (G.map f) := by subst G; rfl
  exact eq_of_heq (a _ _ (changeComp W V U (fun _ _ g _ => hj (V.Q.map g))
    (fun _ _ g _ => hk (U.Q.map g)) (fun _ _ g _ => hk (U.Q.map g))))

theorem mapIdAt {x y : LocalizedContext W} (f : x ⟶ y) :
    (shift W W hi hi).functor.map f = f := by
  have a (F G : LocalizedContext W ⥤ LocalizedContext W) (e : F = G) :
      HEq (F.map f) (G.map f) := by subst G; rfl
  exact eq_of_heq (a _ _ (changeId W (fun _ _ g _ => hi (W.Q.map g))))

def compCell (d : SameBoundary W U J L) (x : C) (z : Dom) :
    (generatorMap W V J K hi hj b x).app z ≫
      (generatorMap V U K L hj hk c x).app ((indexMap W V hj).obj z) ≅
    (generatorMap W U J L hi hk d x).app z := by
  apply fibreIso
  intro a i
  let f := (a ((liveChange W U J L hi hk d z.as.unop.unop).symm i)).as.unop
  exact congrArg (fun g => Discrete.mk g.op) (mapCompAt W V hi hj U hk f)

def unitCell (d : SameBoundary W W J J) (x : C) (z : Dom) :
    (generatorMap W W J J hi hi d x).app z ≅ 𝟙 ((sourceRep W J hi x).obj z) := by
  apply fibreIso
  intro a i
  exact congrArg (fun g => Discrete.mk g.op) (mapIdAt W hi (a i).as.unop)

def normalize (x : C)
    (p : ∀ z : Dom, (sourceRep W J hi x).obj z ⟶ (targetRep W V K hj x).obj z)
    (e : ∀ z, p z ≅ (generatorMap W V J K hi hj b x).app z) :
    sourceRep W J hi x ⟶ targetRep W V K hj x where
  app := p
  naturality {z w} f :=
    whiskerLeftIso _ (e w) ≪≫ (generatorMap W V J K hi hj b x).naturality f ≪≫
      whiskerRightIso (e z).symm _
  naturality_naturality _ := by apply fibreThin
  naturality_id _ := by apply fibreThin
  naturality_comp _ _ := by apply fibreThin

def normalIso (x : C)
    (p : ∀ z : Dom, (sourceRep W J hi x).obj z ⟶ (targetRep W V K hj x).obj z)
    (e : ∀ z, p z ≅ (generatorMap W V J K hi hj b x).app z) :
    normalize W V J K hi hj b x p e ≅ generatorMap W V J K hi hj b x :=
  Pseudofunctor.StrongTrans.isoMk e (by intros; apply fibreThin)

def pasteIso (d : SameBoundary W U J L) (x : C) :=
  normalIso W U J L hi hk d x
    (fun z => (generatorMap W V J K hi hj b x).app z ≫
      (generatorMap V U K L hj hk c x).app ((indexMap W V hj).obj z))
    (compCell W V J K hi hj b U L hk c d x)

def identityIso (d : SameBoundary W W J J) (x : C) :=
  normalIso W W J J hi hi d x (fun z => 𝟙 ((sourceRep W J hi x).obj z))
    (fun z => (unitCell W J hi d x z).symm)

def returnCell (d : SameBoundary V W K J) (r : SameBoundary W W J J) (x : C) (z : Dom) :=
  compCell W V J K hi hj b W J hi d r x z ≪≫ unitCell W J hi r x z

theorem triangleCell (d : SameBoundary V W K J) (r : SameBoundary W W J J)
    (s : SameBoundary V V K K) (x : C) (z : Dom) :
    whiskerRightIso (returnCell W V J K hi hj b d r x z)
      ((generatorMap W V J K hi hj b x).app z) ≪≫
      (λ_ ((generatorMap W V J K hi hj b x).app z)) =
    (α_ ((generatorMap W V J K hi hj b x).app z)
      ((generatorMap V W K J hj hi d x).app ((indexMap W V hj).obj z))
      ((generatorMap W V J K hi hj b x).app z)) ≪≫
      whiskerLeftIso ((generatorMap W V J K hi hj b x).app z)
        (returnCell V W K J hj hi d b s x ((indexMap W V hj).obj z)) ≪≫
      (ρ_ ((generatorMap W V J K hi hj b x).app z)) := by
  apply Iso.ext
  apply fibreThin

theorem fourCells (M : MorphismProperty C) (N : GrothendieckTopology (LocalizedContext M))
    (hm : ∀ {x y : LocalizedContext M} (f : x ⟶ y), IsIso f)
    (d : SameBoundary W U J L) (e : SameBoundary U M L N)
    (g : SameBoundary V M K N) (r : SameBoundary W M J N) (x : C) (z : Dom) :
    whiskerRightIso (compCell W V J K hi hj b U L hk c d x z)
      ((generatorMap U M L N hk hm e x).app ((indexMap W U hk).obj z)) ≪≫
        compCell W U J L hi hk d M N hm e r x z =
    (α_ ((generatorMap W V J K hi hj b x).app z)
      ((generatorMap V U K L hj hk c x).app ((indexMap W V hj).obj z))
      ((generatorMap U M L N hk hm e x).app ((indexMap W U hk).obj z))) ≪≫
      whiskerLeftIso ((generatorMap W V J K hi hj b x).app z)
        (compCell V U K L hj hk c M N hm e g x ((indexMap W V hj).obj z)) ≪≫
      compCell W V J K hi hj b M N hm g r x z := by
  apply Iso.ext
  apply fibreThin

variable (k : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext V)ᵒᵖ)ᵒᵖ) Cat.{u,u},
  F.IsStack (liveAtlas K).generatedTopology →
    ((indexMap W V hj).comp F).IsStack (liveAtlas J).generatedTopology)



def explicitEta : Pseudofunctor.StrongTrans (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)) :=
  {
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

def explicitEquiv : Bicategory.Equivalence (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)) := by
  refine assemble (explicitEta W V J K hi hj b k) (fun x => ?_)
  let a := promote (generatorMap W V J K hi hj b x.as) (generatorEquiv W V J K hi hj b x.as)
  exact ⟨liftEquivalence (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology)
    (X := (chartEta W J hi).obj x) (Y := ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)).obj x) a,rfl⟩


theorem explicitApp (x : C) :
    ((explicitEta W V J K hi hj b k).app ⟨x⟩).hom = generatorMap W V J K hi hj b x := rfl

def reframe (p : ∀ x : C, sourceRep W J hi x ⟶ targetRep W V K hj x)
    (e : ∀ x, p x ≅ generatorMap W V J K hi hj b x) :
    Pseudofunctor.StrongTrans (chartEta W J hi) ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k)) where
  app x := InducedBicategory.mkHom (p x.as)
  naturality {x y} f := by
    let a := whiskerLeftIso (((chartEta W J hi).map f).hom) (e y.as) ≪≫
      generatorSquare W V J K hi hj b f.as ≪≫ whiskerRightIso (e x.as).symm
        ((probeRestriction (indexMap W V hj) _ _).obj (((chartEta V K hj).map f).hom))
    exact { hom := ⟨a.hom⟩
            inv := ⟨a.inv⟩
            hom_inv_id := by apply InducedBicategory.hom₂_ext; exact a.hom_inv_id
            inv_hom_id := by apply InducedBicategory.hom₂_ext; exact a.inv_hom_id }
  naturality_naturality := by intros; apply InducedBicategory.hom₂_ext; apply modThin W V K hj
  naturality_id := by intros; apply InducedBicategory.hom₂_ext; apply modThin W V K hj
  naturality_comp := by intros; apply InducedBicategory.hom₂_ext; apply modThin W V K hj

def reframeIso (p : ∀ x : C, sourceRep W J hi x ⟶ targetRep W V K hj x)
    (e : ∀ x, p x ≅ generatorMap W V J K hi hj b x) :
    reframe W V J K hi hj b k p e ≅ explicitEta W V J K hi hj b k := by
  refine Pseudofunctor.StrongTrans.isoMk (fun x => ?_) ?_
  · exact { hom := ⟨(e x.as).hom⟩
            inv := ⟨(e x.as).inv⟩
            hom_inv_id := by apply InducedBicategory.hom₂_ext; exact (e x.as).hom_inv_id
            inv_hom_id := by apply InducedBicategory.hom₂_ext; exact (e x.as).inv_hom_id }
  · intros
    apply InducedBicategory.hom₂_ext
    apply modThin W V K hj

def etaComp (d : SameBoundary W U J L)
    (m : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext U)ᵒᵖ)ᵒᵖ) Cat.{u,u},
      F.IsStack (liveAtlas L).generatedTopology →
      ((indexMap W U hk).comp F).IsStack (liveAtlas J).generatedTopology) :=
  reframeIso W U J L hi hk d m
    (fun x => normalize W U J L hi hk d x
      (fun z => (generatorMap W V J K hi hj b x).app z ≫
        (generatorMap V U K L hj hk c x).app ((indexMap W V hj).obj z))
      (compCell W V J K hi hj b U L hk c d x))
    (pasteIso W V J K hi hj b U L hk c d)

theorem etaCoherence {p q : Pseudofunctor.StrongTrans (chartEta W J hi)
    ((chartEta V K hj).comp (restrictedPull (fun F => F.IsStack (liveAtlas J).generatedTopology)
  (fun F => F.IsStack (liveAtlas K).generatedTopology) (indexMap W V hj) k))} (a d : p ≅ q) : a = d := by
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  apply InducedBicategory.hom₂_ext
  apply modThin W V K hj

def etaUnit (d : SameBoundary W W J J)
    (m : ∀ F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u},
      F.IsStack (liveAtlas J).generatedTopology →
      ((indexMap W W hi).comp F).IsStack (liveAtlas J).generatedTopology) :=
  reframeIso W W J J hi hi d m
    (fun x => normalize W W J J hi hi d x (fun z => 𝟙 ((sourceRep W J hi x).obj z))
      (fun z => (unitCell W J hi d x z).symm))
    (identityIso W J hi d)

end
#print axioms residualLoops
#print axioms changeComp
#print axioms changeId
#print axioms indexComp
#print axioms indexId
#print axioms universalTrans
#print axioms bodyComp
#print axioms bodyId
#print axioms roundTrip
#print axioms mapCompAt
#print axioms mapIdAt
#print axioms compCell
#print axioms unitCell
#print axioms normalize
#print axioms normalIso
#print axioms pasteIso
#print axioms identityIso
#print axioms returnCell
#print axioms triangleCell
#print axioms fourCells
#print axioms explicitEta
#print axioms explicitEquiv
#print axioms explicitApp
#print axioms reframe
#print axioms reframeIso
#print axioms etaComp
#print axioms etaCoherence
#print axioms etaUnit
end KUOS.Architecture.DependentOriginationEtaV92
