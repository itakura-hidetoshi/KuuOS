import KUOS.Architecture.DependentOriginationEtaV4
import KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61

/-!
# Small Cat-weighted bicolimits over an ordinary index category

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

The objects are triples. The arrows are small terms modulo agreement in
all small pseudocones. That agreement lives in Prop. There is no assumption
that the quotient is universal. We construct its cone, prove the two
inverse comparisons, and keep all modifications, including noninvertible ones.
-/

namespace KUOS.Architecture.DependentOriginationEtaV5
open CategoryTheory CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans

set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section CovariantHom
universe uHom

variable {L : Type uHom} [Category.{uHom} L]
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uHom,uHom})

def homOp {a b : LocallyDiscrete L} (f : a ⟶ b) :
    LocallyDiscrete.mk (op b.as) ⟶ LocallyDiscrete.mk (op a.as) :=
  f.as.op.toLoc

def homOpCell {a b : LocallyDiscrete L} {f g : a ⟶ b} (η : f ⟶ g) :
    homOp f ⟶ homOp g :=
  eqToHom (congrArg homOp (LocallyDiscrete.eq_of_hom η))

def homPre (B : Cat.{uHom,uHom}) {C D : Cat.{uHom,uHom}} (p : C ⟶ D) :
    Cat.of (D ⥤ B) ⟶ Cat.of (C ⥤ B) :=
  ((CategoryTheory.Functor.whiskeringLeft C D B).obj p.toFunctor).toCatHom

def homPreIso (B : Cat.{uHom,uHom}) {C D : Cat.{uHom,uHom}}
    {p q : C ⟶ D} (m : p ≅ q) : homPre B p ≅ homPre B q :=
  Cat.Hom.isoMk ((CategoryTheory.Functor.whiskeringLeft C D B).mapIso
    (Cat.Hom.toNatIso m))

def homArrowCell (B : Cat.{uHom,uHom}) {a b : LocallyDiscrete L}
    {f g : a ⟶ b} (η : f ⟶ g) :
    homPre B (G.map (homOp f)) ⟶ homPre B (G.map (homOp g)) :=
  ((CategoryTheory.Functor.whiskeringLeft (G.obj ⟨op b.as⟩) (G.obj ⟨op a.as⟩) B).map
    (G.map₂ (homOpCell η)).toNatTrans).toCatHom₂

theorem homArrowCell_id (B : Cat.{uHom,uHom}) {a b : LocallyDiscrete L}
    (f : a ⟶ b) : homArrowCell G B (𝟙 f) = 𝟙 (homPre B (G.map (homOp f))) := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext T
  apply NatTrans.ext
  funext y
  change T.map ((G.map₂ (homOpCell (𝟙 f))).toNatTrans.app y) = 𝟙 _
  rw [show homOpCell (𝟙 f) = 𝟙 (homOp f) from Subsingleton.elim _ _, G.map₂_id]
  exact T.map_id _

theorem homReverseAssoc {a b c d : LocallyDiscrete Lᵒᵖ}
    (p : a ⟶ b) (q : b ⟶ c) (r : c ⟶ d) :
    G.map₂ (α_ p q r).inv =
      (G.mapComp p (q ≫ r)).hom ≫ G.map p ◁ (G.mapComp q r).hom ≫
      (α_ (G.map p) (G.map q) (G.map r)).inv ≫
      (G.mapComp p q).inv ▷ G.map r ≫ (G.mapComp (p ≫ q) r).inv := by
  rw [← Category.assoc (G.mapComp p (q ≫ r)).hom (G.map p ◁ (G.mapComp q r).hom),
    G.mapComp_assoc_right_hom]
  simp only [Category.assoc, Iso.hom_inv_id_assoc, hom_inv_whiskerRight_assoc,
    Iso.hom_inv_id, Category.comp_id]

/-- A contravariant weight acts covariantly on functors to a fixed category.
Its unit and composition constraints act by applying the test functor. -/
def homDiagram (B : Cat.{uHom,uHom}) :
    Pseudofunctor (LocallyDiscrete L) Cat.{uHom,uHom} where
  obj a := Cat.of (G.obj ⟨op a.as⟩ ⥤ B)
  map f := homPre B (G.map (homOp f))
  map₂ η := homArrowCell G B η
  mapId a := homPreIso B (G.mapId ⟨op a.as⟩)
  mapComp f g := homPreIso B (G.mapComp (homOp g) (homOp f))
  map₂_id f := homArrowCell_id G B f
  map₂_comp {a b f g h} η θ := by
    obtain rfl := LocallyDiscrete.eq_of_hom η
    obtain rfl := LocallyDiscrete.eq_of_hom θ
    rw [show η = 𝟙 f from Subsingleton.elim _ _, show θ = 𝟙 f from Subsingleton.elim _ _,
      Category.id_comp, homArrowCell_id, Category.id_comp]
  map₂_whisker_left {a b c} f {g h} η := by
    obtain rfl := LocallyDiscrete.eq_of_hom η
    rw [show f ◁ η = 𝟙 (f ≫ g) from Subsingleton.elim _ _,
      show η = 𝟙 g from Subsingleton.elim _ _, homArrowCell_id, homArrowCell_id,
      Bicategory.whiskerLeft_id, Category.id_comp, Iso.hom_inv_id]
  map₂_whisker_right {a b c f g} η h := by
    obtain rfl := LocallyDiscrete.eq_of_hom η
    rw [show η ▷ h = 𝟙 (f ≫ h) from Subsingleton.elim _ _,
      show η = 𝟙 f from Subsingleton.elim _ _, homArrowCell_id, homArrowCell_id,
      Bicategory.id_whiskerRight, Category.id_comp, Iso.hom_inv_id]
  map₂_associator {a b c d} f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let p := homOp h
    let q := homOp g
    let r := homOp f
    have e := congrArg (fun t => t.toNatTrans.app y) (homReverseAssoc G p q r)
    change (G.map₂ (α_ p q r).inv).toNatTrans.app y =
      (G.mapComp p (q ≫ r)).hom.toNatTrans.app y ≫
      (G.mapComp q r).hom.toNatTrans.app ((G.map p).toFunctor.obj y) ≫ 𝟙 _ ≫
      (G.map r).toFunctor.map ((G.mapComp p q).inv.toNatTrans.app y) ≫
      (G.mapComp (p ≫ q) r).inv.toNatTrans.app y at e
    have k : homOpCell (α_ f g h).hom = (α_ p q r).inv := Subsingleton.elim _ _
    change T.map ((G.map₂ (homOpCell (α_ f g h).hom)).toNatTrans.app y) =
      T.map ((G.mapComp p (q ≫ r)).hom.toNatTrans.app y) ≫
      T.map ((G.mapComp q r).hom.toNatTrans.app ((G.map p).toFunctor.obj y)) ≫ 𝟙 _ ≫
      T.map ((G.map r).toFunctor.map ((G.mapComp p q).inv.toNatTrans.app y)) ≫
      T.map ((G.mapComp (p ≫ q) r).inv.toNatTrans.app y)
    rw [k, e]
    simp only [CategoryTheory.Functor.map_comp, CategoryTheory.Functor.map_id]
  map₂_left_unitor {a b} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let p := homOp f
    let z := LocallyDiscrete.mk (op a.as)
    have e := congrArg (fun t => t.toNatTrans.app y) (G.map₂_right_unitor p)
    change (G.map₂ (ρ_ p).hom).toNatTrans.app y =
      (G.mapComp p (𝟙 z)).hom.toNatTrans.app y ≫
      (G.mapId z).hom.toNatTrans.app ((G.map p).toFunctor.obj y) ≫ 𝟙 _ at e
    have k : homOpCell (λ_ f).hom = (ρ_ p).hom := Subsingleton.elim _ _
    change T.map ((G.map₂ (homOpCell (λ_ f).hom)).toNatTrans.app y) =
      T.map ((G.mapComp p (𝟙 z)).hom.toNatTrans.app y) ≫
      T.map ((G.mapId z).hom.toNatTrans.app ((G.map p).toFunctor.obj y)) ≫ 𝟙 _
    rw [k, e]
    simp only [CategoryTheory.Functor.map_comp, CategoryTheory.Functor.map_id]
  map₂_right_unitor {a b} f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let p := homOp f
    let z := LocallyDiscrete.mk (op b.as)
    have e := congrArg (fun t => t.toNatTrans.app y) (G.map₂_left_unitor p)
    change (G.map₂ (λ_ p).hom).toNatTrans.app y =
      (G.mapComp (𝟙 z) p).hom.toNatTrans.app y ≫
      (G.map p).toFunctor.map ((G.mapId z).hom.toNatTrans.app y) ≫ 𝟙 _ at e
    have k : homOpCell (ρ_ f).hom = (λ_ p).hom := Subsingleton.elim _ _
    change T.map ((G.map₂ (homOpCell (ρ_ f).hom)).toNatTrans.app y) =
      T.map ((G.mapComp (𝟙 z) p).hom.toNatTrans.app y) ≫
      T.map ((G.map p).toFunctor.map ((G.mapId z).hom.toNatTrans.app y)) ≫ 𝟙 _
    rw [k, e]
    simp only [CategoryTheory.Functor.map_comp, CategoryTheory.Functor.map_id]

variable {B D : Cat.{uHom,uHom}}

/-- Postcomposition commutes with the precomposition action on the nose. -/
def postDiagram (F : B ⥤ D) : homDiagram G B ⟶ homDiagram G D where
  app a := ((CategoryTheory.Functor.whiskeringRight (G.obj ⟨op a.as⟩) B D).obj F).toCatHom
  naturality _ := Iso.refl _
  naturality_naturality {a b f g} η := by
    obtain rfl := LocallyDiscrete.eq_of_hom η
    rw [show η = 𝟙 f from Subsingleton.elim _ _, (homDiagram G B).map₂_id,
      (homDiagram G D).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let k := (G.mapId ⟨op a.as⟩).hom.toNatTrans.app y
    change 𝟙 _ ≫ F.map (T.map k) = F.map (T.map k) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext T
    apply NatTrans.ext
    funext y
    let k := (G.mapComp (homOp g) (homOp f)).hom.toNatTrans.app y
    change 𝟙 _ ≫ F.map (T.map k) = F.map (T.map k) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]

/-- A transformation of test functors acts by a modification. -/
def postCell {F K : B ⥤ D} (m : F ⟶ K) : postDiagram G F ⟶ postDiagram G K where
  as := {
    app a := ((CategoryTheory.Functor.whiskeringRight (G.obj ⟨op a.as⟩) B D).map m).toCatHom₂
    naturality {a b} f := by
      apply Cat.Hom₂.ext
      apply NatTrans.ext
      funext T
      apply NatTrans.ext
      funext y
      let t := T.obj ((G.map (homOp f)).toFunctor.obj y)
      change m.app t ≫ 𝟙 _ = 𝟙 _ ≫ m.app t
      simp only [Category.id_comp, Category.comp_id] }

end CovariantHom

section SmallTensor
universe uT
variable {L : Type uT} [Category.{uT} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uT,uT})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uT,uT})

/-- The two entries of a tensor generator live over the same index. -/
structure Point where
  a : LocallyDiscrete L
  x : X.obj a
  y : G.obj ⟨op a.as⟩

/-- Small syntax, with no cancellation or equations imposed yet. -/
inductive Term : Point X G → Point X G → Type uT
  | nil (s : Point X G) : Term s s
  | left (a : LocallyDiscrete L) {x x' : X.obj a} (k : x ⟶ x') (y : G.obj ⟨op a.as⟩) :
      Term ⟨a,x,y⟩ ⟨a,x',y⟩
  | right (a : LocallyDiscrete L) (x : X.obj a) {y y' : G.obj ⟨op a.as⟩} (k : y ⟶ y') :
      Term ⟨a,x,y⟩ ⟨a,x,y'⟩
  | cross {a b : LocallyDiscrete L} (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
      Term ⟨b,(X.map f).toFunctor.obj x,y⟩ ⟨a,x,(G.map f.as.op.toLoc).toFunctor.obj y⟩
  | back {a b : LocallyDiscrete L} (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
      Term ⟨a,x,(G.map f.as.op.toLoc).toFunctor.obj y⟩ ⟨b,(X.map f).toFunctor.obj x,y⟩
  | mul {s t r : Point X G} (p : Term s t) (q : Term t r) : Term s r

variable {X G} {B : Cat.{uT,uT}} (T : X ⟶ homDiagram G B)

def evalPoint (s : Point X G) : B :=
  ((T.app s.a).toFunctor.obj s.x).obj s.y

def evalTerm (T : X ⟶ homDiagram G B) {s t : Point X G} (p : Term X G s t) : evalPoint T s ⟶ evalPoint T t :=
  match p with
  | .nil _ => 𝟙 _
  | .left a k y => ((T.app a).toFunctor.map k).app y
  | .right a x k => ((T.app a).toFunctor.obj x).map k
  | .cross f x y => ((T.naturality f).hom.toNatTrans.app x).app y
  | .back f x y => ((T.naturality f).inv.toNatTrans.app x).app y
  | .mul p q => evalTerm T p ≫ evalTerm T q
termination_by structural p

/-- Quantifying over test categories here does not raise the hom universe. -/
def tested (s t : Point X G) : Setoid (Term X G s t) where
  r p q := ∀ (D : Cat.{uT,uT}) (U : X ⟶ homDiagram G D), evalTerm U p = evalTerm U q
  iseqv :=
    { refl := fun _ _ _ => rfl
      symm := fun e D U => (e D U).symm
      trans := fun e e' D U => (e D U).trans (e' D U) }

abbrev TensorHom (s t : Point X G) := _root_.Quotient (tested s t)

def termClass {s t : Point X G} (p : Term X G s t) : TensorHom s t :=
  _root_.Quotient.mk (tested s t) p

def descendTerm {s t : Point X G} : TensorHom s t → (evalPoint T s ⟶ evalPoint T t) :=
  _root_.Quotient.lift (evalTerm T) (fun _ _ e => e B T)

theorem descendTerm_ext {s t : Point X G} {p q : TensorHom s t}
    (h : ∀ (D : Cat.{uT,uT}) (U : X ⟶ homDiagram G D), descendTerm U p = descendTerm U q) :
    p = q := by
  induction p using _root_.Quotient.inductionOn with
  | _ p =>
    induction q using _root_.Quotient.inductionOn with
    | _ q => exact _root_.Quotient.sound h

def tensorComp {s t v : Point X G} : TensorHom s t → TensorHom t v → TensorHom s v :=
  _root_.Quotient.lift₂ (fun p q => termClass (.mul p q)) (by
    intro p q p' q' hp hq
    apply _root_.Quotient.sound
    intro D U
    change evalTerm U p ≫ evalTerm U q = evalTerm U p' ≫ evalTerm U q'
    rw [hp D U, hq D U])

theorem descendTerm_comp {s t v : Point X G} (p : TensorHom s t) (q : TensorHom t v) :
    descendTerm T (tensorComp p q) = descendTerm T p ≫ descendTerm T q := by
  induction p using _root_.Quotient.inductionOn with
  | _ p =>
    induction q using _root_.Quotient.inductionOn with
    | _ q => rfl

variable (X G)
@[reducible] def tensorCategory : Category.{uT} (Point X G) where
  Hom := TensorHom
  id s := termClass (.nil s)
  comp := tensorComp
  id_comp := by
    intro s t p
    apply descendTerm_ext
    intro D U
    rw [descendTerm_comp]
    exact Category.id_comp (descendTerm U p)
  comp_id := by
    intro s t p
    apply descendTerm_ext
    intro D U
    rw [descendTerm_comp]
    exact Category.comp_id (descendTerm U p)
  assoc := by
    intro s t v z p q r
    apply descendTerm_ext
    intro D U
    simp only [descendTerm_comp, Category.assoc]

def tensor : Cat.{uT,uT} :=
  letI := tensorCategory X G
  Cat.of (Point X G)

def pt (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩) : tensor X G :=
  (⟨a,x,y⟩ : Point X G)

def leftLeg (a : LocallyDiscrete L) {x x' : X.obj a} (k : x ⟶ x') (y : G.obj ⟨op a.as⟩) :
    pt X G a x y ⟶ pt X G a x' y :=
  termClass (X := X) (G := G) (.left a k y)

def rightLeg (a : LocallyDiscrete L) (x : X.obj a) {y y' : G.obj ⟨op a.as⟩} (k : y ⟶ y') :
    pt X G a x y ⟶ pt X G a x y' :=
  termClass (X := X) (G := G) (.right a x k)

def crossLeg {a b : LocallyDiscrete L} (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    pt X G b ((X.map f).toFunctor.obj x) y ⟶ pt X G a x ((G.map f.as.op.toLoc).toFunctor.obj y) :=
  termClass (X := X) (G := G) (.cross f x y)

def backLeg {a b : LocallyDiscrete L} (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    pt X G a x ((G.map f.as.op.toLoc).toFunctor.obj y) ⟶ pt X G b ((X.map f).toFunctor.obj x) y :=
  termClass (X := X) (G := G) (.back f x y)

variable {X G}
def realize (T : X ⟶ homDiagram G B) : tensor X G ⥤ B where
  obj s := evalPoint T s
  map p := descendTerm T p
  map_id _ := rfl
  map_comp p q := descendTerm_comp T p q

theorem realize_obj (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩) :
    (realize T).obj (pt X G a x y) = ((T.app a).toFunctor.obj x).obj y := rfl

@[simp] theorem realize_left (a : LocallyDiscrete L) {x x' : X.obj a}
    (k : x ⟶ x') (y : G.obj ⟨op a.as⟩) :
    (realize T).map (leftLeg X G a k y) = ((T.app a).toFunctor.map k).app y := rfl

@[simp] theorem realize_right (a : LocallyDiscrete L) (x : X.obj a)
    {y y' : G.obj ⟨op a.as⟩} (k : y ⟶ y') :
    (realize T).map (rightLeg X G a x k) = ((T.app a).toFunctor.obj x).map k := rfl

@[simp] theorem realize_cross {a b : LocallyDiscrete L} (f : a ⟶ b)
    (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    (realize T).map (crossLeg X G f x y) = ((T.naturality f).hom.toNatTrans.app x).app y := rfl

@[simp] theorem realize_back {a b : LocallyDiscrete L} (f : a ⟶ b)
    (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    (realize T).map (backLeg X G f x y) = ((T.naturality f).inv.toNatTrans.app x).app y := rfl

theorem tensor_ext {s t : tensor X G} {p q : s ⟶ t}
    (h : ∀ (D : Cat.{uT,uT}) (U : X ⟶ homDiagram G D), (realize U).map p = (realize U).map q) :
    p = q :=
  descendTerm_ext (X := X) (G := G) h

theorem tensor_induction {P : ∀ {s t : tensor X G}, (s ⟶ t) → Prop}
    (hid : ∀ s, P (𝟙 s))
    (hleft : ∀ (a : LocallyDiscrete L) {x x' : X.obj a} (k : x ⟶ x') y, P (leftLeg X G a k y))
    (hright : ∀ (a : LocallyDiscrete L) x {y y' : G.obj ⟨op a.as⟩} (k : y ⟶ y'),
      P (rightLeg X G a x k))
    (hcross : ∀ {a b : LocallyDiscrete L} (f : a ⟶ b) x y, P (crossLeg X G f x y))
    (hback : ∀ {a b : LocallyDiscrete L} (f : a ⟶ b) x y, P (backLeg X G f x y))
    (hcomp : ∀ {s t v : tensor X G} (p : s ⟶ t) (q : t ⟶ v), P p → P q → P (p ≫ q))
    {s t : tensor X G} (p : s ⟶ t) : P p := by
  have aux : ∀ {i j : Point X G} (q : Term X G i j), @P i j (termClass q) := by
    intro i j q
    induction q with
    | nil r => exact hid r
    | left a k y => exact hleft a k y
    | right a x k => exact hright a x k
    | cross f x y => exact hcross f x y
    | back f x y => exact hback f x y
    | mul r u hr hu => exact hcomp (termClass r) (termClass u) hr hu
  exact _root_.Quotient.inductionOn (motive := fun q : TensorHom (X := X) (G := G) s t =>
    @P s t q) p (fun q => aux q)

end SmallTensor

section ConeFibre
universe uFibre
variable {L : Type uFibre} [Category.{uFibre} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uFibre,uFibre})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uFibre,uFibre})

/-- At a fixed point of the weight, the right generators give a functor. -/
def coneRight (a : LocallyDiscrete L) (x : X.obj a) :
    G.obj ⟨op a.as⟩ ⥤ tensor X G where
  obj y := pt X G a x y
  map k := rightLeg X G a x k
  map_id y := by
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_id]
    exact CategoryTheory.Functor.map_id ((T.app a).toFunctor.obj x) y
  map_comp k l := by
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp]
    exact CategoryTheory.Functor.map_comp ((T.app a).toFunctor.obj x) k l

/-- The two fibre actions commute by naturality in every test cone. -/
def coneLeft (a : LocallyDiscrete L) {x x' : X.obj a} (k : x ⟶ x') :
    coneRight X G a x ⟶ coneRight X G a x' where
  app y := leftLeg X G a k y
  naturality y y' l := by
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp, (realize T).map_comp]
    exact NatTrans.naturality ((T.app a).toFunctor.map k) l

/-- The curried action of the two fibres at one index. -/
def coneFibre (a : LocallyDiscrete L) :
    X.obj a ⥤ (G.obj ⟨op a.as⟩ ⥤ tensor X G) where
  obj x := coneRight X G a x
  map k := coneLeft X G a k
  map_id x := by
    apply NatTrans.ext
    funext y
    change leftLeg X G a (𝟙 x) y = 𝟙 (pt X G a x y)
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_id]
    exact NatTrans.congr_app ((T.app a).toFunctor.map_id x) y
  map_comp k l := by
    apply NatTrans.ext
    funext y
    change leftLeg X G a (k ≫ l) y = leftLeg X G a k y ≫ leftLeg X G a l y
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp]
    exact NatTrans.congr_app ((T.app a).toFunctor.map_comp k l) y

/-- Component of the universal cone in Cat. -/
def coneApp (a : LocallyDiscrete L) :
    X.obj a ⟶ (homDiagram G (tensor X G)).obj a :=
  (coneFibre X G a).toCatHom

variable {a b : LocallyDiscrete L}

/-- Both inverse identities of the crossing follow from the test isomorphisms. -/
def coneCross (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    pt X G b ((X.map f).toFunctor.obj x) y ≅
    pt X G a x ((G.map f.as.op.toLoc).toFunctor.obj y) where
  hom := crossLeg X G f x y
  inv := backLeg X G f x y
  hom_inv_id := by
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp, (realize T).map_id]
    exact Iso.hom_inv_id_app_app (Cat.Hom.toNatIso (T.naturality f)) x y
  inv_hom_id := by
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp, (realize T).map_id]
    exact Iso.inv_hom_id_app_app (Cat.Hom.toNatIso (T.naturality f)) x y

/-- Naturality of the crossing in the contravariant fibre. -/
def coneCrossRight (f : a ⟶ b) (x : X.obj a) :
    coneRight X G b ((X.map f).toFunctor.obj x) ≅
      (G.map f.as.op.toLoc).toFunctor ⋙ coneRight X G a x :=
  NatIso.ofComponents (coneCross X G f x) (by
    intro y y' k
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp, (realize T).map_comp]
    exact NatTrans.app_naturality (T.naturality f).hom.toNatTrans x k)

/-- Naturality of the crossing in the covariant fibre. -/
def coneCrossLeft (f : a ⟶ b) :
    (X.map f).toFunctor ⋙ coneFibre X G b ≅
      coneFibre X G a ⋙ ((homDiagram G (tensor X G)).map f).toFunctor :=
  NatIso.ofComponents (coneCrossRight X G f) (by
    intro x x' k
    apply NatTrans.ext
    funext y
    change leftLeg X G b ((X.map f).toFunctor.map k) y ≫ crossLeg X G f x' y =
      crossLeg X G f x y ≫ leftLeg X G a k ((G.map f.as.op.toLoc).toFunctor.obj y)
    apply tensor_ext
    intro B T
    rewrite [(realize T).map_comp, (realize T).map_comp]
    exact NatTrans.naturality_app (T.naturality f).hom.toNatTrans y k)

/-- The invertible structure square of the universal cone. -/
def coneSquare (f : a ⟶ b) :
    X.map f ≫ coneApp X G b ≅ coneApp X G a ≫ (homDiagram G (tensor X G)).map f :=
  Cat.Hom.isoMk (coneCrossLeft X G f)

end ConeFibre

section UniversalCone

universe uCone

variable {L : Type uCone} [Category.{uCone} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uCone,uCone})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uCone,uCone})

/-- The two unit paths agree because every test cone identifies them. -/
theorem tensor_unit (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩) :
    crossLeg X G (𝟙 a) x y ≫
      rightLeg X G a x ((G.mapId ⟨op a.as⟩).hom.toNatTrans.app y) =
    leftLeg X G a ((X.mapId a).hom.toNatTrans.app x) y := by
  apply tensor_ext
  intro B T
  have h := congrArg (fun t => NatTrans.app (t.toNatTrans.app x) y) (T.naturality_id a)
  change ((T.naturality (𝟙 a)).hom.toNatTrans.app x).app y ≫
      ((T.app a).toFunctor.obj x).map ((G.mapId ⟨op a.as⟩).hom.toNatTrans.app y) =
    ((T.app a).toFunctor.map ((X.mapId a).hom.toNatTrans.app x)).app y ≫ 𝟙 _ ≫ 𝟙 _ at h
  simp only [Category.comp_id] at h
  rewrite [CategoryTheory.Functor.map_comp]
  exact h

/-- Composition of base arrows preserves the balancing isomorphisms, including
both pseudofunctor compositors. -/
theorem tensor_compositor {a b c : LocallyDiscrete L} (f : a ⟶ b) (g : b ⟶ c)
    (x : X.obj a) (y : G.obj ⟨op c.as⟩) :
    crossLeg X G (f ≫ g) x y ≫
      rightLeg X G a x ((G.mapComp g.as.op.toLoc f.as.op.toLoc).hom.toNatTrans.app y) =
    leftLeg X G c ((X.mapComp f g).hom.toNatTrans.app x) y ≫
      crossLeg X G g ((X.map f).toFunctor.obj x) y ≫
      crossLeg X G f x ((G.map g.as.op.toLoc).toFunctor.obj y) := by
  apply tensor_ext
  intro B T
  have h := congrArg (fun t => NatTrans.app (t.toNatTrans.app x) y) (T.naturality_comp f g)
  change ((T.naturality (f ≫ g)).hom.toNatTrans.app x).app y ≫
      ((T.app a).toFunctor.obj x).map
        ((G.mapComp g.as.op.toLoc f.as.op.toLoc).hom.toNatTrans.app y) =
    ((T.app c).toFunctor.map ((X.mapComp f g).hom.toNatTrans.app x)).app y ≫ 𝟙 _ ≫
      ((T.naturality g).hom.toNatTrans.app ((X.map f).toFunctor.obj x)).app y ≫ 𝟙 _ ≫
      ((T.naturality f).hom.toNatTrans.app x).app ((G.map g.as.op.toLoc).toFunctor.obj y) ≫
      𝟙 _ at h
  simp only [Category.id_comp, Category.comp_id] at h
  simp only [CategoryTheory.Functor.map_comp]
  exact h

/-- The fibres and balancing isomorphisms form a strong transformation over
the whole indexing category. -/
def universalCone : X ⟶ homDiagram G (tensor X G) where
  app a := coneApp X G a
  naturality f := coneSquare X G f
  naturality_naturality {a b f g} k := by
    obtain rfl := LocallyDiscrete.eq_of_hom k
    rw [show k = 𝟙 f from Subsingleton.elim _ _, X.map₂_id, (homDiagram G (tensor X G)).map₂_id]
    simp
  naturality_id a := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    change crossLeg X G (𝟙 a) x y ≫
        rightLeg X G a x ((G.mapId ⟨op a.as⟩).hom.toNatTrans.app y) =
      leftLeg X G a ((X.mapId a).hom.toNatTrans.app x) y ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.comp_id]
    exact tensor_unit X G a x y
  naturality_comp {a b c} f g := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    change crossLeg X G (f ≫ g) x y ≫
        rightLeg X G a x ((G.mapComp g.as.op.toLoc f.as.op.toLoc).hom.toNatTrans.app y) =
      leftLeg X G c ((X.mapComp f g).hom.toNatTrans.app x) y ≫ 𝟙 _ ≫
        crossLeg X G g ((X.map f).toFunctor.obj x) y ≫ 𝟙 _ ≫
        crossLeg X G f x ((G.map g.as.op.toLoc).toFunctor.obj y) ≫ 𝟙 _
    simp only [Category.id_comp, Category.comp_id]
    exact tensor_compositor X G f g x y

end UniversalCone

section RealizationOfModifications
universe uMod

variable {L : Type uMod} [Category.{uMod} L]
    {X : Pseudofunctor (LocallyDiscrete L) Cat.{uMod,uMod}}
    {G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uMod,uMod}}
    {B : Cat.{uMod,uMod}} {T U : X ⟶ homDiagram G B}

/-- Evaluate both variables of a modification at a point of the tensor. -/
def realizeComponent (m : T ⟶ U) (p : tensor X G) :
    (realize T).obj p ⟶ (realize U).obj p :=
  let q : Point X G := p
  NatTrans.app ((m.as.app q.a).toNatTrans.app q.x) q.y

/-- The reverse crossing requires invertibility of the two cone constraints.
The modification itself may be non-invertible. -/
theorem realizeReverseSquare (m : T ⟶ U) {a b : LocallyDiscrete L} (f : a ⟶ b) :
    (T.naturality f).inv ≫ X.map f ◁ m.as.app b =
      m.as.app a ▷ (homDiagram G B).map f ≫ (U.naturality f).inv := by
  rw [← cancel_epi (T.naturality f).hom, Iso.hom_inv_id_assoc,
    ← Category.assoc, ← m.as.naturality f, Category.assoc, Iso.hom_inv_id, Category.comp_id]

/-- Naturality on the two fibre directions and the two crossings propagates
to every arrow of the quotient by induction. -/
def realizeMap (m : T ⟶ U) : realize T ⟶ realize U where
  app := realizeComponent m
  naturality := by
    intro s t p
    refine tensor_induction (X := X) (G := G)
      (P := fun {i j} k => (realize T).map k ≫ realizeComponent m j =
        realizeComponent m i ≫ (realize U).map k) ?_ ?_ ?_ ?_ ?_ ?_ p
    · intro i
      rw [CategoryTheory.Functor.map_id, CategoryTheory.Functor.map_id,
        Category.id_comp, Category.comp_id]
    · intro a x x' k y
      exact NatTrans.naturality_app (m.as.app a).toNatTrans y k
    · intro a x y y' k
      exact NatTrans.app_naturality (m.as.app a).toNatTrans x k
    · intro a b f x y
      have h := congrArg (fun c => c.toNatTrans.app x) (m.as.naturality f).symm
      exact NatTrans.congr_app h y
    · intro a b f x y
      have h := congrArg (fun c => c.toNatTrans.app x) (realizeReverseSquare m f)
      exact NatTrans.congr_app h y
    · intro i j k r q hr hq
      rw [CategoryTheory.Functor.map_comp, CategoryTheory.Functor.map_comp,
        Category.assoc, hq, ← Category.assoc, hr, Category.assoc]

/-- Realization acts on the entire category of cones and modifications. -/
def realizeFunctor (X : Pseudofunctor (LocallyDiscrete L) Cat.{uMod,uMod})
    (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uMod,uMod}) (B : Cat.{uMod,uMod}) :
    (X ⟶ homDiagram G B) ⥤ (tensor X G ⥤ B) where
  obj T := realize T
  map m := realizeMap m
  map_id _ := by
    apply NatTrans.ext
    funext p
    rfl
  map_comp _ _ := by
    apply NatTrans.ext
    funext p
    rfl

end RealizationOfModifications

section UniversalProperty

universe uUniv

variable {L : Type uUniv} [Category.{uUniv} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uUniv,uUniv})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uUniv,uUniv})
  (B : Cat.{uUniv,uUniv})

/-- Restriction along the universal cone, including whiskering of arbitrary
natural transformations. -/
def restrictFunctor : (tensor X G ⥤ B) ⥤ (X ⟶ homDiagram G B) where
  obj F := universalCone X G ≫ postDiagram G F
  map m := universalCone X G ◁ postCell G m
  map_id _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    rfl
  map_comp _ _ := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    rfl

/-- The balancing constraint of the restricted cone computes to the original
functor applied to the crossing. -/
theorem realizeRestrictCross (F : tensor X G ⥤ B) {a b : LocallyDiscrete L}
    (f : a ⟶ b) (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    (realize ((restrictFunctor X G B).obj F)).map (crossLeg X G f x y) =
      F.map (crossLeg X G f x y) := by
  change (𝟙 _ ≫ F.map (crossLeg X G f x y) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) =
    F.map (crossLeg X G f x y)
  simp only [Category.id_comp, Category.comp_id]

/-- An arbitrary morphism in the tensor is recovered. Equality on the reverse
crossing follows from uniqueness of the inverse. -/
theorem realizeRestrictMap (F : tensor X G ⥤ B) {s t : tensor X G} (p : s ⟶ t) :
    (realize ((restrictFunctor X G B).obj F)).map p = F.map p := by
  let R := realize ((restrictFunctor X G B).obj F)
  refine tensor_induction (X := X) (G := G)
    (P := fun {_ _} k => R.map k = F.map k) ?_ ?_ ?_ ?_ ?_ ?_ p
  · intro i
    exact (R.map_id i).trans (F.map_id i).symm
  · intro a x x' k y
    rfl
  · intro a x y y' k
    rfl
  · intro a b f x y
    exact realizeRestrictCross X G B F f x y
  · intro a b f x y
    have h : R.mapIso (coneCross X G f x y) = F.mapIso (coneCross X G f x y) := by
      apply Iso.ext
      exact realizeRestrictCross X G B F f x y
    exact congrArg Iso.inv h
  · intro i j k r q hr hq
    rw [R.map_comp, F.map_comp, hr, hq]

/-- The unit at a functor is the identity on each point of the tensor. -/
def weightUnitAt (F : tensor X G ⥤ B) :
    F ≅ (realizeFunctor X G B).obj ((restrictFunctor X G B).obj F) := by
  refine NatIso.ofComponents (fun s => Iso.refl (F.obj s)) ?_
  intro s t p
  change F.map p ≫ 𝟙 (F.obj t) =
    𝟙 (F.obj s) ≫ (realize ((restrictFunctor X G B).obj F)).map p
  rw [Category.comp_id, Category.id_comp, realizeRestrictMap]

/-- The pointwise unit is natural in all functors out of the tensor. -/
def weightUnit : 𝟭 (tensor X G ⥤ B) ≅ restrictFunctor X G B ⋙ realizeFunctor X G B := by
  refine NatIso.ofComponents (weightUnitAt X G B) ?_
  intro F K m
  apply NatTrans.ext
  funext p
  change m.app p ≫ 𝟙 _ = 𝟙 _ ≫ m.app p
  rw [Category.comp_id, Category.id_comp]

/-- Realizing and then restricting a cone recovers each of its component
functors. The modification equation recovers its strong structure squares. -/
def weightCounitAt (T : X ⟶ homDiagram G B) :
    (restrictFunctor X G B).obj ((realizeFunctor X G B).obj T) ≅ T := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Iso.refl (T.app a)) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := NatTrans.app ((T.naturality f).hom.toNatTrans.app x) y
  change 𝟙 _ ≫ k = (𝟙 _ ≫ k ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _
  simp only [Category.id_comp, Category.comp_id]

/-- Compatibility with arbitrary modifications, including non-invertible ones. -/
def weightCounit : realizeFunctor X G B ⋙ restrictFunctor X G B ≅
    𝟭 (X ⟶ homDiagram G B) := by
  refine NatIso.ofComponents (weightCounitAt X G B) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := NatTrans.app ((m.as.app a).toNatTrans.app x) y
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- The universal property of the weighted bicolimit, as an equivalence of
categories. The explicit triangle preserves the chosen pointwise units. -/
def weightEquivalence : CategoryTheory.Equivalence (tensor X G ⥤ B) (X ⟶ homDiagram G B) where
  functor := restrictFunctor X G B
  inverse := realizeFunctor X G B
  unitIso := weightUnit X G B
  counitIso := weightCounit X G B
  functor_unitIso_comp F := by
    apply Pseudofunctor.StrongTrans.homCategory.ext
    intro a
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    exact Category.id_comp (𝟙 (F.obj (pt X G a x y)))

end UniversalProperty

section UniversalNaturality
universe uNatural

variable {L : Type uNatural} [Category.{uNatural} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uNatural,uNatural})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uNatural,uNatural})
  {B D E : Cat.{uNatural,uNatural}}

/-- The identity on the test category acts on the cone by the pointwise identity. -/
def conePostUnit (T : X ⟶ homDiagram G B) :
    T ≫ postDiagram G (𝟭 B) ≅ T := by
  refine Pseudofunctor.StrongTrans.isoMk (fun a => Iso.refl (T.app a)) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := NatTrans.app ((T.naturality f).hom.toNatTrans.app x) y
  change 𝟙 _ ≫ k = (𝟙 _ ≫ k ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _
  simp only [Category.id_comp, Category.comp_id]

/-- Comparing one postcomposition with two, for every cone. -/
def conePostComp (T : X ⟶ homDiagram G B) (F : B ⥤ D) (K : D ⥤ E) :
    T ≫ postDiagram G (F ⋙ K) ≅ (T ≫ postDiagram G F) ≫ postDiagram G K := by
  refine Pseudofunctor.StrongTrans.isoMk
    (fun a => Iso.refl (T.app a ≫ (postDiagram G (F ⋙ K)).app a)) ?_
  intro a b f
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := NatTrans.app ((T.naturality f).hom.toNatTrans.app x) y
  change 𝟙 _ ≫ 𝟙 _ ≫ K.map (𝟙 _ ≫ F.map k ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ =
    (𝟙 _ ≫ K.map (F.map k) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _) ≫ 𝟙 _
  simp only [Category.id_comp, Category.comp_id]

/-- The naturality square for restriction with respect to a test functor. -/
def restrictPost (F : B ⥤ D) :
    (CategoryTheory.Functor.whiskeringRight (tensor X G) B D).obj F ⋙ restrictFunctor X G D ≅
    restrictFunctor X G B ⋙ Bicategory.postcomp X (postDiagram G F) := by
  refine NatIso.ofComponents (fun S =>
    conePostComp X G (universalCone X G) S F) ?_
  intro S S' m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := F.map (m.app (pt X G a x y))
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- A non-invertible transformation between test functors is allowed. -/
theorem restrictPost_cell {F K : B ⥤ D} (m : F ⟶ K) (S : tensor X G ⥤ B) :
    (restrictFunctor X G D).map (CategoryTheory.Functor.whiskerLeft S m) ≫
      (restrictPost X G K).hom.app S =
    (restrictPost X G F).hom.app S ≫
      (restrictFunctor X G B).obj S ◁ postCell G m := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := m.app (S.obj (pt X G a x y))
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- Restriction preserves the chosen identity comparison. -/
theorem restrictPost_id (S : tensor X G ⥤ B) :
    (restrictPost X G (𝟭 B)).hom.app S ≫
      (conePostUnit X G ((restrictFunctor X G B).obj S)).hom =
    𝟙 ((restrictFunctor X G B).obj S) := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  exact Category.id_comp (𝟙 (S.obj (pt X G a x y)))

/-- Restriction preserves the chosen comparison for a composite. -/
theorem restrictPost_comp (S : tensor X G ⥤ B) (F : B ⥤ D) (K : D ⥤ E) :
    (restrictPost X G (F ⋙ K)).hom.app S ≫
      (conePostComp X G ((restrictFunctor X G B).obj S) F K).hom =
    (restrictPost X G K).hom.app (S ⋙ F) ≫
      (restrictPost X G F).hom.app S ▷ postDiagram G K := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let z := F.obj (S.obj (pt X G a x y))
  change 𝟙 (K.obj z) ≫ 𝟙 _ = 𝟙 _ ≫ K.map (𝟙 z)
  rw [K.map_id]

end UniversalNaturality

section BundledTarget

universe uBundle

/-- The covariant representable with ordinary functors and natural
transformations, as used in the tensor equivalence. -/
def covariantHom (A : Cat.{uBundle,uBundle}) :
    Pseudofunctor Cat.{uBundle,uBundle} Cat.{uBundle,uBundle} where
  obj B := Cat.of (A ⥤ B)
  map {B D} F := ((CategoryTheory.Functor.whiskeringRight A B D).obj F.toFunctor).toCatHom
  map₂ {B D F K} m :=
    ((CategoryTheory.Functor.whiskeringRight A B D).map m.toNatTrans).toCatHom₂
  map₂_id _ := rfl
  map₂_comp _ _ := rfl
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_whisker_left {B D E} F {K H} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext z
    let k := m.toNatTrans.app (F.toFunctor.obj (S.obj z))
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_whisker_right {B D E F K} m H := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext z
    let k := H.toFunctor.map (m.toNatTrans.app (S.obj z))
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_associator {B D E J} F K H := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext z
    let y := K.toFunctor.obj (F.toFunctor.obj (S.obj z))
    change 𝟙 (H.toFunctor.obj y) = 𝟙 _ ≫ H.toFunctor.map (𝟙 y) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp]
  map₂_left_unitor {B D} F := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext z
    change 𝟙 (F.toFunctor.obj (S.obj z)) = 𝟙 _ ≫ F.toFunctor.map (𝟙 (S.obj z)) ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp]
  map₂_right_unitor {B D} F := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    apply NatTrans.ext
    funext z
    change 𝟙 (F.toFunctor.obj (S.obj z)) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]

variable {L : Type uBundle} [Category.{uBundle} L]
  (X : Pseudofunctor (LocallyDiscrete L) Cat.{uBundle,uBundle})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uBundle,uBundle})

/-- Evaluation of a cone at a point of the tensor. -/
def coneValue {B : Cat.{uBundle,uBundle}} (T : X ⟶ homDiagram G B)
    (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩) : B :=
  (realize T).obj (pt X G a x y)

/-- The unit comparison is natural in the whole category of cones. -/
def coneTargetUnit (B : Cat.{uBundle,uBundle}) :
    Bicategory.postcomp X (postDiagram G (𝟭 B)) ≅ 𝟭 (X ⟶ homDiagram G B) := by
  refine NatIso.ofComponents (conePostUnit X G) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := NatTrans.app ((m.as.app a).toNatTrans.app x) y
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- The comparison for a pair of test functors is natural in every modification. -/
def coneTargetComp {B D E : Cat.{uBundle,uBundle}} (F : B ⥤ D) (K : D ⥤ E) :
    Bicategory.postcomp X (postDiagram G (F ⋙ K)) ≅
      Bicategory.postcomp X (postDiagram G F) ⋙ Bicategory.postcomp X (postDiagram G K) := by
  refine NatIso.ofComponents (fun T => conePostComp X G T F K) ?_
  intro T U m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := K.map (F.map (NatTrans.app ((m.as.app a).toNatTrans.app x) y))
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- Two natural transformations of functors between cone categories are
equal as soon as their components on cones agree at every pair of points. -/
theorem coneTargetExt {B D : Cat.{uBundle,uBundle}}
    {F K : Cat.of (X ⟶ homDiagram G B) ⟶ Cat.of (X ⟶ homDiagram G D)}
    {m n : F ⟶ K}
    (w : ∀ (T : X ⟶ homDiagram G B) (a : LocallyDiscrete L)
      (x : X.obj a) (y : G.obj ⟨op a.as⟩),
      NatTrans.app (((m.toNatTrans.app T).as.app a).toNatTrans.app x) y =
        NatTrans.app (((n.toNatTrans.app T).as.app a).toNatTrans.app x) y) : m = n := by
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext T
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  exact w T a x y

/-- Postcomposition makes the category of weighted cones a pseudofunctor
on small categories. -/
def coneTarget : Pseudofunctor Cat.{uBundle,uBundle} Cat.{uBundle,uBundle} where
  obj B := Cat.of (X ⟶ homDiagram G B)
  map F := (Bicategory.postcomp X (postDiagram G F.toFunctor)).toCatHom
  map₂ {B D F K} m :=
    (Bicategory.postcomposingCat X (homDiagram G B) (homDiagram G D)).map
      (postCell G m.toNatTrans)
  mapId B := Cat.Hom.isoMk (coneTargetUnit X G B)
  mapComp F K := Cat.Hom.isoMk (coneTargetComp X G F.toFunctor K.toFunctor)
  map₂_id {B D} F := by
    apply coneTargetExt X G (B := B) (D := D)
    intro T a x y
    rfl
  map₂_comp {B D F K H} m n := by
    apply coneTargetExt X G (B := B) (D := D)
    intro T a x y
    rfl
  map₂_whisker_left {B D E} F {K H} m := by
    apply coneTargetExt X G (B := B) (D := E)
    intro T a x y
    let k := m.toNatTrans.app (F.toFunctor.obj (coneValue X G T a x y))
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_whisker_right {B D E F K} m H := by
    apply coneTargetExt X G (B := B) (D := E)
    intro T a x y
    let k := H.toFunctor.map (m.toNatTrans.app (coneValue X G T a x y))
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_associator {B D E J} F K H := by
    apply coneTargetExt X G (B := B) (D := J)
    intro T a x y
    let z := K.toFunctor.obj (F.toFunctor.obj (coneValue X G T a x y))
    change 𝟙 (H.toFunctor.obj z) = 𝟙 _ ≫ H.toFunctor.map (𝟙 z) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp]
  map₂_left_unitor {B D} F := by
    apply coneTargetExt X G (B := B) (D := D)
    intro T a x y
    let z := coneValue X G T a x y
    change 𝟙 (F.toFunctor.obj z) = 𝟙 _ ≫ F.toFunctor.map (𝟙 z) ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp]
  map₂_right_unitor {B D} F := by
    apply coneTargetExt X G (B := B) (D := D)
    intro T a x y
    let z := coneValue X G T a x y
    change 𝟙 (F.toFunctor.obj z) = 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [Category.id_comp]

/-- The universal cone represents the entire target pseudofunctor. -/
def weightStrong : covariantHom (tensor X G) ⟶ coneTarget X G where
  app B := (restrictFunctor X G B).toCatHom
  naturality F := Cat.Hom.isoMk (restrictPost X G F.toFunctor)
  naturality_naturality {B D F K} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    exact restrictPost_cell X G m.toNatTrans S
  naturality_id B := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    change (restrictPost X G (𝟭 B)).hom.app S ≫
        (conePostUnit X G ((restrictFunctor X G B).obj S)).hom =
      (restrictFunctor X G B).map (𝟙 S) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp]
    exact restrictPost_id X G S
  naturality_comp {B D E} F K := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext S
    let f := F.toFunctor
    let k := K.toFunctor
    change (restrictPost X G (f ⋙ k)).hom.app S ≫
        (conePostComp X G ((restrictFunctor X G B).obj S) f k).hom =
      (restrictFunctor X G E).map (𝟙 (S ⋙ f ⋙ k)) ≫ 𝟙 _ ≫
        (restrictPost X G k).hom.app (S ⋙ f) ≫ 𝟙 _ ≫
        (restrictPost X G f).hom.app S ▷ postDiagram G k ≫ 𝟙 _
    simp only [CategoryTheory.Functor.map_id, Category.id_comp, Category.comp_id]
    exact restrictPost_comp X G S f k

/-- Each component of the strong transformation is precisely the functor of
the constructed equivalence. -/
theorem weightStrong_app (B : Cat.{uBundle,uBundle}) :
    ((weightStrong X G).app B).toFunctor = (weightEquivalence X G B).functor := rfl

end BundledTarget

section TensorOnWeights
universe uWt
variable {L : Type uWt} [Category.{uWt} L]
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uWt,uWt})
  {X Y Z : Pseudofunctor (LocallyDiscrete L) Cat.{uWt,uWt}}

theorem leftLeg_id (a : LocallyDiscrete L) (x : X.obj a) (y : G.obj ⟨op a.as⟩) :
    leftLeg X G a (𝟙 x) y = 𝟙 (pt X G a x y) :=
  NatTrans.congr_app ((coneFibre X G a).map_id x) y

theorem leftLeg_comp (a : LocallyDiscrete L) {x x' x'' : X.obj a}
    (k : x ⟶ x') (l : x' ⟶ x'') (y : G.obj ⟨op a.as⟩) :
    leftLeg X G a (k ≫ l) y = leftLeg X G a k y ≫ leftLeg X G a l y :=
  NatTrans.congr_app ((coneFibre X G a).map_comp k l) y

/-- A map of weights acts by precomposing the universal cone. -/
def tensorLeftMap (F : X ⟶ Y) : tensor X G ⥤ tensor Y G :=
  realize (F ≫ universalCone Y G)

def tensorLeftCell {F K : X ⟶ Y} (m : F ⟶ K) : tensorLeftMap G F ⟶ tensorLeftMap G K :=
  realizeMap (m ▷ universalCone Y G)

theorem tensorLeftMap_left (F : X ⟶ Y) (a : LocallyDiscrete L)
    {x x' : X.obj a} (k : x ⟶ x') (y : G.obj ⟨op a.as⟩) :
    (tensorLeftMap G F).map (leftLeg X G a k y) =
      leftLeg Y G a ((F.app a).toFunctor.map k) y := rfl

/-- Transport across an index uses the strong naturality constraint of F. -/
theorem tensorLeftMap_cross (F : X ⟶ Y) {a b : LocallyDiscrete L} (f : a ⟶ b)
    (x : X.obj a) (y : G.obj ⟨op b.as⟩) :
    (tensorLeftMap G F).map (crossLeg X G f x y) =
      leftLeg Y G b ((F.naturality f).hom.toNatTrans.app x) y ≫
        crossLeg Y G f ((F.app a).toFunctor.obj x) y := by
  change 𝟙 _ ≫ leftLeg Y G b ((F.naturality f).hom.toNatTrans.app x) y ≫
      𝟙 _ ≫ crossLeg Y G f ((F.app a).toFunctor.obj x) y ≫ 𝟙 _ = _
  simp only [Category.id_comp, Category.comp_id]

theorem tensorLeftMap_id (X : Pseudofunctor (LocallyDiscrete L) Cat.{uWt,uWt})
    {s t : tensor X G} (p : s ⟶ t) : (tensorLeftMap G (𝟙 X)).map p = p := by
  let R := tensorLeftMap G (𝟙 X)
  have hc : ∀ {a b : LocallyDiscrete L} (f : a ⟶ b) x y,
      R.map (crossLeg X G f x y) = crossLeg X G f x y := by
    intro a b f x y
    rw [tensorLeftMap_cross]
    change leftLeg X G b (𝟙 ((X.map f).toFunctor.obj x) ≫ 𝟙 _) y ≫
      crossLeg X G f x y = _
    rw [Category.id_comp, leftLeg_id, Category.id_comp]
  refine tensor_induction (X := X) (G := G)
    (P := fun {_ _} k => R.map k = k) ?_ ?_ ?_ ?_ ?_ ?_ p
  · intro i
    exact R.map_id i
  · intro a x x' k y
    rfl
  · intro a x y y' k
    rfl
  · exact hc
  · intro a b f x y
    have h : R.mapIso (coneCross X G f x y) = coneCross X G f x y := by
      apply Iso.ext
      exact hc f x y
    exact congrArg Iso.inv h
  · intro i j k r q hr hq
    rw [R.map_comp, hr, hq]

theorem tensorLeftMap_comp (F : X ⟶ Y) (K : Y ⟶ Z) {s t : tensor X G} (p : s ⟶ t) :
    (tensorLeftMap G (F ≫ K)).map p = (tensorLeftMap G K).map ((tensorLeftMap G F).map p) := by
  let R := tensorLeftMap G (F ≫ K)
  let S := tensorLeftMap G F ⋙ tensorLeftMap G K
  have hc : ∀ {a b : LocallyDiscrete L} (f : a ⟶ b) x y,
      R.map (crossLeg X G f x y) = S.map (crossLeg X G f x y) := by
    intro a b f x y
    change (tensorLeftMap G (F ≫ K)).map (crossLeg X G f x y) =
      (tensorLeftMap G K).map ((tensorLeftMap G F).map (crossLeg X G f x y))
    rw [tensorLeftMap_cross, tensorLeftMap_cross, (tensorLeftMap G K).map_comp,
      tensorLeftMap_left, tensorLeftMap_cross]
    let u := (K.app b).toFunctor.map ((F.naturality f).hom.toNatTrans.app x)
    let v := (K.naturality f).hom.toNatTrans.app ((F.app a).toFunctor.obj x)
    let z := (K.app a).toFunctor.obj ((F.app a).toFunctor.obj x)
    change leftLeg Z G b (𝟙 _ ≫ u ≫ 𝟙 _ ≫ v ≫ 𝟙 _) y ≫ crossLeg Z G f z y =
      leftLeg Z G b u y ≫ leftLeg Z G b v y ≫ crossLeg Z G f z y
    simp only [Category.id_comp, Category.comp_id, leftLeg_comp, Category.assoc]
  refine tensor_induction (X := X) (G := G)
    (P := fun {_ _} k => R.map k = S.map k) ?_ ?_ ?_ ?_ ?_ ?_ p
  · intro i
    exact (R.map_id i).trans (S.map_id i).symm
  · intro a x x' k y
    rfl
  · intro a x y y' k
    rfl
  · exact hc
  · intro a b f x y
    have h : R.mapIso (coneCross X G f x y) = S.mapIso (coneCross X G f x y) := by
      apply Iso.ext
      exact hc f x y
    exact congrArg Iso.inv h
  · intro i j k r q hr hq
    rw [R.map_comp, S.map_comp, hr, hq]

def tensorLeftId (X : Pseudofunctor (LocallyDiscrete L) Cat.{uWt,uWt}) :
    tensorLeftMap G (𝟙 X) ≅ 𝟭 (tensor X G) := by
  refine NatIso.ofComponents (fun s => Iso.refl s) ?_
  intro s t p
  change (tensorLeftMap G (𝟙 X)).map p ≫ 𝟙 t = 𝟙 s ≫ p
  exact (Category.comp_id ((tensorLeftMap G (𝟙 X)).map p)).trans
    ((tensorLeftMap_id G X p).trans (Category.id_comp p).symm)

def tensorLeftComp (F : X ⟶ Y) (K : Y ⟶ Z) :
    tensorLeftMap G (F ≫ K) ≅ tensorLeftMap G F ⋙ tensorLeftMap G K := by
  refine NatIso.ofComponents (fun s => Iso.refl ((tensorLeftMap G (F ≫ K)).obj s)) ?_
  intro s t p
  change (tensorLeftMap G (F ≫ K)).map p ≫ 𝟙 _ =
    𝟙 _ ≫ (tensorLeftMap G K).map ((tensorLeftMap G F).map p)
  rw [Category.comp_id, Category.id_comp, tensorLeftMap_comp]

/-- The chosen tensors are pseudofunctorial in the full bicategory of weights,
including arbitrary (possibly noninvertible) modifications. -/
def tensorLeft :
    Pseudofunctor (Pseudofunctor (LocallyDiscrete L) Cat.{uWt,uWt}) Cat.{uWt,uWt} where
  obj X := tensor X G
  map F := (tensorLeftMap G F).toCatHom
  map₂ m := (tensorLeftCell G m).toCatHom₂
  mapId X := Cat.Hom.isoMk (tensorLeftId G X)
  mapComp F K := Cat.Hom.isoMk (tensorLeftComp G F K)
  map₂_id {X Y} F := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    exact leftLeg_id G (X := Y) s.a ((F.app s.a).toFunctor.obj s.x) s.y
  map₂_comp {X Y F K H} m n := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    exact leftLeg_comp G (X := Y) s.a ((m.as.app s.a).toNatTrans.app s.x)
      ((n.as.app s.a).toNatTrans.app s.x) s.y
  map₂_whisker_left {X Y Z} F {K H} m := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    let k := leftLeg Z G s.a
      ((m.as.app s.a).toNatTrans.app ((F.app s.a).toFunctor.obj s.x)) s.y
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_whisker_right {X Y Z F K} m H := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    let k := leftLeg Z G s.a
      ((H.app s.a).toFunctor.map ((m.as.app s.a).toNatTrans.app s.x)) s.y
    change k = 𝟙 _ ≫ k ≫ 𝟙 _
    rw [Category.id_comp, Category.comp_id]
  map₂_associator {X Y Z W} F K H := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    let w := (H.app s.a).toFunctor.obj
      ((K.app s.a).toFunctor.obj ((F.app s.a).toFunctor.obj s.x))
    change leftLeg W G s.a (𝟙 w) s.y =
      𝟙 (pt W G s.a w s.y) ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _ ≫ 𝟙 _
    simp only [leftLeg_id, Category.id_comp]
  map₂_left_unitor {X Y} F := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    let z := (F.app s.a).toFunctor.obj s.x
    change leftLeg Y G s.a (𝟙 z) s.y = 𝟙 (pt Y G s.a z s.y) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [leftLeg_id, Category.id_comp]
  map₂_right_unitor {X Y} F := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext p
    let s : Point X G := p
    let z := (F.app s.a).toFunctor.obj s.x
    change leftLeg Y G s.a (𝟙 z) s.y = 𝟙 (pt Y G s.a z s.y) ≫ 𝟙 _ ≫ 𝟙 _
    simp only [leftLeg_id, Category.id_comp]

end TensorOnWeights

section RestrictionInWeights
universe uSq
variable {L : Type uSq} [Category.{uSq} L]
  (X Y Z : Pseudofunctor (LocallyDiscrete L) Cat.{uSq,uSq})
  (G : Pseudofunctor (LocallyDiscrete Lᵒᵖ) Cat.{uSq,uSq})
  (B : Cat.{uSq,uSq})

/-- Pasting the comparison for composition, the counit and the associator
gives the weight square. Normalize its components to identities. -/
def restrictWeightAt (α : X ⟶ Y) (S : tensor Y G ⥤ B) :
    (restrictFunctor X G B).obj (tensorLeftMap G α ⋙ S) ≅
      α ≫ (restrictFunctor Y G B).obj S := by
  let w := conePostComp X G (universalCone X G) (tensorLeftMap G α) S ≪≫
    (Bicategory.whiskerRightIso (weightCounitAt X G (tensor Y G) (α ≫ universalCone Y G))
      (postDiagram G S) ≪≫ (α_ α (universalCone Y G) (postDiagram G S)))
  have h (a : LocallyDiscrete L) :
      w.hom.as.app a = 𝟙 (((restrictFunctor X G B).obj (tensorLeftMap G α ⋙ S)).app a) := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext x
    apply NatTrans.ext
    funext y
    let z := pt Y G a ((α.app a).toFunctor.obj x) y
    change 𝟙 (S.obj z) ≫ S.map (𝟙 z) ≫ 𝟙 _ = 𝟙 _
    rw [S.map_id, Category.id_comp, Category.id_comp]
  refine Pseudofunctor.StrongTrans.isoMk
    (fun a => Iso.refl (((restrictFunctor X G B).obj (tensorLeftMap G α ⋙ S)).app a)) ?_
  intro a b f
  have e := w.hom.as.naturality f
  rw [h a, h b] at e
  exact e

/-- The restriction equivalence is natural in the weight. -/
def restrictWeight (α : X ⟶ Y) :
    (CategoryTheory.Functor.whiskeringLeft (tensor X G) (tensor Y G) B).obj
        (tensorLeftMap G α) ⋙ restrictFunctor X G B ≅
      restrictFunctor Y G B ⋙ Bicategory.precomp (homDiagram G B) α := by
  refine NatIso.ofComponents (restrictWeightAt X Y G B α) ?_
  intro S S' m
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := m.app (pt Y G a ((α.app a).toFunctor.obj x) y)
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

/-- Arbitrary modifications of weight maps respect the square. -/
theorem restrictWeight_cell {α β : X ⟶ Y} (m : α ⟶ β) (S : tensor Y G ⥤ B) :
    (restrictFunctor X G B).map (CategoryTheory.Functor.whiskerRight (tensorLeftCell G m) S) ≫
      (restrictWeight X Y G B β).hom.app S =
    (restrictWeight X Y G B α).hom.app S ≫ m ▷ (restrictFunctor Y G B).obj S := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let k := S.map (leftLeg Y G a ((m.as.app a).toNatTrans.app x) y)
  change k ≫ 𝟙 _ = 𝟙 _ ≫ k
  rw [Category.comp_id, Category.id_comp]

theorem restrictWeight_id (S : tensor X G ⥤ B) :
    (restrictWeight X X G B (𝟙 X)).hom.app S ≫
      (λ_ ((restrictFunctor X G B).obj S)).hom =
    (restrictFunctor X G B).map (CategoryTheory.Functor.whiskerRight (tensorLeftId G X).hom S) := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let z := pt X G a x y
  change 𝟙 (S.obj z) ≫ 𝟙 _ = S.map (𝟙 z)
  rw [Category.id_comp, S.map_id]

theorem restrictWeight_comp (α : X ⟶ Y) (β : Y ⟶ Z) (S : tensor Z G ⥤ B) :
    (restrictWeight X Z G B (α ≫ β)).hom.app S ≫
      (α_ α β ((restrictFunctor Z G B).obj S)).hom =
    (restrictFunctor X G B).map (CategoryTheory.Functor.whiskerRight
      (tensorLeftComp G α β).hom S) ≫
      (restrictWeight X Y G B α).hom.app (tensorLeftMap G β ⋙ S) ≫
      α ◁ (restrictWeight Y Z G B β).hom.app S := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let z := pt Z G a ((β.app a).toFunctor.obj ((α.app a).toFunctor.obj x)) y
  change 𝟙 (S.obj z) ≫ 𝟙 _ = S.map (𝟙 z) ≫ 𝟙 _ ≫ 𝟙 _
  simp only [S.map_id, Category.id_comp]

/-- Changing both the weight and the test category commutes up to the
specified associator of strong transformations. -/
theorem restrictWeight_post {D : Cat.{uSq,uSq}} (α : X ⟶ Y)
    (S : tensor Y G ⥤ B) (F : B ⥤ D) :
    (restrictWeight X Y G D α).hom.app (S ⋙ F) ≫ α ◁ (restrictPost Y G F).hom.app S =
    (restrictPost X G F).hom.app (tensorLeftMap G α ⋙ S) ≫
      (restrictWeight X Y G B α).hom.app S ▷ postDiagram G F ≫
      (α_ α ((restrictFunctor Y G B).obj S) (postDiagram G F)).hom := by
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro a
  apply Cat.Hom₂.ext
  apply NatTrans.ext
  funext x
  apply NatTrans.ext
  funext y
  let z := S.obj (pt Y G a ((α.app a).toFunctor.obj x) y)
  change 𝟙 (F.obj z) ≫ 𝟙 _ = 𝟙 _ ≫ F.map (𝟙 z) ≫ 𝟙 _
  simp only [F.map_id, Category.id_comp]

end RestrictionInWeights

section RepresentableWeights
open KUOS.Architecture.DependentOriginationEtaV4
universe uw

/-- Only the two tests at A and B are used. Full faithfulness at B
reflects the second inverse isomorphism. -/
def detectEquivalence {A B : Cat.{uw,uw}} (i : A ⥤ B)
    (e : ∀ Z : Cat.{uw,uw}, CategoryTheory.Equivalence (B ⥤ Z) (A ⥤ Z))
    (h : ∀ (Z : Cat.{uw,uw}) (F : B ⥤ Z), (e Z).functor.obj F = i ⋙ F) :
    CategoryTheory.Equivalence A B := by
  let r := (e A).inverse.obj (𝟭 A)
  let retraction : i ⋙ r ≅ 𝟭 A := eqToIso (h A r).symm ≪≫ (e A).counitIso.app (𝟭 A)
  let sectionIso : r ⋙ i ≅ 𝟭 B := (e B).functor.preimageIso
    (eqToIso (h B (r ⋙ i)) ≪≫ (Functor.associator i r i).symm ≪≫
      ((Functor.whiskeringRight A A B).obj i).mapIso retraction ≪≫ Functor.leftUnitor i ≪≫
      (Functor.rightUnitor i).symm ≪≫ eqToIso (h B (𝟭 B)).symm)
  exact CategoryTheory.Equivalence.mk i r retraction.symm sectionIso

variable {L : Type uw} [Category.{uw} L] (x : L)
  (G : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uw,uw})

def repTensorEquivalence (B : Cat.{uw,uw}) :
    CategoryTheory.Equivalence (tensor (rep x) G ⥤ B) (G.obj ⟨op (op (op x))⟩ ⥤ B) :=
  (weightEquivalence (rep x) G B).trans (repEquivalence x (homDiagram G B))

def repInclusion : G.obj ⟨op (op (op x))⟩ ⥤ tensor (rep x) G :=
  ((universalCone (rep x) G).app ⟨op (op x)⟩).toFunctor.obj (Discrete.mk (𝟙 x))

theorem repTensorEquivalence_obj (B : Cat.{uw,uw}) (F : tensor (rep x) G ⥤ B) :
    (repTensorEquivalence x G B).functor.obj F = repInclusion x G ⋙ F := rfl

theorem repTensorEquivalence_map (B : Cat.{uw,uw}) {F K : tensor (rep x) G ⥤ B}
    (m : F ⟶ K) (y : G.obj ⟨op (op (op x))⟩) :
    ((repTensorEquivalence x G B).functor.map m).app y =
      m.app (pt (rep x) G ⟨op (op x)⟩ (Discrete.mk (𝟙 x)) y) := rfl

/-- Co-Yoneda in Cat, with the actual inclusion of the identity fibre. -/
def repCoYoneda :
    CategoryTheory.Equivalence (G.obj ⟨op (op (op x))⟩) (tensor (rep x) G) :=
  detectEquivalence (repInclusion x G) (repTensorEquivalence x G)
    (repTensorEquivalence_obj x G)

theorem repCoYoneda_functor : (repCoYoneda x G).functor = repInclusion x G := rfl
end RepresentableWeights

section PhysicalWeights
universe uw
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open Kuu.F112.Physical

def physicalWeight (s : Site) :=
  higherStackObjectVal (W := physicalMarks) localizedFaceAtlas (physicalEta.obj ⟨s⟩)

abbrev PhysicalDiagram :=
  Pseudofunctor (LocallyDiscrete (((LocalizedContext physicalMarks)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{0,0}

def physicalCoYoneda (s : Site) (G : PhysicalDiagram) :
    CategoryTheory.Equivalence (G.obj ⟨op (op (op (siteLocalizationQ.obj s)))⟩)
      (tensor (physicalWeight s) G) :=
  repCoYoneda (siteLocalizationQ.obj s) G

/-- The groupoid inversion is used only to turn a covariant localized
system into the diagram paired with the covariant weight. -/
def undoDoubleOpposite {L : Type uw} [Category.{uw} L] : (Lᵒᵖ)ᵒᵖ ⥤ L where
  obj i := i.unop.unop
  map f := f.unop.unop
  map_id _ := rfl
  map_comp _ _ := rfl

variable (R : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
  (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) R)

def physicalTestDiagram (k : physicalCondition R D) : PhysicalDiagram :=
  (undoDoubleOpposite ⋙ (reverseFunctor physicalIso).op).toPseudofunctor.comp
    (physicalLift R D k).lift

/-- A single kernel witness and a single diagram work simultaneously at every
site. No collapse of the raw zigzags is used. -/
def physicalWeightedRecovery (k : physicalCondition R D) (s : Site) :
    CategoryTheory.Equivalence (tensor (physicalWeight s) (physicalTestDiagram R D k))
      (R.obj ⟨s⟩) := by
  letI := (physicalLift R D k).comparison_isEquivalence s
  exact (physicalCoYoneda s (physicalTestDiagram R D k)).symm.trans
    ((physicalLift R D k).comparison.app ⟨s⟩).toFunctor.asEquivalence

def physicalRecoveryAtIdentity (k : physicalCondition R D) (s : Site) :
    (physicalCoYoneda s (physicalTestDiagram R D k)).functor ⋙
      (physicalWeightedRecovery R D k s).functor ≅
    ((physicalLift R D k).comparison.app ⟨s⟩).toFunctor := by
  let e := physicalCoYoneda s (physicalTestDiagram R D k)
  let f := ((physicalLift R D k).comparison.app ⟨s⟩).toFunctor
  exact (Functor.associator e.functor e.inverse f).symm ≪≫
    ((Functor.whiskeringRight _ _ _).obj f).mapIso e.unitIso.symm ≪≫ Functor.leftUnitor f

end PhysicalWeights

section ExtensionOnStacks

open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open Kuu.F112.Physical
universe uS uA uB uM uN

def sendAdjointEquivalence {I : Type uB} [Bicategory.{uM,uN} I]
    (F : Pseudofunctor I Cat.{uS,uS}) {i j : I} (e : Bicategory.Equivalence i j) :
    CategoryTheory.Equivalence (F.obj i) (F.obj j) :=
  CategoryTheory.Equivalence.mk (F.map e.hom).toFunctor (F.map e.inv).toFunctor
    (Cat.Hom.toNatIso ((F.mapId i).symm ≪≫ F.map₂Iso e.unit ≪≫ F.mapComp e.hom e.inv))
    (Cat.Hom.toNatIso ((F.mapComp e.inv e.hom).symm ≪≫ F.map₂Iso e.counit ≪≫ F.mapId j))

variable {C : Type uS} [Category.{uS} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uS,uS,uA} (LocalizedContext W))
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uS,uS})

/-- A single pseudofunctor on all stack objects, stack maps and modifications. -/
def stackExtension :
    Pseudofunctor (DependentOriginationCompletion2.{uS,uS,uA,uS,uS} (W := W) A)
      Cat.{uS,uS} :=
  (completion2Forget (W := W) A).toPseudofunctor.comp (tensorLeft G)

def stackExtensionAtPoint (h : RepresentablesDescend W A) (x : LocalizedContext W) :
    CategoryTheory.Equivalence (G.obj ⟨op (op (op x))⟩)
      ((stackExtension W A G).obj (stackPoint W A h x)) :=
  repCoYoneda x G

/-- The nerve and the underlying weight yield equivalent tensors even for
non-representable stacks. This uses the stack-level v4 equivalence. -/
def stackExtensionAtNerve (h : RepresentablesDescend W A)
    (X : DependentOriginationCompletion2.{uS,uS,uA,uS,uS} (W := W) A) :
    CategoryTheory.Equivalence (tensor (localizedNerve W A h X) G)
      ((stackExtension W A G).obj X) :=
  sendAdjointEquivalence (stackExtension W A G) (stackNerveEquivalence W A h X)

variable (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{uS,uS,uS,uS} (Context := C))

/-- The localized presentation determines one extension on the entire carrier. -/
def liftedExtension (P : HigherLocalizationFactorization (W := W) R) :
    Pseudofunctor (DependentOriginationCompletion2.{uS,uS,uA,uS,uS} (W := W) A)
      Cat.{uS,uS} :=
  stackExtension W A
    ((undoDoubleOpposite ⋙ (reverseFunctor hi).op).toPseudofunctor.comp P.lift)

def recoveryAtEta (P : HigherLocalizationFactorization (W := W) R) (c : C) :
    CategoryTheory.Equivalence
      ((liftedExtension W A hi R P).obj ((eta W A hi hn).obj ⟨c⟩)) (R.obj ⟨c⟩) := by
  letI := P.comparison_isEquivalence c
  exact (stackExtensionAtPoint W A
    ((undoDoubleOpposite ⋙ (reverseFunctor hi).op).toPseudofunctor.comp P.lift)
    (groupoidDescent W A hi hn) (W.Q.obj c)).symm.trans
      (P.comparison.app ⟨c⟩).toFunctor.asEquivalence

def flatWeightedRecovery (D : PointwiseWAdjointEquivalenceData (W := W) R)
    (h : GeneratedHolonomyTrivial W R D) (c : C) :
    CategoryTheory.Equivalence
      ((liftedExtension W A hi R (representativeLift W R D h)).obj
        ((eta W A hi hn).obj ⟨c⟩)) (R.obj ⟨c⟩) :=
  recoveryAtEta W A hi hn R (representativeLift W R D h) c

def physicalExtension (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D) :
    Pseudofunctor
      (DependentOriginationCompletion2.{0,0,0,0,0} (W := physicalMarks) localizedFaceAtlas)
      Cat.{0,0} :=
  liftedExtension physicalMarks localizedFaceAtlas physicalIso S (physicalLift S D k)

/-- The actual tensor recovery specializes to the restriction of this one extension. -/
def physicalExtensionAtEta (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S) (k : physicalCondition S D)
    (s : Site) :
    CategoryTheory.Equivalence (((physicalEta).comp (physicalExtension S D k)).obj ⟨s⟩)
      (S.obj ⟨s⟩) :=
  physicalWeightedRecovery S D k s
end ExtensionOnStacks

section CoYonedaPrecomposition

open KUOS.Architecture.DependentOriginationEtaV4
universe uCoY

/-- Move a covariant fibre arrow across a balancing constraint. -/
theorem crossLeg_left_assoc {I : Type uCoY} [Category.{uCoY} I]
    (X : Pseudofunctor (LocallyDiscrete I) Cat.{uCoY,uCoY})
    (G : Pseudofunctor (LocallyDiscrete Iᵒᵖ) Cat.{uCoY,uCoY})
    {a b : LocallyDiscrete I} (f : a ⟶ b) {d e : X.obj a} (k : d ⟶ e)
    (p : G.obj ⟨op b.as⟩) {q : tensor X G}
    (t : pt X G a e ((G.map f.as.op.toLoc).toFunctor.obj p) ⟶ q) :
    crossLeg X G f d p ≫ leftLeg X G a k ((G.map f.as.op.toLoc).toFunctor.obj p) ≫ t =
      leftLeg X G b ((X.map f).toFunctor.map k) p ≫ crossLeg X G f e p ≫ t := by
  have h := NatTrans.naturality_app (coneCrossLeft X G f).hom p k
  change leftLeg X G b ((X.map f).toFunctor.map k) p ≫ crossLeg X G f e p =
    crossLeg X G f d p ≫ leftLeg X G a k ((G.map f.as.op.toLoc).toFunctor.obj p) at h
  rw [← Category.assoc, ← h, Category.assoc]

variable {L : Type uCoY} [Category.{uCoY} L]
  (G : Pseudofunctor (LocallyDiscrete ((Lᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uCoY,uCoY})
  {x y z : L}

/-- The identity fibre is natural in the representing variable. -/
def repInclusionPre (f : y ⟶ x) :
    repInclusion x G ⋙ tensorLeftMap G (repMap f) ≅
      (G.map f.op.op.op.toLoc).toFunctor ⋙ repInclusion y G :=
  (coneFibre (rep y) G ⟨op (op x)⟩).mapIso (repArrowTransport f) ≪≫
    coneCrossRight (rep y) G f.op.op.toLoc (Discrete.mk (𝟙 y))

theorem repInclusionPre_id (x : L) (u : repMap (𝟙 x) ⟶ 𝟙 (rep x))
    (p : G.obj ⟨op (op (op x))⟩) :
    (repInclusionPre G (𝟙 x)).hom.app p ≫
        (repInclusion x G).map ((G.mapId ⟨op (op (op x))⟩).hom.toNatTrans.app p) =
      (tensorLeftCell G u).app ((repInclusion x G).obj p) := by
  let a := LocallyDiscrete.mk (op (op x))
  let d : (rep x).obj a := Discrete.mk (𝟙 x)
  let k := (repArrowTransport (𝟙 x)).hom
  let v := (u.as.app a).toNatTrans.app d
  change (leftLeg (rep x) G a k p ≫ crossLeg (rep x) G (𝟙 a) d p) ≫
      rightLeg (rep x) G a d ((G.mapId ⟨op a.as⟩).hom.toNatTrans.app p) =
    leftLeg (rep x) G a v p
  have h : k ≫ ((rep x).mapId a).hom.toNatTrans.app d = v :=
    (Discrete.instSubsingletonDiscreteHom (α := x ⟶ x) _ _).elim _ _
  rw [Category.assoc, tensor_unit, ← leftLeg_comp, h]

/-- Both pseudofunctor compositors enter the comparison. Only the parallel
arrows internal to a discrete representable fibre are identified by thinness. -/
theorem repInclusionPre_comp (f : z ⟶ y) (g : y ⟶ x)
    (u : repMap (f ≫ g) ⟶ repMap g ≫ repMap f) (p : G.obj ⟨op (op (op x))⟩) :
    (repInclusionPre G (f ≫ g)).hom.app p ≫
        (repInclusion z G).map
          ((G.mapComp g.op.op.op.toLoc f.op.op.op.toLoc).hom.toNatTrans.app p) =
      (tensorLeftCell G u).app ((repInclusion x G).obj p) ≫
        (tensorLeftMap G (repMap f)).map ((repInclusionPre G g).hom.app p) ≫
        (repInclusionPre G f).hom.app ((G.map g.op.op.op.toLoc).toFunctor.obj p) := by
  let a := LocallyDiscrete.mk (op (op z))
  let b := LocallyDiscrete.mk (op (op y))
  let c := LocallyDiscrete.mk (op (op x))
  let r := f.op.op.toLoc
  let s := g.op.op.toLoc
  let d : (rep z).obj a := Discrete.mk (𝟙 z)
  let e : (rep y).obj b := Discrete.mk (𝟙 y)
  let F := repMap f
  let i := (repArrowTransport (f ≫ g)).hom
  let k := (repArrowTransport f).hom
  let l := (repArrowTransport g).hom
  let v := (u.as.app c).toNatTrans.app (Discrete.mk (𝟙 x))
  let p' := (G.map s.as.op.toLoc).toFunctor.obj p
  change (leftLeg (rep z) G c i p ≫ crossLeg (rep z) G (r ≫ s) d p) ≫
      rightLeg (rep z) G a d ((G.mapComp s.as.op.toLoc r.as.op.toLoc).hom.toNatTrans.app p) =
    leftLeg (rep z) G c v p ≫
      (tensorLeftMap G F).map (leftLeg (rep y) G c l p ≫ crossLeg (rep y) G s e p) ≫
      leftLeg (rep z) G b k p' ≫ crossLeg (rep z) G r d p'
  have h : i ≫ ((rep z).mapComp r s).hom.toNatTrans.app d =
      ((v ≫ (F.app c).toFunctor.map l) ≫ (F.naturality s).hom.toNatTrans.app e) ≫
        ((rep z).map s).toFunctor.map k :=
    (Discrete.instSubsingletonDiscreteHom (α := z ⟶ x) _ _).elim _ _
  rw [Category.assoc, tensor_compositor, (tensorLeftMap G F).map_comp,
    tensorLeftMap_left, tensorLeftMap_cross]
  simp only [Category.assoc]
  rw [crossLeg_left_assoc (rep z) G s k p]
  let t := crossLeg (rep z) G s (((rep z).map r).toFunctor.obj d) p ≫
    crossLeg (rep z) G r d p'
  have w := congrArg (fun j => leftLeg (rep z) G c j p ≫ t) h
  simp only [leftLeg_comp, Category.assoc] at w
  exact w

end CoYonedaPrecomposition

section BundledCoYoneda

open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4

universe uCY vCY

/-- The indexing change is covariant and does not require any morphism
in the localization to be invertible. -/
def doubleOp (L : Type uCY) [Category.{uCY} L] : L ⥤ (Lᵒᵖ)ᵒᵖ where
  obj x := op (op x)
  map f := f.op.op
  map_id _ := rfl
  map_comp _ _ := rfl

/-- Reorient a composite of two invertible structure squares. -/
theorem reverseCompositeSquare {D : Type uCY} [Category.{uCY} D]
    {a b c d e : D} (i : a ≅ b) (j : c ≅ d) (k : d ≅ e)
    (v : a ⟶ c) (r : b ⟶ e) (h : i.hom ≫ r = v ≫ j.hom ≫ k.hom) :
    i.inv ≫ v = r ≫ k.inv ≫ j.inv := by
  rw [← cancel_epi i.hom, Iso.hom_inv_id_assoc, ← Category.assoc, h]
  simp only [Category.assoc, Iso.hom_inv_id_assoc, Iso.hom_inv_id, Category.comp_id]

theorem reverseUnitSquare {D : Type uCY} [Category.{uCY} D]
    {a b c : D} (i : a ≅ b) (v : a ⟶ c) (r : b ⟶ c) (h : i.hom ≫ r = v) :
    i.inv ≫ v = r := by
  rw [← h, Iso.inv_hom_id_assoc]

variable {C : Type uCY} [Category.{uCY} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uCY,uCY,vCY} (LocalizedContext W))
  (h : RepresentablesDescend W A)
  (G : Pseudofunctor (LocallyDiscrete (((LocalizedContext W)ᵒᵖ)ᵒᵖ)ᵒᵖ) Cat.{uCY,uCY})

/-- Read the diagram on the native source of the stack Yoneda embedding. -/
def indexedDiagram : Pseudofunctor (LocallyDiscrete (LocalizedContext W)ᵒᵖ)
    Cat.{uCY,uCY} :=
  (doubleOp (LocalizedContext W)ᵒᵖ).toPseudofunctor.comp G

theorem indexedDiagram_mapId (i : LocallyDiscrete (LocalizedContext W)ᵒᵖ) :
    ((indexedDiagram W G).mapId i).hom = (G.mapId ⟨op (op i.as)⟩).hom := by
  let t := LocallyDiscrete.mk (op (op i.as))
  change G.map₂ (𝟙 (𝟙 t)) ≫ (G.mapId t).hom = (G.mapId t).hom
  rw [G.map₂_id, Category.id_comp]

theorem indexedDiagram_mapComp {i j k : LocallyDiscrete (LocalizedContext W)ᵒᵖ}
    (f : i ⟶ j) (g : j ⟶ k) :
    ((indexedDiagram W G).mapComp f g).hom =
      (G.mapComp f.as.op.op.toLoc g.as.op.op.toLoc).hom := by
  let p := f.as.op.op.toLoc
  let q := g.as.op.op.toLoc
  change G.map₂ (𝟙 (p ≫ q)) ≫ (G.mapComp p q).hom = (G.mapComp p q).hom
  rw [G.map₂_id, Category.id_comp]

/-- The co-Yoneda inclusions assemble into a strong transformation on
the opposite localization. Its squares point in the inverse direction
to the crossings used to construct the tensor. -/
def coYonedaStrong : indexedDiagram W G ⟶ (stackYoneda W A h).comp (stackExtension W A G) where
  app i := (repInclusion i.as.unop G).toCatHom
  naturality f := Cat.Hom.isoMk (repInclusionPre G f.as.unop).symm
  naturality_naturality {a b f g} m := by
    obtain rfl := LocallyDiscrete.eq_of_hom m
    rw [show m = 𝟙 f from Subsingleton.elim _ _, (indexedDiagram W G).map₂_id,
      ((stackYoneda W A h).comp (stackExtension W A G)).map₂_id]
    simp
  naturality_id i := by
    rw [indexedDiagram_mapId]
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := i.as.unop
    let p : G.obj ⟨op (op (op x))⟩ := t
    let s := (repInclusion x G).obj p
    let u : repMap (𝟙 x) ⟶ 𝟙 (rep x) := (stackArrowId W A h x).hom.hom
    let r := (repInclusion x G).map ((G.mapId ⟨op (op (op x))⟩).hom.toNatTrans.app p)
    have hu : (tensorLeftCell G (𝟙 (𝟙 (rep x)))).app s = 𝟙 s :=
      congrArg (fun v => v.toNatTrans.app s) ((tensorLeft G).map₂_id (𝟙 (rep x)))
    change (repInclusionPre G (𝟙 x)).inv.app p ≫ (tensorLeftCell G u).app s ≫
        (tensorLeftCell G (𝟙 (𝟙 (rep x)))).app s ≫ 𝟙 _ = r ≫ 𝟙 _ ≫ 𝟙 _
    simp only [hu, Category.comp_id]
    refine Eq.trans (congrArg (fun v => (repInclusionPre G (𝟙 x)).inv.app p ≫ v)
      (Category.comp_id ((tensorLeftCell G u).app s))) ?_
    exact reverseUnitSquare ((repInclusionPre G (𝟙 x)).app p) ((tensorLeftCell G u).app s)
      r (repInclusionPre_id G x u p)
  naturality_comp {i j k} f g := by
    rw [indexedDiagram_mapComp]
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext t
    let x := i.as.unop
    let z := k.as.unop
    let a := f.as.unop
    let b := g.as.unop
    let p : G.obj ⟨op (op (op x))⟩ := t
    let s := (repInclusion x G).obj p
    let q := (G.map a.op.op.op.toLoc).toFunctor.obj p
    let u : repMap (b ≫ a) ⟶ repMap a ≫ repMap b := (stackArrowComp W A h a b).hom.hom
    let r := (repInclusion z G).map ((G.mapComp a.op.op.op.toLoc b.op.op.op.toLoc).hom.toNatTrans.app p)
    let H := tensorLeftMap G (repMap b)
    let R := repMap a ≫ repMap b
    have hu : (tensorLeftCell G (𝟙 R)).app s = 𝟙 ((tensorLeftMap G R).obj s) :=
      congrArg (fun v => v.toNatTrans.app s) ((tensorLeft G).map₂_id R)
    change (repInclusionPre G (b ≫ a)).inv.app p ≫ (tensorLeftCell G u).app s ≫
        (tensorLeftCell G (𝟙 R)).app s ≫ 𝟙 _ =
      r ≫ 𝟙 _ ≫ (repInclusionPre G b).inv.app q ≫ 𝟙 _ ≫
        H.map ((repInclusionPre G a).inv.app p) ≫ 𝟙 _
    simp only [hu, Category.id_comp, Category.comp_id]
    refine Eq.trans (congrArg (fun v => (repInclusionPre G (b ≫ a)).inv.app p ≫ v)
      (Category.comp_id ((tensorLeftCell G u).app s))) ?_
    exact reverseCompositeSquare ((repInclusionPre G (b ≫ a)).app p)
      (H.mapIso ((repInclusionPre G a).app p)) ((repInclusionPre G b).app q)
      ((tensorLeftCell G u).app s) r (repInclusionPre_comp G b a u p)

/-- The strong comparison is an equivalence at every localized object. -/
theorem coYonedaStrong_isEquivalence (i : LocallyDiscrete (LocalizedContext W)ᵒᵖ) :
    ((coYonedaStrong W A h G).app i).toFunctor.IsEquivalence := by
  change (repCoYoneda i.as.unop G).functor.IsEquivalence
  infer_instance

end BundledCoYoneda

section PseudoComposition
universe uPcA uPcB uPcC uPcD vPcA vPcB vPcC vPcD wPcA wPcB wPcC wPcD

theorem pseudoDataEq
    {A : Type uPcA} [Bicategory.{wPcA,vPcA} A]
    {B : Type uPcB} [Bicategory.{wPcB,vPcB} B]
    {P Q : Pseudofunctor A B}
    (same : P.toPrelaxFunctor = Q.toPrelaxFunctor)
    (units : HEq P.mapId Q.mapId)
    (comps : HEq (@P.mapComp) (@Q.mapComp)) : P = Q := by
  rcases P with ⟨p,i,c,_,_,_,_,_⟩
  rcases Q with ⟨q,j,d,_,_,_,_,_⟩
  change p = q at same
  subst q
  change HEq i j at units
  have h := eq_of_heq units
  subst j
  change HEq (@c) (@d) at comps
  have k := eq_of_heq comps
  subst d
  rfl

/-- Composition of pseudofunctors is associative as an equality of the complete
records, including their identity and composition constraints. -/
theorem pseudoAssocEq
    {A : Type uPcA} [Bicategory.{wPcA,vPcA} A]
    {B : Type uPcB} [Bicategory.{wPcB,vPcB} B]
    {C : Type uPcC} [Bicategory.{wPcC,vPcC} C]
    {D : Type uPcD} [Bicategory.{wPcD,vPcD} D]
    (F : Pseudofunctor A B) (G : Pseudofunctor B C) (H : Pseudofunctor C D) :
    (F.comp G).comp H = F.comp (G.comp H) := by
  apply pseudoDataEq
  · rfl
  · apply heq_of_eq
    funext a
    apply Iso.ext
    change H.map₂ (G.map₂ (F.mapId a).hom ≫ (G.mapId (F.obj a)).hom) ≫
        (H.mapId (G.obj (F.obj a))).hom =
      H.map₂ (G.map₂ (F.mapId a).hom) ≫ H.map₂ (G.mapId (F.obj a)).hom ≫
        (H.mapId (G.obj (F.obj a))).hom
    rw [H.map₂_comp, Category.assoc]
  · apply heq_of_eq
    funext a b c f g
    apply Iso.ext
    change H.map₂ (G.map₂ (F.mapComp f g).hom ≫ (G.mapComp (F.map f) (F.map g)).hom) ≫
        (H.mapComp (G.map (F.map f)) (G.map (F.map g))).hom =
      H.map₂ (G.map₂ (F.mapComp f g).hom) ≫
        H.map₂ (G.mapComp (F.map f) (F.map g)).hom ≫
        (H.mapComp (G.map (F.map f)) (G.map (F.map g))).hom
    rw [H.map₂_comp, Category.assoc]

variable {A : Type uPcA} [Category.{vPcA} A]
  {B : Type uPcB} [Category.{vPcB} B]

theorem discretePseudoEq
    (P Q : Pseudofunctor (LocallyDiscrete A) (LocallyDiscrete B))
    (e : P.toPrelaxFunctor.toPrelaxFunctorStruct.toPrefunctor =
      Q.toPrelaxFunctor.toPrelaxFunctorStruct.toPrefunctor) : P = Q := by
  rcases P with ⟨⟨⟨p, u⟩, _, _⟩, i, c, _, _, _, _, _⟩
  rcases Q with ⟨⟨⟨q, v⟩, _, _⟩, j, d, _, _, _, _, _⟩
  change p = q at e
  subst q
  have hu : @u = @v := by
    funext a b f g η
    exact Subsingleton.elim _ _
  subst v
  have hi : i = j := by
    funext a
    apply Iso.ext
    exact Subsingleton.elim _ _
  subst j
  have hc : @c = @d := by
    funext a b z f g
    apply Iso.ext
    exact Subsingleton.elim _ _
  subst d
  rfl

/-- Ordinary composition has the same locally discrete lift as the composite
of the lifts. All parallel 2-cells here package proofs of equality. -/
theorem ordinaryCompEq {C : Type uPcC} [Category.{vPcC} C]
    (F : A ⥤ B) (G : B ⥤ C) :
    F.toPseudofunctor.comp G.toPseudofunctor = (F ⋙ G).toPseudofunctor := by
  apply discretePseudoEq
  rfl

/-- Restriction of strong transformations along an ordinary functor. -/
def preStrong (F : A ⥤ B)
    {X Y : Pseudofunctor (LocallyDiscrete B) Cat.{vPcD,uPcD}} (a : X ⟶ Y) :
    F.toPseudofunctor.comp X ⟶ F.toPseudofunctor.comp Y :=
  KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61.StrongTransPrecomposition.strongTrans
    F.toPseudofunctor a

end PseudoComposition

section RestrictionAlongEta
open KUOS.DependentOriginationGeneratedRefinementTopologyV2_4
open KUOS.DependentOriginationLocalizedSheafUniversalityV2_6
open KUOS.DependentOriginationHigherStackDescentV2_8
open KUOS.DependentOriginationHigherStackCarrierV2_9
open KUOS.DependentOriginationHigherLocalizationInterfaceV2_10
open KUOS.DependentOriginationPointwiseWAdjointEquivalenceV2_56
open KUOS.DependentOriginationGeneratedLocalizationHolonomyV2_68
open KUOS.DependentOriginationExactHigherPresentationSectorV4_50
open KUOS.DependentOriginationPointwiseEquivalenceTransportV2_17
open KUOS.DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34
open KUOS.DependentOriginationExactUniversalTargetNaturalityV4_55
open KUOS.Architecture.DependentOriginationEtaV3
open KUOS.Architecture.DependentOriginationEtaV4
open Kuu.F112.Physical

universe uExt wExt

variable {C : Type uExt} [Category.{uExt} C] (W : MorphismProperty C)
  (A : RefinementAtlas.{uExt,uExt,wExt} (LocalizedContext W))
  (hi : ∀ {x y : LocalizedContext W} (f : x ⟶ y), IsIso f)
  (hn : ∀ x, Nonempty (A.Index x))
  (R : RawHigherContextualSystem.{uExt,uExt,uExt,uExt} (Context := C))

/-- Quantify over actual pseudofunctors on the full stack carrier. No continuity
or chosen formula is assumed in this predicate. -/
def ExtendsAlongEta : Prop :=
  ∃ U : Pseudofunctor (DependentOriginationCompletion2.{uExt,uExt,wExt,uExt,uExt}
      (W := W) A) Cat.{uExt,uExt},
    Nonempty (HigherRawSystemCoherentEquivalence ((eta W A hi hn).comp U) R)

/-- Restriction along eta always factors through the original localization. -/
def unrestrictEta
    (U : Pseudofunctor (DependentOriginationCompletion2.{uExt,uExt,wExt,uExt,uExt}
      (W := W) A) Cat.{uExt,uExt}) :
    HigherLocalizationFactorization (W := W) ((eta W A hi hn).comp U) := by
  let E := stackYoneda W A (groupoidDescent W A hi hn)
  let d := undoDoubleOpposite ⋙ reverseFunctor hi
  let K := d.toPseudofunctor.comp (E.comp U)
  have h : restrictHigherLocalizedSystem W K = (eta W A hi hn).comp U := by
    change (higherPresentationUnitFunctor W).toPseudofunctor.comp
      (d.toPseudofunctor.comp (E.comp U)) =
        ((W.Q ⋙ reverseFunctor hi).toPseudofunctor.comp E).comp U
    rw [← pseudoAssocEq (higherPresentationUnitFunctor W).toPseudofunctor,
      ordinaryCompEq, pseudoAssocEq (W.Q ⋙ reverseFunctor hi).toPseudofunctor E U]
    rfl
  have j : HigherPointwiseEquivalenceComparison (restrictHigherLocalizedSystem W K)
      ((eta W A hi hn).comp U) := by
    rw [h]
    exact HigherPointwiseEquivalenceComparison.refl _
  exact ⟨K, j.comparison, j.comparison_isEquivalence⟩

theorem extensionNecessary (h : ExtendsAlongEta W A hi hn R) :
    HasHigherLocalizationFactorization (W := W) R := by
  obtain ⟨U, ⟨e⟩⟩ := h
  exact ⟨higherLocalizationFactorizationOfPointwiseEquivalenceComparison
    (W := W) (unrestrictEta W A hi hn U) e.forward⟩

/-- Turning variance twice recovers the covariant localization functor.
The groupoid hypothesis is used on morphisms, not just on objects. -/
theorem undoReversal :
    ((W.Q ⋙ reverseFunctor hi) ⋙ doubleOp (LocalizedContext W)ᵒᵖ) ⋙
      (undoDoubleOpposite ⋙ (reverseFunctor hi).op) = higherPresentationUnitFunctor W := by
  refine CategoryTheory.Functor.ext
    (F := ((W.Q ⋙ reverseFunctor hi) ⋙ doubleOp (LocalizedContext W)ᵒᵖ) ⋙
      (undoDoubleOpposite ⋙ (reverseFunctor hi).op))
    (G := higherPresentationUnitFunctor W) (fun _ => rfl) ?_
  intro a b f
  simp only [eqToHom_refl, Category.id_comp, Category.comp_id]
  letI := hi (W.Q.map f)
  exact congrArg (fun k : W.Q.obj a ⟶ W.Q.obj b => k.op.op)
    (show inv (inv (W.Q.map f)) = W.Q.map f from IsIso.inv_inv)

def unitRecovery (P : HigherLocalizationFactorization (W := W) R) :
    HigherPointwiseEquivalenceComparison (restrictHigherLocalizedSystem W P.lift)
      ((eta W A hi hn).comp (liftedExtension W A hi R P)) := by
  let D := W.Q ⋙ reverseFunctor hi
  let E := stackYoneda W A (groupoidDescent W A hi hn)
  let T := undoDoubleOpposite ⋙ (reverseFunctor hi).op
  let G := T.toPseudofunctor.comp P.lift
  let U := stackExtension W A G
  let a := coYonedaStrong W A (groupoidDescent W A hi hn) G
  have cmp : HigherPointwiseEquivalenceComparison
      (D.toPseudofunctor.comp (indexedDiagram W G)) (D.toPseudofunctor.comp (E.comp U)) :=
    ⟨preStrong D a, fun c => coYonedaStrong_isEquivalence W A
      (groupoidDescent W A hi hn) G ⟨D.obj c⟩⟩
  have back : D.toPseudofunctor.comp (indexedDiagram W G) =
      restrictHigherLocalizedSystem W P.lift := by
    change D.toPseudofunctor.comp ((doubleOp (LocalizedContext W)ᵒᵖ).toPseudofunctor.comp
      (T.toPseudofunctor.comp P.lift)) =
      (higherPresentationUnitFunctor W).toPseudofunctor.comp P.lift
    rw [← pseudoAssocEq D.toPseudofunctor, ordinaryCompEq,
      ← pseudoAssocEq, ordinaryCompEq, undoReversal W hi]
  rw [back, ← pseudoAssocEq D.toPseudofunctor E U] at cmp
  exact cmp

/-- The objectwise co-Yoneda inclusions assemble over the raw source. A
coherent inverse and the original presentation comparison recover R. -/
def coherentWeightedRecovery (P : HigherLocalizationFactorization (W := W) R) :
    HigherRawSystemCoherentEquivalence
      ((eta W A hi hn).comp (liftedExtension W A hi R P)) R :=
  pointwiseComparisonToCoherentEquivalence
    (HigherPointwiseEquivalenceComparison.comp
      (pointwiseComparisonToCoherentEquivalence (unitRecovery W A hi hn R P)).backward
      ⟨P.comparison, P.comparison_isEquivalence⟩)

theorem extensionIffFactorization :
    ExtendsAlongEta W A hi hn R ↔ HasHigherLocalizationFactorization (W := W) R := by
  refine ⟨extensionNecessary W A hi hn R, ?_⟩
  rintro ⟨P⟩
  exact ⟨liftedExtension W A hi R P, ⟨coherentWeightedRecovery W A hi hn R P⟩⟩

theorem extensionIffFlat (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    ExtendsAlongEta W A hi hn R ↔ GeneratedHolonomyTrivial W R D :=
  (extensionIffFactorization W A hi hn R).trans (factorizationIffFlat W R D)

theorem extensionCriterion :
    ExtendsAlongEta W A hi hn R ↔
      ∃ h : IsHigherWAdmissible W R,
        GeneratedHolonomyTrivial W R (pointwiseWAdjointEquivalenceDataOfAdmissible W h) :=
  (extensionIffFactorization W A hi hn R).trans (factorizationCriterion W R)

open KUOS.DependentOriginationFreePathEvaluatorV2_57
open KUOS.DependentOriginationQuotientRelationIsoExistenceV2_58

theorem noExtensionIffWitness (D : PointwiseWAdjointEquivalenceData (W := W) R) :
    ¬ ExtendsAlongEta W A hi hn R ↔
      ∃ (X Y : LocalizationPaths W) (p : X ⟶ Y) (γ : GeneratedLocalizationLoop W p),
        generatedHolonomy W R D γ ≠ Iso.refl _ :=
  (not_congr (extensionIffFactorization W A hi hn R)).trans (nonfactorizationIffWitness W R D)

variable (S : RawHigherContextualSystem.{0,0,0,0} (Context := Site))
    (D : PointwiseWAdjointEquivalenceData (W := physicalMarks) S)

def physicalCoherentRecovery (k : physicalCondition S D) :
    HigherRawSystemCoherentEquivalence (physicalEta.comp (physicalExtension S D k)) S :=
  coherentWeightedRecovery physicalMarks localizedFaceAtlas physicalIso physicalNonempty S
    (physicalLift S D k)

theorem physicalExtensionIff :
    ExtendsAlongEta physicalMarks localizedFaceAtlas physicalIso physicalNonempty S ↔
      physicalCondition S D :=
  (extensionIffFactorization physicalMarks localizedFaceAtlas physicalIso physicalNonempty S).trans
    (physicalKernelCriterion S D)

theorem physicalExtensionByImages :
    ExtendsAlongEta physicalMarks localizedFaceAtlas physicalIso physicalNonempty S ↔
      ∀ {s t : Site} (p q : Kuu.F112.Physical.Zigzag s t),
        Nonempty (physicalImage p ≅ physicalImage q) → uniquePhysicalComparison S D p q := by
  rw [physicalExtensionIff S D]
  exact ⟨fun k _ _ p q i => k p q ((physicalImageIsoIff p q).mp i),
    fun k _ _ p q e => k p q ((physicalImageIsoIff p q).mpr e)⟩

theorem physicalExtensionFlag
    (h : ExtendsAlongEta physicalMarks localizedFaceAtlas physicalIso physicalNonempty S)
    (e : Edge) (i j : Bool) :
    flagRawTwoStep e i j ≠ flagRawDiagonal e i j ∧
      uniquePhysicalComparison S D (flagRawTwoStep e i j) (flagRawDiagonal e i j) :=
  ⟨(physicalFlagImage e i j).1,
    (physicalExtensionByImages S D).mp h _ _ (physicalFlagImage e i j).2⟩

end RestrictionAlongEta

end
#print axioms homOp
#print axioms homOpCell
#print axioms homPre
#print axioms homPreIso
#print axioms homArrowCell
#print axioms homArrowCell_id
#print axioms homReverseAssoc
#print axioms homDiagram
#print axioms postDiagram
#print axioms postCell
#print axioms Point
#print axioms Term
#print axioms evalPoint
#print axioms evalTerm
#print axioms tested
#print axioms TensorHom
#print axioms termClass
#print axioms descendTerm
#print axioms descendTerm_ext
#print axioms tensorComp
#print axioms descendTerm_comp
#print axioms tensorCategory
#print axioms tensor
#print axioms pt
#print axioms leftLeg
#print axioms rightLeg
#print axioms crossLeg
#print axioms backLeg
#print axioms realize
#print axioms realize_obj
#print axioms realize_left
#print axioms realize_right
#print axioms realize_cross
#print axioms realize_back
#print axioms tensor_ext
#print axioms tensor_induction
#print axioms coneRight
#print axioms coneLeft
#print axioms coneFibre
#print axioms coneApp
#print axioms coneCross
#print axioms coneCrossRight
#print axioms coneCrossLeft
#print axioms coneSquare
#print axioms tensor_unit
#print axioms tensor_compositor
#print axioms universalCone
#print axioms realizeComponent
#print axioms realizeReverseSquare
#print axioms realizeMap
#print axioms realizeFunctor
#print axioms restrictFunctor
#print axioms realizeRestrictCross
#print axioms realizeRestrictMap
#print axioms weightUnitAt
#print axioms weightUnit
#print axioms weightCounitAt
#print axioms weightCounit
#print axioms weightEquivalence
#print axioms conePostUnit
#print axioms conePostComp
#print axioms restrictPost
#print axioms restrictPost_cell
#print axioms restrictPost_id
#print axioms restrictPost_comp
#print axioms covariantHom
#print axioms coneValue
#print axioms coneTargetUnit
#print axioms coneTargetComp
#print axioms coneTargetExt
#print axioms coneTarget
#print axioms weightStrong
#print axioms weightStrong_app
#print axioms leftLeg_id
#print axioms leftLeg_comp
#print axioms tensorLeftMap
#print axioms tensorLeftCell
#print axioms tensorLeftMap_left
#print axioms tensorLeftMap_cross
#print axioms tensorLeftMap_id
#print axioms tensorLeftMap_comp
#print axioms tensorLeftId
#print axioms tensorLeftComp
#print axioms tensorLeft
#print axioms restrictWeightAt
#print axioms restrictWeight
#print axioms restrictWeight_cell
#print axioms restrictWeight_id
#print axioms restrictWeight_comp
#print axioms restrictWeight_post
#print axioms detectEquivalence
#print axioms repTensorEquivalence
#print axioms repInclusion
#print axioms repTensorEquivalence_obj
#print axioms repTensorEquivalence_map
#print axioms repCoYoneda
#print axioms repCoYoneda_functor
#print axioms physicalWeight
#print axioms PhysicalDiagram
#print axioms physicalCoYoneda
#print axioms undoDoubleOpposite
#print axioms physicalTestDiagram
#print axioms physicalWeightedRecovery
#print axioms physicalRecoveryAtIdentity
#print axioms sendAdjointEquivalence
#print axioms stackExtension
#print axioms stackExtensionAtPoint
#print axioms stackExtensionAtNerve
#print axioms liftedExtension
#print axioms recoveryAtEta
#print axioms flatWeightedRecovery
#print axioms physicalExtension
#print axioms physicalExtensionAtEta
#print axioms crossLeg_left_assoc
#print axioms repInclusionPre
#print axioms repInclusionPre_id
#print axioms repInclusionPre_comp
#print axioms doubleOp
#print axioms reverseCompositeSquare
#print axioms reverseUnitSquare
#print axioms indexedDiagram
#print axioms indexedDiagram_mapId
#print axioms indexedDiagram_mapComp
#print axioms coYonedaStrong
#print axioms coYonedaStrong_isEquivalence
#print axioms pseudoDataEq
#print axioms pseudoAssocEq
#print axioms discretePseudoEq
#print axioms ordinaryCompEq
#print axioms preStrong
#print axioms ExtendsAlongEta
#print axioms unrestrictEta
#print axioms extensionNecessary
#print axioms undoReversal
#print axioms unitRecovery
#print axioms coherentWeightedRecovery
#print axioms extensionIffFactorization
#print axioms extensionIffFlat
#print axioms extensionCriterion
#print axioms noExtensionIffWitness
#print axioms physicalCoherentRecovery
#print axioms physicalExtensionIff
#print axioms physicalExtensionByImages
#print axioms physicalExtensionFlag
end KUOS.Architecture.DependentOriginationEtaV5
