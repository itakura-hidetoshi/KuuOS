import KUOS.Architecture.QiC60KanV7_209

/-! Classification over a fixed base, the half-turn and parity transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)


local notation "D₆" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "P₆" => selectedV7120Pull
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "N₆" => selectedV7120Nerve
local notation "Y₆" => TopCat.of (Subtype (Set.range selectedV7129Matrix))
local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}


local notation "p₇" => selectedV7131Proj selectedV7131Real selectedV7129Proj
local notation "L₇" => selectedV7136Lift
local notation "c₇" => selectedV7136Color
local notation "U₇" => selectedV7136Transition
local notation "A₇" => selectedV7133Cell

local notation "J" => (fun n : ℕ => Fin (n+1))
local notation "M₂" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "R₉" => selectedV7143Simplex
local notation "Y₉" => (SSet.toTop.obj bar207)
local notation "Z₉" => (SSet.toTop.obj K208)
local notation "p₉" => (SSet.toTop.map project207)
local notation "par₀" => selectedV7120Parity
local notation "p₀" => selectedV7128Parity
local notation "s₀" => selectedV7120Section
local notation "d₈" => selectedV7138Winding
local notation "a₀" => selectedV7128Integer
local notation "v₀" => selectedV7120Vector
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "base₀" => selectedV7124Base
open CategoryTheory.MonoidalCategory
variable {A : SSet.{0}} {f : A ⟶ bar207}

/-! Normalized cochains with local coefficients. The classifying
coordinate will depend on a lift, never a chosen universal origin. -/
abbrev Co210 (A : SSet.{0}) (d : ℕ) := A _⦋d⦌ → M₂
abbrev Lift210 (f : A ⟶ bar207) := {s : A ⟶ N₆ // s ≫ project207 = f}

def edge210 (u : Co210 A 1) (x : A _⦋n⦌) (i j : J n) : M₂ :=
  if h : i ≤ j then u (sub209 x (seg208 i j h)) else 0

theorem selectedV7210Seg (u : Co210 A 1) (x : A _⦋n⦌) (r : J m →o J n)
    (i j : J m) (a : i ≤ j) :
    edge210 u (sub209 x r) i j = edge210 u x (r i) (r j) := by
  rw [edge210,dif_pos a,edge210,dif_pos (r.monotone a)]
  have e : seg208 (r i) (r j) (r.monotone a) = r.comp (seg208 i j a) := by
    apply DFunLike.ext
    intro k
    fin_cases k <;> rfl
  rw [e]
  exact congrArg u (ConcreteCategory.congr_hom (A.map_comp (op209 r)
    (op209 (seg208 i j a))).symm x)

def diff210 (e : Bar207 n) (v : J n → J n → M₂) (i j k : J n) :=
  v i j + action206 (transport207 e i j) (v j k) - v i k

theorem selectedV7210Flat (e : Bar207 n) (i j k : J n) (h : i ≤ j) (g : j ≤ k) :
    transport207 e i k = transport207 e i j * transport207 e j k := by
  rw [transport207,e.property.2 i j k h g,selectedV7128Xor]
  rfl

theorem selectedV7210Id (e : Bar207 n) (i : J n) :
    transport207 e i i = 1 := by
  have t := selectedV7210Flat e i i i le_rfl le_rfl
  exact mul_left_cancel (t.symm.trans (mul_one _).symm)

theorem selectedV7210Square (e : Bar207 n) (v : J n → J n → M₂)
    (i j k l : J n) (h : i ≤ j) (g : j ≤ k) :
    diff210 e v i j k + diff210 e v i k l =
      action206 (transport207 e i j) (diff210 e v j k l) + diff210 e v i j l := by
  simp only [diff210,selectedV7210Flat e i j k h g,map_mul,AddAut.mul_apply,map_sub,map_add]
  abel

def closed210 (f : A ⟶ bar207) : AddSubgroup (Co210 A 2) where
  carrier := {z | ∀ n (x : A _⦋n⦌), Field207 0 (at209 f x) (co209 z x)}
  zero_mem' := by
    intro n x
    have e : co209 (0 : Co210 A 2) x = fun _ _ _ => 0 := by
      funext i j k
      unfold co209
      split <;> rfl
    rw [e]
    exact selectedV7207Split _
  add_mem' := by
    intro z w h g n x
    have e : co209 (z+w) x = fun i j k => co209 z x i j k + co209 w x i j k := by
      funext i j k
      simp only [co209,Pi.add_apply]
      split <;> simp
    rw [e]
    constructor
    · intro i j k a
      rw [(h n x).1 _ _ _ a,(g n x).1 _ _ _ a,add_zero]
    intro i j k l a b c
    rw [map_add,add_add_add_comm]
    rw [(h n x).2 i j k l a b c,(g n x).2 i j k l a b c]
    simp only [Pi.zero_apply]
    abel
  neg_mem' := by
    intro z h n x
    have e : co209 (-z) x = fun i j k => -co209 z x i j k := by
      funext i j k
      simp only [co209,Pi.neg_apply]
      split <;> simp
    rw [e]
    constructor
    · intro i j k a
      rw [(h n x).1 _ _ _ a,neg_zero]
    intro i j k l a b c
    rw [map_neg,← neg_add,(h n x).2 i j k l a b c]
    simp only [Pi.zero_apply]
    abel

def bounds210 (f : A ⟶ bar207) : AddSubgroup (closed210 f) where
  carrier := {z | ∃ u : Co210 A 1, ∀ n (x : A _⦋n⦌) (i j k : J n), i ≤ j → j ≤ k →
    co209 z.val x i j k = diff210 (at209 f x) (edge210 u x) i j k}
  zero_mem' := by
    refine ⟨0,?_⟩
    intro n x i j k a b
    simp [co209,edge210,diff210]
  add_mem' := by
    rintro z w ⟨u,h⟩ ⟨v,g⟩
    refine ⟨u+v,?_⟩
    intro n x i j k a b
    have e : co209 (z+w).val x i j k = co209 z.val x i j k + co209 w.val x i j k := by
      rw [co209,dif_pos ⟨a,b⟩,co209,dif_pos ⟨a,b⟩,co209,dif_pos ⟨a,b⟩]
      rfl
    rw [e,h n x i j k a b,g n x i j k a b]
    simp only [diff210,edge210,dif_pos a,dif_pos b,dif_pos (a.trans b),Pi.add_apply,map_add]
    abel
  neg_mem' := by
    rintro z ⟨u,h⟩
    refine ⟨-u,?_⟩
    intro n x i j k a b
    have e : co209 (-z).val x i j k = -co209 z.val x i j k := by
      rw [co209,dif_pos ⟨a,b⟩,co209,dif_pos ⟨a,b⟩]
      rfl
    rw [e,h n x i j k a b]
    simp only [diff210,edge210,dif_pos a,dif_pos b,dif_pos (a.trans b),Pi.neg_apply,map_neg]
    abel

abbrev H210 (f : A ⟶ bar207) := (closed210 f) ⧸ (bounds210 f)
def cls210 (z : closed210 f) : H210 f := QuotientAddGroup.mk z

theorem selectedV7210Read (s : Lift210 f) (x : A _⦋n⦌) :
    base207 (read209 s.val x) = at209 f x := by
  exact (selectedV7208Move (s.val.app _ x) (fun _ => 1)).trans
    (congrArg (fun g => at209 g x) s.property)

theorem selectedV7210Field (s : Lift210 f) (x : A _⦋n⦌) :
    Field207 standard207 (at209 f x) (co209 (face209 s.val) x) := by
  rw [← selectedV7210Read s,selectedV7209Face]
  exact selectedV7207Field _ (selectedV7207Small _)

theorem selectedV7210Diff (c d : Co210 A 2) (x : A _⦋n⦌) :
    co209 (c-d) x = fun i j k => co209 c x i j k - co209 d x i j k := by
  funext i j k
  simp only [co209,Pi.sub_apply]
  split <;> simp

def gap210 (s t : Lift210 f) : closed210 f := by
  refine ⟨face209 t.val - face209 s.val,?_⟩
  intro n x
  rw [selectedV7210Diff]
  constructor
  · intro i j k a
    rw [(selectedV7210Field s x).1 _ _ _ a,(selectedV7210Field t x).1 _ _ _ a,sub_zero]
  intro i j k l a b c
  rw [sub_add_sub_comm,(selectedV7210Field s x).2 i j k l a b c,
    (selectedV7210Field t x).2 i j k l a b c,map_sub]
  simp only [Pi.zero_apply]
  abel

theorem selectedV7210Add (s t u : Lift210 f) : gap210 s u = gap210 s t + gap210 t u := by
  apply Subtype.ext
  change face209 u.val - face209 s.val =
    (face209 t.val - face209 s.val) + (face209 u.val - face209 t.val)
  abel

theorem selectedV7210Shift (s : Lift210 f) (z : closed210 f) :
    test209 f (face209 s.val + z.val) := by
  have main (d : ℕ) (x : A _⦋d⦌) :
      Field207 standard207 (at209 f x) (co209 (face209 s.val + z.val) x) := by
    have e : co209 (face209 s.val + z.val) x =
        fun i j k => co209 (face209 s.val) x i j k + co209 z.val x i j k := by
      funext i j k
      simp only [co209,Pi.add_apply]
      split <;> simp
    rw [e]
    constructor
    · intro i j k a
      rw [(selectedV7210Field s x).1 _ _ _ a,(z.property d x).1 _ _ _ a,add_zero]
    intro i j k l a b c
    rw [map_add,add_add_add_comm,(selectedV7210Field s x).2 i j k l a b c,
      (z.property d x).2 i j k l a b c]
    simp only [Pi.zero_apply]
    abel
  exact ⟨fun d x => (main d x).1,fun x => (main 3 x).2 0 1 2 3 (by decide) (by decide) (by decide)⟩

theorem selectedV7210Face (c : Co210 A 2) (h : test209 f c) :
    face209 (lift209 f c h) = c := by
  funext x
  let q : Packed207 standard207 2 := ⟨(at209 f x,co209 c x),selectedV7209Field f c h x⟩
  have a := congrArg (fun v : Packed207 standard207 2 => v.val.2 0 1 2) (selectedV7207Recover q)
  change value207 (normal207 (decode207 q).val) 0 1 2 = _
  rw [normal207,selectedV7207Stationary _ _ (.inr (decode207 q).property)]
  refine a.trans ?_
  change co209 c x 0 1 2 = _
  rw [co209,dif_pos (by decide : (0 : Fin 3) ≤ 1 ∧ (1 : Fin 3) ≤ 2)]
  have e : op209 (tri209 (n := 2) 0 1 2 (by decide) (by decide)) = 𝟙 (op ⦋2⦌) := by
    apply Quiver.Hom.unop_inj
    ext i
    fin_cases i <;> rfl
  rw [sub209,e,A.map_id]
  rfl

theorem selectedV7210Onto (s : Lift210 f) : Function.Surjective (gap210 s) := by
  intro z
  let h := selectedV7210Shift s z
  refine ⟨⟨lift209 f _ h,selectedV7209Lift _ _ h⟩,Subtype.ext ?_⟩
  change face209 (lift209 f _ h) - face209 s.val = z.val
  rw [selectedV7210Face,add_sub_cancel_left]

#print axioms selectedV7210Seg
#print axioms selectedV7210Flat
#print axioms selectedV7210Id
#print axioms selectedV7210Square
#print axioms selectedV7210Read
#print axioms selectedV7210Field
#print axioms selectedV7210Diff
#print axioms selectedV7210Add
#print axioms selectedV7210Shift
#print axioms selectedV7210Face
#print axioms selectedV7210Onto
end
end KUOS.Architecture.QiC60KanV7210
