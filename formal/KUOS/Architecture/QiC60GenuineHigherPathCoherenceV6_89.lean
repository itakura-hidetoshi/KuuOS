import KUOS.Architecture.QiC60GenuineUnitPathCategoryV6_88
import Mathlib.CategoryTheory.EqToHom

/-!
Qi v6.89 R2 — actual horizontal path maps, interchange and unit coherence.
R2 uses the pinned explicit discrete Hom subsingleton instance in the nil case.
Retain v6.88's exact sigma/product Hom types and original composition functor.
The object laws are reused, not reconstructed. Heterogeneous equalities are
converted to exact categorical transport via the existing Mathlib theorems.
No quotient of the original witnesses; no new replacement relation.
Arrow-level associativity and higher incidence compatibility remain separate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV689
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV688

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
set_option backward.isDefEq.respectTransparency false

noncomputable section

variable {V : Type} [Quiver.{0} V]
variable (H : V → V → Cat.{0,0})
variable {A B C D : V}

/-- Horizontal map uses the original v6.88 functor on actual product arrows. -/
def selectedV689Horizontal
    {X X' : SelectedV688Space H A B} {Y Y' : SelectedV688Space H B C}
    (f : X ⟶ X') (g : Y ⟶ Y') :
    (selectedV688Compose H A B C).obj (X,Y) ⟶
      (selectedV688Compose H A B C).obj (X',Y') :=
  (selectedV688Compose H A B C).map
    (⟨f,g⟩ : (X,Y) ⟶ (X',Y'))

theorem selectedV689HorizontalId (X : SelectedV688Space H A B)
    (Y : SelectedV688Space H B C) :
    selectedV689Horizontal H (𝟙 X) (𝟙 Y) =
      𝟙 ((selectedV688Compose H A B C).obj (X,Y)) :=
  (selectedV688Compose H A B C).map_id (X,Y)

/-- Actual middle-four interchange, not equality of numerical observers. -/
theorem selectedV689Interchange
    {X X' X'' : SelectedV688Space H A B}
    {Y Y' Y'' : SelectedV688Space H B C}
    (f : X ⟶ X') (f' : X' ⟶ X'') (g : Y ⟶ Y') (g' : Y' ⟶ Y'') :
    selectedV689Horizontal H (f ≫ f') (g ≫ g') =
      selectedV689Horizontal H f g ≫ selectedV689Horizontal H f' g' :=
  (selectedV688Compose H A B C).map_comp
    (⟨f,g⟩ : (X,Y) ⟶ (X',Y'))
    (⟨f',g'⟩ : (X',Y') ⟶ (X'',Y''))

theorem selectedV689WhiskerExchange
    {X X' : SelectedV688Space H A B} {Y Y' : SelectedV688Space H B C}
    (f : X ⟶ X') (g : Y ⟶ Y') :
    selectedV689Horizontal H f (𝟙 Y) ≫ selectedV689Horizontal H (𝟙 X') g =
      selectedV689Horizontal H (𝟙 X) g ≫ selectedV689Horizontal H f (𝟙 Y') := by
  calc
    _ = selectedV689Horizontal H (f ≫ 𝟙 X') (𝟙 Y ≫ g) :=
      (selectedV689Interchange H f (𝟙 X') (𝟙 Y) g).symm
    _ = selectedV689Horizontal H (𝟙 X ≫ f) (g ≫ 𝟙 Y') := by
      simp only [Category.comp_id, Category.id_comp]
    _ = _ := selectedV689Interchange H (𝟙 X) f g (𝟙 Y')

/-- Genuine inclusion of a fixed-shape arrow into its sigma category. -/
abbrev selectedV689FibreMap (p : Quiver.Path A B)
    {X Y : selectedV688Fibre H p} (f : X ⟶ Y) :
    (⟨p,X⟩ : SelectedV688Space H A B) ⟶ ⟨p,Y⟩ :=
  CategoryTheory.Sigma.SigmaHom.mk
    (C := fun r : Quiver.Path A B => (selectedV688Fibre H r : Type)) f

/-- Right unit for every actual path arrow, including noninvertible arrows. -/
theorem selectedV689RightUnitMap {X Y : SelectedV688Space H A B} (f : X ⟶ Y) :
    HEq (selectedV689Horizontal H f (𝟙 (selectedV688Unit H B))) f := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f
  rfl

theorem selectedV689RightUnitFunctor :
    CategoryTheory.Prod.sectL (SelectedV688Space H A B) (selectedV688Unit H B) ⋙
      selectedV688Compose H A B B = 𝟭 (SelectedV688Space H A B) := by
  apply Functor.hext
  · intro X
    exact selectedV688RightUnitObj H X
  · intro X Y f
    exact selectedV689RightUnitMap H f

/-- Append an actual last-factor arrow; do not identify any distinct arrows. -/
def selectedV689SnocMap (e : B ⟶ C)
    {X Y : SelectedV688Space H A B} {U W : H B C}
    (f : X ⟶ Y) (g : U ⟶ W) :
    selectedV688Snoc H e X U ⟶ selectedV688Snoc H e Y W := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f =>
    exact selectedV689FibreMap H (p.cons e)
      (CategoryTheory.Prod.mkHom
        (C := (selectedV688Fibre H p : Type)) (D := (H B C : Type)) f g)

theorem selectedV689SnocCongr (e : B ⟶ C)
    {X X' Y Y' : SelectedV688Space H A B} {U W : H B C}
    (hx : X = X') (hy : Y = Y') (f : X ⟶ Y) (f' : X' ⟶ Y')
    (hf : HEq f f') (g : U ⟶ W) :
    HEq (selectedV689SnocMap H e f g) (selectedV689SnocMap H e f' g) := by
  cases hx
  cases hy
  cases hf
  rfl

/-- The recursive join acts on the entire final arrow, not just its shape. -/
theorem selectedV689HorizontalSnoc (e : C ⟶ D)
    {X X' : SelectedV688Space H A B} {Y Y' : SelectedV688Space H B C}
    {U W : H C D} (f : X ⟶ X') (g : Y ⟶ Y') (h : U ⟶ W) :
    HEq (selectedV689Horizontal H f (selectedV689SnocMap H e g h))
      (selectedV689SnocMap H e (selectedV689Horizontal H f g) h) := by
  rcases X with ⟨p,x⟩
  rcases X' with ⟨p',x'⟩
  rcases Y with ⟨q,y⟩
  rcases Y' with ⟨q',y'⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨p',x'⟩ at f
  change Sigma.SigmaHom (C := fun r : Quiver.Path B C =>
    (selectedV688Fibre H r : Type)) ⟨q,y⟩ ⟨q',y'⟩ at g
  cases f
  cases g
  rfl

/-- Induction over the actual ordered product, with an empty discrete base. -/
theorem selectedV689LeftFibreMap (p : Quiver.Path A B)
    (x y : selectedV688Fibre H p) (f : x ⟶ y) :
    HEq (selectedV689Horizontal H (𝟙 (selectedV688Unit H A))
        (selectedV689FibreMap H p f))
      (selectedV689FibreMap H p f) := by
  induction p with
  | nil =>
      have hx : x = (⟨PUnit.unit⟩ : Discrete PUnit) :=
        Subsingleton.elim (α := Discrete PUnit) _ _
      subst x
      have hy : y = (⟨PUnit.unit⟩ : Discrete PUnit) :=
        Subsingleton.elim (α := Discrete PUnit) _ _
      subst y
      have hf : f = 𝟙 (⟨PUnit.unit⟩ : Discrete PUnit) :=
        @Subsingleton.elim _
          (Discrete.instSubsingletonDiscreteHom
            (⟨PUnit.unit⟩ : Discrete PUnit) (⟨PUnit.unit⟩ : Discrete PUnit)) _ _
      subst f
      rfl
  | cons p e ih =>
      rcases x with ⟨x,u⟩
      rcases y with ⟨y,w⟩
      rcases f with ⟨f,g⟩
      let k := selectedV689FibreMap H p f
      have h₁ := selectedV689HorizontalSnoc H e
        (𝟙 (selectedV688Unit H A)) k g
      have h₂ := selectedV689SnocCongr H e
        (selectedV688LeftUnitObj H ⟨p,x⟩)
        (selectedV688LeftUnitObj H ⟨p,y⟩)
        (selectedV689Horizontal H (𝟙 (selectedV688Unit H A)) k)
        k (ih x y f) g
      exact h₁.trans h₂

theorem selectedV689LeftUnitMap {X Y : SelectedV688Space H A B} (f : X ⟶ Y) :
    HEq (selectedV689Horizontal H (𝟙 (selectedV688Unit H A)) f) f := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  change Sigma.SigmaHom (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  cases f with
  | mk f => exact selectedV689LeftFibreMap H p _ _ f

theorem selectedV689LeftUnitFunctor :
    CategoryTheory.Prod.sectR (selectedV688Unit H A) (SelectedV688Space H A B) ⋙
      selectedV688Compose H A A B = 𝟭 (SelectedV688Space H A B) := by
  apply Functor.hext
  · intro X
    exact selectedV688LeftUnitObj H X
  · intro X Y f
    exact selectedV689LeftUnitMap H f

/-- Exact typed unit transport; no identification of distinct endpoints. -/
theorem selectedV689LeftUnitTransport {X Y : SelectedV688Space H A B} (f : X ⟶ Y) :
    selectedV689Horizontal H (𝟙 (selectedV688Unit H A)) f =
      eqToHom (selectedV688LeftUnitObj H X) ≫ f ≫
        eqToHom (selectedV688LeftUnitObj H Y).symm :=
  (conj_eqToHom_iff_heq _ _ (selectedV688LeftUnitObj H X)
    (selectedV688LeftUnitObj H Y)).2 (selectedV689LeftUnitMap H f)

#print axioms selectedV689Horizontal
#print axioms selectedV689HorizontalId
#print axioms selectedV689Interchange
#print axioms selectedV689WhiskerExchange
#print axioms selectedV689FibreMap
#print axioms selectedV689RightUnitMap
#print axioms selectedV689RightUnitFunctor
#print axioms selectedV689SnocMap
#print axioms selectedV689SnocCongr
#print axioms selectedV689HorizontalSnoc
#print axioms selectedV689LeftFibreMap
#print axioms selectedV689LeftUnitMap
#print axioms selectedV689LeftUnitFunctor
#print axioms selectedV689LeftUnitTransport

end
end KUOS.Architecture.QiC60SharedEdgeV689
