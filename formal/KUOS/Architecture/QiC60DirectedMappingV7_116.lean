import KUOS.Architecture.QiC60FreeGroupV7_115
import Mathlib.CategoryTheory.Yoneda

/-! Directed mapping sets over reversible observations. No quotient or
identification of endpoints. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7116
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

section Directed
variable {C B : Type} [Category.{0} C] [Groupoid.{0} B] (F : C ⥤ B)
variable {X Y Z T : C}

/-- Reversible label and a coherent action on all incoming tests. -/
def SelectedV7116Hom (X Y : C) :=
  { p : (F.obj X ⟶ F.obj Y) × (yoneda.obj X ⟶ yoneda.obj Y) //
    F.map (yoneda.preimage p.2) = p.1 }

local notation "H₆" => SelectedV7116Hom F

def selectedV7116Encode (u : X ⟶ Y) : H₆ X Y :=
  ⟨(F.map u,yoneda.map u),congrArg (fun t : X ⟶ Y => F.map t) (yoneda.preimage_map u)⟩

def selectedV7116Read (p : H₆ X Y) : X ⟶ Y := yoneda.preimage p.val.2

local notation "E₆" => selectedV7116Encode F
local notation "R₆" => selectedV7116Read F

theorem selectedV7116ReadEncode (u : X ⟶ Y) : R₆ (E₆ u) = u :=
  yoneda.preimage_map u

theorem selectedV7116EncodeRead (p : H₆ X Y) : E₆ (R₆ p) = p :=
  Subtype.ext (Prod.ext p.property (yoneda.map_preimage p.val.2))

def selectedV7116Equiv (X Y : C) : (X ⟶ Y) ≃ H₆ X Y where
  toFun := E₆
  invFun := R₆
  left_inv := selectedV7116ReadEncode F
  right_inv := selectedV7116EncodeRead F

theorem selectedV7116Injective {u v : X ⟶ Y} (h : E₆ u = E₆ v) : u = v :=
  (selectedV7116Equiv F X Y).injective h

theorem selectedV7116Test (p : H₆ X Y) (i : T ⟶ X) :
    F.map (p.val.2.app (Opposite.op T) i) = F.map i ≫ p.val.1 := by
  obtain ⟨u,rfl⟩ := (selectedV7116Equiv F X Y).surjective p
  exact F.map_comp i u

/-- Forgetting the action is lossless exactly at locally injective labels. -/
theorem selectedV7116Forget (X Y : C) :
    Function.Injective (fun p : H₆ X Y => p.val.1) ↔
    Function.Injective (fun u : X ⟶ Y => F.map u) := by
  constructor
  · intro h u v e
    exact selectedV7116Injective F (show E₆ u = E₆ v from h e)
  · intro h p q e
    have k : R₆ p = R₆ q := h (p.property.trans (e.trans q.property.symm))
    exact (selectedV7116EncodeRead F p).symm.trans
      ((congrArg (fun u : X ⟶ Y => E₆ u) k).trans (selectedV7116EncodeRead F q))

def selectedV7116Comp (p : H₆ X Y) (q : H₆ Y Z) : H₆ X Z :=
  E₆ (R₆ p ≫ R₆ q)

local notation "K₆" => selectedV7116Comp F

theorem selectedV7116MapComp (u : X ⟶ Y) (v : Y ⟶ Z) :
    K₆ (E₆ u) (E₆ v) = E₆ (u ≫ v) := by
  unfold selectedV7116Comp
  rw [selectedV7116ReadEncode,selectedV7116ReadEncode]

theorem selectedV7116Components (p : H₆ X Y) (q : H₆ Y Z) :
    (K₆ p q).val.1 = p.val.1 ≫ q.val.1 ∧
    (K₆ p q).val.2 = p.val.2 ≫ q.val.2 := by
  change F.map (R₆ p ≫ R₆ q) = _ ∧ yoneda.map (R₆ p ≫ R₆ q) = _
  rw [F.map_comp,yoneda.map_comp]
  unfold selectedV7116Read
  rw [p.property,q.property,yoneda.map_preimage,yoneda.map_preimage]
  exact ⟨rfl,rfl⟩

theorem selectedV7116Units (p : H₆ X Y) :
    K₆ (E₆ (𝟙 X)) p = p ∧ K₆ p (E₆ (𝟙 Y)) = p := by
  unfold selectedV7116Comp
  rw [selectedV7116ReadEncode,selectedV7116ReadEncode,Category.id_comp,Category.comp_id]
  exact ⟨selectedV7116EncodeRead F p,selectedV7116EncodeRead F p⟩

theorem selectedV7116Assoc (p : H₆ X Y) (q : H₆ Y Z) (r : H₆ Z T) :
    K₆ (K₆ p q) r = K₆ p (K₆ q r) := by
  unfold selectedV7116Comp
  rw [selectedV7116ReadEncode,selectedV7116ReadEncode,Category.assoc]

def SelectedV7116Invertible (p : H₆ X Y) : Prop :=
  ∃ q : H₆ Y X, K₆ p q = E₆ (𝟙 X) ∧ K₆ q p = E₆ (𝟙 Y)

theorem selectedV7116Iso (u : X ⟶ Y) :
    SelectedV7116Invertible F (E₆ u) ↔ IsIso u := by
  constructor
  · rintro ⟨q,h,k⟩
    unfold selectedV7116Comp at h k
    rw [selectedV7116ReadEncode] at h k
    exact ⟨⟨R₆ q,selectedV7116Injective F h,selectedV7116Injective F k⟩⟩
  · intro h
    letI : IsIso u := h
    refine ⟨E₆ (inv u),?_,?_⟩
    · rw [selectedV7116MapComp,IsIso.hom_inv_id]
    · rw [selectedV7116MapComp,IsIso.inv_hom_id]

def SelectedV7116Div (p : H₆ X Y) (w : H₆ X T) : Prop :=
  ∃ i : H₆ Y T, K₆ p i = w

theorem selectedV7116DivIff (u : X ⟶ Y) (w : X ⟶ T) :
    SelectedV7116Div F (E₆ u) (E₆ w) ↔ ∃ i : Y ⟶ T, u ≫ i = w := by
  constructor
  · rintro ⟨i,h⟩
    unfold selectedV7116Comp at h
    rw [selectedV7116ReadEncode] at h
    exact ⟨R₆ i,selectedV7116Injective F h⟩
  · rintro ⟨i,rfl⟩
    exact ⟨E₆ i,selectedV7116MapComp F u i⟩

def SelectedV7116Fill (p : H₆ X Y) (q : H₆ X Z) (T : C) : Prop :=
  ∃ w : H₆ X T, SelectedV7116Div F p w ∧ SelectedV7116Div F q w

end Directed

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

theorem selectedV7116Weight {r s : Rte} (f g : Tri r s) {B : Type} [Groupoid.{0} B]
    (F : (S f g) ⥤ B) {X Y : S f g} (u : X ⟶ Y) :
    SelectedV7116Invertible F (selectedV7116Encode F u) ↔ selectedV677Weight f g u = 0 :=
  (selectedV7116Iso F u).trans (selectedV679IsIso_iff_weight_zero f g u)

theorem selectedV7116Fixed {r s : Rte} (f g : Tri r s) {B : Type} [Groupoid.{0} B]
    (F : (S f g) ⥤ B) {X Y Z : S f g} (u : X ⟶ Y) (v : X ⟶ Z) (T : S f g) :
    SelectedV7116Fill F (selectedV7116Encode F u) (selectedV7116Encode F v) T ↔
      ∃ w : X ⟶ T, selectedV763Upper f g u v w := by
  constructor
  · rintro ⟨w,h,k⟩
    rw [← selectedV7116EncodeRead F w] at h k
    exact ⟨selectedV7116Read F w,(selectedV7116DivIff F _ _).mp h,
      (selectedV7116DivIff F _ _).mp k⟩
  · rintro ⟨w,h,k⟩
    exact ⟨selectedV7116Encode F w,(selectedV7116DivIff F _ _).mpr h,(selectedV7116DivIff F _ _).mpr k⟩

theorem selectedV7116Obstruction {r s : Rte} (f g : Tri r s) {B : Type} [Groupoid.{0} B]
    (F : (S f g) ⥤ B) {X Y Z : S f g} (u : X ⟶ Y) (v : X ⟶ Z) :
    (¬ ∃ T, SelectedV7116Fill F (selectedV7116Encode F u) (selectedV7116Encode F v) T) ↔
      ¬ ∃ (T : S f g) (w : X ⟶ T), selectedV763Upper f g u v w :=
  not_congr (exists_congr (fun T => selectedV7116Fixed f g F u v T))

theorem selectedV7116Genuine {r s : Rte} (f g : Tri r s) {B : Type} [Groupoid.{0} B]
    (F : (S f g) ⥤ B) {X Y : S f g} (u : X ⟶ Y) (hu : selectedV763Genuine f g u) :
    IsIso (F.map u) ∧ ¬ SelectedV7116Invertible F (selectedV7116Encode F u) :=
  ⟨inferInstance,fun h => Nat.one_ne_zero (((selectedV763One f g u).mp hu).symm.trans
    ((selectedV7116Weight f g F u).mp h))⟩

end Native

section Witness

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

local notation "G₅" => FreeGroup Bool

theorem selectedV7116Conflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (F : S f f ⥤ SingleObj G₅),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      Function.Injective (fun w => F.map (selectedV7114History u v w)) ∧
      (∃ w : F.obj X ⟶ F.obj X, (∃ i, F.map u ≫ i = w) ∧ (∃ j, F.map v ≫ j = w)) ∧
      ¬ ∃ T, SelectedV7116Fill F (selectedV7116Encode F u) (selectedV7116Encode F v) T := by
  obtain ⟨X,u,v,F,hu,hv,_,_,_,bad,_,inj,_⟩ := selectedV7115Conflict f
  exact ⟨X,u,v,F,hu,hv,inj,selectedV7114Fill u v F,
    (selectedV7116Obstruction f f F u v).mpr bad⟩
end Witness

#print axioms SelectedV7116Hom
#print axioms selectedV7116Encode
#print axioms selectedV7116Read
#print axioms selectedV7116ReadEncode
#print axioms selectedV7116EncodeRead
#print axioms selectedV7116Equiv
#print axioms selectedV7116Injective
#print axioms selectedV7116Test
#print axioms selectedV7116Forget
#print axioms selectedV7116Comp
#print axioms selectedV7116MapComp
#print axioms selectedV7116Components
#print axioms selectedV7116Units
#print axioms selectedV7116Assoc
#print axioms SelectedV7116Invertible
#print axioms selectedV7116Iso
#print axioms SelectedV7116Div
#print axioms selectedV7116DivIff
#print axioms SelectedV7116Fill
#print axioms selectedV7116Weight
#print axioms selectedV7116Fixed
#print axioms selectedV7116Obstruction
#print axioms selectedV7116Genuine
#print axioms selectedV7116Conflict
end
end KUOS.Architecture.QiC60SharedEdgeV7116
