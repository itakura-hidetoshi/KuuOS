import KUOS.Architecture.DependentOriginationEtaV4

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
  rw [← Category.assoc, G.mapComp_assoc_right_hom]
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

def evalTerm {s t : Point X G} (p : Term X G s t) : evalPoint T s ⟶ evalPoint T t :=
  match p with
  | .nil _ => 𝟙 _
  | .left a k y => ((T.app a).toFunctor.map k).app y
  | .right a x k => ((T.app a).toFunctor.obj x).map k
  | .cross f x y => ((T.naturality f).hom.toNatTrans.app x).app y
  | .back f x y => ((T.naturality f).inv.toNatTrans.app x).app y
  | .mul p q => evalTerm T p ≫ evalTerm T q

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
def tensorCategory : Category.{uT} (Point X G) where
  Hom := TensorHom
  id s := termClass (.nil s)
  comp := tensorComp
  id_comp := by
    intro s t p
    apply descendTerm_ext
    intro D U
    rw [descendTerm_comp]
    exact Category.id_comp _
  comp_id := by
    intro s t p
    apply descendTerm_ext
    intro D U
    rw [descendTerm_comp]
    exact Category.comp_id _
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
def realize : tensor X G ⥤ B where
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
  let ε : i ⋙ r ≅ 𝟭 A := eqToIso (h A r).symm ≪≫ (e A).counitIso.app _
  let μ : r ⋙ i ≅ 𝟭 B := (e B).functor.preimageIso
    (eqToIso (h B (r ⋙ i)) ≪≫ (Functor.associator i r i).symm ≪≫
      ((Functor.whiskeringRight A A B).obj i).mapIso ε ≪≫ Functor.leftUnitor i ≪≫
      (Functor.rightUnitor i).symm ≪≫ eqToIso (h B (𝟭 B)).symm)
  exact CategoryTheory.Equivalence.mk i r ε.symm μ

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
def undoDoubleOpposite {L : Type} [Category.{0} L] : (Lᵒᵖ)ᵒᵖ ⥤ L where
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
end KUOS.Architecture.DependentOriginationEtaV5
