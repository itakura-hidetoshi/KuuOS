import KUOS.Architecture.DependentOriginationEtaV59

/-! Actual restriction along the stackified presentation, including empty covers.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV60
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
open KUOS.Architecture.DependentOriginationEtaV5 (pseudoDataEq pseudoAssocEq undoDoubleOpposite)
open KUOS.Architecture.DependentOriginationEtaV20 (PreservesAllInternal)
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.Architecture.DependentOriginationEtaV59
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section
universe u w



variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (hn : ∀ x, Nonempty (A.Index x))

variable (X Y : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) Cat.{u,u} => NativeCocont R) => x.val))) (Z : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)))

def siteValue : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) :=
  ⟨(siteEta W J hi).comp X.val, by
    rw [siteRestriction]
    exact ((stackToRaw W J hi).obj X).property⟩

theorem valueEq : siteValue W J hi X = (stackToRaw W J hi).obj X :=
  Subtype.ext (siteRestriction W J hi X)

def siteAction : (X ⟶ Y) ⥤ (siteValue W J hi X ⟶ siteValue W J hi Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction (siteEta W J hi) X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction (siteEta W J hi) X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def siteRes : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) Cat.{u,u} => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)) where
  obj X := siteValue W J hi X
  map {X Y} := (siteAction W J hi X Y).obj
  map₂ {X Y} := (siteAction W J hi X Y).map
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left _ _ := by
    intro h' η
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_whisker_right _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Category.id_comp]
    exact (Category.comp_id _).symm
  map₂_associator _ _ _ := by
    simp only [Iso.refl_hom, Iso.refl_inv, Bicategory.id_whiskerRight, Category.id_comp]
    erw [Bicategory.whiskerLeft_id, Category.id_comp, Category.comp_id]
    rfl
  map₂_left_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.id_whiskerRight, Category.id_comp]
    rfl
  map₂_right_unitor _ := by
    simp only [Iso.refl_hom, Bicategory.whiskerLeft_id, Category.id_comp]
    rfl

/-- Compare the entire pseudofunctors. Only after identifying endpoints do
we compare transformations, then arbitrary modifications, then constraints. -/
theorem siteResEq : siteRes W J hi = stackToRaw W J hi := by
  have extData (P Q : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) Cat.{u,u} => NativeCocont R) => x.val)) (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val)))
      (o : ∀ X, P.obj X = Q.obj X)
      (a : ∀ {X Y} (f : X ⟶ Y), HEq (P.map f).hom.app (Q.map f).hom.app)
      (n : ∀ {X Y} (f : X ⟶ Y), HEq (@(P.map f).hom.naturality) (@(Q.map f).hom.naturality))
      (m : ∀ {X Y} {f g : X ⟶ Y} (t : f ⟶ g),
        HEq (P.map₂ t).hom.as.app (Q.map₂ t).hom.as.app)
      (i : ∀ X x, HEq ((P.mapId X).hom.hom.as.app x) ((Q.mapId X).hom.hom.as.app x))
      (c : ∀ {X Y Z} (f : X ⟶ Y) (g : Y ⟶ Z) x,
        HEq ((P.mapComp f g).hom.hom.as.app x) ((Q.mapComp f g).hom.hom.as.app x)) :
      P = Q := by
    have two {X Y : (InducedBicategory _ (fun x : Subtype (rawAdmissible W J) => x.val))} {f g : X ⟶ Y} (p q : f ⟶ g)
        (h : ∀ x, p.hom.as.app x = q.hom.as.app x) : p = q := by
      rcases p with ⟨⟨⟨p,_⟩⟩⟩
      rcases q with ⟨⟨⟨q,_⟩⟩⟩
      have e : p = q := funext h
      subst q
      rfl
    rcases P with ⟨⟨⟨⟨p,F⟩,u⟩,_,_⟩,j,b,_,_,_,_,_⟩
    rcases Q with ⟨⟨⟨⟨q,G⟩,v⟩,_,_⟩,k,d,_,_,_,_,_⟩
    have e : p = q := funext o
    subst q
    have e : @F = @G := by
      funext X Y f
      have aux (r s : p X ⟶ p Y) (ha : r.hom.app = s.hom.app)
          (hnat : HEq (@r.hom.naturality) (@s.hom.naturality)) : r = s := by
        rcases r with ⟨⟨r,t,_,_,_⟩⟩
        rcases s with ⟨⟨s,w,_,_,_⟩⟩
        change r = s at ha
        subst s
        change HEq (@t) (@w) at hnat
        have et := eq_of_heq hnat
        subst w
        rfl
      exact aux _ _ (eq_of_heq (a f)) (n f)
    subst G
    have e : @u = @v := by
      funext X Y f g t
      exact two _ _ (congrFun (eq_of_heq (m t)))
    subst v
    have e : j = k := by
      funext X
      apply Iso.ext
      exact two _ _ (fun x => eq_of_heq (i X x))
    subst k
    have e : @b = @d := by
      funext X Y Z f g
      apply Iso.ext
      exact two _ _ (fun x => eq_of_heq (c f g x))
    subst d
    rfl
  apply extData
  · exact valueEq W J hi
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intro T x
    apply heq_of_eq
    exact ((Category.comp_id _).trans (Category.comp_id _)).symm
  · intro T U V f g x
    apply heq_of_eq
    exact ((Category.comp_id _).trans (Category.comp_id _)).symm

theorem siteCriterion : LocalAndEssential (siteRes W J hi) := by
  rw [siteResEq]
  exact stackToRawCriterion W J hi

theorem siteLocal : (siteAction W J hi X Y).IsEquivalence :=
  (siteCriterion W J hi).1 X Y

theorem siteEssential : ∃ T : (InducedBicategory _ (fun x : Subtype (fun R : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun A : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => A.IsStack J) => x.val)) Cat.{u,u} => NativeCocont R) => x.val)),
    Nonempty (Bicategory.Equivalence (siteValue W J hi T) Z) :=
  (siteCriterion W J hi).2 Z

def siteWhitehead := whiteheadOfCriterion (siteRes W J hi) (siteCriterion W J hi)
def siteReverse := reversePseudo (siteWhitehead W J hi)
def siteCoherent := coherent (siteWhitehead W J hi)

def originalSiteSquare : Bicategory.Equivalence
    ((comparisonFunctor W J hi A hn).comp (originalRestriction W J hi A hn)) (siteRes W J hi) := by
  rw [siteResEq]
  exact etaSquare W J hi A hn

theorem siteUniversal :
    LocalAndEssential (siteRes W J hi) ∧
    LocalAndEssential (siteReverse W J hi) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (siteRes W J hi) (siteReverse W J hi)),
      i.hom = (siteCoherent W J hi).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (siteReverse W J hi) (siteRes W J hi))
        (Pseudofunctor.id _),
      j.hom = (siteCoherent W J hi).datum.base.counit) ∧
    ForwardSwallowtailPredicate (siteCoherent W J hi).datum
      (siteCoherent W J hi).forwardInterchanger ∧
    ReverseSwallowtailPredicate (siteCoherent W J hi).datum
      (siteCoherent W J hi).reverseInterchanger := by
  let E := siteWhitehead W J hi
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms siteValue
#print axioms valueEq
#print axioms siteAction
#print axioms siteRes
#print axioms siteResEq
#print axioms siteCriterion
#print axioms siteLocal
#print axioms siteEssential
#print axioms siteWhitehead
#print axioms siteReverse
#print axioms siteCoherent
#print axioms originalSiteSquare
#print axioms siteUniversal
end KUOS.Architecture.DependentOriginationEtaV60
