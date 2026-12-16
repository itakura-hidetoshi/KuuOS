import KUOS.Architecture.QiC60FinitePathCoherenceDescentV7_05

/-! Shape-preserving incidence diagram and joint detection on the path category.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV706
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

theorem selectedV706Ext {I : Type} {C : I → Type} [∀ i, Category.{0} (C i)]
    {D : Type} [Category.{0} D] (F G : (Σ i, C i) ⥤ D)
    (h : ∀ i, CategoryTheory.Sigma.incl (C := C) i ⋙ F =
      CategoryTheory.Sigma.incl (C := C) i ⋙ G) : F = G := by
  apply CategoryTheory.Functor.hext
  · rintro ⟨i,x⟩
    exact congrArg (fun L : C i ⥤ D => L.obj x) (h i)
  · rintro ⟨i,x⟩ ⟨j,y⟩ f
    change CategoryTheory.Sigma.SigmaHom (C := C) ⟨i,x⟩ ⟨j,y⟩ at f
    cases f with
    | mk f =>
      have aux {E : Type} [Category.{0} E] {L M : E ⥤ D} (e : L = M)
          {u v : E} (k : u ⟶ v) : HEq (L.map k) (M.map k) := by
        cases e
        rfl
      exact aux (h _) f

variable (A B : SelectedV688Vertex a b)

def selectedV706Project (s : Site) :
    SelectedV688Space selectedV688GlobalH A B ⥤ SelectedV688Space (selectedV700Site s) A B :=
  CategoryTheory.Sigma.desc
    (C := fun p : Quiver.Path A B => (selectedV688Fibre selectedV688GlobalH p : Type))
    (fun p => selectedV700Project s p ⋙ CategoryTheory.Sigma.incl
      (C := fun r : Quiver.Path A B => (selectedV688Fibre (selectedV700Site s) r : Type)) p)

def selectedV706Restrict {s t : Site} (h : s ≤ t) :
    SelectedV688Space (selectedV700Site s) A B ⥤ SelectedV688Space (selectedV700Site t) A B :=
  CategoryTheory.Sigma.desc
    (C := fun p : Quiver.Path A B => (selectedV688Fibre (selectedV700Site s) p : Type))
    (fun p => selectedV700Restrict h p ⋙ CategoryTheory.Sigma.incl
      (C := fun r : Quiver.Path A B => (selectedV688Fibre (selectedV700Site t) r : Type)) p)

theorem selectedV706ProjectShape (s : Site) (X : SelectedV688Space selectedV688GlobalH A B) :
    ((selectedV706Project A B s).obj X).1 = X.1 := rfl

theorem selectedV706RestrictShape {s t : Site} (h : s ≤ t)
    (X : SelectedV688Space (selectedV700Site s) A B) :
    ((selectedV706Restrict A B h).obj X).1 = X.1 := rfl

theorem selectedV706Identity (s : Site) :
    selectedV706Restrict A B (le_refl s) = 𝟭 (SelectedV688Space (selectedV700Site s) A B) := by
  apply selectedV706Ext
  intro p
  exact congrArg (fun F => F ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A B => (selectedV688Fibre (selectedV700Site s) r : Type)) p)
    (selectedV700Identity s p)

theorem selectedV706Compose {s t u : Site} (h : s ≤ t) (k : t ≤ u) :
    selectedV706Restrict A B h ⋙ selectedV706Restrict A B k =
      selectedV706Restrict A B (le_trans h k) := by
  apply selectedV706Ext
  intro p
  exact congrArg (fun F => F ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A B => (selectedV688Fibre (selectedV700Site u) r : Type)) p)
    (selectedV700Compose h k p)

theorem selectedV706Natural {s t : Site} (h : s ≤ t) :
    selectedV706Project A B s ⋙ selectedV706Restrict A B h = selectedV706Project A B t := by
  apply selectedV706Ext
  intro p
  exact congrArg (fun F => F ⋙ CategoryTheory.Sigma.incl
    (C := fun r : Quiver.Path A B => (selectedV688Fibre (selectedV700Site t) r : Type)) p)
    (selectedV700Natural h p)

def selectedV706Diagram : Site ⥤ Cat.{0,0} where
  obj s := Cat.of (SelectedV688Space (selectedV700Site s) A B)
  map f := (selectedV706Restrict A B (leOfHom f)).toCatHom
  map_id s := Cat.ext (selectedV706Identity A B s)
  map_comp f g := Cat.ext (selectedV706Compose A B (leOfHom f) (leOfHom g)).symm

def selectedV706Cone : Cone (selectedV706Diagram A B) where
  pt := Cat.of (SelectedV688Space selectedV688GlobalH A B)
  π :=
    { app s := (selectedV706Project A B s).toCatHom
      naturality {_ _} f := Cat.ext (selectedV706Natural A B (leOfHom f)).symm }

theorem selectedV706Obstruction {s t : Site} (h : s ≤ t)
    (X : SelectedV688Space (selectedV700Site s) A B)
    (Y : SelectedV688Space (selectedV700Site t) A B) (hne : X.1 ≠ Y.1) :
    ¬ Nonempty ((selectedV706Restrict A B h).obj X ⟶ Y) ∧
    ¬ Nonempty (Y ⟶ (selectedV706Restrict A B h).obj X) := by
  constructor
  · rintro ⟨f⟩
    exact hne (selectedV688ShapeHom (selectedV700Site t) f)
  · rintro ⟨f⟩
    exact hne (selectedV688ShapeHom (selectedV700Site t) f).symm

theorem selectedV706Faces {X Y : SelectedV688Space selectedV688GlobalH A B} (f : X ⟶ Y) :
    IsIso f ↔ ∀ P : Polygon, IsIso ((selectedV706Project A B (Site.face P)).map f) := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f =>
    refine (selectedV700Faces p f).trans (forall_congr' fun P => ?_)
    exact (selectedV699Fibre (selectedV700Site (Site.face P)) p
      ((selectedV700Project (Site.face P) p).map f)).symm

theorem selectedV706Faithful {X Y : SelectedV688Space selectedV688GlobalH A B}
    (f g : X ⟶ Y) (h : ∀ P : Polygon,
      (selectedV706Project A B (Site.face P)).map f =
      (selectedV706Project A B (Site.face P)).map g) : f = g := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change CategoryTheory.Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre selectedV688GlobalH r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      refine congrArg (fun k => CategoryTheory.Sigma.SigmaHom.mk k) ?_
      apply selectedV700Faithful p _ _ f g
      intro P
      let L := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
        (selectedV688Fibre (selectedV700Site (Site.face P)) r : Type)) p
      exact L.map_injective (h P)

#print axioms selectedV706Ext
#print axioms selectedV706Project
#print axioms selectedV706Restrict
#print axioms selectedV706ProjectShape
#print axioms selectedV706RestrictShape
#print axioms selectedV706Identity
#print axioms selectedV706Compose
#print axioms selectedV706Natural
#print axioms selectedV706Diagram
#print axioms selectedV706Cone
#print axioms selectedV706Obstruction
#print axioms selectedV706Faces
#print axioms selectedV706Faithful
end
end KUOS.Architecture.QiC60SharedEdgeV706
