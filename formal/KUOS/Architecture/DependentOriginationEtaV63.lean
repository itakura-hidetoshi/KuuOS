import KUOS.Architecture.DependentOriginationEtaV62

/-! Weighted bicolimits, cocontinuous transport and actual chart restriction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV63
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
universe u v w z t

section Transport
variable {U : Type v} [Bicategory.{u,u} U] {V : Type w} [Bicategory.{u,u} V]
  {Z : Type z} [Bicategory.{u,u} Z] {E : Type t} [Bicategory.{u,u} E]

/-- No existence assumption on all weights. The same cone is tested on both sides. -/
theorem weightedIff (D : Pseudofunctor U V) (R : Pseudofunctor V U)
    (h : LocalAndEssential D) (e : R.comp D = Pseudofunctor.id V)
    {I : Type u} [Category.{u} I] (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) U)
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : U) (c : P ⟶ targetLegs F X) :
    NativePreserved F P D X c ↔ NativeUniversal F P X c := by
  constructor
  · exact fun k Y => (localTestIff F P D X c h.1 Y).mpr (k (D.obj Y))
  · intro k Y
    have ey : D.obj (R.obj Y) = Y := congrArg (fun G : Pseudofunctor V V => G.obj Y) e
    exact ey ▸ (localTestIff F P D X c h.1 (R.obj Y)).mp (k (R.obj Y))

theorem strictCocont (D : Pseudofunctor U V) (R : Pseudofunctor V U)
    (d : D.comp R = Pseudofunctor.id U) (r : R.comp D = Pseudofunctor.id V) :
    NativeCocont D := by
  intro I _ F P X c hc
  exact (weightedIff D R (strictCriterion D R d r) r F P X c).mpr hc

theorem cocontTransportIff (D : Pseudofunctor U V) (R : Pseudofunctor V U)
    (d : D.comp R = Pseudofunctor.id U) (r : R.comp D = Pseudofunctor.id V)
    (T : Pseudofunctor V E) : NativeCocont (D.comp T) ↔ NativeCocont T := by
  constructor
  · intro h
    have k := compCocont R (D.comp T) (strictCocont R D r d) h
    rw [← pseudoAssocEq, r, leftIdentityEq] at k
    exact k
  · exact compCocont D T (strictCocont D R d r)

variable (A : Pseudofunctor U E → Prop) (B : Pseudofunctor V E → Prop)
  (C : Pseudofunctor Z E → Prop)
  (D : Pseudofunctor U V) (h : ∀ T, B T → A (D.comp T))

def restrictedObj (X : (InducedBicategory _ (fun x : Subtype B => x.val))) : (InducedBicategory _ (fun x : Subtype A => x.val)) :=
  ⟨D.comp X.val, h X.val X.property⟩

def restrictedHom (X Y : (InducedBicategory _ (fun x : Subtype B => x.val))) :
    (X ⟶ Y) ⥤ (restrictedObj A B D h X ⟶ restrictedObj A B D h Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction D X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction D X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def restrictedPull : Pseudofunctor (InducedBicategory _ (fun x : Subtype B => x.val)) (InducedBicategory _ (fun x : Subtype A => x.val)) where
  obj X := restrictedObj A B D h X
  map {X Y} := (restrictedHom A B D h X Y).obj
  map₂ {X Y} := (restrictedHom A B D h X Y).map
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

/-- The v62 component comparison, with independent source and target predicates. -/
theorem restrictedDataEq (P Q : Pseudofunctor (InducedBicategory _ (fun x : Subtype B => x.val)) (InducedBicategory _ (fun x : Subtype A => x.val)))
    (o : ∀ X, P.obj X = Q.obj X)
    (a : ∀ {X Y} (f : X ⟶ Y), HEq (P.map f).hom.app (Q.map f).hom.app)
    (n : ∀ {X Y} (f : X ⟶ Y), HEq (@(P.map f).hom.naturality) (@(Q.map f).hom.naturality))
    (m : ∀ {X Y} {f g : X ⟶ Y} (t : f ⟶ g),
      HEq (P.map₂ t).hom.as.app (Q.map₂ t).hom.as.app)
    (i : ∀ X x, HEq ((P.mapId X).hom.hom.as.app x) ((Q.mapId X).hom.hom.as.app x))
    (c : ∀ {X Y Z} (f : X ⟶ Y) (g : Y ⟶ Z) x,
      HEq ((P.mapComp f g).hom.hom.as.app x) ((Q.mapComp f g).hom.hom.as.app x)) :
    P = Q := by
  have two {X Y : (InducedBicategory _ (fun x : Subtype A => x.val))} {f g : X ⟶ Y} (p q : f ⟶ g)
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

theorem restrictedComp (G : Pseudofunctor V Z) (k : ∀ T, C T → B (G.comp T))
    (m : ∀ T, C T → A ((D.comp G).comp T)) :
    (restrictedPull B C G k).comp (restrictedPull A B D h) =
      restrictedPull A C (D.comp G) m := by
  apply restrictedDataEq A C
  · intro X
    exact Subtype.ext (pseudoAssocEq D G X.val).symm
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intro X x
    apply heq_of_eq
    exact Category.comp_id _
  · intro X Y T f g x
    apply heq_of_eq
    exact Category.comp_id _

theorem restrictedId (G : Pseudofunctor U U) (e : G = Pseudofunctor.id U)
    (m : ∀ T, A T → A (G.comp T)) :
    restrictedPull A A G m = Pseudofunctor.id _ := by
  subst G
  apply restrictedDataEq A A
  · intro X
    exact Subtype.ext (leftIdentityEq X.val)
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intros; rfl

theorem restrictedReturn (R : Pseudofunctor V U) (k : ∀ T, A T → B (R.comp T))
    (e : D.comp R = Pseudofunctor.id U) :
    (restrictedPull B A R k).comp (restrictedPull A B D h) = Pseudofunctor.id _ := by
  have m : ∀ T, A T → A ((D.comp R).comp T) := by
    intro T ht
    rw [e, leftIdentityEq]
    exact ht
  exact (restrictedComp A B A D h R k m).trans (restrictedId A _ e m)
end Transport

section Sites
variable {L : Type u} [Category.{u} L] (J : GrothendieckTopology L)
  (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)
  (E : Type t) [Bicategory.{u,u} E]

theorem toChartsWeighted {I : Type u} [Category.{u} I]
    (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)))
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val))) (c : P ⟶ targetLegs F X) :
    NativePreserved F P (toCharts J hi) X c ↔ NativeUniversal F P X c :=
  weightedIff _ (fromCharts J hi) (chartCriterion J hi) (chartsRecover J hi) F P X c

theorem fromChartsWeighted {I : Type u} [Category.{u} I]
    (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)))
    (P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}) (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val))) (c : P ⟶ targetLegs F X) :
    NativePreserved F P (fromCharts J hi) X c ↔ NativeUniversal F P X c :=
  weightedIff _ (toCharts J hi) (returnCriterion J hi) (chartsReturn J hi) F P X c

def chartPull := restrictedPull (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) E => NativeCocont X)
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) E => NativeCocont X)
  (toCharts J hi) (fun X => (cocontTransportIff _ _ (chartsReturn J hi) (chartsRecover J hi) X).mpr)

def sitePull := restrictedPull (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) E => NativeCocont X)
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) E => NativeCocont X)
  (fromCharts J hi) (fun X => (cocontTransportIff _ _ (chartsRecover J hi) (chartsReturn J hi) X).mpr)

theorem pullReturn : (chartPull J hi E).comp (sitePull J hi E) = Pseudofunctor.id _ := by
  unfold chartPull sitePull
  exact restrictedReturn _ _ _ _ _ _ (chartsRecover J hi)

theorem pullRecover : (sitePull J hi E).comp (chartPull J hi E) = Pseudofunctor.id _ := by
  unfold chartPull sitePull
  exact restrictedReturn _ _ _ _ _ _ (chartsReturn J hi)

theorem pullCriterion : LocalAndEssential (chartPull J hi E) :=
  strictCriterion _ (sitePull J hi E) (pullReturn J hi E) (pullRecover J hi E)

def pullWhitehead := whiteheadOfCriterion (chartPull J hi E) (pullCriterion J hi E)
def pullCoherent := coherent (pullWhitehead J hi E)

end Sites

section Presentation
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (J : GrothendieckTopology (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

def chartEta := (siteEta W J hi).comp (toCharts J hi)

theorem chartAdmits (X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) Cat.{u,u})
    (hX : NativeCocont X) : rawAdmissible W J ((chartEta W J hi).comp X) := by
  unfold chartEta
  rw [pseudoAssocEq]
  exact ((siteRes W J hi).obj ((chartPull J hi Cat.{u,u}).obj ⟨X, hX⟩)).property

def chartRes := restrictedPull (rawAdmissible W J)
  (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) Cat.{u,u} => NativeCocont X)
  (chartEta W J hi) (chartAdmits W J hi)

theorem chartResEq : chartRes W J hi =
    (chartPull J hi Cat.{u,u}).comp (siteRes W J hi) := by
  have hs : ∀ X, NativeCocont X → rawAdmissible W J ((siteEta W J hi).comp X) :=
    fun X h => ((siteRes W J hi).obj ⟨X, h⟩).property
  exact (restrictedComp (rawAdmissible W J) (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) Cat.{u,u} => NativeCocont X)
    (fun X : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) Cat.{u,u} => NativeCocont X)
    (siteEta W J hi) hs (toCharts J hi)
    (fun X => (cocontTransportIff _ _ (chartsReturn J hi) (chartsRecover J hi) X).mpr)
    (chartAdmits W J hi)).symm

theorem actualCriterion : LocalAndEssential (chartRes W J hi) := by
  rw [chartResEq]
  exact compositeCriterion _ _ (pullCriterion J hi Cat.{u,u}) (siteUniversal W J hi).1

def actualWhitehead := whiteheadOfCriterion (chartRes W J hi) (actualCriterion W J hi)
def actualReverse := reversePseudo (actualWhitehead W J hi)
def actualCoherent := coherent (actualWhitehead W J hi)

theorem chartUniversal :
    LocalAndEssential (chartRes W J hi) ∧
    LocalAndEssential (actualReverse W J hi) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (chartRes W J hi) (actualReverse W J hi)),
      i.hom = (actualCoherent W J hi).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (actualReverse W J hi) (chartRes W J hi))
        (Pseudofunctor.id _),
      j.hom = (actualCoherent W J hi).datum.base.counit) ∧
    ForwardSwallowtailPredicate (actualCoherent W J hi).datum
      (actualCoherent W J hi).forwardInterchanger ∧
    ReverseSwallowtailPredicate (actualCoherent W J hi).datum
      (actualCoherent W J hi).reverseInterchanger := by
  let E := actualWhitehead W J hi
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end Presentation

end
#print axioms weightedIff
#print axioms strictCocont
#print axioms cocontTransportIff
#print axioms restrictedObj
#print axioms restrictedHom
#print axioms restrictedPull
#print axioms restrictedDataEq
#print axioms restrictedComp
#print axioms restrictedId
#print axioms restrictedReturn
#print axioms toChartsWeighted
#print axioms fromChartsWeighted
#print axioms chartPull
#print axioms sitePull
#print axioms pullReturn
#print axioms pullRecover
#print axioms pullCriterion
#print axioms pullWhitehead
#print axioms pullCoherent
#print axioms chartEta
#print axioms chartAdmits
#print axioms chartRes
#print axioms chartResEq
#print axioms actualCriterion
#print axioms actualWhitehead
#print axioms actualReverse
#print axioms actualCoherent
#print axioms chartUniversal
end KUOS.Architecture.DependentOriginationEtaV63
