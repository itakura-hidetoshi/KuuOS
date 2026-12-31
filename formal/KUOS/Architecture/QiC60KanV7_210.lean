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
      dsimp only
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
      dsimp only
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
    dsimp only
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
      dsimp only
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

/-! A homotopy *over f* has constant projection throughout the prism. -/
def wide210 (f : A ⟶ bar207) : A ⊗ T₁ ⟶ bar207 where
  app i := TypeCat.ofHom fun x => f.app i x.1
  naturality _ _ g := by
    apply ConcreteCategory.hom_ext
    intro x
    exact ConcreteCategory.congr_hom (f.naturality g) x.1

def rel210 (s t : Lift210 f) : Prop :=
  ∃ H : Lift210 (wide210 f), SSet.ι₀ ≫ H.val = s.val ∧ SSet.ι₁ ≫ H.val = t.val

def xy210 (x : A _⦋n⦌) (r : J m →o J n) (t : J m →o Fin 2) :
    (A ⊗ T₁) _⦋m⦌ := (sub209 x r,SSet.stdSimplex.objMk (m := op ⦋m⦌) t)

theorem selectedV7210XY (x : A _⦋n⦌) (r : J m →o J n) (t : J m →o Fin 2)
    {d : ℕ} (p : J d →o J m) :
    sub209 (xy210 x r t) p = xy210 x (r.comp p) (t.comp p) := by
  apply Prod.ext
  · exact ConcreteCategory.congr_hom (A.map_comp (op209 r) (op209 p)).symm x
  rfl

def cut210 (H : Lift210 (wide210 f)) (x : A _⦋n⦌) (r : Fin 3 →o J n)
    (t : Fin 3 →o Fin 2) := face209 H.val (xy210 x r t)

theorem selectedV7210Slice (H : Lift210 (wide210 f)) (x : A _⦋n⦌) (r : J m →o J n)
    (t : J m →o Fin 2) (i j k : J m) (a : i ≤ j) (b : j ≤ k) :
    co209 (face209 H.val) (xy210 x r t) i j k =
      cut210 H x (tri209 (r i) (r j) (r k) (r.monotone a) (r.monotone b))
        (tri209 (t i) (t j) (t k) (t.monotone a) (t.monotone b)) := by
  have d {l : ℕ} (v : J m →o J l) : v.comp (tri209 i j k a b) =
      tri209 (v i) (v j) (v k) (v.monotone a) (v.monotone b) := by
    apply DFunLike.ext
    intro u
    fin_cases u <;> rfl
  rw [co209,dif_pos ⟨a,b⟩,selectedV7210XY,d r,d t]
  rfl

def lower210 : Fin 3 →o Fin 2 := tri209 0 0 1 le_rfl (by decide)
def upper210 : Fin 3 →o Fin 2 := tri209 0 1 1 (by decide) le_rfl

def prism210 (H : Lift210 (wide210 f)) (x : A _⦋1⦌) :=
  cut210 H x lower210 upper210 - cut210 H x upper210 lower210

theorem selectedV7210Edge (H : Lift210 (wide210 f)) (x : A _⦋n⦌)
    (i j : J n) (h : i ≤ j) :
    edge210 (prism210 H) x i j =
      cut210 H x (tri209 i i j le_rfl h) upper210 -
      cut210 H x (tri209 i j j h le_rfl) lower210 := by
  let a := seg208 i j h
  have b (r t : Fin 3 →o Fin 2) :
      cut210 H (sub209 x a) r t = cut210 H x (a.comp r) t := by
    have e : sub209 (sub209 x a) r = sub209 x (a.comp r) :=
      ConcreteCategory.congr_hom (A.map_comp (op209 a) (op209 r)).symm x
    rw [cut210,cut210,xy210,xy210,e]
  have l : a.comp lower210 = tri209 i i j le_rfl h := by
    apply DFunLike.ext
    intro k
    fin_cases k <;> rfl
  have u : a.comp upper210 = tri209 i j j h le_rfl := by
    apply DFunLike.ext
    intro k
    fin_cases k <;> rfl
  rw [edge210,dif_pos h,prism210,b,b,l,u]

theorem selectedV7210Wall (H : Lift210 (wide210 f)) (x : A _⦋n⦌)
    (r : Fin 4 →o J n) (t : Fin 4 →o Fin 2)
    (d : r 0 = r 1 ∨ r 1 = r 2 ∨ r 2 = r 3) :
    let C := fun i j k (a : i ≤ j) (b : j ≤ k) =>
      cut210 H x (tri209 (r i) (r j) (r k) (r.monotone a) (r.monotone b))
        (tri209 (t i) (t j) (t k) (t.monotone a) (t.monotone b))
    C 0 1 2 (by decide) (by decide) + C 0 2 3 (by decide) (by decide) =
      action206 (transport207 (at209 f x) (r 0) (r 1)) (C 1 2 3 (by decide) (by decide)) +
        C 0 1 3 (by decide) (by decide) := by
  have e := (selectedV7210Field H (xy210 x r t)).2 0 1 2 3 (by decide) (by decide) (by decide)
  have a : at209 (wide210 f) (xy210 x r t) = restrict207 r (at209 f x) :=
    selectedV7209Sub x r f
  have k : standard207 (transport207 (at209 f x) (r 0) (r 1))
      (transport207 (at209 f x) (r 1) (r 2)) (transport207 (at209 f x) (r 2) (r 3)) = 0 := by
    simp only [standard207,transport207,selectedV7207Bit,selectedV7120Class]
    rcases d with d|d|d <;> rw [d,(at209 f x).property.1 _ _ le_rfl] <;> simp
  rw [a,selectedV7210Slice H x r t 0 1 2 (by decide) (by decide),
    selectedV7210Slice H x r t 0 2 3 (by decide) (by decide),
    selectedV7210Slice H x r t 1 2 3 (by decide) (by decide),
    selectedV7210Slice H x r t 0 1 3 (by decide) (by decide)] at e
  have z : standard207 (transport207 (restrict207 r (at209 f x)) 0 1)
      (transport207 (restrict207 r (at209 f x)) 1 2)
      (transport207 (restrict207 r (at209 f x)) 2 3) = 0 := k
  rw [z,add_zero] at e
  exact e

theorem selectedV7210Const (j : Fin 2) :
    OrderHom.const (Fin 3) j = tri209 j j j le_rfl le_rfl := by
  apply DFunLike.ext
  intro i
  fin_cases i <;> rfl

set_option maxHeartbeats 3000000 in
theorem selectedV7210Prism {s t : Lift210 f} (w : rel210 s t) :
    gap210 s t ∈ bounds210 f := by
  obtain ⟨H,l,r⟩ := w
  refine ⟨prism210 H,?_⟩
  intro n x i j k a b
  let T := action206 (transport207 (at209 f x) i j)
  let P := cut210 H x (tri209 i j k a b) lower210
  let Q := cut210 H x (tri209 i j k a b) upper210
  let L := fun i j (h : i ≤ j) => cut210 H x (tri209 i i j le_rfl h) upper210
  let U := fun i j (h : i ≤ j) => cut210 H x (tri209 i j j h le_rfl) lower210
  have h₁ : co209 (face209 s.val) x i j k + U i k (a.trans b) = T (U j k b) + P := by
    rw [← l,co209,dif_pos ⟨a,b⟩]
    change cut210 H x (tri209 i j k a b) (OrderHom.const _ 0) + _ = _
    rw [selectedV7210Const]
    exact selectedV7210Wall H x (selectedV7123Tuple i j k k a b le_rfl)
      (selectedV7123Tuple (n := 1) 0 0 0 1 le_rfl le_rfl (by decide)) (.inr (.inr rfl))
  have h₂ : U i j a + Q = T (L j k b) + P :=
    selectedV7210Wall H x (selectedV7123Tuple i j j k a le_rfl b)
      (selectedV7123Tuple (n := 1) 0 0 1 1 le_rfl (by decide) le_rfl) (.inr (.inl rfl))
  have h₃ : L i j a + Q = co209 (face209 t.val) x i j k + L i k (a.trans b) := by
    rw [← r,co209,dif_pos ⟨a,b⟩]
    change _ = cut210 H x (tri209 i j k a b) (OrderHom.const _ 1) + _
    rw [selectedV7210Const]
    have u : L i j a + Q = action206 (transport207 (at209 f x) i i)
        (cut210 H x (tri209 i j k a b) (tri209 1 1 1 le_rfl le_rfl)) + L i k (a.trans b) :=
      selectedV7210Wall H x (selectedV7123Tuple i i j k le_rfl a b)
        (selectedV7123Tuple (n := 1) 0 1 1 1 (by decide) le_rfl le_rfl) (.inl rfl)
    rwa [selectedV7210Id,map_one,AddAut.one_apply] at u
  change co209 (face209 t.val - face209 s.val) x i j k = _
  rw [selectedV7210Diff,diff210,selectedV7210Edge H x i j a,selectedV7210Edge H x j k b,
    selectedV7210Edge H x i k (a.trans b),map_sub]
  change co209 (face209 t.val) x i j k - co209 (face209 s.val) x i j k =
    L i j a - U i j a + (T (L j k b) - T (U j k b)) - (L i k (a.trans b) - U i k (a.trans b))
  rw [eq_sub_iff_add_eq.mpr (show _ + L i k (a.trans b) = _ from h₃.symm),
    eq_sub_iff_add_eq.mpr h₁,eq_sub_iff_add_eq.mpr h₂]
  abel

/-! Relative cylinders in the other direction. No endpoint coherence
is hidden in the definition of a coboundary. -/
def primitive210 (s t : Lift210 f) (u : Co210 A 1) : Prop :=
  ∀ n (x : A _⦋n⦌) (i j k : J n), i ≤ j → j ≤ k →
    co209 (gap210 s t).val x i j k = diff210 (at209 f x) (edge210 u x) i j k

theorem selectedV7210Thin {s t : Lift210 f} {u : Co210 A 1}
    (w : primitive210 s t u) (x : A _⦋n⦌) (i : J n) : edge210 u x i i = 0 := by
  have a := (w n x i i i le_rfl le_rfl).symm.trans
    (((gap210 s t).property n x).1 i i i (.inl le_rfl))
  simpa only [diff210,selectedV7210Id,map_one,AddAut.one_apply,add_sub_cancel_right] using a

def activated210 (u : Co210 A 1) : Co210 (A ⊗ T₁) 1 :=
  fun y => if idx y.2 0 = 0 then 0 else u y.1

theorem selectedV7210Activated (u : Co210 A 1) (x : (A ⊗ T₁) _⦋n⦌)
    (i j : J n) (a : i ≤ j) :
    edge210 (activated210 u) x i j = if idx x.2 i = 0 then 0 else edge210 u x.1 i j := by
  rw [edge210,dif_pos a,edge210,dif_pos a]
  rfl

def delta210 (f : A ⟶ bar207) (u : Co210 A 1) : Co210 A 2 :=
  fun x => diff210 (at209 f x) (edge210 u x) 0 1 2

theorem selectedV7210Delta (f : A ⟶ bar207) (u : Co210 A 1)
    (x : A _⦋n⦌) (i j k : J n) (a : i ≤ j) (b : j ≤ k) :
    co209 (delta210 f u) x i j k = diff210 (at209 f x) (edge210 u x) i j k := by
  rw [co209,dif_pos ⟨a,b⟩,delta210,diff210,selectedV7209Sub,
    selectedV7210Seg u x _ 0 1 (by decide),selectedV7210Seg u x _ 1 2 (by decide),
    selectedV7210Seg u x _ 0 2 (by decide)]
  rfl

def boundary210 (f : A ⟶ bar207) (u : Co210 A 1)
    (w : ∀ n (x : A _⦋n⦌) (i : J n), edge210 u x i i = 0) : closed210 f := by
  refine ⟨delta210 f u,?_⟩
  intro n x
  constructor
  · intro i j k h
    by_cases a : i ≤ j ∧ j ≤ k
    · rw [selectedV7210Delta f u x i j k a.1 a.2,diff210]
      rcases h with h|h
      · obtain rfl := le_antisymm a.1 h
        rw [w,selectedV7210Id,map_one,AddAut.one_apply,zero_add,sub_self]
      obtain rfl := le_antisymm a.2 h
      rw [w,map_zero,add_zero,sub_self]
    rw [co209,dif_neg a]
  intro i j k l a b c
  rw [selectedV7210Delta f u x i j k a b,selectedV7210Delta f u x i k l (a.trans b) c,
    selectedV7210Delta f u x j k l b c,selectedV7210Delta f u x i j l a (b.trans c)]
  simpa only [Pi.zero_apply,add_zero] using selectedV7210Square (at209 f x) (edge210 u x) i j k l a b

def extend210 (s : Lift210 f) : Lift210 (wide210 f) := by
  let g : A ⊗ T₁ ⟶ N₆ :=
    { app := fun i => TypeCat.ofHom fun x => s.val.app i x.1
      naturality := by
        intro i j p
        apply ConcreteCategory.hom_ext
        intro x
        exact ConcreteCategory.congr_hom (s.val.naturality p) x.1 }
  refine ⟨g,?_⟩
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  exact ConcreteCategory.congr_hom (NatTrans.congr_app s.property i) x.1

def norm210 (s : Lift210 f) : Lift210 f := by
  refine ⟨s.val ≫ retract207 ≫ core207.ι,?_⟩
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  exact selectedV7210Read s x

theorem selectedV7210Norm (s : Lift210 f) : rel210 s (norm210 s) := by
  let H : A ⊗ T₁ ⟶ N₆ := (s.val ▷ T₁) ≫ slide207
  have w : H ≫ project207 = wide210 f := by
    apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro x
    exact (selectedV7208Move (s.val.app _ x.1) (idx x.2)).trans
      (ConcreteCategory.congr_hom (NatTrans.congr_app s.property _) x.1)
  refine ⟨⟨H,w⟩,?_,rfl⟩
  apply NatTrans.ext
  funext i
  apply ConcreteCategory.hom_ext
  intro x
  exact selectedV7207Stationary (s.val.app i x) (fun _ => 0) (.inl fun _ => rfl)

theorem selectedV7210Endpoint (s : Lift210 f) (H : Lift210 (wide210 f))
    (j : A ⟶ A ⊗ T₁) (b : j ≫ wide210 f = f)
    (small : ∀ n (x : A _⦋n⦌), small207 (n := n) (H.val.app _ (j.app _ x)))
    (v : ∀ x : A _⦋2⦌, face209 H.val (j.app _ x) = face209 s.val x) :
    j ≫ H.val = (norm210 s).val := by
  have h : (j ≫ H.val) ≫ project207 = f := by rw [Category.assoc,H.property,b]
  let t : Lift210 f := ⟨j ≫ H.val,h⟩
  have e : face209 t.val = face209 s.val := funext v
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  let q : Core₇ n := ⟨read209 t.val x,selectedV7207Small _⟩
  let p : Core₇ n := ⟨read209 s.val x,selectedV7207Small _⟩
  have a : pack207 q = pack207 p := by
    apply Subtype.ext
    apply Prod.ext
    · exact (selectedV7210Read t x).trans (selectedV7210Read s x).symm
    change value207 (read209 t.val x) = value207 (read209 s.val x)
    rw [← selectedV7209Face,← selectedV7209Face,e]
  have y : q = p := (selectedV7207Restore q).symm.trans
    ((congrArg decode207 a).trans (selectedV7207Restore p))
  exact (selectedV7207Stationary _ (fun _ => 1) (.inr (small n x))).symm.trans
    (congrArg Subtype.val y)

theorem selectedV7210Tube {s t : Lift210 f} (h : gap210 s t ∈ bounds210 f) :
    rel210 (norm210 s) (norm210 t) := by
  obtain ⟨u,w⟩ := h
  have thin (n) (x : (A ⊗ T₁) _⦋n⦌) (i : J n) : edge210 (activated210 u) x i i = 0 := by
    rw [selectedV7210Activated u x i i le_rfl,selectedV7210Thin (s := s) (t := t) w]
    split <;> rfl
  let z := boundary210 (wide210 f) (activated210 u) thin
  let a := selectedV7210Shift (extend210 s) z
  let H : Lift210 (wide210 f) := ⟨lift209 _ _ a,selectedV7209Lift _ _ a⟩
  have sm (n) (x : (A ⊗ T₁) _⦋n⦌) : small207 (n := n) (H.val.app _ x) :=
    (decode207 (⟨(at209 (wide210 f) x,_),selectedV7209Field _ _ a x⟩ :
      Packed207 standard207 n)).property
  have read (x : (A ⊗ T₁) _⦋2⦌) : face209 H.val x =
      face209 s.val x.1 + diff210 (at209 f x.1) (edge210 (activated210 u) x) 0 1 2 :=
    congrFun (selectedV7210Face _ a) x
  refine ⟨H,selectedV7210Endpoint s H _ rfl (fun _ _ => sm _ _) ?_,
    selectedV7210Endpoint t H _ rfl (fun _ _ => sm _ _) ?_⟩
  · intro x
    have c (i : Fin 3) : idx ((SSet.ι₀ : A ⟶ A ⊗ T₁).app (op ⦋2⦌) x).2 i = 0 := rfl
    rw [read,diff210,selectedV7210Activated _ _ 0 1 (by decide),
      selectedV7210Activated _ _ 1 2 (by decide),selectedV7210Activated _ _ 0 2 (by decide),
      if_pos (c 0),if_pos (c 1),if_pos (c 0),map_zero,add_zero,sub_zero,add_zero]
    rfl
  intro x
  have g : face209 t.val x - face209 s.val x = diff210 (at209 f x) (edge210 u x) 0 1 2 := by
    have q := w 2 x 0 1 2 (by decide) (by decide)
    rw [co209,dif_pos (by decide : (0 : Fin 3) ≤ 1 ∧ (1 : Fin 3) ≤ 2)] at q
    have id' : op209 (tri209 (n := 2) 0 1 2 (by decide) (by decide)) = 𝟙 (op ⦋2⦌) := by
      apply Quiver.Hom.unop_inj
      ext i
      fin_cases i <;> rfl
    rw [sub209,id',A.map_id] at q
    exact q
  rw [read,diff210,selectedV7210Activated _ _ 0 1 (by decide),
    selectedV7210Activated _ _ 1 2 (by decide),selectedV7210Activated _ _ 0 2 (by decide)]
  have n (i : Fin 3) : idx ((SSet.ι₁ : A ⟶ A ⊗ T₁).app (op ⦋2⦌) x).2 i ≠ 0 :=
    (by change (1 : Fin 2) ≠ 0; decide)
  rw [if_neg (n 0),if_neg (n 1),if_neg (n 0)]
  exact (congrArg (face209 s.val x + ·) g.symm).trans (by abel)

def class210 (s t : Lift210 f) : H210 f := cls210 (gap210 s t)

theorem selectedV7210Equal (s t u : Lift210 f) :
    class210 s t = class210 s u ↔ gap210 t u ∈ bounds210 f := by
  change QuotientAddGroup.mk' (bounds210 f) (gap210 s t) =
    QuotientAddGroup.mk' (bounds210 f) (gap210 s u) ↔ _
  rw [QuotientAddGroup.mk'_eq_mk',selectedV7210Add s t u]
  constructor
  · rintro ⟨z,h,e⟩
    rwa [← add_left_cancel e]
  exact fun h => ⟨_,h,rfl⟩

theorem selectedV7210Relative (s t u : Lift210 f) :
    class210 s t = class210 s u ↔ Relation.EqvGen rel210 t u := by
  constructor
  · intro h
    have l := selectedV7210Tube ((selectedV7210Equal s t u).mp h)
    exact .trans _ _ _ (.rel _ _ (selectedV7210Norm t))
      (.trans _ _ _ (.rel _ _ l) (.symm _ _ (.rel _ _ (selectedV7210Norm u))))
  intro h
  induction h with
  | rel t u e => exact (selectedV7210Equal s t u).mpr (selectedV7210Prism e)
  | refl => rfl
  | symm _ _ _ v => exact v.symm
  | trans _ _ _ _ _ l r => exact l.trans r

def orbit210 (s : Lift210 f) : Quot (rel210 (f := f)) → H210 f :=
  Quot.lift (class210 s) (fun t u e => (selectedV7210Equal s t u).mpr (selectedV7210Prism e))

theorem selectedV7210Classify (s : Lift210 f) : Function.Bijective (orbit210 s) := by
  constructor
  · intro x y
    induction x using Quot.ind with
    | _ t =>
      induction y using Quot.ind with
      | _ u =>
        intro h
        have a := (selectedV7210Relative s t u).mp h
        clear h
        induction a with
        | rel _ _ e => exact Quot.sound e
        | refl => rfl
        | symm _ _ _ e => exact e.symm
        | trans _ _ _ _ _ l r => exact l.trans r
  intro c
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (bounds210 f) c
  obtain ⟨t,rfl⟩ := selectedV7210Onto s z
  exact ⟨Quot.mk _ t,rfl⟩

def classify210 (s : Lift210 f) : Quot (rel210 (f := f)) ≃ H210 f :=
  Equiv.ofBijective (orbit210 s) (selectedV7210Classify s)

theorem selectedV7210Origin (s t : Lift210 f) (u : Quot (rel210 (f := f))) :
    classify210 s u = class210 s t + classify210 t u := by
  induction u using Quot.ind with
  | _ v =>
    change QuotientAddGroup.mk' (bounds210 f) (gap210 s v) = _
    rw [selectedV7210Add s t v,map_add]
    rfl

/-! The actual half-turn is the value at the odd pair of a normalized
circle-valued cocycle. Its connecting class is independent of *every*
real lift, including lifts which are not normalized. -/
def real210 (x y : Bool) : ℝ := if x && y then -(1/2) else 0
def rot210 (x y : Bool) : A₁ := π₃ (real210 x y)

def deltaR210 (b : Bool → Bool → ℝ) (x y z : Bool) : ℝ :=
  (if x then -b y z else b y z) - b (xor x y) z + b x (xor y z) - b x y

theorem selectedV7210Half : rot210 true true = half209 := by
  rw [rot210,half209,← sub_eq_zero,← AddCircle.coe_sub]
  exact (congrArg π₃ (show real210 true true - 1/2 = ((-1 : ℤ) : ℝ) by
    norm_num [real210])).trans (selectedV7131Zero _)

theorem selectedV7210Observed (p : B₆) (v w : ℝ → ℂ)
    (hv : v ∈ selectedV7137FiberSet p) (hw : w ∈ selectedV7137FiberSet (deck209 p))
    (a b : A₁) (l : matches209 p v w a) (r : matches209 (deck209 p) w v b) :
    b - a = rot210 true true ∧ b ≠ a := by
  have e : deck209 (deck209 p) = p := by
    apply Subtype.ext
    refine Prod.ext rfl (Subtype.ext ?_)
    exact neg_neg _
  have t := selectedV7209Unique hw (show v ∈ selectedV7137FiberSet (deck209 (deck209 p)) by
    rw [e]; exact hv) r (selectedV7209Reverse l)
  have y : b - a = half209 := sub_eq_iff_eq_add.mpr t
  exact ⟨y.trans selectedV7210Half.symm,fun h => selectedV7209Half (y.symm.trans (sub_eq_zero.mpr h))⟩

theorem selectedV7210Transgression (x y z : Bool) :
    deltaR210 real210 x y z = (read207 standard207 x y z : ℝ) := by
  rw [selectedV7207Standard]
  cases x <;> cases y <;> cases z <;> norm_num [deltaR210,real210,selectedV7120Class]

theorem selectedV7210Cocycle (x y z : Bool) :
    (if x then -rot210 y z else rot210 y z) - rot210 (xor x y) z +
      rot210 x (xor y z) - rot210 x y = 0 := by
  have a : π₃ (deltaR210 real210 x y z) = 0 := by
    rw [selectedV7210Transgression,selectedV7131Zero]
  cases x <;> simpa only [deltaR210,rot210,AddCircle.coe_sub,AddCircle.coe_add,
    AddCircle.coe_neg,Bool.false_eq_true,↓reduceIte] using a

def represents210 (b : Bool → Bool → ℝ) (k : cycles207) : Prop :=
  ∀ x y z, deltaR210 b x y z = (read207 k.val x y z : ℝ)

theorem selectedV7210Integral (b : Bool → Bool → ℝ) (h : ∀ x y, π₃ (b x y) = rot210 x y) :
    ∃ c : Bool → Bool → ℤ, ∀ x y, b x y = real210 x y + (c x y : ℝ) := by
  have w (x y : Bool) : ∃ n : ℤ, b x y = real210 x y + (n : ℝ) := by
    have e : π₃ (b x y - real210 x y) = 0 := by
      rw [AddCircle.coe_sub,h,rot210,sub_self]
    obtain ⟨n,l⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp e
    rw [zsmul_eq_mul,mul_one] at l
    exact ⟨n,by linarith⟩
  choose c hc using w
  exact ⟨c,hc⟩

theorem selectedV7210Bockstein (b : Bool → Bool → ℝ) (h : ∀ x y, π₃ (b x y) = rot210 x y) :
    ∃! k : cycles207, represents210 b k ∧ cls207 k = postnikov207 := by
  obtain ⟨c,e⟩ := selectedV7210Integral b h
  let k : cycles207 := ⟨standard207 + delta207 (raise207 c),
    cycles207.add_mem generator207.property (selectedV7207Square _)⟩
  have z : represents210 b k := by
    intro x y w
    have u : read207 k.val x y w = read207 standard207 x y w +
        read207 (delta207 (raise207 c)) x y w := map_add d₈ _ _
    rw [u,Int.cast_add,← selectedV7210Transgression,selectedV7207Diff,selectedV7207Lower]
    simp only [deltaR210,e,selectedV7120Diff,selectedV7120Sign]
    cases x <;> simp <;> ring
  refine ⟨k,⟨z,(selectedV7207Equal k generator207).mpr ⟨raise207 c,?_⟩⟩,?_⟩
  · change _ = standard207 + delta207 (raise207 c) - standard207
    abel
  rintro j ⟨p,_⟩
  apply Subtype.ext
  apply selectedV7207Joint
  intro x y w
  exact_mod_cast ((p x y w).symm.trans (z x y w))

theorem selectedV7210NoReal (b : Bool → Bool → ℝ) (h : ∀ x y, π₃ (b x y) = rot210 x y) :
    ¬ ∀ x y z, deltaR210 b x y z = 0 := by
  intro w
  obtain ⟨k,⟨a,e⟩,_⟩ := selectedV7210Bockstein b h
  have y : k = 0 := by
    apply Subtype.ext
    apply selectedV7207Joint
    intro i j l
    have z : (read207 k.val i j l : ℝ) = 0 := (a i j l).symm.trans (w i j l)
    have p : read207 (0 : cycles207).val i j l = 0 := map_zero d₈
    rw [p]
    exact_mod_cast z
  rw [y] at e
  exact selectedV7207Order.1 e.symm

theorem selectedV7210Pull (f : A ⟶ bar207) (x : A _⦋3⦌) :
    let e := at209 f x
    deltaR210 real210 (e.val 0 1) (e.val 1 2) (e.val 2 3) =
      (d₈ (standard207 (transport207 e 0 1) (transport207 e 1 2) (transport207 e 2 3)) : ℝ) :=
  selectedV7210Transgression _ _ _

/-! The transferred flip and its comparison homotopies. -/
def opp210 (z : Z208 n) : Z208 n := by
  refine ⟨fun i j k => -z.val i j k,?_,?_⟩
  · intro i j k a
    dsimp only
    rw [z.property.1 i j k a,neg_zero]
  intro i j k l a b c
  rw [← neg_add,← neg_add,z.property.2 i j k l a b c]

def minus210 : K208 ⟶ K208 where
  app i := TypeCat.ofHom (opp210 (n := i.unop.len))
  naturality _ _ _ := rfl

noncomputable def sign210 : C(Z₉,Z₉) := ⟨SSet.toTop.map minus210,(SSet.toTop.map minus210).hom.continuous⟩

theorem selectedV7210Sign (q : Z208 n) (x : S₆ n) :
    sign210 (R₉ K208 q x) = R₉ K208 (opp210 q) x := by
  have e := ConcreteCategory.congr_hom
    (NatTrans.congr_app (sSetTopAdj.unit.naturality minus210) (op ⦋n⦌)) q
  exact congrArg (fun v => TopCat.toSSetObjEquiv Z₉ (op ⦋n⦌) v x) e.symm

theorem selectedV7210Involution (z : Z₉) : sign210 (sign210 z) = z := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  have e : opp210 (opp210 q) = q := by
    apply Subtype.ext
    funext i j k
    exact neg_neg (q.val i j k)
  rw [selectedV7210Sign,selectedV7210Sign,e]

def swap210 : C(B₆,B₆) :=
  ⟨deck209,Continuous.subtype_mk ((continuous_fst.comp continuous_subtype_val).prodMk
    (selectedV7209NegCont.comp (continuous_snd.comp continuous_subtype_val))) _⟩

theorem selectedV7210Twice (p : B₆) : swap210 (swap210 p) = p := by
  apply Subtype.ext
  refine Prod.ext rfl (Subtype.ext ?_)
  exact neg_neg _

theorem selectedV7210Free (p : B₆) : swap210 p ≠ p := by
  intro e
  obtain ⟨t,h⟩ := p.val.2.property
  have w : -p.val.2.val t = p.val.2.val t := congrArg (fun x : B₆ => x.val.2.val t) e
  exact h (by linarith)

theorem selectedV7210NoStrict : ¬ ∃ i : Z₉ → B₆, ∀ z, swap210 (i z) = i (sign210 z) := by
  rintro ⟨i,h⟩
  let z := R₉ K208 (zeroZ208 0) (V₆ 0)
  have e : sign210 z = z := by
    have a : opp210 (zeroZ208 0) = zeroZ208 0 := by
      apply Subtype.ext
      funext u v w
      exact neg_zero
    unfold z
    rw [selectedV7210Sign,a]
  exact selectedV7210Free _ ((h z).trans (congrArg i e))

set_option maxHeartbeats 2400000 in
theorem selectedV7210Transfer (z : Z₉) : red209 (swap210 (inc209 z)) = sign210 z := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  have h : even209 (encode208 q) true = put208 (opp210 q) := by
    apply Subtype.ext
    change gauge206 (encode208 q) (fun _ => 1) = encode208 (opp210 q)
    rw [selectedV7206Constant]
    apply Subtype.ext
    refine Prod.ext rfl ?_
    funext i j k
    change (v₀ (q.val i j k)).swap = v₀ (-q.val i j k)
    simp [selectedV7120Vector]
  change red209 (deck209 (inc209 _)) = _
  rw [inc209,Classical.choose_spec selectedV7209Include n q x,selectedV7209Deck,
    red209,Classical.choose_spec selectedV7209Reduce n _ _ x,selectedV7210Sign]
  change R₉ K208 (get208 (even209 (encode208 q) true)) x = _
  rw [h,selectedV7209GetPut]

theorem selectedV7210Intertwine :
    ∃ H : C(Z₉,C(I,B₆)), ∀ z, H z 0 = swap210 (inc209 z) ∧ H z 1 = inc209 (sign210 z) := by
  obtain ⟨T,h⟩ := selectedV7209Deform
  refine ⟨T.comp (swap210.comp inc209),fun z => ⟨(h _).1,?_⟩⟩
  exact (h (swap210 (inc209 z))).2.trans (congrArg inc209 (selectedV7210Transfer z))

theorem selectedV7210Compare :
    ContinuousMap.Homotopic (red209.comp swap210) (sign210.comp red209) := by
  obtain ⟨T,h⟩ := selectedV7209Deform
  refine ⟨{ toFun := fun z => red209 (swap210 (T z.2 z.1))
            continuous_toFun := red209.continuous.comp (swap210.continuous.comp
              (continuous_eval.comp ((T.continuous.comp continuous_snd).prodMk continuous_fst)))
            map_zero_left := ?_
            map_one_left := ?_ }⟩
  · intro p
    rw [(h p).1]
    rfl
  intro p
  rw [(h p).2,selectedV7210Transfer]
  rfl

theorem selectedV7210Loop :
    ∃ (H : C(Z₉,C(I,B₆))) (a : ContinuousMap.Homotopy inc209 (swap210.comp (inc209.comp sign210)))
        (b : ContinuousMap.Homotopy (swap210.comp (inc209.comp sign210)) inc209),
      (∀ z, H z 0 = swap210 (inc209 z) ∧ H z 1 = inc209 (sign210 z)) ∧
      (∀ t z, a (t,z) = swap210 (H z t) ∧ b (t,z) = H (sign210 z) t) ∧
      (∀ z, a.trans b (0,z) = inc209 z ∧ a.trans b (1,z) = inc209 z) := by
  obtain ⟨H,h⟩ := selectedV7210Intertwine
  let a : ContinuousMap.Homotopy inc209 (swap210.comp (inc209.comp sign210)) :=
    { toFun := fun z => swap210 (H z.2 z.1)
      continuous_toFun := swap210.continuous.comp (continuous_eval.comp
        ((H.continuous.comp continuous_snd).prodMk continuous_fst))
      map_zero_left := fun z => (congrArg swap210 (h z).1).trans (selectedV7210Twice _)
      map_one_left := fun z => congrArg swap210 (h z).2 }
  let b : ContinuousMap.Homotopy (swap210.comp (inc209.comp sign210)) inc209 :=
    { toFun := fun z => H (sign210 z.2) z.1
      continuous_toFun := continuous_eval.comp
        ((H.continuous.comp (sign210.continuous.comp continuous_snd)).prodMk continuous_fst)
      map_zero_left := fun z => (h _).1
      map_one_left := fun z => (h (sign210 z)).2.trans (congrArg inc209 (selectedV7210Involution z)) }
  exact ⟨H,a,b,h,fun _ _ => ⟨rfl,rfl⟩,fun z => ⟨(a.trans b).map_zero_left z,(a.trans b).map_one_left z⟩⟩
/-! Point inverse in the realization. Work upstairs first. The
detector value at t = 1 exposes all nonzero weights of the other colour. -/
theorem selectedV7210Chart (q : D₆ n) (b : Bool) (x : S₆ n) :
    over209 (L₇ q b x) = simplex209 (c₇ q b) x := by
  change _ = simplex209 (colors209 (base207 q) b) x
  rw [selectedV7209Recover]
  apply Subtype.ext
  refine Prod.ext ?_ rfl
  have e := ConcreteCategory.congr_hom
    (NatTrans.congr_app (sSetTopAdj.unit.naturality project207) (op ⦋n⦌)) q
  exact congrArg (fun v => TopCat.toSSetObjEquiv Y₉ (op ⦋n⦌) v x) e.symm

theorem selectedV7210Detect (q : D₆ n) (b : Bool) (x : S₆ n)
    (h : over209 (L₇ q b x) = anchor209) (i : J n) (a : x.val i ≠ 0) :
    c₇ q b i = false := by
  have u : selectedV7129Signal (c₇ q b) x.val 1 =
      selectedV7129Signal (fun _ => false) x.val 1 :=
    congrArg (fun p : Up209 => p.val.2.val 1) (h.trans (selectedV7209Anchor x).symm)
  have e : selectedV7129Signal (c₇ q b) x.val 1 = ∑ j, x.val j := by
    rw [u]
    simp [selectedV7129Signal,selectedV7129Earlier,selectedV7129Sign]
  let v := fun j => selectedV7129Sign (c₇ q b j) *
    max (1 - selectedV7129Earlier (c₇ q b) x.val j) 0
  have l (j : J n) : v j ≤ 1 := by
    have w : 0 ≤ selectedV7129Earlier (c₇ q b) x.val j := by
      apply Finset.sum_nonneg
      intro k _
      exact ite_nonneg (x.property.1 k) le_rfl
    unfold v
    cases c₇ q b j
    · rw [show selectedV7129Sign false = 1 by rfl,one_mul]
      exact max_le (sub_le_self _ w) zero_le_one
    rw [show selectedV7129Sign true = -1 by rfl,neg_one_mul]
    exact (neg_nonpos.mpr (le_max_right _ _)).trans zero_le_one
  by_contra g
  have o : c₇ q b i = true := Bool.eq_true_of_not_eq_false g
  have z : v i < 1 := by
    unfold v
    rw [o,show selectedV7129Sign true = -1 by rfl,neg_one_mul]
    exact lt_of_le_of_lt (neg_nonpos.mpr (le_max_right _ _)) zero_lt_one
  have t : ∑ j, x.val j * v j < ∑ j, x.val j :=
    Finset.sum_lt_sum (fun j _ => mul_le_of_le_one_right (x.property.1 j) (l j))
      ⟨i,Finset.mem_univ _,mul_lt_of_lt_one_right (lt_of_le_of_ne (x.property.1 i) (Ne.symm a)) z⟩
  exact t.ne e

theorem selectedV7210Clear :
    ∃ r : C(B₆,B₆), ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      r (L₇ q b x) = L₇ (even209 q b).val false x := by
  obtain ⟨r,h⟩ := selectedV7137Descend (T := B₆)
    (fun _ q b x => L₇ (even209 q b).val false x) (by
      intro i j f q b x
      have e : c₇ (even209 q b).val false (f 0) = false := by
        change xor false (par₀ ((even209 q b).val.val.1 0 (f 0))) = false
        rw [(even209 q b).property]
        rfl
      have t := selectedV7136LiftMap f (even209 q b).val false x
      rw [e] at t
      refine Eq.trans ?_ t
      dsimp only [even209]
      rw [selectedV7206Gauge,selectedV7136Change]
      rfl)
  refine ⟨⟨r,selectedV7137Cont _ ?_⟩,h⟩
  intro k q b
  simp only [h]
  exact (L₇ _ _).continuous

def clear210 := Classical.choose selectedV7210Clear

theorem selectedV7210Anchor (p : B₆) : over209 (clear210 p) = anchor209 := by
  obtain ⟨n,q,b,x,rfl⟩ := selectedV7137Present p
  have h : c₇ (even209 q b).val false = fun _ => false := by
    funext i
    change xor false (par₀ ((even209 q b).val.val.1 0 i)) = false
    rw [(even209 q b).property]
    rfl
  rw [clear210,Classical.choose_spec selectedV7210Clear n q b x,
    selectedV7210Chart,h,selectedV7209Anchor]

theorem selectedV7210Fixed (p : B₆) (e : over209 p = anchor209) : clear210 p = p := by
  obtain ⟨n,q,b,x,rfl⟩ := selectedV7137Present p
  obtain ⟨u,h,a,_⟩ := selectedV7205Support x
  let r := u.toOrderHom
  have t : L₇ (P₆ r q) (c₇ q b (r 0)) x = L₇ q b x :=
    (selectedV7136LiftMap r q b x).trans (congrArg (L₇ q b) h)
  have g : (even209 (P₆ r q) (c₇ q b (r 0))).val = P₆ r q := by
    have w : c₇ q b ∘ r = fun _ => false :=
      funext fun i => selectedV7210Detect q b x e _ (a i)
    change gauge206 _ (s₀ ∘ c₇ _ _) = _
    rw [selectedV7136Change,w]
    exact selectedV7209Zero _
  rw [← t,clear210,Classical.choose_spec selectedV7210Clear n _ _ x,g,
    selectedV7210Detect q b x e (r 0) (a 0)]

theorem selectedV7210OnModel (z : Z₉) : over209 (inc209 z) = anchor209 := by
  obtain ⟨n,q,x,rfl⟩ := selectedV7143Present (K := K208) z
  rw [inc209,Classical.choose_spec selectedV7209Include n q x,selectedV7210Chart]
  exact selectedV7209Anchor x
abbrev Strict210 := {x : X₀ // proj209 x = y209}

def enter210 : C(Strict210,B₆) := by
  have h (x : Strict210) : selectedV7129Proj anchor209.val.2 = selectedV7131Real x.val := by
    rw [← selectedV7209Over]
    change _ = mat209 (proj209 x.val)
    rw [x.property]
    exact anchor209.property
  exact ⟨fun x => ⟨(x.val,anchor209.val.2),h x⟩,
    Continuous.subtype_mk (continuous_subtype_val.prodMk continuous_const) _⟩

theorem selectedV7210Enter (x : Strict210) : over209 (enter210 x) = anchor209 :=
  Subtype.ext (Prod.ext x.property rfl)

def exit210 : C(B₆,Strict210) :=
  ⟨fun p => ⟨(clear210 p).val.1,congrArg upProj209 (selectedV7210Anchor p)⟩,
    Continuous.subtype_mk (continuous_fst.comp (continuous_subtype_val.comp clear210.continuous)) _⟩

theorem selectedV7210Exit (x : Strict210) : exit210 (enter210 x) = x :=
  Subtype.ext (congrArg (fun p : B₆ => p.val.1) (selectedV7210Fixed _ (selectedV7210Enter x)))

theorem selectedV7210Return (p : B₆) : enter210 (exit210 p) = clear210 p :=
  Subtype.ext (Prod.ext rfl (congrArg (fun v : Up209 => v.val.2) (selectedV7210Anchor p).symm))

theorem selectedV7210Retract :
    ContinuousMap.Homotopic (enter210.comp exit210) (ContinuousMap.id B₆) := by
  have a : clear210.comp (inc209.comp red209) = inc209.comp red209 :=
    ContinuousMap.ext fun p => selectedV7210Fixed _ (selectedV7210OnModel (red209 p))
  have h := (ContinuousMap.Homotopic.refl clear210).comp selectedV7209CoverModel
  rw [a] at h
  rw [show enter210.comp exit210 = clear210 from ContinuousMap.ext selectedV7210Return]
  exact h.symm.trans selectedV7209CoverModel

def strictEquiv210 : ContinuousMap.HomotopyEquiv Strict210 B₆ where
  toFun := enter210
  invFun := exit210
  left_inv := by
    rw [show exit210.comp enter210 = ContinuousMap.id Strict210 from ContinuousMap.ext selectedV7210Exit]
  right_inv := selectedV7210Retract

def compare210 : ContinuousMap.HomotopyEquiv Strict210 HF209 :=
  strictEquiv210.trans coverEquiv209.symm

theorem selectedV7210Canonical (x : Strict210) :
    (compare210 x).val = (x.val,ContinuousMap.const I y209) := by
  refine Prod.ext rfl (ContinuousMap.ext ?_)
  intro t
  change upProj209 (C209 (over209 (enter210 x)) (unitInterval.symm t)) = _
  rw [selectedV7210Enter,selectedV7209Fixed]
  rfl

theorem selectedV7210Inverse (x : Strict210) : compare210.symm (compare210 x) = x := by
  change exit210 (end209 (back209 (enter210 x))) = _
  rw [selectedV7209Return,selectedV7210Exit]

def model210 : ContinuousMap.HomotopyEquiv Strict210 Z₉ :=
  strictEquiv210.trans modelEquiv209

theorem selectedV7210Strict (z : Z₉) : model210 (model210.symm z) = z := by
  change red209 (enter210 (exit210 (inc209 z))) = _
  rw [selectedV7210Return,selectedV7210Fixed _ (selectedV7210OnModel z),selectedV7209Retract]

theorem selectedV7210Triangle (x : Strict210) : fibreEquiv209 (compare210 x) = model210 x := by
  change red209 (end209 (back209 (enter210 x))) = _
  rw [selectedV7209Return]
  rfl
/-! A common weighted subdivision. The second coordinate is ordered
only on the support. All zero cells are kept during continuity proofs. -/
def clip210 (y : S₆ m) (j : J m) (s : ℝ) :=
  max (min s (pre205 y j + y.val j) - pre205 y j) 0

def mass210 (x : S₆ n) (y : S₆ m) (i : J n) (j : J m) :=
  max (min (pre205 x i + x.val i) (pre205 y j + y.val j) -
    max (pre205 x i) (pre205 y j)) 0

theorem selectedV7210Mass (x : S₆ n) (y : S₆ m) (i : J n) (j : J m) :
    mass210 x y i j = clip210 y j (pre205 x i + x.val i) - clip210 y j (pre205 x i) := by
  have h (a b c d : ℝ) (u : a ≤ b) (v : c ≤ d) :
      max (min b d - max a c) 0 = max (min b d - c) 0 - max (min a d - c) 0 := by
    rcases le_total a c with l|l
    · rw [max_eq_right l,min_eq_left (l.trans v),max_eq_right (sub_nonpos.mpr l),sub_zero]
    rw [max_eq_left l]
    rcases le_total a d with r|r
    · have e := le_min u r
      rw [min_eq_left r,max_eq_left (sub_nonneg.mpr e),
        max_eq_left (sub_nonneg.mpr (l.trans e)),max_eq_left (sub_nonneg.mpr l)]
      abel
    rw [min_eq_right (r.trans u),min_eq_right r,sub_self,max_eq_right (sub_nonpos.mpr r)]
  exact h _ _ _ _ (le_add_of_nonneg_right (x.property.1 i)) (le_add_of_nonneg_right (y.property.1 j))

theorem selectedV7210Sym (x : S₆ n) (y : S₆ m) (i : J n) (j : J m) :
    mass210 x y i j = mass210 y x j i := by
  unfold mass210
  rw [min_comm,max_comm (pre205 x i)]

theorem selectedV7210Marginal (x : S₆ n) (y : S₆ m) (j : J m) :
    ∑ i, mass210 x y i j = y.val j := by
  simp only [selectedV7210Mass]
  rw [selectedV7205Segment _ _ _ (fun _ _ _ _ => Finset.mem_univ _),x.property.2]
  obtain ⟨p,q⟩ := selectedV7205Bounds y j
  have e := y.property.1 j
  unfold clip210
  rw [min_eq_right q,min_eq_left (add_nonneg p e),add_sub_cancel_left,
    max_eq_left e,zero_sub,max_eq_right (neg_nonpos.mpr p),sub_zero]

theorem selectedV7210Block {a b : ℕ} (f : J n →o J a) (g : J m →o J b)
    (x : S₆ n) (y : S₆ m) (i : J a) (j : J b) :
    (∑ u, ∑ v, if f u = i ∧ g v = j then mass210 x y u v else 0) =
      mass210 (M₆ f x) (M₆ g y) i j := by
  have agg {r s l : ℕ} (p : J r →o J s) (z : S₆ r) (w : S₆ l) (k : J s) (t : J l) :
      (∑ u ∈ Finset.univ.filter (fun u => p u = k), mass210 z w u t) =
        mass210 (M₆ p z) w k t := by
    simp only [selectedV7210Mass]
    exact selectedV7205Fiber p z k _
  refine Eq.trans ?_ (agg f x (M₆ g y) i j)
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro u _
  by_cases a : f u = i
  · simp only [a,true_and,↓reduceIte]
    rw [selectedV7210Sym,← agg g y x j u,Finset.sum_filter]
    simp only [selectedV7210Sym x y]
  simp [a]

theorem selectedV7210Overlap (x : S₆ n) (y : S₆ m) (i : J n) (j : J m)
    (h : mass210 x y i j ≠ 0) : pre205 x i < pre205 y j + y.val j := by
  by_contra! a
  exact h (max_eq_right (sub_nonpos.mpr ((min_le_right _ _).trans (a.trans (le_max_left _ _)))))

theorem selectedV7210Order (x : S₆ n) (y : S₆ m) (i k : J n) (j l : J m)
    (h : mass210 x y i j ≠ 0) (g : mass210 x y k l ≠ 0) (a : i < k) : j ≤ l := by
  by_contra! v
  rw [selectedV7210Sym] at h
  exact (not_lt_of_ge (selectedV7205Order y l j v))
    ((selectedV7210Overlap y x j i h).trans ((selectedV7205Order x i k a).trans_lt
      (selectedV7210Overlap x y k l g)))

theorem selectedV7210Diagonal (x : S₆ n) (i j : J n) (h : mass210 x x i j ≠ 0) :
    i = j := by
  apply le_antisymm
  · exact not_lt.mp (not_le.mpr (selectedV7210Overlap x x i j h) ∘ selectedV7205Order x j i)
  rw [selectedV7210Sym x x i j] at h
  exact not_lt.mp (not_le.mpr (selectedV7210Overlap x x j i h) ∘ selectedV7205Order x i j)
structure Mesh210 (n m : ℕ) where
  d : ℕ
  E : J d ≃ J n × J m
  ord : ∀ i j, i ≤ j ↔ (E i).1 < (E j).1 ∨ ((E i).1 = (E j).1 ∧ (E i).2 ≤ (E j).2)

def mesh210 (n m : ℕ) : Mesh210 n m := by
  let D := J n ×ₗ J m
  let d := Fintype.card D - 1
  have hd : Fintype.card D = d+1 := (Nat.sub_add_cancel (Fintype.card_pos (α := D))).symm
  let e := Fintype.orderIsoFinOfCardEq D hd
  exact ⟨d,e.toEquiv.trans toLex.symm,fun i j => (e.le_iff_le).symm.trans Prod.Lex.le_iff⟩

section Mesh
variable (G : Mesh210 n m)

def row210 : J G.d →o J n :=
  ⟨fun i => (G.E i).1,fun i j h => ((G.ord i j).mp h).elim (fun a => a.le) (fun a => a.1.le)⟩

def col210 (i : J G.d) := (G.E i).2

theorem selectedV7210Sum (H : J n → J m → ℝ) :
    (∑ i, H (row210 G i) (col210 G i)) = ∑ i, ∑ j, H i j := by
  rw [← Fintype.sum_prod_type' H]
  exact Fintype.sum_equiv G.E _ _ (fun _ => rfl)

def joint210 (x : S₆ n) (y : S₆ m) : S₆ G.d := by
  refine ⟨fun i => mass210 x y (row210 G i) (col210 G i),fun _ => le_max_right _ _,?_⟩
  rw [selectedV7210Sum G (mass210 x y),Finset.sum_comm]
  simp only [selectedV7210Marginal,y.property.2]

theorem selectedV7210Joint : Continuous (fun z : S₆ n × S₆ m => joint210 G z.1 z.2) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  change Continuous (fun z : S₆ n × S₆ m => mass210 z.1 z.2 (row210 G i) (col210 G i))
  have p {a : ℕ} (k : J a) : Continuous (fun x : S₆ a => pre205 x k) := by
    unfold pre205
    apply continuous_finset_sum
    exact fun j _ => (continuous_apply j).comp continuous_subtype_val
  exact (((((p _).comp continuous_fst).add ((continuous_apply _).comp
    (continuous_subtype_val.comp continuous_fst))).min (((p _).comp continuous_snd).add
      ((continuous_apply _).comp (continuous_subtype_val.comp continuous_snd)))).sub
    (((p _).comp continuous_fst).max ((p _).comp continuous_snd))).max continuous_const

theorem selectedV7210Rows (x : S₆ n) (y : S₆ m) :
    M₆ (row210 G) (joint210 G x y) = x := by
  apply Subtype.ext
  funext i
  change FunOnFinite.linearMap ℝ ℝ (row210 G) (joint210 G x y).val i = x.val i
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  refine (selectedV7210Sum G (fun u v => if u = i then mass210 x y u v else 0)).trans ?_
  rw [Finset.sum_eq_single i]
  · simp only [↓reduceIte,selectedV7210Sym x y,selectedV7210Marginal]
  · intro j _ h
    simp [h]
  simp

theorem selectedV7210Cols (x : S₆ n) (y : S₆ m) :
    M₆ (col210 G) (joint210 G x y) = y := by
  apply Subtype.ext
  funext j
  change FunOnFinite.linearMap ℝ ℝ (col210 G) (joint210 G x y).val j = y.val j
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  refine (selectedV7210Sum G (fun u v => if v = j then mass210 x y u v else 0)).trans ?_
  rw [Finset.sum_comm,Finset.sum_eq_single j]
  · simp only [↓reduceIte,selectedV7210Marginal]
  · intro i _ h
    simp [h]
  simp

theorem selectedV7210Sorted (x : S₆ n) (y : S₆ m) (u : J G.d →o J G.d)
    (e : ∀ i, (joint210 G x y).val (u i) ≠ 0) :
    Monotone (col210 G ∘ u) := by
  intro i j h
  rcases (G.ord _ _).mp (u.monotone h) with a|a
  · exact selectedV7210Order x y _ _ _ _ (e i) (e j) a
  exact a.2

theorem selectedV7210Merge {a b : ℕ} (D : Mesh210 a b) (f : J n →o J a) (g : J m →o J b)
    (x : S₆ n) (y : S₆ m) :
    ∃ (u : J G.d →o J G.d) (v : J G.d →o J D.d),
      M₆ u (joint210 G x y) = joint210 G x y ∧
      M₆ v (joint210 G x y) = joint210 D (M₆ f x) (M₆ g y) ∧
      (∀ i, row210 D (v i) = f (row210 G (u i))) ∧
      (∀ i, col210 D (v i) = g (col210 G (u i))) := by
  let z := joint210 G x y
  obtain ⟨p,l,h,r⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let F := fun i => D.E.symm (f (row210 G i),g (col210 G i))
  have t (i) : D.E (F i) = (f (row210 G i),g (col210 G i)) := D.E.apply_symm_apply _
  have mono : Monotone (F ∘ u) := by
    intro i j a
    apply (D.ord _ _).mpr
    simp only [Function.comp_apply,t]
    rcases (f.monotone ((row210 G).monotone (u.monotone a))).lt_or_eq with b|b
    · exact Or.inl b
    exact Or.inr ⟨b,g.monotone (selectedV7210Sorted G x y u h a)⟩
  let v : J G.d →o J D.d := ⟨_,mono⟩
  refine ⟨u,v,l,?_,fun i => congrArg Prod.fst (t (u i)),fun i => congrArg Prod.snd (t (u i))⟩
  apply Subtype.ext
  funext i
  change FunOnFinite.linearMap ℝ ℝ v z.val i = mass210 _ _ (row210 D i) (col210 D i)
  rw [FunOnFinite.linearMap_apply_apply,Finset.sum_filter]
  refine Eq.trans ?_ ((selectedV7210Sum G (fun s k => if f s = row210 D i ∧ g k = col210 D i
    then mass210 x y s k else 0)).trans (selectedV7210Block f g x y _ _))
  apply Finset.sum_congr rfl
  intro j _
  by_cases b : z.val j = 0
  · change (if v j = i then z.val j else 0) = (if _ then z.val j else 0)
    simp [b]
  have a : v j = F j := congrArg F (show u j = j from r j b)
  have e : v j = i ↔ f (row210 G j) = row210 D i ∧ g (col210 G j) = col210 D i := by
    rw [a,← D.E.injective.eq_iff,t,Prod.ext_iff]
    rfl
  simp only [e]
  rfl
end Mesh
/-! Transport on two charts by changing the vertex gauge. -/
def coat210 (q : D₆ n) (b : Bool) (w : J n → Bool) :=
  gauge206 q (fun i => s₀ (xor (c₇ q b i) (w i)))

theorem selectedV7210Colour (q : D₆ n) (b : Bool) (w : J n → Bool) :
    c₇ (coat210 q b w) (w 0) = w := by
  funext i
  change xor (w 0) (par₀ (if 0 ≤ i then s₀ (xor (c₇ q b 0) (w 0)) + q.val.1 0 i - s₀ (xor (c₇ q b i) (w i)) else 0)) = w i
  rw [if_pos (Fin.zero_le _),selectedV7209Parity,selectedV7136Step q b 0 i (Fin.zero_le _)]
  cases w 0 <;> cases w i <;> cases c₇ q b 0 <;> cases par₀ (q.val.1 0 i) <;> rfl

def paint210 (q : D₆ n) (b : Bool) (w : J n → Bool) := L₇ (coat210 q b w) (w 0)

theorem selectedV7210Paint (q : D₆ n) (b : Bool) (w : J n → Bool) (x : S₆ n) :
    over209 (paint210 q b w x) = simplex209 w x := by
  rw [paint210,selectedV7210Chart,selectedV7210Colour]

theorem selectedV7210Same (q : D₆ n) (b : Bool) :
    paint210 q b (c₇ q b) = L₇ q b := by
  have h : c₇ q b 0 = b := by
    change xor b (par₀ (q.val.1 0 0)) = b
    rw [q.property.1 0 0 le_rfl]
    cases b <;> rfl
  have r : coat210 q b (c₇ q b) = q := by
    unfold coat210
    simp only [Bool.xor_self]
    exact selectedV7209Zero _
  rw [paint210,r,h]

theorem selectedV7210Refine (q : D₆ n) (b : Bool) (w : J n → Bool)
    (f : J m →o J n) (x : S₆ m) :
    paint210 q b w (M₆ f x) = paint210 (P₆ f q) (c₇ q b (f 0)) (w ∘ f) x := by
  rw [paint210,← selectedV7136LiftMap,selectedV7210Colour,paint210,coat210,coat210,
    selectedV7206Gauge,selectedV7136Change]
  rfl

def weave210 {d : ℕ} (q : D₆ n) (b : Bool) (w : J m → Bool)
    (r : J d →o J n) (c : J d → J m) :=
  paint210 (P₆ r q) (c₇ q b (r 0)) (w ∘ c)

theorem selectedV7210Weave {d e : ℕ} (q : D₆ n) (b : Bool) (w : J m → Bool)
    (r : J d →o J n) (c : J d → J m) (p : J e →o J d) (x : S₆ e) :
    weave210 q b w r c (M₆ p x) = weave210 q b w (r.comp p) (c ∘ p) x := by
  rw [weave210,selectedV7210Refine,selectedV7136Change]
  rfl

def send210 (q : D₆ n) (b : Bool) (w : J m → Bool) (x : S₆ n) (y : S₆ m) :=
  let G := mesh210 n m
  weave210 q b w (row210 G) (col210 G) (joint210 G x y)

theorem selectedV7210Send {a d : ℕ} (q : D₆ a) (b : Bool) (w : J d → Bool)
    (f : J n →o J a) (g : J m →o J d) (x : S₆ n) (y : S₆ m) :
    send210 (P₆ f q) (c₇ q b (f 0)) (w ∘ g) x y = send210 q b w (M₆ f x) (M₆ g y) := by
  let G := mesh210 n m
  let D := mesh210 a d
  obtain ⟨u,v,l,r,e,h⟩ := selectedV7210Merge G D f g x y
  have p : (row210 D).comp v = f.comp ((row210 G).comp u) := DFunLike.ext _ _ e
  have s : col210 D ∘ v = g ∘ (col210 G ∘ u) := funext h
  dsimp only [send210]
  rw [← l,← r,selectedV7210Weave,selectedV7210Weave,p,s,weave210,selectedV7136Change]
  rfl

theorem selectedV7210Target (q : D₆ n) (b : Bool) (w : J m → Bool) (x : S₆ n) (y : S₆ m) :
    over209 (send210 q b w x y) = simplex209 w y := by
  let G := mesh210 n m
  let z := joint210 G x y
  obtain ⟨p,h,e,_⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let c : J G.d →o J m := ⟨_,selectedV7210Sorted G x y u e⟩
  have j : M₆ u z = z := h
  have a : M₆ c z = y := by
    change M₆ (col210 G ∘ u) z = y
    rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Cols]
  change over209 (weave210 q b w (row210 G) (col210 G) z) = _
  rw [← j,selectedV7210Weave,weave210,selectedV7210Paint]
  exact (selectedV7209Simplex w c z).symm.trans (congrArg (simplex209 w) a)

theorem selectedV7210Identity (q : D₆ n) (b : Bool) (x : S₆ n) :
    send210 q b (c₇ q b) x x = L₇ q b x := by
  let G := mesh210 n n
  let z := joint210 G x x
  obtain ⟨p,h,e,_⟩ := selectedV7205Support z
  let u := p.toOrderHom
  let r := (row210 G).comp u
  have j : M₆ u z = z := h
  have a : M₆ r z = x := by
    change M₆ (row210 G ∘ u) z = x
    rw [← _root_.stdSimplex.map_comp_apply,j,selectedV7210Rows]
  have d : col210 G ∘ u = ⇑r :=
    funext fun i => (selectedV7210Diagonal x (r i) (col210 G (u i)) (e i)).symm
  change weave210 q b (c₇ q b) (row210 G) (col210 G) z = _
  rw [← j,selectedV7210Weave,weave210,d]
  change paint210 (P₆ r q) (c₇ q b (r 0)) (c₇ q b ∘ r) z = _
  rw [← selectedV7136Change,selectedV7210Same,selectedV7136LiftMap,a]
/-! Two descents. For a locally compact parameter space, curry first
along a single base chart, then along the parameter. No assumption that
products of arbitrary quotient maps are quotient maps. -/
theorem selectedV7210Right (q : D₆ n) (b : Bool) (x : S₆ n) :
    ∃ R : Up209 → B₆, ∀ k (e : Bar207 k) (a : Bool) (y : S₆ k),
      R (chart209 e a y) = send210 q b (colors209 e a) x y := by
  apply selectedV7209UpDescend (fun _ e a => send210 q b (colors209 e a) x)
  intro i j f e a y
  have z : c₇ q b 0 = b := by
    change xor b (par₀ (q.val.1 0 0)) = b
    rw [q.property.1 0 0 le_rfl]
    cases b <;> rfl
  have l := selectedV7210Send q b (colors209 e a) (OrderHom.id : J n →o J n) f x y
  have id' : M₆ (OrderHom.id : J n →o J n) x = x := _root_.stdSimplex.map_id_apply x
  change send210 q (c₇ q b 0) _ _ _ = _ at l
  rw [z,id'] at l
  rw [selectedV7209Colors]
  exact l

def right210 (q : D₆ n) (b : Bool) (x : S₆ n) := Classical.choose (selectedV7210Right q b x)

theorem selectedV7210Left :
    ∃ R : B₆ → Up209 → B₆, ∀ k (q : D₆ k) (b : Bool) (x : S₆ k),
      R (L₇ q b x) = right210 q b x := by
  apply selectedV7137Descend (fun _ => right210)
  intro i j f q b x
  funext z
  obtain ⟨k,e,a,y,rfl⟩ := selectedV7209UpPresent z
  simp only [right210,Classical.choose_spec (selectedV7210Right _ _ _)]
  have l := selectedV7210Send q b (colors209 e a) f (OrderHom.id : J k →o J k) x y
  have id' : M₆ (OrderHom.id : J k →o J k) y = y := _root_.stdSimplex.map_id_apply y
  rw [id'] at l
  exact l

def retag210 := Classical.choose selectedV7210Left

theorem selectedV7210Compute (q : D₆ n) (b : Bool) (e : Bar207 m) (a : Bool)
    (x : S₆ n) (y : S₆ m) :
    retag210 (L₇ q b x) (chart209 e a y) = send210 q b (colors209 e a) x y := by
  rw [retag210,Classical.choose_spec selectedV7210Left n q b x,right210,
    Classical.choose_spec (selectedV7210Right q b x) m e a y]

theorem selectedV7210Over (p : B₆) (z : Up209) : over209 (retag210 p z) = z := by
  obtain ⟨n,q,b,x,rfl⟩ := selectedV7137Present p
  obtain ⟨m,e,a,y,rfl⟩ := selectedV7209UpPresent z
  rw [selectedV7210Compute,selectedV7210Target,selectedV7209Recover]

theorem selectedV7210Unit (p : B₆) : retag210 p (over209 p) = p := by
  obtain ⟨n,q,b,x,rfl⟩ := selectedV7137Present p
  have h : over209 (L₇ q b x) = chart209 (base207 q) b x :=
    (selectedV7210Chart q b x).trans (DFunLike.congr_fun (selectedV7209Recover (base207 q) b) x)
  rw [h,selectedV7210Compute]
  exact selectedV7210Identity q b x

theorem selectedV7210Cell (e : Bar207 n) (a : Bool) :
    Continuous (fun z : B₆ × S₆ n => retag210 z.1 (chart209 e a z.2)) := by
  have c (p : B₆) : Continuous (fun y => retag210 p (chart209 e a y)) := by
    obtain ⟨m,q,b,x,rfl⟩ := selectedV7137Present p
    simp only [selectedV7210Compute]
    exact (weave210 q b (colors209 e a) _ _).continuous.comp
      ((selectedV7210Joint (mesh210 m n)).comp (continuous_const.prodMk continuous_id))
  let D := fun p : B₆ => (⟨_,c p⟩ : C(S₆ n,B₆))
  have h : Continuous D := by
    apply selectedV7137Cont
    intro m q b
    apply ContinuousMap.continuous_of_continuous_uncurry
    change Continuous (fun z : S₆ m × S₆ n => retag210 (L₇ q b z.1) (chart209 e a z.2))
    simp only [selectedV7210Compute]
    exact (weave210 q b (colors209 e a) _ _).continuous.comp (selectedV7210Joint (mesh210 m n))
  exact continuous_eval.comp ((h.comp continuous_fst).prodMk continuous_snd)

theorem selectedV7210Continuous {P : Type} [TopologicalSpace P] [LocallyCompactSpace P]
    (u : C(P,B₆)) (v : C(P,Up209)) : Continuous (fun x => retag210 (u x) (v x)) := by
  have c (y : Up209) : Continuous (fun x => retag210 (u x) y) := by
    obtain ⟨m,e,a,z,rfl⟩ := selectedV7209UpPresent y
    exact (selectedV7210Cell e a).comp (u.continuous.prodMk continuous_const)
  let D := fun y : Up209 => (⟨_,c y⟩ : C(P,B₆))
  have h : Continuous D := by
    apply continuous_def.mpr
    intro W o
    apply selectedV7209UpOpen
    intro n e a
    change IsOpen ((fun x => D (chart209 e a x)) ⁻¹' W)
    apply o.preimage
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (selectedV7210Cell e a).comp ((u.continuous.comp continuous_snd).prodMk continuous_fst)
  exact continuous_eval.comp ((h.comp v.continuous).prodMk continuous_id)
/-! Stationary lifting, in particular the Serre lifting property with
every finite cube, including dimension zero. -/
variable {P : Type} [TopologicalSpace P]

def lifts210 (g : C(P,X₀)) (H : C(I × P,Y₉)) : Prop :=
  ∃ L : C(I × P,X₀), (∀ x, L (0,x) = g x) ∧ (∀ t x, proj209 (L (t,x)) = H (t,x)) ∧
    ∀ x, (∀ t, H (t,x) = H (0,x)) → ∀ t, L (t,x) = g x

theorem selectedV7210Lift [LocallyCompactSpace P]
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x))
    (a : C(P,B₆)) (u : ∀ x, p₇ (a x) = g x) : lifts210 g H := by
  let c := selectedV7209UpCover
  let f := over209.comp a
  have e (x) : H (0,x) = upProj209 (f x) :=
    (h x).trans (congrArg proj209 (u x).symm)
  let y := c.liftHomotopy H f e
  have r (t x) : upProj209 (y (t,x)) = H (t,x) :=
    congrFun (c.liftHomotopy_lifts H f e) (t,x)
  let k : C(I × P,B₆) := ⟨fun z => a z.2,a.continuous.comp continuous_snd⟩
  let L : C(I × P,X₀) := ⟨fun z => p₇ (retag210 (k z) (y z)),
    selectedV7131Cover.continuous.comp (selectedV7210Continuous k y)⟩
  have z (x) : L (0,x) = g x := by
    change p₇ (retag210 (a x) (y (0,x))) = g x
    rw [show y (0,x) = over209 (a x) from c.liftHomotopy_zero H f e x,selectedV7210Unit,u]
  refine ⟨L,z,fun t x => (congrArg upProj209 (selectedV7210Over (a x) (y (t,x)))).trans
    (r t x),?_⟩
  intro x w t
  have eq := c.const_of_comp (show Continuous (fun s => y (s,x)) from
    y.continuous.comp (continuous_id.prodMk continuous_const))
    (fun s v => ((r s x).trans (w s)).trans ((r v x).trans (w v)).symm) t 0
  exact (congrArg (fun p => p₇ (retag210 (a x) p)) eq).trans (z x)

theorem selectedV7210Contract (g : C(P,X₀)) (x : P)
    (T : C(I × P,P)) (a : ∀ z, T (0,z) = x) (b : ∀ z, T (1,z) = z) :
    ∃ v : C(P,B₆), ∀ z, p₇ (v z) = g z := by
  let q := (selectedV7131Double (g x)).fiberHomeomorph false
  let c := selectedV7131Cover
  let d := ContinuousMap.const P q.val
  have h (z) : g.comp T (0,z) = p₇ (d z) :=
    (congrArg g (a z)).trans (show p₇ q.val = g x from q.property).symm
  let U := c.liftHomotopy (g.comp T) d h
  refine ⟨⟨fun z => U (1,z),U.continuous.comp (continuous_const.prodMk continuous_id)⟩,?_⟩
  intro z
  exact (congrFun (c.liftHomotopy_lifts (g.comp T) d h) (1,z)).trans (congrArg g (b z))

theorem selectedV7210Serre (n : ℕ) (g : C((Fin n → I),X₀)) (H : C(I × (Fin n → I),Y₉))
    (h : ∀ x, H (0,x) = proj209 (g x)) : lifts210 g H := by
  let T : C(I × (Fin n → I),(Fin n → I)) :=
    ⟨fun z i => z.1 * z.2 i,continuous_pi fun i =>
      continuous_fst.mul ((continuous_apply i).comp continuous_snd)⟩
  obtain ⟨v,u⟩ := selectedV7210Contract g (fun _ => 0) T
    (fun x => funext fun i => zero_mul (x i)) (fun x => funext fun i => one_mul (x i))
  exact selectedV7210Lift g H h v u
/-! Simultaneous change of sheet. Using xor, rather than an integer
difference of the two lifts, makes the transport independent of the
initial sheet. No global lift of the initial map is required. -/
def flip210 : C(Up209,Up209) :=
  ⟨fun p => ⟨(p.val.1,neg209 p.val.2),(selectedV7209Neg _).trans p.property⟩,
    Continuous.subtype_mk ((continuous_fst.comp continuous_subtype_val).prodMk
    (selectedV7209NegCont.comp (continuous_snd.comp continuous_subtype_val))) _⟩

theorem selectedV7210Flip (e : Bar207 n) (b : Bool) (x : S₆ n) :
    flip210 (chart209 e b x) = chart209 e (!b) x := by
  obtain ⟨q,rfl⟩ := selectedV7207OntoBase n e
  have h (a : Bool) : over209 (L₇ q a x) = chart209 (base207 q) a x :=
    (selectedV7210Chart q a x).trans (DFunLike.congr_fun (selectedV7209Recover (base207 q) a) x)
  change flip210 (chart209 (base207 q) b x) = chart209 (base207 q) (!b) x
  rw [← h,← h,← selectedV7209Deck]
  rfl

theorem selectedV7210PaintFlip (q : D₆ n) (b : Bool) (w : J n → Bool) (x : S₆ n) :
    paint210 q (!b) (fun i => !(w i)) x = deck209 (paint210 q b w x) := by
  have h : coat210 q (!b) (fun i => !(w i)) = coat210 q b w := by
    unfold coat210
    congr 1
    funext i
    rw [selectedV7209Flip]
    dsimp only
    cases c₇ q b i <;> cases w i <;> rfl
  rw [paint210,h,paint210,selectedV7209Deck]

theorem selectedV7210Equivariant (p : B₆) (y : Up209) :
    retag210 (deck209 p) (flip210 y) = deck209 (retag210 p y) := by
  obtain ⟨n,q,b,x,rfl⟩ := selectedV7137Present p
  obtain ⟨m,e,a,z,rfl⟩ := selectedV7209UpPresent y
  have h : colors209 e (!a) = fun i => !(colors209 e a i) := by
    funext i
    unfold colors209
    cases a <;> cases e.val 0 i <;> rfl
  rw [selectedV7209Deck,selectedV7210Flip,selectedV7210Compute,selectedV7210Compute,h]
  dsimp only [send210,weave210]
  rw [selectedV7209Flip]
  exact selectedV7210PaintFlip _ _ _ _

theorem selectedV7210Sheets (p q : B₆) (h : p₇ q = p₇ p) : q = p ∨ q = deck209 p := by
  let a := (selectedV7131Double (p₇ p)).fiberHomeomorph
  let u : Bool → ↥(p₇ ⁻¹' {p₇ p}) := fun b => if b then ⟨deck209 p,rfl⟩ else ⟨p,rfl⟩
  have v : Function.Injective u := by
    intro b c e
    have w := congrArg Subtype.val e
    cases b <;> cases c
    · rfl
    · exact (selectedV7210Free p w.symm).elim
    · exact (selectedV7210Free p w).elim
    rfl
  obtain ⟨b,e⟩ := Finite.surjective_of_injective (a.symm.injective.comp v) (a.symm ⟨q,h⟩)
  have t := congrArg Subtype.val (a.symm.injective e)
  cases b
  · exact Or.inl t.symm
  exact Or.inr t.symm
def run210 (γ : C(I,Y₉)) (p : B₆) (h : γ 0 = proj209 (p₇ p)) : C(I,X₀) :=
  let y := selectedV7209UpCover.liftPath γ (over209 p) h
  ⟨fun t => p₇ (retag210 p (y t)),selectedV7131Cover.continuous.comp
    (selectedV7210Continuous (ContinuousMap.const I p) y)⟩

theorem selectedV7210Independent (γ : C(I,Y₉)) (p q : B₆) (e : p₇ q = p₇ p)
    (h : γ 0 = proj209 (p₇ p)) (k : γ 0 = proj209 (p₇ q)) :
    run210 γ q k = run210 γ p h := by
  rcases selectedV7210Sheets p q e with a|a
  · subst q
    rfl
  subst q
  let c := selectedV7209UpCover
  let y := c.liftPath γ (over209 p) h
  have u : flip210.comp y = c.liftPath γ (over209 (deck209 p)) k :=
    (c.eq_liftPath_iff' k).mpr ⟨c.liftPath_lifts γ (over209 p) h,
      congrArg flip210 (c.liftPath_zero γ (over209 p) h)⟩
  apply ContinuousMap.ext
  intro t
  change p₇ (retag210 (deck209 p) (c.liftPath γ (over209 (deck209 p)) k t)) =
    p₇ (retag210 p (y t))
  rw [← u,ContinuousMap.comp_apply,selectedV7210Equivariant]
  rfl

theorem selectedV7210Local (g : C(P,X₀)) (x : P) :
    ∃ U : Set P, x ∈ U ∧ IsOpen U ∧ ∃ a : C(↥U,B₆), ∀ z, p₇ (a z) = g z.val := by
  obtain ⟨_,V,h,o,_,D,w⟩ := selectedV7131Double (g x)
  let U := g ⁻¹' V
  let t : C(↥U,↥V) := ⟨fun z => ⟨g z.val,z.property⟩,
    Continuous.subtype_mk (g.continuous.comp continuous_subtype_val) _⟩
  let a : C(↥U,B₆) := ⟨fun z => (D.symm (t z,false)).val,
    continuous_subtype_val.comp (D.symm.continuous.comp
      (t.continuous.prodMk continuous_const))⟩
  refine ⟨U,h,o.preimage g.continuous,a,?_⟩
  intro z
  have l := w (D.symm (t z,false))
  rw [D.apply_symm_apply] at l
  exact l.symm

def path210 (H : C(I × P,Y₉)) (x : P) : C(I,Y₉) :=
  H.comp ((ContinuousMap.id I).prodMk (ContinuousMap.const I x))

theorem selectedV7210Family [LocallyCompactSpace P]
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x))
    (a : P → B₆) (l : ∀ x, p₇ (a x) = g x) :
    Continuous (fun x => run210 (path210 H x) (a x)
      ((h x).trans (congrArg proj209 (l x).symm))) := by
  apply continuous_iff_continuousAt.mpr
  intro x
  obtain ⟨U,hx,o,b,e⟩ := selectedV7210Local g x
  letI : LocallyCompactSpace ↥U := o.locallyCompactSpace
  refine ContinuousOn.continuousAt (s := U) ?_ (o.mem_nhds hx)
  apply continuousOn_iff_continuous_restrict.mpr
  let F : C(I × ↥U,Y₉) := ⟨fun z => H (z.1,z.2.val),
    H.continuous.comp (continuous_fst.prodMk (continuous_subtype_val.comp continuous_snd))⟩
  have k (z : ↥U) : F (0,z) = upProj209 (over209.comp b z) :=
    (h z.val).trans (congrArg proj209 (e z).symm)
  let W := selectedV7209UpCover.liftHomotopy F (over209.comp b) k
  let d : C(I × ↥U,B₆) := ⟨fun z => b z.2,b.continuous.comp continuous_snd⟩
  have r : Continuous (fun z : ↥U => run210 (path210 H z.val) (b z) (k z)) := by
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (selectedV7131Cover.continuous.comp (selectedV7210Continuous d W)).comp continuous_swap
  refine r.congr ?_
  intro z
  exact selectedV7210Independent (path210 H z.val) (a z.val) (b z)
    ((e z).trans (l z.val).symm) _ _

theorem selectedV7210Regular (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x))
    (a : P → B₆) (l : ∀ x, p₇ (a x) = g x)
    (c : Continuous (fun x => run210 (path210 H x) (a x)
      ((h x).trans (congrArg proj209 (l x).symm)))) : lifts210 g H := by
  let f := fun x => run210 (path210 H x) (a x) ((h x).trans (congrArg proj209 (l x).symm))
  let L : C(I × P,X₀) := ⟨fun z => f z.2 z.1,continuous_eval.comp
    ((c.comp continuous_snd).prodMk continuous_fst)⟩
  let d := selectedV7209UpCover
  have k (x) : path210 H x 0 = upProj209 (over209 (a x)) :=
    (h x).trans (congrArg proj209 (l x).symm)
  let y := fun x => d.liftPath (path210 H x) (over209 (a x)) (k x)
  have r (t x) : upProj209 (y x t) = H (t,x) := congrFun (d.liftPath_lifts _ _ (k x)) t
  have z (x) : L (0,x) = g x := by
    change p₇ (retag210 (a x) (y x 0)) = _
    rw [show y x 0 = over209 (a x) from d.liftPath_zero _ _ (k x),selectedV7210Unit,l]
  refine ⟨L,z,fun t x => (congrArg upProj209 (selectedV7210Over (a x) (y x t))).trans
    (r t x),?_⟩
  intro x w t
  have eq := d.const_of_comp (y x).continuous
    (fun s v => ((r s x).trans (w s)).trans ((r v x).trans (w v)).symm) t 0
  exact (congrArg (fun p => p₇ (retag210 (a x) p)) eq).trans (z x)

theorem selectedV7210LocallyCompact [LocallyCompactSpace P]
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x)) : lifts210 g H := by
  let a := fun x => ((selectedV7131Double (g x)).fiberHomeomorph false).val
  have l (x) : p₇ (a x) = g x := ((selectedV7131Double (g x)).fiberHomeomorph false).property
  exact selectedV7210Regular g H h a l (selectedV7210Family g H h a l)

theorem selectedV7210Generated [CompactlyGeneratedSpace P]
    (g : C(P,X₀)) (H : C(I × P,Y₉)) (h : ∀ x, H (0,x) = proj209 (g x)) : lifts210 g H := by
  let a := fun x => ((selectedV7131Double (g x)).fiberHomeomorph false).val
  have l (x) : p₇ (a x) = g x := ((selectedV7131Double (g x)).fiberHomeomorph false).property
  apply selectedV7210Regular g H h a l
  apply continuous_from_compactlyGeneratedSpace
  intro K _ _ _ v hv
  let d : C(K,P) := ⟨v,hv⟩
  let F : C(I × K,Y₉) := ⟨fun z => H (z.1,v z.2),
    H.continuous.comp (continuous_fst.prodMk (hv.comp continuous_snd))⟩
  exact selectedV7210Family (g.comp d) F (fun x => h (v x)) (a ∘ v) (fun x => l (v x))
/-! Pull the observed half-turn back along any simplicial map.
A normalized *real cocycle* lifting it is equivalent to solvability
of the integral obstruction on that source. -/
def value210 (b : A _⦋2⦌ → ℝ) (x : A _⦋n⦌) (i j k : J n) :=
  if h : i ≤ j ∧ j ≤ k then b (sub209 x (tri209 i j k h.1 h.2)) else 0

def realTest210 (f : A ⟶ bar207) (b : A _⦋2⦌ → ℝ) : Prop :=
  (∀ x, π₃ (b x) = rot210 ((at209 f x).val 0 1) ((at209 f x).val 1 2)) ∧
  (∀ (n : ℕ) (x : A _⦋n⦌) (i j k : J n), j ≤ i ∨ k ≤ j → value210 b x i j k = 0) ∧
  ∀ x : A _⦋3⦌,
    let v := value210 b x
    v 0 1 2 + v 0 2 3 = (if (at209 f x).val 0 1 then -v 1 2 3 else v 1 2 3) + v 0 1 3

def shifted210 (f : A ⟶ bar207) (c : Co210 A 2) (x : A _⦋2⦌) :=
  real210 ((at209 f x).val 0 1) ((at209 f x).val 1 2) + (d₈ (c x) : ℝ)

theorem selectedV7210Shifted (c : Co210 A 2) (f : A ⟶ bar207) (x : A _⦋n⦌)
    (i j k : J n) (a : i ≤ j) (b : j ≤ k) :
    value210 (shifted210 f c) x i j k =
      real210 ((at209 f x).val i j) ((at209 f x).val j k) + (d₈ (co209 c x i j k) : ℝ) := by
  rw [value210,dif_pos ⟨a,b⟩,shifted210,selectedV7209Sub,co209,dif_pos ⟨a,b⟩]
  rfl

theorem selectedV7210ThinIff (c : Co210 A 2) (f : A ⟶ bar207) (x : A _⦋n⦌)
    (i j k : J n) (h : j ≤ i ∨ k ≤ j) :
    value210 (shifted210 f c) x i j k = 0 ↔ co209 c x i j k = 0 := by
  by_cases v : i ≤ j ∧ j ≤ k
  · have z : real210 ((at209 f x).val i j) ((at209 f x).val j k) = 0 := by
      rcases h with a|a
      · rw [(at209 f x).property.1 i j a]
        rfl
      rw [(at209 f x).property.1 j k a]
      simp [real210]
    rw [selectedV7210Shifted c f x i j k v.1 v.2,z,zero_add,Int.cast_eq_zero]
    exact ⟨fun w => selectedV7205Winding.1 (w.trans (map_zero d₈).symm),fun w => by rw [w,map_zero]⟩
  simp [value210,co209,v]

theorem selectedV7210Tetra (x y z : Bool) (a b c d : M₂) :
    (real210 x y + (d₈ a : ℝ)) + (real210 (xor x y) z + (d₈ b : ℝ)) =
      (if x then -(real210 y z + (d₈ c : ℝ)) else real210 y z + (d₈ c : ℝ)) +
        (real210 x (xor y z) + (d₈ d : ℝ)) ↔
      a + b = action206 (p₀ x) c + d + standard207 (p₀ x) (p₀ y) (p₀ z) := by
  have e := selectedV7210Transgression x y z
  unfold deltaR210 read207 at e
  have j : Function.Injective (fun a : M₂ => (d₈ a : ℝ)) :=
    Int.cast_injective.comp selectedV7205Winding.1
  have k (u v : M₂) : (d₈ u : ℝ) = (d₈ v : ℝ) ↔ u = v := j.eq_iff
  refine Iff.trans ?_ (k (a+b) (action206 (p₀ x) c + d + standard207 (p₀ x) (p₀ y) (p₀ z)))
  simp only [map_add,selectedV7207Action,Int.cast_add,selectedV7120Sign]
  cases x <;> simp only [Bool.false_eq_true,↓reduceIte,Int.cast_neg] at e ⊢ <;>
    constructor <;> intro h <;> linarith

theorem selectedV7210RealIff (f : A ⟶ bar207) (c : Co210 A 2) :
    realTest210 f (shifted210 f c) ↔ test209 f c := by
  have u (x : A _⦋2⦌) :
      π₃ (shifted210 f c x) = rot210 ((at209 f x).val 0 1) ((at209 f x).val 1 2) := by
    rw [shifted210,AddCircle.coe_add,selectedV7131Zero,add_zero]
    rfl
  rw [realTest210,and_iff_right u,test209]
  refine and_congr ?_ (forall_congr' fun x => ?_)
  · exact forall_congr' fun _ => forall_congr' fun x => forall_congr' fun i =>
      forall_congr' fun j => forall_congr' fun k => forall_congr' fun h =>
        selectedV7210ThinIff c f x i j k h
  dsimp only
  rw [selectedV7210Shifted _ _ _ 0 1 2 (by decide) (by decide),
    selectedV7210Shifted _ _ _ 0 2 3 (by decide) (by decide),
    selectedV7210Shifted _ _ _ 1 2 3 (by decide) (by decide),
    selectedV7210Shifted _ _ _ 0 1 3 (by decide) (by decide),
    (at209 f x).property.2 0 1 2 (by decide) (by decide),
    (at209 f x).property.2 1 2 3 (by decide) (by decide)]
  exact selectedV7210Tetra _ _ _ _ _ _ _

theorem selectedV7210BocksteinLift (f : A ⟶ bar207) :
    (∃ b, realTest210 f b) ↔ ∃ s : A ⟶ N₆, s ≫ project207 = f := by
  rw [← selectedV7209Exact]
  constructor
  · rintro ⟨b,h⟩
    have e (x : A _⦋2⦌) : ∃ v : M₂, b x =
        real210 ((at209 f x).val 0 1) ((at209 f x).val 1 2) + (d₈ v : ℝ) := by
      have w : π₃ (b x - real210 ((at209 f x).val 0 1) ((at209 f x).val 1 2)) = 0 := by
        rw [AddCircle.coe_sub,h.1,rot210,sub_self]
      obtain ⟨n,l⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp w
      rw [zsmul_eq_mul,mul_one] at l
      obtain ⟨v,rfl⟩ := selectedV7205Winding.2 n
      exact ⟨v,by linarith⟩
    choose c hc using e
    refine ⟨c,(selectedV7210RealIff f c).mp ?_⟩
    rwa [show shifted210 f c = b from (funext hc).symm]
  rintro ⟨c,h⟩
  exact ⟨_,(selectedV7210RealIff f c).mpr h⟩

theorem selectedV7210Obstruction : ¬ ∃ b, realTest210 (𝟙 bar207) b :=
  fun h => selectedV7207NoRightInverse ((selectedV7210BocksteinLift _).mp h)

theorem selectedV7210Realize (f : A ⟶ bar207) (h : ∃ b, realTest210 f b) :
    ∃ s : SSet.toTop.obj A ⟶ X₀, s ≫ p₉ = SSet.toTop.map f := by
  obtain ⟨s,rfl⟩ := (selectedV7210BocksteinLift f).mp h
  exact ⟨_,(SSet.toTop.map_comp s project207).symm⟩
/-! Consequences on actual realized sources. -/
theorem selectedV7210CompactlyGenerated (K : SSet.{0}) :
    CompactlyGeneratedSpace (SSet.toTop.obj K) := by
  apply compactlyGeneratedSpace_of_continuous_maps
  intro Y _ F h
  apply continuous_def.mpr
  intro U o
  apply selectedV7143Open
  intro n q
  exact o.preimage (h (S₆ n) (R₉ K q) (R₉ K q).continuous)

theorem selectedV7210Straighten [CompactlyGeneratedSpace P] (u : C(P,Y₉)) :
    (∃ s : C(P,X₀), ContinuousMap.Homotopic (proj209.comp s) u) ↔
      ∃ s : C(P,X₀), proj209.comp s = u := by
  constructor
  · rintro ⟨s,⟨H⟩⟩
    obtain ⟨L,_,p,_⟩ := selectedV7210Generated s H.toContinuousMap H.map_zero_left
    exact ⟨⟨fun x => L (1,x),L.continuous.comp (continuous_const.prodMk continuous_id)⟩,
      ContinuousMap.ext fun x => (p 1 x).trans (H.map_one_left x)⟩
  rintro ⟨s,rfl⟩
  exact ⟨s,ContinuousMap.Homotopic.refl _⟩

noncomputable def realized210 (f : A ⟶ bar207) : C(SSet.toTop.obj A,Y₉) :=
  ⟨SSet.toTop.map f,(SSet.toTop.map f).hom.continuous⟩

theorem selectedV7210BaseChange (f : A ⟶ bar207) :
    ((∃ s : C(SSet.toTop.obj A,X₀), ContinuousMap.Homotopic (proj209.comp s) (realized210 f)) ↔
      ∃ s : C(SSet.toTop.obj A,X₀), proj209.comp s = realized210 f) ∧
    ((∃ b, realTest210 f b) → ∃ s : C(SSet.toTop.obj A,X₀), proj209.comp s = realized210 f) := by
  letI : CompactlyGeneratedSpace (SSet.toTop.obj A) := selectedV7210CompactlyGenerated A
  refine ⟨selectedV7210Straighten _,?_⟩
  intro h
  obtain ⟨s,e⟩ := selectedV7210Realize f h
  exact ⟨s.hom,ContinuousMap.ext fun x => ConcreteCategory.congr_hom e x⟩

theorem selectedV7210SplitTest :
    (∀ n (g : C((Fin n → I),X₀)) (H : C(I × (Fin n → I),Y₉)),
      (∀ x, H (0,x) = proj209 (g x)) → lifts210 g H) ∧
    ¬ ∃ s : C(Y₉,X₀), ContinuousMap.Homotopic (proj209.comp s) (ContinuousMap.id Y₉) := by
  letI : CompactlyGeneratedSpace Y₉ := selectedV7210CompactlyGenerated bar207
  refine ⟨selectedV7210Serre,fun h => ?_⟩
  obtain ⟨s,e⟩ := (selectedV7210Straighten (ContinuousMap.id Y₉)).mp h
  exact selectedV7209NoSection ⟨s,fun x => DFunLike.congr_fun e x⟩
/-! The point comparison is not confined to the distinguished vertex.
The auxiliary point of the double cover remains an explicit parameter. -/
def replace210 (z : Up209) : C(B₆,B₆) := by
  refine ⟨fun p => retag210 p z,selectedV7137Cont _ ?_⟩
  intro n q b
  exact selectedV7210Continuous (L₇ q b) (ContinuousMap.const _ z)

theorem selectedV7210AtAnchor :
    ContinuousMap.Homotopic (replace210 anchor209) (ContinuousMap.id B₆) := by
  have a : (replace210 anchor209).comp (inc209.comp red209) = inc209.comp red209 := by
    apply ContinuousMap.ext
    intro p
    change retag210 (inc209 (red209 p)) anchor209 = inc209 (red209 p)
    rw [← selectedV7210OnModel (red209 p),selectedV7210Unit]
  have h := (ContinuousMap.Homotopic.refl (replace210 anchor209)).comp selectedV7209CoverModel
  rw [a] at h
  exact h.symm.trans selectedV7209CoverModel

theorem selectedV7210Replace (z : Up209) :
    ContinuousMap.Homotopic (replace210 z) (ContinuousMap.id B₆) := by
  let H := fun p : B₆ => (⟨fun t => retag210 p (C209 z t),
    selectedV7210Continuous (ContinuousMap.const I p) (C209 z)⟩ : C(I,B₆))
  have h : Continuous H := by
    apply selectedV7137Cont
    intro n q b
    apply ContinuousMap.continuous_of_continuous_uncurry
    let F : C(S₆ n × I,B₆) := ⟨fun v => L₇ q b v.1,(L₇ q b).continuous.comp continuous_fst⟩
    let D : C(S₆ n × I,Up209) := ⟨fun v => C209 z v.2,(C209 z).continuous.comp continuous_snd⟩
    exact selectedV7210Continuous F D
  refine ContinuousMap.Homotopic.trans ?_ selectedV7210AtAnchor
  exact ⟨{ toFun := fun u => H u.2 u.1
           continuous_toFun := continuous_eval.comp ((h.comp continuous_snd).prodMk continuous_fst)
           map_zero_left := fun p => congrArg (retag210 p) (selectedV7209C z).1
           map_one_left := fun p => congrArg (retag210 p) (selectedV7209C z).2 }⟩

abbrev Fibre210 (y : Y₉) := {x : X₀ // proj209 x = y}

def above210 (z : Up209) : C(Fibre210 (upProj209 z),B₆) := by
  have h (x : Fibre210 (upProj209 z)) : selectedV7129Proj z.val.2 = selectedV7131Real x.val := by
    rw [← selectedV7209Over]
    change _ = mat209 (proj209 x.val)
    rw [x.property]
    exact z.property
  exact ⟨fun x => ⟨(x.val,z.val.2),h x⟩,
    Continuous.subtype_mk (continuous_subtype_val.prodMk continuous_const) _⟩

def below210 (z : Up209) : C(B₆,Fibre210 (upProj209 z)) :=
  ⟨fun p => ⟨(replace210 z p).val.1,congrArg upProj209 (selectedV7210Over p z)⟩,
    Continuous.subtype_mk (continuous_fst.comp (continuous_subtype_val.comp
      (replace210 z).continuous)) _⟩

theorem selectedV7210Back (z : Up209) (x : Fibre210 (upProj209 z)) :
    below210 z (above210 z x) = x := by
  have e : over209 (above210 z x) = z := Subtype.ext (Prod.ext x.property rfl)
  have a : retag210 (above210 z x) z = above210 z x :=
    (congrArg (retag210 (above210 z x)) e.symm).trans (selectedV7210Unit _)
  exact Subtype.ext (congrArg (fun p : B₆ => p.val.1) a)

theorem selectedV7210Forward (z : Up209) :
    (above210 z).comp (below210 z) = replace210 z :=
  ContinuousMap.ext fun p => Subtype.ext (Prod.ext rfl
    (congrArg (fun v : Up209 => v.val.2) (selectedV7210Over p z).symm))

def atEquiv210 (z : Up209) : ContinuousMap.HomotopyEquiv (Fibre210 (upProj209 z)) B₆ where
  toFun := above210 z
  invFun := below210 z
  left_inv := by
    rw [show (below210 z).comp (above210 z) = ContinuousMap.id _ from
      ContinuousMap.ext (selectedV7210Back z)]
  right_inv := by
    rw [selectedV7210Forward]
    exact selectedV7210Replace z

theorem selectedV7210AllFibres (y : Y₉) :
    Nonempty (ContinuousMap.HomotopyEquiv (Fibre210 y) Z₉) := by
  obtain ⟨z,h⟩ := (selectedV7209UpDouble y).fiberHomeomorph false
  change upProj209 z = y at h
  rw [← h]
  exact ⟨(atEquiv210 z).trans modelEquiv209⟩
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
#print axioms selectedV7210XY
#print axioms selectedV7210Slice
#print axioms selectedV7210Edge
#print axioms selectedV7210Wall
#print axioms selectedV7210Const
#print axioms selectedV7210Prism
#print axioms selectedV7210Thin
#print axioms selectedV7210Activated
#print axioms selectedV7210Delta
#print axioms selectedV7210Norm
#print axioms selectedV7210Endpoint
#print axioms selectedV7210Tube
#print axioms selectedV7210Equal
#print axioms selectedV7210Relative
#print axioms selectedV7210Classify
#print axioms selectedV7210Origin
#print axioms selectedV7210Half
#print axioms selectedV7210Observed
#print axioms selectedV7210Transgression
#print axioms selectedV7210Cocycle
#print axioms selectedV7210Integral
#print axioms selectedV7210Bockstein
#print axioms selectedV7210NoReal
#print axioms selectedV7210Pull
#print axioms selectedV7210Sign
#print axioms selectedV7210Involution
#print axioms selectedV7210Twice
#print axioms selectedV7210Free
#print axioms selectedV7210NoStrict
#print axioms selectedV7210Transfer
#print axioms selectedV7210Intertwine
#print axioms selectedV7210Compare
#print axioms selectedV7210Loop
#print axioms selectedV7210Chart
#print axioms selectedV7210Detect
#print axioms selectedV7210Clear
#print axioms selectedV7210Anchor
#print axioms selectedV7210Fixed
#print axioms selectedV7210OnModel
#print axioms selectedV7210Enter
#print axioms selectedV7210Exit
#print axioms selectedV7210Return
#print axioms selectedV7210Retract
#print axioms selectedV7210Canonical
#print axioms selectedV7210Inverse
#print axioms selectedV7210Strict
#print axioms selectedV7210Triangle
#print axioms selectedV7210Mass
#print axioms selectedV7210Sym
#print axioms selectedV7210Marginal
#print axioms selectedV7210Block
#print axioms selectedV7210Overlap
#print axioms selectedV7210Order
#print axioms selectedV7210Diagonal
#print axioms selectedV7210Sum
#print axioms selectedV7210Joint
#print axioms selectedV7210Rows
#print axioms selectedV7210Cols
#print axioms selectedV7210Sorted
#print axioms selectedV7210Merge
#print axioms selectedV7210Colour
#print axioms selectedV7210Paint
#print axioms selectedV7210Same
#print axioms selectedV7210Refine
#print axioms selectedV7210Weave
#print axioms selectedV7210Send
#print axioms selectedV7210Target
#print axioms selectedV7210Identity
#print axioms selectedV7210Right
#print axioms selectedV7210Left
#print axioms selectedV7210Compute
#print axioms selectedV7210Over
#print axioms selectedV7210Unit
#print axioms selectedV7210Cell
#print axioms selectedV7210Continuous
#print axioms selectedV7210Lift
#print axioms selectedV7210Contract
#print axioms selectedV7210Serre
#print axioms selectedV7210Flip
#print axioms selectedV7210PaintFlip
#print axioms selectedV7210Equivariant
#print axioms selectedV7210Sheets
#print axioms selectedV7210Independent
#print axioms selectedV7210Local
#print axioms selectedV7210Family
#print axioms selectedV7210Regular
#print axioms selectedV7210LocallyCompact
#print axioms selectedV7210Generated
#print axioms selectedV7210Shifted
#print axioms selectedV7210ThinIff
#print axioms selectedV7210Tetra
#print axioms selectedV7210RealIff
#print axioms selectedV7210BocksteinLift
#print axioms selectedV7210Obstruction
#print axioms selectedV7210Realize
#print axioms selectedV7210CompactlyGenerated
#print axioms selectedV7210Straighten
#print axioms selectedV7210BaseChange
#print axioms selectedV7210SplitTest
#print axioms selectedV7210AtAnchor
#print axioms selectedV7210Replace
#print axioms selectedV7210Back
#print axioms selectedV7210Forward
#print axioms selectedV7210AllFibres
end
end KUOS.Architecture.QiC60KanV7210
