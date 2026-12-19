import KUOS.Architecture.DependentOriginationEtaV14

/-! Pointwise tests, representable colimits and absolute preservation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV15
open KUOS.Architecture.DependentOriginationEtaV14
open KUOS.Architecture.DependentOriginationEtaV13
open KUOS.Architecture.DependentOriginationEtaV12
open KUOS.Architecture.DependentOriginationEtaV11
open KUOS.Architecture.DependentOriginationEtaV10
open KUOS.DependentOriginationPointwiseInverseNaturalityV4_81
open KUOS.DependentOriginationPointwiseInverseCoherenceV4_82
open KUOS.Architecture.DependentOriginationEtaV9
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open KUOS.Architecture.DependentOriginationEtaV5

open KUOS.Architecture.DependentOriginationEtaV6
open KUOS.Architecture.DependentOriginationEtaV7
open KUOS.Architecture.DependentOriginationEtaV8
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

universe u w
variable {I L : Type u} [Category.{u} I] [Category.{u} L]
  (F : Pseudofunctor (LocallyDiscrete Iᵒᵖ) (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}))
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
  (V : Pseudofunctor (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) Cat.{u,u})

/-- Evaluation keeps arbitrary modifications, including noninvertible ones. -/
def atPoint (l : LocallyDiscrete L) :
    Pseudofunctor (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) Cat.{u,u} where
  obj Y := Y.obj l
  map f := f.app l
  map₂ e := e.as.app l
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  map₂_whisker_left {A B C} f {g h} m := by
    change f.app l ◁ m.as.app l = 𝟙 _ ≫ f.app l ◁ m.as.app l ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_whisker_right m f := by
    change m.as.app l ▷ f.app l = 𝟙 _ ≫ m.as.app l ▷ f.app l ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_associator f g h := by
    change (α_ (f.app l) (g.app l) (h.app l)).hom =
      𝟙 _ ≫ 𝟙 _ ▷ h.app l ≫ (α_ (f.app l) (g.app l) (h.app l)).hom ≫
        f.app l ◁ 𝟙 _ ≫ 𝟙 _
    rw [Bicategory.id_whiskerRight, Bicategory.whiskerLeft_id, Category.id_comp,
      Category.id_comp, Category.id_comp, Category.comp_id]
  map₂_left_unitor f := by
    change (λ_ (f.app l)).hom = 𝟙 _ ≫ 𝟙 _ ▷ f.app l ≫ (λ_ (f.app l)).hom
    simp only [Bicategory.id_whiskerRight, Category.id_comp]
  map₂_right_unitor f := by
    change (ρ_ (f.app l)).hom = 𝟙 _ ≫ f.app l ◁ 𝟙 _ ≫ (ρ_ (f.app l)).hom
    rw [Bicategory.whiskerLeft_id, Category.id_comp, Category.id_comp]

/-- Image of the entire family of legs under an arbitrary small Cat-valued test. -/
def testLegs : legs F X ⟶ homDiagram (F.comp V) (V.obj X) where
  app a := (legAction (F) (F.comp V) V (𝟙 _) X ⟨(op a.as)⟩).toCatHom
  naturality f := Cat.Hom.isoMk
    (legSquare (F) (F.comp V) V (𝟙 _) X (homOp f))
  naturality_naturality {a c f g} τ := by
    obtain rfl := LocallyDiscrete.eq_of_hom τ
    rw [show τ = 𝟙 f from Subsingleton.elim _ _, (legs F X).map₂_id,
      (homDiagram (F.comp V) (V.obj X)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := F
    let U := F.comp V
    let b := 𝟙 U
    let i := LocallyDiscrete.mk (op a.as)
    let q : Y.obj i ⟶ X := p
    let t : U.obj ⟨op a.as⟩ := y
    have e := legConeUnit Y (F.comp V) V (𝟙 _) X i q t
    change (legChange Y (F.comp V) V (𝟙 _) X (𝟙 i) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app i).toFunctor.map
          ((U.mapId ⟨op a.as⟩).hom.toNatTrans.app t)) =
      (V.map₂ ((Y.mapId i).hom ▷ q ≫ (λ_ q).hom)).toNatTrans.app ((b.app i).toFunctor.obj t) ≫
        𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id]
    exact e
  naturality_comp {a c d} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := F
    let U := F.comp V
    let b := 𝟙 U

    let i := LocallyDiscrete.mk (op d.as)
    let k := LocallyDiscrete.mk (op a.as)
    let u := (homOp g)
    let v := (homOp f)
    let q : Y.obj k ⟶ X := p
    let t : U.obj ⟨op d.as⟩ := y
    have e := legConeComp Y (F.comp V) V (𝟙 _) X u v q t
    change (legChange Y U V b X (u ≫ v) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app k).toFunctor.map
          ((U.mapComp (homOp g) (homOp f)).hom.toNatTrans.app t)) =
      (V.map₂ ((Y.mapComp u v).hom ▷ q ≫ (α_ (Y.map u) (Y.map v) q).hom)).toNatTrans.app
        ((b.app i).toFunctor.obj t) ≫ 𝟙 _ ≫
      (legChange Y U V b X u (Y.map v ≫ q)).hom.app t ≫ 𝟙 _ ≫
        (legChange Y U V b X v q).hom.app ((U.map u).toFunctor.obj t) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact e


variable {P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}} (a : P ⟶ legs F X)

def pointComparison (l : LocallyDiscrete L) :
    tensor P (F.comp (atPoint l)) ⥤ X.obj l :=
  realize (a ≫ testLegs F X (atPoint l))

theorem pointComparison_iff (l : LocallyDiscrete L) :
    (pointComparison F X a l).IsEquivalence ↔
      ∀ Z : Cat.{u,u}, (coneComparison P (F.comp (atPoint l))
        (a ≫ testLegs F X (atPoint l)) Z).IsEquivalence :=
  realization_iff _ _ _

def fibreUniversal (Q : Pseudofunctor (LocallyDiscrete I) Cat.{u,u})
    (l : LocallyDiscrete L) (Z : Cat.{u,u}) :
    CategoryTheory.Equivalence (tensor Q (F.comp (atPoint l)) ⥤ Z)
      (Q ⟶ homDiagram (F.comp (atPoint l)) Z) :=
  weightEquivalence Q (F.comp (atPoint l)) Z

/-- Reindexing on the source is detected by the actual hom categories. -/
theorem reindexUniversal {Q : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}}
    (e : Bicategory.Equivalence Q P) (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u})
    (h : (internalComparison F X a Y).IsEquivalence) :
    (internalComparison F X (e.hom ≫ a) Y).IsEquivalence := by
  let R := legs F Y
  let i : internalComparison F X (e.hom ≫ a) Y ≅
      internalComparison F X a Y ⋙ Bicategory.precomp R e.hom := by
    refine NatIso.ofComponents (fun f => α_ e.hom a ((action F X Y).obj f)) ?_
    intro f g m
    exact Bicategory.associator_naturality_right e.hom a ((action F X Y).map m)
  letI := h
  letI : (Bicategory.precomp R e.hom).IsEquivalence := (densityPre e R).isEquivalence_functor
  exact (CategoryTheory.Functor.isEquivalence_iff_of_iso i).mpr (by infer_instance)

section Representable
variable {M : Type u} [Category.{u} M] (x : M)
  (J : Pseudofunctor (LocallyDiscrete ((Mᵒᵖ)ᵒᵖ)ᵒᵖ)
    (Pseudofunctor (LocallyDiscrete L) Cat.{u,u}))
  (c : rep x ⟶ legs J X)

def principal : J.obj ⟨op (op (op x))⟩ ⟶ X :=
  (repEvaluation x (legs J X)).obj c

theorem principalTest (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :
    (internalComparison J X c Y).IsEquivalence ↔
    (Bicategory.precomp Y (principal X x J c)).IsEquivalence := by
  let R := repEvaluation x (legs J Y)
  let D := internalComparison J X c Y
  letI : R.IsEquivalence := (repEquivalence x (legs J Y)).isEquivalence_functor
  change D.IsEquivalence ↔ (D ⋙ R).IsEquivalence
  constructor
  · intro h
    letI := h
    infer_instance
  · intro h
    letI := h
    exact CategoryTheory.Functor.isEquivalence_of_comp_right D R

theorem principal_iff :
    (∀ Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u},
      (internalComparison J X c Y).IsEquivalence) ↔
    ∀ l, ((principal X x J c).app l).toFunctor.IsEquivalence := by
  constructor
  · intro h
    let p := principal X x J c
    exact componentEquivalence (detectAtEnds p
      ((principalTest X x J c _).mp (h _)) ((principalTest X x J c X).mp (h X)))
  · intro h Y
    exact (principalTest X x J c Y).mpr
      (densityPre (promote (principal X x J c) h) Y).isEquivalence_functor

def representedCone : rep x ⟶ legs J (J.obj ⟨op (op (op x))⟩) :=
  (repExtension x (legs J (J.obj ⟨op (op (op x))⟩))).obj (𝟙 (J.obj ⟨op (op (op x))⟩))

def representedUnit :
    principal (J.obj ⟨op (op (op x))⟩) x J (representedCone x J) ≅ 𝟙 (J.obj ⟨op (op (op x))⟩) :=
  (repCounit x (legs J (J.obj ⟨op (op (op x))⟩))).app (𝟙 (J.obj ⟨op (op (op x))⟩))

theorem representedUniversal (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :
    (internalComparison J (J.obj ⟨op (op (op x))⟩) (representedCone x J) Y).IsEquivalence := by
  apply (principalTest (J.obj ⟨op (op (op x))⟩) x J (representedCone x J) Y).mpr
  let i := (Bicategory.precomposing (J.obj ⟨op (op (op x))⟩) (J.obj ⟨op (op (op x))⟩) Y).mapIso
    (representedUnit x J) ≪≫ Bicategory.leftUnitorNatIso (J.obj ⟨op (op (op x))⟩) Y
  exact (CategoryTheory.Functor.isEquivalence_iff_of_iso i).mpr (by infer_instance)

def testPrincipalIso :
    repInclusion x (J.comp V) ⋙ realize (c ≫ testLegs J X V) ≅
      (V.map (principal X x J c)).toFunctor :=
  (repEvaluation x (homDiagram (J.comp V) (V.obj X))).mapIso
    (weightCounitAt (rep x) (J.comp V) (V.obj X) (c ≫ testLegs J X V))

theorem testPrincipal_iff :
    (realize (c ≫ testLegs J X V)).IsEquivalence ↔
    (V.map (principal X x J c)).toFunctor.IsEquivalence := by
  rw [← CategoryTheory.Functor.isEquivalence_iff_of_iso (testPrincipalIso X V x J c)]
  letI : (repInclusion x (J.comp V)).IsEquivalence := (repCoYoneda x (J.comp V)).isEquivalence_functor
  constructor
  · intro h
    letI := h
    infer_instance
  · intro h
    letI := h
    exact CategoryTheory.Functor.isEquivalence_of_comp_left (repInclusion x (J.comp V)) _

theorem fibreDetection_iff :
    (∀ Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u},
      (internalComparison J X c Y).IsEquivalence) ↔
    ∀ l, (pointComparison J X c l).IsEquivalence :=
  (principal_iff X x J c).trans (forall_congr' fun l =>
    (testPrincipal_iff X (atPoint l) x J c).symm)

theorem absoluteTest (h : ∀ l, ((principal X x J c).app l).toFunctor.IsEquivalence) :
    (realize (c ≫ testLegs J X V)).IsEquivalence :=
  (testPrincipal_iff X V x J c).mpr
    (sendAdjointEquivalence V (promote (principal X x J c) h)).isEquivalence_functor
end Representable

section Stacks
variable {M C : Type u} [Category.{u} M] [Category.{u} C] (x : M)
  (W : MorphismProperty C) (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete ((Mᵒᵖ)ᵒᵖ)ᵒᵖ)
    (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
  {Q : Pseudofunctor (LocallyDiscrete (Mᵒᵖ)ᵒᵖ) Cat.{u,u}}
  (e : Bicategory.Equivalence Q (rep x))
  (H : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u})

def stackCone : Q ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    (higherStackObjectVal (W := W) A (J.obj ⟨op (op (op x))⟩)) :=
  e.hom ≫ representedCone x (J.comp (completion2Forget (W := W) A).toPseudofunctor)

theorem stackUniversal : InternalUniversal W A J (J.obj ⟨op (op (op x))⟩)
    (stackCone x W A J e) := by
  intro Y _
  exact reindexUniversal (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    (higherStackObjectVal (W := W) A (J.obj ⟨op (op (op x))⟩))
    (representedCone x (J.comp (completion2Forget (W := W) A).toPseudofunctor)) e Y
    (representedUniversal x (J.comp (completion2Forget (W := W) A).toPseudofunctor) Y)

theorem stackPreserved :
    (realize (stackCone x W A J e ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
      H (higherStackObjectVal (W := W) A (J.obj ⟨op (op (op x))⟩)))).IsEquivalence := by
  apply (KUOS.Architecture.DependentOriginationEtaV14.comparison_iff (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    H (higherStackObjectVal (W := W) A (J.obj ⟨op (op (op x))⟩)) (stackCone x W A J e)).mpr
  intro Z
  exact reindexUniversal (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    (higherStackObjectVal (W := W) A (J.obj ⟨op (op (op x))⟩))
    (representedCone x (J.comp (completion2Forget (W := W) A).toPseudofunctor)) e (homDiagram H Z)
    (representedUniversal x (J.comp (completion2Forget (W := W) A).toPseudofunctor) (homDiagram H Z))
end Stacks

section Physical
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalExistence {M : Type} [Category.{0} M] (x : M)
    (J : Pseudofunctor (LocallyDiscrete ((Mᵒᵖ)ᵒᵖ)ᵒᵖ)
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas))
    {Q : Pseudofunctor (LocallyDiscrete (Mᵒᵖ)ᵒᵖ) Cat.{0,0}}
    (e : Bicategory.Equivalence Q (rep x)) :
    let H := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    let a := stackCone x physicalMarks localizedFaceAtlas J e
    InternalUniversal physicalMarks localizedFaceAtlas J (J.obj ⟨op (op (op x))⟩) a ∧
      (realize (a ≫ imageLegs (J.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
        H (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas (J.obj ⟨op (op (op x))⟩)))).IsEquivalence :=
  ⟨stackUniversal x physicalMarks localizedFaceAtlas J e,
    stackPreserved x physicalMarks localizedFaceAtlas J e _⟩
end Physical
end
#print axioms atPoint
#print axioms testLegs
#print axioms pointComparison
#print axioms pointComparison_iff
#print axioms fibreUniversal
#print axioms reindexUniversal
#print axioms principal
#print axioms principalTest
#print axioms principal_iff
#print axioms representedCone
#print axioms representedUnit
#print axioms representedUniversal
#print axioms testPrincipalIso
#print axioms testPrincipal_iff
#print axioms fibreDetection_iff
#print axioms absoluteTest
#print axioms stackCone
#print axioms stackUniversal
#print axioms stackPreserved
#print axioms physicalExistence
end KUOS.Architecture.DependentOriginationEtaV15
