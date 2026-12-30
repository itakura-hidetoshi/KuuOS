import KUOS.Architecture.QiC60KanV7_212

/-! Singular frames, signed descent and strict recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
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

local notation "D₇" => selectedV7137FiberSet
local notation "E₉" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "V" => (ℝ → ℂ)
local notation "E" a:max => (AddCircle.toCircle a : ℂ)

/- At a point there are two sheets. No continuity is required of a
choice of labels on the entire space. -/
structure Point213 where
  p : B₆
  v : V
  mem : v ∈ D₇ p

def tag213 (s : Point213) := orient212 (over209 s.p)
def bit213 (s t : Point213) := xor (tag213 s) (tag213 t)
abbrev same213 (s t : Point213) := p₇ s.p = p₇ t.p
def sign213 {G : Type} [Neg G] (b : Bool) (x : G) := if b then -x else x
def rel213 (s t : Point213) (b : Bool) (a : A₁) : Prop :=
  if b then t.p = deck209 s.p ∧ matches209 s.p s.v t.v a
  else t.p = s.p ∧ ∀ i, t.v i = E a * s.v i

theorem selectedV7213Tag (s t : Point213) (h : same213 s t) :
    if bit213 s t then t.p = deck209 s.p else t.p = s.p := by
  rcases selectedV7210Sheets s.p t.p h.symm with e|e
  · unfold bit213 tag213
    rw [e,Bool.xor_self]
    rfl
  have a : tag213 t = !(tag213 s) := by
    unfold tag213
    rw [e]
    exact selectedV7212Flip _
  unfold bit213
  rw [a]
  cases tag213 s <;> exact e

theorem selectedV7213Exists (s t : Point213) (h : same213 s t) :
    ∃ a, rel213 s t (bit213 s t) a := by
  have q := selectedV7213Tag s t h
  cases e : bit213 s t
  · rw [e] at q
    have j : t.p = s.p := q
    obtain ⟨z,r,_⟩ := selectedV7137Torsor s.p s.v t.v s.mem (j ▸ t.mem)
    refine ⟨E₉.symm z,?_⟩
    change t.p = s.p ∧ ∀ i, t.v i = E (E₉.symm z) * s.v i
    refine ⟨j,fun i => ?_⟩
    have w : AddCircle.toCircle (E₉.symm z) = z := E₉.apply_symm_apply _
    rw [w,← r]
    rfl
  rw [e] at q
  have j : t.p = deck209 s.p := q
  obtain ⟨a,r⟩ := selectedV7209Ratio s.p s.v t.v s.mem (j ▸ t.mem)
  refine ⟨a,?_⟩
  change t.p = deck209 s.p ∧ matches209 s.p s.v t.v a
  exact ⟨j,r⟩

theorem selectedV7213Unique (s t : Point213) {b : Bool} {a d : A₁}
    (x : rel213 s t b a) (y : rel213 s t b d) : a = d := by
  cases b
  · change t.p = s.p ∧ ∀ i, t.v i = E a * s.v i at x
    change t.p = s.p ∧ ∀ i, t.v i = E d * s.v i at y
    obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ s.mem).2
    apply (E₉).injective
    rw [AddCircle.homeomorphCircle_apply,AddCircle.homeomorphCircle_apply]
    exact Subtype.ext (mul_right_cancel₀ hi ((x.2 i).symm.trans (y.2 i)))
  change t.p = deck209 s.p ∧ matches209 s.p s.v t.v a at x
  change t.p = deck209 s.p ∧ matches209 s.p s.v t.v d at y
  exact selectedV7209Unique s.mem (x.1 ▸ t.mem) x.2 y.2

open scoped Classical in
def phase213 (s t : Point213) :=
  if h : same213 s t then Classical.choose (selectedV7213Exists s t h) else 0

theorem selectedV7213Rel (s t : Point213) (h : same213 s t) :
    rel213 s t (bit213 s t) (phase213 s t) := by
  rw [phase213,dif_pos h]
  exact Classical.choose_spec (selectedV7213Exists s t h)

theorem selectedV7213Compose (s t u : Point213) (b c : Bool) (a d : A₁)
    (x : rel213 s t b a) (y : rel213 t u c d) :
    rel213 s u (xor b c) (a + sign213 b d + rot210 b c) := by
  have z (r l : Bool) (h : (r && l) = false) : rot210 r l = 0 := by
    simp [rot210,real210,h]
  cases b <;> cases c
  · change t.p = s.p ∧ ∀ i, t.v i = E a * s.v i at x
    change u.p = t.p ∧ ∀ i, u.v i = E d * t.v i at y
    rw [z false false rfl,add_zero]
    change u.p = s.p ∧ ∀ i, u.v i = E (a+d) * s.v i
    refine ⟨y.1.trans x.1,fun i => ?_⟩
    rw [y.2,x.2,AddCircle.toCircle_add,Circle.coe_mul]
    ring
  · change t.p = s.p ∧ ∀ i, t.v i = E a * s.v i at x
    change u.p = deck209 t.p ∧ matches209 t.p t.v u.v d at y
    rw [z false true rfl,add_zero]
    change u.p = deck209 s.p ∧ matches209 s.p s.v u.v (a+d)
    refine ⟨y.1.trans (congrArg deck209 x.1),fun i j => ?_⟩
    rw [← x.1,y.2,x.2,AddCircle.toCircle_add,Circle.coe_mul]
    ring
  · change t.p = deck209 s.p ∧ matches209 s.p s.v t.v a at x
    change u.p = t.p ∧ ∀ i, u.v i = E d * t.v i at y
    rw [z true false rfl,add_zero]
    change u.p = deck209 s.p ∧ matches209 s.p s.v u.v (a + -d)
    refine ⟨y.1.trans x.1,fun i j => ?_⟩
    have e : E a = E (a + -d) * E d := by
      rw [← Circle.coe_mul,← AddCircle.toCircle_add,show a + -d + d = a by abel]
    rw [x.2,y.2,e]
    ring
  change t.p = deck209 s.p ∧ matches209 s.p s.v t.v a at x
  change u.p = deck209 t.p ∧ matches209 t.p t.v u.v d at y
  have k : u.p = s.p := y.1.trans ((congrArg deck209 x.1).trans (selectedV7210Twice _))
  rw [selectedV7210Half]
  change u.p = s.p ∧ ∀ i, u.v i = E (a + -d + half209) * s.v i
  refine ⟨k,fun i => ?_⟩
  obtain ⟨j,hj⟩ := (selectedV7137Regular _ _ t.mem).2
  have w := selectedV7209Reverse x.2 j i
  rw [← x.1,y.2] at w
  have l : E (half209 + a) = E d * E (a + -d + half209) := by
    rw [← Circle.coe_mul,← AddCircle.toCircle_add,show d + (a + -d + half209) = half209 + a by abel]
  rw [l] at w
  apply mul_left_cancel₀ (mul_ne_zero (AddCircle.toCircle d).coe_ne_zero hj)
  calc
    _ = E d * (t.v j * u.v i) := by ring
    _ = _ := w.trans (by ring)

theorem selectedV7213Law (s t u : Point213) (h : same213 s t) (k : same213 t u) :
    phase213 s u = phase213 s t + sign213 (bit213 s t) (phase213 t u) +
      rot210 (bit213 s t) (bit213 t u) := by
  have e : bit213 s u = xor (bit213 s t) (bit213 t u) := by
    unfold bit213
    cases tag213 s <;> cases tag213 t <;> cases tag213 u <;> rfl
  have r := selectedV7213Rel s u (show p₇ s.p = p₇ u.p from Eq.trans h k)
  rw [e] at r
  exact selectedV7213Unique _ _ r (selectedV7213Compose _ _ _ _ _ _ _
    (selectedV7213Rel s t h) (selectedV7213Rel t u k))


structure Fr213 (n : ℕ) where
  p : C(S₆ n,B₆)
  v : C(S₆ n,V)
  mem : ∀ x, v x ∈ D₇ (p x)

def at213 (s : Fr213 n) (x : S₆ n) : Point213 := ⟨s.p x,s.v x,s.mem x⟩
def proj213 (s : Fr213 n) : C(S₆ n,X₀) :=
  ⟨fun x => p₇ (s.p x),selectedV7131Cover.continuous.comp s.p.continuous⟩
def cut213 (s : Fr213 n) (f : J m →o J n) : Fr213 m :=
  let r : C(S₆ m,S₆ n) := ⟨M₆ f,_root_.stdSimplex.continuous_map f⟩
  ⟨s.p.comp r,s.v.comp r,fun x => s.mem (r x)⟩
def col213 (s : Fr213 n) (i : J n) := tag213 (at213 s (V₆ i))

theorem selectedV7213Frame (g : C(S₆ n,X₀)) :
    ∃ s : Fr213 n, proj213 s = g ∧ col213 s 0 = false := by
  obtain ⟨p,h⟩ := selectedV7212TotalLift g
  have w : ∃ u : C(S₆ n,B₆), (∀ x, p₇ (u x) = g x) ∧
      orient212 (over209 (u (V₆ 0))) = false := by
    cases e : orient212 (over209 (p (V₆ 0)))
    · exact ⟨p,h,e⟩
    refine ⟨swap210.comp p,h,?_⟩
    change orient212 (flip210 (over209 (p (V₆ 0)))) = false
    rw [selectedV7212Flip,e]
    rfl
  obtain ⟨u,a,b⟩ := w
  obtain ⟨v,r⟩ := selectedV7209Frame u
  exact ⟨⟨u,v,r⟩,ContinuousMap.ext a,b⟩

def pick213 (g : C(S₆ n,X₀)) := Classical.choose (selectedV7213Frame g)
theorem selectedV7213Pick (g : C(S₆ n,X₀)) :
    proj213 (pick213 g) = g ∧ col213 (pick213 g) 0 = false :=
  Classical.choose_spec (selectedV7213Frame g)

def root213 (x : X₀) := at213 (pick213 (ContinuousMap.const (S₆ 0) x)) (V₆ 0)
def alpha213 (s : Point213) := phase213 s (root213 (p₇ s.p))

theorem selectedV7213Root (x : X₀) : p₇ (root213 x).p = x ∧ tag213 (root213 x) = false :=
  ⟨DFunLike.congr_fun (selectedV7213Pick (ContinuousMap.const (S₆ 0) x)).1 (V₆ 0),
    (selectedV7213Pick (ContinuousMap.const (S₆ 0) x)).2⟩

theorem selectedV7213Alpha (s t : Point213) (h : same213 s t) :
    alpha213 s = phase213 s t + sign213 (bit213 s t) (alpha213 t) +
      rot210 (bit213 s t) (tag213 t) := by
  have a := selectedV7213Law s t (root213 (p₇ t.p)) h (selectedV7213Root _).1.symm
  have r : bit213 t (root213 (p₇ t.p)) = tag213 t := by
    rw [bit213,(selectedV7213Root _).2]
    cases tag213 t <;> rfl
  rw [r] at a
  unfold alpha213
  rw [h]
  exact a

theorem selectedV7213Bit (s t : Fr213 n) (h : proj213 s = proj213 t) (x y : S₆ n) :
    bit213 (at213 s x) (at213 t x) = bit213 (at213 s y) (at213 t y) := by
  have w (z) : p₇ (t.p z) = p₇ (s.p z) := DFunLike.congr_fun h.symm z
  rcases selectedV7210Sheets _ _ (w (V₆ 0)) with e|e
  · have k := selectedV7212TotalUnique s.p t.p w e
    change xor (orient212 (over209 (s.p x))) (orient212 (over209 (t.p x))) =
      xor (orient212 (over209 (s.p y))) (orient212 (over209 (t.p y)))
    rw [k,Bool.xor_self,Bool.xor_self]
  have k := selectedV7212TotalUnique (swap210.comp s.p) t.p w e
  have u (z) : tag213 (at213 t z) = !(tag213 (at213 s z)) := by
    change orient212 (over209 (t.p z)) = _
    rw [k]
    exact selectedV7212Flip _
  rw [bit213,bit213,u,u]
  cases tag213 (at213 s x) <;> cases tag213 (at213 s y) <;> rfl

theorem selectedV7213Continuous (s t : Fr213 n) (h : proj213 s = proj213 t) :
    Continuous (fun x => phase213 (at213 s x) (at213 t x)) := by
  let a := fun x => phase213 (at213 s x) (at213 t x)
  have r (x) : rel213 (at213 s x) (at213 t x)
      (bit213 (at213 s (V₆ 0)) (at213 t (V₆ 0))) (a x) := by
    rw [selectedV7213Bit s t h (V₆ 0) x]
    exact selectedV7213Rel _ _ (DFunLike.congr_fun h x)
  have c : Continuous fun x => (AddCircle.toCircle (a x) : ℂ) := by
    apply continuous_iff_continuousAt.mpr
    intro x
    obtain ⟨i,hi⟩ := (selectedV7137Regular _ _ (s.mem x)).2
    obtain ⟨j,hj⟩ := (selectedV7137Regular _ _ (t.mem x)).2
    cases e : bit213 (at213 s (V₆ 0)) (at213 t (V₆ 0))
    · have w (z) : t.v z i = E (a z) * s.v z i := by
        have y := r z
        rw [e] at y
        change _ ∧ ∀ k, t.v z k = E (a z) * s.v z k at y
        exact y.2 i
      have b := (continuous_apply i).comp s.v.continuous
      refine ((((continuous_apply i).comp t.v.continuous).continuousAt.div
        b.continuousAt hi)).congr_of_eventuallyEq ?_
      filter_upwards [b.continuousAt.eventually_ne hi] with z hz
      exact (eq_div_iff hz).mpr (w z).symm
    have w (z) : pair209 (s.p z) i j = E (a z) * (s.v z i * t.v z j) := by
      have y := r z
      rw [e] at y
      change _ ∧ matches209 (s.p z) (s.v z) (t.v z) (a z) at y
      exact y.2 i j
    let d := fun z => s.v z i * t.v z j
    have cd : Continuous d := ((continuous_apply i).comp s.v.continuous).mul
      ((continuous_apply j).comp t.v.continuous)
    have k : d x ≠ 0 := mul_ne_zero hi hj
    refine (((selectedV7209Continuous i j).comp s.p.continuous).continuousAt.div
      cd.continuousAt k).congr_of_eventuallyEq ?_
    filter_upwards [cd.continuousAt.eventually_ne k] with z hz
    exact (eq_div_iff hz).mpr (w z).symm
  have w : Continuous (fun x => E₉ (a x)) := by
    simp only [AddCircle.homeomorphCircle_apply]
    exact continuous_induced_rng.mpr c
  exact (E₉.symm.continuous.comp w).congr (fun x => E₉.symm_apply_apply (a x))

theorem selectedV7213Real (x : A₁) : ∃ r : ℝ, π₃ r = x :=
  QuotientAddGroup.mk'_surjective (AddSubgroup.zmultiples (1 : ℝ)) x

def real213 (x : A₁) := Classical.choose (selectedV7213Real x)
theorem selectedV7213Mod (x : A₁) : π₃ (real213 x) = x :=
  Classical.choose_spec (selectedV7213Real x)

theorem selectedV7213Gap (s t : Fr213 n) (h : proj213 s = proj213 t) :
    ∃ a : C(S₆ n,ℝ), ∀ x, π₃ (a x) = phase213 (at213 s x) (at213 t x) := by
  let g : C(S₆ n,A₁) := ⟨_,selectedV7213Continuous s t h⟩
  let o : S₆ n := V₆ 0
  let H : C(I × S₆ n,S₆ n) := ⟨fun z => selectedV7133Line o z.2 z.1,by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₆ n => (1 - z.1.val) • o.val + z.1.val • z.2.val)
    fun_prop⟩
  have a (x) : H (0,x) = o := (selectedV7133Line o x).source
  have b (x) : H (1,x) = x := (selectedV7133Line o x).target
  let c := AddCircle.isCoveringMap_coe (1 : ℝ)
  let d := ContinuousMap.const (S₆ n) (real213 (g o))
  have e (z) : g.comp H (0,z) = π₃ (d z) :=
    (congrArg g (a z)).trans (selectedV7213Mod _).symm
  let U := c.liftHomotopy (g.comp H) d e
  refine ⟨⟨fun z => U (1,z),U.continuous.comp (continuous_const.prodMk continuous_id)⟩,?_⟩
  intro z
  exact (congrFun (c.liftHomotopy_lifts (g.comp H) d e) (1,z)).trans (congrArg g (b z))

open scoped Classical in
def gap213 (s t : Fr213 n) : C(S₆ n,ℝ) :=
  if h : proj213 s = proj213 t then Classical.choose (selectedV7213Gap s t h)
  else ContinuousMap.const _ 0

theorem selectedV7213GapMod (s t : Fr213 n) (h : proj213 s = proj213 t) (x : S₆ n) :
    π₃ (gap213 s t x) = phase213 (at213 s x) (at213 t x) := by
  rw [gap213,dif_pos h]
  exact Classical.choose_spec (selectedV7213Gap s t h) x

#print axioms selectedV7213Tag
#print axioms selectedV7213Exists
#print axioms selectedV7213Unique
#print axioms selectedV7213Rel
#print axioms selectedV7213Compose
#print axioms selectedV7213Law
#print axioms selectedV7213Frame
#print axioms selectedV7213Pick
#print axioms selectedV7213Root
#print axioms selectedV7213Alpha
#print axioms selectedV7213Bit
#print axioms selectedV7213Continuous
#print axioms selectedV7213Real
#print axioms selectedV7213Mod
#print axioms selectedV7213Gap
#print axioms selectedV7213GapMod
end
end KUOS.Architecture.QiC60KanV7213
