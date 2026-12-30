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
    apply Prod.ext <;> simp [selectedV7120Vector]
    omega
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
  ⟨fun i j => par₀ (q.val.1 i j),fun i j h => by dsimp only; rw [q.property.1 i j h]; rfl,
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
    dsimp only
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

/-! Realizing the moving basepoint. A fixed grid gives continuity.
The comparisons only use the positive support, never a continuous
choice of that support. -/
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "R₇" => selectedV7143Simplex
local notation "M₇" => _root_.stdSimplex.map
local notation "D₈" => selectedV7128Face
local notation "J₈" => stdSimplexHomeomorphUnitInterval
local notation "sp₀" => selectedV7120Sphere
local notation "B₀" => selectedV7124Base
local notation "P₆" => (fun n => SSet.PtSimplex N₂ n point177)

def sheet207 (G : Grid205 n) (Y : S₂ n → I → S₂ G.d) :=
  ∀ x (t : I), law205 G x (fun _ => t.val) (Y x t)

theorem selectedV7207Sheet (n : ℕ) :
    ∃ (G : Grid205 n) (Y : S₂ n → I → S₂ G.d), sheet207 G Y := by
  obtain ⟨G,h⟩ := selectedV7205Grid 1 n
  have e (x : S₂ n) (t : I) : ∃ y, law205 G x (fun _ => t.val) y := by
    apply h
    intro i
    rw [abs_of_nonneg t.property.1,Nat.cast_one]
    exact t.property.2
  choose Y w using e
  exact ⟨G,Y,w⟩

theorem selectedV7207Continuous {G : Grid205 n} {Y : S₂ n → I → S₂ G.d} (h : sheet207 G Y) :
    Continuous (fun w : S₂ n × I => Y w.1 w.2) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro j
  have e : (fun w : S₂ n × I => (Y w.1 w.2).val j) =
      fun w => weight205 w.1 (G.row j) w.2.val (G.key j) :=
    funext fun w => (h w.1 w.2).2.1 j
  rw [e]
  have cx (i : J n) : Continuous (fun w : S₂ n × I => w.1.val i) :=
    (continuous_apply i).comp (continuous_subtype_val.comp continuous_fst)
  have cp : Continuous (fun w : S₂ n × I => pre205 w.1 (G.row j)) :=
    continuous_finset_sum _ fun i _ => cx i
  have cl : Continuous (fun w : S₂ n × I => w.2.val) := continuous_subtype_val.comp continuous_snd
  have cc (F : S₂ n × I → ℝ) (c : Continuous F) :
      Continuous (fun w => clip205 w.2.val (G.key j) (F w)) :=
    (continuous_const.max ((c.add cl).sub continuous_const)).sub
      (continuous_const.max ((c.add cl).sub continuous_const))
  exact (cc _ (cp.add (cx (G.row j)))).sub (cc _ cp)



def lifted207 (g : ℤ) (q : D₂ n) (G : Grid205 n) :=
  gauge206 (pull₄ G.row q) (fun i => -g * G.key i)

theorem selectedV7207Real (f : J m →o J n) (q : D₂ n) (g : ℤ)
    (G : Grid205 m) (H : Grid205 n) (x : S₂ m) (t : I)
    (y : S₂ G.d) (v : S₂ H.d)
    (h : law205 G x (fun _ => t.val) y)
    (w : law205 H (M₇ f x) (fun _ => t.val) v) :
    R₇ N₂ (lifted207 g (pull₄ f q) G) y = R₇ N₂ (lifted207 g q H) v := by
  have r : law205 G x (fun _ => t.val + ((0 : ℤ) : ℝ)) y := by simpa using h
  obtain ⟨u,p,uy,pv,pos,lab⟩ := selectedV7205Delete f G H x (fun _ => t.val)
    (fun _ => 0) y v r w
  have e : pull₄ u.toOrderHom (lifted207 g (pull₄ f q) G) =
      pull₄ p (lifted207 g q H) := by
    rw [lifted207,lifted207,selectedV7206Gauge,selectedV7206Gauge]
    have a : (f.comp G.row).comp u.toOrderHom = H.row.comp p :=
      DFunLike.ext _ _ fun i => (pos i).symm
    have b : (fun i => -g * G.key (u i)) = fun i => -g * H.key (p i) := by
      funext i
      rw [lab,add_zero]
    change gauge206 (pull₄ ((f.comp G.row).comp u.toOrderHom) q) (fun i => -g * G.key (u i)) =
      gauge206 (pull₄ (H.row.comp p) q) (fun i => -g * H.key (p i))
    rw [a,b]
  calc
    _ = R₇ N₂ (pull₄ u.toOrderHom (lifted207 g (pull₄ f q) G)) y :=
      ((selectedV7143Unit N₂ u _ y).trans (congrArg (R₇ N₂ _) uy)).symm
    _ = _ := by
      rw [e]
      exact (selectedV7143Unit N₂ (SimplexCategory.Hom.mk p) _ y).trans
        (congrArg (R₇ N₂ _) pv)

theorem selectedV7207End (q : D₂ n) (g k : ℤ) (x : S₂ n)
    (G : Grid205 n) (y : S₂ G.d) (h : law205 G x (fun _ => (k : ℝ)) y) :
    R₇ N₂ (lifted207 g q G) y = R₇ N₂ (selectedV7125Turn (-g*k) q) x := by
  obtain ⟨u,uy,live,_⟩ := selectedV7205Support y
  have z (i : J G.d) : G.key (u i) = k := by
    have e := h.2.1 (u i)
    have nz : weight205 x (G.row (u i)) 0 (G.key (u i)-k) ≠ 0 := by
      rw [← selectedV7205Translate _ _ _ _ k,zero_add,sub_add_cancel]
      exact fun a => live i (e.trans a)
    obtain ⟨j,hj⟩ := selectedV7205Range _ _ _ 0 (by norm_num) _ nz
    unfold key205 at hj
    omega
  have e : pull₄ u.toOrderHom (lifted207 g q G) =
      pull₄ u.toOrderHom (pull₄ G.row (selectedV7125Turn (-g*k) q)) := by
    rw [lifted207,selectedV7206Gauge]
    have w : (fun i => -g * G.key (u.toOrderHom i)) = fun _ : J G.d => -g*k :=
      funext fun i => congrArg (fun a => -g*a) (z i)
    rw [w,selectedV7206Constant]
    rfl
  have a (r : D₂ G.d) : R₇ N₂ (pull₄ u.toOrderHom r) y = R₇ N₂ r y :=
    (selectedV7143Unit N₂ u r y).trans (congrArg (R₇ N₂ r) uy)
  rw [← a (lifted207 g q G),e,a]
  exact (selectedV7143Unit N₂ (SimplexCategory.Hom.mk G.row) _ y).trans
    (congrArg (R₇ N₂ _) h.1)

def tiny207 : Grid205 0 where
  d := 1
  row := OrderHom.const _ 0
  key i := i.val
  ordered i j h _ := Int.ofNat_le.mpr (show i.val ≤ j.val from h)
  reflect i j h := by
    rcases h with a|a
    · exact False.elim (lt_irrefl _ a)
    have v : (i.val : ℤ) ≤ j.val := a.2
    exact (show i.val ≤ j.val from Int.ofNat_le.mp v)

theorem selectedV7207UnitMass (x : S₂ 0) (t : I) (k : ℤ) :
    weight205 x 0 t.val k =
      (if k = 0 then 1-t.val else 0) + (if k = 1 then t.val else 0) := by
  have a : x.val 0 = 1 := by simpa using x.property.2
  have b : pre205 x 0 = 0 := by simp [pre205]
  have l := t.property.1
  have r := t.property.2
  rw [weight205,a,b,zero_add]
  by_cases h : k = 0
  · subst k
    norm_num [clip205,max_def]
    split_ifs <;> linarith
  by_cases e : k = 1
  · subst k
    norm_num [clip205,max_def]
    split_ifs <;> linarith
  rw [if_neg h,if_neg e]
  have u : (k : ℝ) ≤ -1 ∨ 2 ≤ (k : ℝ) := by
    rcases show k ≤ -1 ∨ 2 ≤ k by omega with h|h
    · left; exact_mod_cast h
    right; exact_mod_cast h
  rcases u with u|u <;> simp only [clip205,max_def] <;> split_ifs <;> linarith

theorem selectedV7207Tiny (x : S₂ 0) (t : I) :
    law205 tiny207 x (fun _ => t.val) ((J₈).symm t) := by
  have one (a : S₂ 0) : a.val 0 = 1 := by simpa using a.property.2
  refine ⟨?_,?_,?_⟩
  · apply Subtype.ext
    funext i
    fin_cases i
    exact (one _).trans (one _).symm
  · intro i
    change ((J₈).symm t).val i = weight205 x 0 t.val (i.val : ℤ)
    rw [selectedV7207UnitMass]
    fin_cases i
    · change 1 - t.val = (if (0 : ℤ) = 0 then 1-t.val else 0) +
        (if (0 : ℤ) = 1 then t.val else 0)
      simp
    change t.val = (if (1 : ℤ) = 0 then 1-t.val else 0) +
      (if (1 : ℤ) = 1 then t.val else 0)
    simp
  intro i k
  have e : i = 0 := by omega
  subst i
  change (∑ j : Fin 2, if (0 : Fin 1) = 0 ∧ (j.val : ℤ) = k then
    ((J₈).symm t).val j else 0) = weight205 x 0 t.val k
  rw [Fin.sum_univ_two,selectedV7207UnitMass]
  change (if (0 : Fin 1) = 0 ∧ (0 : ℤ) = k then 1-t.val else 0) +
    (if (0 : Fin 1) = 0 ∧ (1 : ℤ) = k then t.val else 0) = _
  simp [eq_comm]

theorem selectedV7207TinyEdge (g : ℤ) : lifted207 g (B₀ 0) tiny207 = edge206 g := by
  have e : (fun i : J 1 => -g * (i.val : ℤ)) = time206 g := by
    funext i
    fin_cases i <;> simp [time206]
  change gauge206 (B₀ 1) (fun i : J 1 => -g * (i.val : ℤ)) = _
  rw [e]
  rfl

theorem selectedV7207Rim (g z : ℤ) (i : Fin 3) (x : S₂ 1) (t : I)
    (G : Grid205 2) (y : S₂ G.d) (h : law205 G (D₈ i x) (fun _ => t.val) y) :
    R₇ N₂ (lifted207 g (sp₀ z) G) y = R₇ N₂ (edge206 g) ((J₈).symm t) := by
  obtain ⟨H,Y,w⟩ := selectedV7207Sheet 1
  let f := (SimplexCategory.δ i).toOrderHom
  have a : pull₄ f (sp₀ z) = B₀ 1 := selectedV7124SphereFaces z i
  have r := selectedV7207Real f (sp₀ z) g H G x t _ y (w x t) h
  rw [a] at r
  let j := OrderHom.const (J 1) (0 : J 0)
  have s := selectedV7207Real j (B₀ 0) g H tiny207 x t _ _ (w x t) (selectedV7207Tiny _ t)
  rw [selectedV7207TinyEdge] at s
  exact r.symm.trans s

open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7139
local notation "T₈" => (I × I)
local notation "e₈" => selectedV7138Eval
local notation "w₀" => selectedV7130Sphere
local notation "b₉" => selectedV7139Boundary
local notation "r₈" => selectedV7128Cone
local notation "V₅" => _root_.stdSimplex.vertex
local notation "cl₀" => selectedV7128Class
local notation "E₁" => HomotopyGroup.pi1MulEquivFundamentalGroup

def curve207 (f : P₆ 1) : Path o₀ o₀ :=
  selectedV7128Path (X := X₀) (x := base177) (selectedV7124Unit f)

def lineClass207 (p : Path o₀ o₀) : L₁ := (E₁).symm (cl₀ p)

theorem selectedV7207Curve (f : P₆ 1) (t : I) :
    R₇ N₂ (edge206 (selectedV7124Edge f)) ((J₈).symm t) = curve207 f t := by
  rw [selectedV7206Edge]
  rfl

def disk207 : C(T₈,S₂ 2) :=
  ⟨fun x => r₈ ((J₈).symm x.1) x.2,by
    apply Continuous.subtype_mk
    change Continuous (fun x : T₈ => (1-x.2.val) • (V₅ (0 : J 2) : S₂ 2).val +
      x.2.val • (D₈ (0 : Fin 3) ((J₈).symm x.1)).val)
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_snd)).smul
      continuous_const).add ((continuous_subtype_val.comp continuous_snd).smul
        (continuous_subtype_val.comp ((D₈ _).continuous.comp
          ((J₈).symm.continuous.comp continuous_fst))))⟩

theorem selectedV7207Disk (x : T₈) (h : x ∈ b₉) :
    ∃ i : Fin 3, ∃ y : S₂ 1, disk207 x = D₈ i y := by
  change ∃ i : Fin 3, ∃ y : S₂ 1, r₈ ((J₈).symm x.1) x.2 = D₈ i y
  rcases h with (h|h)|(h|h)
  · rw [h,← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
    refine ⟨(1 : Fin 2).succ,r₈ (V₅ 0) x.2,?_⟩
    rw [← selectedV7128Natural,selectedV7128Vertex]
    rfl
  · rw [h,← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    refine ⟨(0 : Fin 2).succ,r₈ (V₅ 0) x.2,?_⟩
    rw [← selectedV7128Natural,selectedV7128Vertex]
    rfl
  · refine ⟨1,V₅ 0,?_⟩
    rw [h,(selectedV7128Ends _).1,selectedV7128Vertex]
    rfl
  exact ⟨0,(J₈).symm x.1,by rw [h,(selectedV7128Ends _).2]⟩

theorem selectedV7207Sphere (z : ℤ) (x : T₈) :
    R₇ N₂ (sp₀ z) (disk207 x) = e₈ (w₀ z) x := by
  have e := selectedV7124ReadSphere z
  exact congrArg (fun q : D₂ 2 => R₇ N₂ q (disk207 x)) e.symm

def sphere207 (a : M₂) := e₈ (w₀ (d₈ a))

theorem selectedV7207Motion (f : P₆ 1) (a : M₂) :
    ∃ H : C(T₈ × I,X₀), (∀ x, H (x,0) = sphere207 a x) ∧
      (∀ x, H (x,1) = sphere207 (action206 (real206 1 f) a) x) ∧
      ∀ x ∈ b₉, ∀ t, H (x,t) = curve207 f t := by
  let g := selectedV7124Edge f
  let z := d₈ a
  obtain ⟨G,Y,h⟩ := selectedV7207Sheet 2
  let H := R₇ N₂ (lifted207 g (sp₀ z) G)
  refine ⟨⟨fun w => H (Y (disk207 w.1) w.2),H.continuous.comp
    ((selectedV7207Continuous h).comp ((disk207.continuous.comp continuous_fst).prodMk
      continuous_snd))⟩,?_,?_,?_⟩
  · intro x
    have l := selectedV7207End (sp₀ z) g 0 (disk207 x) G (Y (disk207 x) 0)
      (by rw [Int.cast_zero]; exact h _ 0)
    rw [mul_zero] at l
    exact l.trans (selectedV7207Sphere z x)
  · intro x
    have l := selectedV7207End (sp₀ z) g 1 (disk207 x) G (Y (disk207 x) 1)
      (by rw [Int.cast_one]; exact h _ 1)
    have e : par₀ (-g) = par₀ g := by
      simp only [selectedV7120Parity,decide_eq_decide]
      omega
    have m : selectedV7125Turn (-g) (sp₀ z) = sp₀ (sig₀ (par₀ (-g)) z) :=
      selectedV7125Monodromy (-g) z
    rw [mul_one,m,e,selectedV7207Sphere] at l
    have r : d₈ (action206 (real206 1 f) a) = sig₀ (par₀ g) z := by
      have q := selectedV7206Transport f (d₈ a)
      rw [selectedV7205Recover] at q
      rw [q,selectedV7138Retract]
    rw [sphere207,r]
    exact l
  intro x hx t
  obtain ⟨i,u,e⟩ := selectedV7207Disk x hx
  change H (Y (disk207 x) t) = _
  rw [e]
  exact (selectedV7207Rim g z i u t G _ (h _ _)).trans (selectedV7207Curve f t)

/-! A path-dependent collar on the square. At radial coordinate 1 the
boundary follows the full path. The radial parameter never vanishes. -/
def radius207 (x : T₈) : ℝ := max (abs (2*x.1.val-1)) (abs (2*x.2.val-1))
def scale207 (t : I) (x : T₈) : ℝ := max ((1+t.val)/2) (radius207 x)

theorem selectedV7207Scale (t : I) (x : T₈) :
    1/2 ≤ scale207 t x ∧ scale207 t x ≤ 1 ∧ radius207 x ≤ scale207 t x := by
  refine ⟨le_trans ?_ (le_max_left _ _),max_le ?_ (max_le ?_ ?_),le_max_right _ _⟩
  · linarith [t.property.1]
  · linarith [t.property.2]
  · rw [abs_le]; constructor <;> linarith [x.1.property.1,x.1.property.2]
  rw [abs_le]; constructor <;> linarith [x.2.property.1,x.2.property.2]

theorem selectedV7207Radius (x : T₈) (h : x ∈ b₉) : radius207 x = 1 := by
  apply le_antisymm ((selectedV7207Scale 0 x).2.2.trans (selectedV7207Scale 0 x).2.1)
  unfold radius207
  rcases h with (e|e)|(e|e)
  · apply le_trans _ (le_max_left _ _)
    rw [e]
    norm_num
  · apply le_trans _ (le_max_left _ _)
    rw [e]
    norm_num
  · apply le_trans _ (le_max_right _ _)
    rw [e]
    norm_num
  apply le_trans _ (le_max_right _ _)
  rw [e]
  norm_num

def stretch207 (a : I) (r : ℝ) (p : 1/2 ≤ r) (h : (abs (2*a.val-1)) ≤ r) : I :=
  ⟨(1+(2*a.val-1)/r)/2,by
    have z : 0 < r := by linarith
    have v := abs_le.mp h
    have u := (div_le_iff₀ z).mpr (show 2*a.val-1 ≤ 1*r by linarith)
    have l := (le_div_iff₀ z).mpr (show (-1)*r ≤ 2*a.val-1 by linarith)
    constructor <;> linarith⟩

theorem selectedV7207Stretch (a : I) (r : ℝ) (p : 1/2 ≤ r) (h : (abs (2*a.val-1)) ≤ r)
    (e : (abs (2*a.val-1)) = r) :
    stretch207 a r p h = 0 ∨ stretch207 a r p h = 1 := by
  have z : r ≠ 0 := by linarith
  rcases le_total 0 (2*a.val-1) with k|k
  · rw [abs_of_nonneg k] at e
    right
    apply Subtype.ext
    change (1+(2*a.val-1)/r)/2 = 1
    rw [e,div_self z]
    norm_num
  rw [abs_of_nonpos k] at e
  left
  apply Subtype.ext
  change (1+(2*a.val-1)/r)/2 = 0
  rw [show 2*a.val-1 = -r by linarith,neg_div,div_self z]
  norm_num

def zoom207 (t : I) (x : T₈) : T₈ :=
  (stretch207 x.1 _ (selectedV7207Scale t x).1
    ((le_max_left _ _).trans (selectedV7207Scale t x).2.2),
   stretch207 x.2 _ (selectedV7207Scale t x).1
    ((le_max_right _ _).trans (selectedV7207Scale t x).2.2))

def clock207 (t : I) (x : T₈) : I :=
  ⟨2*scale207 t x-1,by
    obtain ⟨a,b,_⟩ := selectedV7207Scale t x
    constructor <;> linarith⟩

theorem selectedV7207Outside (t : I) (x : T₈) (h : (1+t.val)/2 ≤ radius207 x) :
    zoom207 t x ∈ b₉ := by
  have e : scale207 t x = radius207 x := max_eq_right h
  rcases le_total (abs (2*x.1.val-1)) (abs (2*x.2.val-1)) with l|l
  · right
    exact selectedV7207Stretch x.2 _ (selectedV7207Scale t x).1
      ((le_max_right _ _).trans (selectedV7207Scale t x).2.2) (e.trans (max_eq_right l)).symm
  left
  exact selectedV7207Stretch x.1 _ (selectedV7207Scale t x).1
    ((le_max_left _ _).trans (selectedV7207Scale t x).2.2) (e.trans (max_eq_left l)).symm

theorem selectedV7207Inside (t : I) (x : T₈) (h : radius207 x ≤ (1+t.val)/2) :
    clock207 t x = t := by
  apply Subtype.ext
  change 2*scale207 t x-1 = t.val
  rw [scale207,max_eq_left h]
  ring

theorem selectedV7207Border (t : I) (x : T₈) (h : x ∈ b₉) : clock207 t x = 1 := by
  apply Subtype.ext
  change 2*scale207 t x-1 = 1
  rw [scale207,selectedV7207Radius x h,max_eq_right (by linarith [t.property.2])]
  norm_num

theorem selectedV7207Zoom (x : T₈) : zoom207 1 x = x ∧ clock207 1 x = 1 := by
  have e : radius207 x ≤ (1+(1 : I).val)/2 := by
    have u := (selectedV7207Scale 1 x).2.2.trans (selectedV7207Scale 1 x).2.1
    change radius207 x ≤ (1+(1 : ℝ))/2
    linarith
  have z : scale207 1 x = 1 := (max_eq_left e).trans (by norm_num)
  refine ⟨?_,selectedV7207Inside _ _ e⟩
  apply Prod.ext <;> apply Subtype.ext <;> dsimp only [zoom207,stretch207] <;> rw [z] <;> ring

theorem selectedV7207Radial : Continuous radius207 := by
  unfold radius207
  fun_prop

theorem selectedV7207ZoomClock :
    Continuous (fun p : I × T₈ => zoom207 p.1 p.2) ∧
    Continuous (fun p : I × T₈ => clock207 p.1 p.2) := by
  have c : Continuous (fun p : I × T₈ => scale207 p.1 p.2) := by
    unfold scale207
    exact (((continuous_const.add (continuous_subtype_val.comp continuous_fst)).div_const _).max
      (selectedV7207Radial.comp continuous_snd))
  have nz (p : I × T₈) : scale207 p.1 p.2 ≠ 0 := by linarith [(selectedV7207Scale p.1 p.2).1]
  constructor
  · apply Continuous.prodMk <;> apply Continuous.subtype_mk
    · exact (continuous_const.add (((continuous_const.mul (continuous_subtype_val.comp
        (continuous_fst.comp continuous_snd))).sub continuous_const).div c nz)).div_const _
    exact (continuous_const.add (((continuous_const.mul (continuous_subtype_val.comp
      (continuous_snd.comp continuous_snd))).sub continuous_const).div c nz)).div_const _
  exact Continuous.subtype_mk ((continuous_const.mul c).sub continuous_const) _

abbrev rim207 (y : X₀) (F : C(T₈,X₀)) := ∀ x ∈ b₉, F x = y

section
variable {y z v : X₀} (p : Path y z) (F : C(T₈,X₀)) (h : rim207 y F)
include p h in
theorem selectedV7207Seam (x : T₈) (e : radius207 x = (1+(0 : I).val)/2) :
    F (zoom207 0 x) = p (clock207 0 x) := by
  rw [h _ (selectedV7207Outside _ _ e.ge),selectedV7207Inside _ _ e.le,Path.source]

def pad207 (p : Path y z) (F : C(T₈,X₀)) (h : rim207 y F) : C(T₈,X₀) :=
  ⟨fun x => if radius207 x ≤ (1+(0 : I).val)/2 then F (zoom207 0 x)
              else p (clock207 0 x),
    Continuous.if_le (F.continuous.comp (selectedV7207ZoomClock.1.comp
      (continuous_const.prodMk continuous_id))) (p.continuous.comp
      (selectedV7207ZoomClock.2.comp (continuous_const.prodMk continuous_id)))
      selectedV7207Radial continuous_const (selectedV7207Seam p F h)⟩

theorem selectedV7207Pad (p : Path y z) (F : C(T₈,X₀)) (h : rim207 y F) :
    rim207 z (pad207 p F h) := by
  intro x hx
  change (if radius207 x ≤ (1+(0 : I).val)/2 then _ else _) = _
  rw [if_neg (by rw [selectedV7207Radius x hx]; norm_num),selectedV7207Border 0 x hx,Path.target]

theorem selectedV7207Trace {G : C(T₈,X₀)} (p : Path y z) (F : C(T₈,X₀)) (h : rim207 y F)
    (H : C(T₈ × I,X₀)) (a : ∀ x, H (x,0) = F x) (b : ∀ x, H (x,1) = G x)
    (w : ∀ x ∈ b₉, ∀ t, H (x,t) = p t) : (pad207 p F h).HomotopicRel G b₉ := by
  refine ⟨{ toFun := fun q => H (zoom207 q.1 q.2,clock207 q.1 q.2)
            continuous_toFun := H.continuous.comp
              (selectedV7207ZoomClock.1.prodMk selectedV7207ZoomClock.2)
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro x
    change H (zoom207 0 x,clock207 0 x) =
      if radius207 x ≤ (1+(0 : I).val)/2 then F (zoom207 0 x) else p (clock207 0 x)
    split
    · rename_i t
      rw [selectedV7207Inside _ _ t,a]
    exact w _ (selectedV7207Outside _ _ (le_of_not_ge (by assumption))) _
  · intro x
    rw [(selectedV7207Zoom x).1,(selectedV7207Zoom x).2,b]
  intro t x hx
  have u : (1+t.val)/2 ≤ radius207 x := by rw [selectedV7207Radius x hx]; linarith [t.property.2]
  exact (w _ (selectedV7207Outside t x u) _).trans
    ((congrArg p (selectedV7207Border t x hx)).trans
      (p.target.trans (selectedV7207Pad p F h x hx).symm))

theorem selectedV7207Respect {p q : Path y z} {F G : C(T₈,X₀)}
    (a : p.Homotopic q) (b : F.HomotopicRel G b₉) (h : rim207 y F) (k : rim207 y G) :
    (pad207 p F h).HomotopicRel (pad207 q G k) b₉ := by
  obtain ⟨U⟩ := a
  obtain ⟨V⟩ := b
  refine ⟨{ toFun := fun r => if radius207 r.2 ≤ (1+(0 : I).val)/2 then
              V (r.1,zoom207 0 r.2) else U (r.1,clock207 0 r.2)
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · refine Continuous.if_le (V.continuous.comp (continuous_fst.prodMk
      (selectedV7207ZoomClock.1.comp (continuous_const.prodMk continuous_snd))))
      (U.continuous.comp (continuous_fst.prodMk
        (selectedV7207ZoomClock.2.comp (continuous_const.prodMk continuous_snd))))
      (selectedV7207Radial.comp continuous_snd) continuous_const ?_
    intro r e
    change radius207 r.2 = (1+(0 : I).val)/2 at e
    exact (V.eq_fst r.1 (selectedV7207Outside 0 r.2 e.ge)).trans
      ((selectedV7207Seam p F h _ e).trans
        (U.prop r.1 _ (.inl (selectedV7207Inside _ _ e.le))).symm)
  · intro x
    rw [V.apply_zero,U.apply_zero]
    rfl
  · intro x
    rw [V.apply_one,U.apply_one]
    rfl
  intro t x hx
  have r : ¬ radius207 x ≤ (1+(0 : I).val)/2 := by rw [selectedV7207Radius x hx]; norm_num
  change (if radius207 x ≤ (1+(0 : I).val)/2 then V (t,zoom207 0 x)
    else U (t,clock207 0 x)) = pad207 p F h x
  rw [if_neg r,selectedV7207Border 0 x hx,selectedV7207Pad p F h x hx]
  exact (U.prop t 1 (.inr rfl)).trans p.target
end

/-! Parametrize the square constructions of v7.138, v7.139 and v7.146
by an arbitrary point of the same realization. -/
local notation "j₇" => { j : Fin 2 // j ≠ Classical.arbitrary (Fin 2) }
abbrev Loop207 (y : X₀) := Path (GenLoop.const : GenLoop j₇ X₀ y) GenLoop.const
abbrev Pi207 (y : X₀) := Additive (HomotopyGroup.Pi 2 X₀ y)
section
variable {y z v : X₀}
def eval207 (γ : Loop207 y) : C(T₈,X₀) :=
  ⟨fun x => γ x.1 (fun _ => x.2),by
    have c : Continuous (fun x : T₈ => fun _ : j₇ => x.2) := continuous_pi fun _ => continuous_snd
    exact continuous_eval.comp ((γ.continuous.comp continuous_fst).prodMk c)⟩
def row207 (f : C(T₈,X₀)) (h : ∀ x ∈ b₉, f x = y) (s : I) : GenLoop j₇ X₀ y :=
  ⟨⟨fun t => f (s,t selectedV7128Index),
    f.continuous.comp (continuous_const.prodMk (continuous_apply _))⟩,by
    rintro t ⟨j,hj⟩
    change f (s,t selectedV7128Index) = _
    rw [selectedV7139Index j]
    exact h _ (.inr hj)⟩

theorem selectedV7207Family {Y : Type} [TopologicalSpace Y] (f : Y → C(T₈,X₀))
    (h : ∀ q, ∀ x ∈ b₉, f q x = y) (s : Y → I) (hs : Continuous s)
    (c : Continuous (fun x : Y × T₈ => f x.1 x.2)) :
    Continuous (fun y => row207 (f y) (h y) (s y)) := by
  apply Continuous.subtype_mk
  apply ContinuousMap.continuous_of_continuous_uncurry
  exact c.comp (continuous_fst.prodMk ((hs.comp continuous_fst).prodMk
    ((continuous_apply selectedV7128Index).comp continuous_snd)))

theorem selectedV7207Represent (f : C(T₈,X₀)) (h : ∀ x ∈ b₉, f x = y) :
    ∃ γ : Loop207 y, eval207 γ = f := by
  refine ⟨⟨⟨row207 f h,
    selectedV7207Family (fun _ : I => f) (fun _ => h) id continuous_id
      (f.continuous.comp continuous_snd)⟩,?_,?_⟩,?_⟩
  · exact GenLoop.ext _ _ fun t => h (0,t selectedV7128Index) (.inl (.inl rfl))
  · exact GenLoop.ext _ _ fun t => h (1,t selectedV7128Index) (.inl (.inr rfl))
  · rfl

theorem selectedV7207Wall (γ : Loop207 y) (x : T₈) (h : x ∈ b₉) : eval207 γ x = y := by
  rcases h with h|h
  · change γ x.1 (fun _ => x.2) = y
    rcases h with e|e
    · rw [e,Path.source]; rfl
    rw [e,Path.target]; rfl
  exact GenLoop.boundary (γ x.1) _ ⟨selectedV7128Index,h⟩

theorem selectedV7207Relative (γ δ : Loop207 y) :
    γ.Homotopic δ ↔ (eval207 γ).HomotopicRel (eval207 δ) b₉ := by
  constructor
  · rintro ⟨H⟩
    refine ⟨{ toFun := fun x => H (x.1,x.2.1) (fun _ => x.2.2)
              continuous_toFun := ?_
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · have c : Continuous (fun x : I × T₈ => fun _ : j₇ => x.2.2) :=
        continuous_pi fun _ => continuous_snd.comp continuous_snd
      exact continuous_eval.comp ((H.continuous.comp
        (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk c)
    · intro x
      rw [H.apply_zero]
      rfl
    · intro x
      rw [H.apply_one]
      rfl
    · intro t x hx
      change H (t,x.1) (fun _ => x.2) = γ x.1 (fun _ => x.2)
      rcases hx with l|l
      · have ep : H (t,x.1) = γ x.1 := H.prop t x.1 l
        rw [ep]
      · exact (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).trans
          (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).symm
  · rintro ⟨H⟩
    let f : I × I → C(T₈,X₀) := fun p => ⟨fun x => H (p.1,x),
      H.continuous.comp (continuous_const.prodMk continuous_id)⟩
    have h (p : I × I) (x : T₈) (a : x ∈ b₉) : f p x = y := (H.eq_fst p.1 a).trans (selectedV7207Wall γ x a)
    refine ⟨{ toFun := fun p => row207 (f p) (h p) p.2
              continuous_toFun := selectedV7207Family f h Prod.snd continuous_snd
                (H.continuous.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd))
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro s
      apply GenLoop.ext
      intro t
      change H (0,(s,t selectedV7128Index)) = γ s t
      rw [H.apply_zero]
      exact congrArg (fun u => γ s u) (funext fun j => congrArg t (selectedV7139Index j))
    · intro s
      apply GenLoop.ext
      intro t
      change H (1,(s,t selectedV7128Index)) = δ s t
      rw [H.apply_one]
      exact congrArg (fun u => δ s u) (funext fun j => congrArg t (selectedV7139Index j))
    · intro r s a
      apply GenLoop.ext
      intro t
      change H (r,(s,t selectedV7128Index)) = γ s t
      refine (H.eq_fst r (x := (s,t selectedV7128Index)) (.inl a)).trans ?_
      exact congrArg (fun u => γ s u) (funext fun j => congrArg t (selectedV7139Index j))



def class207 (a : Loop207 y) : Pi207 y :=
  Additive.ofMul ((selectedV7128Shift (X := X₀) y).symm (cl₀ a))

theorem selectedV7207Class (a b : Loop207 y) :
    class207 a = class207 b ↔ (eval207 a).HomotopicRel (eval207 b) b₉ := by
  rw [← selectedV7207Relative,← selectedV7130Eq]
  exact (Additive.ofMul.injective.eq_iff.trans (selectedV7128Shift (X := X₀) y).symm.injective.eq_iff)

theorem selectedV7207Rep (a : Pi207 y) : ∃ u : Loop207 y, class207 u = a := by
  obtain ⟨u,h⟩ := selectedV7130Onto ((selectedV7128Shift (X := X₀) y) a.toMul)
  dsimp only at h
  exact ⟨u,congrArg Additive.ofMul (show (selectedV7128Shift (X := X₀) y).symm (cl₀ u) = a.toMul by
    rw [h,MulEquiv.symm_apply_apply])⟩

def rep207 (a : Pi207 y) : Loop207 y := Classical.choose (selectedV7207Rep a)
theorem selectedV7207Chosen (a : Pi207 y) : class207 (rep207 a) = a :=
  Classical.choose_spec (selectedV7207Rep a)

def follow207 (p : Path y z) (a : Loop207 y) : Loop207 z :=
  Classical.choose (selectedV7207Represent _ (selectedV7207Pad p _ (selectedV7207Wall a)))

theorem selectedV7207Follow (p : Path y z) (a : Loop207 y) :
    eval207 (follow207 p a) = pad207 p (eval207 a) (selectedV7207Wall a) :=
  Classical.choose_spec (selectedV7207Represent _ (selectedV7207Pad p _ (selectedV7207Wall a)))

def change207 (p : Path y z) (a : Pi207 y) : Pi207 z := class207 (follow207 p (rep207 a))

theorem selectedV7207ChangeClass (p : Path y z) (a : Loop207 y) :
    change207 p (class207 a) = class207 (follow207 p a) := by
  rw [change207,selectedV7207Class,selectedV7207Follow,selectedV7207Follow]
  exact selectedV7207Respect (Path.Homotopic.refl _) ((selectedV7207Class _ _).mp
    (selectedV7207Chosen (class207 a))) _ _

theorem selectedV7207Path {p q : Path y z} (h : p.Homotopic q) : change207 p = change207 q := by
  funext a
  rw [change207,change207,selectedV7207Class,selectedV7207Follow,selectedV7207Follow]
  exact selectedV7207Respect h (ContinuousMap.HomotopicRel.refl _) _ _

theorem selectedV7207Moving (p : Path y z) (a : Loop207 y) (b : Loop207 z)
    (H : C(T₈ × I,X₀)) (l : ∀ x, H (x,0) = eval207 a x)
    (r : ∀ x, H (x,1) = eval207 b x) (w : ∀ x ∈ b₉, ∀ t, H (x,t) = p t) :
    change207 p (class207 a) = class207 b := by
  rw [selectedV7207ChangeClass,selectedV7207Class,selectedV7207Follow]
  exact selectedV7207Trace p _ _ H l r w

theorem selectedV7207Refl (a : Pi207 y) : change207 (Path.refl y) a = a := by
  obtain ⟨u,rfl⟩ := selectedV7207Rep a
  exact selectedV7207Moving _ u u ((eval207 u).comp ⟨Prod.fst,continuous_fst⟩)
    (fun _ => rfl) (fun _ => rfl) (fun x h _ => selectedV7207Wall u x h)
end

theorem selectedV7207Value (a : M₂) : class207 (w₀ (d₈ a)) = a := by
  unfold class207
  rw [← selectedV7130Read,MulEquiv.symm_apply_apply,selectedV7205Recover]
  rfl

theorem selectedV7207Topological (p : Path o₀ o₀) (a : M₂) :
    change207 p a = action206 (lineClass207 p) a := by
  obtain ⟨f,e⟩ := selectedV7206Surject 1 (lineClass207 p)
  have l : lineClass207 (curve207 f) = lineClass207 p := e
  have r := (selectedV7130Eq _ _).mp ((E₁).symm.injective l)
  obtain ⟨H,b,c,w⟩ := selectedV7207Motion f a
  have u := selectedV7207Moving (curve207 f) (w₀ (d₈ a))
    (w₀ (d₈ (action206 (real206 1 f) a))) H b c w
  rwa [selectedV7207Value,selectedV7207Value,selectedV7207Path r,e] at u

/-! Construct the moving homotopy in the other direction as well. -/
def travel207 (s : I) (x : T₈) : I :=
  ⟨(clock207 s x).val - s.val,by
    have l : (1+s.val)/2 ≤ scale207 s x := le_max_left _ _
    have r := (selectedV7207Scale s x).2.1
    change 0 ≤ 2*scale207 s x-1-s.val ∧ 2*scale207 s x-1-s.val ≤ 1
    constructor <;> linarith [s.property.1]⟩

section
variable {y z v : X₀}
def flows207 (p : Path y z) (a : Loop207 y) (b : Loop207 z) : Prop :=
  ∃ H : ContinuousMap.Homotopy (eval207 a) (eval207 b), ∀ t x, x ∈ b₉ → H (t,x) = p t

theorem selectedV7207Flow (p : Path y z) (a : Loop207 y) : flows207 p a (follow207 p a) := by
  have outside (s : I) (x : T₈) (h : radius207 x = (1+s.val)/2) :
      eval207 a (zoom207 s x) = p (travel207 s x) := by
    have zero : travel207 s x = 0 := by
      apply Subtype.ext
      change (clock207 s x).val - s.val = 0
      rw [selectedV7207Inside _ _ h.le,sub_self]
    rw [zero,Path.source,selectedV7207Wall a _ (selectedV7207Outside _ _ h.ge)]
  let V (q : I × T₈) := if radius207 q.2 ≤ (1+(σ q.1).val)/2 then
    eval207 a (zoom207 (σ q.1) q.2) else p (travel207 (σ q.1) q.2)
  refine ⟨{ toFun := V
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_ },?_⟩
  · have l : Continuous (fun q : I × T₈ => (σ q.1,q.2)) :=
      (unitInterval.continuous_symm.comp continuous_fst).prodMk continuous_snd
    have r : Continuous (fun q : I × T₈ => travel207 q.1 q.2) :=
      Continuous.subtype_mk ((continuous_subtype_val.comp selectedV7207ZoomClock.2).sub
        (continuous_subtype_val.comp continuous_fst)) _
    exact Continuous.if_le ((eval207 a).continuous.comp (selectedV7207ZoomClock.1.comp l))
      (p.continuous.comp (r.comp l)) (selectedV7207Radial.comp continuous_snd)
      (by fun_prop) (fun q e => outside _ _ e)
  · intro x
    have h : radius207 x ≤ 1 := (selectedV7207Scale 1 x).2.2.trans (selectedV7207Scale 1 x).2.1
    dsimp only [V]
    rw [unitInterval.symm_zero,if_pos (by norm_num; linarith),(selectedV7207Zoom x).1]
  · intro x
    have e : travel207 0 x = clock207 0 x := Subtype.ext (sub_zero _)
    dsimp only [V]
    rw [unitInterval.symm_one,e,selectedV7207Follow]
    rfl
  intro t x h
  have u : travel207 (σ t) x = t := by
    apply Subtype.ext
    change (clock207 (σ t) x).val - (σ t).val = t.val
    rw [selectedV7207Border _ _ h,unitInterval.coe_symm_eq]
    change (1 : ℝ) - (1 - t.val) = t.val
    ring
  change V (t,x) = _
  dsimp only [V]
  split
  · rename_i he
    have ge : (1+(σ t).val)/2 ≤ radius207 x := by
      rw [selectedV7207Radius x h]
      linarith [(σ t).property.2]
    exact (outside _ _ (le_antisymm he ge)).trans (congrArg p u)
  exact congrArg p u

theorem selectedV7207Transport {p : Path y z} {a : Loop207 y} {b : Loop207 z}
    (h : flows207 p a b) : change207 p (class207 a) = class207 b := by
  obtain ⟨H,w⟩ := h
  exact selectedV7207Moving p a b ⟨fun x => H x.swap,H.continuous.comp continuous_swap⟩
    H.apply_zero H.apply_one (fun x hx t => w t x hx)

theorem selectedV7207Chain (p : Path y z) (q : Path z v) (u : Pi207 y) :
    change207 (p.trans q) u = change207 q (change207 p u) := by
  obtain ⟨a,rfl⟩ := selectedV7207Rep u
  rw [selectedV7207ChangeClass p,selectedV7207ChangeClass q]
  obtain ⟨H,w⟩ := selectedV7207Flow p a
  obtain ⟨G,w'⟩ := selectedV7207Flow q (follow207 p a)
  refine selectedV7207Transport ⟨H.trans G,?_⟩
  intro t x h
  rw [ContinuousMap.Homotopy.trans_apply,Path.trans_apply]
  dsimp only
  split
  · exact w _ x h
  exact w' _ x h

theorem selectedV7207Back (p : Path y z) (u : Pi207 y) :
    change207 p.symm (change207 p u) = u := by
  rw [← selectedV7207Chain,selectedV7207Path (Path.Homotopic.trans_symm p),selectedV7207Refl]
end

/-! Horizontal gluing witnesses additivity before passage to classes. -/
def first207 (x : T₈) : T₈ := (Set.projIcc 0 1 zero_le_one (2*x.1.val),x.2)
def last207 (x : T₈) : T₈ := (Set.projIcc 0 1 zero_le_one (2*x.1.val-1),x.2)

section
variable {y z : X₀}

theorem selectedV7207Join (a b : Loop207 y) (x : T₈) :
    eval207 (a.trans b) x = if x.1.val ≤ 1/2 then eval207 a (first207 x)
      else eval207 b (last207 x) := by
  change (if x.1.val ≤ 1/2 then a.extend (2*x.1.val)
    else b.extend (2*x.1.val-1)) (fun _ => x.2) = _
  split <;> rfl

theorem selectedV7207Glue (p : Path y z) (a b : Loop207 y) :
    flows207 p (a.trans b) ((follow207 p a).trans (follow207 p b)) := by
  obtain ⟨H,l⟩ := selectedV7207Flow p a
  obtain ⟨G,r⟩ := selectedV7207Flow p b
  let V (q : I × T₈) := if q.2.1.val ≤ 1/2 then H (q.1,first207 q.2)
    else G (q.1,last207 q.2)
  refine ⟨{ toFun := V
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_ },?_⟩
  · have i : Continuous first207 := by unfold first207; fun_prop
    have j : Continuous last207 := by unfold last207; fun_prop
    refine Continuous.if_le (H.continuous.comp (continuous_fst.prodMk (i.comp continuous_snd)))
      (G.continuous.comp (continuous_fst.prodMk (j.comp continuous_snd)))
      (continuous_subtype_val.comp (continuous_fst.comp continuous_snd)) continuous_const ?_
    intro q e
    change q.2.1.val = 1/2 at e
    have u : (first207 q.2).1 = 1 := by norm_num [first207,e]
    have v : (last207 q.2).1 = 0 := by norm_num [last207,e]
    exact (l _ _ (.inl (.inr u))).trans (r _ _ (.inl (.inl v))).symm
  · intro x
    dsimp only [V]
    rw [H.apply_zero,G.apply_zero,selectedV7207Join]
  · intro x
    dsimp only [V]
    rw [H.apply_one,G.apply_one,selectedV7207Join]
  intro t x h
  change V (t,x) = _
  dsimp only [V]
  rcases h with (e|e)|e
  · rw [if_pos (by rw [e]; norm_num)]
    exact l _ _ (.inl (.inl (by norm_num [first207,e])))
  · rw [if_neg (by rw [e]; norm_num)]
    exact r _ _ (.inl (.inr (by norm_num [last207,e])))
  split
  · exact l _ _ (.inr e)
  exact r _ _ (.inr e)

theorem selectedV7207Sum (a b : Loop207 y) :
    class207 (a.trans b) = class207 a + class207 b := by
  unfold class207
  rw [selectedV7130Product,map_mul]
  rfl

theorem selectedV7207Add (p : Path y z) (a b : Pi207 y) :
    change207 p (a+b) = change207 p a + change207 p b := by
  obtain ⟨u,rfl⟩ := selectedV7207Rep a
  obtain ⟨v,rfl⟩ := selectedV7207Rep b
  rw [← selectedV7207Sum,selectedV7207Transport (selectedV7207Glue p u v),
    selectedV7207Sum,selectedV7207ChangeClass,selectedV7207ChangeClass]

def baseChange207 (p : Path y z) : Pi207 y ≃+ Pi207 z where
  toFun := change207 p
  invFun := change207 p.symm
  left_inv := selectedV7207Back p
  right_inv a := by
    rw [← selectedV7207Chain,selectedV7207Path (Path.Homotopic.symm_trans p),selectedV7207Refl]
  map_add' := selectedV7207Add p

open KUOS.Architecture.QiC60KanV7133
theorem selectedV7207Reach (x : X₀) : Nonempty (Path o₀ x) := by
  obtain ⟨k,q,u,rfl⟩ := selectedV7143Present (K := N₂) x
  exact ⟨selectedV7133Ray q 0 u⟩

def windingAt207 (p : Path o₀ y) : Pi207 y ≃+ ℤ :=
  (baseChange207 p).symm.trans windingEquiv205

theorem selectedV7207Transition (p q : Path o₀ y) (a : Pi207 y) :
    windingAt207 q a =
      sig₀ (bit207 (lineClass207 (p.trans q.symm))) (windingAt207 p a) := by
  let u := change207 p.symm a
  have w : change207 p u = a := (baseChange207 p).apply_symm_apply a
  change d₈ (change207 q.symm a) = sig₀ (bit207 (lineClass207 (p.trans q.symm))) (d₈ u)
  have e := selectedV7207Action (bit207 (lineClass207 (p.trans q.symm))) u
  rw [selectedV7207Read,← selectedV7207Topological,selectedV7207Chain,w] at e
  exact e

theorem selectedV7207AllPoints (x : X₀) : Nonempty (Pi207 x ≃+ ℤ) := by
  obtain ⟨p⟩ := selectedV7207Reach x
  exact ⟨windingAt207 p⟩
end

/-! Changing the local integer chart may change the sign. Both signs are
attained at every point. The vanishing test and its descent are intrinsic. -/
theorem selectedV7207Reverse : ∃ p : Path o₀ o₀, ∀ a : M₂, change207 p a = -a := by
  obtain ⟨f,e⟩ := selectedV7206Surject 1 (p₀ true)
  have l : lineClass207 (curve207 f) = p₀ true := e
  refine ⟨curve207 f,fun a => ?_⟩
  rw [selectedV7207Topological,l]
  exact selectedV7206Sign true a

theorem selectedV7207Both {y : X₀} (p : Path o₀ y) :
    ∃ q : Path o₀ y, ∀ a : Pi207 y, windingAt207 q a = -windingAt207 p a := by
  obtain ⟨s,h⟩ := selectedV7207Reverse
  refine ⟨(p.symm.trans s).symm,fun a => ?_⟩
  change d₈ (change207 (p.symm.trans s).symm.symm a) = -d₈ (change207 p.symm a)
  rw [Path.symm_symm,selectedV7207Chain,h,map_neg]

theorem selectedV7207Unambiguous {y : X₀} (a : Pi207 y) :
    (∀ p q : Path o₀ y, windingAt207 p a = windingAt207 q a) ↔ a = 0 := by
  constructor
  · obtain ⟨p⟩ := selectedV7207Reach y
    obtain ⟨q,h⟩ := selectedV7207Both p
    intro u
    have e := (u p q).trans (h a)
    exact (windingAt207 p).injective (by rw [map_zero]; omega)
  rintro rfl p q
  rw [map_zero,map_zero]

open KUOS.Architecture.QiC60KanV7203
open KUOS.Architecture.QiC60KanV7202
open KUOS.Architecture.QiC60KanV7201
open KUOS.Architecture.QiC60KanV7200
open KUOS.Architecture.QiC60KanV7198
open KUOS.Architecture.QiC60KanV7195
open KUOS.Architecture.QiC60KanV7193
open KUOS.Architecture.QiC60KanV7181
open KUOS.Architecture.QiC60KanV7178
open KUOS.Architecture.QiC60KanV7176
open KUOS.Architecture.QiC60KanV7173
open KUOS.Architecture.QiC60KanV7172
open KUOS.Architecture.QiC60KanV7159
open KUOS.Architecture.QiC60KanV7197
open KUOS.Architecture.QiC60KanV7182
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV135 (Link)
open KUOS.Architecture.MandalaInclusionV1
theorem selectedV7207Zero {y : X₀} (p : Path o₀ y) (a : Pi207 y) (γ : Loop207 o₀)
    (h : baseChange207 p (class207 γ) = a) :
    a = 0 ↔ SelectedV7139Closed γ := by
  rw [← h,← selectedV7139Kernel _ _ (selectedV7159Read γ)]
  change baseChange207 p (class207 γ) = 0 ↔ d₈ (class207 γ) = 0
  constructor
  · intro e
    have v := (baseChange207 p).injective (e.trans (map_zero _).symm)
    rw [v,map_zero]
  intro e
  rw [selectedV7205Kernel _ e,map_zero]

theorem selectedV7207Recurrence {y : X₀} (p : Path o₀ y) (a : Pi207 y) (γ : Loop207 o₀)
    (h : baseChange207 p (class207 γ) = a) :
    a ≠ 0 ↔
      ∀ (v w : Loop207 o₀) (S : Finset Cell200)
        (B : Finset T₈ → Plan178 (normalized173 v) (normalized173 w)),
        track172 γ.symm v → track172 (sq172 γ).symm w →
        (∀ G, uses201 (B G) S ∧ ready197 v w G (B G)) →
        ∃ x, ∃ c ∈ S ×ˢ S, recurs203 B x c := by
  rw [Ne,selectedV7207Zero p a γ h,← selectedV7139Kernel _ _ (selectedV7159Read γ)]
  exact selectedV7205Recurrence γ

theorem selectedV7207Panels {y : X₀} (p : Path o₀ y) (a : Pi207 y) (γ : Loop207 o₀)
    (h : baseChange207 p (class207 γ) = a) (k : a = 0) :
    ∃ (v w : Loop207 o₀) (B : Plan178 (normalized173 v) (normalized173 w)),
      track172 γ.symm v ∧ track172 (sq172 γ).symm w ∧ good178 B ∧ ∀ x : T₈,
        (∀ a b : fibre182 B Set.univ x, ∃ g ∈ group182 B Set.univ x, g a = b) ∧
        ∀ p : Panels (fun _ => fibre182 B Set.univ x),
          ∃! u : Link → Bool → I → X₀, panelsOf (A := fun _ => Bool → I → X₀) u =
            (fun f c i => read182 B Set.univ x (p f c i)) := by
  exact selectedV7205Panels γ ((selectedV7207Zero p a γ h).mp k)

/-! The projection is onto simplex by simplex. A section in simplicial
sets would give simultaneous edge and triangle labels in all tetrahedra. -/
def restrict207 (f : J m →o J n) (e : Bar207 n) : Bar207 m :=
  ⟨fun i j => e.val (f i) (f j),fun _ _ h => e.property.1 _ _ (f.monotone h),
    fun _ _ _ h k => e.property.2 _ _ _ (f.monotone h) (f.monotone k)⟩

def bar207 : SSet.{0} where
  obj n := Bar207 n.unop.len
  map f := TypeCat.ofHom (restrict207 f.unop.toOrderHom)
  map_id _ := rfl
  map_comp _ _ := rfl

def project207 : N₂ ⟶ bar207 where
  app _ := TypeCat.ofHom base207
  naturality _ _ _ := rfl

def vertexLift207 (u : J n → Bool) : D₂ n :=
  gauge206 (B₀ n) (fun i => s₀ (u i))

theorem selectedV7207OntoBase (n : ℕ) :
    Function.Surjective (project207.app (op ⦋n⦌)) := by
  intro e
  let a : Bar207 n := e
  refine ⟨vertexLift207 (a.val 0),?_⟩
  apply Subtype.ext
  funext i j
  have h (x y : Bool) : par₀ (s₀ x + 0 - s₀ (xor x y)) = y := by
    cases x <;> cases y <;> decide
  change par₀ (if i ≤ j then s₀ (a.val 0 i) + 0 - s₀ (a.val 0 j) else 0) = a.val i j
  split
  · rename_i l
    rw [a.property.2 0 i j (Fin.zero_le i) l,h]
  rename_i l
  rw [a.property.1 i j (le_of_not_ge l)]
  rfl

def edgeBar207 (x : Bool) : Bar207 1 :=
  base207 (vertexLift207 (n := 1) (fun i => if i.val = 0 then false else x))
def triBar207 (x y : Bool) : Bar207 2 :=
  base207 (vertexLift207 (n := 2) (fun i =>
    if i.val = 0 then false else if i.val = 1 then x else xor x y))
def tetBar207 (x y z : Bool) : Bar207 3 :=
  base207 (vertexLift207 (n := 3) (fun i =>
    if i.val = 0 then false else if i.val = 1 then x else if i.val = 2 then xor x y
    else xor (xor x y) z))

def readLift207 (s : bar207 ⟶ N₂) (e : Bar207 n) : D₂ n := s.app (op ⦋n⦌) e

theorem selectedV7207Restriction (s : bar207 ⟶ N₂) (i : Fin (n+2))
    (e : Bar207 (n+1)) (a : Bar207 n)
    (h : restrict207 (SimplexCategory.δ i).toOrderHom e = a) :
    pull₄ (SimplexCategory.δ i).toOrderHom (readLift207 s e) = readLift207 s a := by
  subst a
  exact (ConcreteCategory.congr_hom (s.naturality (SimplexCategory.δ i).op) e).symm

def s207 (s : bar207 ⟶ N₂) (x : Bool) := (readLift207 s (edgeBar207 x)).val.1 0 1
def t207 (s : bar207 ⟶ N₂) (x y : Bool) := (readLift207 s (triBar207 x y)).val.2 0 1 2

theorem selectedV7207Edges (s : bar207 ⟶ N₂) (x y : Bool) :
    let q := readLift207 s (triBar207 x y)
    q.val.1 0 1 = s207 s x ∧ q.val.1 1 2 = s207 s y ∧ q.val.1 0 2 = s207 s (xor x y) := by
  let Q := triBar207 x y
  have c (i : Fin 3) (a : Bool)
      (h : restrict207 (SimplexCategory.δ i).toOrderHom Q = edgeBar207 a) :=
    congrArg (fun q : D₂ 1 => q.val.1 0 1)
      (selectedV7207Restriction s i Q (edgeBar207 a) h)
  exact ⟨c 2 x (by unfold Q; cases x <;> cases y <;> decide),
    c 0 y (by unfold Q; cases x <;> cases y <;> decide),c 1 (xor x y) (by unfold Q; cases x <;> cases y <;> decide)⟩

theorem selectedV7207NoRightInverse :
    ¬ ∃ s : bar207 ⟶ N₂, s ≫ project207 = 𝟙 bar207 := by
  rintro ⟨s,r⟩
  have h : law207 (s207 s) (t207 s) := by
    constructor
    · intro x
      have e : base207 (readLift207 s (edgeBar207 x)) = edgeBar207 x :=
        ConcreteCategory.congr_hom (NatTrans.congr_app r (op ⦋1⦌)) (edgeBar207 x)
      change (base207 (readLift207 s (edgeBar207 x))).val 0 1 = x
      rw [e]
      cases x <;> rfl
    intro x y
    have a := (readLift207 s (triBar207 x y)).property.2.2.1 0 1 2 (by decide) (by decide)
    obtain ⟨l,m,b⟩ := selectedV7207Edges s x y
    rw [l,m,b] at a
    exact a
  apply selectedV7207NoSection _ _ h
  intro x y z
  let Q := tetBar207 x y z
  let R := readLift207 s Q
  have c (i : Fin 4) (a b : Bool)
      (w : restrict207 (SimplexCategory.δ i).toOrderHom Q = triBar207 a b) :=
    selectedV7207Restriction s i Q (triBar207 a b) w
  have e : pull₄ (SimplexCategory.δ (3 : Fin 4)).toOrderHom R =
      readLift207 s (triBar207 x y) := c 3 x y (by unfold Q; cases x <;> cases y <;> cases z <;> decide)
  have g : R.val.1 0 1 = s207 s x := (congrArg (fun q : D₂ 2 => q.val.1 0 1) e).trans
    (selectedV7207Edges s x y).1
  let f := fun q : D₂ 2 => q.val.2 0 1 2
  have u : R.val.2 0 1 2 = t207 s x y := congrArg f e
  have v : R.val.2 0 2 3 = t207 s (xor x y) z :=
    congrArg f (c 1 (xor x y) z (by unfold Q; cases x <;> cases y <;> cases z <;> decide))
  have w : R.val.2 1 2 3 = t207 s y z :=
    congrArg f (c 0 y z (by unfold Q; cases x <;> cases y <;> cases z <;> decide))
  have d : R.val.2 0 1 3 = t207 s x (xor y z) :=
    congrArg f (c 2 x (xor y z) (by unfold Q; cases x <;> cases y <;> cases z <;> decide))
  rw [← g,← u,← v,← w,← d]
  exact R.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)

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
#print axioms selectedV7207Sheet
#print axioms selectedV7207Continuous
#print axioms selectedV7207Real
#print axioms selectedV7207End
#print axioms selectedV7207UnitMass
#print axioms selectedV7207Tiny
#print axioms selectedV7207TinyEdge
#print axioms selectedV7207Rim
#print axioms selectedV7207Curve
#print axioms selectedV7207Disk
#print axioms selectedV7207Sphere
#print axioms selectedV7207Motion
#print axioms selectedV7207Scale
#print axioms selectedV7207Radius
#print axioms selectedV7207Stretch
#print axioms selectedV7207Outside
#print axioms selectedV7207Inside
#print axioms selectedV7207Border
#print axioms selectedV7207Zoom
#print axioms selectedV7207Radial
#print axioms selectedV7207ZoomClock
#print axioms selectedV7207Seam
#print axioms selectedV7207Pad
#print axioms selectedV7207Trace
#print axioms selectedV7207Respect
#print axioms selectedV7207Family
#print axioms selectedV7207Represent
#print axioms selectedV7207Wall
#print axioms selectedV7207Relative
#print axioms selectedV7207Class
#print axioms selectedV7207Rep
#print axioms selectedV7207Chosen
#print axioms selectedV7207Follow
#print axioms selectedV7207ChangeClass
#print axioms selectedV7207Path
#print axioms selectedV7207Moving
#print axioms selectedV7207Refl
#print axioms selectedV7207Value
#print axioms selectedV7207Topological
#print axioms selectedV7207Flow
#print axioms selectedV7207Transport
#print axioms selectedV7207Chain
#print axioms selectedV7207Back
#print axioms selectedV7207Join
#print axioms selectedV7207Glue
#print axioms selectedV7207Sum
#print axioms selectedV7207Add
#print axioms selectedV7207Reach
#print axioms selectedV7207Transition
#print axioms selectedV7207AllPoints
#print axioms selectedV7207Reverse
#print axioms selectedV7207Both
#print axioms selectedV7207Unambiguous
#print axioms selectedV7207Zero
#print axioms selectedV7207Recurrence
#print axioms selectedV7207Panels
#print axioms selectedV7207OntoBase
#print axioms selectedV7207Restriction
#print axioms selectedV7207Edges
#print axioms selectedV7207NoRightInverse
end
end KUOS.Architecture.QiC60KanV7207
