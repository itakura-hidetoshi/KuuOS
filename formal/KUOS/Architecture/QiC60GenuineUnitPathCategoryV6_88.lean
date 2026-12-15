import KUOS.Architecture.QiC60GenuineHigherHomPastingV6_87
import Mathlib.CategoryTheory.Sigma.Basic
import Mathlib.CategoryTheory.Discrete.Basic
import Mathlib.CategoryTheory.Products.Basic

/-!
Qi v6.88 R5 — path-indexed genuine higher Hom completion.
R5 corrects R4 doc-comment/option placement and elaborates the product
morphism pair before applying congrArg to the sigma constructor.
R4 repairs the elaboration of the fixed R1–R3 statements using pinned Mathlib
product morphisms, explicitly indexed sigma morphisms and fully faithful inclusion.
Reuse Mathlib typed paths, products and coproduct categories. A path shape
records its receiver endpoints; each factor retains the actual v6.85
higher Hom category, not its object set or a numerical shadow.
The empty path is not a v6.87 pasted witness. No new relation on old witnesses.
The candidate establishes composition functors, object-level unit/associativity,
and exact singleton Hom recovery. Higher coherence of composition maps and
evaluation into the original paste are separate obligations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV688
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000

noncomputable section

section PathCategory
variable {V : Type} [Quiver.{0} V]

/-- A fiber is the actual finite product of categories on the ordered
typed edges. Its empty factor is the discrete singleton category. -/
def selectedV688Fibre (H : V → V → Cat.{0,0}) {A : V} :
    {B : V} → Quiver.Path A B → Cat.{0,0}
  | _, .nil => Cat.of (Discrete PUnit)
  | _, @Quiver.Path.cons _ _ _ B C p _ =>
      Cat.of ((selectedV688Fibre H p) × (H B C))

/-- Distinct shapes are not silently compared; within a shape every
component arrow is an actual arrow in the corresponding factor. -/
abbrev SelectedV688Space (H : V → V → Cat.{0,0}) (A B : V) :=
  Σ p : Quiver.Path A B, selectedV688Fibre H p

variable (H : V → V → Cat.{0,0})
variable {A B C D : V}

set_option backward.isDefEq.respectTransparency false in
/-- Genuine functorial concatenation of the fixed-shape product categories. -/
def selectedV688Join (p : Quiver.Path A B) :
    {C : V} → (q : Quiver.Path B C) →
    (selectedV688Fibre H p × selectedV688Fibre H q) ⥤
      selectedV688Fibre H (p.comp q)
  | _, .nil => CategoryTheory.Prod.fst _ _
  | _, @Quiver.Path.cons _ _ _ _ _ q _ =>
      let J := selectedV688Join p q
      { obj := fun X => (J.obj (X.1, X.2.1), X.2.2)
        map := fun f => (J.map (f.1, f.2.1), f.2.2)
        map_id := by
          intro X
          exact _root_.Prod.ext (J.map_id (X.1, X.2.1)) rfl
        map_comp := by
          intro X Y Z f g
          let f₀ : (X.1, X.2.1) ⟶ (Y.1, Y.2.1) := (f.1, f.2.1)
          let g₀ : (Y.1, Y.2.1) ⟶ (Z.1, Z.2.1) := (g.1, g.2.1)
          exact _root_.Prod.ext (J.map_comp f₀ g₀) rfl }

set_option backward.isDefEq.respectTransparency false in
/-- Assembly over all typed shapes. A sigma morphism exists only within
its fixed shape, so actual component maps can be concatenated directly. -/
def selectedV688Compose (A B C : V) :
    (SelectedV688Space H A B × SelectedV688Space H B C) ⥤
      SelectedV688Space H A C where
  obj X := ⟨X.1.1.comp X.2.1,
    (selectedV688Join H X.1.1 X.2.1).obj (X.1.2, X.2.2)⟩
  map := by
    rintro ⟨⟨p,x⟩,⟨q,y⟩⟩ ⟨⟨p',x'⟩,⟨q',y'⟩⟩ ⟨f,g⟩
    change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
      (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
    change Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
      (selectedV688Fibre H r : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
    cases f with
    | mk f =>
      cases g with
      | mk g =>
        exact CategoryTheory.Sigma.SigmaHom.mk
          ((selectedV688Join H p q).map (f,g))
  map_id := by
    rintro ⟨⟨p,x⟩,⟨q,y⟩⟩
    exact congrArg (fun f => CategoryTheory.Sigma.SigmaHom.mk f)
      ((selectedV688Join H p q).map_id (x,y))
  map_comp := by
    rintro ⟨⟨p,x⟩,⟨q,y⟩⟩ ⟨⟨p',x'⟩,⟨q',y'⟩⟩ ⟨⟨p'',x''⟩,⟨q'',y''⟩⟩
      ⟨f,g⟩ ⟨f',g'⟩
    change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
      (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
    change Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
      (selectedV688Fibre H r : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
    change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
      (selectedV688Fibre H r : Type)) ⟨p',x'⟩ ⟨p'',x''⟩ at f'
    change Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
      (selectedV688Fibre H r : Type)) ⟨q',y'⟩ ⟨q'',y''⟩ at g'
    cases f with
    | mk f =>
      cases g with
      | mk g =>
        cases f' with
        | mk f' =>
          cases g' with
          | mk g' =>
            let J := selectedV688Join H p q
            have h := J.map_comp
              (CategoryTheory.Prod.mkHom
                (C := (selectedV688Fibre H p : Type))
                (D := (selectedV688Fibre H q : Type)) f g)
              (CategoryTheory.Prod.mkHom
                (C := (selectedV688Fibre H p : Type))
                (D := (selectedV688Fibre H q : Type)) f' g')
            exact congrArg (fun k => CategoryTheory.Sigma.SigmaHom.mk k) h

def selectedV688Unit (A : V) : SelectedV688Space H A A :=
  ⟨.nil, ⟨PUnit.unit⟩⟩

/-- Extend a shape by one actual category object; the old payload is kept. -/
def selectedV688Snoc (e : B ⟶ C) (X : SelectedV688Space H A B)
    (Y : H B C) : SelectedV688Space H A C :=
  ⟨X.1.cons e, (X.2,Y)⟩

theorem selectedV688RightUnitObj (X : SelectedV688Space H A B) :
    (selectedV688Compose H A B B).obj (X, selectedV688Unit H B) = X := by
  cases X
  rfl

set_option backward.isDefEq.respectTransparency false in
theorem selectedV688LeftUnitObj (X : SelectedV688Space H A B) :
    (selectedV688Compose H A A B).obj (selectedV688Unit H A, X) = X := by
  rcases X with ⟨p,x⟩
  induction p with
  | nil =>
      change (⟨Quiver.Path.nil, _⟩ : SelectedV688Space H A A) = ⟨Quiver.Path.nil, x⟩
      exact congrArg
        (fun z : selectedV688Fibre H (Quiver.Path.nil : Quiver.Path A A) =>
          (⟨Quiver.Path.nil,z⟩ : SelectedV688Space H A A))
        (Subsingleton.elim (α := Discrete PUnit) _ _)
  | cons p e ih =>
      rcases x with ⟨x,y⟩
      exact congrArg (fun T => selectedV688Snoc H e T y) (ih x)

theorem selectedV688AssocObj (X : SelectedV688Space H A B)
    (Y : SelectedV688Space H B C) (Z : SelectedV688Space H C D) :
    (selectedV688Compose H A C D).obj ((selectedV688Compose H A B C).obj (X,Y), Z) =
    (selectedV688Compose H A B D).obj (X, (selectedV688Compose H B C D).obj (Y,Z)) := by
  rcases Z with ⟨p,z⟩
  induction p with
  | nil => rfl
  | cons p e ih =>
      rcases z with ⟨z,w⟩
      exact congrArg (fun T => selectedV688Snoc H e T w) (ih z)

set_option backward.isDefEq.respectTransparency false in
theorem selectedV688ShapeHom {X Y : SelectedV688Space H A B} (f : X ⟶ Y) :
    X.1 = Y.1 := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f
  rfl

set_option backward.isDefEq.respectTransparency false in
/-- The singleton shape does not collapse the original category. -/
def selectedV688Single (e : A ⟶ B) : H A B ⥤ SelectedV688Space H A B :=
  CategoryTheory.Prod.sectR (⟨PUnit.unit⟩ : Discrete PUnit) (H A B) ⋙
    CategoryTheory.Sigma.incl (C := fun p : Quiver.Path A B =>
      (selectedV688Fibre H p : Type)) e.toPath

set_option backward.isDefEq.respectTransparency false in
/-- Exact recovery of every original Hom, not only its nonemptiness. -/
def selectedV688SingleHomEquiv (e : A ⟶ B) (X Y : H A B) :
    (X ⟶ Y) ≃ ((selectedV688Single H e).obj X ⟶
      (selectedV688Single H e).obj Y) := by
  let F := CategoryTheory.Prod.sectR (⟨PUnit.unit⟩ : Discrete PUnit) (H A B)
  let G := CategoryTheory.Sigma.incl (C := fun p : Quiver.Path A B =>
    (selectedV688Fibre H p : Type)) e.toPath
  let hF : F.FullyFaithful :=
    { preimage := fun f => f.2
      map_preimage := by
        intro U W f
        change ((𝟙 (⟨PUnit.unit⟩ : Discrete PUnit)), f.2) = f
        exact _root_.Prod.ext (Subsingleton.elim _ _) rfl
      preimage_map := by
        intro U W f
        rfl }
  let hG := Functor.FullyFaithful.ofFullyFaithful G
  exact (hF.comp hG).homEquiv

theorem selectedV688SingleNonempty (e : A ⟶ B) (X Y : H A B) :
    Nonempty ((selectedV688Single H e).obj X ⟶
      (selectedV688Single H e).obj Y) ↔ Nonempty (X ⟶ Y) := by
  constructor
  · rintro ⟨f⟩
    exact ⟨(selectedV688SingleHomEquiv H e X Y).symm f⟩
  · rintro ⟨f⟩
    exact ⟨(selectedV688SingleHomEquiv H e X Y) f⟩

set_option backward.isDefEq.respectTransparency false in
theorem selectedV688UnitNotSingleton (e : A ⟶ A) (X : H A A) :
    ¬ Nonempty (selectedV688Unit H A ⟶ (selectedV688Single H e).obj X) := by
  rintro ⟨f⟩
  have h := congrArg Quiver.Path.length (selectedV688ShapeHom H f)
  change (0 : Nat) = 1 at h
  omega

end PathCategory

/-- A vertex includes the chosen generator representatives, not merely
the receiver functor after forgetting its proof-relevant step data. -/
structure SelectedV688Vertex (a b : Fin 9) where
  receiver : SelectedV665Receiver a b
  steps : SelectedV671Steps receiver

/-- This quiver indexes only the shape; actual witnesses live in the fibers. -/
instance selectedV688VertexQuiver (a b : Fin 9) : Quiver.{0} (SelectedV688Vertex a b) where
  Hom _ _ := PUnit

variable {a b : Fin 9}

def selectedV688GlobalH (A B : SelectedV688Vertex a b) : Cat.{0,0} :=
  Cat.of (SelectedV685Global A.steps B.steps)

def selectedV688GlobalSingle (A B : SelectedV688Vertex a b) :
    SelectedV685Global A.steps B.steps ⥤
      SelectedV688Space selectedV688GlobalH A B :=
  selectedV688Single selectedV688GlobalH (PUnit.unit : A ⟶ B)

/-- Neither direction of the original global left-unit obstruction is lost
by passing to the enlarged category of typed witness paths. -/
theorem selectedV688GlobalNoLeftUnit {A B : SelectedV688Vertex a b}
    (I : SelectedV685Global A.steps A.steps)
    (W : SelectedV685Global A.steps B.steps) :
    (¬ Nonempty ((selectedV688GlobalSingle A B).obj (selectedV687GlobalPaste I W) ⟶
      (selectedV688GlobalSingle A B).obj W)) ∧
    (¬ Nonempty ((selectedV688GlobalSingle A B).obj W ⟶
      (selectedV688GlobalSingle A B).obj (selectedV687GlobalPaste I W))) := by
  have h := selectedV687GlobalNoLeftUnit I W
  constructor
  · intro f
    exact h.1 ((selectedV688SingleNonempty selectedV688GlobalH
      (PUnit.unit : A ⟶ B) (selectedV687GlobalPaste I W) W).mp f)
  · intro f
    exact h.2 ((selectedV688SingleNonempty selectedV688GlobalH
      (PUnit.unit : A ⟶ B) W (selectedV687GlobalPaste I W)).mp f)

theorem selectedV688GlobalNoRightUnit {A B : SelectedV688Vertex a b}
    (W : SelectedV685Global A.steps B.steps)
    (I : SelectedV685Global B.steps B.steps) :
    (¬ Nonempty ((selectedV688GlobalSingle A B).obj (selectedV687GlobalPaste W I) ⟶
      (selectedV688GlobalSingle A B).obj W)) ∧
    (¬ Nonempty ((selectedV688GlobalSingle A B).obj W ⟶
      (selectedV688GlobalSingle A B).obj (selectedV687GlobalPaste W I))) := by
  have h := selectedV687GlobalNoRightUnit W I
  constructor
  · intro f
    exact h.1 ((selectedV688SingleNonempty selectedV688GlobalH
      (PUnit.unit : A ⟶ B) (selectedV687GlobalPaste W I) W).mp f)
  · intro f
    exact h.2 ((selectedV688SingleNonempty selectedV688GlobalH
      (PUnit.unit : A ⟶ B) W (selectedV687GlobalPaste W I)).mp f)

#print axioms selectedV688Fibre
#print axioms SelectedV688Space
#print axioms selectedV688Join
#print axioms selectedV688Compose
#print axioms selectedV688Unit
#print axioms selectedV688Snoc
#print axioms selectedV688RightUnitObj
#print axioms selectedV688LeftUnitObj
#print axioms selectedV688AssocObj
#print axioms selectedV688ShapeHom
#print axioms selectedV688Single
#print axioms selectedV688SingleHomEquiv
#print axioms selectedV688SingleNonempty
#print axioms selectedV688UnitNotSingleton
#print axioms SelectedV688Vertex
#print axioms selectedV688VertexQuiver
#print axioms selectedV688GlobalH
#print axioms selectedV688GlobalSingle
#print axioms selectedV688GlobalNoLeftUnit
#print axioms selectedV688GlobalNoRightUnit

end
end KUOS.Architecture.QiC60SharedEdgeV688
