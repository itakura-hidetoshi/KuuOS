import KUOS.Architecture.DependentOriginationEtaV13

/-! Preservation for small ordinary diagrams of stacks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV14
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
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{u,u})
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) (Z : Cat.{u,u})

theorem reverseDiagramAssoc {a b c d : LocallyDiscrete Iᵒᵖ}
    (p : a ⟶ b) (q : b ⟶ c) (r : c ⟶ d) :
    F.map₂ (α_ p q r).inv =
      (F.mapComp p (q ≫ r)).hom ≫ F.map p ◁ (F.mapComp q r).hom ≫
      (α_ (F.map p) (F.map q) (F.map r)).inv ≫
      (F.mapComp p q).inv ▷ F.map r ≫ (F.mapComp (p ≫ q) r).inv := by
  rw [← Category.assoc (F.mapComp p (q ≫ r)).hom (F.map p ◁ (F.mapComp q r).hom),
    F.mapComp_assoc_right_hom]
  simp only [Category.assoc, Iso.hom_inv_id_assoc, hom_inv_whiskerRight_assoc,
    Iso.hom_inv_id, Category.comp_id]


def probes : Pseudofunctor (LocallyDiscrete I)
    (Pseudofunctor (LocallyDiscrete L) Cat.{u,u})ᵒᵖ where
  obj a := op (F.obj ⟨op a.as⟩)
  map f := (F.map (homOp f)).op
  map₂ e := Bicategory.Opposite.op2 (F.map₂ (homOpCell e))
  mapId a := (F.mapId ⟨op a.as⟩).op2
  mapComp f g := (F.mapComp (homOp g) (homOp f)).op2
  map₂_id f := by
    rw [show homOpCell (𝟙 f) = 𝟙 (homOp f) from Subsingleton.elim _ _, F.map₂_id]
    rfl
  map₂_comp {a b f g h} e d := by
    rw [show homOpCell (e ≫ d) = homOpCell e ≫ homOpCell d from Subsingleton.elim _ _, F.map₂_comp]
    rfl
  map₂_whisker_left {a b c} f {g h} e := by
    rw [show homOpCell (f ◁ e) = homOpCell e ▷ homOp f from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_whisker_right (homOpCell e) (homOp f))
  map₂_whisker_right {a b c f g} e h := by
    rw [show homOpCell (e ▷ h) = homOp h ◁ homOpCell e from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_whisker_left (homOp h) (homOpCell e))
  map₂_associator f g h := by
    rw [show homOpCell (α_ f g h).hom = (α_ (homOp h) (homOp g) (homOp f)).inv from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (reverseDiagramAssoc F (homOp h) (homOp g) (homOp f))
  map₂_left_unitor f := by
    rw [show homOpCell (λ_ f).hom = (ρ_ (homOp f)).hom from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_right_unitor (homOp f))
  map₂_right_unitor f := by
    rw [show homOpCell (ρ_ f).hom = (λ_ (homOp f)).hom from Subsingleton.elim _ _]
    exact congrArg Bicategory.Opposite.op2 (F.map₂_left_unitor (homOp f))

def legs := (probes F).comp (Bicategory.yoneda₀ X)

def action (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :
    (X ⟶ Y) ⥤ (legs F X ⟶ legs F Y) :=
  Bicategory.postcomposing₂ X Y ⋙ probeRestriction (probes F) (Bicategory.yoneda₀ X) (Bicategory.yoneda₀ Y)

def exchange : homDiagram (F.comp (tensorLeft G)) Z ⟶ legs F (homDiagram G Z) where
  app a := (restrictFunctor (F.obj ⟨op a.as⟩) G Z).toCatHom
  naturality f := Cat.Hom.isoMk (restrictWeight _ _ G Z (F.map (homOp f)))
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, (homDiagram (F.comp (tensorLeft G)) Z).map₂_id,
      (legs F (homDiagram G Z)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    let i := LocallyDiscrete.mk (op a.as)
    let R := restrictFunctor (F.obj i) G Z
    let m := (F.mapId i).hom
    change (restrictWeight _ _ G Z (F.map (𝟙 i))).hom.app S ≫
        (m ▷ R.obj S ≫ (λ_ (R.obj S)).hom) =
      (R.map (CategoryTheory.Functor.whiskerRight
        (tensorLeftCell G m ≫ (tensorLeftId G (F.obj i)).hom) S) ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id, CategoryTheory.Functor.comp_whiskerRight, CategoryTheory.Functor.map_comp]
    rw [← Category.assoc, ← restrictWeight_cell, Category.assoc, restrictWeight_id]
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    let i := LocallyDiscrete.mk (op a.as)
    let j := LocallyDiscrete.mk (op c.as)
    let R := restrictFunctor (F.obj j) G Z
    let p := F.map (homOp g)
    let q := F.map (homOp f)
    let m := (F.mapComp (homOp g) (homOp f)).hom
    let t := (restrictFunctor (F.obj i) G Z).obj S
    change (restrictWeight _ _ G Z (F.map (homOp g ≫ homOp f))).hom.app S ≫
        (m ▷ t ≫ (α_ p q t).hom) =
      (R.map (CategoryTheory.Functor.whiskerRight
        (tensorLeftCell G m ≫ (tensorLeftComp G p q).hom) S) ≫ 𝟙 _) ≫ 𝟙 _ ≫
        (restrictWeight _ _ G Z p).hom.app (tensorLeftMap G q ⋙ S) ≫ 𝟙 _ ≫
        (p ◁ (restrictWeight _ _ G Z q).hom.app S) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.comp_whiskerRight, CategoryTheory.Functor.map_comp]
    rw [← Category.assoc, ← restrictWeight_cell, Category.assoc, restrictWeight_comp, Category.assoc]

def exchangeEquivalence : Bicategory.Equivalence (homDiagram (F.comp (tensorLeft G)) Z)
    (legs F (homDiagram G Z)) :=
  promote (exchange F G Z) (fun a => (weightEquivalence (F.obj ⟨op a.as⟩) G Z).isEquivalence_functor)

def imageLegs : legs F X ⟶ homDiagram (F.comp (tensorLeft G)) (tensor X G) where
  app a := (legAction (F) (F.comp (tensorLeft G)) (tensorLeft G) (𝟙 _) X ⟨(op a.as)⟩).toCatHom
  naturality f := Cat.Hom.isoMk
    (legSquare (F) (F.comp (tensorLeft G)) (tensorLeft G) (𝟙 _) X (homOp f))
  naturality_naturality {a c f g} τ := by
    obtain rfl := LocallyDiscrete.eq_of_hom τ
    rw [show τ = 𝟙 f from Subsingleton.elim _ _, (legs F X).map₂_id,
      (homDiagram (F.comp (tensorLeft G)) (tensor X G)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := F
    let U := F.comp (tensorLeft G)
    let V := tensorLeft G
    let b := 𝟙 U
    let i := LocallyDiscrete.mk (op a.as)
    let q : Y.obj i ⟶ X := p
    let t : U.obj ⟨op a.as⟩ := y
    have e := legConeUnit Y (F.comp (tensorLeft G)) (tensorLeft G) (𝟙 _) X i q t
    change (legChange Y (F.comp (tensorLeft G)) (tensorLeft G) (𝟙 _) X (𝟙 i) q).hom.app t ≫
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
    let U := F.comp (tensorLeft G)
    let V := tensorLeft G
    let b := 𝟙 U

    let i := LocallyDiscrete.mk (op d.as)
    let k := LocallyDiscrete.mk (op a.as)
    let u := (homOp g)
    let v := (homOp f)
    let q : Y.obj k ⟶ X := p
    let t : U.obj ⟨op d.as⟩ := y
    have e := legConeComp Y (F.comp (tensorLeft G)) (tensorLeft G) (𝟙 _) X u v q t
    change (legChange Y U V b X (u ≫ v) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app k).toFunctor.map
          ((U.mapComp (homOp g) (homOp f)).hom.toNatTrans.app t)) =
      (V.map₂ ((Y.mapComp u v).hom ▷ q ≫ (α_ (Y.map u) (Y.map v) q).hom)).toNatTrans.app
        ((b.app i).toFunctor.obj t) ≫ 𝟙 _ ≫
      (legChange Y U V b X u (Y.map v ≫ q)).hom.app t ≫ 𝟙 _ ≫
        (legChange Y U V b X v q).hom.app ((U.map u).toFunctor.obj t) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact e

def legIso (S : tensor X G ⥤ Z) (a : LocallyDiscrete I) :
    (((imageLegs F G X ≫ postDiagram (F.comp (tensorLeft G)) S) ≫ exchange F G Z).app a) ≅
      (((action F X (homDiagram G Z)).obj ((restrictFunctor X G Z).obj S)).app a) := by
  refine Cat.Hom.isoMk ?_
  refine NatIso.ofComponents (fun p => restrictWeightAt (F.obj ⟨op a.as⟩) X G Z p S) ?_
  intro p q m
  exact restrictWeight_cell _ _ G Z m S

def legIsoStrong (S : tensor X G ⥤ Z) :
    (imageLegs F G X ≫ postDiagram (F.comp (tensorLeft G)) S) ≫ exchange F G Z ≅
      (action F X (homDiagram G Z)).obj ((restrictFunctor X G Z).obj S) := by
  refine Pseudofunctor.StrongTrans.isoMk (legIso F G X Z S) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext p
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro l
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let q : F.obj ⟨op a.as⟩ ⟶ X := p
  let z := pt (F.obj ⟨op b.as⟩) G l x y
  let t := (tensorLeftMap G (F.map (homOp f))).obj z
  let r := tensorLeftMap G q
  change 𝟙 _ ≫ 𝟙 _ =
    (𝟙 _ ≫ (𝟙 _ ≫ S.map (𝟙 _ ≫ r.map (𝟙 t ≫ 𝟙 _)) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫
      𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _
  simp only [Category.id_comp, Category.comp_id, CategoryTheory.Functor.map_id]

variable {P : Pseudofunctor (LocallyDiscrete I) Cat.{u,u}} (a : P ⟶ legs F X)

def internalComparison (Y : Pseudofunctor (LocallyDiscrete L) Cat.{u,u}) :=
  action F X Y ⋙ Bicategory.precomp (legs F Y) a

def comparisonSquare :
    coneComparison P (F.comp (tensorLeft G)) (a ≫ imageLegs F G X) Z ⋙
      Bicategory.postcomp P (exchange F G Z) ≅
    restrictFunctor X G Z ⋙ internalComparison F X a (homDiagram G Z) := by
  let U := F.comp (tensorLeft G)
  let T := imageLegs F G X
  let E := exchange F G Z
  refine NatIso.ofComponents (fun S =>
    Bicategory.whiskerRightIso (α_ a T (postDiagram U S)) E ≪≫
      (α_ a (T ≫ postDiagram U S) E) ≪≫
      Bicategory.whiskerLeftIso a (legIsoStrong F G X Z S)) ?_
  intro S H m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro i
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext t
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro l
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let p : F.obj ⟨op i.as⟩ ⟶ X := (a.app i).toFunctor.obj t
  let k := m.app (pt X G l ((p.app l).toFunctor.obj x) y)
  change k ≫ (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) = (𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ k
  simp only [Category.id_comp, Category.comp_id]

theorem comparison_iff :
    (realize (a ≫ imageLegs F G X)).IsEquivalence ↔
      ∀ B : Cat.{u,u}, (internalComparison F X a (homDiagram G B)).IsEquivalence := by
  rw [realization_iff]
  apply forall_congr'
  intro B
  let R := restrictFunctor X G B
  let E := Bicategory.postcomp P (exchange F G B)
  letI : R.IsEquivalence := (weightEquivalence X G B).isEquivalence_functor
  letI : E.IsEquivalence := (densityPost P (exchangeEquivalence F G B)).isEquivalence_inverse
  let C := coneComparison P (F.comp (tensorLeft G)) (a ≫ imageLegs F G X) B
  let D := internalComparison F X a (homDiagram G B)
  have e : (C ⋙ E).IsEquivalence ↔ (R ⋙ D).IsEquivalence :=
    CategoryTheory.Functor.isEquivalence_iff_of_iso (comparisonSquare F G X B a)
  constructor
  · intro hc
    letI : C.IsEquivalence := hc
    letI := e.mp (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_left R D
  · intro hd
    letI : D.IsEquivalence := hd
    letI := e.mpr (by infer_instance)
    exact CategoryTheory.Functor.isEquivalence_of_comp_right C E

section Stacks
variable {C : Type u} [Category.{u} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{u,u,w} (LocalizedContext W))
  (J : Pseudofunctor (LocallyDiscrete Iᵒᵖ)
    (DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A))
  (H : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{u,u})
  (B : DependentOriginationCompletion2.{u,u,w,u,u} (W := W) A)
  (c : P ⟶ legs (J.comp (completion2Forget (W := W) A).toPseudofunctor)
    (higherStackObjectVal (W := W) A B))

/-- Stack homs are represented by their underlying strong transformations. -/
def InternalUniversal : Prop :=
  ∀ Y : Pseudofunctor (LocallyDiscrete ((LocalizedContext W)ᵒᵖ)ᵒᵖ) Cat.{u,u},
    Y.IsStack A.generatedTopology →
    (internalComparison (J.comp (completion2Forget (W := W) A).toPseudofunctor) (higherStackObjectVal (W := W) A B) c Y).IsEquivalence

theorem preservesDiagram (hc : InternalUniversal W A J B c)
    (hd : ∀ Z : Cat.{u,u}, (homDiagram H Z).IsStack A.generatedTopology) :
    (realize (c ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) H (higherStackObjectVal (W := W) A B))).IsEquivalence :=
  (comparison_iff (J.comp (completion2Forget (W := W) A).toPseudofunctor) H (higherStackObjectVal (W := W) A B) c).mpr fun Z => hc _ (hd Z)

theorem preservesGroupoid (hc : InternalUniversal W A J B c)
    (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
    (hn : ∀ x, Nonempty (A.Index x)) :
    (realize (c ≫ imageLegs (J.comp (completion2Forget (W := W) A).toPseudofunctor) H (higherStackObjectVal (W := W) A B))).IsEquivalence :=
  preservesDiagram W A J H B c hc fun Z => isStackOfGroupoid A hi hn (homDiagram H Z)
end Stacks

section Physical
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)

theorem physicalDiagram {M : Type} [Category.{0} M]
    (J : Pseudofunctor (LocallyDiscrete Mᵒᵖ)
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas))
    (B : DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
    {Q : Pseudofunctor (LocallyDiscrete M) Cat.{0,0}}
    (c : Q ⟶ legs (J.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor)
      (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B))
    (hc : InternalUniversal physicalMarks localizedFaceAtlas J B c) :
    let H := (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift
    (realize (c ≫ imageLegs (J.comp (completion2Forget (W := physicalMarks) localizedFaceAtlas).toPseudofunctor) H (higherStackObjectVal (W := physicalMarks) localizedFaceAtlas B))).IsEquivalence := by
  exact preservesGroupoid _ _ J _ B c hc physicalIso physicalNonempty
end Physical
end
#print axioms reverseDiagramAssoc
#print axioms probes
#print axioms legs
#print axioms action
#print axioms exchange
#print axioms exchangeEquivalence
#print axioms imageLegs
#print axioms legIso
#print axioms legIsoStrong
#print axioms internalComparison
#print axioms comparisonSquare
#print axioms comparison_iff
#print axioms InternalUniversal
#print axioms preservesDiagram
#print axioms preservesGroupoid
#print axioms physicalDiagram
end KUOS.Architecture.DependentOriginationEtaV14
