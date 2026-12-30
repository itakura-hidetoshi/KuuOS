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
    simp [selectedV7123Index,read207]
    abel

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
  change _ ↔ classify207 (cls207 k) = classify207 (cls207 l)
  exact classify207.injective.eq_iff.symm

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

/-! A simplicial deformation to the parity labels, retaining all face data.
The correction on an edge is controlled by its initial time. -/
open CategoryTheory.MonoidalCategory
local notation "idx" => SSet.stdSimplex.asOrderHom

def adjust207 (g : ℤ) : P₂ := ((s₀ (par₀ g) - g) / 2,0)

theorem selectedV7207Adjust (g : ℤ) : g + D₀ (adjust207 g) = s₀ (par₀ g) := by
  change g + 2 * (((s₀ (par₀ g) - g)/2) + 0) = _
  unfold selectedV7120Section selectedV7120Parity
  split <;> rename_i h <;> simp at h <;> omega

def offset207 (q : D₂ n) (u : J n → Fin 2) (i j : J n) : P₂ :=
  if u i = 0 then 0 else adjust207 (q.val.1 i j)

theorem selectedV7207Offset (q : D₂ n) (u : J n → Fin 2) (i j : J n) (h : j ≤ i) :
    offset207 q u i j = 0 := by
  rw [offset207,q.property.1 _ _ h]
  split <;> rfl

def move207 (q : D₂ n) (u : J n → Fin 2) : D₂ n := by
  let b := offset207 q u
  let e := fun i j => q.val.1 i j + D₀ (b i j)
  let r := fun i j k => if i ≤ j ∧ j ≤ k then
    q.val.2 i j k + b i j + ac₀ (q.val.1 i j) (b j k) - b i k else 0
  refine ⟨(e,r),?_,?_,?_,?_⟩
  · intro i j h
    dsimp only [e,b]
    rw [q.property.1 i j h,selectedV7207Offset q u _ _ h,map_zero,add_zero]
  · intro i j k h
    dsimp only [r]
    split
    · rename_i t
      rw [q.property.2.1 i j k h]
      dsimp only [b]
      rcases h with l|l
      · obtain rfl := le_antisymm t.1 l
        rw [q.property.1 _ _ le_rfl,selectedV7207Offset q u _ _ le_rfl,
          (selectedV7120Action 0 0 _ 0).1,zero_add,zero_add,sub_self]
      obtain rfl := le_antisymm t.2 l
      rw [selectedV7207Offset q u j j le_rfl,zero_add,selectedV7120Act]
      split <;> simp
    · rfl
  · intro i j k a c
    have t := q.property.2.2.1 i j k a c
    unfold SelectedV7120Triangle at t ⊢
    simp only [e,r,if_pos (And.intro a c),map_sub,map_add,(selectedV7120Crossed _ _ 0).1]
    omega
  intro i j k l a c d
  have p := q.property.2.2.1 i j k a c
  have w : ac₀ (q.val.1 i j) (ac₀ (q.val.1 j k) (b k l)) =
      ac₀ (q.val.1 i k) (b k l) := by
    unfold SelectedV7120Triangle at p
    rw [← (selectedV7120Action _ _ _ 0).2.1,p,selectedV7206Even]
  have t := q.property.2.2.2 i j k l a c d
  unfold SelectedV7120Tetra at t ⊢
  simp only [e,r,if_pos (And.intro a c),if_pos (And.intro (le_trans a c) d),
    if_pos (And.intro c d),if_pos (And.intro a (le_trans c d)),selectedV7206Even,
    selectedV7206Linear,(selectedV7120Action _ 0 _ _).2.2,w]
  linear_combination (norm := abel) t

theorem selectedV7207Natural (q : D₂ n) (u : J n → Fin 2) (f : J m →o J n) :
    pull₄ f (move207 q u) = move207 (pull₄ f q) (fun i => u (f i)) := by
  apply Subtype.ext
  refine Prod.ext rfl ?_
  funext i j k
  by_cases a : i ≤ j ∧ j ≤ k
  · let b := offset207 q u
    let r := q.val.2 (f i) (f j) (f k) + b (f i) (f j) +
      ac₀ (q.val.1 (f i) (f j)) (b (f j) (f k)) - b (f i) (f k)
    change (if f i ≤ f j ∧ f j ≤ f k then r else 0) = (if i ≤ j ∧ j ≤ k then r else 0)
    rw [if_pos a,if_pos (And.intro (f.monotone a.1) (f.monotone a.2))]
  have h : j ≤ i ∨ k ≤ j :=
    or_iff_not_imp_left.mpr fun l => le_of_not_ge (fun r => a ⟨le_of_not_ge l,r⟩)
  exact ((pull₄ f (move207 q u)).property.2.1 i j k h).trans
    ((move207 (pull₄ f q) (fun i => u (f i))).property.2.1 i j k h).symm

def small207 (q : D₂ n) : Prop := ∀ i j, q.val.1 i j = s₀ (par₀ (q.val.1 i j))

theorem selectedV7207Stationary (q : D₂ n) (u : J n → Fin 2)
    (h : (∀ i, u i = 0) ∨ small207 q) : move207 q u = q := by
  have z (i j : J n) : offset207 q u i j = 0 := by
    rw [offset207]
    rcases h with a|a
    · rw [a,if_pos rfl]
    split
    · rfl
    unfold adjust207
    rw [← a i j,sub_self]
    rfl
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    change q.val.1 i j + D₀ (offset207 q u i j) = _
    rw [z,map_zero,add_zero]
  funext i j k
  by_cases a : i ≤ j ∧ j ≤ k
  · change (if i ≤ j ∧ j ≤ k then q.val.2 i j k + offset207 q u i j +
      ac₀ (q.val.1 i j) (offset207 q u j k) - offset207 q u i k else 0) = _
    rw [if_pos a,z,z,z,selectedV7120Act]
    split <;> simp
  have l : j ≤ i ∨ k ≤ j :=
    or_iff_not_imp_left.mpr fun v => le_of_not_ge (fun r => a ⟨le_of_not_ge v,r⟩)
  exact ((move207 q u).property.2.1 _ _ _ l).trans (q.property.2.1 _ _ _ l).symm

def normal207 (q : D₂ n) := move207 q (fun _ => 1)

theorem selectedV7207Small (q : D₂ n) : small207 (normal207 q) := by
  intro i j
  have e : (normal207 q).val.1 i j = s₀ (par₀ (q.val.1 i j)) := selectedV7207Adjust _
  rw [e,(selectedV7120SectionLaw _ false).1]

def core207 : (N₂).Subcomplex where
  obj _ := {q | small207 q}
  map f _ h := fun i j => h (f.unop.toOrderHom i) (f.unop.toOrderHom j)

def retract207 : N₂ ⟶ core207.toSSet where
  app _ := TypeCat.ofHom fun q => ⟨normal207 q,selectedV7207Small q⟩
  naturality _ _ f := by
    apply ConcreteCategory.hom_ext
    intro q
    exact Subtype.ext (selectedV7207Natural q (fun _ => 1) f.unop.toOrderHom).symm

def slide207 : N₂ ⊗ T₁ ⟶ N₂ where
  app _ := TypeCat.ofHom fun x => move207 x.1 (idx x.2)
  naturality _ _ f := by
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7207Natural x.1 (idx x.2) f.unop.toOrderHom).symm

theorem selectedV7207Retract :
    core207.ι ≫ retract207 = 𝟙 _ ∧
    SSet.ι₀ ≫ slide207 = 𝟙 N₂ ∧ SSet.ι₁ ≫ slide207 = retract207 ≫ core207.ι := by
  refine ⟨?_,?_,rfl⟩
  · apply NatTrans.ext
    funext i
    apply ConcreteCategory.hom_ext
    intro q
    exact Subtype.ext (selectedV7207Stationary q.val _ (.inr q.property))
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro q
  exact selectedV7207Stationary q (fun _ => 0) (.inl fun _ => rfl)

/-! The obstruction is the actual twist in the tetrahedron equation. -/
def flag207 (x y : Bool) (a : M₂) := t₀ x y + v₀ (d₈ a)

theorem selectedV7207Flag (x y : Bool) (a : M₂) :
    SelectedV7120Triangle (s₀ x) (s₀ y) (s₀ (xor x y)) (flag207 x y a) := by
  have z := (selectedV7120Kernel (v₀ (d₈ a))).mpr rfl
  rw [SelectedV7120Triangle,flag207,map_add,z,add_zero]
  exact (selectedV7120SectionLaw x y).2

theorem selectedV7207Unique (x y : Bool) (r : P₂)
    (h : SelectedV7120Triangle (s₀ x) (s₀ y) (s₀ (xor x y)) r) :
    flag207 x y (a₀ (r - t₀ x y).2) = r := by
  unfold SelectedV7120Triangle at h
  have e : D₀ (r - t₀ x y) = 0 := by
    rw [map_sub]
    exact sub_eq_zero.mpr (add_left_cancel (h.symm.trans (selectedV7120SectionLaw x y).2))
  rw [flag207,selectedV7138Retract,← (selectedV7120Kernel _).mp e]
  abel

theorem selectedV7207Twist (x y z : Bool) (a b c d : M₂) :
    SelectedV7120Tetra (s₀ x) (flag207 x y a) (flag207 (xor x y) z b)
      (flag207 y z c) (flag207 x (xor y z) d) ↔
      a + b = action206 (p₀ x) c + d + standard207 (p₀ x) (p₀ y) (p₀ z) := by
  have vadd (i j : ℤ) : v₀ (i+j) = v₀ i + v₀ j := by
    apply Prod.ext <;> simp [selectedV7120Vector,add_comm]
  have vsub (i j : ℤ) : v₀ (i-j) = v₀ i - v₀ j := by
    apply Prod.ext <;> simp [selectedV7120Vector] <;> omega
  have zero (w : M₂) : v₀ (d₈ w) = 0 ↔ w = 0 := by
    constructor
    · exact fun e => selectedV7205Kernel _ (congrArg Prod.snd e)
    rintro rfl
    rw [map_zero]
    simp [selectedV7120Vector]
  unfold SelectedV7120Tetra
  rw [← sub_eq_zero,← sub_eq_zero (a := a+b),← zero]
  apply iff_of_eq
  apply congrArg (fun w : P₂ => w = 0)
  simp only [flag207,(selectedV7120Action _ 0 _ _).2.2,selectedV7120SignLaw,
    map_sub,map_add,selectedV7207Action,standard207,selectedV7207Bit,selectedV7138Retract,vadd,vsub]
  have e := selectedV7120Transgression x y z
  rw [← e]
  abel

/-- Flat parity transport along the ordered edges of a simplex. -/
abbrev Bar207 (n : ℕ) := {e : J n → J n → Bool //
  (∀ i j, j ≤ i → e i j = false) ∧
  ∀ i j k, i ≤ j → j ≤ k → e i k = xor (e i j) (e j k)}

def base207 (q : D₂ n) : Bar207 n :=
  ⟨fun i j => par₀ (q.val.1 i j),fun i j h => by rw [q.property.1 i j h]; rfl,
    fun i j k a b => selectedV7123LoopProduct _ _ _ _ (q.property.2.2.1 i j k a b)⟩

def transport207 (e : Bar207 n) (i j : J n) : L₁ := p₀ (e.val i j)

def Field207 (k : C3₇) (e : Bar207 n) (b : J n → J n → J n → M₂) : Prop :=
  (∀ i j l, j ≤ i ∨ l ≤ j → b i j l = 0) ∧
  ∀ i j l r, i ≤ j → j ≤ l → l ≤ r →
    b i j l + b i l r = action206 (transport207 e i j) (b j l r) + b i j r +
      k (transport207 e i j) (transport207 e j l) (transport207 e l r)

abbrev Packed207 (k : C3₇) (n : ℕ) :=
  {p : Bar207 n × (J n → J n → J n → M₂) // Field207 k p.1 p.2}

def unpack207 (e : Bar207 n) (b : J n → J n → J n → M₂) (h : Field207 standard207 e b) :
    D₂ n := by
  refine ⟨(fun i j => s₀ (e.val i j),
    fun i j k => flag207 (e.val i j) (e.val j k) (b i j k)),?_,?_,?_,?_⟩
  · intro i j a
    rw [e.property.1 _ _ a]
    rfl
  · intro i j k a
    dsimp only
    rw [h.1 _ _ _ a,flag207,map_zero]
    rcases a with a|a
    · rw [e.property.1 _ _ a]
      simp [selectedV7120Vector,selectedV7120Carry]
    rw [e.property.1 _ _ a]
    simp [selectedV7120Vector,selectedV7120Carry]
  · intro i j k a c
    dsimp only
    rw [e.property.2 i j k a c]
    exact selectedV7207Flag _ _ _
  intro i j k l a c d
  dsimp only
  rw [e.property.2 i j k a c,e.property.2 j k l c d,selectedV7207Twist]
  exact h.2 i j k l a c d

def value207 (q : D₂ n) (i j k : J n) :=
  a₀ (q.val.2 i j k - t₀ ((base207 q).val i j) ((base207 q).val j k)).2

theorem selectedV7207Face (q : D₂ n) (h : small207 q)
    (i j k : J n) (a : i ≤ j) (c : j ≤ k) :
    flag207 ((base207 q).val i j) ((base207 q).val j k) (value207 q i j k) = q.val.2 i j k := by
  have e := q.property.2.2.1 i j k a c
  apply selectedV7207Unique
  rw [← (base207 q).property.2 _ _ _ a c]
  exact (show SelectedV7120Triangle (s₀ (par₀ (q.val.1 i j))) (s₀ (par₀ (q.val.1 j k)))
    (s₀ (par₀ (q.val.1 i k))) (q.val.2 i j k) from by rw [← h,← h,← h]; exact e)

theorem selectedV7207Field (q : D₂ n) (h : small207 q) :
    Field207 standard207 (base207 q) (value207 q) := by
  constructor
  · intro i j k a
    rw [value207,q.property.2.1 i j k a]
    rcases a with a|a
    · rw [(base207 q).property.1 i j a]
      simp [selectedV7120Carry]
    rw [(base207 q).property.1 j k a]
    simp [selectedV7120Carry]
  intro i j k l a b c
  unfold transport207
  rw [← selectedV7207Twist,← (base207 q).property.2 i j k a b,
    ← (base207 q).property.2 j k l b c,
    selectedV7207Face q h i j k a b,selectedV7207Face q h i k l (le_trans a b) c,
    selectedV7207Face q h j k l b c,selectedV7207Face q h i j l a (le_trans b c)]
  have e : s₀ ((base207 q).val i j) = q.val.1 i j := (h _ _).symm
  rw [e]
  exact q.property.2.2.2 i j k l a b c

abbrev Core₇ (n : ℕ) := {q : D₂ n // small207 q}
def pack207 (q : Core₇ n) : Packed207 standard207 n :=
  ⟨(base207 q.val,value207 q.val),selectedV7207Field q.val q.property⟩

def decode207 (p : Packed207 standard207 n) : Core₇ n :=
  ⟨unpack207 p.val.1 p.val.2 p.property,fun i j =>
    congrArg s₀ (selectedV7120SectionLaw (p.val.1.val i j) false).1.symm⟩

theorem selectedV7207Restore (q : Core₇ n) : decode207 (pack207 q) = q := by
  apply Subtype.ext
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    exact (q.property i j).symm
  funext i j k
  by_cases h : i ≤ j ∧ j ≤ k
  · exact selectedV7207Face q.val q.property _ _ _ h.1 h.2
  have z : j ≤ i ∨ k ≤ j :=
    or_iff_not_imp_left.mpr fun a => le_of_not_ge (fun b => h ⟨le_of_not_ge a,b⟩)
  exact ((decode207 (pack207 q)).val.property.2.1 i j k z).trans
    (q.val.property.2.1 _ _ _ z).symm

theorem selectedV7207Recover (p : Packed207 standard207 n) : pack207 (decode207 p) = p := by
  have e : base207 (decode207 p).val = p.val.1 := by
    apply Subtype.ext
    funext i j
    exact (selectedV7120SectionLaw (p.val.1.val i j) false).1
  apply Subtype.ext
  apply Prod.ext e
  funext i j k
  change value207 (decode207 p).val i j k = p.val.2 i j k
  rw [value207,e]
  change a₀ (flag207 (p.val.1.val i j) (p.val.1.val j k) (p.val.2 i j k) -
    t₀ (p.val.1.val i j) (p.val.1.val j k)).2 = _
  rw [flag207,add_sub_cancel_left]
  exact selectedV7205Recover _

def coordinates207 (n : ℕ) : Core₇ n ≃ Packed207 standard207 n :=
  ⟨pack207,decode207,selectedV7207Restore,selectedV7207Recover⟩

theorem selectedV7207Coordinates (q : D₂ n) (f : J m →o J n) :
    normal207 (pull₄ f q) = pull₄ f (normal207 q) ∧
    (∀ i j, transport207 (base207 (pull₄ f q)) i j = transport207 (base207 q) (f i) (f j)) ∧
    ∀ i j k, value207 (pull₄ f q) i j k = value207 q (f i) (f j) (f k) :=
  ⟨(selectedV7207Natural q (fun _ => 1) f).symm,fun _ _ => rfl,fun _ _ _ => rfl⟩

/-! Compare with the split model, keeping the very same local system. -/
theorem selectedV7207Split (e : Bar207 n) : Field207 0 e (fun _ _ _ => 0) :=
  ⟨fun _ _ _ _ => rfl,by intro i j k l a b c; simp⟩

theorem selectedV7207NoGlobal (k : cycles207) :
    (∃ b : C2₇, ∀ x y z, b x y + b (x*y) z =
      action206 x (b y z) + b x (y*z) + k.val x y z) ↔ cls207 k = 0 := by
  have z : cls207 (0 : cycles207) = 0 := rfl
  rw [← z,selectedV7207Equal,AddSubgroup.coe_zero,sub_zero]
  constructor
  · rintro ⟨b,h⟩
    refine ⟨-b,?_⟩
    funext x y z
    simp only [delta207,Pi.neg_apply,map_neg]
    calc
      _ = b x y + b (x*y) z - (action206 x (b y z) + b x (y*z)) := by abel
      _ = _ := by rw [h,add_sub_cancel_left]
  rintro ⟨b,e⟩
  refine ⟨-b,?_⟩
  intro x y z
  rw [← e]
  simp only [delta207,map_neg,Pi.neg_apply]
  abel

theorem selectedV7207NoSplit :
    ¬ ∃ b : C2₇, ∀ x y z, b x y + b (x*y) z =
      action206 x (b y z) + b x (y*z) + standard207 x y z :=
  fun e => selectedV7207Order.1 ((selectedV7207NoGlobal generator207).mp e)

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
#print axioms selectedV7207Adjust
#print axioms selectedV7207Offset
#print axioms selectedV7207Natural
#print axioms selectedV7207Stationary
#print axioms selectedV7207Small
#print axioms selectedV7207Retract
#print axioms selectedV7207Flag
#print axioms selectedV7207Unique
#print axioms selectedV7207Twist
#print axioms selectedV7207Face
#print axioms selectedV7207Field
#print axioms selectedV7207Restore
#print axioms selectedV7207Recover
#print axioms selectedV7207Coordinates
#print axioms selectedV7207Split
#print axioms selectedV7207NoGlobal
#print axioms selectedV7207NoSplit
end
end KUOS.Architecture.QiC60KanV7207
