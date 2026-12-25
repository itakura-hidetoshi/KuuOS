import KUOS.Architecture.QiC60SimplicialEvidenceV7_117
import Mathlib.CategoryTheory.Groupoid.FreeGroupoidOfCategory
import Mathlib.Topology.Homotopy.HomotopyGroup

/-! Coherent horizontal units, universal conflict loops and relative recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.QiC60SharedEdgeV7117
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

section Horizontal
variable {C : Type} [Category.{0} C] {W X Y Z T : C}
local notation "A₈" => SelectedV7117Model
local notation "V₈" => selectedV7109Value
local notation "b₈" => selectedV7117Base

def selectedV7118Mul (p : A₈ X Y) (q : A₈ Y Z) : A₈ X Z :=
  (selectedV7117Horizontal X Y Z).obj (p,q)

local infixr:70 " ⊙₈ " => selectedV7118Mul

def selectedV7118Whisker {p p' : A₈ X Y} {q q' : A₈ Y Z}
    (i : p ⟶ p') (j : q ⟶ q') : p ⊙₈ q ⟶ p' ⊙₈ q' :=
  (selectedV7117Horizontal X Y Z).map (X := (p,q)) (Y := (p',q')) (i,j)

local infixr:70 " ⋆₈ " => selectedV7118Whisker

def selectedV7118Label {p q : A₈ X Y} (i : p ⟶ q) : P₇ := i.2
local notation "l₈" => selectedV7118Label

theorem selectedV7118Ext {p q : A₈ X Y} (i j : p ⟶ q) (e : l₈ i = l₈ j) : i = j :=
  _root_.Prod.ext (selectedV7109Unique _ _) e

theorem selectedV7118Vertical {p q r : A₈ X Y} (i : p ⟶ q) (j : q ⟶ r) :
    l₈ (i ≫ j) = l₈ j * l₈ i := rfl

theorem selectedV7118Horizontal {p p' : A₈ X Y} {q q' : A₈ Y Z}
    (i : p ⟶ p') (j : q ⟶ q') : l₈ (i ⋆₈ j) = l₈ i * l₈ j := rfl

theorem selectedV7118Id (p : A₈ X Y) : l₈ (𝟙 p) = 1 := rfl

theorem selectedV7118Value (p : A₈ X Y) (q : A₈ Y Z) :
    V₈ (p ⊙₈ q).1 = V₈ p.1 ≫ V₈ q.1 := selectedV7109ValueSection _

def selectedV7118Change (p q : A₈ X Y) (e : V₈ p.1 = V₈ q.1) : p ≅ q where
  hom := (selectedV7109Lift e,(1 : P₇))
  inv := (selectedV7109Lift e.symm,(1 : P₇))
  hom_inv_id := selectedV7118Ext _ _ (one_mul (1 : P₇))
  inv_hom_id := selectedV7118Ext _ _ (one_mul (1 : P₇))

def selectedV7118Left (p : A₈ X Y) : b₈ (𝟙 X) ⊙₈ p ≅ p :=
  selectedV7118Change _ _ (by
    rw [selectedV7118Value]
    change V₈ (selectedV7109Section (𝟙 X)) ≫ V₈ p.1 = _
    rw [selectedV7109ValueSection,Category.id_comp])

def selectedV7118Right (p : A₈ X Y) : p ⊙₈ b₈ (𝟙 Y) ≅ p :=
  selectedV7118Change _ _ (by
    rw [selectedV7118Value]
    change V₈ p.1 ≫ V₈ (selectedV7109Section (𝟙 Y)) = _
    rw [selectedV7109ValueSection,Category.comp_id])

def selectedV7118Assoc (p : A₈ W X) (q : A₈ X Y) (r : A₈ Y Z) :
    (p ⊙₈ q) ⊙₈ r ≅ p ⊙₈ q ⊙₈ r :=
  selectedV7118Change _ _ (by simp only [selectedV7118Value,Category.assoc])

local notation "a₈" => selectedV7118Assoc
local notation "u₈" => selectedV7118Left
local notation "v₈" => selectedV7118Right

theorem selectedV7118LeftLabel (p : A₈ X Y) : l₈ (u₈ p).hom = 1 := rfl
theorem selectedV7118RightLabel (p : A₈ X Y) : l₈ (v₈ p).hom = 1 := rfl
theorem selectedV7118AssocLabel (p : A₈ W X) (q : A₈ X Y) (r : A₈ Y Z) :
    l₈ (a₈ p q r).hom = 1 := rfl

theorem selectedV7118Units {p q : A₈ X Y} (i : p ⟶ q) :
    (𝟙 (b₈ (𝟙 X)) ⋆₈ i) ≫ (u₈ q).hom = (u₈ p).hom ≫ i ∧
    (i ⋆₈ 𝟙 (b₈ (𝟙 Y))) ≫ (v₈ q).hom = (v₈ p).hom ≫ i := by
  constructor
  · apply selectedV7118Ext
    simp only [selectedV7118Vertical,selectedV7118Horizontal,selectedV7118Id,
      selectedV7118LeftLabel,one_mul,mul_one]
  · apply selectedV7118Ext
    simp only [selectedV7118Vertical,selectedV7118Horizontal,selectedV7118Id,
      selectedV7118RightLabel,one_mul,mul_one]

theorem selectedV7118Natural {p p' : A₈ W X} {q q' : A₈ X Y} {r r' : A₈ Y Z}
    (i : p ⟶ p') (j : q ⟶ q') (k : r ⟶ r') :
    ((i ⋆₈ j) ⋆₈ k) ≫ (a₈ p' q' r').hom = (a₈ p q r).hom ≫ (i ⋆₈ j ⋆₈ k) := by
  apply selectedV7118Ext
  simp only [selectedV7118Vertical,selectedV7118Horizontal,selectedV7118AssocLabel,
    one_mul,mul_one,mul_assoc]

theorem selectedV7118Triangle (p : A₈ X Y) (q : A₈ Y Z) :
    (a₈ p (b₈ (𝟙 Y)) q).hom ≫ (𝟙 p ⋆₈ (u₈ q).hom) = (v₈ p).hom ⋆₈ 𝟙 q := by
  apply selectedV7118Ext
  simp only [selectedV7118Vertical,selectedV7118Horizontal,selectedV7118Id,
    selectedV7118AssocLabel,selectedV7118LeftLabel,selectedV7118RightLabel,one_mul]

theorem selectedV7118Pentagon (p : A₈ W X) (q : A₈ X Y) (r : A₈ Y Z) (s : A₈ Z T) :
    (a₈ (p ⊙₈ q) r s).hom ≫ (a₈ p q (r ⊙₈ s)).hom =
    ((a₈ p q r).hom ⋆₈ 𝟙 s) ≫ (a₈ p (q ⊙₈ r) s).hom ≫ (𝟙 p ⋆₈ (a₈ q r s).hom) := by
  apply selectedV7118Ext
  simp only [selectedV7118Vertical,selectedV7118Horizontal,selectedV7118Id,
    selectedV7118AssocLabel,one_mul]

theorem selectedV7118Normalized (f : X ⟶ Y) :
    b₈ (𝟙 X) ⊙₈ b₈ f = b₈ f ∧ b₈ f ⊙₈ b₈ (𝟙 Y) = b₈ f :=
  ⟨(selectedV7117Compose (𝟙 X) f).trans (congrArg b₈ (Category.id_comp f)),
   (selectedV7117Compose f (𝟙 Y)).trans (congrArg b₈ (Category.comp_id f))⟩

end Horizontal

section Universal
variable {C : Type} [Category.{0} C] {X Y : C}
local notation "J₈" => CategoryTheory.FreeGroupoid.homMk
local notation "O₈" => CategoryTheory.FreeGroupoid.mk
local notation "D₈" => CategoryTheory.FreeGroupoid.lift

/-- Only the existing universal groupoid receives inverses. -/
def selectedV7118Cycle (u v : X ⟶ Y) : O₈ X ⟶ O₈ X := J₈ u ≫ inv (J₈ v)

local notation "c₈" => selectedV7118Cycle

theorem selectedV7118Detect (u v : X ⟶ Y) :
    c₈ u v ≠ 𝟙 (O₈ X) ↔
      ∃ (G : Grpd.{0,0}) (F : C ⥤ G), F.map u ≠ F.map v := by
  constructor
  · intro h
    refine ⟨Grpd.of (CategoryTheory.FreeGroupoid C),CategoryTheory.FreeGroupoid.of C,?_⟩
    intro e
    change J₈ u = J₈ v at e
    exact h (by unfold selectedV7118Cycle; rw [e,IsIso.hom_inv_id])
  · rintro ⟨G,F,h⟩ e
    have t : J₈ u = J₈ v := by
      have k := congrArg (fun z : O₈ X ⟶ O₈ X => z ≫ J₈ v) e
      simpa only [selectedV7118Cycle,Category.assoc,IsIso.inv_hom_id,
        Category.comp_id,Category.id_comp] using k
    exact h ((CategoryTheory.FreeGroupoid.lift_map_homMk F u).symm.trans
      ((congrArg (fun z : O₈ X ⟶ O₈ Y => (D₈ F).map z) t).trans
        (CategoryTheory.FreeGroupoid.lift_map_homMk F v)))

def SelectedV7118Realizes (u v : X ⟶ X) : Prop :=
  ∀ (G : Type) [Group G] (a : G), ∃ F : C ⥤ SingleObj G, (D₈ F).map (c₈ u v) = a

theorem selectedV7118Read {G : Type} [Group G] (u v : X ⟶ X)
    (F : C ⥤ SingleObj G) (a : G) (h : F.map u = a) (k : F.map v = (1 : G)) :
    (D₈ F).map (c₈ u v) = a := by
  have t : c₈ u v ≫ J₈ v = J₈ u := by
    rw [selectedV7118Cycle,Category.assoc,IsIso.inv_hom_id,Category.comp_id]
  let H := D₈ F
  have e : H.map (J₈ v) = 𝟙 (H.obj (O₈ X)) :=
    (CategoryTheory.FreeGroupoid.lift_map_homMk F v).trans k
  exact (Category.comp_id (H.map (c₈ u v))).symm.trans
    ((congrArg (fun z : H.obj (O₈ X) ⟶ H.obj (O₈ X) => H.map (c₈ u v) ≫ z) e.symm).trans
      ((H.map_comp (c₈ u v) (J₈ v)).symm.trans
        ((congrArg (fun z : O₈ X ⟶ O₈ X => H.map z) t).trans
          ((CategoryTheory.FreeGroupoid.lift_map_homMk F u).trans h))))

theorem selectedV7118Nonzero (u v : X ⟶ X) (h : SelectedV7118Realizes u v) :
    c₈ u v ≠ 𝟙 (O₈ X) := by
  obtain ⟨F,e⟩ := h (Multiplicative ℤ) (Multiplicative.ofAdd 1)
  intro t
  rw [t,(D₈ F).map_id] at e
  exact (by decide : (0 : ℤ) ≠ 1) e

theorem selectedV7118Higher (u v : X ⟶ X) (h : SelectedV7118Realizes u v)
    (n : Nat) (A : Type) [TopologicalSpace A] (a : A) :
    Nontrivial (HomotopyGroup (Fin (n+2)) A a) ↔
      ∃ F : C ⥤ SingleObj (HomotopyGroup (Fin (n+2)) A a),
        (D₈ F).map (c₈ u v) ≠ (1 : HomotopyGroup (Fin (n+2)) A a) := by
  let P := HomotopyGroup (Fin (n+2)) A a
  constructor
  · intro t
    letI : Nontrivial P := t
    obtain ⟨b,hb⟩ := exists_ne (1 : P)
    obtain ⟨F,e⟩ := h P b
    exact ⟨F,fun k => hb (e.symm.trans k)⟩
  · rintro ⟨F,e⟩
    exact ⟨⟨(D₈ F).map (c₈ u v),1,e⟩⟩

theorem selectedV7118Abelian (n : Nat) (A : Type) [TopologicalSpace A] (a : A)
    (F : C ⥤ SingleObj (HomotopyGroup (Fin (n+2)) A a)) (u v : X ⟶ X) :
    F.map (u ≫ v) = F.map (v ≫ u) := by
  rw [F.map_comp,F.map_comp]
  exact mul_comm (show HomotopyGroup (Fin (n+2)) A a from F.map v)
    (show HomotopyGroup (Fin (n+2)) A a from F.map u)

end Universal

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

theorem selectedV7118Conflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      SelectedV7118Realizes u v ∧
      selectedV7118Cycle u v ≠ 𝟙 (CategoryTheory.FreeGroupoid.mk X) ∧
      u ≫ v ≠ v ≫ u ∧ selectedV7117Point u ≠ selectedV7117Point v := by
  obtain ⟨X,u,v,hu,hv,bad,h⟩ := selectedV7114Universal f
  have all : SelectedV7118Realizes u v := by
    intro G _ z
    obtain ⟨i,j⟩ := h G z 1
    exact ⟨selectedV7114System z (1 : G) f f,
      selectedV7118Read u v _ z i j⟩
  have ne : u ≫ v ≠ v ≫ u := by
    let L := selectedV7114Letter
    let H := selectedV7114System (L false) (L true) f f
    obtain ⟨i,j⟩ := h _ (L false) (L true)
    intro e
    apply selectedV7114Noncommuting u v H i j
    rw [← H.map_comp,← H.map_comp,e]
  refine ⟨X,u,v,hu,hv,bad,all,selectedV7118Nonzero u v all,ne,?_⟩
  intro k
  have t : u = v := selectedV7117PointInj k
  exact ne (by rw [t])

end Native

section Relative
variable {K L W : (SimplexCategoryᵒᵖ ⥤ SSet.{0})}

/-- A strict condition on comparison maps, tested only by classification diagrams. -/
def SelectedV7118Local (i : K ⟶ L) (W : (SimplexCategoryᵒᵖ ⥤ SSet.{0})) : Prop :=
  Function.Bijective (fun g : L ⟶ W => i ≫ g)

def SelectedV7118Tests (i : K ⟶ L) : Prop :=
  ∀ (A : Type) [Category.{0} A], SelectedV7118Local i (R₇ A)

theorem selectedV7118Unit (C : Type) [Category.{0} C] :
    SelectedV7118Tests (selectedV7113Unit C) := by
  intro A _
  exact selectedV7113Local

theorem selectedV7118Comparison (i : K ⟶ L) (j : K ⟶ W)
    (il : SelectedV7118Local i L) (iw : SelectedV7118Local i W)
    (jl : SelectedV7118Local j L) (jw : SelectedV7118Local j W) :
    ∃! e : L ≅ W, i ≫ e.hom = j := by
  obtain ⟨f,hf⟩ := iw.2 j
  obtain ⟨g,hg⟩ := jl.2 i
  change i ≫ f = j at hf
  change j ≫ g = i at hg
  have p : f ≫ g = 𝟙 L := by
    apply il.1
    change i ≫ f ≫ g = i ≫ 𝟙 L
    rw [← Category.assoc,hf,hg,Category.comp_id]
  have q : g ≫ f = 𝟙 W := by
    apply jw.1
    change j ≫ g ≫ f = j ≫ 𝟙 W
    rw [← Category.assoc,hg,hf,Category.comp_id]
  exact ⟨⟨f,g,p,q⟩,hf,fun e he => Iso.ext (iw.1 (he.trans hf.symm))⟩

variable {A : Type} [Category.{0} A]

theorem selectedV7118Retract (i : R₇ A ⟶ L) (h : SelectedV7118Tests i) :
    ∃ r : L ⟶ R₇ A, i ≫ r = 𝟙 _ := (h A).2 (𝟙 _)

theorem selectedV7118Restore (i : R₇ A ⟶ L) (h : SelectedV7118Tests i)
    (p q : W ⟶ R₇ A) : p ≫ i = q ≫ i ↔ p = q := by
  obtain ⟨r,k⟩ := selectedV7118Retract i h
  constructor
  · intro e
    have t := congrArg (fun z : W ⟶ L => z ≫ r) e
    simpa only [Category.assoc,k,Category.comp_id] using t
  · rintro rfl
    rfl

theorem selectedV7118Fill (i : R₇ A ⟶ L) (h : SelectedV7118Tests i)
    (a : K ⟶ W) (b : K ⟶ R₇ A) :
    (∃ f : W ⟶ L, a ≫ f = b ≫ i) ↔ ∃ g : W ⟶ R₇ A, a ≫ g = b := by
  obtain ⟨r,k⟩ := selectedV7118Retract i h
  constructor
  · rintro ⟨f,e⟩
    exact ⟨f ≫ r,by rw [← Category.assoc,e,Category.assoc,k,Category.comp_id]⟩
  · rintro ⟨g,rfl⟩
    exact ⟨g ≫ i,(Category.assoc _ _ _).symm⟩

theorem selectedV7118Evidence {X Y : A}
    (i : R₇ (SelectedV7117Model X Y) ⟶ L) (h : SelectedV7118Tests i) :
    Function.Injective (fun u : X ⟶ Y => selectedV7117Point u ≫ i) := by
  intro u v e
  exact selectedV7117PointInj ((selectedV7118Restore i h _ _).mp e)

end Relative

#print axioms selectedV7118Mul
#print axioms selectedV7118Whisker
#print axioms selectedV7118Label
#print axioms selectedV7118Ext
#print axioms selectedV7118Vertical
#print axioms selectedV7118Horizontal
#print axioms selectedV7118Id
#print axioms selectedV7118Value
#print axioms selectedV7118Change
#print axioms selectedV7118Left
#print axioms selectedV7118Right
#print axioms selectedV7118Assoc
#print axioms selectedV7118LeftLabel
#print axioms selectedV7118RightLabel
#print axioms selectedV7118AssocLabel
#print axioms selectedV7118Units
#print axioms selectedV7118Natural
#print axioms selectedV7118Triangle
#print axioms selectedV7118Pentagon
#print axioms selectedV7118Normalized
#print axioms selectedV7118Cycle
#print axioms selectedV7118Detect
#print axioms SelectedV7118Realizes
#print axioms selectedV7118Read
#print axioms selectedV7118Nonzero
#print axioms selectedV7118Higher
#print axioms selectedV7118Abelian
#print axioms selectedV7118Conflict
#print axioms SelectedV7118Local
#print axioms SelectedV7118Tests
#print axioms selectedV7118Unit
#print axioms selectedV7118Comparison
#print axioms selectedV7118Retract
#print axioms selectedV7118Restore
#print axioms selectedV7118Fill
#print axioms selectedV7118Evidence
end
end KUOS.Architecture.QiC60SharedEdgeV7118
