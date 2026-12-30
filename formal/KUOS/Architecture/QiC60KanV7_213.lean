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
    exact selectedV7212Flip (over209 s.p)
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
    refine ⟨(E₉).symm z,?_⟩
    change t.p = s.p ∧ ∀ i, t.v i = E ((E₉).symm z) * s.v i
    refine ⟨j,fun i => ?_⟩
    have w : AddCircle.toCircle ((E₉).symm z) = z := by
      rw [← AddCircle.homeomorphCircle_apply (one_ne_zero : (1 : ℝ) ≠ 0),
        (E₉).apply_symm_apply]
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
    exact selectedV7212Flip (over209 (s.p z))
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
  exact ((E₉).symm.continuous.comp w).congr (fun x => (E₉).symm_apply_apply (a x))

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


def bitAt213 (s t : Fr213 n) := bit213 (at213 s (V₆ 0)) (at213 t (V₆ 0))

theorem selectedV7213Xor (s t u : Fr213 n) :
    bitAt213 s u = xor (bitAt213 s t) (bitAt213 t u) := by
  unfold bitAt213 bit213
  cases tag213 (at213 s (V₆ 0)) <;> cases tag213 (at213 t (V₆ 0)) <;>
    cases tag213 (at213 u (V₆ 0)) <;> rfl

theorem selectedV7213Sign (b : Bool) (a : ℝ) :
    π₃ (sign213 b a) = sign213 b (π₃ a) := by
  cases b
  · rfl
  change π₃ (-a) = -(π₃ a)
  rw [AddCircle.coe_neg]

theorem selectedV7213Const (f : S₆ n → ℝ) (hf : Continuous f) (a : A₁)
    (h : ∀ z, π₃ (f z) = a) (x y : S₆ n) : f x = f y := by
  let l := selectedV7133Line x y
  have w : f (l 0) = f (l 1) := (AddCircle.isCoveringMap_coe (1 : ℝ)).const_of_comp
    (hf.comp l.continuous) (fun z r => (h (l z)).trans (h (l r)).symm) 0 1
  rwa [l.source,l.target] at w

def defect213 (s t u : Fr213 n) (x : S₆ n) :=
  gap213 s u x - gap213 s t x - sign213 (bitAt213 s t) (gap213 t u x)

theorem selectedV7213Defect (s t u : Fr213 n) (h : proj213 s = proj213 t)
    (k : proj213 t = proj213 u) (x : S₆ n) :
    π₃ (defect213 s t u x) = rot210 (bitAt213 s t) (bitAt213 t u) := by
  rw [defect213,AddCircle.coe_sub,AddCircle.coe_sub,selectedV7213Sign,
    selectedV7213GapMod _ _ (h.trans k),selectedV7213GapMod _ _ h,selectedV7213GapMod _ _ k,
    selectedV7213Law (at213 s x) (at213 t x) (at213 u x) (DFunLike.congr_fun h x) (DFunLike.congr_fun k x),
    selectedV7213Bit s t h x (V₆ 0),selectedV7213Bit t u k x (V₆ 0)]
  unfold bitAt213
  abel

theorem selectedV7213Stable (s t u : Fr213 n) (h : proj213 s = proj213 t)
    (k : proj213 t = proj213 u) (x y : S₆ n) :
    defect213 s t u x = defect213 s t u y := by
  apply selectedV7213Const _ _ _ (selectedV7213Defect s t u h k)
  unfold defect213 sign213
  split <;> fun_prop

theorem selectedV7213Four (s t u v : Fr213 n) (x : S₆ n) :
    defect213 s t u x + defect213 s u v x =
      sign213 (bitAt213 s t) (defect213 t u v x) + defect213 s t v x := by
  unfold defect213
  rw [selectedV7213Xor s t u]
  cases bitAt213 s t <;> cases bitAt213 t u <;> simp [sign213] <;> abel

def inc213 (s t : Fr213 n) (x y : S₆ n) := gap213 s t y - gap213 s t x

theorem selectedV7213Inc (s t u : Fr213 n) (h : proj213 s = proj213 t)
    (k : proj213 t = proj213 u) (x y : S₆ n) :
    inc213 s u x y = inc213 s t x y + sign213 (bitAt213 s t) (inc213 t u x y) := by
  have w := selectedV7213Stable s t u h k x y
  unfold defect213 at w
  unfold inc213
  cases e : bitAt213 s t <;> simp [e,sign213] at w ⊢ <;>
    linarith

def fee213 (t : Fr213 1) := real213 (alpha213 (at213 t (V₆ 1)) - alpha213 (at213 t (V₆ 0)))
def pay213 (s t : Fr213 1) :=
  inc213 s t (V₆ 0) (V₆ 1) + sign213 (bitAt213 s t) (fee213 t)
def raw213 (s : Fr213 1) := pay213 s (pick213 (proj213 s))

theorem selectedV7213Raw (s t : Fr213 1) (h : proj213 s = proj213 t) :
    raw213 s = inc213 s t (V₆ 0) (V₆ 1) + sign213 (bitAt213 s t) (raw213 t) := by
  unfold raw213 pay213
  rw [h,selectedV7213Inc _ t _ h (selectedV7213Pick _).1.symm,selectedV7213Xor s t (pick213 (proj213 t))]
  cases bitAt213 s t <;> cases bitAt213 t (pick213 (proj213 t)) <;>
    simp [sign213] <;> abel

theorem selectedV7213RawMod (s : Fr213 1) :
    π₃ (raw213 s) = alpha213 (at213 s (V₆ 1)) - alpha213 (at213 s (V₆ 0)) -
      rot210 (col213 s 0) (xor (col213 s 0) (col213 s 1)) := by
  let t := pick213 (proj213 s)
  have h : proj213 s = proj213 t := (selectedV7213Pick _).1.symm
  have z : tag213 (at213 t (V₆ 0)) = false := (selectedV7213Pick _).2
  have a (i : J 1) : bit213 (at213 s (V₆ i)) (at213 t (V₆ i)) = col213 s 0 := by
    rw [selectedV7213Bit s t h _ (V₆ 0),bit213,z]
    cases e : tag213 (at213 s (V₆ 0)) <;> rw [col213,e] <;> rfl
  have b : tag213 (at213 t (V₆ 1)) = xor (col213 s 0) (col213 s 1) := by
    rw [← a 1,bit213,col213]
    cases tag213 (at213 s (V₆ 1)) <;> cases tag213 (at213 t (V₆ 1)) <;> rfl
  have w (i : J 1) := selectedV7213Alpha (at213 s (V₆ i)) (at213 t (V₆ i))
    (DFunLike.congr_fun h (V₆ i))
  change π₃ (pay213 s t) = _
  rw [pay213,inc213,fee213,AddCircle.coe_add,AddCircle.coe_sub,selectedV7213Sign,
    selectedV7213Mod,selectedV7213GapMod _ _ h,selectedV7213GapMod _ _ h,
    w 1,w 0,bitAt213,a 1,a 0,z,b,show rot210 (col213 s 0) false = 0 by
      simp [rot210,real210]]
  cases col213 s 0 <;> simp [sign213] <;> abel


theorem selectedV7213Cut (s : Fr213 n) (f : J m →o J n) (i : J m) :
    at213 (cut213 s f) (V₆ i) = at213 s (V₆ (f i)) := by
  change at213 s (M₆ f (V₆ i)) = _
  rw [_root_.stdSimplex.map_vertex]

theorem selectedV7213Cuts {l : ℕ} (s : Fr213 n) (f : J m →o J n) (r : J l →o J m) :
    cut213 (cut213 s f) r = cut213 s (f.comp r) := by
  have w : (fun x : S₆ l => M₆ f (M₆ r x)) = fun x => M₆ (f.comp r) x := by
    funext x
    rw [_root_.stdSimplex.map_comp_apply]
    rfl
  let a : C(S₆ l,S₆ n) := ⟨_,(_root_.stdSimplex.continuous_map f).comp
    (_root_.stdSimplex.continuous_map r)⟩
  let b : C(S₆ l,S₆ n) := ⟨M₆ (f.comp r),_root_.stdSimplex.continuous_map _⟩
  exact congrArg (fun c : C(S₆ l,S₆ n) =>
    (⟨s.p.comp c,s.v.comp c,fun x => s.mem (c x)⟩ : Fr213 l))
    (show a = b from ContinuousMap.ext (congrFun w))

theorem selectedV7213Pull (s t : Fr213 n) (h : proj213 s = proj213 t) (f : J 1 →o J n) :
    raw213 (cut213 s f) = inc213 s t (V₆ (f 0)) (V₆ (f 1)) +
      sign213 (bitAt213 s t) (raw213 (cut213 t f)) := by
  have k : proj213 (cut213 s f) = proj213 (cut213 t f) :=
    ContinuousMap.ext fun x => DFunLike.congr_fun h (M₆ f x)
  let d := fun x => gap213 (cut213 s f) (cut213 t f) x - gap213 s t (M₆ f x)
  have hd : Continuous d := (gap213 _ _).continuous.sub
    ((gap213 s t).continuous.comp (_root_.stdSimplex.continuous_map f))
  have e (x) : π₃ (d x) = 0 := by
    unfold d
    rw [AddCircle.coe_sub,selectedV7213GapMod _ _ k,selectedV7213GapMod _ _ h]
    exact sub_self _
  have w := selectedV7213Const d hd 0 e (V₆ 0) (V₆ 1)
  unfold d at w
  rw [_root_.stdSimplex.map_vertex,_root_.stdSimplex.map_vertex] at w
  have b : bitAt213 (cut213 s f) (cut213 t f) = bitAt213 s t :=
    selectedV7213Bit s t h (M₆ f (V₆ 0)) (V₆ 0)
  rw [selectedV7213Raw _ _ k,b]
  congr 1
  unfold inc213
  linarith

def edge213 (s : Fr213 n) (i j : J n) (a : i ≤ j) :=
  raw213 (cut213 s (seg208 i j a)) - raw213 (cut213 s (seg208 i i le_rfl))

theorem selectedV7213Edge (s t : Fr213 n) (h : proj213 s = proj213 t)
    (i j : J n) (a : i ≤ j) :
    edge213 s i j a = inc213 s t (V₆ i) (V₆ j) + sign213 (bitAt213 s t) (edge213 t i j a) := by
  rw [edge213,selectedV7213Pull s t h,selectedV7213Pull s t h]
  change inc213 s t (V₆ i) (V₆ j) + sign213 _ _ -
    (inc213 s t (V₆ i) (V₆ i) + sign213 _ _) = _
  unfold edge213 inc213
  cases bitAt213 s t <;> simp [sign213] <;> abel

theorem selectedV7213EdgeMod (s : Fr213 n) (i j : J n) (a : i ≤ j) :
    π₃ (edge213 s i j a) = alpha213 (at213 s (V₆ j)) - alpha213 (at213 s (V₆ i)) -
      rot210 (col213 s i) (xor (col213 s i) (col213 s j)) := by
  have w (k : J n) (l : i ≤ k) :
      π₃ (raw213 (cut213 s (seg208 i k l))) =
        alpha213 (at213 s (V₆ k)) - alpha213 (at213 s (V₆ i)) -
        rot210 (col213 s i) (xor (col213 s i) (col213 s k)) := by
    rw [selectedV7213RawMod]
    unfold col213
    simp only [selectedV7213Cut]
    rfl
  rw [edge213,AddCircle.coe_sub,w,w,sub_self,Bool.xor_self,
    show rot210 (col213 s i) false = 0 by simp [rot210,real210],sub_zero,sub_zero]

theorem selectedV7213EdgeCut (s : Fr213 n) (f : J m →o J n)
    (i j : J m) (a : i ≤ j) :
    edge213 (cut213 s f) i j a = edge213 s (f i) (f j) (f.monotone a) := by
  have w (k : J m) (l : i ≤ k) : f.comp (seg208 i k l) = seg208 (f i) (f k) (f.monotone l) := by
    apply DFunLike.ext
    intro x
    fin_cases x <;> rfl
  rw [edge213,edge213,selectedV7213Cuts,selectedV7213Cuts,w,w]

def area213 (s : Fr213 n) (i j k : J n) (a : i ≤ j) (b : j ≤ k) :=
  edge213 s i k (a.trans b) - edge213 s i j a - edge213 s j k b

theorem selectedV7213Area (s t : Fr213 n) (h : proj213 s = proj213 t)
    (i j k : J n) (a : i ≤ j) (b : j ≤ k) :
    area213 s i j k a b = sign213 (bitAt213 s t) (area213 t i j k a b) := by
  unfold area213
  rw [selectedV7213Edge s t h,selectedV7213Edge s t h,selectedV7213Edge s t h]
  unfold inc213
  cases bitAt213 s t <;> simp [sign213] <;> abel


abbrev geo213 (x : (sing211 N₆) _⦋n⦌) := TopCat.toSSetObjEquiv X₀ (op ⦋n⦌) x
def form213 (x : (sing211 N₆) _⦋2⦌) :=
  area213 (pick213 (geo213 x)) 0 1 2 (by decide) (by decide)

theorem selectedV7213Parity (x : (sing211 N₆) _⦋n⦌) (i j : J n) (a : i ≤ j) :
    (at209 parity212 x).val i j =
      xor (col213 (pick213 (geo213 x)) i) (col213 (pick213 (geo213 x)) j) := by
  let s := pick213 (geo213 x)
  have h (z) : upProj209 ((over209.comp s.p) z) = (proj209.comp (geo213 x)) z :=
    congrArg proj209 (DFunLike.congr_fun (selectedV7213Pick (geo213 x)).1 z)
  change (decode212 (proj209.comp (geo213 x))).val i j = _
  rw [selectedV7212Decode _ _ h,selectedV7212Label _ a]
  rfl

theorem selectedV7213Reduction (x : (sing211 N₆) _⦋2⦌) :
    π₃ (form213 x) = rot210 ((at209 parity212 x).val 0 1) ((at209 parity212 x).val 1 2) := by
  rw [form213,area213,AddCircle.coe_sub,AddCircle.coe_sub,selectedV7213EdgeMod,
    selectedV7213EdgeMod,selectedV7213EdgeMod,selectedV7213Parity x 0 1 (by decide),
    selectedV7213Parity x 1 2 (by decide),(selectedV7213Pick _).2]
  simp only [Bool.false_xor,show ∀ b, rot210 false b = 0 by simp [rot210,real210]]
  abel

theorem selectedV7213Value (x : (sing211 N₆) _⦋n⦌) (i j k : J n) (a : i ≤ j) (b : j ≤ k) :
    value210 form213 x i j k = sign213 (col213 (pick213 (geo213 x)) i)
      (area213 (pick213 (geo213 x)) i j k a b) := by
  let f := tri209 i j k a b
  let t := pick213 (geo213 (sub209 x f))
  let s := pick213 (geo213 x)
  have h : proj213 t = proj213 (cut213 s f) := by
    refine (selectedV7213Pick _).1.trans ?_
    exact ContinuousMap.ext fun z => DFunLike.congr_fun (selectedV7213Pick (geo213 x)).1.symm (M₆ f z)
  have e : bitAt213 t (cut213 s f) = col213 s i := by
    rw [bitAt213,bit213,selectedV7213Cut,show tag213 (at213 t (V₆ 0)) = false from
      (selectedV7213Pick _).2,Bool.false_xor]
    rfl
  rw [value210,dif_pos (And.intro a b),form213,selectedV7213Area t _ h,e]
  unfold area213
  rw [selectedV7213EdgeCut,selectedV7213EdgeCut,selectedV7213EdgeCut]
  rfl

theorem selectedV7213Test : realTest210 parity212 form213 := by
  refine ⟨selectedV7213Reduction,?_,?_⟩
  · intro n x i j k h
    by_cases w : i ≤ j ∧ j ≤ k
    · rw [selectedV7213Value x i j k w.1 w.2]
      rcases h with r|r
      · obtain rfl := le_antisymm w.1 r
        simp [area213,edge213,sign213]
      obtain rfl := le_antisymm w.2 r
      simp [area213,edge213,sign213]
    rw [value210,dif_neg w]
  intro x
  change value210 form213 x 0 1 2 + value210 form213 x 0 2 3 =
    (if (at209 parity212 x).val 0 1 then -value210 form213 x 1 2 3 else value210 form213 x 1 2 3) + value210 form213 x 0 1 3
  rw [selectedV7213Value x 0 1 2 (by decide) (by decide),
    selectedV7213Value x 0 2 3 (by decide) (by decide),
    selectedV7213Value x 1 2 3 (by decide) (by decide),
    selectedV7213Value x 0 1 3 (by decide) (by decide),
    selectedV7213Parity x 0 1 (by decide),(selectedV7213Pick _).2,Bool.false_xor]
  cases col213 (pick213 (geo213 x)) 1 <;> simp [sign213,area213] <;> abel

theorem selectedV7213Singular : ∃ t : sing211 N₆ ⟶ N₆, t ≫ project207 = parity212 :=
  (selectedV7210BocksteinLift parity212).mp ⟨form213,selectedV7213Test⟩

theorem selectedV7213Universal : ∃ c, test209 f211 c :=
  selectedV7212Singular.mpr selectedV7213Singular

theorem selectedV7213Recovery {K : SSet.{0}} (g : K ⟶ bar207) :
    (∃ u : SSet.toTop.obj K ⟶ X₀, u ≫ p₉ = SSet.toTop.map g) ↔
      ∃ s : K ⟶ N₆, s ≫ project207 = g :=
  ⟨selectedV7211Criterion.mpr selectedV7213Universal K g,
    fun h => selectedV7210Realize g ((selectedV7210BocksteinLift g).mpr h)⟩


theorem selectedV7213Opposite (s : Fr213 n) :
    ∃ t : Fr213 n, proj213 s = proj213 t ∧ bitAt213 s t = true := by
  obtain ⟨v,h⟩ := selectedV7209Frame (swap210.comp s.p)
  refine ⟨⟨swap210.comp s.p,v,h⟩,rfl,?_⟩
  change xor (orient212 (over209 (s.p (V₆ 0)))) (orient212 (flip210 (over209 (s.p (V₆ 0))))) = true
  rw [selectedV7212Flip]
  cases orient212 (over209 (s.p (V₆ 0))) <;> rfl

def correction213 (b : Bool → Bool → ℝ) (s t u : Fr213 n) (x : S₆ n) :=
  b (bitAt213 s t) (bitAt213 t u) - defect213 s t u x

theorem selectedV7213Integer (b : Bool → Bool → ℝ) (hb : normalized212 b)
    (s t u : Fr213 n) (h : proj213 s = proj213 t) (k : proj213 t = proj213 u) (x : S₆ n) :
    ∃ m : ℤ, ∀ y, correction213 b s t u y = (m : ℝ) := by
  have a : π₃ (correction213 b s t u x) = 0 := by
    rw [correction213,AddCircle.coe_sub,hb.1,selectedV7213Defect s t u h k,sub_self]
  obtain ⟨m,e⟩ := (AddCircle.coe_eq_zero_iff (1 : ℝ)).mp a
  rw [zsmul_eq_mul,mul_one] at e
  refine ⟨m,fun y => ?_⟩
  rw [correction213,selectedV7213Stable s t u h k y x]
  exact e.symm

def boundary213 (b : Bool → Bool → ℝ) (s t u v : Fr213 n) (x : S₆ n) :=
  sign213 (bitAt213 s t) (correction213 b t u v x) - correction213 b s u v x +
    correction213 b s t v x - correction213 b s t u x

theorem selectedV7213Boundary (b : Bool → Bool → ℝ) (s t u v : Fr213 n) (x : S₆ n) :
    boundary213 b s t u v x = deltaR210 b (bitAt213 s t) (bitAt213 t u) (bitAt213 u v) := by
  have h := selectedV7213Four s t u v x
  unfold boundary213 correction213 deltaR210
  rw [selectedV7213Xor s t u,selectedV7213Xor t u v]
  cases e : bitAt213 s t <;> simp [e,sign213] at h ⊢ <;> linarith

theorem selectedV7213Bridge (s t : Fr213 n) (e : bitAt213 s t = true)
    (x : S₆ n) (r : ℝ) :
    (∃ b, normalized212 b ∧ boundary213 b s t s t x = r) ↔
      ∃ k : ℤ, r = (sum212 true : ℝ) + 2 * (k : ℝ) := by
  have w : bitAt213 t s = true := by
    unfold bitAt213 bit213 at e ⊢
    rw [show ∀ a b : Bool, xor a b = xor b a from by decide]
    exact e
  simp only [selectedV7213Boundary,e,w,selectedV7212Compare]

theorem selectedV7213Tiles (s : Fr213 n) :
    ∃ t : Fr213 n, proj213 s = proj213 t ∧ bitAt213 s t = true ∧
      ∀ x, boundary213 real210 s t s t x = (sum212 true : ℝ) := by
  obtain ⟨t,h,e⟩ := selectedV7213Opposite s
  refine ⟨t,h,e,fun x => ?_⟩
  have w : bitAt213 t s = true := by
    unfold bitAt213 bit213 at e ⊢
    rw [show ∀ a b : Bool, xor a b = xor b a from by decide]
    exact e
  rw [selectedV7213Boundary,e,w,selectedV7212Readout.2.1]
  norm_num [deltaR210,real210]


structure Chart213 (t : Y₉) where
  U : Set Y₉
  opn : IsOpen U
  e : (↥U × Fibre210 t) ≃ₜ ↥(proj209 ⁻¹' U)
  preservesBase : ∀ x, proj209 (e x).val = x.1.val

theorem selectedV7213Cover (t y : Y₉) : ∃ c : Chart213 t, y ∈ c.U := by
  obtain ⟨U,h,o,e,k⟩ := selectedV7212Trivial y t
  exact ⟨⟨U,o,e,k⟩,h⟩

variable {t y : Y₉}

def local213 (c : Chart213 t) (h : y ∈ c.U) : Fibre210 t ≃ₜ Fibre210 y where
  toFun x := ⟨(c.e (⟨y,h⟩,x)).val,c.preservesBase _⟩
  invFun x := (c.e.symm ⟨x.val,show proj209 x.val ∈ c.U from x.property.symm ▸ h⟩).2
  left_inv x := congrArg Prod.snd (c.e.symm_apply_apply (⟨y,h⟩,x))
  right_inv x := by
    let z : ↥(proj209 ⁻¹' c.U) := ⟨x.val,show proj209 x.val ∈ c.U from x.property.symm ▸ h⟩
    have k : (⟨y,h⟩,(c.e.symm z).2) = c.e.symm z := by
      refine Prod.ext ?_ rfl
      apply Subtype.ext
      have w := c.preservesBase (c.e.symm z)
      rw [c.e.apply_symm_apply] at w
      exact x.property.symm.trans w
    have u := congrArg (fun q : ↥(proj209 ⁻¹' c.U) => q.val)
      ((congrArg c.e k).trans (c.e.apply_symm_apply z))
    exact Subtype.ext u
  continuous_toFun := Continuous.subtype_mk
    (continuous_subtype_val.comp (c.e.continuous.comp (continuous_const.prodMk continuous_id))) _
  continuous_invFun := continuous_snd.comp (c.e.symm.continuous.comp
    (Continuous.subtype_mk continuous_subtype_val _))

def change213 (a b : Chart213 t) (ha : y ∈ a.U) (hb : y ∈ b.U) :=
  (local213 a ha).trans (local213 b hb).symm

theorem selectedV7213Joint {P : Type} [TopologicalSpace P] (a b : Chart213 t)
    (g : C(P,Y₉)) (ha : ∀ z, g z ∈ a.U) (hb : ∀ z, g z ∈ b.U) :
    Continuous (fun z : P × Fibre210 t => change213 a b (ha z.1) (hb z.1) z.2) := by
  let f : C(P × Fibre210 t,↥a.U × Fibre210 t) :=
    ⟨fun z => (⟨g z.1,ha z.1⟩,z.2),
      (Continuous.subtype_mk (g.continuous.comp continuous_fst) _).prodMk continuous_snd⟩
  have w (z) : (a.e (f z)).val ∈ proj209 ⁻¹' b.U := by
    change proj209 (a.e (f z)).val ∈ b.U
    rw [a.preservesBase]
    exact hb z.1
  let k : C(P × Fibre210 t,↥(proj209 ⁻¹' b.U)) :=
    ⟨fun z => ⟨(a.e (f z)).val,w z⟩,
      Continuous.subtype_mk (continuous_subtype_val.comp (a.e.continuous.comp f.continuous)) _⟩
  exact continuous_snd.comp (b.e.symm.continuous.comp k.continuous)

theorem selectedV7213Identity (a : Chart213 t) (ha : y ∈ a.U) (x : Fibre210 t) :
    change213 a a ha ha x = x := (local213 a ha).symm_apply_apply x

theorem selectedV7213Triple (a b c : Chart213 t) (ha : y ∈ a.U) (hb : y ∈ b.U)
    (hc : y ∈ c.U) (x : Fibre210 t) :
    change213 b c hb hc (change213 a b ha hb x) = change213 a c ha hc x :=
  congrArg (local213 c hc).symm ((local213 b hb).apply_symm_apply (local213 a ha x))

theorem selectedV7213Inverse (a b : Chart213 t) (ha : y ∈ a.U) (hb : y ∈ b.U)
    (x : Fibre210 t) : change213 b a hb ha (change213 a b ha hb x) = x :=
  (selectedV7213Triple a b a ha hb ha x).trans (selectedV7213Identity a ha x)

theorem selectedV7213Quad (a b c d : Chart213 t) (ha : y ∈ a.U) (hb : y ∈ b.U)
    (hc : y ∈ c.U) (hd : y ∈ d.U) (x : Fibre210 t) :
    change213 c d hc hd (change213 b c hb hc (change213 a b ha hb x)) =
      change213 a d ha hd x := by
  rw [selectedV7213Triple,selectedV7213Triple]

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
#print axioms selectedV7213Xor
#print axioms selectedV7213Sign
#print axioms selectedV7213Const
#print axioms selectedV7213Defect
#print axioms selectedV7213Stable
#print axioms selectedV7213Four
#print axioms selectedV7213Inc
#print axioms selectedV7213Raw
#print axioms selectedV7213RawMod
#print axioms selectedV7213Cut
#print axioms selectedV7213Cuts
#print axioms selectedV7213Pull
#print axioms selectedV7213Edge
#print axioms selectedV7213EdgeMod
#print axioms selectedV7213EdgeCut
#print axioms selectedV7213Area
#print axioms selectedV7213Parity
#print axioms selectedV7213Reduction
#print axioms selectedV7213Value
#print axioms selectedV7213Test
#print axioms selectedV7213Singular
#print axioms selectedV7213Universal
#print axioms selectedV7213Recovery
#print axioms selectedV7213Opposite
#print axioms selectedV7213Integer
#print axioms selectedV7213Boundary
#print axioms selectedV7213Bridge
#print axioms selectedV7213Tiles
#print axioms selectedV7213Cover
#print axioms selectedV7213Joint
#print axioms selectedV7213Identity
#print axioms selectedV7213Triple
#print axioms selectedV7213Inverse
#print axioms selectedV7213Quad
end
end KUOS.Architecture.QiC60KanV7213
