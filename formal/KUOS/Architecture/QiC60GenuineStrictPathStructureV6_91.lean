import KUOS.Architecture.QiC60GenuineHigherPathAssociativityV6_90

/-! Strict Cat-valued composition on paths and its singleton comparison boundary.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV691
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV687
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV690

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
set_option backward.isDefEq.respectTransparency false
noncomputable section

/-- A small strict 2-category presented by Hom categories and composition
functors. Both ternary functors use the same left-bracketed product. -/
structure SelectedV691Strict (V : Type) where
  hom : V → V → Cat.{0,0}
  unit : (A : V) → hom A A
  comp : (A B C : V) → (hom A B × hom B C) ⥤ hom A C
  leftUnit : ∀ A B, CategoryTheory.Prod.sectR (unit A) (hom A B) ⋙
    comp A A B = 𝟭 (hom A B)
  rightUnit : ∀ A B, CategoryTheory.Prod.sectL (hom A B) (unit B) ⋙
    comp A B B = 𝟭 (hom A B)
  assoc : ∀ A B C D,
    selectedV690Pair (CategoryTheory.Prod.fst (hom A B × hom B C) (hom C D) ⋙ comp A B C)
      (CategoryTheory.Prod.snd _ (hom C D)) ⋙ comp A C D =
    selectedV690Pair
      (CategoryTheory.Prod.fst (hom A B × hom B C) (hom C D) ⋙ CategoryTheory.Prod.fst _ _)
      (selectedV690Pair (CategoryTheory.Prod.fst _ _ ⋙ CategoryTheory.Prod.snd _ _)
        (CategoryTheory.Prod.snd _ _) ⋙ comp B C D) ⋙ comp A B D

variable {V : Type}

/-- Interchange follows from functoriality of the supplied composition. -/
theorem selectedV691Interchange (S : SelectedV691Strict V) {A B C : V}
    {X X' X'' : S.hom A B} {Y Y' Y'' : S.hom B C}
    (f : X ⟶ X') (f' : X' ⟶ X'') (g : Y ⟶ Y') (g' : Y' ⟶ Y'') :
    (S.comp A B C).map (⟨f ≫ f',g ≫ g'⟩ : (X,Y) ⟶ (X'',Y'')) =
      (S.comp A B C).map (⟨f,g⟩ : (X,Y) ⟶ (X',Y')) ≫
      (S.comp A B C).map (⟨f',g'⟩ : (X',Y') ⟶ (X'',Y'')) :=
  (S.comp A B C).map_comp (⟨f,g⟩ : (X,Y) ⟶ (X',Y'))
    (⟨f',g'⟩ : (X',Y') ⟶ (X'',Y''))

def selectedV691Paths [Quiver.{0} V] (H : V → V → Cat.{0,0}) :
    SelectedV691Strict V where
  hom A B := Cat.of (SelectedV688Space H A B)
  unit := selectedV688Unit H
  comp := selectedV688Compose H
  leftUnit _ _ := selectedV689LeftUnitFunctor H
  rightUnit _ _ := selectedV689RightUnitFunctor H
  assoc _ _ _ _ := selectedV690AssocFunctor H

/-- The single-edge embedding cannot compare a pair with any one edge. -/
theorem selectedV691NoShortening [Quiver.{0} V] (H : V → V → Cat.{0,0})
    {A B C : V} (e : A ⟶ B) (d : B ⟶ C) (t : A ⟶ C)
    (X : H A B) (Y : H B C) (Z : H A C) :
    let P := ((selectedV691Paths H).comp A B C).obj
      ((selectedV688Single H e).obj X, (selectedV688Single H d).obj Y)
    let Q := (selectedV688Single H t).obj Z
    (¬ Nonempty (P ⟶ Q)) ∧ (¬ Nonempty (Q ⟶ P)) := by
  constructor
  · rintro ⟨f⟩
    have h := congrArg Quiver.Path.length (selectedV688ShapeHom H f)
    change (2 : Nat) = 1 at h
    omega
  · rintro ⟨f⟩
    have h := congrArg Quiver.Path.length (selectedV688ShapeHom H f)
    change (1 : Nat) = 2 at h
    omega

def selectedV691Global (a b : Fin 9) : SelectedV691Strict (SelectedV688Vertex a b) :=
  selectedV691Paths selectedV688GlobalH

variable {a b : Fin 9}

theorem selectedV691GlobalRecovery {A B : SelectedV688Vertex a b}
    (X Y : SelectedV685Global A.steps B.steps) :
    Nonempty ((X ⟶ Y) ≃ ((selectedV688GlobalSingle A B).obj X ⟶
      (selectedV688GlobalSingle A B).obj Y)) :=
  ⟨selectedV688SingleHomEquiv selectedV688GlobalH (PUnit.unit : A ⟶ B) X Y⟩

theorem selectedV691GlobalPasteBoundary {A B C : SelectedV688Vertex a b}
    (X : SelectedV685Global A.steps B.steps) (Y : SelectedV685Global B.steps C.steps) :
    let P := ((selectedV691Global a b).comp A B C).obj
      ((selectedV688GlobalSingle A B).obj X, (selectedV688GlobalSingle B C).obj Y)
    let Q := (selectedV688GlobalSingle A C).obj (selectedV687GlobalPaste X Y)
    (¬ Nonempty (P ⟶ Q)) ∧ (¬ Nonempty (Q ⟶ P)) :=
  selectedV691NoShortening selectedV688GlobalH (PUnit.unit : A ⟶ B)
    (PUnit.unit : B ⟶ C) (PUnit.unit : A ⟶ C) X Y (selectedV687GlobalPaste X Y)

#print axioms SelectedV691Strict
#print axioms selectedV691Interchange
#print axioms selectedV691Paths
#print axioms selectedV691NoShortening
#print axioms selectedV691Global
#print axioms selectedV691GlobalRecovery
#print axioms selectedV691GlobalPasteBoundary

end
end KUOS.Architecture.QiC60SharedEdgeV691
