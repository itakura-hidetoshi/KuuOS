import KUOS.Architecture.QiC60PhaseMemoryV7_127
import Mathlib.Algebra.FreeMonoid.Basic
import Mathlib.CategoryTheory.Bicategory.Functor.LocallyDiscrete

/-! Framed six-state storage, history counts, face descent and constant-site interpretation.
Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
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



local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6






local notation "M₈" => Option P₅

def SelectedV7128Slot : M₈ → H₆
  | none => 3
  | some p => if p = 3 then 0 else if p = 4 then 5 else if p = 2 then 4 else p.val + 1

def SelectedV7128Read (x : H₆) : M₈ :=
  if x = 3 then none else some (if x = 0 then 3 else if x = 1 then 0 else
    if x = 2 then 1 else if x = 4 then 2 else 4)

theorem selectedV7128Chart :
    (∀ x, SelectedV7128Read (SelectedV7128Slot x) = x) ∧
    (∀ i, SelectedV7128Slot (SelectedV7128Read i) = i) := by decide

def SelectedV7128Store (t : Triangle) (o : H₆) (x : M₈) :=
  selectedV7123Hex t (o + SelectedV7128Slot x)

theorem selectedV7128Physical (t : Triangle) (o i : H₆) :
    ∃! x, SelectedV7128Store t o x = selectedV7123Hex t i := by
  refine ⟨SelectedV7128Read (i-o),?_,?_⟩
  · change selectedV7123Hex t (o + SelectedV7128Slot (SelectedV7128Read (i-o))) = _
    rw [selectedV7128Chart.2,show o+(i-o)=i by abel]
  · intro x h
    have e := selectedV7123Distinct.2 t (o+SelectedV7128Slot x) i h
    rw [← e,show o+SelectedV7128Slot x-o = SelectedV7128Slot x by abel,selectedV7128Chart.1]

theorem selectedV7128Frame (t : Triangle) (o : H₆) (x : M₈) :
    SelectedV7128Store t (o+1) x ≠ SelectedV7128Store t o x := by
  intro h
  have e := selectedV7123Distinct.2 t (o+1+SelectedV7128Slot x) (o+SelectedV7128Slot x) h
  exact (show ∀ i : H₆, i+1 ≠ i by decide) o (add_right_cancel e)

def SelectedV7128Write (i : H₆) (b : Bool) :=
  SelectedV7128Slot (SelectedV7127Split (SelectedV7128Read i) b)

theorem selectedV7128Memory :
    SelectedV7128Slot (SelectedV7127Split (SelectedV7127Split (some 0) false) true) = 3 ∧
    SelectedV7128Slot (SelectedV7127Split (SelectedV7127Split (some 0) true) false) = 0 ∧
    SelectedV7128Read 3 ≠ SelectedV7128Read 0 ∧
    (∀ b, SelectedV7128Write 3 b = SelectedV7128Write 0 b) ∧
    (∀ i b, SelectedV7128Read (SelectedV7128Write i b) =
      SelectedV7127Split (SelectedV7128Read i) b) := by decide

theorem selectedV7128Erase (i j : H₆) :
    (∀ b, SelectedV7128Write i b = SelectedV7128Write j b) ↔
      i = j ∨ (i = 0 ∧ j = 3) ∨ (i = 3 ∧ j = 0) := by
  revert i j
  decide

-- Each phase in the stem order occurs twice before moving on.
def SelectedV7128Stem (x : P₅ × Bool) : P₅ × Bool :=
  (if x.2 then x.1+1 else x.1,!x.2)

def SelectedV7128Shift (x : P₅ × Bool) : P₅ × Bool := (x.1+1,!x.2)

def SelectedV7128Recode (x : P₅ × Bool) : P₅ × Bool :=
  (3*(x.1 - if x.2 then 1 else 0),x.2)

theorem selectedV7128Stems :
    (∀ x y, SelectedV7128Recode x = SelectedV7128Recode y → x = y) ∧
    (∀ y, ∃ x, SelectedV7128Recode x = y) ∧
    (∀ x, SelectedV7128Recode (SelectedV7128Shift x) =
      SelectedV7128Stem (SelectedV7128Recode x)) ∧
    (∀ x : P₅ × Bool, (SelectedV7128Stem (SelectedV7128Stem x)).1 = x.1+1) := by decide

theorem selectedV7128Orbit : ∀ (o : H₆) (x : P₅ × Bool),
    SelectedV7127Tick (x.1,if x.2 then o+3 else o) =
    ((SelectedV7128Shift x).1,if (SelectedV7128Shift x).2 then o+3 else o) := by decide

theorem selectedV7128StemObstruction (f : P₅ × Bool → P₅ × Bool)
    (h : ∀ x, (f x).1 = x.1) :
    ¬ ∀ x, f (SelectedV7128Shift x) = SelectedV7128Stem (f x) := by
  intro e
  let x : P₅ × Bool := (0,false)
  have k := congrArg _root_.Prod.fst (e (SelectedV7128Shift x))
  rw [h,e,selectedV7128Stems.2.2.2,h] at k
  exact (show (2 : P₅) ≠ 1 by decide) k

abbrev SelectedV7128Words (n : ℕ) := Fin n → Bool
abbrev SelectedV7128Bound (n : ℕ) := Σ i : Fin (n+1), SelectedV7128Words i.val

theorem selectedV7128Count (n : ℕ) : Fintype.card (SelectedV7128Words n) = 2^n := by
  simp [SelectedV7128Words]

theorem selectedV7128Bounded (n : ℕ) :
    Fintype.card (SelectedV7128Bound n) + 1 = 2^(n+1) := by
  unfold SelectedV7128Bound
  rw [Fintype.card_sigma]
  simp only [selectedV7128Count]
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Fin.sum_univ_castSucc]
    change (∑ i : Fin (n+1), 2^i.val) + 2^(n+1) + 1 = 2^(n+1+1)
    rw [pow_succ 2 (n+1)]
    omega

def SelectedV7128List {n : ℕ} (w : SelectedV7128Bound n) := List.ofFn w.2

theorem selectedV7128ListInj (n : ℕ) :
    Function.Injective (SelectedV7128List (n := n)) := by
  rintro ⟨i,x⟩ ⟨j,y⟩ h
  change List.ofFn x = List.ofFn y at h
  have e : i = j := Fin.ext (by simpa only [List.length_ofFn] using congrArg List.length h)
  subst j
  have k : x = y := List.ofFn_injective h
  rw [k]

theorem selectedV7128Lower {A T : Type} [Fintype A] [Fintype T]
    {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
    (inj : Function.Injective (selectedV7114History u v)) (w : A → List Bool)
    (hw : Function.Injective w) (q : A → T) (read : T → (X ⟶ X))
    (h : ∀ i, read (q i) = selectedV7114History u v (w i)) :
    Fintype.card A ≤ Fintype.card T :=
  Fintype.card_le_of_injective q (fun i j e =>
    hw (inj ((h i).symm.trans ((congrArg read e).trans (h j)))))

-- A single state per face, indexed without choosing local coordinate origins.
def SelectedV7128Face : Polygon → Type
  | .pentagon _ => P₅
  | .hexagon _ => H₆

def SelectedV7128Root (f : Polygon) := Classical.choose (neighbours f)

theorem selectedV7128RootLaw (f : Polygon) :
    headFace (SelectedV7128Root f) = f := (Classical.choose_spec (neighbours f)).1

theorem selectedV7128Faces (x : ∀ c : Link, SelectedV7128Face (headFace c)) :
    (∀ c d : Link, headFace c = headFace d → HEq (x c) (x d)) ↔
      ∃! y : ∀ f, SelectedV7128Face f, ∀ c, y (headFace c) = x c := by
  constructor
  · intro h
    let y := fun f => cast (congrArg SelectedV7128Face (selectedV7128RootLaw f))
      (x (SelectedV7128Root f))
    have k (c : Link) : y (headFace c) = x c :=
      eq_of_heq ((cast_heq _ _).trans (h _ c (selectedV7128RootLaw _)))
    refine ⟨y,k,?_⟩
    intro z hz
    funext f
    rw [← selectedV7128RootLaw f,hz,k]
  · rintro ⟨y,h,_⟩ c d e
    rw [← h,← h]
    have aux (a b : Polygon) (k : a = b) : HEq (y a) (y b) := by cases k; rfl
    exact aux _ _ e

abbrev SelectedV7128World := ∀ f, SelectedV7128Face f

def SelectedV7128Restrict (y : SelectedV7128World) :
    (e : Edge) → SelectedV7127Port e
  | .around a => (y (faceAt (.around a) false),y (faceAt (.around a) true))
  | .cross o => (y (faceAt (.cross o) false),y (faceAt (.cross o) true))

def SelectedV7128Update (y : SelectedV7128World) (b : Bool) : SelectedV7128World
  | .pentagon v => if b then (show P₅ from y (.pentagon v))-1 else
      (show P₅ from y (.pentagon v))+1
  | .hexagon t => (show H₆ from y (.hexagon t))+3

theorem selectedV7128All (y : SelectedV7128World) (b : Bool) :
    Fintype.card Edge = 90 ∧ ∀ e, SelectedV7128Restrict (SelectedV7128Update y b) e =
      SelectedV7127Move e b (SelectedV7128Restrict y e) := by
  refine ⟨allEdgesCount.1,?_⟩
  intro e
  cases e <;> cases b <;> rfl

theorem selectedV7128SameSign (i j : Bool) (x : P₅) :
    ((if i then x-1 else x+1) = (if j then x-1 else x+1)) ↔ i = j := by
  revert i j x
  decide

section Interpretation
open Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV126 (observe localAgreement observedKernel)
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)

abbrev SelectedV7128History := SingleObj (FreeMonoid Bool)ᵐᵒᵖ

def SelectedV7128Evaluate : SelectedV7128History ⥤ C where
  obj _ := X
  map w := selectedV7114History u v (FreeMonoid.toList (MulOpposite.unop w))
  map_id _ := rfl
  map_comp f g := selectedV7126Append u v
    (FreeMonoid.toList (MulOpposite.unop f)) (FreeMonoid.toList (MulOpposite.unop g))

variable {K : Type} [Category.{0} K] (J : GrothendieckTopology K) (i : K)

def SelectedV7128Constant (D : Type) [Category.{0} D] :
    Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{0,0} :=
  ((Functor.const Kᵒᵖ).obj (Cat.of D)).toPseudofunctor'

def SelectedV7128Eta :=
  SelectedV7128Evaluate u v ⋙ observe J (SelectedV7128Constant (K := K) C) i

def SelectedV7128Arrow (w : List Bool) :
    (SingleObj.star (FreeMonoid Bool)ᵐᵒᵖ ⟶ SingleObj.star (FreeMonoid Bool)ᵐᵒᵖ) :=
  MulOpposite.op (FreeMonoid.ofList w)

theorem selectedV7128Kernel (l r : List Bool) :
    (SelectedV7128Eta u v J i).map (SelectedV7128Arrow l) =
      (SelectedV7128Eta u v J i).map (SelectedV7128Arrow r) ↔
    localAgreement J (SelectedV7128Constant (K := K) C) i
      (selectedV7114History u v l) (selectedV7114History u v r) :=
  observedKernel J (SelectedV7128Constant (K := K) C) i
    (selectedV7114History u v l) (selectedV7114History u v r)

end Interpretation

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical







theorem selectedV7128Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧ SelectedV7125Apart u v ∧
      Function.Injective (selectedV7114History u v) ∧
      ∀ (k : ℕ) (T : Type) [Fintype T] (read : T → (X ⟶ X)),
        (∀ q : SelectedV7128Words k → T,
          (∀ i, read (q i) = selectedV7114History u v (List.ofFn i)) → 2^k ≤ Fintype.card T) ∧
        (∀ q : SelectedV7128Bound k → T,
          (∀ i, read (q i) = selectedV7114History u v (SelectedV7128List i)) →
            2^(k+1) ≤ Fintype.card T + 1) := by
  obtain ⟨X,u,v,hu,hv,bad,inj,_⟩ := selectedV7127Native f
  refine ⟨X,u,v,hu,hv,bad,inj,?_⟩
  intro k T inst read
  constructor
  · intro q h
    rw [← selectedV7128Count k]
    exact selectedV7128Lower u v inj List.ofFn List.ofFn_injective q read h
  · intro q h
    rw [← selectedV7128Bounded k]
    exact Nat.add_le_add_right (selectedV7128Lower u v inj _ (selectedV7128ListInj k) q read h) 1
end Native

#print axioms SelectedV7128Slot
#print axioms SelectedV7128Read
#print axioms selectedV7128Chart
#print axioms SelectedV7128Store
#print axioms selectedV7128Physical
#print axioms selectedV7128Frame
#print axioms SelectedV7128Write
#print axioms selectedV7128Memory
#print axioms selectedV7128Erase
#print axioms SelectedV7128Stem
#print axioms SelectedV7128Shift
#print axioms SelectedV7128Recode
#print axioms selectedV7128Stems
#print axioms selectedV7128Orbit
#print axioms selectedV7128StemObstruction
#print axioms SelectedV7128Words
#print axioms SelectedV7128Bound
#print axioms selectedV7128Count
#print axioms selectedV7128Bounded
#print axioms SelectedV7128List
#print axioms selectedV7128ListInj
#print axioms selectedV7128Lower
#print axioms SelectedV7128Face
#print axioms SelectedV7128Root
#print axioms selectedV7128RootLaw
#print axioms selectedV7128Faces
#print axioms SelectedV7128World
#print axioms SelectedV7128Restrict
#print axioms SelectedV7128Update
#print axioms selectedV7128All
#print axioms selectedV7128SameSign
#print axioms SelectedV7128History
#print axioms SelectedV7128Evaluate
#print axioms SelectedV7128Constant
#print axioms SelectedV7128Eta
#print axioms SelectedV7128Arrow
#print axioms selectedV7128Kernel
#print axioms selectedV7128Native

end
end KUOS.Architecture.QiC60SharedEdgeV7128
