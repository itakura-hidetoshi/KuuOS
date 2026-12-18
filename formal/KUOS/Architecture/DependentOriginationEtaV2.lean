import KUOS.Architecture.DependentOriginationEtaV1
import Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo
import Mathlib.CategoryTheory.Equivalence

/-!
# Higher restriction along locally equivalent comparisons
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

For arbitrary bicategorical targets we reconstruct strong transformations
and all modifications between two fixed systems. Object bijectivity is
used only to descend dependent families. Local equivalence supplies the
comparison squares and transports their coherence along true 2-isomorphisms.
The C60 comparison satisfies these hypotheses. The stack restriction
calculation later in the file uses its own localization theorem.
-/

namespace KUOS.Architecture.DependentOriginationEtaV2
open CategoryTheory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61.StrongTransPrecomposition

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

universe uB vB wB uD vD wD uT vT wT uP

/-- A family on a bijectively indexed type descends with *equality* on every fibre. -/
theorem familyDescent {B : Type uB} {D : Type uD} (k : B → D)
    (hk : Function.Bijective k) (P : D → Type uP) (a : ∀ x, P (k x)) :
    ∃ b : ∀ y, P y, (fun x => b (k x)) = a := by
  have H : ∀ y, ∃ b : P y, ∀ x, ∀ e : k x = y, (e ▸ a x) = b := by
    intro y
    obtain ⟨x, rfl⟩ := hk.2 y
    refine ⟨a x, ?_⟩
    intro z e
    obtain rfl := hk.1 e
    rfl
  choose b hb using H
  exact ⟨b, funext fun x => (hb (k x) x rfl).symm⟩

section
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {D : Type uD} [Bicategory.{wD,vD} D]
variable {T : Type uT} [Bicategory.{wT,vT} T]
variable (K : Pseudofunctor B D) {F G : Pseudofunctor D T}

/-- Restriction acts by the actual v5.61 operations on both levels. -/
def higherRestriction (F G : Pseudofunctor D T) :
    (F ⟶ G) ⥤ (K.comp F ⟶ K.comp G) where
  obj α := strongTrans K α
  map m := ⟨modification K m.as⟩
  map_id _ := rfl
  map_comp _ _ := rfl

theorem modificationTransport {α β : F ⟶ G}
    {x y : D} {f g : x ⟶ y} (e : f ≅ g)
    (p : α.app x ⟶ β.app x) (q : α.app y ⟶ β.app y)
    (h : F.map f ◁ q ≫ (β.naturality f).hom =
      (α.naturality f).hom ≫ p ▷ G.map f) :
    F.map g ◁ q ≫ (β.naturality g).hom = (α.naturality g).hom ≫ p ▷ G.map g := by
  letI : IsIso (F.map₂ e.hom) := by
    change IsIso ((F.mapFunctor x y).map e.hom)
    infer_instance
  apply (cancel_epi (F.map₂ e.hom ▷ α.app y)).mp
  rw [← Bicategory.whisker_exchange_assoc (F.map₂ e.hom) q,
    β.naturality_naturality e.hom, ← Category.assoc, h, Category.assoc,
    ← Bicategory.whisker_exchange p (G.map₂ e.hom), α.naturality_naturality_assoc e.hom]

/-- A prescribed modification has exactly one extension. No inverse is
required of its components, and only local essential surjectivity is used. -/
theorem modificationDescent (hk : Function.Bijective K.obj)
    (hs : ∀ x y, (K.mapFunctor x y).EssSurj)
    {α β : F ⟶ G}
    (m : (higherRestriction K F G).obj α ⟶ (higherRestriction K F G).obj β) :
    ∃! n : α ⟶ β, (higherRestriction K F G).map n = m := by
  obtain ⟨b, hb⟩ := familyDescent K.obj hk (fun x => α.app x ⟶ β.app x) m.as.app
  have he : ∀ x, b (K.obj x) = m.as.app x := fun x => congrFun hb x
  have hn : ∀ {x y : D} (g : x ⟶ y), F.map g ◁ b y ≫ (β.naturality g).hom =
      (α.naturality g).hom ≫ b x ▷ G.map g := by
    intro x y g
    obtain ⟨u, rfl⟩ := hk.2 x
    obtain ⟨v, rfl⟩ := hk.2 y
    letI := hs u v
    let f := (K.mapFunctor u v).objPreimage g
    let e : K.map f ≅ g := (K.mapFunctor u v).objObjPreimageIso g
    refine modificationTransport (α := α) (β := β) e (b (K.obj u)) (b (K.obj v)) ?_
    rw [he, he]
    exact m.as.naturality f
  let n : α ⟶ β := ⟨⟨b, @hn⟩⟩
  refine ⟨n, Pseudofunctor.StrongTrans.homCategory.ext he, ?_⟩
  intro n' h
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro x
  obtain ⟨u, rfl⟩ := hk.2 x
  exact (congrArg (fun t : (higherRestriction K F G).obj α ⟶ (higherRestriction K F G).obj β => t.as.app u) h).trans (he u).symm

def higherFullyFaithful (hk : Function.Bijective K.obj)
    (hs : ∀ x y, (K.mapFunctor x y).EssSurj) (F G : Pseudofunctor D T) :
    (higherRestriction K F G).FullyFaithful where
  preimage {α β} m := (modificationDescent K hk hs (F := F) (G := G) (α := α) (β := β) m).exists.choose
  map_preimage {α β} m := (modificationDescent K hk hs (F := F) (G := G) (α := α) (β := β) m).exists.choose_spec
  preimage_map {α β} m := (modificationDescent K hk hs (F := F) (G := G) (α := α) (β := β) ((higherRestriction K F G).map m)).unique
    (modificationDescent K hk hs (F := F) (G := G) (α := α) (β := β) ((higherRestriction K F G).map m)).exists.choose_spec rfl

end

section Ordinary
variable {C : Type uB} [Category.{vB} C] {E : Type uD} [Category.{vD} E]
  {A : Type uT} [Category.{vT} A]
variable (L : C ⥤ E) [L.IsEquivalence] (P Q : E ⥤ A) (i : L ⋙ P ≅ L ⋙ Q)

/-- Lift a natural isomorphism by full faithfulness of restriction. -/
def liftLocalIso : P ≅ Q :=
  ((Functor.whiskeringLeft C E A).obj L).preimageIso (X := P) (Y := Q) i

theorem liftLocalIso_image (f : C) : (liftLocalIso L P Q i).app (L.obj f) = i.app f := by
  apply CategoryTheory.Iso.ext
  exact congrArg (fun m : L ⋙ P ⟶ L ⋙ Q => m.app f)
    (((Functor.whiskeringLeft C E A).obj L).map_preimage (X := P) (Y := Q) i.hom)
end Ordinary

section Squares
variable {B : Type uB} [Bicategory.{wB, vB} B] {D : Type uD} [Bicategory.{wD, vD} D]
  {T : Type uT} [Bicategory.{wT, vT} T]
variable (K : Pseudofunctor B D) (hK : ∀ x y, (K.mapFunctor x y).IsEquivalence)
  {F G : Pseudofunctor D T} (t : Pseudofunctor.StrongTrans (K.comp F) (K.comp G))

def squareLeft (x y : B) : (K.obj x ⟶ K.obj y) ⥤ (F.obj (K.obj x) ⟶ G.obj (K.obj y)) :=
  F.mapFunctor (K.obj x) (K.obj y) ⋙ Bicategory.postcomp (F.obj (K.obj x)) (t.app y)

def squareRight (x y : B) : (K.obj x ⟶ K.obj y) ⥤ (F.obj (K.obj x) ⟶ G.obj (K.obj y)) :=
  G.mapFunctor (K.obj x) (K.obj y) ⋙ Bicategory.precomp (G.obj (K.obj y)) (t.app x)

/-- Natural transformation on each source Hom category. -/
def squareIso (x y : B) :
    K.mapFunctor x y ⋙ squareLeft K t x y ≅ K.mapFunctor x y ⋙ squareRight K t x y :=
  NatIso.ofComponents (fun f => t.naturality f)
    (fun θ => t.naturality_naturality θ)

/-- Each square is descended as part of a single natural isomorphism. -/
def liftSquareIso (x y : B) : squareLeft K t x y ≅ squareRight K t x y := by
  letI := hK x y
  exact liftLocalIso (K.mapFunctor x y) (squareLeft K t x y) (squareRight K t x y)
    (squareIso K t x y)

def liftSquare {x y : B} (f : K.obj x ⟶ K.obj y) :
    F.map f ≫ t.app y ≅ t.app x ≫ G.map f :=
  (liftSquareIso K hK t x y).app f

theorem liftSquare_image {x y : B} (f : x ⟶ y) :
    liftSquare K hK t (K.map f) = t.naturality f := by
  letI := hK x y
  exact liftLocalIso_image (K.mapFunctor x y) (squareLeft K t x y) (squareRight K t x y)
    (squareIso K t x y) f

@[reassoc]
theorem liftSquare_natural {x y : B} {f g : K.obj x ⟶ K.obj y} (θ : f ⟶ g) :
    F.map₂ θ ▷ t.app y ≫ (liftSquare K hK t g).hom =
      (liftSquare K hK t f).hom ≫ t.app x ◁ G.map₂ θ :=
  (liftSquareIso K hK t x y).hom.naturality θ

/-- Remove the comparator of K in either the unit or the composition diagram. -/
theorem liftSquare_cancel {x y : B} (f : x ⟶ y) {g : K.obj x ⟶ K.obj y}
    (e : K.map f ≅ g) {u : F.obj (K.obj x) ⟶ F.obj (K.obj y)}
    {v : G.obj (K.obj x) ⟶ G.obj (K.obj y)}
    (p : F.map g ⟶ u) (q : G.map g ⟶ v) (r : u ≫ t.app y ⟶ t.app x ≫ v)
    (h : (t.naturality f).hom ≫ t.app x ◁ (G.map₂ e.hom ≫ q) =
      (F.map₂ e.hom ≫ p) ▷ t.app y ≫ r) :
    (liftSquare K hK t g).hom ≫ t.app x ◁ q = p ▷ t.app y ≫ r := by
  apply (cancel_epi (F.map₂ e.hom ▷ t.app y)).mp
  rw [← Category.assoc, liftSquare_natural K hK t e.hom, liftSquare_image K hK t f,
    Category.assoc, ← Bicategory.whiskerLeft_comp, h, Bicategory.comp_whiskerRight,
    Category.assoc]

theorem liftSquare_id (x : B) :
    (liftSquare K hK t (𝟙 (K.obj x))).hom ≫ t.app x ◁ (G.mapId (K.obj x)).hom =
      (F.mapId (K.obj x)).hom ▷ t.app x ≫ (λ_ (t.app x)).hom ≫ (ρ_ (t.app x)).inv :=
  liftSquare_cancel K hK t (𝟙 x) (K.mapId x) (F.mapId (K.obj x)).hom
    (G.mapId (K.obj x)).hom _ (t.naturality_id x)

theorem liftSquare_comp_image {x y z : B} (f : x ⟶ y) (g : y ⟶ z) :
    (liftSquare K hK t (K.map f ≫ K.map g)).hom ≫
        t.app x ◁ (G.mapComp (K.map f) (K.map g)).hom =
      (F.mapComp (K.map f) (K.map g)).hom ▷ t.app z ≫
        (α_ (F.map (K.map f)) (F.map (K.map g)) (t.app z)).hom ≫
        F.map (K.map f) ◁ (liftSquare K hK t (K.map g)).hom ≫
        (α_ (F.map (K.map f)) (t.app y) (G.map (K.map g))).inv ≫
        (liftSquare K hK t (K.map f)).hom ▷ G.map (K.map g) ≫
        (α_ (t.app x) (G.map (K.map f)) (G.map (K.map g))).hom := by
  rw [liftSquare_image K hK t f, liftSquare_image K hK t g]
  exact liftSquare_cancel K hK t (f ≫ g) (K.mapComp f g)
    (F.mapComp (K.map f) (K.map g)).hom (G.mapComp (K.map f) (K.map g)).hom _
    (t.naturality_comp f g)

end Squares

section TransportComposites

open CategoryTheory
open scoped CategoryTheory.Bicategory
open scoped CategoryTheory.Pseudofunctor.StrongTrans

universe trU trV trW trU' trV' trW' trU'' trV'' trW''
variable {B : Type trU} [Bicategory.{trW, trV} B]
variable {D : Type trU'} [Bicategory.{trW', trV'} D]
variable {T : Type trU''} [Bicategory.{trW'', trV''} T]
variable (K : Pseudofunctor B D) (hK : ∀ x y, (K.mapFunctor x y).IsEquivalence)
variable {F G : Pseudofunctor D T}
variable (t : Pseudofunctor.StrongTrans (K.comp F) (K.comp G))

/-- Transport the composition law in the first variable through a 2-isomorphism. -/
theorem liftSquare_comp_left {x y z : B}
    {f f' : K.obj x ⟶ K.obj y} (e : f ≅ f') (g : K.obj y ⟶ K.obj z)
    (h : (liftSquare K hK t (f ≫ g)).hom ≫ t.app x ◁ (G.mapComp f g).hom =
      (F.mapComp f g).hom ▷ t.app z ≫ (α_ (F.map f) (F.map g) (t.app z)).hom ≫
        F.map f ◁ (liftSquare K hK t g).hom ≫ (α_ (F.map f) (t.app y) (G.map g)).inv ≫
        (liftSquare K hK t f).hom ▷ G.map g ≫ (α_ (t.app x) (G.map f) (G.map g)).hom) :
    (liftSquare K hK t (f' ≫ g)).hom ≫ t.app x ◁ (G.mapComp f' g).hom =
      (F.mapComp f' g).hom ▷ t.app z ≫ (α_ (F.map f') (F.map g) (t.app z)).hom ≫
        F.map f' ◁ (liftSquare K hK t g).hom ≫ (α_ (F.map f') (t.app y) (G.map g)).inv ≫
        (liftSquare K hK t f').hom ▷ G.map g ≫ (α_ (t.app x) (G.map f') (G.map g)).hom := by
  have hf : F.map₂ (e.hom ▷ g) ≫ (F.mapComp f' g).hom =
      (F.mapComp f g).hom ≫ F.map₂ e.hom ▷ F.map g := by
    simp only [F.map₂_whisker_right, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  have hg : G.map₂ (e.hom ▷ g) ≫ (G.mapComp f' g).hom =
      (G.mapComp f g).hom ≫ G.map₂ e.hom ▷ G.map g := by
    simp only [G.map₂_whisker_right, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  apply (cancel_epi (F.map₂ (e.hom ▷ g) ▷ t.app z)).mp
  conv_lhs =>
    rw [← Category.assoc, liftSquare_natural K hK t (e.hom ▷ g), Category.assoc,
      ← Bicategory.whiskerLeft_comp, hg, Bicategory.whiskerLeft_comp, ← Category.assoc, h]
  conv_rhs =>
    rw [← Bicategory.comp_whiskerRight_assoc, hf, Bicategory.comp_whiskerRight_assoc,
      Bicategory.associator_naturality_left_assoc,
      ← Bicategory.whisker_exchange_assoc (F.map₂ e.hom) (liftSquare K hK t g).hom,
      Bicategory.associator_inv_naturality_left_assoc,
      ← Bicategory.comp_whiskerRight_assoc (F.map₂ e.hom ▷ t.app y) (liftSquare K hK t f').hom,
      liftSquare_natural K hK t e.hom, Bicategory.comp_whiskerRight_assoc,
      Bicategory.associator_naturality_middle]
  simp only [Category.assoc]

/-- Transport the composition law in the second variable through a 2-isomorphism. -/
theorem liftSquare_comp_right {x y z : B}
    (f : K.obj x ⟶ K.obj y) {g g' : K.obj y ⟶ K.obj z} (d : g ≅ g')
    (h : (liftSquare K hK t (f ≫ g)).hom ≫ t.app x ◁ (G.mapComp f g).hom =
      (F.mapComp f g).hom ▷ t.app z ≫ (α_ (F.map f) (F.map g) (t.app z)).hom ≫
        F.map f ◁ (liftSquare K hK t g).hom ≫ (α_ (F.map f) (t.app y) (G.map g)).inv ≫
        (liftSquare K hK t f).hom ▷ G.map g ≫ (α_ (t.app x) (G.map f) (G.map g)).hom) :
    (liftSquare K hK t (f ≫ g')).hom ≫ t.app x ◁ (G.mapComp f g').hom =
      (F.mapComp f g').hom ▷ t.app z ≫ (α_ (F.map f) (F.map g') (t.app z)).hom ≫
        F.map f ◁ (liftSquare K hK t g').hom ≫ (α_ (F.map f) (t.app y) (G.map g')).inv ≫
        (liftSquare K hK t f).hom ▷ G.map g' ≫ (α_ (t.app x) (G.map f) (G.map g')).hom := by
  have hf : F.map₂ (f ◁ d.hom) ≫ (F.mapComp f g').hom =
      (F.mapComp f g).hom ≫ F.map f ◁ F.map₂ d.hom := by
    simp only [F.map₂_whisker_left, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  have hg : G.map₂ (f ◁ d.hom) ≫ (G.mapComp f g').hom =
      (G.mapComp f g).hom ≫ G.map f ◁ G.map₂ d.hom := by
    simp only [G.map₂_whisker_left, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  apply (cancel_epi (F.map₂ (f ◁ d.hom) ▷ t.app z)).mp
  conv_lhs =>
    rw [← Category.assoc, liftSquare_natural K hK t (f ◁ d.hom), Category.assoc,
      ← Bicategory.whiskerLeft_comp, hg, Bicategory.whiskerLeft_comp, ← Category.assoc, h]
  conv_rhs =>
    rw [← Bicategory.comp_whiskerRight_assoc, hf, Bicategory.comp_whiskerRight_assoc,
      Bicategory.associator_naturality_middle_assoc,
      ← Bicategory.whiskerLeft_comp_assoc (F.map f) (F.map₂ d.hom ▷ t.app z) (liftSquare K hK t g').hom,
      liftSquare_natural K hK t d.hom, Bicategory.whiskerLeft_comp_assoc,
      Bicategory.associator_inv_naturality_right_assoc,
      Bicategory.whisker_exchange_assoc (liftSquare K hK t f).hom (G.map₂ d.hom),
      Bicategory.associator_naturality_right]
  simp only [Category.assoc]

/-- Local essential surjectivity extends composition from pairs of image arrows
to all pairs between image objects, without requiring equality of 1-morphisms. -/
theorem liftSquare_comp {x y z : B} (f : K.obj x ⟶ K.obj y) (g : K.obj y ⟶ K.obj z) :
    (liftSquare K hK t (f ≫ g)).hom ≫ t.app x ◁ (G.mapComp f g).hom =
      (F.mapComp f g).hom ▷ t.app z ≫ (α_ (F.map f) (F.map g) (t.app z)).hom ≫
        F.map f ◁ (liftSquare K hK t g).hom ≫ (α_ (F.map f) (t.app y) (G.map g)).inv ≫
        (liftSquare K hK t f).hom ▷ G.map g ≫ (α_ (t.app x) (G.map f) (G.map g)).hom := by
  letI := hK x y
  letI := hK y z
  let u := (K.mapFunctor x y).objPreimage f
  let v := (K.mapFunctor y z).objPreimage g
  let e : K.map u ≅ f := (K.mapFunctor x y).objObjPreimageIso f
  let d : K.map v ≅ g := (K.mapFunctor y z).objObjPreimageIso g
  exact liftSquare_comp_right K hK t f d
    (liftSquare_comp_left K hK t e (K.map v) (liftSquare_comp_image K hK t u v))

end TransportComposites

section
variable {B : Type uB} [Bicategory.{wB,vB} B]
variable {D : Type uD} [Bicategory.{wD,vD} D]
variable {T : Type uT} [Bicategory.{wT,vT} T]
variable (K : Pseudofunctor B D) (hk : Function.Bijective K.obj)
  (hK : ∀ x y, (K.mapFunctor x y).IsEquivalence)
  {F G : Pseudofunctor D T}

omit [Bicategory B] [Bicategory D] in
theorem pairDescent (k : B → D) (h : Function.Bijective k) (P : D → D → Type uP)
    (a : ∀ x y, P (k x) (k y)) :
    ∃ b : ∀ x y, P x y, ∀ x y, b (k x) (k y) = a x y := by
  have hp : Function.Bijective (Prod.map k k) := by
    constructor
    · rintro ⟨x,y⟩ ⟨z,w⟩ e
      exact Prod.ext (h.1 (congrArg Prod.fst e)) (h.1 (congrArg Prod.snd e))
    · rintro ⟨x,y⟩
      obtain ⟨z,rfl⟩ := h.2 x
      obtain ⟨w,rfl⟩ := h.2 y
      exact ⟨(z,w),rfl⟩
  obtain ⟨b,hb⟩ := familyDescent (Prod.map k k) hp
    (fun p => P p.1 p.2) (fun p => a p.1 p.2)
  exact ⟨fun x y => b (x,y), fun x y => congrFun hb (x,y)⟩

/- Lift a whole strong transformation, including all its coherence laws.
The restriction recovers the specified data on the nose. -/
include hk hK in
theorem strongDescent (t : Pseudofunctor.StrongTrans (K.comp F) (K.comp G)) :
    ∃ s : Pseudofunctor.StrongTrans F G, strongTrans K s = t := by
  obtain ⟨a,n,hn,hi,hc⟩ := t
  obtain ⟨b,hb⟩ := familyDescent K.obj hk (fun x => F.obj x ⟶ G.obj x) a
  subst a
  let t : Pseudofunctor.StrongTrans (K.comp F) (K.comp G) :=
    ⟨fun x => b (K.obj x), @n, @hn, hi, @hc⟩
  obtain ⟨q,hq⟩ := pairDescent K.obj hk
    (fun x y => ∀ f : x ⟶ y, F.map f ≫ b y ≅ b x ≫ G.map f)
    (fun x y f => liftSquare K hK t (x := x) (y := y) f)
  let s : Pseudofunctor.StrongTrans F G := {
    app := b
    naturality := fun {x y} f => q x y f
    naturality_naturality := by
      intro x y f g e
      obtain ⟨u,rfl⟩ := hk.2 x
      obtain ⟨v,rfl⟩ := hk.2 y
      rw [hq u v]
      exact liftSquare_natural K hK t e
    naturality_id := by
      intro x
      obtain ⟨u,rfl⟩ := hk.2 x
      rw [hq u u]
      exact liftSquare_id K hK t u
    naturality_comp := by
      intro x y z f g
      obtain ⟨u,rfl⟩ := hk.2 x
      obtain ⟨v,rfl⟩ := hk.2 y
      obtain ⟨w,rfl⟩ := hk.2 z
      rw [hq u w, hq v w, hq u v]
      exact liftSquare_comp K hK t f g }
  refine ⟨s, ?_⟩
  have e : (fun (x y : B) (f : x ⟶ y) => q (K.obj x) (K.obj y) (K.map f)) = @n := by
    funext x y f
    rw [hq x y]
    exact liftSquare_image K hK t f
  subst n
  rfl

/-- Universal mapping equivalence at a pair of arbitrary fixed systems. -/
def higherRepresentation (hk : Function.Bijective K.obj)
    (hK : ∀ x y, (K.mapFunctor x y).IsEquivalence) (F G : Pseudofunctor D T) :
    (F ⟶ G) ≌ (K.comp F ⟶ K.comp G) := by
  let p := higherFullyFaithful K hk (fun x y => by letI := hK x y; infer_instance) F G
  letI := p.full
  letI := p.faithful
  letI : (higherRestriction K F G).EssSurj := by
    constructor
    intro t
    obtain ⟨s,hs⟩ := strongDescent K hk hK t
    exact ⟨s, ⟨eqToIso hs⟩⟩
  letI : (higherRestriction K F G).IsEquivalence := {}
  exact (higherRestriction K F G).asEquivalence

end

open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV717

section
variable {a b : Fin 9} {T : Type uT} [Bicategory.{wT,vT} T]

theorem physicalBijection (a b : Fin 9) :
    Function.Bijective (selectedV717Comparison a b).obj := by
  refine ⟨?_, selectedV717Surjective a b⟩
  intro X Y h
  exact congrArg (fun P : SelectedV716Vertex a b => (⟨P.val⟩ : SelectedV717Vertex a b)) h

def physicalHigherRepresentation (F G : Pseudofunctor (SelectedV716Vertex a b) T) :
    (F ⟶ G) ≌
      ((selectedV717Comparison a b).comp F ⟶ (selectedV717Comparison a b).comp G) :=
  higherRepresentation (selectedV717Comparison a b) (physicalBijection a b)
    (fun X Y => selectedV717LocalEquivalence X Y) F G

theorem physicalModificationUnique (F G : Pseudofunctor (SelectedV716Vertex a b) T)
    {α β : F ⟶ G}
    (m : (higherRestriction (selectedV717Comparison a b) F G).obj α ⟶
      (higherRestriction (selectedV717Comparison a b) F G).obj β) :
    ∃! n : α ⟶ β, (higherRestriction (selectedV717Comparison a b) F G).map n = m := by
  refine modificationDescent (selectedV717Comparison a b) (physicalBijection a b) ?_
    (α := α) (β := β) m
  intro x y
  letI := selectedV717LocalEquivalence x y
  infer_instance
end

open CategoryTheory
open scoped CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationCoherentWeakHigherLocalizationV2_19
open KUOS.DependentOriginationExactUniversalMappingTwoCellV4_58
open KUOS.DependentOriginationExactUniversalAmbientRestrictionHomEquivalenceV4_92
open KUOS.DependentOriginationExactUniversalAmbientCanonicalSourceV5_11
open KUOS.DependentOriginationExactUniversalClassificationInterfaceV5_17
open KUOS.DependentOriginationClassificationWhiteheadBiequivalenceV5_27
open KUOS.DependentOriginationExactLiftableActualLiftBiadjunctionTriangulatorsV5_58
open KUOS.DependentOriginationCoherentBiadjunctionActualLiftV5_101

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000

section
universe u v uH vH uW
variable {Context : Type u} [Category.{v} Context]
variable {W : MorphismProperty Context}
variable (A : RefinementAtlas.{u, max u v, uH} (LocalizedContext W))

section Stack
variable (X Y : DependentOriginationCompletion2.{u, v, uH, uH, vH} (W := W) A)

abbrev stackRestriction : RawHigherContextualSystem.{u, v, uH, vH} (Context := Context) :=
  restrictHigherLocalizedSystem W (higherStackObjectVal (W := W) A X)

/-- The full induced bicategory wraps both levels of the hom category. -/
def stackHomForget : (X ⟶ Y) ⥤
    (higherStackObjectVal (W := W) A X ⟶ higherStackObjectVal (W := W) A Y) where
  obj f := f.hom
  map α := α.hom
  map_id _ := rfl
  map_comp _ _ := rfl

def stackHomEquivalence : (X ⟶ Y) ≌
    (higherStackObjectVal (W := W) A X ⟶ higherStackObjectVal (W := W) A Y) := by
  let F := stackHomForget (W := W) A X Y
  let ff : F.FullyFaithful :=
    { preimage := fun α => ⟨α⟩
      map_preimage := fun _ => rfl
      preimage_map := fun _ => rfl }
  letI : F.Full := ff.full
  letI : F.Faithful := ff.faithful
  letI : F.EssSurj := by
    constructor
    intro f
    exact ⟨completion2MkHom (W := W) A (X := X) (Y := Y) f, ⟨Iso.refl f⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence

/-- For any pair of stacks, restriction gives an equivalence on hom
categories, including all modifications. No extra hypotheses on the atlas. -/
def stackRestrictionEquivalence : (X ⟶ Y) ≌
    (stackRestriction (W := W) A X ⟶ stackRestriction (W := W) A Y) := by
  let R := higherLocalizedRestrictionHomFunctor (W := W)
    (higherStackObjectVal (W := W) A X) (higherStackObjectVal (W := W) A Y)
  letI : R.IsEquivalence :=
    exactUniversalAmbientRestrictionHomEquivalence_canonical.{u, v, uH, vH} (W := W) A X Y
  exact (stackHomEquivalence (W := W) A X Y).trans R.asEquivalence

theorem stackRestrictionEquivalence_functor :
    (stackRestrictionEquivalence (W := W) A X Y).functor =
      stackHomForget (W := W) A X Y ⋙ higherLocalizedRestrictionHomFunctor (W := W)
        (higherStackObjectVal (W := W) A X) (higherStackObjectVal (W := W) A Y) :=
  rfl
end Stack

variable {WorldLabel : Type uW} {PresentationLabel : Type uP}

section Labels
variable (X Y : LocalizedClassificationObject.{u, v, uH, vH, uW, uP}
  (W := W) A WorldLabel PresentationLabel)

/-- Forgetting the equality proof on a labelled 1-cell. -/
def labelledStackHomForget : (X ⟶ Y) ⥤ (X.carrier ⟶ Y.carrier) where
  obj f := f.map
  map α := α.cell
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Equality of the external labels rewraps *every* underlying stack map. -/
def labelledStackHomEquivalence (h : X.label = Y.label) :
    (X ⟶ Y) ≌ (X.carrier ⟶ Y.carrier) := by
  let F := labelledStackHomForget (W := W) A X Y
  let ff : F.FullyFaithful :=
    { preimage := fun α => ⟨α⟩
      map_preimage := fun _ => rfl
      preimage_map := fun _ => rfl }
  letI : F.Full := ff.full
  letI : F.Faithful := ff.faithful
  letI : F.EssSurj := by
    constructor
    intro f
    exact ⟨⟨h, f⟩, ⟨Iso.refl f⟩⟩
  letI : F.IsEquivalence := {}
  exact F.asEquivalence

theorem noLabelledStackMap (h : X.label ≠ Y.label) : IsEmpty (X ⟶ Y) :=
  ⟨fun f => h f.label_eq⟩
end Labels

section Actual
variable (X Y : ActualLiftSource.{u, v, uH, vH, uW, uP}
  (W := W) A WorldLabel PresentationLabel)

/-- The v5.101 actual lift followed by the v5.27 classification realization. -/
abbrev actualLabelledStack :
    LocalizedClassificationObject.{u, v, uH, vH, uW, uP}
      (W := W) A WorldLabel PresentationLabel :=
  (exactUniversalClassificationWhiteheadBiequivalence (W := W) A).forward.obj
    ((actualLiftCoherentBiadjunctionDatum (W := W) A
      (WorldLabel := WorldLabel) (PresentationLabel := PresentationLabel)).datum.base.whitehead.forward.obj X)

/-- Both classification equivalences are defined even across different labels. -/
def actualLabelledStackEquivalence : (X ⟶ Y) ≌
    (actualLabelledStack (W := W) A X ⟶ actualLabelledStack (W := W) A Y) := by
  let D := (actualLiftCoherentBiadjunctionDatum.{u, v, uH, vH, uW, uP}
    (W := W) A (WorldLabel := WorldLabel)
    (PresentationLabel := PresentationLabel)).datum.base.whitehead
  exact (D.homEquiv X Y).trans
    ((exactUniversalClassificationWhiteheadBiequivalence (W := W) A
      (WorldLabel := WorldLabel) (PresentationLabel := PresentationLabel)).homEquiv
        (D.forward.obj X) (D.forward.obj Y))

abbrev actualRestrictedStack :=
  stackRestriction (W := W) A (actualLabelledStack (W := W) A X).carrier

/-- The local equivalence from actual lifts to restrictions of the actual
stack carriers. Label equality is used exactly at the forgetful stage. -/
def actualRestrictionEquivalence (h : X.label = Y.label) :
    (X ⟶ Y) ≌ (actualRestrictedStack (W := W) A X ⟶ actualRestrictedStack (W := W) A Y) :=
  let U := actualLabelledStack (W := W) A X
  let V := actualLabelledStack (W := W) A Y
  ((actualLabelledStackEquivalence (W := W) A X Y).trans
    (labelledStackHomEquivalence (W := W) A U V h)).trans
      (stackRestrictionEquivalence (W := W) A U.carrier V.carrier)

/-- The forward functor on actual 1-cells uses their specified lift. -/
theorem actualRestrictionEquivalence_obj (h : X.label = Y.label) (f : X ⟶ Y) :
    (actualRestrictionEquivalence (W := W) A X Y h).functor.obj f =
      restrictHigherLocalizedStrongTrans (W := W) f.actualLift.map.lift.hom :=
  rfl

/-- On 2-cells it restricts the actual lifted modification. -/
theorem actualRestrictionEquivalence_map (h : X.label = Y.label)
    {f g : X ⟶ Y} (α : f ⟶ g) :
    (actualRestrictionEquivalence (W := W) A X Y h).functor.map α =
      restrictHigherLocalizedModification (W := W) α.cell.lift.hom :=
  rfl
end Actual
end


/- The two restrictions interact. A modification can be specified entirely
on C60 global vertices by cells of the raw contextual systems. Its precise
compatibility test is imposed only on global paths, with the two composites
compared after restriction to raw systems. -/
section Joint
universe jU jV jH jL
variable {C : Type jU} [Category.{jV} C] {W : MorphismProperty C}
variable (A : RefinementAtlas.{jU, max jU jV, jH} (LocalizedContext W))
variable {a b : Fin 9}
variable (F G : Pseudofunctor (SelectedV716Vertex a b)
  (DependentOriginationCompletion2.{jU, jV, jH, jH, jL} (W := W) A))

abbrev observeAt (x y : SelectedV717Vertex a b) :=
  (stackRestrictionEquivalence (W := W) A
    (F.obj ((selectedV717Comparison a b).obj x))
    (G.obj ((selectedV717Comparison a b).obj y))).functor

variable {α β : F ⟶ G}
variable (p : ∀ x : SelectedV717Vertex a b,
  (observeAt (W := W) A F G x x).obj (α.app ((selectedV717Comparison a b).obj x)) ⟶
  (observeAt (W := W) A F G x x).obj (β.app ((selectedV717Comparison a b).obj x)))

abbrev decodeAt (x : SelectedV717Vertex a b) :
    α.app ((selectedV717Comparison a b).obj x) ⟶ β.app ((selectedV717Comparison a b).obj x) :=
  (observeAt (W := W) A F G x x).preimage (p x)

def rawCompatible : Prop :=
  ∀ {x y : SelectedV717Vertex a b} (f : x ⟶ y),
    (observeAt (W := W) A F G x y).map
        (F.map ((selectedV717Comparison a b).map f) ◁ decodeAt (W := W) A F G (α := α) (β := β) p y ≫
          (β.naturality ((selectedV717Comparison a b).map f)).hom) =
      (observeAt (W := W) A F G x y).map
        ((α.naturality ((selectedV717Comparison a b).map f)).hom ≫
          decodeAt (W := W) A F G (α := α) (β := β) p x ▷ G.map ((selectedV717Comparison a b).map f))

theorem physicalStackCriterion :
    (∃! n : α ⟶ β, ∀ x : SelectedV717Vertex a b,
      (observeAt (W := W) A F G x x).map (n.as.app ((selectedV717Comparison a b).obj x)) = p x) ↔
      rawCompatible (W := W) A F G (α := α) (β := β) p := by
  let K := selectedV717Comparison a b
  have component : ∀ n : α ⟶ β,
      (∀ x : SelectedV717Vertex a b, (observeAt (W := W) A F G x x).map (n.as.app (K.obj x)) = p x) →
        ∀ x : SelectedV717Vertex a b, n.as.app (K.obj x) = decodeAt (W := W) A F G (α := α) (β := β) p x := by
    intro n h x
    apply (observeAt (W := W) A F G x x).map_injective
    exact (h x).trans ((observeAt (W := W) A F G x x).map_preimage (p x)).symm
  constructor
  · rintro ⟨n, hn, _⟩ x y f
    rw [← component n hn y, ← component n hn x]
    exact congrArg (fun z => (observeAt (W := W) A F G x y).map z) (n.as.naturality (K.map f))
  · intro h
    let m : (higherRestriction K F G).obj α ⟶ (higherRestriction K F G).obj β := ⟨{
      app := fun x => decodeAt (W := W) A F G (α := α) (β := β) p x
      naturality := fun {x y} f => (observeAt (W := W) A F G x y).map_injective (h f) }⟩
    obtain ⟨n, hn, hu⟩ := physicalModificationUnique (a := a) (b := b) F G (α := α) (β := β) m
    refine ⟨n, ?_, ?_⟩
    · intro x
      have hx : n.as.app (K.obj x) = decodeAt (W := W) A F G (α := α) (β := β) p x :=
        congrArg (fun z : (higherRestriction K F G).obj α ⟶ (higherRestriction K F G).obj β => z.as.app x) hn
      exact (congrArg (observeAt (W := W) A F G x x).map hx).trans
        ((observeAt (W := W) A F G x x).map_preimage (p x))
    · intro n' hn'
      exact hu n' (Pseudofunctor.StrongTrans.homCategory.ext (component n' hn'))
end Joint

#print axioms familyDescent
#print axioms higherRestriction
#print axioms modificationTransport
#print axioms modificationDescent
#print axioms higherFullyFaithful
#print axioms liftLocalIso
#print axioms liftLocalIso_image
#print axioms squareLeft
#print axioms squareRight
#print axioms squareIso
#print axioms liftSquareIso
#print axioms liftSquare
#print axioms liftSquare_image
#print axioms liftSquare_natural
#print axioms liftSquare_cancel
#print axioms liftSquare_id
#print axioms liftSquare_comp_image
#print axioms liftSquare_comp_left
#print axioms liftSquare_comp_right
#print axioms liftSquare_comp
#print axioms pairDescent
#print axioms strongDescent
#print axioms higherRepresentation
#print axioms physicalBijection
#print axioms physicalHigherRepresentation
#print axioms physicalModificationUnique
#print axioms stackRestriction
#print axioms stackHomForget
#print axioms stackHomEquivalence
#print axioms stackRestrictionEquivalence
#print axioms stackRestrictionEquivalence_functor
#print axioms labelledStackHomForget
#print axioms labelledStackHomEquivalence
#print axioms noLabelledStackMap
#print axioms actualLabelledStack
#print axioms actualLabelledStackEquivalence
#print axioms actualRestrictedStack
#print axioms actualRestrictionEquivalence
#print axioms actualRestrictionEquivalence_obj
#print axioms actualRestrictionEquivalence_map
#print axioms observeAt
#print axioms decodeAt
#print axioms rawCompatible
#print axioms physicalStackCriterion
end
end KUOS.Architecture.DependentOriginationEtaV2
