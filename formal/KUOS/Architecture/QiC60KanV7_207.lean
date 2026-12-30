import Mathlib.Data.ZMod.Basic
import Mathlib.GroupTheory.QuotientGroup.Basic
import KUOS.Architecture.QiC60KanV7_206

/-!
The degree-three obstruction of the incidence two-type.
Cochains use the actual homotopy groups with the action induced by moving
the basepoint. The calculation does not assume a classification of two-types.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
-/
namespace KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7177
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
open scoped Classical

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 1700000
noncomputable section

local notation "N₂" => selectedV7120Nerve
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "L₁" => HomotopyGroup.Pi 1 X₀ o₀
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "D₀" => selectedV7120D
local notation "P₂" => (ℤ × ℤ)
local notation "a₀" => selectedV7128Integer
local notation "d₈" => selectedV7138Winding
local notation "p₀" => selectedV7128Parity
local notation "par₀" => selectedV7120Parity
local notation "s₀" => selectedV7120Section
local notation "t₀" => selectedV7120Carry
local notation "k₀" => selectedV7120Class
local notation "v₀" => selectedV7120Vector
local notation "sig₀" => selectedV7120Sign
local notation "ac₀" => selectedV7120Act
local notation "δ₀" => selectedV7120Diff
local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "pull₄" => selectedV7120Pull
variable {m n l : ℕ}

abbrev bit207 : L₁ → Bool := parity206.symm

theorem selectedV7207Bit (x : Bool) : bit207 (p₀ x) = x :=
  parity206.symm_apply_apply x

theorem selectedV7207Read (u : L₁) : p₀ (bit207 u) = u :=
  parity206.apply_symm_apply u

theorem selectedV7207Action (x : Bool) (z : M₂) :
    d₈ (action206 (p₀ x) z) = sig₀ x (d₈ z) := by
  change d₈ (act206 (p₀ x) z) = _
  rw [selectedV7206Sign]
  cases x <;> simp [selectedV7120Sign]

theorem selectedV7207Local (g : ℤ) (z : M₂) :
    ac₀ g (v₀ (d₈ z)) = v₀ (d₈ (action206 (p₀ (par₀ g)) z)) := by
  rw [selectedV7125KernelAction,selectedV7207Action]

/-! All inhomogeneous cochains, including non-normalized ones. -/
abbrev C2₇ := L₁ → L₁ → M₂
abbrev C3₇ := L₁ → L₁ → L₁ → M₂

def delta207 (b : C2₇) : C3₇ := fun x y z =>
  action206 x (b y z) - b (x*y) z + b x (y*z) - b x y

def cycles207 : AddSubgroup C3₇ where
  carrier := {k | ∀ x y z w, action206 x (k y z w) + k x (y*z) w + k x y z =
      k (x*y) z w + k x y (z*w)}
  zero_mem' := by intro x y z w; simp
  add_mem' := by
    intro k l h g x y z w
    simp only [Pi.add_apply,map_add]
    calc
      _ = (action206 x (k y z w) + k x (y*z) w + k x y z) +
          (action206 x (l y z w) + l x (y*z) w + l x y z) := by abel
      _ = _ := by rw [h x y z w,g x y z w]; abel
  neg_mem' := by
    intro k h x y z w
    simp only [Pi.neg_apply,map_neg]
    calc
      _ = -(action206 x (k y z w) + k x (y*z) w + k x y z) := by abel
      _ = _ := by rw [h x y z w]; abel

theorem selectedV7207Square (b : C2₇) : delta207 b ∈ cycles207 := by
  intro x y z w
  simp only [delta207,map_sub,map_add,mul_assoc,map_mul,AddAut.mul_apply]
  abel

def read207 (k : C3₇) (x y z : Bool) := d₈ (k (p₀ x) (p₀ y) (p₀ z))
def lower207 (b : C2₇) (x y : Bool) := d₈ (b (p₀ x) (p₀ y))
def raise207 (b : Bool → Bool → ℤ) : C2₇ := fun x y => a₀ (b (bit207 x) (bit207 y))

theorem selectedV7207Lower (b : Bool → Bool → ℤ) : lower207 (raise207 b) = b := by
  funext x y
  rw [lower207,raise207,selectedV7207Bit,selectedV7207Bit,selectedV7138Retract]

theorem selectedV7207Diff (b : C2₇) (x y z : Bool) :
    read207 (delta207 b) x y z = δ₀ (lower207 b) x y z := by
  simp only [read207,delta207,map_sub,map_add,selectedV7207Action,← selectedV7128Xor,
    selectedV7120Diff,lower207]

theorem selectedV7207Cycles (k : C3₇) :
    k ∈ cycles207 ↔ SelectedV7120Cocycle (read207 k) := by
  constructor
  · intro h x y z w
    have e := congrArg d₈ (h (p₀ x) (p₀ y) (p₀ z) (p₀ w))
    simp only [map_add,selectedV7207Action,← selectedV7128Xor] at e
    exact e
  intro h a b c d
  obtain ⟨x,rfl⟩ := selectedV7134PiOne.1.2 a
  obtain ⟨y,rfl⟩ := selectedV7134PiOne.1.2 b
  obtain ⟨z,rfl⟩ := selectedV7134PiOne.1.2 c
  obtain ⟨w,rfl⟩ := selectedV7134PiOne.1.2 d
  apply selectedV7205Winding.1
  simp only [map_add,selectedV7207Action,← selectedV7128Xor]
  exact h x y z w

theorem selectedV7207Joint {k l : C3₇} (h : ∀ x y z, read207 k x y z = read207 l x y z) :
    k = l := by
  funext a b c
  obtain ⟨x,rfl⟩ := selectedV7134PiOne.1.2 a
  obtain ⟨y,rfl⟩ := selectedV7134PiOne.1.2 b
  obtain ⟨z,rfl⟩ := selectedV7134PiOne.1.2 c
  exact selectedV7205Winding.1 (h x y z)

def index207 : cycles207 →+ ZMod 2 where
  toFun k := (selectedV7123Index (read207 k.val) : ℤ)
  map_zero' := by simp [selectedV7123Index,read207]
  map_add' := by
    intro a b
    simp [selectedV7123Index,read207] <;> abel

theorem selectedV7207Compare (k l : cycles207) :
    (∃ b, delta207 b = k.val - l.val) ↔ index207 k = index207 l := by
  change _ ↔ ((selectedV7123Index (read207 k.val) : ℤ) : ZMod 2) =
      ((selectedV7123Index (read207 l.val) : ℤ) : ZMod 2)
  rw [ZMod.intCast_eq_intCast_iff']
  have e := selectedV7123HThree _ _ ((selectedV7207Cycles _).mp k.property)
    ((selectedV7207Cycles _).mp l.property)
  refine Iff.trans ?_ e
  constructor
  · rintro ⟨b,h⟩
    refine ⟨lower207 b,?_⟩
    intro x y z
    rw [← selectedV7207Diff,h,read207,Pi.sub_apply,Pi.sub_apply,Pi.sub_apply,map_sub]
    rfl
  rintro ⟨b,h⟩
  refine ⟨raise207 b,selectedV7207Joint ?_⟩
  intro x y z
  rw [selectedV7207Diff,selectedV7207Lower,h]
  simp only [read207,Pi.sub_apply,map_sub]

theorem selectedV7207Boundaries (k : cycles207) :
    k ∈ index207.ker ↔ ∃ b, delta207 b = k.val := by
  have h := selectedV7207Compare k 0
  rw [map_zero,AddSubgroup.coe_zero,sub_zero] at h
  exact h.symm

def standard207 : C3₇ := fun x y z =>
  a₀ (k₀ 1 (bit207 x) (bit207 y) (bit207 z))

theorem selectedV7207Standard : read207 standard207 = k₀ 1 := by
  funext x y z
  simp only [read207,standard207,selectedV7207Bit,selectedV7138Retract]

def generator207 : cycles207 :=
  ⟨standard207,(selectedV7207Cycles _).mpr (selectedV7207Standard.symm ▸ selectedV7120Pentagon 1)⟩

theorem selectedV7207One : index207 generator207 = 1 := by
  change ((selectedV7123Index (read207 standard207) : ℤ) : ZMod 2) = 1
  rw [selectedV7207Standard]
  simp [selectedV7123Index,selectedV7120Class]

theorem selectedV7207Onto : Function.Surjective index207 := by
  intro t
  rcases (show ∀ y : ZMod 2, y = 0 ∨ y = 1 from by decide) t with h|h
  · exact ⟨0,(map_zero _).trans h.symm⟩
  exact ⟨generator207,selectedV7207One.trans h.symm⟩

/-- The kernel used here is exactly the subgroup of coboundaries,
by selectedV7207Boundaries. -/
abbrev H3₇ := (cycles207 ⧸ index207.ker)

def classify207 : H3₇ ≃+ ZMod 2 :=
  QuotientAddGroup.quotientKerEquivOfSurjective index207 selectedV7207Onto

def cls207 (k : cycles207) : H3₇ := QuotientAddGroup.mk k

theorem selectedV7207Equal (k l : cycles207) :
    cls207 k = cls207 l ↔ ∃ b, delta207 b = k.val - l.val := by
  rw [selectedV7207Compare]
  exact (classify207.injective.eq_iff)

def postnikov207 := cls207 generator207

theorem selectedV7207Order : postnikov207 ≠ 0 ∧ postnikov207 + postnikov207 = 0 := by
  have h : classify207 postnikov207 = 1 := selectedV7207One
  constructor
  · intro e
    rw [e,map_zero] at h
    exact zero_ne_one h
  apply classify207.injective
  rw [map_add,h,map_zero]
  decide

section
variable (s : Bool → ℤ) (t : Bool → Bool → P₂)
def law207 : Prop := (∀ x, par₀ (s x) = x) ∧
  ∀ x y, s x + s y = s (xor x y) + D₀ (t x y)

def obstruction207 : C3₇ := fun x y z =>
  a₀ (selectedV7126Defect s t (bit207 x) (bit207 y) (bit207 z)).2

theorem selectedV7207Change (h : law207 s t) :
    ∃ b, obstruction207 s t = standard207 + delta207 b := by
  obtain ⟨b,e⟩ := (selectedV7126Intrinsic s t h.1 h.2).1
  refine ⟨raise207 b,selectedV7207Joint ?_⟩
  intro x y z
  have add (f g : C3₇) : read207 (f+g) x y z = read207 f x y z + read207 g x y z :=
    map_add d₈ _ _
  rw [add,selectedV7207Standard,selectedV7207Diff,selectedV7207Lower]
  simp only [read207,obstruction207,selectedV7207Bit,selectedV7138Retract,e,selectedV7120Vector]

def characteristic207 (h : law207 s t) : cycles207 :=
  ⟨obstruction207 s t,by
    obtain ⟨b,e⟩ := selectedV7207Change s t h
    rw [e]
    exact cycles207.add_mem generator207.property (selectedV7207Square b)⟩

theorem selectedV7207Intrinsic (h : law207 s t) :
    cls207 (characteristic207 s t h) = postnikov207 := by
  obtain ⟨b,e⟩ := selectedV7207Change s t h
  apply (selectedV7207Equal _ generator207).mpr
  refine ⟨b,?_⟩
  change _ = obstruction207 s t - standard207
  rw [e,add_sub_cancel_left]

theorem selectedV7207NoGo (h : law207 s t) : ¬ ∃ b, delta207 b = obstruction207 s t := by
  rintro ⟨b,e⟩
  apply selectedV7207Order.1
  rw [← selectedV7207Intrinsic s t h]
  have z : cls207 (0 : cycles207) = 0 := rfl
  rw [← z,selectedV7207Equal,AddSubgroup.coe_zero,sub_zero]
  exact ⟨b,e⟩

theorem selectedV7207NoSection (h : law207 s t) :
    ¬ ∀ x y z, SelectedV7120Tetra (s x) (t x y) (t (xor x y) z) (t y z) (t x (xor y z)) := by
  intro a
  apply (selectedV7126Intrinsic s t h.1 h.2).2
  refine ⟨fun _ _ => 0,?_⟩
  intro x y z
  have e := a x y z
  unfold SelectedV7120Tetra at e
  have v : δ₀ (fun _ _ => 0) x y z = 0 := by simp [selectedV7120Diff,selectedV7120Sign]
  rw [v,show v₀ 0 = 0 by simp [selectedV7120Vector],selectedV7126Defect]
  calc
    _ = (ac₀ (s x) (t y z) + t x (xor y z)) - (t x y + t (xor x y) z) := by abel
    _ = 0 := sub_eq_zero.mpr e.symm
end

theorem selectedV7207Section : law207 s₀ t₀ :=
  ⟨fun x => (selectedV7120SectionLaw x x).1,fun x y => (selectedV7120SectionLaw x y).2⟩

theorem selectedV7207ChangeEdge (s : Bool → ℤ) (h : ∀ x, par₀ (s x) = x) :
    ∃ t, law207 s t ∧ obstruction207 s t = standard207 := by
  obtain ⟨t,e,w⟩ := selectedV7126Existence s h
  refine ⟨t,⟨h,e⟩,?_⟩
  funext x y z
  rw [obstruction207,w]
  rfl

#print axioms selectedV7207Bit
#print axioms selectedV7207Read
#print axioms selectedV7207Action
#print axioms selectedV7207Local
#print axioms selectedV7207Square
#print axioms selectedV7207Lower
#print axioms selectedV7207Diff
#print axioms selectedV7207Cycles
#print axioms selectedV7207Joint
#print axioms selectedV7207Compare
#print axioms selectedV7207Boundaries
#print axioms selectedV7207Standard
#print axioms selectedV7207One
#print axioms selectedV7207Onto
#print axioms selectedV7207Equal
#print axioms selectedV7207Order
#print axioms selectedV7207Change
#print axioms selectedV7207Intrinsic
#print axioms selectedV7207NoGo
#print axioms selectedV7207NoSection
#print axioms selectedV7207Section
#print axioms selectedV7207ChangeEdge
end
end KUOS.Architecture.QiC60KanV7207
