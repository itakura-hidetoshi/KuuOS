import KUOS.Architecture.DependentOriginationEtaV61

/-! Reversal of groupoid sites on strong transformations and arbitrary modifications.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV62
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
universe u
variable {L : Type u} [Category.{u} L] (J : GrothendieckTopology L)
  (hi : ∀ {x y : L} (f : x ⟶ y), IsIso f)

def toChartsObj (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val))) : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) := (stackObjects J hi) X

def toChartsHom (X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val))) :
    (X ⟶ Y) ⥤ (toChartsObj J hi X ⟶ toChartsObj J hi Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction (undoDoubleOpposite ⋙ reverseFunctor hi).toPseudofunctor X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction (undoDoubleOpposite ⋙ reverseFunctor hi).toPseudofunctor X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def toCharts : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) where
  obj X := toChartsObj J hi X
  map {X Y} := (toChartsHom J hi X Y).obj
  map₂ {X Y} := (toChartsHom J hi X Y).map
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

def fromChartsObj (X : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val))) : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) := (stackObjects J hi).symm X

def fromChartsHom (X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val))) :
    (X ⟶ Y) ⥤ (fromChartsObj J hi X ⟶ fromChartsObj J hi Y) where
  obj f := InducedBicategory.mkHom ((probeRestriction (reverseFunctor hi).op.toPseudofunctor X.val Y.val).obj f.hom)
  map m := ⟨(probeRestriction (reverseFunctor hi).op.toPseudofunctor X.val Y.val).map m.hom⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def fromCharts : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete (Lᵒᵖ)ᵒᵖ) Cat.{u,u} => F.IsStack (liveAtlas J).generatedTopology) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) where
  obj X := fromChartsObj J hi X
  map {X Y} := (fromChartsHom J hi X Y).obj
  map₂ {X Y} := (fromChartsHom J hi X Y).map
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

/-- The comparison argument of v60 specialized to the stack bicategory. -/
theorem stackDataEq (P Q : Pseudofunctor (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)) (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val)))
    (o : ∀ X, P.obj X = Q.obj X)
    (a : ∀ {X Y} (f : X ⟶ Y), HEq (P.map f).hom.app (Q.map f).hom.app)
    (n : ∀ {X Y} (f : X ⟶ Y), HEq (@(P.map f).hom.naturality) (@(Q.map f).hom.naturality))
    (m : ∀ {X Y} {f g : X ⟶ Y} (t : f ⟶ g),
      HEq (P.map₂ t).hom.as.app (Q.map₂ t).hom.as.app)
    (i : ∀ X x, HEq ((P.mapId X).hom.hom.as.app x) ((Q.mapId X).hom.hom.as.app x))
    (c : ∀ {X Y Z} (f : X ⟶ Y) (g : Y ⟶ Z) x,
      HEq ((P.mapComp f g).hom.hom.as.app x) ((Q.mapComp f g).hom.hom.as.app x)) :
    P = Q := by
  have two {X Y : (InducedBicategory _ (fun x : Subtype (fun F : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u} => F.IsStack J) => x.val))} {f g : X ⟶ Y} (p q : f ⟶ g)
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

theorem chartsReturn :
    (toCharts J hi).comp (fromCharts J hi) = Pseudofunctor.id _ := by
  have e : (reverseFunctor hi).op ⋙ (undoDoubleOpposite ⋙ reverseFunctor hi) = 𝟭 Lᵒᵖ := by
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro a b f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop
    exact congrArg (fun k : b.unop ⟶ a.unop => k.op)
      (show inv (inv f.unop) = f.unop from IsIso.inv_inv)
  apply stackDataEq J
  · exact (stackObjects J hi).left_inv
  · intros; rfl
  · intro X Y f
    have transport (P Q : Lᵒᵖ ⥤ Lᵒᵖ) (h : P = Q) :
        HEq (@((probeRestriction P.toPseudofunctor X.val Y.val).obj f.hom).naturality)
          (@((probeRestriction Q.toPseudofunctor X.val Y.val).obj f.hom).naturality) := by
      subst Q
      rfl
    exact transport _ _ e
  · intros; rfl
  · intro X x
    apply heq_of_eq
    exact Category.comp_id _
  · intro X Y Z f g x
    apply heq_of_eq
    exact Category.comp_id _

theorem chartsRecover :
    (fromCharts J hi).comp (toCharts J hi) = Pseudofunctor.id _ := by
  have e : (undoDoubleOpposite ⋙ reverseFunctor hi) ⋙ (reverseFunctor hi).op = 𝟭 (Lᵒᵖ)ᵒᵖ := by
    refine CategoryTheory.Functor.ext (fun _ => rfl) ?_
    intro a b f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop.unop
    exact congrArg (fun k : a.unop.unop ⟶ b.unop.unop => k.op.op)
      (show inv (inv f.unop.unop) = f.unop.unop from IsIso.inv_inv)
  apply stackDataEq (liveAtlas J).generatedTopology
  · exact (stackObjects J hi).right_inv
  · intros; rfl
  · intro X Y f
    have transport (P Q : (Lᵒᵖ)ᵒᵖ ⥤ (Lᵒᵖ)ᵒᵖ) (h : P = Q) :
        HEq (@((probeRestriction P.toPseudofunctor X.val Y.val).obj f.hom).naturality)
          (@((probeRestriction Q.toPseudofunctor X.val Y.val).obj f.hom).naturality) := by
      subst Q
      rfl
    exact transport _ _ e
  · intros; rfl
  · intro X x
    apply heq_of_eq
    exact Category.comp_id _
  · intro X Y Z f g x
    apply heq_of_eq
    exact Category.comp_id _

section Strict
universe a b c d e f
variable {U : Type a} [Bicategory.{c,b} U] {V : Type d} [Bicategory.{f,e} V]

theorem strictCriterion (P : Pseudofunctor U V) (Q : Pseudofunctor V U)
    (pq : P.comp Q = Pseudofunctor.id U) (qp : Q.comp P = Pseudofunctor.id V) :
    LocalAndEssential P := by
  constructor
  · intro X Y
    let F := P.mapFunctor X Y
    let G := Q.mapFunctor (P.obj X) (P.obj Y)
    let H := P.mapFunctor (Q.obj (P.obj X)) (Q.obj (P.obj Y))
    let I := Q.mapFunctor (P.obj (Q.obj (P.obj X))) (P.obj (Q.obj (P.obj Y)))
    have fg (x y : U) : ((P.comp Q).mapFunctor x y).IsEquivalence := by
      rw [pq]
      exact (inferInstance : (𝟭 (x ⟶ y)).IsEquivalence)
    have gh (x y : V) : ((Q.comp P).mapFunctor x y).IsEquivalence := by
      rw [qp]
      exact (inferInstance : (𝟭 (x ⟶ y)).IsEquivalence)
    letI : (F ⋙ G).IsEquivalence := fg X Y
    letI : (G ⋙ H).IsEquivalence := gh (P.obj X) (P.obj Y)
    letI : (H ⋙ I).IsEquivalence := fg (Q.obj (P.obj X)) (Q.obj (P.obj Y))
    letI : G.Faithful := ⟨fun h => (G ⋙ H).map_injective (congrArg H.map h)⟩
    letI : G.Full := by
      constructor
      intro x y t
      refine ⟨(G ⋙ H).preimage (H.map t), ?_⟩
      apply (H ⋙ I).map_injective
      exact congrArg I.map ((G ⋙ H).map_preimage (H.map t))
    letI : G.EssSurj := ⟨fun z =>
      ⟨F.obj ((F ⋙ G).objPreimage z), ⟨(F ⋙ G).objObjPreimageIso z⟩⟩⟩
    letI : G.IsEquivalence := {}
    exact Functor.isEquivalence_of_comp_right F G
  · intro Z
    refine ⟨Q.obj Z, ?_⟩
    change Nonempty (Bicategory.Equivalence ((Q.comp P).obj Z) Z)
    rw [qp]
    exact ⟨Bicategory.Equivalence.mkOfAdjointifyCounit (f := 𝟙 Z) (g := 𝟙 Z)
      (λ_ (𝟙 Z)).symm (λ_ (𝟙 Z))⟩

theorem leftIdentityEq (F : Pseudofunctor U V) : (Pseudofunctor.id U).comp F = F := by
  apply pseudoDataEq
  · rfl
  · apply heq_of_eq
    funext x
    apply Iso.ext
    change F.map₂ (𝟙 (𝟙 x)) ≫ (F.mapId x).hom = _
    rw [F.map₂_id, Category.id_comp]
  · apply heq_of_eq
    funext x y z f g
    apply Iso.ext
    change F.map₂ (𝟙 (f ≫ g)) ≫ (F.mapComp f g).hom = _
    rw [F.map₂_id, Category.id_comp]
end Strict

theorem chartCriterion : LocalAndEssential (toCharts J hi) :=
  strictCriterion _ (fromCharts J hi) (chartsReturn J hi) (chartsRecover J hi)

theorem returnCriterion : LocalAndEssential (fromCharts J hi) :=
  strictCriterion _ (toCharts J hi) (chartsRecover J hi) (chartsReturn J hi)

def chartWhitehead := whiteheadOfCriterion (toCharts J hi) (chartCriterion J hi)
def chartReverse := reversePseudo (chartWhitehead J hi)
def chartCoherent := coherent (chartWhitehead J hi)

/-- Identify the explicit reverse with the coherent Whitehead inverse. -/
def compareReturn : Bicategory.Equivalence (fromCharts J hi) (chartReverse J hi) := by
  have t := precomposeEquivalence (fromCharts J hi) (unitEquivalence (chartWhitehead J hi))
  change Bicategory.Equivalence ((fromCharts J hi).comp (Pseudofunctor.id _))
    ((fromCharts J hi).comp ((toCharts J hi).comp (chartReverse J hi))) at t
  rw [rightIdentity, ← pseudoAssocEq, chartsRecover, leftIdentityEq] at t
  exact t

theorem stackBiequivalence :
    LocalAndEssential (toCharts J hi) ∧
    LocalAndEssential (chartReverse J hi) ∧
    (∃ i : Bicategory.Equivalence (Pseudofunctor.id _)
        (Pseudofunctor.comp (toCharts J hi) (chartReverse J hi)),
      i.hom = (chartCoherent J hi).datum.base.unit) ∧
    (∃ j : Bicategory.Equivalence
        (Pseudofunctor.comp (chartReverse J hi) (toCharts J hi))
        (Pseudofunctor.id _),
      j.hom = (chartCoherent J hi).datum.base.counit) ∧
    ForwardSwallowtailPredicate (chartCoherent J hi).datum
      (chartCoherent J hi).forwardInterchanger ∧
    ReverseSwallowtailPredicate (chartCoherent J hi).datum
      (chartCoherent J hi).reverseInterchanger := by
  let E := chartWhitehead J hi
  exact ⟨criterionOfWhitehead E, reverseCriterion E, (actualRoundtrips E).1,
    (actualRoundtrips E).2, (coherent E).forward_swallowtail, (coherent E).reverse_swallowtail⟩

end
#print axioms toChartsObj
#print axioms toChartsHom
#print axioms toCharts
#print axioms fromChartsObj
#print axioms fromChartsHom
#print axioms fromCharts
#print axioms stackDataEq
#print axioms chartsReturn
#print axioms chartsRecover
#print axioms strictCriterion
#print axioms leftIdentityEq
#print axioms chartCriterion
#print axioms returnCriterion
#print axioms chartWhitehead
#print axioms chartReverse
#print axioms chartCoherent
#print axioms compareReturn
#print axioms stackBiequivalence
end KUOS.Architecture.DependentOriginationEtaV62
