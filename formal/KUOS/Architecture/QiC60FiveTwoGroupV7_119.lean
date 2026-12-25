import KUOS.Architecture.QiC60CoherentLoopsV7_118
import Mathlib.CategoryTheory.Groupoid.VertexGroup
import Mathlib.GroupTheory.SemidirectProduct

/-! Split two-group of the Five vertex group. The algebraic kernel is
distinguished from the homotopy groups of any prior realization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7118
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

open scoped Classical
section Algebra
variable {G : Type} [Group G]
local notation "M₉" => (G → ℤ)

def selectedV7119Shift (g : G) (a : M₉) : M₉ := fun x => a (x * g)
local notation "S₉" => selectedV7119Shift

theorem selectedV7119One (a : M₉) : S₉ (1 : G) a = a := by
  funext x
  exact congrArg a (mul_one x)

theorem selectedV7119Mul (g h : G) (a : M₉) : S₉ (g * h) a = S₉ g (S₉ h a) := by
  funext x
  exact congrArg a (mul_assoc x g h).symm

def selectedV7119Action (G : Type) [Group G] :
    G →* MulAut (Multiplicative (G → ℤ)) where
  toFun g := {
    toFun := fun a => Multiplicative.ofAdd (S₉ g a.toAdd)
    invFun := fun a => Multiplicative.ofAdd (S₉ g⁻¹ a.toAdd)
    left_inv := by
      intro a
      change Multiplicative.ofAdd (S₉ g⁻¹ (S₉ g a.toAdd)) = a
      rw [← selectedV7119Mul,inv_mul_cancel,selectedV7119One]
      rfl
    right_inv := by
      intro a
      change Multiplicative.ofAdd (S₉ g (S₉ g⁻¹ a.toAdd)) = a
      rw [← selectedV7119Mul,mul_inv_cancel,selectedV7119One]
      rfl
    map_mul' := fun _ _ => rfl }
  map_one' := by
    apply MulEquiv.ext
    intro a
    exact congrArg Multiplicative.ofAdd (selectedV7119One a.toAdd)
  map_mul' := by
    intro g h
    apply MulEquiv.ext
    intro a
    exact congrArg Multiplicative.ofAdd (selectedV7119Mul g h a.toAdd)

def selectedV7119Probe (G : Type) [Group G] : G → ℤ :=
  fun x => if x = 1 then 1 else 0

theorem selectedV7119Faithful :
    Function.Injective (fun g : G => S₉ g (selectedV7119Probe G)) := by
  intro g h e
  have t := congrFun e g⁻¹
  by_contra k
  have ne : g⁻¹ * h ≠ 1 := fun q => k (inv_mul_eq_one.mp q)
  simp [selectedV7119Shift,selectedV7119Probe,ne] at t

def selectedV7119Defect (g : G) : M₉ :=
  S₉ g (selectedV7119Probe G) - selectedV7119Probe G

theorem selectedV7119Zero (g : G) : selectedV7119Defect g = 0 ↔ g = 1 := by
  constructor
  · intro h
    exact selectedV7119Faithful ((sub_eq_zero.mp h).trans
      (selectedV7119One (selectedV7119Probe G)).symm)
  · rintro rfl
    exact sub_eq_zero.mpr (selectedV7119One _)

def selectedV7119Boundary (G : Type) [Group G] : Multiplicative (G → ℤ) →* G := 1

theorem selectedV7119Crossed (g : G) (a b : Multiplicative M₉) :
    selectedV7119Boundary G (selectedV7119Action G g a) =
      g * selectedV7119Boundary G a * g⁻¹ ∧
    selectedV7119Action G (selectedV7119Boundary G a) b = a * b * a⁻¹ := by
  change (1 : G) = g * 1 * g⁻¹ ∧ selectedV7119Action G 1 b = a * b * a⁻¹
  rw [mul_one,mul_inv_cancel,map_one,mul_comm a b,mul_assoc,mul_inv_cancel,mul_one]
  exact ⟨rfl,rfl⟩

theorem selectedV7119Kernel :
    (selectedV7119Boundary G).ker = ⊤ := by
  ext a
  exact iff_of_true (show selectedV7119Boundary G a = 1 from rfl) (Subgroup.mem_top a)

abbrev SelectedV7119Cells (G : Type) [Group G] :=
  SemidirectProduct (Multiplicative (G → ℤ)) G (selectedV7119Action G)

def selectedV7119Cell (g : G) (a : M₉) : SelectedV7119Cells G :=
  ⟨Multiplicative.ofAdd a,g⟩
local notation "c₉" => selectedV7119Cell

theorem selectedV7119Recover (g h : G) (a b : M₉) :
    c₉ g a = c₉ h b ↔ g = h ∧ a = b := by
  constructor
  · intro e
    exact ⟨congrArg (fun z : SelectedV7119Cells G => z.right) e,
      congrArg (fun z : SelectedV7119Cells G => z.left.toAdd) e⟩
  · rintro ⟨rfl,rfl⟩
    rfl

theorem selectedV7119Tensor (g h : G) (a b : M₉) :
    c₉ g a * c₉ h b = c₉ (g*h) (a + S₉ g b) := rfl

/-- Vertical composition is addition at a fixed base. -/
theorem selectedV7119Interchange (g h : G) (a b c d : M₉) :
    c₉ g (a+b) * c₉ h (c+d) =
      c₉ (g*h) ((a + S₉ g c) + (b + S₉ g d)) := by
  rw [selectedV7119Tensor]
  apply congrArg (c₉ (g*h))
  change a+b+(S₉ g c + S₉ g d) = _
  abel

theorem selectedV7119Conjugation (g : G) (a : M₉) :
    c₉ g 0 * c₉ 1 a * (c₉ g 0)⁻¹ = c₉ 1 (S₉ g a) := by
  apply (mul_inv_eq_iff_eq_mul).mpr
  rw [selectedV7119Tensor,selectedV7119Tensor,mul_one,one_mul,zero_add,selectedV7119One,add_zero]

/-- The inhomogeneous pentagon and the change of associator by a tensorator. -/
def SelectedV7119Pentagon (k : G → G → G → M₉) : Prop :=
  ∀ g h i j, S₉ g (k h i j) + k g (h*i) j + k g h i =
    k (g*h) i j + k g h (i*j)

def selectedV7119Coboundary (b : G → G → M₉) (g h i : G) : M₉ :=
  S₉ g (b h i) - b (g*h) i + b g (h*i) - b g h

def selectedV7119Contract (k : G → G → G → M₉) (g h : G) : M₉ :=
  fun x => k x g h 1

theorem selectedV7119Exact (k : G → G → G → M₉) (p : SelectedV7119Pentagon k) :
    selectedV7119Coboundary (selectedV7119Contract k) = k := by
  funext g h i x
  have e := congrFun (p x g h i) 1
  simp only [Pi.add_apply,selectedV7119Shift,one_mul] at e
  simp only [selectedV7119Coboundary,selectedV7119Contract,
    selectedV7119Shift,Pi.add_apply,Pi.sub_apply]
  omega

theorem selectedV7119Closed (b : G → G → M₉) :
    SelectedV7119Pentagon (selectedV7119Coboundary b) := by
  intro g h i j
  funext x
  simp only [selectedV7119Coboundary,selectedV7119Shift,Pi.add_apply,Pi.sub_apply,mul_assoc]
  abel

theorem selectedV7119Postnikov (k : G → G → G → M₉) :
    SelectedV7119Pentagon k ↔ ∃ b, selectedV7119Coboundary b = k := by
  constructor
  · exact fun p => ⟨_,selectedV7119Exact k p⟩
  · rintro ⟨b,rfl⟩
    exact selectedV7119Closed b

theorem selectedV7119Change (k l : G → G → G → M₉)
    (p : SelectedV7119Pentagon k) (q : SelectedV7119Pentagon l) :
    ∃ b, ∀ g h i, l g h i = k g h i + selectedV7119Coboundary b g h i := by
  refine ⟨selectedV7119Contract l - selectedV7119Contract k,?_⟩
  intro g h i
  have hl := congrFun (congrFun (congrFun (selectedV7119Exact l q) g) h) i
  have hk := congrFun (congrFun (congrFun (selectedV7119Exact k p) g) h) i
  funext x
  have el := congrFun hl x
  have ek := congrFun hk x
  simp only [selectedV7119Coboundary,selectedV7119Shift,Pi.add_apply,Pi.sub_apply] at el ek ⊢
  omega

end Algebra

section History
variable {C : Type} [Category.{0} C] {X : C}
local notation "J₉" => CategoryTheory.FreeGroupoid.homMk
local notation "O₉" => CategoryTheory.FreeGroupoid.mk

abbrev SelectedV7119Vertex (X : C) := (O₉ X ⟶ O₉ X)
local notation "V₉" => SelectedV7119Vertex

def selectedV7119History (u v : X ⟶ X) (w : List Bool) : V₉ X :=
  J₉ (selectedV7114History u v w)

def selectedV7119Record (u v : X ⟶ X) (p : List Bool × (V₉ X → ℤ)) :
    SelectedV7119Cells (V₉ X) :=
  selectedV7119Cell (selectedV7119History u v p.1) p.2

theorem selectedV7119Read (u v : X ⟶ X)
    (h : Function.Injective (selectedV7119History u v)) :
    Function.Injective (selectedV7119Record u v) := by
  intro p q e
  have k := (selectedV7119Recover (selectedV7119History u v p.1)
    (selectedV7119History u v q.1) p.2 q.2).mp e
  exact _root_.Prod.ext (h k.1) k.2

theorem selectedV7119Ordered (u v : X ⟶ X)
    (h : Function.Injective (selectedV7119History u v)) :
    (J₉ u) * (J₉ v) ≠ (J₉ v) * (J₉ u) := by
  have pair (a b : X ⟶ X) :
      selectedV7119History a b [false,true] = J₉ a * J₉ b := by
    change (CategoryTheory.FreeGroupoid.of C).map (a ≫ b ≫ 𝟙 X) =
      (CategoryTheory.FreeGroupoid.of C).map a ≫ (CategoryTheory.FreeGroupoid.of C).map b
    rw [Category.comp_id,(CategoryTheory.FreeGroupoid.of C).map_comp]
  intro e
  have t : [false,true] = [true,false] := h ((pair u v).trans (e.trans (pair v u).symm))
  cases t

theorem selectedV7119Moved (u v : X ⟶ X) (h : SelectedV7118Realizes u v) :
    ∃ a : Multiplicative (V₉ X → ℤ),
      a ∈ (selectedV7119Boundary (V₉ X)).ker ∧ a ≠ 1 ∧
      a.toAdd = selectedV7119Defect (selectedV7118Cycle u v) := by
  refine ⟨Multiplicative.ofAdd (selectedV7119Defect (selectedV7118Cycle u v)),?_,?_,rfl⟩
  · rw [selectedV7119Kernel]
    exact Subgroup.mem_top _
  · intro e
    exact selectedV7118Nonzero u v h ((selectedV7119Zero _).mp
      (congrArg Multiplicative.toAdd e))

theorem selectedV7119OrderAction (u v : X ⟶ X)
    (h : Function.Injective (selectedV7119History u v)) :
    selectedV7119Shift (J₉ u) (selectedV7119Shift (J₉ v) (selectedV7119Probe (V₉ X))) ≠
    selectedV7119Shift (J₉ v) (selectedV7119Shift (J₉ u) (selectedV7119Probe (V₉ X))) := by
  rw [← selectedV7119Mul,← selectedV7119Mul]
  exact fun e => selectedV7119Ordered u v h (selectedV7119Faithful e)

end History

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

local notation "J₉" => CategoryTheory.FreeGroupoid.homMk
local notation "V₉" => SelectedV7119Vertex
theorem selectedV7119Five {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      SelectedV7118Realizes u v ∧ Function.Injective (selectedV7119History u v) ∧
      Function.Injective (selectedV7119Record u v) ∧
      (J₉ u) * (J₉ v) ≠ (J₉ v) * (J₉ u) ∧
      (∃ a : Multiplicative (V₉ X → ℤ),
        a ∈ (selectedV7119Boundary (V₉ X)).ker ∧ a ≠ 1 ∧
        a.toAdd = selectedV7119Defect (selectedV7118Cycle u v)) ∧
      selectedV7117Point u ≠ selectedV7117Point v := by
  obtain ⟨X,u,v,hu,hv,bad,h⟩ := selectedV7114Universal f
  have all : SelectedV7118Realizes u v := by
    intro G _ z
    obtain ⟨i,j⟩ := h G z 1
    exact ⟨selectedV7114System z (1 : G) f f,selectedV7118Read u v _ z i j⟩
  have inj : Function.Injective (selectedV7119History u v) := by
    let L := selectedV7114Letter
    let H := selectedV7114System (L false) (L true) f f
    obtain ⟨i,j⟩ := h _ (L false) (L true)
    intro a b e
    apply selectedV7114Recover u v H i j
    exact (CategoryTheory.FreeGroupoid.lift_map_homMk H (selectedV7114History u v a)).symm.trans
      ((congrArg (fun z : V₉ X => (CategoryTheory.FreeGroupoid.lift H).map z) e).trans
        (CategoryTheory.FreeGroupoid.lift_map_homMk H (selectedV7114History u v b)))
  refine ⟨X,u,v,hu,hv,bad,all,inj,selectedV7119Read u v inj,
    selectedV7119Ordered u v inj,selectedV7119Moved u v all,?_⟩
  intro e
  have t : u = v := selectedV7117PointInj e
  exact selectedV7119Ordered u v inj (by rw [t])

end Native

section Relative
variable {K L W Z : SimplexCategoryᵒᵖ ⥤ SSet.{0}}
local notation "R₉" => selectedV7109Rezk

/-- Relative to strict maps into ordinary classification diagrams. -/
def SelectedV7119Complete (Z : SimplexCategoryᵒᵖ ⥤ SSet.{0}) : Prop :=
  ∀ {P Q : SimplexCategoryᵒᵖ ⥤ SSet.{0}} (u : P ⟶ Q),
    SelectedV7118Tests u → SelectedV7118Local u Z

theorem selectedV7119Classifying (A : Type) [Category.{0} A] :
    SelectedV7119Complete (R₉ A) := fun _ h => h A

theorem selectedV7119Retract (s : W ⟶ Z) (r : Z ⟶ W) (e : s ≫ r = 𝟙 W)
    (h : SelectedV7119Complete Z) : SelectedV7119Complete W := by
  intro P Q i t
  constructor
  · intro a b k
    change i ≫ a = i ≫ b at k
    have d : a ≫ s = b ≫ s := by
      apply (h i t).1
      change i ≫ a ≫ s = i ≫ b ≫ s
      rw [← Category.assoc,k,Category.assoc]
    have f := congrArg (fun u : Q ⟶ Z => u ≫ r) d
    simpa only [Category.assoc,e,Category.comp_id] using f
  · intro a
    obtain ⟨b,k⟩ := (h i t).2 (a ≫ s)
    change i ≫ b = a ≫ s at k
    exact ⟨b ≫ r,by
      change i ≫ b ≫ r = a
      rw [← Category.assoc,k,Category.assoc,e,Category.comp_id]⟩

theorem selectedV7119TwoOfThree (i : K ⟶ L) (j : L ⟶ W) (t : SelectedV7118Tests i) :
    SelectedV7118Tests (i ≫ j) ↔ SelectedV7118Tests j := by
  constructor
  · intro h A _
    constructor
    · intro a b e
      change j ≫ a = j ≫ b at e
      apply (h A).1
      change (i ≫ j) ≫ a = (i ≫ j) ≫ b
      rw [Category.assoc,Category.assoc,e]
    · intro a
      obtain ⟨b,k⟩ := (h A).2 (i ≫ a)
      change (i ≫ j) ≫ b = i ≫ a at k
      exact ⟨b,(t A).1 ((Category.assoc i j b).symm.trans k)⟩
  · intro h A _
    have d := (t A).comp (h A)
    have e : (fun g : W ⟶ R₉ A => (i ≫ j) ≫ g) =
        (fun f : L ⟶ R₉ A => i ≫ f) ∘ (fun g : W ⟶ R₉ A => j ≫ g) :=
      funext (fun g => Category.assoc i j g)
    unfold SelectedV7118Local
    rw [e]
    exact d

theorem selectedV7119Rigid (i : K ⟶ L) (h : SelectedV7118Tests i)
    (a : SelectedV7119Complete K) (b : SelectedV7119Complete L) : IsIso i := by
  obtain ⟨r,e⟩ := (a i h).2 (𝟙 K)
  change i ≫ r = 𝟙 K at e
  refine ⟨⟨r,e,?_⟩⟩
  apply (b i h).1
  change i ≫ r ≫ i = i ≫ 𝟙 L
  rw [← Category.assoc,e,Category.id_comp,Category.comp_id]

theorem selectedV7119Universal (i : K ⟶ L) (j : K ⟶ W)
    (a : SelectedV7118Tests i) (b : SelectedV7118Tests j)
    (p : SelectedV7119Complete L) (q : SelectedV7119Complete W) :
    ∃! e : L ≅ W, i ≫ e.hom = j :=
  selectedV7118Comparison i j (p i a) (q i a) (p j b) (q j b)

theorem selectedV7119Lift (i : K ⟶ L) (j : W ⟶ Z) (h : SelectedV7118Tests i)
    (q : SelectedV7119Complete Z) (f : K ⟶ W) :
    ∃! g : L ⟶ Z, i ≫ g = f ≫ j := by
  obtain ⟨g,e⟩ := (q i h).2 (f ≫ j)
  exact ⟨g,e,fun _ d => (q i h).1 (d.trans e.symm)⟩

theorem selectedV7119Bare (A : Type) [Category.{0} A] :
    SelectedV7118Tests (selectedV7113Unit A) ∧ SelectedV7119Complete (R₉ A) :=
  ⟨selectedV7118Unit A,selectedV7119Classifying A⟩

variable {C : Type} [Category.{0} C] {X : C}
local notation "E₉" => SelectedV7119Cells (SelectedV7119Vertex X)
local notation "o₉" => CategoryTheory.SingleObj.star E₉

theorem selectedV7119Rezk (u v : X ⟶ X) (h : Function.Injective (selectedV7119History u v))
    (i : R₉ (SelectedV7117Model o₉ o₉) ⟶ L) (t : SelectedV7118Tests i) :
    Function.Injective (fun p => selectedV7117Point
      (show o₉ ⟶ o₉ from selectedV7119Record u v p) ≫ i) := by
  intro p q e
  have d : (show o₉ ⟶ o₉ from selectedV7119Record u v p) =
      (show o₉ ⟶ o₉ from selectedV7119Record u v q) :=
    selectedV7118Evidence i t e
  exact selectedV7119Read u v h d

end Relative

#print axioms selectedV7119Shift
#print axioms selectedV7119One
#print axioms selectedV7119Mul
#print axioms selectedV7119Action
#print axioms selectedV7119Probe
#print axioms selectedV7119Faithful
#print axioms selectedV7119Defect
#print axioms selectedV7119Zero
#print axioms selectedV7119Boundary
#print axioms selectedV7119Crossed
#print axioms selectedV7119Kernel
#print axioms SelectedV7119Cells
#print axioms selectedV7119Cell
#print axioms selectedV7119Recover
#print axioms selectedV7119Tensor
#print axioms selectedV7119Interchange
#print axioms selectedV7119Conjugation
#print axioms SelectedV7119Pentagon
#print axioms selectedV7119Coboundary
#print axioms selectedV7119Contract
#print axioms selectedV7119Exact
#print axioms selectedV7119Closed
#print axioms selectedV7119Postnikov
#print axioms selectedV7119Change
#print axioms SelectedV7119Vertex
#print axioms selectedV7119History
#print axioms selectedV7119Record
#print axioms selectedV7119Read
#print axioms selectedV7119Ordered
#print axioms selectedV7119Moved
#print axioms selectedV7119OrderAction
#print axioms selectedV7119Five
#print axioms SelectedV7119Complete
#print axioms selectedV7119Classifying
#print axioms selectedV7119Retract
#print axioms selectedV7119TwoOfThree
#print axioms selectedV7119Rigid
#print axioms selectedV7119Universal
#print axioms selectedV7119Lift
#print axioms selectedV7119Bare
#print axioms selectedV7119Rezk
end
end KUOS.Architecture.QiC60SharedEdgeV7119
