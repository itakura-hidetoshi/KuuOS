import KUOS.Architecture.QiC60FreeFiveTransportV7_114
import Mathlib.GroupTheory.FreeGroup.Basic

/-! Positive histories and the directed part of free group transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7115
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

local notation "G₅" => FreeGroup Bool
local notation "g₅" => (FreeGroup.of : Bool → G₅)
local notation "L₄" => selectedV7114Letter

def selectedV7115Word : List Bool → G₅
  | [] => 1
  | b :: w => selectedV7115Word w * g₅ b

local notation "W₅" => selectedV7115Word

theorem selectedV7115Append (u v : List Bool) :
    W₅ (u ++ v) = W₅ v * W₅ u := by
  induction u with
  | nil => exact (mul_one _).symm
  | cons b u ih => rw [List.cons_append,selectedV7115Word,ih,selectedV7115Word,mul_assoc]

theorem selectedV7115Tape (w : List Bool) :
    FreeGroup.lift L₄ (W₅ w) = selectedV7114Run w := by
  induction w with
  | nil => exact map_one _
  | cons b w ih =>
    rw [selectedV7115Word,map_mul,ih,FreeGroup.lift_apply_of]
    rfl

theorem selectedV7115Injective : Function.Injective W₅ := by
  intro u v h
  apply selectedV7114Faithful
  rw [← selectedV7115Tape,← selectedV7115Tape,h]

def selectedV7115Embed (w : List Bool) : G₅ := W₅ w.reverse

theorem selectedV7115Monoid :
    Function.Injective selectedV7115Embed ∧ selectedV7115Embed [] = 1 ∧
    ∀ u v, selectedV7115Embed (u ++ v) = selectedV7115Embed u * selectedV7115Embed v := by
  refine ⟨?_,rfl,?_⟩
  · intro u v h
    simpa only [List.reverse_reverse] using congrArg List.reverse (selectedV7115Injective h)
  · intro u v
    unfold selectedV7115Embed
    rw [List.reverse_append,selectedV7115Append]

theorem selectedV7115Toggle (z : SelectedV7114Tape) :
    ((L₄ false)⁻¹ * L₄ true) z = (z.1,selectedV7114Toggle true z.1 z.2) := by
  change (z.1 + 1 - 1,selectedV7114Toggle false (z.1 + 1 - 1)
    (selectedV7114Toggle true z.1 z.2)) = _
  rw [add_sub_cancel_right]
  congr 1
  funext i
  simp [selectedV7114Toggle]

theorem selectedV7115Kernel :
    ∃ z : G₅, z ≠ 1 ∧ FreeGroup.lift L₄ z = 1 := by
  refine ⟨(g₅ false)⁻¹ * g₅ true * ((g₅ false)⁻¹ * g₅ true),?_,?_⟩
  · intro h
    have e := congrArg (FreeGroup.lift (fun b : Bool =>
      Multiplicative.ofAdd (if b then (1 : ℤ) else 0))) h
    simp only [map_mul,map_inv,FreeGroup.lift_apply_of,map_one] at e
    exact (by decide : (-(0 : ℤ) + 1 + (-0 + 1)) ≠ 0) e
  · simp only [map_mul,map_inv,FreeGroup.lift_apply_of]
    apply Equiv.ext
    intro z
    change ((L₄ false)⁻¹ * L₄ true) (((L₄ false)⁻¹ * L₄ true) z) = z
    rw [selectedV7115Toggle,selectedV7115Toggle]
    exact Prod.ext rfl (selectedV7114Twice true z.1 z.2)

theorem selectedV7115NotFaithful : ¬ Function.Injective (FreeGroup.lift L₄) := by
  obtain ⟨z,h,k⟩ := selectedV7115Kernel
  exact fun i => h (i (k.trans (map_one _).symm))

/-- Only forward continuations in the positive image are admissible. -/
def selectedV7115Directed (x y : G₅) : Prop := ∃ w, W₅ w * x = y

theorem selectedV7115Prefix (u v : List Bool) :
    selectedV7115Directed (W₅ u) (W₅ v) ↔ ∃ t, u ++ t = v := by
  constructor
  · rintro ⟨w,h⟩
    exact ⟨w,selectedV7115Injective ((selectedV7115Append u w).trans h)⟩
  · rintro ⟨w,rfl⟩
    exact ⟨w,(selectedV7115Append u w).symm⟩

theorem selectedV7115NoReturn (b : Bool) : ¬ selectedV7115Directed (g₅ b) 1 := by
  rintro ⟨w,h⟩
  have e : b :: w = [] := selectedV7115Injective h
  cases e

theorem selectedV7115Fork :
    ¬ ∃ z, selectedV7115Directed (g₅ false) z ∧ selectedV7115Directed (g₅ true) z := by
  rintro ⟨z,⟨u,h⟩,⟨v,k⟩⟩
  have e : false :: u = true :: v := selectedV7115Injective (h.trans k.symm)
  cases e

section Words
variable {C : Type} [Category.{0} C] {x : C} (u v : x ⟶ x)
  (D : C ⥤ SingleObj G₅) (h : D.map u = g₅ false) (k : D.map v = g₅ true)
include h k in
theorem selectedV7115Compute (w : List Bool) :
    D.map (selectedV7114History u v w) = W₅ w := by
  induction w with
  | nil => exact D.map_id x
  | cons b w ih =>
    rw [selectedV7114History,D.map_comp,ih]
    cases b
    · change W₅ w * (show G₅ from D.map u) = _
      rw [h]
      rfl
    · change W₅ w * (show G₅ from D.map v) = _
      rw [k]
      rfl
end Words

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

theorem selectedV7115Conflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (D : S f f ⥤ SingleObj G₅),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      selectedV677Weight f f u = selectedV677Weight f f v ∧
      ¬ IsIso u ∧ ¬ IsIso v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      (∀ w, D.map (selectedV7114History u v w) = W₅ w) ∧
      Function.Injective (fun w => D.map (selectedV7114History u v w)) ∧
      ¬ selectedV7115Directed (D.map u) 1 ∧ ¬ selectedV7115Directed (D.map v) 1 ∧
      ¬ ∃ z, selectedV7115Directed (D.map u) z ∧ selectedV7115Directed (D.map v) z := by
  obtain ⟨X,u,v,hu,hv,bad,pair⟩ := selectedV7114Universal f
  let H := selectedV7114System (g₅ false) (g₅ true) f f
  obtain ⟨h,k⟩ := pair _ (g₅ false) (g₅ true)
  have a₀ := (selectedV763One _ _ u).mp hu
  have b₀ := (selectedV763One _ _ v).mp hv
  have e := selectedV7115Compute u v H h k
  refine ⟨X,u,v,H,hu,hv,a₀.trans b₀.symm,
    fun t => Nat.one_ne_zero (a₀.symm.trans ((selectedV679IsIso_iff_weight_zero _ _ u).mp t)),
    fun t => Nat.one_ne_zero (b₀.symm.trans ((selectedV679IsIso_iff_weight_zero _ _ v).mp t)),
    bad,e,?_,?_,?_,?_⟩
  · intro i j eq
    exact selectedV7115Injective ((e i).symm.trans (eq.trans (e j)))
  · exact h.symm ▸ selectedV7115NoReturn false
  · exact k.symm ▸ selectedV7115NoReturn true
  · change H.map u = g₅ false at h
    change H.map v = g₅ true at k
    rw [h,k]
    exact selectedV7115Fork
end Native

#print axioms selectedV7115Word
#print axioms selectedV7115Append
#print axioms selectedV7115Tape
#print axioms selectedV7115Injective
#print axioms selectedV7115Embed
#print axioms selectedV7115Monoid
#print axioms selectedV7115Toggle
#print axioms selectedV7115Kernel
#print axioms selectedV7115NotFaithful
#print axioms selectedV7115Directed
#print axioms selectedV7115Prefix
#print axioms selectedV7115NoReturn
#print axioms selectedV7115Fork
#print axioms selectedV7115Compute
#print axioms selectedV7115Conflict
end
end KUOS.Architecture.QiC60SharedEdgeV7115
