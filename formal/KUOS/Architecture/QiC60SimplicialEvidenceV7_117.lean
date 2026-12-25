import KUOS.Architecture.QiC60DirectedMappingV7_116

/-! Directed components, reversible loops and relative Rezk tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

open Simplicial SSet
attribute [local instance] selectedV7109Group
local notation "P₇" => Equiv.Perm Bool
local notation "B₇" => CategoryTheory.SingleObj P₇
local notation "s₇" => CategoryTheory.SingleObj.star P₇
local notation "L₇" => selectedV7112LoopSpace
local notation "N₇" => CategoryTheory.nerve
local notation "M₇" => CategoryTheory.nerveMap
local notation "R₇" => selectedV7109Rezk
local notation "T₇" => selectedV7110RezkMap

section Tests
variable {A : Type} [Category.{0} A] {K L : SSet.{0}}

/-- Strict tests into classification diagrams, for arbitrary simplicial domains. -/
def selectedV7117Test (K : SSet.{0}) (A : Type) [Category.{0} A] :
    (K ⟶ N₇ A) ≃ (R₇ (hoFunctor.obj K) ⟶ R₇ A) :=
  (selectedV7112Weak K A).trans (Equiv.ofBijective
    (fun f : hoFunctor.obj K ⥤ A => T₇ f)
    ⟨fun _ _ h => selectedV7112Faithful _ _ h,
     fun g => (selectedV7112Full g).exists⟩)

theorem selectedV7117Restrict (i : K ⟶ L) (b : L ⟶ N₇ A) :
    selectedV7117Test K A (i ≫ b) =
      T₇ (hoFunctor.map i).toFunctor ≫ selectedV7117Test L A b := by
  change T₇ (selectedV7112Weak K A (i ≫ b)) = _
  rw [selectedV7112WeakNatural]
  exact selectedV7112MapComp _ _

/-- Includes every boundary and horn inclusion. -/
def selectedV7117Fillers (i : K ⟶ L) (b : K ⟶ N₇ A) :
    {f : L ⟶ N₇ A // i ≫ f = b} ≃
    {g : R₇ (hoFunctor.obj L) ⟶ R₇ A //
      T₇ (hoFunctor.map i).toFunctor ≫ g = selectedV7117Test K A b} where
  toFun f := ⟨selectedV7117Test L A f.val,
    (selectedV7117Restrict i f.val).symm.trans (congrArg (selectedV7117Test K A) f.property)⟩
  invFun g := ⟨(selectedV7117Test L A).symm g.val,by
    apply (selectedV7117Test K A).injective
    rw [selectedV7117Restrict,Equiv.apply_symm_apply,g.property]⟩
  left_inv f := Subtype.ext ((selectedV7117Test L A).symm_apply_apply f.val)
  right_inv g := Subtype.ext ((selectedV7117Test L A).apply_symm_apply g.val)

theorem selectedV7117Barrier (i : K ⟶ L) (b : K ⟶ N₇ A) :
    (¬ ∃ f : L ⟶ N₇ A, i ≫ f = b) ↔
    ¬ ∃ g : R₇ (hoFunctor.obj L) ⟶ R₇ A,
      T₇ (hoFunctor.map i).toFunctor ≫ g = selectedV7117Test K A b := by
  apply not_congr
  constructor
  · rintro ⟨f,h⟩
    let g := selectedV7117Fillers i b ⟨f,h⟩
    exact ⟨g.val,g.property⟩
  · rintro ⟨g,h⟩
    let f := (selectedV7117Fillers i b).symm ⟨g,h⟩
    exact ⟨f.val,f.property⟩

end Tests

section Mapping
variable {C : Type} [Category.{0} C] {X Y Z : C}
local notation "D₇" => SelectedV7109Fibre

abbrev SelectedV7117Model (X Y : C) := D₇ X Y × B₇
local notation "A₇" => SelectedV7117Model

def selectedV7117Base (u : X ⟶ Y) : A₇ X Y := (selectedV7109Section u,s₇)

def selectedV7117Turn (u : X ⟶ Y) (a : P₇) :
    selectedV7117Base u ⟶ selectedV7117Base u := (𝟙 _,a)

theorem selectedV7117Perm (a b : P₇) : a * b = b * a := by
  have classify (p : P₇) : p = 1 ∨ p = Equiv.swap false true := by
    have h := p.injective.ne (by decide : false ≠ true)
    cases e : p false <;> cases d : p true
    · exact False.elim (h (e.trans d.symm))
    · left
      ext x
      cases x <;> simp [e,d]
    · right
      ext x
      cases x <;> simp [e,d]
    · exact False.elim (h (e.trans d.symm))
  rcases classify a with rfl | rfl <;> rcases classify b with rfl | rfl <;> simp

/-- Horizontal operation on the product presentation, including both loop labels. -/
def selectedV7117Horizontal (X Y Z : C) :
    (A₇ X Y × A₇ Y Z) ⥤ A₇ X Z where
  obj p := selectedV7117Base (selectedV7109Value p.1.1 ≫ selectedV7109Value p.2.1)
  map {p q} h := (selectedV7109Lift (by
    simp only [selectedV7117Base,selectedV7109ValueSection]
    rw [selectedV7109Equal h.1.1,selectedV7109Equal h.2.1]),
    (show P₇ from h.1.2) * (show P₇ from h.2.2))
  map_id _ := _root_.Prod.ext (selectedV7109Unique _ _) (one_mul (1 : P₇))
  map_comp {p q r} h k := by
    refine _root_.Prod.ext (selectedV7109Unique _ _) ?_
    let a : P₇ := h.1.2
    let b : P₇ := h.2.2
    let c : P₇ := k.1.2
    let d : P₇ := k.2.2
    change c * a * (d * b) = c * d * (a * b)
    rw [mul_assoc,mul_assoc,← mul_assoc a,selectedV7117Perm a d,mul_assoc]

def selectedV7117Simplicial (X Y Z : C) :
    N₇ (A₇ X Y × A₇ Y Z) ⟶ L₇ X Z :=
  M₇ (selectedV7117Horizontal X Y Z)

theorem selectedV7117Compose (u : X ⟶ Y) (v : Y ⟶ Z) :
    (selectedV7117Horizontal X Y Z).obj (selectedV7117Base u,selectedV7117Base v) =
      selectedV7117Base (u ≫ v) := by
  change selectedV7117Base (selectedV7109Value (selectedV7109Section u) ≫
    selectedV7109Value (selectedV7109Section v)) = _
  rw [selectedV7109ValueSection,selectedV7109ValueSection]

def selectedV7117Mark (u : X ⟶ Y) :=
  (selectedV7112Ho (A₇ X Y)).inverse.obj (selectedV7117Base u)

def selectedV7117Loop (u : X ⟶ Y) (a : P₇) :
    selectedV7117Mark u ⟶ selectedV7117Mark u :=
  (selectedV7112Ho (A₇ X Y)).inverse.map (selectedV7117Turn u a)

theorem selectedV7117Detect (u : X ⟶ Y) (a : P₇) :
    selectedV7117Loop u a = 𝟙 (selectedV7117Mark u) ↔ a = 1 := by
  let e := (selectedV7112Ho (A₇ X Y)).inverse
  constructor
  · intro h
    have k : selectedV7117Turn u a = 𝟙 (selectedV7117Base u) :=
      e.map_injective (h.trans (e.map_id _).symm)
    exact congrArg (fun t : selectedV7117Base u ⟶ selectedV7117Base u => t.2) k
  · rintro rfl
    exact e.map_id _

theorem selectedV7117Reversible (u : X ⟶ Y) (a : P₇) :
    IsIso (selectedV7117Loop u a) := by
  have h : selectedV7117Turn u a ≫ selectedV7117Turn u a⁻¹ = 𝟙 (selectedV7117Base u) := by
    refine _root_.Prod.ext (selectedV7109Unique _ _) ?_
    change a⁻¹ * a = (1 : P₇)
    exact inv_mul_cancel a
  have k : selectedV7117Turn u a⁻¹ ≫ selectedV7117Turn u a = 𝟙 (selectedV7117Base u) := by
    refine _root_.Prod.ext (selectedV7109Unique _ _) ?_
    change a * a⁻¹ = (1 : P₇)
    exact mul_inv_cancel a
  let e := (selectedV7112Ho (A₇ X Y)).inverse
  refine ⟨⟨selectedV7117Loop u a⁻¹,?_,?_⟩⟩
  · exact (e.map_comp (selectedV7117Turn u a) (selectedV7117Turn u a⁻¹)).symm.trans
      ((congrArg (fun t : selectedV7117Base u ⟶ selectedV7117Base u => e.map t) h).trans (e.map_id _))
  · exact (e.map_comp (selectedV7117Turn u a⁻¹) (selectedV7117Turn u a)).symm.trans
      ((congrArg (fun t : selectedV7117Base u ⟶ selectedV7117Base u => e.map t) k).trans (e.map_id _))

theorem selectedV7117Difference (u v : X ⟶ Y) (F : C ⥤ B₇) :
    selectedV7117Loop u ((show P₇ from F.map u)⁻¹ * (show P₇ from F.map v)) ≠
      𝟙 (selectedV7117Mark u) ↔ F.map u ≠ F.map v := by
  exact not_congr ((selectedV7117Detect u _).trans inv_mul_eq_one)

theorem selectedV7117CollapseBarrier (u : X ⟶ Y) :
    SSet.mapπ₀ (M₇ (selectedV7112Collapse X Y)) = id ∧
    ¬ ∃ f : L₇ X Y ⟶ L₇ X Y, M₇ (selectedV7112Collapse X Y) ≫ f = 𝟙 _ := by
  refine ⟨selectedV7112Invisible X Y,?_⟩
  rintro ⟨f,h⟩
  let g := selectedV7112Realise (C := A₇ X Y) (D := A₇ X Y) f
  have k : selectedV7112Collapse X Y ⋙ g = 𝟭 (A₇ X Y) := by
    apply selectedV7112NerveInj
    change M₇ (selectedV7112Collapse X Y) ≫ M₇ (selectedV7112Realise f) = 𝟙 (L₇ X Y)
    rw [selectedV7112Nerve]
    exact h
  apply selectedV7112Loss u
  exact ⟨fun {a b} {i j} e => by
    have t : (selectedV7112Collapse X Y ⋙ g).map i =
        (selectedV7112Collapse X Y ⋙ g).map j :=
      congrArg (fun x => g.map x) e
    rw [k] at t
    exact t⟩

theorem selectedV7117RezkBarrier (u : X ⟶ Y) :
    ¬ ∃ g : R₇ (hoFunctor.obj (L₇ X Y)) ⟶ R₇ (A₇ X Y),
      T₇ (hoFunctor.map (M₇ (selectedV7112Collapse X Y))).toFunctor ≫ g =
        selectedV7117Test (L₇ X Y) (A₇ X Y) (𝟙 _) :=
  (selectedV7117Barrier (A := A₇ X Y) (M₇ (selectedV7112Collapse X Y))
    (𝟙 (L₇ X Y))).mp (selectedV7117CollapseBarrier u).2

def selectedV7117Point (u : X ⟶ Y) :
    R₇ (Discrete Unit) ⟶ R₇ (A₇ X Y) :=
  T₇ ((CategoryTheory.Functor.const (Discrete Unit)).obj (selectedV7117Base u))

theorem selectedV7117PointInj :
    Function.Injective (fun u : X ⟶ Y => selectedV7117Point u) := by
  intro u v h
  have e := selectedV7112Faithful
    ((CategoryTheory.Functor.const (Discrete Unit)).obj (selectedV7117Base u))
    ((CategoryTheory.Functor.const (Discrete Unit)).obj (selectedV7117Base v)) h
  have k : selectedV7117Base u = selectedV7117Base v :=
    CategoryTheory.Functor.congr_obj e (Discrete.mk ())
  have t := congrArg (fun z : A₇ X Y => selectedV7109Value z.1) k
  simpa only [selectedV7117Base,selectedV7109ValueSection] using t

variable {B : Type} [Groupoid.{0} B] (F : C ⥤ B)

def selectedV7117Components (X Y : C) :
    SelectedV7116Hom F X Y ≃ SSet.π₀ (L₇ X Y) :=
  (selectedV7116Equiv F X Y).symm.trans (selectedV7112Components X Y)

theorem selectedV7117Recover (u : X ⟶ Y) :
    (selectedV7117Components F X Y).symm (selectedV7112Components X Y u) =
      selectedV7116Encode F u :=
  congrArg (selectedV7116Equiv F X Y) ((selectedV7112Components X Y).symm_apply_apply u)

end Mapping

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project
open scoped Classical

theorem selectedV7117Fixed {r s : Rte} (f g : Tri r s) {B : Type} [Groupoid.{0} B]
    (F : (S f g) ⥤ B) {X Y Z : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (T : S f g) :
    SelectedV7116Fill F
      ((selectedV7117Components F X Y).symm (selectedV7112Components X Y u))
      ((selectedV7117Components F X Z).symm (selectedV7112Components X Z v)) T ↔
        ∃ w : X ⟶ T, selectedV763Upper f g u v w := by
  rw [selectedV7117Recover,selectedV7117Recover]
  exact selectedV7116Fixed f g F u v T

theorem selectedV7117Conflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (F : S f f ⥤ B₇),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      ¬ SelectedV7116Invertible F (selectedV7116Encode F u) ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      selectedV7112Components X X u ≠ selectedV7112Components X X v ∧
      IsIso (selectedV7117Loop u ((show P₇ from F.map u)⁻¹ * (show P₇ from F.map v))) ∧
      selectedV7117Loop u ((show P₇ from F.map u)⁻¹ * (show P₇ from F.map v)) ≠
        𝟙 (selectedV7117Mark u) ∧
      ∀ (z : hoFunctor.obj (selectedV7109Mapping X X)) (t : z ⟶ z), t = 𝟙 z := by
  obtain ⟨X,u,v,hu,hv,bad,h⟩ := selectedV7114Universal f
  let a : P₇ := Equiv.swap false true
  let F := selectedV7114System (1 : P₇) a f f
  obtain ⟨p₀,q₀⟩ := h P₇ 1 a
  have ne : F.map u ≠ F.map v := by
    intro e
    have k : (1 : P₇) = a := p₀.symm.trans (e.trans q₀)
    have l := congrArg (fun t : P₇ => t false) k
    simp [a] at l
  refine ⟨X,u,v,F,hu,hv,(selectedV7116Genuine f f F u hu).2,bad,?_,
    selectedV7117Reversible u _,(selectedV7117Difference u v F).mpr ne,
    selectedV7112Thin X X⟩
  exact fun e => ne (congrArg (fun t : X ⟶ X => F.map t)
    ((selectedV7112Components X X).injective e))

end Native

#print axioms selectedV7117Test
#print axioms selectedV7117Restrict
#print axioms selectedV7117Fillers
#print axioms selectedV7117Barrier
#print axioms SelectedV7117Model
#print axioms selectedV7117Base
#print axioms selectedV7117Turn
#print axioms selectedV7117Perm
#print axioms selectedV7117Horizontal
#print axioms selectedV7117Simplicial
#print axioms selectedV7117Compose
#print axioms selectedV7117Mark
#print axioms selectedV7117Loop
#print axioms selectedV7117Detect
#print axioms selectedV7117Reversible
#print axioms selectedV7117Difference
#print axioms selectedV7117CollapseBarrier
#print axioms selectedV7117RezkBarrier
#print axioms selectedV7117Point
#print axioms selectedV7117PointInj
#print axioms selectedV7117Components
#print axioms selectedV7117Recover
#print axioms selectedV7117Fixed
#print axioms selectedV7117Conflict
end
end KUOS.Architecture.QiC60SharedEdgeV7117
