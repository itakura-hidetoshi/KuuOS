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
    exact selectedV7210Wall H x (selectedV7123Tuple i j k k a b le_rfl)
      (selectedV7123Tuple (n := 1) 0 0 0 1 le_rfl le_rfl (by decide)) (.inr (.inr rfl))
  have h₂ : U i j a + Q = T (L j k b) + P :=
    selectedV7210Wall H x (selectedV7123Tuple i j j k a le_rfl b)
      (selectedV7123Tuple (n := 1) 0 0 1 1 le_rfl (by decide) le_rfl) (.inr (.inl rfl))
  have h₃ : L i j a + Q = co209 (face209 t.val) x i j k + L i k (a.trans b) := by
    rw [← r,co209,dif_pos ⟨a,b⟩]
    have u : L i j a + Q = action206 (transport207 (at209 f x) i i)
        (face209 (SSet.ι₁ ≫ H.val) (sub209 x (tri209 i j k a b))) + L i k (a.trans b) :=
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
    rw [read,diff210,selectedV7210Activated _ _ 0 1 (by decide),
      selectedV7210Activated _ _ 1 2 (by decide),selectedV7210Activated _ _ 0 2 (by decide),
      if_pos rfl,if_pos rfl,if_pos rfl,map_zero,add_zero,sub_zero,add_zero]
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
end
end KUOS.Architecture.QiC60KanV7210
