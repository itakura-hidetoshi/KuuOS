import KUOS.Architecture.DependentOriginationEtaV7
import KUOS.Architecture.DependentOriginationEtaV6

/-!
# Essential surjectivity and equivalence on strong transformations

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Construct a transformation on the entire stack bicategory by realization on
the tensor of the nerve. Test its coherence on representable legs. Finally
transfer along the localization and variance reversal and specialize to C60.
-/
namespace KUOS.Architecture.DependentOriginationEtaV8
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
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 128000000
noncomputable section

section PostCoherence
universe uPost vPost wPost tPost
variable {D : Type uPost} [Bicategory.{wPost,vPost} D]
  (V : Pseudofunctor D Cat.{tPost,tPost}) {a b X Z : D}

/-- On a leg cell, postcomposition is compatible with the compositor. -/
theorem leftPost {p q : b ⟶ X} (s : p ⟶ q) (f : X ⟶ Z) (y : V.obj b) :
    (V.mapComp p f).hom.toNatTrans.app y ≫ (V.map f).toFunctor.map ((V.map₂ s).toNatTrans.app y) =
      (V.map₂ (s ▷ f)).toNatTrans.app y ≫ (V.mapComp q f).hom.toNatTrans.app y := by
  have e : (V.mapComp p f).hom ≫ V.map₂ s ▷ V.map f =
      V.map₂ (s ▷ f) ≫ (V.mapComp q f).hom := by
    simp only [V.map₂_whisker_right, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  exact congrArg (fun t => t.toNatTrans.app y) e

/-- The crossing after postcomposition includes the associator of the
three arrows in the source. The change of fibre r can be arbitrary. -/
theorem crossPost (g : a ⟶ b) (p : b ⟶ X) (f : X ⟶ Z)
    {x : V.obj a} {y : V.obj b} (r : (V.map g).toFunctor.obj x ⟶ y) :
    (V.mapComp (g ≫ p) f).hom.toNatTrans.app x ≫
      (V.map f).toFunctor.map ((V.mapComp g p).hom.toNatTrans.app x ≫ (V.map p).toFunctor.map r) =
    (V.map₂ (α_ g p f).hom).toNatTrans.app x ≫
      ((V.mapComp g (p ≫ f)).hom.toNatTrans.app x ≫ (V.map (p ≫ f)).toFunctor.map r) ≫
        (V.mapComp p f).hom.toNatTrans.app y := by
  have e := congrArg (fun t => t.toNatTrans.app x) (V.mapComp_assoc_left_hom g p f)
  change (V.mapComp (g ≫ p) f).hom.toNatTrans.app x ≫
      (V.map f).toFunctor.map ((V.mapComp g p).hom.toNatTrans.app x) =
    (V.map₂ (α_ g p f).hom).toNatTrans.app x ≫
      (V.mapComp g (p ≫ f)).hom.toNatTrans.app x ≫
      (V.mapComp p f).hom.toNatTrans.app ((V.map g).toFunctor.obj x) ≫ 𝟙 _ at e
  simp only [Category.comp_id] at e
  have h : (V.map (p ≫ f)).toFunctor.map r ≫ (V.mapComp p f).hom.toNatTrans.app y =
      (V.mapComp p f).hom.toNatTrans.app ((V.map g).toFunctor.obj x) ≫
      (V.map f).toFunctor.map ((V.map p).toFunctor.map r) :=
    (V.mapComp p f).hom.toNatTrans.naturality r
  rw [(V.map f).toFunctor.map_comp, ← Category.assoc, e]
  simp only [Category.assoc, h]

end PostCoherence

section LegAction
universe uLA vLA wLA uLD vLD wLD uLT
variable {I : Type uLA} [Bicategory.{wLA,vLA} I]
  {D : Type uLD} [Bicategory.{wLD,vLD} D]
  (Y : Pseudofunctor I D) (U : Pseudofunctor I Cat.{uLT,uLT})
  (V : Pseudofunctor D Cat.{uLT,uLT})
  (b : U ⟶ Y.comp V)
  (X : D)

/-- Evaluate a diagram at every leg, retaining the action on all two-cells. -/
def legAction (i : I) : (Y.obj i ⟶ X) ⥤ (U.obj i ⥤ V.obj X) where
  obj p := (b.app i).toFunctor ⋙ (V.map p).toFunctor
  map τ := CategoryTheory.Functor.whiskerLeft (b.app i).toFunctor (V.map₂ τ).toNatTrans
  map_id p :=
    congrArg (fun m => CategoryTheory.Functor.whiskerLeft (b.app i).toFunctor m.toNatTrans)
      (V.map₂_id p)
  map_comp τ σ :=
    congrArg (fun m => CategoryTheory.Functor.whiskerLeft (b.app i).toFunctor m.toNatTrans)
      (V.map₂_comp τ σ)

/-- Change of leg. The inverse constraint of b is required by the
orientation of the tensor crossing. -/
def legChange {i j : I} (f : i ⟶ j) (p : Y.obj j ⟶ X) :
    (legAction Y U V b X i).obj (Y.map f ≫ p) ≅
      (U.map f).toFunctor ⋙ (legAction Y U V b X j).obj p :=
  CategoryTheory.Functor.isoWhiskerLeft (b.app i).toFunctor
      (Cat.Hom.toNatIso (V.mapComp (Y.map f) p)) ≪≫
    CategoryTheory.Functor.isoWhiskerRight (Cat.Hom.toNatIso (b.naturality f)).symm
      (V.map p).toFunctor

def legSquare {i j : I} (f : i ⟶ j) :
    Bicategory.precomp X (Y.map f) ⋙ legAction Y U V b X i ≅
      legAction Y U V b X j ⋙
        (CategoryTheory.Functor.whiskeringLeft (U.obj i) (U.obj j) (V.obj X)).obj
          (U.map f).toFunctor := by
  refine NatIso.ofComponents (legChange Y U V b X f) ?_
  intro p q τ
  apply NatTrans.ext
  funext y
  let t := (b.app i).toFunctor.obj y
  let d := (b.naturality f).inv.toNatTrans.app y
  have e : (V.map₂ (Y.map f ◁ τ)).toNatTrans.app t ≫
      (V.mapComp (Y.map f) q).hom.toNatTrans.app t =
      (V.mapComp (Y.map f) p).hom.toNatTrans.app t ≫
        (V.map₂ τ).toNatTrans.app ((V.map (Y.map f)).toFunctor.obj t) :=
    congrArg (fun v => v.toNatTrans.app t) (V.toOplax.mapComp_naturality_right (Y.map f) τ)
  change (V.map₂ (Y.map f ◁ τ)).toNatTrans.app t ≫
      (V.mapComp (Y.map f) q).hom.toNatTrans.app t ≫ (V.map q).toFunctor.map d =
    ((V.mapComp (Y.map f) p).hom.toNatTrans.app t ≫ (V.map p).toFunctor.map d) ≫
      (V.map₂ τ).toNatTrans.app ((b.app j).toFunctor.obj ((U.map f).toFunctor.obj y))
  rw [← Category.assoc, e, Category.assoc, Category.assoc]
  exact congrArg (fun v => (V.mapComp (Y.map f) p).hom.toNatTrans.app t ≫ v)
    ((V.map₂ τ).toNatTrans.naturality d).symm

/-- Unit constraint for the input, evaluated in the orientation used by a cone. -/
theorem legInputUnit (i : I) (y : U.obj i) :
    (b.naturality (𝟙 i)).inv.toNatTrans.app y ≫
        (b.app i).toFunctor.map ((U.mapId i).hom.toNatTrans.app y) =
      (V.map₂ (Y.mapId i).hom).toNatTrans.app ((b.app i).toFunctor.obj y) ≫
        (V.mapId (Y.obj i)).hom.toNatTrans.app ((b.app i).toFunctor.obj y) := by
  let t := (b.app i).toFunctor.obj y
  have e := congrArg (fun m => m.toNatTrans.app y) (b.naturality_id i)
  change (b.naturality (𝟙 i)).hom.toNatTrans.app y ≫
      (V.map₂ (Y.mapId i).hom).toNatTrans.app t ≫
        (V.mapId (Y.obj i)).hom.toNatTrans.app t =
    (b.app i).toFunctor.map ((U.mapId i).hom.toNatTrans.app y) ≫ 𝟙 _ ≫ 𝟙 _ at e
  simp only [Category.comp_id] at e
  exact reverseUnitSquare ((Cat.Hom.toNatIso (b.naturality (𝟙 i))).app y)
    ((b.app i).toFunctor.map ((U.mapId i).hom.toNatTrans.app y))
    ((V.map₂ (Y.mapId i).hom).toNatTrans.app t ≫
      (V.mapId (Y.obj i)).hom.toNatTrans.app t) e

/-- The source compositor acts on the two successive inverse constraints. -/
theorem legInputComp {i j k : I} (f : i ⟶ j) (g : j ⟶ k) (y : U.obj i) :
    (b.naturality (f ≫ g)).inv.toNatTrans.app y ≫
        (b.app k).toFunctor.map ((U.mapComp f g).hom.toNatTrans.app y) =
      ((V.map₂ (Y.mapComp f g).hom).toNatTrans.app ((b.app i).toFunctor.obj y) ≫
        (V.mapComp (Y.map f) (Y.map g)).hom.toNatTrans.app ((b.app i).toFunctor.obj y)) ≫
      (V.map (Y.map g)).toFunctor.map ((b.naturality f).inv.toNatTrans.app y) ≫
        (b.naturality g).inv.toNatTrans.app ((U.map f).toFunctor.obj y) := by
  let t := (b.app i).toFunctor.obj y
  let z := (U.map f).toFunctor.obj y
  let r := (V.map₂ (Y.mapComp f g).hom).toNatTrans.app t ≫
    (V.mapComp (Y.map f) (Y.map g)).hom.toNatTrans.app t
  let v := (b.app k).toFunctor.map ((U.mapComp f g).hom.toNatTrans.app y)
  have e := congrArg (fun m => m.toNatTrans.app y) (b.naturality_comp f g)
  change (b.naturality (f ≫ g)).hom.toNatTrans.app y ≫ r =
    v ≫ 𝟙 _ ≫ (b.naturality g).hom.toNatTrans.app z ≫ 𝟙 _ ≫
      (V.map (Y.map g)).toFunctor.map ((b.naturality f).hom.toNatTrans.app y) ≫ 𝟙 _ at e
  simp only [Category.id_comp, Category.comp_id] at e
  exact reverseCompositeSquare ((Cat.Hom.toNatIso (b.naturality (f ≫ g))).app y)
    ((Cat.Hom.toNatIso (b.naturality g)).app z)
    ((V.map (Y.map g)).toFunctor.mapIso ((Cat.Hom.toNatIso (b.naturality f)).app y)) v r e

theorem legConeUnit (i : I) (p : Y.obj i ⟶ X) (y : U.obj i) :
    (legChange Y U V b X (𝟙 i) p).hom.app y ≫
      (V.map p).toFunctor.map ((b.app i).toFunctor.map ((U.mapId i).hom.toNatTrans.app y)) =
    (V.map₂ ((Y.mapId i).hom ▷ p ≫ (λ_ p).hom)).toNatTrans.app ((b.app i).toFunctor.obj y) := by
  let t := (b.app i).toFunctor.obj y
  let F := (V.map p).toFunctor
  have e := leftPost V (Y.mapId i).hom p t
  have l := congrArg (fun m => m.toNatTrans.app t) (V.map₂_left_unitor p)
  change (V.map₂ (λ_ p).hom).toNatTrans.app t =
    (V.mapComp (𝟙 (Y.obj i)) p).hom.toNatTrans.app t ≫
      F.map ((V.mapId (Y.obj i)).hom.toNatTrans.app t) ≫ 𝟙 _ at l
  rw [Category.comp_id] at l
  rw [V.map₂_comp]
  change ((V.mapComp (Y.map (𝟙 i)) p).hom.toNatTrans.app t ≫
      F.map ((b.naturality (𝟙 i)).inv.toNatTrans.app y)) ≫
        F.map ((b.app i).toFunctor.map ((U.mapId i).hom.toNatTrans.app y)) =
      (V.map₂ ((Y.mapId i).hom ▷ p)).toNatTrans.app t ≫ (V.map₂ (λ_ p).hom).toNatTrans.app t
  rw [Category.assoc, ← F.map_comp, legInputUnit Y U V b i y, F.map_comp, l,
    ← Category.assoc, e, Category.assoc]

theorem legConeComp {i j k : I} (f : i ⟶ j) (g : j ⟶ k)
    (p : Y.obj k ⟶ X) (y : U.obj i) :
    (legChange Y U V b X (f ≫ g) p).hom.app y ≫
      (V.map p).toFunctor.map ((b.app k).toFunctor.map ((U.mapComp f g).hom.toNatTrans.app y)) =
    (V.map₂ ((Y.mapComp f g).hom ▷ p ≫ (α_ (Y.map f) (Y.map g) p).hom)).toNatTrans.app
        ((b.app i).toFunctor.obj y) ≫
      (legChange Y U V b X f (Y.map g ≫ p)).hom.app y ≫
        (legChange Y U V b X g p).hom.app ((U.map f).toFunctor.obj y) := by
  let t := (b.app i).toFunctor.obj y
  let F := (V.map p).toFunctor
  let a := Y.map f
  let c := Y.map g
  let d := (b.naturality f).inv.toNatTrans.app y
  let e := (b.naturality g).inv.toNatTrans.app ((U.map f).toFunctor.obj y)
  have h := leftPost V (Y.mapComp f g).hom p t
  have l := crossPost V a c p (x := t)
    (y := (b.app j).toFunctor.obj ((U.map f).toFunctor.obj y)) d
  rw [(V.map p).toFunctor.map_comp] at l
  rw [V.map₂_comp]
  change ((V.mapComp (Y.map (f ≫ g)) p).hom.toNatTrans.app t ≫
      F.map ((b.naturality (f ≫ g)).inv.toNatTrans.app y)) ≫
        F.map ((b.app k).toFunctor.map ((U.mapComp f g).hom.toNatTrans.app y)) =
    ((V.map₂ ((Y.mapComp f g).hom ▷ p)).toNatTrans.app t ≫
      (V.map₂ (α_ a c p).hom).toNatTrans.app t) ≫
      ((V.mapComp a (c ≫ p)).hom.toNatTrans.app t ≫ (V.map (c ≫ p)).toFunctor.map d) ≫
        (V.mapComp c p).hom.toNatTrans.app ((b.app j).toFunctor.obj ((U.map f).toFunctor.obj y)) ≫
          F.map e
  rw [Category.assoc, ← F.map_comp, legInputComp Y U V b f g y]
  simp only [F.map_comp, Category.assoc]
  conv_lhs =>
    rw [← Category.assoc, h, Category.assoc,
      ← Category.assoc (F.map ((V.mapComp a c).hom.toNatTrans.app t)),
      ← Category.assoc ((V.mapComp (a ≫ c) p).hom.toNatTrans.app t), l]
  simp only [Category.assoc]
  rfl

end LegAction

section WeightedLegCone
universe uLC wLC
variable {C : Type uLC} [Category.{uLC} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uLC,uLC,wLC} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uLC,uLC})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC}
    (W := W) A) Cat.{uLC,uLC})
  (b : indexedDiagram W G ⟶ (stackYoneda W A h).comp V)
  (X : DependentOriginationCompletion2.{uLC,uLC,wLC,uLC,uLC} (W := W) A)

/-- The input determines a pseudocone on all represented legs of the stack. -/
def legCone : localizedNerve W A h X ⟶ homDiagram G (V.obj X) where
  app a := (legAction (stackYoneda W A h) (indexedDiagram W G) V b X ⟨a.as.unop⟩).toCatHom
  naturality f := Cat.Hom.isoMk
    (legSquare (stackYoneda W A h) (indexedDiagram W G) V b X f.as.unop.toLoc)
  naturality_naturality {a c f g} τ := by
    obtain rfl := LocallyDiscrete.eq_of_hom τ
    rw [show τ = 𝟙 f from Subsingleton.elim _ _, (localizedNerve W A h X).map₂_id,
      (homDiagram G (V.obj X)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    apply NatTrans.ext
    funext y
    let Y := stackYoneda W A h
    let i := LocallyDiscrete.mk a.as.unop
    let q : Y.obj i ⟶ X := p
    let t : G.obj ⟨op a.as⟩ := y
    have e := legConeUnit Y (indexedDiagram W G) V b X i q t
    rw [indexedDiagram_mapId W G i] at e
    change (legChange Y (indexedDiagram W G) V b X (𝟙 i) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app i).toFunctor.map
          ((G.mapId ⟨op a.as⟩).hom.toNatTrans.app t)) =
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
    let Y := stackYoneda W A h
    let U := indexedDiagram W G
    let i := LocallyDiscrete.mk d.as.unop
    let k := LocallyDiscrete.mk a.as.unop
    let u := g.as.unop.toLoc
    let v := f.as.unop.toLoc
    let q : Y.obj k ⟶ X := p
    let t : G.obj ⟨op d.as⟩ := y
    have e := legConeComp Y (indexedDiagram W G) V b X u v q t
    rw [indexedDiagram_mapComp W G u v] at e
    change (legChange Y U V b X (u ≫ v) q).hom.app t ≫
        (V.map q).toFunctor.map ((b.app k).toFunctor.map
          ((G.mapComp (homOp g) (homOp f)).hom.toNatTrans.app t)) =
      (V.map₂ ((Y.mapComp u v).hom ▷ q ≫ (α_ (Y.map u) (Y.map v) q).hom)).toNatTrans.app
        ((b.app i).toFunctor.obj t) ≫ 𝟙 _ ≫
      (legChange Y U V b X u (Y.map v ≫ q)).hom.app t ≫ 𝟙 _ ≫
        (legChange Y U V b X v q).hom.app ((U.map u).toFunctor.obj t) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact e

end WeightedLegCone

section GlobalStrong
universe uGsb vGsb wGsb uGsd vGsd wGsd uGst
variable {B : Type uGsb} [Bicategory.{wGsb,vGsb} B]
  {D : Type uGsd} [Bicategory.{wGsd,vGsd} D]

variable (P : Pseudofunctor D Cat.{uGst,uGst}) {M X Z T : D}

/-- Pointwise whiskering equation for a cell following a leg. -/
theorem strongCompCell (p : M ⟶ X) {f g : X ⟶ Z} (s : f ⟶ g) (y : P.obj M) :
    (P.mapComp p f).hom.toNatTrans.app y ≫
        (P.map₂ s).toNatTrans.app ((P.map p).toFunctor.obj y) =
      (P.map₂ (p ◁ s)).toNatTrans.app y ≫ (P.mapComp p g).hom.toNatTrans.app y := by
  have t : (P.mapComp p f).hom ≫ P.map p ◁ P.map₂ s =
      P.map₂ (p ◁ s) ≫ (P.mapComp p g).hom := by
    simp only [P.map₂_whisker_left, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  exact congrArg (fun v => v.toNatTrans.app y) t

theorem strongCompId (p : M ⟶ X) (y : P.obj M) :
    (P.mapComp p (𝟙 X)).hom.toNatTrans.app y ≫
        (P.mapId X).hom.toNatTrans.app ((P.map p).toFunctor.obj y) =
      (P.map₂ (ρ_ p).hom).toNatTrans.app y := by
  have t := congrArg (fun v => v.toNatTrans.app y) (P.map₂_right_unitor p)
  change (P.map₂ (ρ_ p).hom).toNatTrans.app y =
    (P.mapComp p (𝟙 X)).hom.toNatTrans.app y ≫
      (P.mapId X).hom.toNatTrans.app ((P.map p).toFunctor.obj y) ≫ 𝟙 _ at t
  rw [Category.comp_id] at t
  exact t.symm

theorem strongCompAssoc (p : M ⟶ X) (f : X ⟶ Z) (g : Z ⟶ T) (y : P.obj M) :
    (P.mapComp p (f ≫ g)).hom.toNatTrans.app y ≫
        (P.mapComp f g).hom.toNatTrans.app ((P.map p).toFunctor.obj y) =
      (P.map₂ (α_ p f g).inv).toNatTrans.app y ≫
        (P.mapComp (p ≫ f) g).hom.toNatTrans.app y ≫
          (P.map g).toFunctor.map ((P.mapComp p f).hom.toNatTrans.app y) := by
  have t := congrArg (fun v => v.toNatTrans.app y) (P.mapComp_assoc_right_hom p f g)
  change (P.mapComp p (f ≫ g)).hom.toNatTrans.app y ≫
      (P.mapComp f g).hom.toNatTrans.app ((P.map p).toFunctor.obj y) =
    (P.map₂ (α_ p f g).inv).toNatTrans.app y ≫
      (P.mapComp (p ≫ f) g).hom.toNatTrans.app y ≫
        (P.map g).toFunctor.map ((P.mapComp p f).hom.toNatTrans.app y) ≫ 𝟙 _ at t
  rw [Category.comp_id] at t
  exact t

/-- The three strong transformation axioms follow from the equations on legs.
We test them using v6 joint detection. In the composite, the associator in
the probe category acts on the two differently parenthesised legs. -/
def globalStrong (K : Pseudofunctor B D) {U V : Pseudofunctor D Cat.{uGst,uGst}}
    (γ : K.comp U ⟶ K.comp V) (F : ∀ X : D, U.obj X ⟶ V.obj X)
    (c : ∀ {b : B} {X : D} (p : K.obj b ⟶ X), U.map p ≫ F X ≅ γ.app b ≫ V.map p)
    (θ : ∀ {X Z : D} (f : X ⟶ Z), U.map f ≫ F Z ≅ F X ≫ V.map f)
    (cover : LegsCover K U)
    (hc : ∀ {b : B} {X : D} {p q : K.obj b ⟶ X} (s : p ⟶ q) (y : U.obj (K.obj b)),
      (F X).toFunctor.map ((U.map₂ s).toNatTrans.app y) ≫ (c q).hom.toNatTrans.app y =
        (c p).hom.toNatTrans.app y ≫ (V.map₂ s).toNatTrans.app ((γ.app b).toFunctor.obj y))
    (ht : ∀ {b : B} {X Z : D} (p : K.obj b ⟶ X) (f : X ⟶ Z) (y : U.obj (K.obj b)),
      (F Z).toFunctor.map ((U.mapComp p f).hom.toNatTrans.app y) ≫
        (θ f).hom.toNatTrans.app ((U.map p).toFunctor.obj y) ≫
          (V.map f).toFunctor.map ((c p).hom.toNatTrans.app y) =
      (c (p ≫ f)).hom.toNatTrans.app y ≫
        (V.mapComp p f).hom.toNatTrans.app ((γ.app b).toFunctor.obj y)) : U ⟶ V where
  app := F
  naturality f := θ f
  naturality_naturality {X Z f g} s := by
    apply legExt K cover (X := X)
    intro b p
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let x := (U.map p).toFunctor.obj y
    let v := (γ.app b).toFunctor.obj y
    change (F Z).toFunctor.map ((U.map₂ s).toNatTrans.app x) ≫
        (θ g).hom.toNatTrans.app x =
      (θ f).hom.toNatTrans.app x ≫ (V.map₂ s).toNatTrans.app ((F X).toFunctor.obj x)
    have h : (V.map₂ s).toNatTrans.app ((F X).toFunctor.obj x) ≫
          (V.map g).toFunctor.map ((c p).hom.toNatTrans.app y) =
        (V.map f).toFunctor.map ((c p).hom.toNatTrans.app y) ≫
          (V.map₂ s).toNatTrans.app ((V.map p).toFunctor.obj v) :=
      ((V.map₂ s).toNatTrans.naturality ((c p).hom.toNatTrans.app y)).symm
    letI : IsIso ((U.mapComp p f).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (U.mapComp p f)).app y).isIso_hom
    letI : IsIso ((c p).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (c p)).app y).isIso_hom
    apply (cancel_epi ((F Z).toFunctor.map ((U.mapComp p f).hom.toNatTrans.app y))).mp
    apply (cancel_mono ((V.map g).toFunctor.map ((c p).hom.toNatTrans.app y))).mp
    simp only [Category.assoc]
    conv_lhs =>
      rw [← Category.assoc, ← (F Z).toFunctor.map_comp, strongCompCell U p s y,
        (F Z).toFunctor.map_comp, Category.assoc, ht p g y,
        ← Category.assoc, hc (p ◁ s) y, Category.assoc, ← strongCompCell V p s v]
    rw [h, ← Category.assoc ((θ f).hom.toNatTrans.app x),
      ← Category.assoc ((F Z).toFunctor.map ((U.mapComp p f).hom.toNatTrans.app y)),
      ht p f y, Category.assoc]
  naturality_id X := by
    apply legExt K cover (X := X)
    intro b p
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let x := (U.map p).toFunctor.obj y
    let v := (γ.app b).toFunctor.obj y
    change (θ (𝟙 X)).hom.toNatTrans.app x ≫
        (V.mapId X).hom.toNatTrans.app ((F X).toFunctor.obj x) =
      (F X).toFunctor.map ((U.mapId X).hom.toNatTrans.app x) ≫ 𝟙 _ ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
    have h : (V.mapId X).hom.toNatTrans.app ((F X).toFunctor.obj x) ≫
          (c p).hom.toNatTrans.app y =
        (V.map (𝟙 X)).toFunctor.map ((c p).hom.toNatTrans.app y) ≫
          (V.mapId X).hom.toNatTrans.app ((V.map p).toFunctor.obj v) :=
      ((V.mapId X).hom.toNatTrans.naturality ((c p).hom.toNatTrans.app y)).symm
    letI : IsIso ((U.mapComp p (𝟙 X)).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (U.mapComp p (𝟙 X))).app y).isIso_hom
    letI : IsIso ((c p).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (c p)).app y).isIso_hom
    apply (cancel_epi ((F X).toFunctor.map ((U.mapComp p (𝟙 X)).hom.toNatTrans.app y))).mp
    apply (cancel_mono ((c p).hom.toNatTrans.app y)).mp
    conv_lhs =>
      rw [Category.assoc, Category.assoc, h, ← Category.assoc ((θ (𝟙 X)).hom.toNatTrans.app x),
        ← Category.assoc, ht p (𝟙 X) y, Category.assoc, strongCompId V p v]
    rw [← (F X).toFunctor.map_comp, strongCompId U p y, hc (ρ_ p).hom y]
  naturality_comp {X Z T} f g := by
    apply legExt K cover (X := X)
    intro b p
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext y
    let x := (U.map p).toFunctor.obj y
    let v := (γ.app b).toFunctor.obj y
    change (θ (f ≫ g)).hom.toNatTrans.app x ≫
        (V.mapComp f g).hom.toNatTrans.app ((F X).toFunctor.obj x) =
      (F T).toFunctor.map ((U.mapComp f g).hom.toNatTrans.app x) ≫ 𝟙 _ ≫
        (θ g).hom.toNatTrans.app ((U.map f).toFunctor.obj x) ≫ 𝟙 _ ≫
          (V.map g).toFunctor.map ((θ f).hom.toNatTrans.app x) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    have h : (V.mapComp f g).hom.toNatTrans.app ((F X).toFunctor.obj x) ≫
          (V.map g).toFunctor.map ((V.map f).toFunctor.map ((c p).hom.toNatTrans.app y)) =
        (V.map (f ≫ g)).toFunctor.map ((c p).hom.toNatTrans.app y) ≫
          (V.mapComp f g).hom.toNatTrans.app ((V.map p).toFunctor.obj v) :=
      ((V.mapComp f g).hom.toNatTrans.naturality ((c p).hom.toNatTrans.app y)).symm
    have j : (F T).toFunctor.map ((U.map g).toFunctor.map
          ((U.mapComp p f).hom.toNatTrans.app y)) ≫
          (θ g).hom.toNatTrans.app ((U.map f).toFunctor.obj x) =
        (θ g).hom.toNatTrans.app ((U.map (p ≫ f)).toFunctor.obj y) ≫
          (V.map g).toFunctor.map ((F Z).toFunctor.map ((U.mapComp p f).hom.toNatTrans.app y)) :=
      (θ g).hom.toNatTrans.naturality ((U.mapComp p f).hom.toNatTrans.app y)
    letI : IsIso ((U.mapComp p (f ≫ g)).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (U.mapComp p (f ≫ g))).app y).isIso_hom
    letI : IsIso ((c p).hom.toNatTrans.app y) :=
      ((Cat.Hom.toNatIso (c p)).app y).isIso_hom
    apply (cancel_epi ((F T).toFunctor.map ((U.mapComp p (f ≫ g)).hom.toNatTrans.app y))).mp
    apply (cancel_mono ((V.map g).toFunctor.map
      ((V.map f).toFunctor.map ((c p).hom.toNatTrans.app y)))).mp
    simp only [Category.assoc]
    conv_lhs =>
      rw [h, ← Category.assoc ((θ (f ≫ g)).hom.toNatTrans.app x), ← Category.assoc,
        ht p (f ≫ g) y, Category.assoc, strongCompAssoc V p f g v]
    conv_rhs =>
      rw [← Category.assoc, ← (F T).toFunctor.map_comp, strongCompAssoc U p f g y,
        (F T).toFunctor.map_comp, (F T).toFunctor.map_comp, Category.assoc, Category.assoc,
        ← Category.assoc ((F T).toFunctor.map ((U.map g).toFunctor.map
          ((U.mapComp p f).hom.toNatTrans.app y))), j, Category.assoc,
        ← (V.map g).toFunctor.map_comp ((θ f).hom.toNatTrans.app x),
        ← (V.map g).toFunctor.map_comp, ht p f y, (V.map g).toFunctor.map_comp,
        ← Category.assoc ((θ g).hom.toNatTrans.app ((U.map (p ≫ f)).toFunctor.obj y)),
        ← Category.assoc ((F T).toFunctor.map ((U.mapComp (p ≫ f) g).hom.toNatTrans.app y)),
        ht (p ≫ f) g y, Category.assoc, ← Category.assoc, hc (α_ p f g).inv y]
    rw [Category.assoc]

end GlobalStrong

section ProbeRecovery
universe uRcb vRcb wRcb uRcd vRcd wRcd uRct
variable {B : Type uRcb} [Bicategory.{wRcb,vRcb} B]
  {D : Type uRcd} [Bicategory.{wRcd,vRcd} D]

theorem recoveryLeftUnit (P : Pseudofunctor D Cat.{uRct,uRct})
    {X Z : D} (f : X ⟶ Z) (y : P.obj X) :
    (P.map₂ (λ_ f).hom).toNatTrans.app y =
      (P.mapComp (𝟙 X) f).hom.toNatTrans.app y ≫
        (P.map f).toFunctor.map ((P.mapId X).hom.toNatTrans.app y) := by
  have e := congrArg (fun t => t.toNatTrans.app y) (P.map₂_left_unitor f)
  change (P.map₂ (λ_ f).hom).toNatTrans.app y =
      (P.mapComp (𝟙 X) f).hom.toNatTrans.app y ≫
        (P.map f).toFunctor.map ((P.mapId X).hom.toNatTrans.app y) ≫ 𝟙 _ at e
  rw [Category.comp_id] at e
  exact e

variable (K : Pseudofunctor B D) {U V : Pseudofunctor D Cat.{uRct,uRct}}
  (γ : K.comp U ⟶ K.comp V)
  (F : ∀ X : D, U.obj X ⟶ V.obj X)
  (c : ∀ {b : B} {X : D} (p : K.obj b ⟶ X),
    U.map p ≫ F X ≅ γ.app b ≫ V.map p)

/-- Evaluate on the identity leg, retaining both unit comparisons. -/
def recoveryAt (b : B) : F (K.obj b) ≅ γ.app b :=
  (λ_ (F (K.obj b))).symm ≪≫
    whiskerRightIso (U.mapId (K.obj b)).symm (F (K.obj b)) ≪≫
    c (𝟙 (K.obj b)) ≪≫
    whiskerLeftIso (γ.app b) (V.mapId (K.obj b)) ≪≫ ρ_ (γ.app b)

theorem recoveryAt_eq (b : B) (y : U.obj (K.obj b)) :
    (F (K.obj b)).toFunctor.map ((U.mapId (K.obj b)).hom.toNatTrans.app y) ≫
      (recoveryAt K γ F (@c) b).hom.toNatTrans.app y =
    (c (𝟙 (K.obj b))).hom.toNatTrans.app y ≫
      (V.mapId (K.obj b)).hom.toNatTrans.app ((γ.app b).toFunctor.obj y) := by
  let e := (F (K.obj b)).toFunctor.mapIso ((Cat.Hom.toNatIso (U.mapId (K.obj b))).app y)
  let d := (c (𝟙 (K.obj b))).hom.toNatTrans.app y
  let v := (V.mapId (K.obj b)).hom.toNatTrans.app ((γ.app b).toFunctor.obj y)
  change e.hom ≫ 𝟙 _ ≫ e.inv ≫ d ≫ v ≫ 𝟙 _ = d ≫ v
  rw [Category.id_comp, Iso.hom_inv_id_assoc, Category.comp_id]

variable (θ : ∀ {X Z : D} (f : X ⟶ Z), U.map f ≫ F Z ≅ F X ≫ V.map f)
  (cover : LegsCover K U)
  (hc : ∀ {b : B} {X : D} {p q : K.obj b ⟶ X} (s : p ⟶ q) (y : U.obj (K.obj b)),
    (F X).toFunctor.map ((U.map₂ s).toNatTrans.app y) ≫ (c q).hom.toNatTrans.app y =
      (c p).hom.toNatTrans.app y ≫ (V.map₂ s).toNatTrans.app ((γ.app b).toFunctor.obj y))
  (ht : ∀ {b : B} {X Z : D} (p : K.obj b ⟶ X) (f : X ⟶ Z) (y : U.obj (K.obj b)),
    (F Z).toFunctor.map ((U.mapComp p f).hom.toNatTrans.app y) ≫
      (θ f).hom.toNatTrans.app ((U.map p).toFunctor.obj y) ≫
      (V.map f).toFunctor.map ((c p).hom.toNatTrans.app y) =
    (c (p ≫ f)).hom.toNatTrans.app y ≫
      (V.mapComp p f).hom.toNatTrans.app ((γ.app b).toFunctor.obj y))
  (hp : ∀ {a b : B} {X : D} (u : a ⟶ b) (p : K.obj b ⟶ X) (y : U.obj (K.obj a)),
    (F X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) ≫
      (c p).hom.toNatTrans.app ((U.map (K.map u)).toFunctor.obj y) ≫
      (V.map p).toFunctor.map ((γ.naturality u).hom.toNatTrans.app y) =
    (c (K.map u ≫ p)).hom.toNatTrans.app y ≫
      (V.mapComp (K.map u) p).hom.toNatTrans.app ((γ.app a).toFunctor.obj y))

include hc ht in
/-- Postcomposition with a general leg recovers its prescribed comparison. -/
theorem recoveryPost {a : B} {Z : D} (f : K.obj a ⟶ Z) (y : U.obj (K.obj a)) :
    (θ f).hom.toNatTrans.app y ≫
      (V.map f).toFunctor.map ((recoveryAt K γ F (@c) a).hom.toNatTrans.app y) =
    (c f).hom.toNatTrans.app y := by
  let k := (U.mapId (K.obj a)).hom.toNatTrans.app y
  have hn : (F Z).toFunctor.map ((U.map f).toFunctor.map k) ≫
      (θ f).hom.toNatTrans.app y =
      (θ f).hom.toNatTrans.app ((U.map (𝟙 (K.obj a))).toFunctor.obj y) ≫
        (V.map f).toFunctor.map ((F (K.obj a)).toFunctor.map k) :=
    (θ f).hom.toNatTrans.naturality k
  let e := (F Z).toFunctor.mapIso ((Cat.Hom.toNatIso (U.map₂Iso (λ_ f))).app y)
  apply (cancel_epi e.hom).mp
  change (F Z).toFunctor.map ((U.map₂ (λ_ f).hom).toNatTrans.app y) ≫
      (θ f).hom.toNatTrans.app y ≫
      (V.map f).toFunctor.map ((recoveryAt K γ F (@c) a).hom.toNatTrans.app y) =
    (F Z).toFunctor.map ((U.map₂ (λ_ f).hom).toNatTrans.app y) ≫ (c f).hom.toNatTrans.app y
  rw [hc (λ_ f).hom y, recoveryLeftUnit U, recoveryLeftUnit V,
    (F Z).toFunctor.map_comp, Category.assoc]
  conv_lhs =>
    rw [← Category.assoc _ ((θ f).hom.toNatTrans.app y), hn,
      Category.assoc ((θ f).hom.toNatTrans.app ((U.map (𝟙 (K.obj a))).toFunctor.obj y)), ← (V.map f).toFunctor.map_comp,
      recoveryAt_eq K γ F (@c) a y, (V.map f).toFunctor.map_comp]
  conv_rhs =>
    rw [← Category.assoc, ← ht (𝟙 (K.obj a)) f y]
  simp only [Category.assoc]

include hc hp in
/-- Changing the probe and then using the identity leg gives the same
comparison, with the input naturality isomorphism on the other side. -/
theorem recoveryPre {a b : B} (u : a ⟶ b) (y : U.obj (K.obj a)) :
    (recoveryAt K γ F (@c) b).hom.toNatTrans.app ((U.map (K.map u)).toFunctor.obj y) ≫
      (γ.naturality u).hom.toNatTrans.app y =
    (c (K.map u)).hom.toNatTrans.app y := by
  let f := K.map u
  let z := (U.map f).toFunctor.obj y
  have hn : (V.map (𝟙 (K.obj b))).toFunctor.map ((γ.naturality u).hom.toNatTrans.app y) ≫
        (V.mapId (K.obj b)).hom.toNatTrans.app ((V.map f).toFunctor.obj ((γ.app a).toFunctor.obj y)) =
      (V.mapId (K.obj b)).hom.toNatTrans.app ((γ.app b).toFunctor.obj z) ≫
        (γ.naturality u).hom.toNatTrans.app y :=
    (V.mapId (K.obj b)).hom.toNatTrans.naturality ((γ.naturality u).hom.toNatTrans.app y)
  let e := (F (K.obj b)).toFunctor.mapIso ((Cat.Hom.toNatIso (U.map₂Iso (ρ_ f))).app y)
  apply (cancel_epi e.hom).mp
  change (F (K.obj b)).toFunctor.map ((U.map₂ (ρ_ f).hom).toNatTrans.app y) ≫
      (recoveryAt K γ F (@c) b).hom.toNatTrans.app z ≫ (γ.naturality u).hom.toNatTrans.app y =
    (F (K.obj b)).toFunctor.map ((U.map₂ (ρ_ f).hom).toNatTrans.app y) ≫
      (c f).hom.toNatTrans.app y
  rw [hc (ρ_ f).hom y, ← strongCompId U, ← strongCompId V,
    (F (K.obj b)).toFunctor.map_comp, Category.assoc]
  conv_lhs =>
    rw [← Category.assoc _ ((recoveryAt K γ F (@c) b).hom.toNatTrans.app z),
      recoveryAt_eq K γ F (@c) b z, Category.assoc ((c (𝟙 (K.obj b))).hom.toNatTrans.app z), ← hn]
  conv_rhs =>
    rw [← Category.assoc, ← hp u (𝟙 (K.obj b)) y]
  simp only [Category.assoc]
  rfl

/-- The restriction of the assembled strong transformation is isomorphic
to the input. The two unitor computations meet at the same leg. -/
def recoverGlobal :
    (probeRestriction K U V).obj (globalStrong K γ F (@c) (@θ) cover (@hc) (@ht)) ≅ γ := by
  refine Pseudofunctor.StrongTrans.isoMk (recoveryAt K γ F (@c)) ?_
  intro a b u
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext y
  exact (recoveryPre K γ F (@c) (@hc) (@hp) u y).trans
    (recoveryPost K γ F (@c) (@θ) (@hc) (@ht) (K.map u) y).symm

end ProbeRecovery

section WholeLeg
universe uPb vPb wPb uPd vPd wPd uPt

/-- It suffices to compare the components on the image of an equivalence. -/
theorem componentExtAlong {A B C : Cat.{uPt,uPt}} (i : A ⟶ B)
    (he : i.toFunctor.IsEquivalence) {F G : B ⟶ C} (m n : F ⟶ G)
    (h : ∀ y : A, m.toNatTrans.app (i.toFunctor.obj y) =
      n.toNatTrans.app (i.toFunctor.obj y)) (x : B) :
    m.toNatTrans.app x = n.toNatTrans.app x := by
  letI : i.toFunctor.IsEquivalence := he
  let R := (CategoryTheory.Functor.whiskeringLeft A B C).obj i.toFunctor
  have eq : m.toNatTrans = n.toNatTrans := by
    apply R.map_injective
    apply NatTrans.ext
    funext y
    exact h y
  exact NatTrans.congr_app eq x

/-- Cancel the final change of fibre and move the input naturality
isomorphism back to the left side of the square. -/
theorem finishPreSquare {T : Type uPt} [Category.{uPt} T]
    {a b c d e f : T} (m : a ⟶ b) (n : b ⟶ c) (l : a ⟶ d) (q : d ⟶ e)
    (i : c ≅ e) (j : c ≅ f)
    (h : m ≫ n ≫ j.hom = l ≫ q ≫ i.inv ≫ j.hom) :
    m ≫ n ≫ i.hom = l ≫ q := by
  apply (cancel_mono i.inv).mp
  apply (cancel_mono j.hom).mp
  simp only [Category.assoc, Iso.hom_inv_id_assoc]
  exact h

variable {B : Type uPb} [Bicategory.{wPb,vPb} B]
  {D : Type uPd} [Bicategory.{wPd,vPd} D]
  (K : Pseudofunctor B D) {U V : Pseudofunctor D Cat.{uPt,uPt}}
  (γ : K.comp U ⟶ K.comp V)
  (F : ∀ X : D, U.obj X ⟶ V.obj X)
  (c : ∀ {b : B} {X : D} (p : K.obj b ⟶ X), U.map p ≫ F X ≅ γ.app b ≫ V.map p)
  {G : Pseudofunctor B Cat.{uPt,uPt}} (i : G ⟶ K.comp U)

theorem inputInvAt {a b : B} (u : a ⟶ b) (y : G.obj a) :
    ((i ≫ γ).naturality u).inv.toNatTrans.app y =
      (γ.naturality u).inv.toNatTrans.app ((i.app a).toFunctor.obj y) ≫
        (γ.app b).toFunctor.map ((i.naturality u).inv.toNatTrans.app y) := by
  let r := (γ.naturality u).inv.toNatTrans.app ((i.app a).toFunctor.obj y)
  let s := (γ.app b).toFunctor.map ((i.naturality u).inv.toNatTrans.app y)
  change (((𝟙 _ ≫ r) ≫ 𝟙 _) ≫ s) ≫ 𝟙 _ = r ≫ s
  simp only [Category.id_comp, Category.comp_id]

/-- The square on all legs follows from its value on the co-Yoneda
inclusions. This argument only needs pointwise equivalence of i. -/
theorem wholeLegPre (he : ∀ a, (i.app a).toFunctor.IsEquivalence)
    (h : ∀ {a b : B} {X : D} (u : a ⟶ b) (p : K.obj b ⟶ X) (y : G.obj a),
      (F X).toFunctor.map
          ((U.mapComp (K.map u) p).hom.toNatTrans.app ((i.app a).toFunctor.obj y) ≫
            (U.map p).toFunctor.map ((i.naturality u).inv.toNatTrans.app y)) ≫
        (c p).hom.toNatTrans.app ((i.app b).toFunctor.obj ((G.map u).toFunctor.obj y)) =
      (c (K.map u ≫ p)).hom.toNatTrans.app ((i.app a).toFunctor.obj y) ≫
        (V.mapComp (K.map u) p).hom.toNatTrans.app (((i ≫ γ).app a).toFunctor.obj y) ≫
        (V.map p).toFunctor.map (((i ≫ γ).naturality u).inv.toNatTrans.app y))
    {a b : B} {X : D} (u : a ⟶ b) (p : K.obj b ⟶ X) (y : U.obj (K.obj a)) :
    (F X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app y) ≫
      (c p).hom.toNatTrans.app ((U.map (K.map u)).toFunctor.obj y) ≫
      (V.map p).toFunctor.map ((γ.naturality u).hom.toNatTrans.app y) =
    (c (K.map u ≫ p)).hom.toNatTrans.app y ≫
      (V.mapComp (K.map u) p).hom.toNatTrans.app ((γ.app a).toFunctor.obj y) := by
  let l : U.map (K.map u ≫ p) ≫ F X ⟶ γ.app a ≫ V.map (K.map u) ≫ V.map p :=
    (U.mapComp (K.map u) p).hom ▷ F X ≫
      U.map (K.map u) ◁ (c p).hom ≫ (γ.naturality u).hom ▷ V.map p
  let r : U.map (K.map u ≫ p) ≫ F X ⟶ γ.app a ≫ V.map (K.map u) ≫ V.map p :=
    (c (K.map u ≫ p)).hom ≫ γ.app a ◁ (V.mapComp (K.map u) p).hom
  refine componentExtAlong (i.app a) (he a) l r ?_ y
  intro z
  let x := (i.app a).toFunctor.obj z
  let t := (Cat.Hom.toNatIso (i.naturality u)).symm.app z
  let e := (V.map p).toFunctor.mapIso ((Cat.Hom.toNatIso (γ.naturality u)).app x)
  let j := (V.map p).toFunctor.mapIso ((γ.app b).toFunctor.mapIso t)
  refine finishPreSquare
    ((F X).toFunctor.map ((U.mapComp (K.map u) p).hom.toNatTrans.app x))
    ((c p).hom.toNatTrans.app ((U.map (K.map u)).toFunctor.obj x))
    ((c (K.map u ≫ p)).hom.toNatTrans.app x)
    ((V.mapComp (K.map u) p).hom.toNatTrans.app ((γ.app a).toFunctor.obj x)) e j ?_
  have nat : (F X).toFunctor.map ((U.map p).toFunctor.map t.hom) ≫
      (c p).hom.toNatTrans.app ((i.app b).toFunctor.obj ((G.map u).toFunctor.obj z)) =
      (c p).hom.toNatTrans.app ((U.map (K.map u)).toFunctor.obj x) ≫ j.hom :=
    (c p).hom.toNatTrans.naturality t.hom
  have hz := h u p z
  rw [(F X).toFunctor.map_comp, Category.assoc, inputInvAt K γ i u z,
    (V.map p).toFunctor.map_comp] at hz
  rw [← nat]
  exact hz

end WholeLeg

section ProbeComposition
universe uPrA vPrA wPrA uPrB vPrB wPrB uPrD vPrD wPrD uPrT uPrI vPrI
variable {B : Type uPrB} [Bicategory.{wPrB,vPrB} B]
  {D : Type uPrD} [Bicategory.{wPrD,vPrD} D]

/-- Transport essential surjectivity across equal boundary diagrams.
The two actual components of a strong transformation must agree, including
the naturality isomorphism. The other fields are propositions. -/
theorem probeEssSurjCongr {I : Type uPrI} [Category.{vPrI} I]
    {P Q P' Q' : Pseudofunctor B Cat.{uPrT,uPrT}}
    (F : I ⥤ (P ⟶ Q)) (H : I ⥤ (P' ⟶ Q'))
    (hp : P = P') (hq : Q = Q')
    (ha : ∀ i, HEq (F.obj i).app (H.obj i).app)
    (hn : ∀ i, HEq (fun (x y : B) (f : x ⟶ y) => (F.obj i).naturality f)
                   (fun (x y : B) (f : x ⟶ y) => (H.obj i).naturality f)) :
    F.EssSurj ↔ H.EssSurj := by
  subst P'
  subst Q'
  have eq (i : I) : F.obj i = H.obj i := by
    have a := eq_of_heq (ha i)
    have n := hn i
    generalize F.obj i = s at a n ⊢
    generalize H.obj i = t at a n ⊢
    rcases s with ⟨s, p, _, _, _⟩
    rcases t with ⟨t, q, _, _, _⟩
    change s = t at a
    subst t
    have e := eq_of_heq n
    have v : @p = @q := by
      funext x y f
      exact congrFun (congrFun (congrFun e x) y) f
    subst q
    rfl
  constructor
  · rintro ⟨h⟩
    refine ⟨fun t => ?_⟩
    obtain ⟨i, e⟩ := h t
    refine ⟨i, ?_⟩
    rw [← eq i]
    exact e
  · rintro ⟨h⟩
    refine ⟨fun t => ?_⟩
    obtain ⟨i, e⟩ := h t
    refine ⟨i, ?_⟩
    rw [eq i]
    exact e

/-- Precomposition on hom categories associates up to the explicit
boundary equality of v5. -/
theorem probeEssSurjCompIff {A : Type uPrA} [Bicategory.{wPrA,vPrA} A]
    (K : Pseudofunctor A B) (L : Pseudofunctor B D)
    (U V : Pseudofunctor D Cat.{uPrT,uPrT}) :
    (probeRestriction (K.comp L) U V).EssSurj ↔
      (probeRestriction L U V ⋙ probeRestriction K (L.comp U) (L.comp V)).EssSurj :=
  probeEssSurjCongr (probeRestriction (K.comp L) U V)
    (probeRestriction L U V ⋙ probeRestriction K (L.comp U) (L.comp V))
    (pseudoAssocEq K L U) (pseudoAssocEq K L V)
    (fun _ => HEq.rfl) (fun _ => HEq.rfl)

theorem probeEssSurjComp {A : Type uPrA} [Bicategory.{wPrA,vPrA} A]
    (K : Pseudofunctor A B) (L : Pseudofunctor B D)
    (U V : Pseudofunctor D Cat.{uPrT,uPrT})
    (hK : (probeRestriction K (L.comp U) (L.comp V)).EssSurj)
    (hL : (probeRestriction L U V).EssSurj) :
    (probeRestriction (K.comp L) U V).EssSurj := by
  apply (probeEssSurjCompIff K L U V).mpr
  letI := hK
  letI := hL
  infer_instance

theorem probeIdBoundary (U : Pseudofunctor B Cat.{uPrT,uPrT}) :
    (Pseudofunctor.id B).comp U = U := by
  apply pseudoDataEq
  · rfl
  · apply heq_of_eq
    funext x
    apply Iso.ext
    change U.map₂ (𝟙 (𝟙 x)) ≫ (U.mapId x).hom = (U.mapId x).hom
    rw [U.map₂_id, Category.id_comp]
  · apply heq_of_eq
    funext x y z f g
    apply Iso.ext
    change U.map₂ (𝟙 (f ≫ g)) ≫ (U.mapComp f g).hom = (U.mapComp f g).hom
    rw [U.map₂_id, Category.id_comp]

theorem probeIdEssSurj (U V : Pseudofunctor B Cat.{uPrT,uPrT}) :
    (probeRestriction (Pseudofunctor.id B) U V).EssSurj := by
  apply (probeEssSurjCongr (probeRestriction (Pseudofunctor.id B) U V) (𝟭 (U ⟶ V))
    (probeIdBoundary U) (probeIdBoundary V) (fun _ => HEq.rfl) (fun _ => HEq.rfl)).mpr
  infer_instance

/-- A strict inverse on both sides at the diagram level suffices to lift
strong transformations. No identification of their coherence proofs is chosen. -/
theorem probeEssSurjInverse (K : Pseudofunctor B D) (L : Pseudofunctor D B)
    (hKL : K.comp L = Pseudofunctor.id B) (hLK : L.comp K = Pseudofunctor.id D)
    (U V : Pseudofunctor D Cat.{uPrT,uPrT}) : (probeRestriction K U V).EssSurj := by
  have back (P : Pseudofunctor D Cat.{uPrT,uPrT}) : L.comp (K.comp P) = P := by
    rw [← pseudoAssocEq, hLK, probeIdBoundary]
  have pair : (probeRestriction (K.comp L) (K.comp U) (K.comp V)).EssSurj := by
    rw [hKL]
    exact probeIdEssSurj _ _
  have surj := (probeEssSurjCompIff K L (K.comp U) (K.comp V)).mp pair
  have right : (probeRestriction K (L.comp (K.comp U)) (L.comp (K.comp V))).EssSurj := by
    refine ⟨fun t => ?_⟩
    rcases surj with ⟨lift⟩
    obtain ⟨s, e⟩ := lift t
    exact ⟨(probeRestriction L (K.comp U) (K.comp V)).obj s, e⟩
  rw [back U, back V] at right
  exact right

end ProbeComposition

section RawEssentialSurjectivity
open KUOS.DependentOriginationExactUniversalAmbientStrongTransExtensionV4_95
open KUOS.DependentOriginationExactUniversalAmbientStrongTransCoherentExtensionV5_08
universe uRE wRE
variable {C : Type uRE} [Category.{uRE} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uRE,uRE,wRE} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)

/-- Double inversion identifies both composites, including the arrows. -/
theorem reversalEssSurj
    (P R : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{uRE,uRE}) :
    (probeRestriction (undoDoubleOpposite ⋙ reverseFunctor hi).toPseudofunctor P R).EssSurj := by
  let d := undoDoubleOpposite ⋙ reverseFunctor hi
  let e := (reverseFunctor hi).op
  have de : d ⋙ e = 𝟭 (((LocalizedContext W)ᵒᵖ)ᵒᵖ) := by
    refine CategoryTheory.Functor.ext (F := d ⋙ e) (G := 𝟭 (((LocalizedContext W)ᵒᵖ)ᵒᵖ))
      (fun _ => rfl) ?_
    intro x y f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop.unop
    exact congrArg (fun k : x.unop.unop ⟶ y.unop.unop => k.op.op)
      (show inv (inv f.unop.unop) = f.unop.unop from IsIso.inv_inv)
  have ed : e ⋙ d = 𝟭 ((LocalizedContext W)ᵒᵖ) := by
    refine CategoryTheory.Functor.ext (F := e ⋙ d) (G := 𝟭 ((LocalizedContext W)ᵒᵖ))
      (fun _ => rfl) ?_
    intro x y f
    simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
    letI := hi f.unop
    exact congrArg (fun k : y.unop ⟶ x.unop => k.op)
      (show inv (inv f.unop) = f.unop from IsIso.inv_inv)
  refine probeEssSurjInverse d.toPseudofunctor e.toPseudofunctor ?_ ?_ P R
  · rw [ordinaryCompEq, de]
    apply discretePseudoEq
    rfl
  · rw [ordinaryCompEq, ed]
    apply discretePseudoEq
    rfl

/-- Extend through Q by the v5.08 construction and v4.95 restriction
isomorphism, then lift through the reversal of variance. -/
theorem presentationReversalEssSurj
    (P R : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ) Cat.{uRE,uRE}) :
    (probeRestriction (W.Q ⋙ reverseFunctor hi).toPseudofunctor P R).EssSurj := by
  let d := undoDoubleOpposite ⋙ reverseFunctor hi
  let F := d.toPseudofunctor.comp P
  let G := d.toPseudofunctor.comp R
  have h := higherLocalizedRestrictionHomFunctor_essSurj_of_extensionExists (W := W) F G
    (higherLocalizedCanonicalStrongTransExtensionExists (W := W) F G)
  have hQ : (probeRestriction (higherPresentationUnitFunctor W).toPseudofunctor F G).EssSurj := by
    refine ⟨fun t => ?_⟩
    rcases h with ⟨lift⟩
    obtain ⟨s, i⟩ := lift t
    exact ⟨s, i⟩
  have c := probeEssSurjComp (higherPresentationUnitFunctor W).toPseudofunctor
    d.toPseudofunctor P R hQ (reversalEssSurj W hi P R)
  rw [ordinaryCompEq] at c
  exact c

theorem etaEssSurjOfStackEssSurj
    (hn : ∀ x, Nonempty (A.Index x))
    (U V : Pseudofunctor
      (DependentOriginationCompletion2.{uRE,uRE,wRE,uRE,uRE} (W := W) A) Cat.{uRE,uRE})
    (hf : (probeRestriction (stackYoneda W A (groupoidDescent W A hi hn)) U V).EssSurj) :
    (probeRestriction (eta W A hi hn) U V).EssSurj :=
  probeEssSurjComp (W.Q ⋙ reverseFunctor hi).toPseudofunctor
    (stackYoneda W A (groupoidDescent W A hi hn)) U V
    (presentationReversalEssSurj W hi _ _) hf

end RawEssentialSurjectivity

section LiftComparison
universe uLc
variable {A B T : Cat.{uLc,uLc}} (E : CategoryTheory.Equivalence A B)
  (P Q : B ⟶ T) (e : E.functor ⋙ P.toFunctor ≅ E.functor ⋙ Q.toFunctor)

/-- Lift an isomorphism along an actual equivalence of indexing categories. -/
def liftIsoAlong : P ≅ Q :=
  Cat.Hom.isoMk (((CategoryTheory.Functor.whiskeringLeft A B T).obj E.functor).preimageIso
    (X := P.toFunctor) (Y := Q.toFunctor) e)

theorem liftIsoAlong_app (x : A) :
    (liftIsoAlong E P Q e).hom.toNatTrans.app (E.functor.obj x) = e.hom.app x := by
  let R := (CategoryTheory.Functor.whiskeringLeft A B T).obj E.functor
  exact NatTrans.congr_app (R.map_preimage (X := P.toFunctor) (Y := Q.toFunctor) e.hom) x

end LiftComparison

section ExtendOnNerve
universe uEx wEx
variable {C : Type uEx} [Category.{uEx} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uEx,uEx,wEx} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uEx,uEx})
  (V : Pseudofunctor (DependentOriginationCompletion2.{uEx,uEx,wEx,uEx,uEx} (W := W) A) Cat.{uEx,uEx})
  (b : indexedDiagram W G ⟶ (stackYoneda W A h).comp V)
  {X Z : (DependentOriginationCompletion2.{uEx,uEx,wEx,uEx,uEx} (W := W) A)}

/-- Postcomposition on the weight of the nerve. -/
def pushNerve (f : X ⟶ Z) : tensor (localizedNerve W A h X) G ⥤ tensor (localizedNerve W A h Z) G :=
  tensorLeftMap G ((densityAction W A h X Z).obj f)

/-- The realized cone is natural for postcomposition of its legs. -/
def postRealization (f : X ⟶ Z) :
    (pushNerve W A h G f) ⋙ (realize (legCone W A h G V b Z)) ≅ (realize (legCone W A h G V b X)) ⋙ (V.map f).toFunctor := by
  let H := (pushNerve W A h G f) ⋙ (realize (legCone W A h G V b Z))
  let J := (realize (legCone W A h G V b X)) ⋙ (V.map f).toFunctor
  let e : ∀ (a : LocallyDiscrete ((HigherLocalizedSite W)ᵒᵖ))
      (p : (localizedNerve W A h X).obj a) (y : G.obj ⟨op a.as⟩),
      H.obj (pt (localizedNerve W A h X) G a p y) ≅ J.obj (pt (localizedNerve W A h X) G a p y) :=
    fun a p y => (Cat.Hom.toNatIso (V.mapComp p f)).app
      ((b.app ⟨a.as.unop⟩).toFunctor.obj y)
  let m : H ⟶ J := by
    refine tensorNatural (localizedNerve W A h X) G (T := V.obj Z) H J
      (fun a p y => (e a p y).hom) ?_ ?_ ?_
    · intro a p q s y
      exact (leftPost V (p := p) (q := q) s f ((b.app ⟨a.as.unop⟩).toFunctor.obj y)).symm
    · intro a p y y' k
      exact (V.mapComp p f).hom.toNatTrans.naturality ((b.app ⟨a.as.unop⟩).toFunctor.map k)
    · intro a a' u p y
      let g := stackArrow W A h u.as.unop.unop
      let l := (b.naturality u.as.unop.toLoc).inv.toNatTrans.app y
      let T := (realize (legCone W A h G V b Z))
      let k := crossLeg (localizedNerve W A h X) G u p y
      have eq : H.map k =
          (V.map₂ (α_ g p f).hom).toNatTrans.app ((b.app ⟨a'.as.unop⟩).toFunctor.obj y) ≫
            (V.mapComp g (p ≫ f)).hom.toNatTrans.app ((b.app ⟨a'.as.unop⟩).toFunctor.obj y) ≫
              (V.map (p ≫ f)).toFunctor.map l := by
        change T.map ((tensorLeftMap G ((densityAction W A h X Z).obj f)).map
          (crossLeg (localizedNerve W A h X) G u p y)) = _
        rw [tensorLeftMap_cross, T.map_comp]
        rfl
      exact (congrArg (fun v => v ≫ (e a p ((G.map u.as.op.toLoc).toFunctor.obj y)).hom)
        eq).trans ((Category.assoc _ _ _).trans (crossPost V g p f l).symm)
  refine NatIso.ofComponents (fun t =>
    let s : Point (localizedNerve W A h X) G := t
    e s.a s.x s.y) ?_
  intro t t' k
  exact m.naturality k

/-- Evaluation of a postcomposed leg agrees with postcomposition of its
evaluation. The comparison has identity components, by the density square. -/
def pushEvaluation (f : X ⟶ Z) :
    (stackExtensionAtNerve W A G h X).functor ⋙ ((stackExtension W A G).map f).toFunctor ≅ (pushNerve W A h G f) ⋙ (stackExtensionAtNerve W A G h Z).functor := by
  let a := nerveEvaluation W A h X
  let d := (densityAction W A h X Z).obj f
  let z := nerveEvaluation W A h Z
  let m : tensorLeftMap G (a ≫ f.hom) ⟶ tensorLeftMap G (d ≫ z) :=
    tensorLeftCell G (densitySquareAt W A h X Z f).inv
  have hm (t : tensor (localizedNerve W A h X) G) : m.app t = 𝟙 ((tensorLeftMap G (a ≫ f.hom)).obj t) := by
    let s : Point (localizedNerve W A h X) G := t
    exact leftLeg_id G (X := higherStackObjectVal (W := W) A Z)
      s.a (((a ≫ f.hom).app s.a).toFunctor.obj s.x) s.y
  refine NatIso.ofComponents (fun t => Iso.refl ((tensorLeftMap G (a ≫ f.hom)).obj t)) ?_
  intro s t k
  have q := m.naturality k
  rw [hm t, hm s, tensorLeftMap_comp G a f.hom, tensorLeftMap_comp G d z] at q
  exact q

variable (γ : (stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V)

/-- Transport the realized cone back along the nerve equivalence. -/
def extendedValue (X : (DependentOriginationCompletion2.{uEx,uEx,wEx,uEx,uEx} (W := W) A)) : (stackExtension W A G).obj X ⟶ V.obj X :=
  ((stackExtensionAtNerve W A G h X).inverse ⋙ (realize (legCone W A h G V ((coYonedaStrong W A h G) ≫ γ) X))).toCatHom

def onNerve (X : (DependentOriginationCompletion2.{uEx,uEx,wEx,uEx,uEx} (W := W) A)) : (stackExtensionAtNerve W A G h X).functor ⋙ (extendedValue W A h G V γ X).toFunctor ≅ (realize (legCone W A h G V ((coYonedaStrong W A h G) ≫ γ) X)) :=
  (stackExtensionAtNerve W A G h X).funInvIdAssoc (realize (legCone W A h G V ((coYonedaStrong W A h G) ≫ γ) X))

/-- The comparison on an entire leg is determined on the co-Yoneda
inclusion, which is an equivalence for every representable weight. -/
def onLeg {j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (p : (stackYoneda W A h).obj j ⟶ X) :
    (stackExtension W A G).map p ≫ (extendedValue W A h G V γ X) ≅ γ.app j ≫ V.map p :=
  liftIsoAlong (repCoYoneda j.as.unop G)
    ((stackExtension W A G).map p ≫ (extendedValue W A h G V γ X)) (γ.app j ≫ V.map p)
    (CategoryTheory.Functor.isoWhiskerLeft (coneRight (localizedNerve W A h X) G ⟨op j.as⟩ p) (onNerve W A h G V γ X))

theorem onLeg_app {j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (p : (stackYoneda W A h).obj j ⟶ X) (y : G.obj ⟨op (op j.as)⟩) :
    (onLeg W A h G V γ (j := j) p).hom.toNatTrans.app ((repInclusion j.as.unop G).obj y) =
      (onNerve W A h G V γ X).hom.app (pt (localizedNerve W A h X) G ⟨op j.as⟩ p y) :=
  liftIsoAlong_app (repCoYoneda j.as.unop G)
    ((stackExtension W A G).map p ≫ (extendedValue W A h G V γ X)) (γ.app j ≫ V.map p)
    (CategoryTheory.Functor.isoWhiskerLeft (coneRight (localizedNerve W A h X) G ⟨op j.as⟩ p) (onNerve W A h G V γ X)) y

/-- The strong square before descent in the source. -/
def onArrowAtNerve (f : X ⟶ Z) :
    (stackExtensionAtNerve W A G h X).functor ⋙ ((stackExtension W A G).map f ≫ (extendedValue W A h G V γ Z)).toFunctor ≅
      (stackExtensionAtNerve W A G h X).functor ⋙ ((extendedValue W A h G V γ X) ≫ V.map f).toFunctor :=
  CategoryTheory.Functor.isoWhiskerRight (pushEvaluation W A h G f) (extendedValue W A h G V γ Z).toFunctor ≪≫
    CategoryTheory.Functor.isoWhiskerLeft (pushNerve W A h G f) (onNerve W A h G V γ Z) ≪≫
    postRealization W A h G V ((coYonedaStrong W A h G) ≫ γ) f ≪≫
    CategoryTheory.Functor.isoWhiskerRight (onNerve W A h G V γ X).symm (V.map f).toFunctor

def onArrow (f : X ⟶ Z) :
    (stackExtension W A G).map f ≫ (extendedValue W A h G V γ Z) ≅ (extendedValue W A h G V γ X) ≫ V.map f :=
  liftIsoAlong (stackExtensionAtNerve W A G h X) ((stackExtension W A G).map f ≫ (extendedValue W A h G V γ Z)) ((extendedValue W A h G V γ X) ≫ V.map f)
    (onArrowAtNerve W A h G V γ f)

theorem onArrow_app (f : X ⟶ Z) (s : tensor (localizedNerve W A h X) G) :
    (onArrow W A h G V γ f).hom.toNatTrans.app ((stackExtensionAtNerve W A G h X).functor.obj s) =
      (onArrowAtNerve W A h G V γ f).hom.app s :=
  liftIsoAlong_app (stackExtensionAtNerve W A G h X) ((stackExtension W A G).map f ≫ (extendedValue W A h G V γ Z)) ((extendedValue W A h G V γ X) ≫ V.map f)
    (onArrowAtNerve W A h G V γ f) s

/-- Naturality on all leg cells follows from the left tensor generator. -/
theorem onLeg_cell {j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} {p q : (stackYoneda W A h).obj j ⟶ X}
    (s : p ⟶ q) (x : (stackExtension W A G).obj ((stackYoneda W A h).obj j)) :
    (extendedValue W A h G V γ X).toFunctor.map (((stackExtension W A G).map₂ s).toNatTrans.app x) ≫
      (onLeg W A h G V γ (j := j) q).hom.toNatTrans.app x =
    (onLeg W A h G V γ (j := j) p).hom.toNatTrans.app x ≫
      (V.map₂ s).toNatTrans.app ((γ.app j).toFunctor.obj x) := by
  let l : (stackExtension W A G).map p ≫ (extendedValue W A h G V γ X) ⟶ γ.app j ≫ V.map q :=
    (stackExtension W A G).map₂ s ▷ (extendedValue W A h G V γ X) ≫ (onLeg W A h G V γ (j := j) q).hom
  let r : (stackExtension W A G).map p ≫ (extendedValue W A h G V γ X) ⟶ γ.app j ≫ V.map q :=
    (onLeg W A h G V γ (j := j) p).hom ≫ γ.app j ◁ V.map₂ s
  refine componentExtAlong ((coYonedaStrong W A h G).app j) (coYonedaStrong_isEquivalence W A h G j) l r ?_ x
  intro y
  let t := (repInclusion j.as.unop G).obj y
  change (extendedValue W A h G V γ X).toFunctor.map (((stackExtension W A G).map₂ s).toNatTrans.app t) ≫
      (onLeg W A h G V γ (j := j) q).hom.toNatTrans.app t =
    (onLeg W A h G V γ (j := j) p).hom.toNatTrans.app t ≫ (V.map₂ s).toNatTrans.app ((γ.app j).toFunctor.obj t)
  unfold t
  rw [onLeg_app W A h G V γ (j := j) q y, onLeg_app W A h G V γ (j := j) p y]
  exact (onNerve W A h G V γ X).hom.naturality (leftLeg (localizedNerve W A h X) G ⟨op j.as⟩ s y)

/-- Naturality on the crossing supplies the change of representable. -/
theorem onLeg_pre {i j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (u : i ⟶ j) (p : (stackYoneda W A h).obj j ⟶ X)
    (y : (stackExtension W A G).obj ((stackYoneda W A h).obj i)) :
    (extendedValue W A h G V γ X).toFunctor.map (((stackExtension W A G).mapComp ((stackYoneda W A h).map u) p).hom.toNatTrans.app y) ≫
      (onLeg W A h G V γ (j := j) p).hom.toNatTrans.app (((stackExtension W A G).map ((stackYoneda W A h).map u)).toFunctor.obj y) ≫
      (V.map p).toFunctor.map ((γ.naturality u).hom.toNatTrans.app y) =
    (onLeg W A h G V γ (j := i) ((stackYoneda W A h).map u ≫ p)).hom.toNatTrans.app y ≫
      (V.mapComp ((stackYoneda W A h).map u) p).hom.toNatTrans.app ((γ.app i).toFunctor.obj y) := by
  refine wholeLegPre (stackYoneda W A h) γ (extendedValue W A h G V γ)
    (fun {b Z} q => onLeg W A h G V γ (j := b) (X := Z) q) (coYonedaStrong W A h G)
    (coYonedaStrong_isEquivalence W A h G) ?_ u p y
  intro a b Y v q t
  let k := v.as.unop
  let z := (G.map k.op.op.op.toLoc).toFunctor.obj t
  let l := (repInclusionPre G k).hom.app t
  let d := ((coYonedaStrong W A h G) ≫ γ)
  change (extendedValue W A h G V γ Y).toFunctor.map
      (((stackExtension W A G).mapComp (stackArrow W A h k) q).hom.toNatTrans.app ((repInclusion a.as.unop G).obj t) ≫
       (tensorLeftMap G q.hom).map l) ≫
      (onLeg W A h G V γ (j := b) q).hom.toNatTrans.app ((repInclusion b.as.unop G).obj z) =
    (onLeg W A h G V γ (j := a) (stackArrow W A h k ≫ q)).hom.toNatTrans.app ((repInclusion a.as.unop G).obj t) ≫
      (V.mapComp (stackArrow W A h k) q).hom.toNatTrans.app ((d.app a).toFunctor.obj t) ≫
        (V.map q).toFunctor.map ((d.naturality v).inv.toNatTrans.app t)
  rw [onLeg_app W A h G V γ (j := b) q z,
    onLeg_app W A h G V γ (j := a) (stackArrow W A h k ≫ q) t,
    extensionCompAt W A G, Category.id_comp]
  unfold l
  rw [← nerveCross W A h G Y k q t]
  exact (onNerve W A h G V γ Y).hom.naturality (crossLeg (localizedNerve W A h Y) G k.op.op.toLoc q t)

/-- The value of the descended square on a tensor point. -/
theorem onArrow_point {j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (p : (stackYoneda W A h).obj j ⟶ X) (f : X ⟶ Z)
    (t : G.obj ⟨op (op j.as)⟩) :
    (onArrow W A h G V γ f).hom.toNatTrans.app
        (((stackExtension W A G).map p).toFunctor.obj ((repInclusion j.as.unop G).obj t)) ≫
      (V.map f).toFunctor.map ((onLeg W A h G V γ (j := j) p).hom.toNatTrans.app ((repInclusion j.as.unop G).obj t)) =
    (onLeg W A h G V γ (j := j) (p ≫ f)).hom.toNatTrans.app ((repInclusion j.as.unop G).obj t) ≫
      (V.mapComp p f).hom.toNatTrans.app ((γ.app j).toFunctor.obj ((repInclusion j.as.unop G).obj t)) := by
  let s := pt (localizedNerve W A h X) G ⟨op j.as⟩ p t
  let r := pt (localizedNerve W A h Z) G ⟨op j.as⟩ (p ≫ f) t
  let μ := (V.mapComp p f).hom.toNatTrans.app ((((coYonedaStrong W A h G) ≫ γ).app j).toFunctor.obj t)
  let i := (V.map f).toFunctor.mapIso ((onNerve W A h G V γ X).app s)
  let d := (onNerve W A h G V γ Z).hom.app r
  have hx : (onArrow W A h G V γ f).hom.toNatTrans.app
        (((stackExtension W A G).map p).toFunctor.obj ((repInclusion j.as.unop G).obj t)) =
      (extendedValue W A h G V γ Z).toFunctor.map (𝟙 ((stackExtensionAtNerve W A G h Z).functor.obj r)) ≫ d ≫ μ ≫ i.inv :=
    onArrow_app W A h G V γ f s
  rw [hx, onLeg_app W A h G V γ (j := j) p t,
    onLeg_app W A h G V γ (j := j) (p ≫ f) t]
  change ((extendedValue W A h G V γ Z).toFunctor.map (𝟙 _) ≫ d ≫ μ ≫ i.inv) ≫ i.hom = d ≫ μ
  rw [(extendedValue W A h G V γ Z).toFunctor.map_id, Category.id_comp, Category.assoc, Category.assoc,
    Iso.inv_hom_id, Category.comp_id]

theorem onArrow_leg {j : LocallyDiscrete (LocalizedContext W)ᵒᵖ} (p : (stackYoneda W A h).obj j ⟶ X) (f : X ⟶ Z)
    (x : (stackExtension W A G).obj ((stackYoneda W A h).obj j)) :
    (extendedValue W A h G V γ Z).toFunctor.map (((stackExtension W A G).mapComp p f).hom.toNatTrans.app x) ≫
      (onArrow W A h G V γ f).hom.toNatTrans.app (((stackExtension W A G).map p).toFunctor.obj x) ≫
      (V.map f).toFunctor.map ((onLeg W A h G V γ (j := j) p).hom.toNatTrans.app x) =
    (onLeg W A h G V γ (j := j) (p ≫ f)).hom.toNatTrans.app x ≫
      (V.mapComp p f).hom.toNatTrans.app ((γ.app j).toFunctor.obj x) := by
  let l : (stackExtension W A G).map (p ≫ f) ≫ (extendedValue W A h G V γ Z) ⟶ γ.app j ≫ V.map p ≫ V.map f :=
    ((stackExtension W A G).mapComp p f).hom ▷ (extendedValue W A h G V γ Z) ≫
      (stackExtension W A G).map p ◁ (onArrow W A h G V γ f).hom ≫ (onLeg W A h G V γ (j := j) p).hom ▷ V.map f
  let r : (stackExtension W A G).map (p ≫ f) ≫ (extendedValue W A h G V γ Z) ⟶ γ.app j ≫ V.map p ≫ V.map f :=
    (onLeg W A h G V γ (j := j) (p ≫ f)).hom ≫ γ.app j ◁ (V.mapComp p f).hom
  refine componentExtAlong ((coYonedaStrong W A h G).app j) (coYonedaStrong_isEquivalence W A h G j) l r ?_ x
  intro t
  let y := (repInclusion j.as.unop G).obj t
  change (extendedValue W A h G V γ Z).toFunctor.map (((stackExtension W A G).mapComp p f).hom.toNatTrans.app y) ≫
      (onArrow W A h G V γ f).hom.toNatTrans.app (((stackExtension W A G).map p).toFunctor.obj y) ≫
      (V.map f).toFunctor.map ((onLeg W A h G V γ (j := j) p).hom.toNatTrans.app y) =
    (onLeg W A h G V γ (j := j) (p ≫ f)).hom.toNatTrans.app y ≫
      (V.mapComp p f).hom.toNatTrans.app ((γ.app j).toFunctor.obj y)
  rw [extensionCompAt W A G, (extendedValue W A h G V γ Z).toFunctor.map_id, Category.id_comp]
  exact onArrow_point W A h G V γ (j := j) p f t

/-- Extend the input strong transformation at every stack. -/
def extendStrong : (stackExtension W A G) ⟶ V :=
  globalStrong (stackYoneda W A h) γ (extendedValue W A h G V γ)
    (fun {j X} p => onLeg W A h G V γ (j := j) (X := X) p)
    (fun {X Z} f => onArrow W A h G V γ (X := X) (Z := Z) f) (stackLegsCover W A h G)
    (fun {j X p q} s y => onLeg_cell W A h G V γ (j := j) (X := X) (p := p) (q := q) s y)
    (fun {j X Z} p f y => onArrow_leg W A h G V γ (j := j) (X := X) (Z := Z) p f y)

def extendStrongRecovery :
    (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).obj (extendStrong W A h G V γ) ≅ γ :=
  recoverGlobal (stackYoneda W A h) γ (extendedValue W A h G V γ)
    (fun {j X} p => onLeg W A h G V γ (j := j) (X := X) p)
    (fun {X Z} f => onArrow W A h G V γ (X := X) (Z := Z) f) (stackLegsCover W A h G)
    (fun {j X p q} s y => onLeg_cell W A h G V γ (j := j) (X := X) (p := p) (q := q) s y)
    (fun {j X Z} p f y => onArrow_leg W A h G V γ (j := j) (X := X) (Z := Z) p f y)
    (fun {i j X} u p y => onLeg_pre W A h G V γ (i := i) (j := j) (X := X) u p y)

theorem stackRestrictionEssSurj :
    (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).EssSurj where
  mem_essImage t := ⟨extendStrong W A h G V t, ⟨extendStrongRecovery W A h G V t⟩⟩

theorem stackRestrictionIsEquivalence :
    (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).IsEquivalence where
  faithful := stackRestrictionFaithful W A h G V
  full := stackRestrictionFull W A h G V
  essSurj := stackRestrictionEssSurj W A h G V

/-- The comparison functor of this equivalence is restriction itself. -/
def stackRestrictionEquivalence :
    CategoryTheory.Equivalence ((stackExtension W A G) ⟶ V) ((stackYoneda W A h).comp (stackExtension W A G) ⟶ (stackYoneda W A h).comp V) := by
  letI := stackRestrictionIsEquivalence W A h G V
  exact (probeRestriction (stackYoneda W A h) (stackExtension W A G) V).asEquivalence

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))

theorem etaRestrictionEssSurj :
    (probeRestriction (eta W A hi hn) (stackExtension W A G) V).EssSurj :=
  etaEssSurjOfStackEssSurj W A hi hn (stackExtension W A G) V
    (stackRestrictionEssSurj W A (groupoidDescent W A hi hn) G V)

theorem etaRestrictionIsEquivalence :
    (probeRestriction (eta W A hi hn) (stackExtension W A G) V).IsEquivalence where
  faithful := etaRestrictionFaithful W A G V hi hn
  full := etaRestrictionFull W A G V hi hn
  essSurj := etaRestrictionEssSurj W A G V hi hn

def etaRestrictionEquivalence :
    CategoryTheory.Equivalence ((stackExtension W A G) ⟶ V)
      ((eta W A hi hn).comp (stackExtension W A G) ⟶ (eta W A hi hn).comp V) := by
  letI := etaRestrictionIsEquivalence W A G V hi hn
  exact (probeRestriction (eta W A hi hn) (stackExtension W A G) V).asEquivalence

theorem etaRestrictionEquivalence_functor :
    (etaRestrictionEquivalence W A G V hi hn).functor =
    probeRestriction (eta W A hi hn) (stackExtension W A G) V := rfl

end ExtendOnNerve

section PhysicalUniversality
open Kuu.F112.Physical
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)
  (V : Pseudofunctor (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks)
    localizedFaceAtlas) Cat.{0,0})

theorem physicalRestrictionIsEquivalence :
    (probeRestriction physicalEta (physicalExtension S D k) V).IsEquivalence :=
  etaRestrictionIsEquivalence physicalMarks localizedFaceAtlas
    ((undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
      (physicalLift S D k).lift) V physicalIso physicalNonempty

def physicalRestrictionEquivalence :
    CategoryTheory.Equivalence (physicalExtension S D k ⟶ V)
      (physicalEta.comp (physicalExtension S D k) ⟶ physicalEta.comp V) := by
  letI := physicalRestrictionIsEquivalence S D k V
  exact (probeRestriction physicalEta (physicalExtension S D k) V).asEquivalence

theorem physicalRestrictionEquivalence_functor :
    (physicalRestrictionEquivalence S D k V).functor =
    probeRestriction physicalEta (physicalExtension S D k) V := rfl

end PhysicalUniversality

end
#print axioms leftPost
#print axioms crossPost
#print axioms legAction
#print axioms legChange
#print axioms legSquare
#print axioms legInputUnit
#print axioms legInputComp
#print axioms legConeUnit
#print axioms legConeComp
#print axioms legCone
#print axioms strongCompCell
#print axioms strongCompId
#print axioms strongCompAssoc
#print axioms globalStrong
#print axioms recoveryLeftUnit
#print axioms recoveryAt
#print axioms recoveryAt_eq
#print axioms recoveryPost
#print axioms recoveryPre
#print axioms recoverGlobal
#print axioms componentExtAlong
#print axioms finishPreSquare
#print axioms inputInvAt
#print axioms wholeLegPre
#print axioms probeEssSurjCongr
#print axioms probeEssSurjCompIff
#print axioms probeEssSurjComp
#print axioms probeIdBoundary
#print axioms probeIdEssSurj
#print axioms probeEssSurjInverse
#print axioms reversalEssSurj
#print axioms presentationReversalEssSurj
#print axioms etaEssSurjOfStackEssSurj
#print axioms liftIsoAlong
#print axioms liftIsoAlong_app
#print axioms pushNerve
#print axioms postRealization
#print axioms pushEvaluation
#print axioms extendedValue
#print axioms onNerve
#print axioms onLeg
#print axioms onLeg_app
#print axioms onArrowAtNerve
#print axioms onArrow
#print axioms onArrow_app
#print axioms onLeg_cell
#print axioms onLeg_pre
#print axioms onArrow_point
#print axioms onArrow_leg
#print axioms extendStrong
#print axioms extendStrongRecovery
#print axioms stackRestrictionEssSurj
#print axioms stackRestrictionIsEquivalence
#print axioms stackRestrictionEquivalence
#print axioms etaRestrictionEssSurj
#print axioms etaRestrictionIsEquivalence
#print axioms etaRestrictionEquivalence
#print axioms etaRestrictionEquivalence_functor
#print axioms physicalRestrictionIsEquivalence
#print axioms physicalRestrictionEquivalence
#print axioms physicalRestrictionEquivalence_functor
end KUOS.Architecture.DependentOriginationEtaV8
