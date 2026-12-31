import KUOS.Architecture.QiC60KanV7_236

/-! Covering groups, subdivision and Whitehead attaching maps.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section
variable {X : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base

section Cover
variable {n : ℕ}
variable {y : Cover230}
def loop237 (e : down230 y = o₀) (p : GenLoop (Fin n) Cover230 y) : GenLoop (Fin n) X₀ o₀ :=
  ⟨down230.comp p.val,fun x hx => (congrArg down230 (p.property x hx)).trans e⟩

theorem selectedV7237Reflect (e : down230 y = o₀) (hn : 3 ≤ n) (p q : GenLoop (Fin n) Cover230 y) :
    GenLoop.Homotopic p q ↔ GenLoop.Homotopic (loop237 e p) (loop237 e q) := by
  let x : Fin n → I := fun _ => 0
  have a : x ∈ Cube.boundary (Fin n) := ⟨⟨0,by omega⟩,.inl rfl⟩
  exact selectedV7131Cover.homotopicRel_iff_comp (f₀ := p.val) (f₁ := q.val)
    (S := Cube.boundary (Fin n)) ⟨x,a,(p.property x a).trans (q.property x a).symm⟩


theorem selectedV7237Base (hn : 3 ≤ n) :
    Subsingleton (HomotopyGroup.Pi n X₀ o₀) := selectedV7206Higher hn

theorem selectedV7237Up (e : down230 y = o₀) (hn : 3 ≤ n) : Subsingleton (HomotopyGroup.Pi n Cover230 y) := by
  constructor
  intro a b
  induction a using Quotient.inductionOn with
  | _ p =>
    induction b using Quotient.inductionOn with
    | _ q =>
      apply Quotient.sound
      apply (selectedV7237Reflect e hn p q).mpr
      exact Quotient.exact (s := GenLoop.Homotopic.setoid (Fin n) o₀)
        ((selectedV7237Base hn).elim ⟦loop237 e p⟧ ⟦loop237 e q⟧)

theorem selectedV7237Zero (u : Pi235 (Y := target231) base230) : u = 0 :=
  Additive.toMul.injective ((selectedV7237Up (n := 3) selectedV7230Point le_rfl).elim _ _)

theorem selectedV7237Kernel : (hur235 (X := target231) base230).ker = ⊥ := by
  ext u
  rw [selectedV7237Zero u]
  simp

theorem selectedV7237Fill (s : Red235 (Y := target231) base230) :
    ∃ c : Ch231 target231 4, dFour235 target231 c = basis231 s.val := by
  apply (selectedV7236Kernel s).mp
  rw [selectedV7237Kernel,selectedV7237Zero (degree235 s)]
  exact zero_mem _

theorem selectedV7237Classify (c : Ch231 target231 4) (s : Red235 (Y := target231) base230)
    (h : dFour235 target231 c = basis231 s.val) (a : Ch231 target231 4) :
    dFour235 target231 a = basis231 s.val ↔ a - c ∈ (dFour235 target231).ker := by
  rw [AddMonoidHom.mem_ker,map_sub,h,sub_eq_zero]

theorem selectedV7237Mixed (c : Ch231 target231 4) :
    read236 (X := target231) base230
      (dFour235 target231 (mixed236 (X := target231) base230 c)) = 0 :=
  selectedV7237Zero _


theorem selectedV7237Deck (u : Pi235 (Y := target231) base230) :
    onPi235 deck233 base230 u = 0 := by
  have e : down230 (deck233 base230) = o₀ := selectedV7230Point
  exact Additive.toMul.injective ((selectedV7237Up (n := 3) e le_rfl).elim _ _)

theorem selectedV7237Action (a : Pi235 (Y := target231) (deck233 base230) →
    Pi235 (Y := target231) base230) (u : Pi235 (Y := target231) base230) :
    a (onPi235 deck233 base230 u) = u :=
  (selectedV7237Zero _).trans (selectedV7237Zero u).symm

end Cover

open KUOS.Architecture.QiC60KanV7228
local notation "D" => _root_.stdSimplex ℝ (Fin 4)
def vert237 (i : Fin 4) : D := _root_.stdSimplex.vertex i
def mid237 (a b : D) : D :=
  ⟨fun i => (a.val i+b.val i)/2,fun i => div_nonneg (add_nonneg (a.property.1 i) (b.property.1 i)) (by norm_num),by
    rw [← Finset.sum_div,Finset.sum_add_distrib,a.property.2,b.property.2]
    norm_num⟩

def cen237 (a b c : D) := mid237 (mid237 a b) c
def hub237 (a b c d : D) := mid237 (mid237 a b) (mid237 c d)

section Algebra
variable {A : Type} [AddCommGroup A]
abbrev Tri237 (A : Type) := D → D → D → A
def cob237 (g : Tri237 A) (a b c d : D) := g b c d - g a c d + g a b d - g a b c
def edge237 (g : Tri237 A) (z a b : D) :=
  g z (mid237 a b) b - g z (mid237 a b) a
def refine237 (g : Tri237 A) (a b c : D) :=
  let w := cen237 a b c
  edge237 g w b c - edge237 g w a c + edge237 g w a b

def closed237 (g : Tri237 A) (P : D → Prop) :=
  ∀ a b c d, P a → P b → P c → P d → cob237 g a b c d = 0

def convex237 (P : D → Prop) := ∀ a b, P a → P b → P (mid237 a b)

theorem selectedV7237Facet (g : Tri237 A) (P : D → Prop) (k : convex237 P)
    (h : closed237 g P) (a b c : D) (ha : P a) (hb : P b) (hc : P c) :
    refine237 g a b c = g a b c - g (mid237 b c) b c + g (mid237 a c) a c -
      g (mid237 a b) a b := by
  let w := cen237 a b c
  have hw : P w := k _ _ (k _ _ ha hb) hc
  have e (u v : D) (hu : P u) (hv : P v) :
      edge237 g w u v = g w u v - g (mid237 u v) u v := by
    have t := h w (mid237 u v) u v hw (k _ _ hu hv) hu hv
    unfold cob237 at t
    rw [← sub_eq_zero,← t,edge237]
    abel
  have t := h w a b c hw ha hb hc
  unfold cob237 at t
  change edge237 g w b c - edge237 g w a c + edge237 g w a b = _
  rw [e b c hb hc,e a c ha hc,e a b ha hb,← sub_eq_zero,← (neg_eq_zero.mpr t)]
  abel

theorem selectedV7237Stable (g : Tri237 A) (P : D → Prop) (k : convex237 P)
    (h : closed237 g P) : closed237 (refine237 g) P := by
  intro a b c d ha hb hc hd
  have t := h a b c d ha hb hc hd
  unfold cob237 at t ⊢
  rw [selectedV7237Facet g P k h b c d hb hc hd,selectedV7237Facet g P k h a c d ha hc hd,
      selectedV7237Facet g P k h a b d ha hb hd,selectedV7237Facet g P k h a b c ha hb hc,← t]
  abel

def star237 (P : D → Prop) (a x : D) :=
  ∃ b c d, P b ∧ P c ∧ P d ∧ x = hub237 a b c d

theorem selectedV7237Star (P : D → Prop) (k : convex237 P) (a : D) :
    convex237 (star237 P a) := by
  rintro _ _ ⟨b,c,d,hb,hc,hd,rfl⟩ ⟨u,v,w,hu,hv,hw,rfl⟩
  refine ⟨mid237 b u,mid237 c v,mid237 d w,k _ _ hb hu,k _ _ hc hv,k _ _ hd hw,?_⟩
  apply Subtype.ext
  funext i
  simp only [hub237,mid237]
  ring

theorem selectedV7237Move (g : Tri237 A) (P : D → Prop)
    (h : ∀ x, P x → closed237 g (star237 P x)) (z w a b : D) (ha : P a) (hb : P b)
    (za : star237 P a z) (zb : star237 P b z)
    (wa : star237 P a w) (wb : star237 P b w) :
    edge237 g w a b = edge237 g z a b - g z w b + g z w a := by
  have m (x y : D) (hx : P x) (hy : P y) : star237 P x (mid237 x y) := by
    refine ⟨y,x,y,hy,hx,hy,?_⟩
    apply Subtype.ext
    funext i
    simp only [hub237,mid237]
    ring
  have s (x : D) (hx : P x) : star237 P x x := by
    refine ⟨x,x,x,hx,hx,hx,?_⟩
    apply Subtype.ext
    funext i
    simp only [hub237,mid237]
    ring
  have e : mid237 a b = mid237 b a := by
    apply Subtype.ext
    funext i
    exact congrArg (fun x : ℝ => x/2) (add_comm _ _)
  have t := h a ha z w (mid237 a b) a za wa (m _ _ ha hb) (s a ha)
  have u := h b hb z w (mid237 a b) b zb wb (by rw [e]; exact m _ _ hb ha) (s b hb)
  unfold cob237 at t u
  unfold edge237
  rw [← sub_eq_zero,show (0:A) = _ from (sub_eq_zero.mpr (u.trans t.symm)).symm]
  abel

theorem selectedV7237Panel (g : Tri237 A) (P : D → Prop)
    (h : ∀ x, P x → closed237 g (star237 P x)) (z a b c : D) (ha : P a) (hb : P b) (hc : P c)
    (za : star237 P a z) (zb : star237 P b z) (zc : star237 P c z) :
    refine237 g a b c = edge237 g z b c - edge237 g z a c + edge237 g z a b := by
  let w := cen237 a b c
  have wa : star237 P a w := by
    refine ⟨b,c,c,hb,hc,hc,?_⟩
    apply Subtype.ext
    funext i
    simp only [w,cen237,hub237,mid237]
    ring
  have wb : star237 P b w := by
    refine ⟨a,c,c,ha,hc,hc,?_⟩
    apply Subtype.ext
    funext i
    simp only [w,cen237,hub237,mid237]
    ring
  have wc : star237 P c w := by
    refine ⟨c,a,b,hc,ha,hb,?_⟩
    apply Subtype.ext
    funext i
    simp only [w,cen237,hub237,mid237]
    ring
  change edge237 g w b c - edge237 g w a c + edge237 g w a b = _
  rw [selectedV7237Move g P h z w b c hb hc zb zc wb wc,
    selectedV7237Move g P h z w a c ha hc za zc wa wc,
    selectedV7237Move g P h z w a b ha hb za zb wa wb]
  abel

theorem selectedV7237Expand (g : Tri237 A) (P : D → Prop)
    (h : ∀ x, P x → closed237 g (star237 P x)) : closed237 (refine237 g) P := by
  intro a b c d ha hb hc hd
  let z := hub237 a b c d
  have za : star237 P a z := ⟨b,c,d,hb,hc,hd,rfl⟩
  have zb : star237 P b z := by
    refine ⟨a,c,d,ha,hc,hd,?_⟩
    apply Subtype.ext
    funext i
    simp only [z,hub237,mid237]
    ring
  have zc : star237 P c z := by
    refine ⟨d,a,b,hd,ha,hb,?_⟩
    apply Subtype.ext
    funext i
    simp only [z,hub237,mid237]
    ring
  have zd : star237 P d z := by
    refine ⟨c,a,b,hc,ha,hb,?_⟩
    apply Subtype.ext
    funext i
    simp only [z,hub237,mid237]
    ring
  rw [cob237,selectedV7237Panel g P h z b c d hb hc hd zb zc zd,
    selectedV7237Panel g P h z a c d ha hc hd za zc zd,selectedV7237Panel g P h z a b d ha hb hd za zb zd,
    selectedV7237Panel g P h z a b c ha hb hc za zb zc]
  abel
end Algebra

section Mesh
variable {A : Type} [AddCommGroup A]
def span237 (P : D → Prop) (r : ℝ) :=
  ∀ a b, P a → P b → ∀ i, a.val i - b.val i ≤ r

theorem selectedV7237Shrink (P : D → Prop) (r : ℝ) (h : span237 P r) (a : D) :
    span237 (star237 P a) (r * (3/4)) := by
  rintro _ _ ⟨b,c,d,hb,hc,hd,rfl⟩ ⟨u,v,w,hu,hv,hw,rfl⟩ i
  simp only [hub237,mid237]
  linarith [h b u hb hu i,h c v hc hv i,h d w hd hw i]

def iter237 (g : Tri237 A) : ℕ → Tri237 A
  | 0 => g
  | n+1 => refine237 (iter237 g n)

theorem selectedV7237Iter (g : Tri237 A) (r : ℝ) (n : ℕ)
    (h : ∀ P, span237 P (r * (3/4)^n) → closed237 g P)
    (P : D → Prop) (a : span237 P r) : closed237 (iter237 g n) P := by
  induction n generalizing r P with
  | zero =>
    rw [iter237]
    apply h
    simpa using a
  | succ n ih =>
    rw [iter237]
    apply selectedV7237Expand
    intro x _
    refine ih (r * (3/4)) ?_ _ (selectedV7237Shrink P r a x)
    rw [mul_assoc,← pow_succ']
    exact h

def plane237 (i : Fin 4) (x : D) := x.val i = 0

theorem selectedV7237Plane (i : Fin 4) : convex237 (plane237 i) := by
  intro a b ha hb
  change (a.val i + b.val i)/2 = 0
  rw [show a.val i = 0 from ha,show b.val i = 0 from hb,add_zero,zero_div]

theorem selectedV7237Global (g : Tri237 A) (r : ℝ) (hr : 0 < r)
    (h : ∀ P, span237 P r → closed237 g P)
    (b : ∀ i, closed237 g (plane237 i)) :
    cob237 g (vert237 0) (vert237 1) (vert237 2) (vert237 3) = 0 := by
  have e (n : ℕ) : (∀ i, closed237 (iter237 g n) (plane237 i)) ∧
      cob237 (iter237 g n) (vert237 0) (vert237 1) (vert237 2) (vert237 3) =
      cob237 g (vert237 0) (vert237 1) (vert237 2) (vert237 3) := by
    induction n with
    | zero => exact ⟨b,rfl⟩
    | succ n ih =>
      rw [iter237]
      refine ⟨fun i => selectedV7237Stable _ _ (selectedV7237Plane i) (ih.1 i),?_⟩
      have f (i j : Fin 4) (a : j ≠ i) : plane237 i (vert237 j) := by
        simp [plane237,vert237,_root_.stdSimplex.vertex,Ne.symm a]
      rw [← ih.2,cob237,cob237,
        selectedV7237Facet _ _ (selectedV7237Plane 0) (ih.1 0) _ _ _ (f 0 1 (by decide)) (f 0 2 (by decide)) (f 0 3 (by decide)),
        selectedV7237Facet _ _ (selectedV7237Plane 1) (ih.1 1) _ _ _ (f 1 0 (by decide)) (f 1 2 (by decide)) (f 1 3 (by decide)),
        selectedV7237Facet _ _ (selectedV7237Plane 2) (ih.1 2) _ _ _ (f 2 0 (by decide)) (f 2 1 (by decide)) (f 2 3 (by decide)),
        selectedV7237Facet _ _ (selectedV7237Plane 3) (ih.1 3) _ _ _ (f 3 0 (by decide)) (f 3 1 (by decide)) (f 3 2 (by decide))]
      abel
  obtain ⟨n,hn⟩ := exists_pow_lt_of_lt_one hr (by norm_num : (3/4:ℝ) < 1)
  have k : span237 (fun _ => True) 1 := by
    intro a b _ _ i
    have t : a.val i ≤ 1 := by
      rw [← a.property.2]
      exact Finset.single_le_sum (fun j _ => a.property.1 j) (Finset.mem_univ i)
    exact (sub_le_self _ (b.property.1 i)).trans t
  rw [← (e n).2]
  refine selectedV7237Iter g 1 n ?_ _ k _ _ _ _ trivial trivial trivial trivial
  intro P w
  rw [one_mul] at w
  exact h P fun a b ha hb i => (w a b ha hb i).trans hn.le
end Mesh

local notation "S" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}

def affine237 (p : Fin (n+1) → D) : C(S n,D) where
  toFun x := ⟨fun j => ∑ i, x.val i * (p i).val j,
    fun j => Finset.sum_nonneg fun i _ => mul_nonneg (x.property.1 i) ((p i).property.1 j),by
      rw [Finset.sum_comm]
      simp only [← Finset.mul_sum,fun i => (p i).property.2,mul_one]
      exact x.property.2⟩
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro j
    change Continuous (fun x : S n => ∑ i, x.val i * (p i).val j)
    exact continuous_finset_sum _ fun i _ =>
      ((continuous_apply i).comp continuous_subtype_val).mul continuous_const

theorem selectedV7237Face (p : Fin (n+2) → D) (i : Fin (n+2)) (x : S n) :
    affine237 p (face228 i x) = affine237 (p ∘ i.succAbove) x := by
  apply Subtype.ext
  funext j
  change (∑ k, (face228 i x).val k * (p k).val j) = _
  rw [Fin.sum_univ_succAbove _ i,selectedV7228Zero,zero_mul,zero_add]
  simp only [selectedV7228Read]
  rfl

def tet237 (a b c d : D) := affine237 (n := 3) ![a,b,c,d]

theorem selectedV7237Id :
    tet237 (vert237 0) (vert237 1) (vert237 2) (vert237 3) = ContinuousMap.id _ := by
  apply ContinuousMap.ext
  intro x
  apply Subtype.ext
  funext i
  fin_cases i <;> simp [tet237,affine237,vert237,_root_.stdSimplex.vertex,Fin.sum_univ_succ]

abbrev Raw237 (X : TopCat.{0}) := Ch231 X 3 ⧸ (dFour235 X).range
def mod237 (X : TopCat.{0}) := QuotientAddGroup.mk' (dFour235 X).range
def atom237 (s : Sim231 X 3) : Raw237 X := mod237 X (basis231 s)
def probe237 (f : C(D,X)) : Tri237 (Raw237 X) := fun a b c =>
  atom237 (X := X) (f.comp (tet237 (vert237 0) a b c))

theorem selectedV7237Probe (f : C(D,X)) (a b c d : D) :
    cob237 (probe237 (X := X) f) a b c d = atom237 (X := X) (f.comp (tet237 a b c d)) := by
  let p : Fin 5 → D := ![vert237 0,a,b,c,d]
  let t : Sim231 X 4 := f.comp (affine237 p)
  have h : mod237 X (dFour235 X (basis231 t)) = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨basis231 t,rfl⟩
  have e (i : Fin 5) : face231 t i = f.comp (affine237 (p ∘ i.succAbove)) :=
    ContinuousMap.ext fun x => congrArg f (selectedV7237Face p i x)
  have form : dFour235 X (basis231 t) = basis231 (face231 t 0) + basis231 (face231 t 2) +
      basis231 (face231 t 4) - (basis231 (face231 t 1) + basis231 (face231 t 3)) := by
    rw [dFour235,selectedV7231Basis]
  rw [form,map_sub,map_add,map_add,map_add,e,e,e,e,e] at h
  rw [show p ∘ ((0:Fin 5).succAbove) = ![a,b,c,d] from by funext j; fin_cases j <;> rfl,
      show p ∘ ((1:Fin 5).succAbove) = ![vert237 0,b,c,d] from by funext j; fin_cases j <;> rfl,
      show p ∘ ((2:Fin 5).succAbove) = ![vert237 0,a,c,d] from by funext j; fin_cases j <;> rfl,
      show p ∘ ((3:Fin 5).succAbove) = ![vert237 0,a,b,d] from by funext j; fin_cases j <;> rfl,
      show p ∘ ((4:Fin 5).succAbove) = ![vert237 0,a,b,c] from by funext j; fin_cases j <;> rfl] at h
  change atom237 (X := X) (f.comp (tet237 a b c d)) + probe237 (X := X) f a c d +
      probe237 (X := X) f a b c - (probe237 (X := X) f b c d + probe237 (X := X) f a b d) = 0 at h
  rw [cob237,← sub_eq_zero,← (neg_eq_zero.mpr h)]
  abel

theorem selectedV7237Diameter (p : Fin 4 → D) (r : ℝ)
    (h : ∀ i j k, (p i).val k - (p j).val k ≤ r) (u v : D) :
    dist (affine237 p u) (affine237 p v) ≤ r := by
  have hr : 0 ≤ r := by simpa using h 0 0 0
  have e (x y : D) (k : Fin 4) :
      (affine237 p x).val k - (affine237 p y).val k ≤ r := by
    have b (i : Fin 4) : (p i).val k ≤ r + (affine237 p y).val k := by
      calc
        _ = ∑ j, y.val j * (p i).val k := by rw [← Finset.sum_mul,y.property.2,one_mul]
        _ ≤ ∑ j, y.val j * (r + (p j).val k) :=
          Finset.sum_le_sum fun j _ => mul_le_mul_of_nonneg_left (by linarith [h i j k]) (y.property.1 j)
        _ = _ := by simp only [mul_add,Finset.sum_add_distrib,← Finset.sum_mul,y.property.2,one_mul]; rfl
    apply sub_le_iff_le_add.mpr
    change (∑ i, x.val i * (p i).val k) ≤ _
    exact (Finset.sum_le_sum (s := Finset.univ) fun i _ =>
      mul_le_mul_of_nonneg_left (b i) (x.property.1 i)).trans_eq (by rw [← Finset.sum_mul,x.property.2,one_mul])
  change dist (affine237 p u).val (affine237 p v).val ≤ r
  apply (dist_pi_le_iff hr).mpr
  intro k
  rw [Real.dist_eq,abs_sub_le_iff]
  exact ⟨e u v k,e v u k⟩

theorem selectedV7237PlaneMap (i : Fin 4) (a b c d : D)
    (ha : plane237 i a) (hb : plane237 i b) (hc : plane237 i c) (hd : plane237 i d) (x : D) :
    plane237 i (tet237 a b c d x) := by
  unfold plane237 at *
  change (∑ j : Fin 4, x.val j * (![a,b,c,d] j).val i) = 0
  apply Finset.sum_eq_zero
  intro j _
  apply mul_eq_zero_of_right
  fin_cases j
  · exact ha
  · exact hb
  · exact hc
  exact hd

theorem selectedV7237Small (f g h k : C(D,X)) (r : ℝ) (hr : 0 < r)
    (small : ∀ t : C(D,D), (∀ u v, dist (t u) (t v) ≤ r) →
      (f.comp t = g.comp t ∧ h.comp t = k.comp t) ∨ (f.comp t = h.comp t ∧ g.comp t = k.comp t))
    (wall : ∀ i, ∀ t : C(D,D), (∀ x, plane237 i (t x)) →
      (f.comp t = g.comp t ∧ h.comp t = k.comp t) ∨ (f.comp t = h.comp t ∧ g.comp t = k.comp t)) :
    atom237 (X := X) f - atom237 (X := X) g - atom237 (X := X) h + atom237 (X := X) k = 0 := by
  let Q := probe237 (X := X)
  let L : Tri237 (Raw237 X) := fun a b c => Q f a b c - Q g a b c - Q h a b c + Q k a b c
  have e (a b c d : D) : cob237 L a b c d =
      atom237 (X := X) (f.comp (tet237 a b c d)) - atom237 (X := X) (g.comp (tet237 a b c d)) -
      atom237 (X := X) (h.comp (tet237 a b c d)) + atom237 (X := X) (k.comp (tet237 a b c d)) := by
    rw [← selectedV7237Probe,← selectedV7237Probe,← selectedV7237Probe,← selectedV7237Probe]
    simp only [cob237,L,Q]
    abel
  have z (a b c d : D) (t :
      (f.comp (tet237 a b c d) = g.comp (tet237 a b c d) ∧ h.comp (tet237 a b c d) = k.comp (tet237 a b c d)) ∨
      (f.comp (tet237 a b c d) = h.comp (tet237 a b c d) ∧ g.comp (tet237 a b c d) = k.comp (tet237 a b c d))) :
      cob237 L a b c d = 0 := by
    rw [e]
    rcases t with ⟨l,m⟩|⟨l,m⟩ <;> rw [l,m] <;> abel
  have y := e (vert237 0) (vert237 1) (vert237 2) (vert237 3)
  rw [selectedV7237Id] at y
  refine y.symm.trans (selectedV7237Global L r hr ?_ ?_)
  · intro P hp a b c d ha hb hc hd
    have w (i : Fin 4) : P (![a,b,c,d] i) := by
      fin_cases i
      · exact ha
      · exact hb
      · exact hc
      exact hd
    exact z a b c d (small _ (selectedV7237Diameter _ _ (fun i j => hp _ _ (w i) (w j))))
  intro i a b c d ha hb hc hd
  exact z a b c d (wall i _ (selectedV7237PlaneMap i a b c d ha hb hc hd))

theorem selectedV7237Prism (H : C(Cylinder231 3,X)) (s t : Sim231 X 3)
    (a : ∀ y, H (0,y) = s y) (b : ∀ y, H (1,y) = t y)
    (h : ∀ i j u y, H (u,face228 i y) = H (u,face228 j y)) :
    atom237 t = atom237 s := by
  have k (i : Fin 4) : wall235 H i = wall235 H 0 :=
    ContinuousMap.ext (fun z => h i 0 z.1 z.2)
  rw [atom237,atom237,← sub_eq_zero,← map_sub]
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨prism235 H,?_⟩
  rw [selectedV7235Prism H s t a b,k 1,k 2,k 3,sub_self,sub_zero]

theorem selectedV7237Const (x : X) : atom237 (X := X) (ContinuousMap.const _ x) = 0 := by
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨basis231 (X := X) (n := 4) (ContinuousMap.const _ x),?_⟩
  rw [dFour235,selectedV7231Basis]
  let c := basis231 (X := X) (n := 3) (ContinuousMap.const _ x)
  change c + c + c - (c + c) = c
  abel

def trim237 (t : I) (z : Box232) : Box232 :=
  fun i => clip232 ((1+2*t.val)*(z i).val-t.val)

theorem selectedV7237Trim : Continuous (fun p : I × Box232 => trim237 p.1 p.2) := by
  apply continuous_pi
  intro i
  apply selectedV7232Clip.comp
  fun_prop

theorem selectedV7237Start (z : Box232) : trim237 0 z = z := by
  funext i
  change clip232 ((1+2*(0:ℝ))*(z i).val-0) = z i
  rw [mul_zero,add_zero,one_mul,sub_zero]
  exact Set.projIcc_val _ _

theorem selectedV7237TrimEdge (t : I) (z : Box232) (h : z ∈ Cube.boundary (Fin 2)) :
    trim237 t z ∈ Cube.boundary (Fin 2) := by
  obtain ⟨i,k⟩ := h
  refine ⟨i,?_⟩
  rcases k with k|k
  · left
    apply Subtype.ext
    change max 0 (min 1 ((1+2*t.val)*(z i).val-t.val)) = 0
    rw [k]
    exact max_eq_left ((min_le_right _ _).trans (by change _ * (0:ℝ) - t.val ≤ 0; linarith [t.property.1]))
  right
  apply Subtype.ext
  change max 0 (min 1 ((1+2*t.val)*(z i).val-t.val)) = 1
  rw [k]
  change max 0 (min 1 ((1+2*t.val)*(1:ℝ)-t.val)) = 1
  rw [min_eq_left (by linarith [t.property.1]),max_eq_right (by norm_num)]

theorem selectedV7237Buffer (z w : Box232) (h : w ∈ Cube.boundary (Fin 2)) (e : dist z w < 1/4) :
    trim237 1 z ∈ Cube.boundary (Fin 2) := by
  obtain ⟨i,k⟩ := h
  have a := (dist_le_pi_dist z w i).trans_lt e
  change dist (z i).val (w i).val < 1/4 at a
  rw [Real.dist_eq,abs_lt] at a
  refine ⟨i,?_⟩
  rcases k with k|k
  · left
    rw [k] at a
    have b : (z i).val - 0 < 1/4 := a.2
    apply Subtype.ext
    change max 0 (min 1 ((1+2*(1:ℝ))*(z i).val-1)) = 0
    exact max_eq_left ((min_le_right _ _).trans (by linarith [b]))
  right
  rw [k] at a
  have b : -(1/4:ℝ) < (z i).val - 1 := a.1
  apply Subtype.ext
  change max 0 (min 1 ((1+2*(1:ℝ))*(z i).val-1)) = 1
  rw [min_eq_left (by linarith),max_eq_right (by norm_num)]

local notation "Sh" => TopCat.of Shell236
def shift237 (t : I) (v : Shell236) : Shell236 :=
  ⟨(trim237 t (left236 v),right236 v),
    v.property.imp (selectedV7237TrimEdge t _) id⟩

theorem selectedV7237Shift : Continuous (fun z : I × Shell236 => shift237 z.1 z.2) :=
  Continuous.subtype_mk ((selectedV7237Trim.comp
    (continuous_fst.prodMk (continuous_fst.comp (continuous_subtype_val.comp continuous_snd)))).prodMk
    (continuous_snd.comp (continuous_subtype_val.comp continuous_snd))) _

def shiftMap237 (t : I) : C(Shell236,Shell236) :=
  ⟨shift237 t,selectedV7237Shift.comp (continuous_const.prodMk continuous_id)⟩

theorem selectedV7237Walls {b : Shell236} (s : Red235 (Y := Sh) b) (i : Fin 4) (y : S 2) :
    s.val (face228 i y) = b := DFunLike.congr_fun (s.property i) y

theorem selectedV7237Deform {b : Shell236} (s : Red235 (Y := Sh) b) (f : C(Shell236,X)) :
    atom237 (X := X) (f.comp (s.val)) =
      atom237 (X := X) (f.comp ((shiftMap237 1).comp s.val)) := by
  let H : C(Cylinder231 3,X) := ⟨fun z => f (shift237 z.1 (s.val z.2)),
    f.continuous.comp (selectedV7237Shift.comp
      (continuous_fst.prodMk (s.val.continuous.comp continuous_snd)))⟩
  symm
  refine selectedV7237Prism H _ _ ?_ (fun _ => rfl) ?_
  · intro x
    change f (shift237 0 (s.val x)) = f (s.val x)
    exact congrArg f (Subtype.ext (Prod.ext (selectedV7237Start _) rfl))
  intro i j u y
  change f (shift237 u (s.val (face228 i y))) = f (shift237 u (s.val (face228 j y)))
  rw [selectedV7237Walls,selectedV7237Walls]

def squash237 (t : I) (z : Box232) : Box232 := fun i => clip232 (t.val*(z i).val)

theorem selectedV7237Square (s : C(D,Box232)) (p : GenLoop (Fin 2) X o)
    (h : ∀ i j y, s (face228 i y) = s (face228 j y)) :
    atom237 (X := X) (p.val.comp s) = 0 := by
  have k : Continuous (fun z : Cylinder231 3 => squash237 z.1 (s z.2)) := by
    apply continuous_pi
    intro i
    exact selectedV7232Clip.comp ((continuous_subtype_val.comp continuous_fst).mul
      (continuous_subtype_val.comp ((continuous_apply i).comp (s.continuous.comp continuous_snd))))
  let H : C(Cylinder231 3,X) := ⟨fun z => p (squash237 z.1 (s z.2)),p.val.continuous.comp k⟩
  refine (selectedV7237Prism H (ContinuousMap.const _ (p (fun _ => 0))) _ ?_ ?_ ?_).trans
    (selectedV7237Const _)
  · intro y
    apply congrArg (fun v : Box232 => p v)
    funext i
    change clip232 ((0:ℝ)*_) = 0
    rw [zero_mul,selectedV7232Ends.1]
  · intro y
    apply congrArg (fun v : Box232 => p v)
    funext i
    change clip232 ((1:ℝ)*(s y i).val) = s y i
    rw [one_mul]
    exact Set.projIcc_val _ _
  intro i j u y
  change p (squash237 u (s (face228 i y))) = p (squash237 u (s (face228 j y)))
  rw [h i j y]

section Product
variable (p q : GenLoop (Fin 2) X o) {b : Shell236}
def L237 : C(Shell236,Box232) := ⟨left236,continuous_fst.comp continuous_subtype_val⟩
def R237 : C(Shell236,Box232) := ⟨right236,continuous_snd.comp continuous_subtype_val⟩

theorem selectedV7237Separate (v : C(D,Shell236))
    (h : (∀ x, left236 (v x) ∈ Cube.boundary (Fin 2)) ∨
      (∀ x, right236 (v x) ∈ Cube.boundary (Fin 2))) :
    ((attach236 p q).comp v = p.val.comp (L237.comp v) ∧
      q.val.comp (R237.comp v) = ContinuousMap.const _ o) ∨
    ((attach236 p q).comp v = q.val.comp (R237.comp v) ∧
      p.val.comp (L237.comp v) = ContinuousMap.const _ o) := by
  rcases h with h|h
  · exact Or.inr ⟨ContinuousMap.ext (fun x => selectedV7236Left p q _ (h x)),
      ContinuousMap.ext (fun x => p.property _ (h x))⟩
  exact Or.inl ⟨ContinuousMap.ext (fun x => selectedV7236Right p q _ (h x)),
    ContinuousMap.ext (fun x => q.property _ (h x))⟩

theorem selectedV7237Local (s : C(D,Shell236)) :
    ∃ r : ℝ, 0 < r ∧ ∀ t : C(D,D), (∀ u v, dist (t u) (t v) ≤ r) →
      (∀ x, left236 (shift237 1 (s (t x))) ∈ Cube.boundary (Fin 2)) ∨
      (∀ x, right236 (shift237 1 (s (t x))) ∈ Cube.boundary (Fin 2)) := by
  have h := CompactSpace.uniformContinuous_of_continuous (L237.comp s).continuous
  obtain ⟨r,a,e⟩ := (Metric.uniformContinuous_iff.mp h) (1/4) (by norm_num)
  refine ⟨r/2,by linarith,fun t ht => ?_⟩
  by_cases k : ∀ x, right236 (s (t x)) ∈ Cube.boundary (Fin 2)
  · exact Or.inr k
  push Not at k
  obtain ⟨w,hw⟩ := k
  have z : left236 (s (t w)) ∈ Cube.boundary (Fin 2) := (s (t w)).property.resolve_right hw
  exact Or.inl fun x => selectedV7237Buffer _ _ z (e ((ht x w).trans_lt (by linarith)))

theorem selectedV7237Atom (s : Red235 (Y := Sh) b) :
    atom237 (X := X) ((attach236 p q).comp s.val) = 0 := by
  rw [selectedV7237Deform s]
  let v := (shiftMap237 1).comp s.val
  have w (i : Fin 4) (y : S 2) : v (face228 i y) = shift237 1 b :=
    congrArg (shift237 1) (selectedV7237Walls s i y)
  have l := selectedV7237Square (L237.comp v) p
    (fun i j y => congrArg left236 ((w i y).trans (w j y).symm))
  have m := selectedV7237Square (R237.comp v) q
    (fun i j y => congrArg right236 ((w i y).trans (w j y).symm))
  obtain ⟨r,a,e⟩ := selectedV7237Local s.val
  have z := selectedV7237Small (X := X) ((attach236 p q).comp v) (p.val.comp (L237.comp v))
    (q.val.comp (R237.comp v)) (ContinuousMap.const _ o) r a
    (fun t h => selectedV7237Separate p q (v.comp t) (e t h)) (by
      intro i t h
      apply selectedV7237Separate p q (v.comp t)
      have k (x : D) : (v.comp t) x = shift237 1 b := by
        obtain ⟨y,hy,_⟩ := selectedV7228Cover (t x) i (h x)
        change v (t x) = _
        rw [← hy,w]
      rcases (shift237 1 b).property with j|j
      · exact Or.inl fun x => by rw [k]; exact j
      exact Or.inr fun x => by rw [k]; exact j)
  rw [l,m,selectedV7237Const,sub_zero,sub_zero,add_zero] at z
  exact z

theorem selectedV7237Whitehead (u : Pi235 (Y := Sh) b) :
    onPi235 (attachMap236 p q) b u ∈ (hur235 (X := X) (attachMap236 p q b)).ker := by
  obtain ⟨s,rfl⟩ := selectedV7235Surjective (X := Sh) b u
  change degree235 (push235 (attachMap236 p q) s) ∈ (hur235 (X := X) (attachMap236 p q b)).ker
  rw [selectedV7236Kernel]
  exact (QuotientAddGroup.eq_zero_iff _).mp (selectedV7237Atom p q s)

theorem selectedV7237Compare (s : Red235 (Y := Sh) b) (u : Ch231 (TopCat.of Box235) 3) :
    ∃ c : Ch231 X 4, dFour235 X c = basis231 (X := X) ((attach236 p q).comp s.val) -
      push236 (X := Sh) (Y := X) (attach236 p q) 3 (shell236 u) := by
  rw [selectedV7236Shell,sub_zero]
  exact (QuotientAddGroup.eq_zero_iff _).mp (selectedV7237Atom p q s)
end Product

section Fundamental
local notation "Bx" => TopCat.of Box235
local notation "Ch" => Ch231 Sh
local notation "B" => basis231 (X := Sh)
local notation "P" => panel236
local notation "T" => (fun x y z : I => (![x,y,z] : Box235))

def staircase237 (v : D) : Box235 :=
  T (clip232 (v.val 1 + v.val 2 + v.val 3)) (clip232 (v.val 2 + v.val 3)) (clip232 (v.val 3))
def side237 (v : S 2) : Fin 4 → I :=
  ![1,clip232 (v.val 1 + v.val 2),clip232 (v.val 2),0]

theorem selectedV7237Stair : Continuous staircase237 := by
  apply continuous_pi
  intro i
  have h (k : Fin 4) : Continuous (fun v : D => v.val k) :=
    (continuous_apply k).comp continuous_subtype_val
  fin_cases i
  · exact selectedV7232Clip.comp (((h 1).add (h 2)).add (h 3))
  · exact selectedV7232Clip.comp ((h 2).add (h 3))
  exact selectedV7232Clip.comp (h 3)

def cut237 (i : Fin 4) (v : S 2) : Box235 :=
  ![T (1:I) (side237 v 1) (side237 v 2),T (side237 v 1) (side237 v 1) (side237 v 2),
    T (side237 v 1) (side237 v 2) (side237 v 2),T (side237 v 1) (side237 v 2) (0:I)] i

theorem selectedV7237Cut (i : Fin 4) (v : S 2) :
    staircase237 (face228 i v) = cut237 i v := by
  have e := v.property.2
  rw [Fin.sum_univ_three] at e
  have h (j : Fin 3) := selectedV7228Read i v j
  have k := selectedV7228Zero i v
  have a := h 0
  have b := h 1
  have c := h 2
  fin_cases i
  · change (face228 0 v).val 1 = v.val 0 at a
    change (face228 0 v).val 2 = v.val 1 at b
    change (face228 0 v).val 3 = v.val 2 at c
    change staircase237 (face228 0 v) = cut237 0 v
    rw [staircase237,a,b,c,e,selectedV7232Ends.2]
    rfl
  · change (face228 1 v).val 1 = 0 at k
    change (face228 1 v).val 2 = v.val 1 at b
    change (face228 1 v).val 3 = v.val 2 at c
    change staircase237 (face228 1 v) = cut237 1 v
    rw [staircase237,b,c,k,zero_add]
    rfl
  · change (face228 2 v).val 2 = 0 at k
    change (face228 2 v).val 1 = v.val 1 at b
    change (face228 2 v).val 3 = v.val 2 at c
    change staircase237 (face228 2 v) = cut237 2 v
    rw [staircase237,b,c,k,add_zero,zero_add]
    rfl
  · change (face228 3 v).val 3 = 0 at k
    change (face228 3 v).val 1 = v.val 1 at b
    change (face228 3 v).val 2 = v.val 2 at c
    change staircase237 (face228 3 v) = cut237 3 v
    rw [staircase237,b,c,k,add_zero,add_zero,selectedV7232Ends.1]
    rfl

def stair237 (p : Fin 3 → Fin 3) : Sim231 Bx 3 :=
  ⟨fun v i => staircase237 v (p i),continuous_pi fun i => (continuous_apply (p i)).comp selectedV7237Stair⟩

def cube237 : Ch231 Bx 3 :=
  basis231 (stair237 ![0,1,2]) - basis231 (stair237 ![0,2,1]) -
    basis231 (stair237 ![1,0,2]) + basis231 (stair237 ![1,2,0]) +
    basis231 (stair237 ![2,0,1]) - basis231 (stair237 ![2,1,0])

def sheet237 (f : C(Box235,Shell236)) (i j k : Fin 4) : Sim231 Sh 2 :=
  ⟨fun v => f (T (side237 v i) (side237 v j) (side237 v k)),by
    apply f.continuous.comp
    have a (m : Fin 4) : Continuous (fun v : S 2 => side237 v m) := by
      have h (k : Fin 3) : Continuous (fun v : S 2 => v.val k) :=
        (continuous_apply k).comp continuous_subtype_val
      fin_cases m
      · exact continuous_const
      · exact selectedV7232Clip.comp ((h 1).add (h 2))
      · exact selectedV7232Clip.comp (h 2)
      exact continuous_const
    apply continuous_pi
    intro m
    fin_cases m
    · exact a i
    · exact a j
    exact a k⟩


def idx237 (i : Fin 4) : Fin 3 → Fin 4 :=
  ![![0,1,2],![1,1,2],![1,2,2],![1,2,3]] i

theorem selectedV7237Section (f : C(Box235,Shell236)) (p : Fin 3 → Fin 3) (i : Fin 4) :
    face231 (X := Sh) (f.comp (stair237 p)) i =
      sheet237 f (idx237 i (p 0)) (idx237 i (p 1)) (idx237 i (p 2)) := by
  apply ContinuousMap.ext
  intro v
  change f (fun j => staircase237 (face228 i v) (p j)) = _
  rw [selectedV7237Cut]
  have e (j : Fin 3) : cut237 i v j = side237 v (idx237 i j) := by
    fin_cases i <;> fin_cases j <;> rfl
  apply congrArg f
  funext j
  fin_cases j <;> exact e _

def border237 (f : C(Box235,Shell236)) : Ch 2 :=
  B (sheet237 f 0 1 2) - B (sheet237 f 1 2 3) - B (sheet237 f 0 2 1) +
    B (sheet237 f 1 3 2) - B (sheet237 f 1 0 2) +
    B (sheet237 f 2 1 3) +
    B (sheet237 f 1 2 0) - B (sheet237 f 2 3 1) +
    B (sheet237 f 2 0 1) - B (sheet237 f 3 1 2) - B (sheet237 f 2 1 0) +
    B (sheet237 f 3 2 1)

set_option maxHeartbeats 5000000 in
theorem selectedV7237Border (f : C(Box235,Shell236)) :
    dThree231 Sh (push236 (X := Bx) (Y := Sh) f 3 cube237) = border237 f := by
  simp only [cube237,push236,map_add,map_sub,selectedV7231Basis,dThree231,selectedV7237Section]
  change (B (sheet237 f 0 1 2) + B (sheet237 f 1 2 2) -
    (B (sheet237 f 1 2 3) + B (sheet237 f 1 1 2))) -
    (B (sheet237 f 0 2 1) + B (sheet237 f 1 2 2) -
    (B (sheet237 f 1 3 2) + B (sheet237 f 1 2 1))) -
    (B (sheet237 f 1 0 2) + B (sheet237 f 2 1 2) -
    (B (sheet237 f 2 1 3) + B (sheet237 f 1 1 2))) +
    (B (sheet237 f 1 2 0) + B (sheet237 f 2 2 1) -
    (B (sheet237 f 2 3 1) + B (sheet237 f 1 2 1))) +
    (B (sheet237 f 2 0 1) + B (sheet237 f 2 1 2) -
    (B (sheet237 f 3 1 2) + B (sheet237 f 2 1 1))) -
    (B (sheet237 f 2 1 0) + B (sheet237 f 2 2 1) -
    (B (sheet237 f 3 2 1) + B (sheet237 f 2 1 1))) = _
  unfold border237
  abel

set_option maxHeartbeats 6500000 in
theorem selectedV7237Cycle : dThree231 Sh (shell236 cube237) = 0 := by
  have h0 : sheet237 (P false true 1 (.inr rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 0 1 2 := rfl
  have h1 : sheet237 (P false true 1 (.inr rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 0 2 1 := rfl
  have h2 : sheet237 (P false true 1 (.inr rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 0 1 2 := rfl
  have h3 : sheet237 (P false true 1 (.inr rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 0 2 1 := rfl
  have h4 : sheet237 (P false true 0 (.inl rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 3 1 2 := rfl
  have h5 : sheet237 (P false true 0 (.inl rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 3 2 1 := rfl
  have h6 : sheet237 (P false true 0 (.inl rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 3 1 2 := rfl
  have h7 : sheet237 (P false true 0 (.inl rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 3 2 1 := rfl
  have h8 : sheet237 (P true false 1 (.inr rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 1 0 2 := rfl
  have h9 : sheet237 (P true false 1 (.inr rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 2 0 1 := rfl
  have h10 : sheet237 (P true false 1 (.inr rfl)) 1 3 2 = sheet237 (P false true 0 (.inl rfl)) 1 0 2 := rfl
  have h11 : sheet237 (P true false 1 (.inr rfl)) 1 0 2 = sheet237 (P false true 1 (.inr rfl)) 1 0 2 := rfl
  have h12 : sheet237 (P true false 1 (.inr rfl)) 2 3 1 = sheet237 (P false true 0 (.inl rfl)) 2 0 1 := rfl
  have h13 : sheet237 (P true false 1 (.inr rfl)) 2 0 1 = sheet237 (P false true 1 (.inr rfl)) 2 0 1 := rfl
  have h14 : sheet237 (P true false 1 (.inr rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 1 0 2 := rfl
  have h15 : sheet237 (P true false 1 (.inr rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 2 0 1 := rfl
  have h16 : sheet237 (P true false 0 (.inl rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 1 3 2 := rfl
  have h17 : sheet237 (P true false 0 (.inl rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 2 3 1 := rfl
  have h18 : sheet237 (P true false 0 (.inl rfl)) 1 3 2 = sheet237 (P false true 0 (.inl rfl)) 1 3 2 := rfl
  have h19 : sheet237 (P true false 0 (.inl rfl)) 1 0 2 = sheet237 (P false true 1 (.inr rfl)) 1 3 2 := rfl
  have h20 : sheet237 (P true false 0 (.inl rfl)) 2 3 1 = sheet237 (P false true 0 (.inl rfl)) 2 3 1 := rfl
  have h21 : sheet237 (P true false 0 (.inl rfl)) 2 0 1 = sheet237 (P false true 1 (.inr rfl)) 2 3 1 := rfl
  have h22 : sheet237 (P true false 0 (.inl rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 1 3 2 := rfl
  have h23 : sheet237 (P true false 0 (.inl rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 2 3 1 := rfl
  have h24 : sheet237 (P true true 1 (.inr rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 1 2 0 := rfl
  have h25 : sheet237 (P true true 1 (.inr rfl)) 1 2 3 = sheet237 (P true false 0 (.inl rfl)) 1 2 0 := rfl
  have h26 : sheet237 (P true true 1 (.inr rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 2 1 0 := rfl
  have h27 : sheet237 (P true true 1 (.inr rfl)) 1 3 2 = sheet237 (P false true 0 (.inl rfl)) 1 2 0 := rfl
  have h28 : sheet237 (P true true 1 (.inr rfl)) 1 0 2 = sheet237 (P false true 1 (.inr rfl)) 1 2 0 := rfl
  have h29 : sheet237 (P true true 1 (.inr rfl)) 2 1 3 = sheet237 (P true false 0 (.inl rfl)) 2 1 0 := rfl
  have h30 : sheet237 (P true true 1 (.inr rfl)) 1 2 0 = sheet237 (P true false 1 (.inr rfl)) 1 2 0 := rfl
  have h31 : sheet237 (P true true 1 (.inr rfl)) 2 3 1 = sheet237 (P false true 0 (.inl rfl)) 2 1 0 := rfl
  have h32 : sheet237 (P true true 1 (.inr rfl)) 2 0 1 = sheet237 (P false true 1 (.inr rfl)) 2 1 0 := rfl
  have h33 : sheet237 (P true true 1 (.inr rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 1 2 0 := rfl
  have h34 : sheet237 (P true true 1 (.inr rfl)) 2 1 0 = sheet237 (P true false 1 (.inr rfl)) 2 1 0 := rfl
  have h35 : sheet237 (P true true 1 (.inr rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 2 1 0 := rfl
  have h36 : sheet237 (P true true 0 (.inl rfl)) 0 1 2 = sheet237 (P false false 1 (.inr rfl)) 1 2 3 := rfl
  have h37 : sheet237 (P true true 0 (.inl rfl)) 1 2 3 = sheet237 (P true false 0 (.inl rfl)) 1 2 3 := rfl
  have h38 : sheet237 (P true true 0 (.inl rfl)) 0 2 1 = sheet237 (P false false 1 (.inr rfl)) 2 1 3 := rfl
  have h39 : sheet237 (P true true 0 (.inl rfl)) 1 3 2 = sheet237 (P false true 0 (.inl rfl)) 1 2 3 := rfl
  have h40 : sheet237 (P true true 0 (.inl rfl)) 1 0 2 = sheet237 (P false true 1 (.inr rfl)) 1 2 3 := rfl
  have h41 : sheet237 (P true true 0 (.inl rfl)) 2 1 3 = sheet237 (P true false 0 (.inl rfl)) 2 1 3 := rfl
  have h42 : sheet237 (P true true 0 (.inl rfl)) 1 2 0 = sheet237 (P true false 1 (.inr rfl)) 1 2 3 := rfl
  have h43 : sheet237 (P true true 0 (.inl rfl)) 2 3 1 = sheet237 (P false true 0 (.inl rfl)) 2 1 3 := rfl
  have h44 : sheet237 (P true true 0 (.inl rfl)) 2 0 1 = sheet237 (P false true 1 (.inr rfl)) 2 1 3 := rfl
  have h45 : sheet237 (P true true 0 (.inl rfl)) 3 1 2 = sheet237 (P false false 0 (.inl rfl)) 1 2 3 := rfl
  have h46 : sheet237 (P true true 0 (.inl rfl)) 2 1 0 = sheet237 (P true false 1 (.inr rfl)) 2 1 3 := rfl
  have h47 : sheet237 (P true true 0 (.inl rfl)) 3 2 1 = sheet237 (P false false 0 (.inl rfl)) 2 1 3 := rfl
  simp only [shell236,diff236,map_sub,map_add,selectedV7237Border,border237,
    h0,h1,h2,h3,h4,h5,h6,h7,h8,h9,h10,h11,h12,h13,h14,h15,h16,h17,h18,h19,h20,h21,h22,h23,h24,h25,h26,h27,h28,h29,h30,h31,h32,h33,h34,h35,h36,h37,h38,h39,h40,h41,h42,h43,h44,h45,h46,h47]
  abel

abbrev ShellMap237 := C(Shell236,Shell236)
def action237 (f : ShellMap237) := push236 (X := Sh) (Y := Sh) f 3

theorem selectedV7237Sweep (H : C(I × Shell236,Shell236)) (f g : ShellMap237)
    (a : ∀ y, H (0,y) = f y) (b : ∀ y, H (1,y) = g y)
    (z : Ch 3) (hz : dThree231 Sh z = 0) :
    mod237 Sh (action237 g z) = mod237 Sh (action237 f z) := by
  let J (s : Sim231 Sh 3) : C(Cylinder231 3,Shell236) :=
    ⟨fun v => H (v.1,s v.2),H.continuous.comp (continuous_fst.prodMk
      (s.continuous.comp continuous_snd))⟩
  let W (s : Sim231 Sh 2) : C(Cylinder231 2,Shell236) :=
    ⟨fun v => H (v.1,s v.2),H.continuous.comp (continuous_fst.prodMk
      (s.continuous.comp continuous_snd))⟩
  let U := extend231 (X := Sh) (fun s => prism235 (X := Sh) (J s))
  let L := extend231 (X := Sh) (fun s => prism231 (X := Sh) (W s))
  have e : (dFour235 Sh).comp U = action237 g - action237 f - L.comp (dThree231 Sh) := by
    apply selectedV7231Ext
    intro s
    have k := selectedV7235Prism (X := Sh) (J s) (f.comp s) (g.comp s)
      (fun y => a (s y)) (fun y => b (s y))
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,U,L,action237,push236,dThree231,
      selectedV7231Basis,k,map_add,map_sub]
    rfl
  rw [← sub_eq_zero,← map_sub]
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨U z,?_⟩
  have t := DFunLike.congr_fun e z
  simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,hz,map_zero,sub_zero] at t
  exact t

def head237 (v : Shell236) : I := left236 v 0
def tail237 (v : Shell236) : Box235 := T (left236 v 1) (right236 v 0) (right236 v 1)
def on237 (u : I) := u = 0 ∨ u = 1
def rim237 (y : Box235) := ∃ i, on237 (y i)

theorem selectedV7237Rim (v : Shell236) : on237 (head237 v) ∨ rim237 (tail237 v) := by
  rcases v.property with ⟨i,h⟩|⟨i,h⟩
  · fin_cases i
    · exact Or.inl h
    exact Or.inr ⟨0,h⟩
  fin_cases i
  · exact Or.inr ⟨1,h⟩
  exact Or.inr ⟨2,h⟩

def mk237 (t : I) (y : Box235) (h : on237 t ∨ rim237 y) : Shell236 :=
  ⟨(box232 t (y 0),box232 (y 1) (y 2)),by
    rcases h with a|⟨i,a⟩
    · exact Or.inl ⟨0,a⟩
    fin_cases i
    · exact Or.inl ⟨1,a⟩
    · exact Or.inr ⟨0,a⟩
    exact Or.inr ⟨1,a⟩⟩

theorem selectedV7237Mk {Z : Type} [TopologicalSpace Z] {t : Z → I} {y : Z → Box235}
    (ht : Continuous t) (hy : Continuous y) (h : ∀ z, on237 (t z) ∨ rim237 (y z)) :
    Continuous (fun z => mk237 (t z) (y z) (h z)) := by
  apply Continuous.subtype_mk
  apply Continuous.prodMk
  · apply continuous_pi
    intro i
    fin_cases i
    · exact ht
    exact (continuous_apply 0).comp hy
  apply continuous_pi
  intro i
  fin_cases i
  · exact (continuous_apply 1).comp hy
  exact (continuous_apply 2).comp hy

theorem selectedV7237Head : Continuous head237 :=
  (continuous_apply 0).comp L237.continuous

theorem selectedV7237Tail : Continuous tail237 := by
  apply continuous_pi
  intro i
  fin_cases i
  · exact (continuous_apply 1).comp L237.continuous
  · exact (continuous_apply 0).comp R237.continuous
  exact (continuous_apply 1).comp R237.continuous

theorem selectedV7237Restore (v : Shell236) :
    mk237 (head237 v) (tail237 v) (selectedV7237Rim v) = v := by
  apply Subtype.ext
  apply Prod.ext <;> funext i <;> fin_cases i <;> rfl

def blend237 (t a b : I) := clip232 ((1-t.val)*a.val + t.val*b.val)
theorem selectedV7237Begin (a b : I) : blend237 0 a b = a := by
  change clip232 ((1-(0:ℝ))*a.val+0*b.val) = a
  rw [sub_zero,one_mul,zero_mul,add_zero]
  exact Set.projIcc_val _ _
theorem selectedV7237End (a b : I) : blend237 1 a b = b := by
  change clip232 ((1-(1:ℝ))*a.val+1*b.val) = b
  rw [sub_self,zero_mul,zero_add,one_mul]
  exact Set.projIcc_val _ _
theorem selectedV7237Fixed (t a : I) : blend237 t a a = a := by
  rw [blend237,show (1-t.val)*a.val + t.val*a.val = a.val by ring]
  exact Set.projIcc_val _ _

def bias237 : Fin 3 → ℝ := ![12,8,4]
def zoom237 (y : Box235) : Box235 := fun i => clip232 (16*(y i).val-bias237 i)
def depth237 (y : Box235) : I :=
  clip232 (8 * min (min (1-(y 0).val) ((y 0).val-(y 1).val))
    (min ((y 1).val-(y 2).val) (y 2).val))

theorem selectedV7237Low (r : ℝ) (h : r ≤ 0) : clip232 r = 0 :=
  Subtype.ext (max_eq_left ((min_le_right _ _).trans h))

theorem selectedV7237High (r : ℝ) (h : 1 ≤ r) : clip232 r = 1 := by
  apply Subtype.ext
  change max 0 (min 1 r) = 1
  rw [min_eq_left h,max_eq_right (by norm_num)]

theorem selectedV7237Zoom (y : Box235) (i : Fin 3) (h : on237 (y i)) : zoom237 y i = y i := by
  have a : 0 ≤ bias237 i ∧ bias237 i ≤ 15 := by fin_cases i <;> norm_num [bias237]
  unfold zoom237
  rcases h with h|h
  · rw [h]
    apply selectedV7237Low
    change 16*(0:ℝ) - _ ≤ _
    linarith [a.1]
  rw [h]
  apply selectedV7237High
  change 1 ≤ 16*(1:ℝ) - _
  linarith [a.2]

theorem selectedV7237Deep (y : Box235) (h : ¬rim237 (zoom237 y)) : depth237 y = 1 := by
  have k (i : Fin 3) : bias237 i < 16*(y i).val ∧ 16*(y i).val < bias237 i + 1 := by
    constructor
    · by_contra! e
      exact h ⟨i,Or.inl (selectedV7237Low _ (sub_nonpos.mpr e))⟩
    by_contra! e
    exact h ⟨i,Or.inr (selectedV7237High _ (by linarith))⟩
  have a : 12 < 16*(y 0).val ∧ 16*(y 0).val < 12+1 := k 0
  have b : 8 < 16*(y 1).val ∧ 16*(y 1).val < 8+1 := k 1
  have c : 4 < 16*(y 2).val ∧ 16*(y 2).val < 4+1 := k 2
  apply selectedV7237High
  have e : (1:ℝ)/8 ≤ min (min (1-(y 0).val) ((y 0).val-(y 1).val))
      (min ((y 1).val-(y 2).val) (y 2).val) :=
    le_min (le_min (by linarith) (by linarith)) (le_min (by linarith) (by linarith))
  linarith

def level237 (v : Shell236) := min (head237 v) (depth237 (tail237 v))
def height237 (v : Shell236) := clip232 (2*(level237 v).val-1)
def scale237 (v : Shell236) := clip232 (2*(level237 v).val)
def shrink237 (u : I) (y : Box235) : Box235 := fun i => blend237 u 0 (y i)

theorem selectedV7237Outer (v : Shell236) (h : ¬rim237 (zoom237 (tail237 v))) :
    height237 v = head237 v ∧ on237 (head237 v) := by
  have k : on237 (head237 v) := by
    rcases selectedV7237Rim v with a|⟨i,e⟩
    · exact a
    exact (h ⟨i,by rw [selectedV7237Zoom _ _ e]; exact e⟩).elim
  refine ⟨?_,k⟩
  rw [height237,level237,selectedV7237Deep _ h,min_eq_left (show head237 v ≤ 1 from (head237 v).property.2)]
  rcases k with k|k
  · rw [k]
    exact selectedV7237Low _ (by change 2*(0:ℝ)-1 ≤ 0; norm_num)
  rw [k]
  exact selectedV7237High _ (by change 1 ≤ 2*(1:ℝ)-1; norm_num)

def first237 (z : I × Shell236) : Shell236 :=
  mk237 (head237 z.2) (fun i => blend237 z.1 (tail237 z.2 i) (zoom237 (tail237 z.2) i)) (by
    rcases selectedV7237Rim z.2 with a|⟨i,e⟩
    · exact Or.inl a
    right
    refine ⟨i,?_⟩
    change on237 (blend237 z.1 (tail237 z.2 i) (zoom237 (tail237 z.2) i))
    rw [selectedV7237Zoom _ _ e,selectedV7237Fixed]
    exact e)

def second237 (z : I × Shell236) : Shell236 :=
  mk237 (blend237 z.1 (head237 z.2) (height237 z.2)) (zoom237 (tail237 z.2)) (by
    by_cases h : rim237 (zoom237 (tail237 z.2))
    · exact Or.inr h
    rw [(selectedV7237Outer _ h).1,selectedV7237Fixed]
    exact Or.inl (selectedV7237Outer _ h).2)

def third237 (z : I × Shell236) : Shell236 :=
  mk237 (height237 z.2) (shrink237 (blend237 z.1 1 (scale237 z.2)) (zoom237 (tail237 z.2))) (by
    by_cases h : height237 z.2 = 0
    · exact Or.inl (.inl h)
    have e : scale237 z.2 = 1 := by
      apply selectedV7237High
      by_contra! t
      exact h (selectedV7237Low _ (by linarith))
    have j : shrink237 (blend237 z.1 1 (scale237 z.2)) (zoom237 (tail237 z.2)) =
        zoom237 (tail237 z.2) := by
      rw [e,selectedV7237Fixed]
      funext i
      exact selectedV7237End _ _
    rw [j]
    by_cases a : rim237 (zoom237 (tail237 z.2))
    · exact Or.inr a
    rw [(selectedV7237Outer _ a).1]
    exact Or.inl (selectedV7237Outer _ a).2)

theorem selectedV7237Blend {Z : Type} [TopologicalSpace Z] {t a b : Z → I}
    (h : Continuous t) (j : Continuous a) (k : Continuous b) :
    Continuous (fun z => blend237 (t z) (a z) (b z)) :=
  selectedV7232Clip.comp (((continuous_const.sub (continuous_subtype_val.comp h)).mul
    (continuous_subtype_val.comp j)).add ((continuous_subtype_val.comp h).mul (continuous_subtype_val.comp k)))

theorem selectedV7237Magnify : Continuous zoom237 := by
  apply continuous_pi
  intro i
  exact selectedV7232Clip.comp ((continuous_const.mul
    (continuous_subtype_val.comp (continuous_apply i))).sub continuous_const)

theorem selectedV7237Level : Continuous level237 := by
  apply selectedV7237Head.min
  have e : Continuous depth237 := by
    unfold depth237
    apply selectedV7232Clip.comp
    fun_prop
  exact e.comp selectedV7237Tail

theorem selectedV7237Height : Continuous height237 :=
  selectedV7232Clip.comp ((continuous_const.mul (continuous_subtype_val.comp selectedV7237Level)).sub continuous_const)

theorem selectedV7237Scale : Continuous scale237 :=
  selectedV7232Clip.comp (continuous_const.mul (continuous_subtype_val.comp selectedV7237Level))

def H₁237 : C(I × Shell236,Shell236) := ⟨first237,by
  unfold first237
  apply selectedV7237Mk (selectedV7237Head.comp continuous_snd)
  apply continuous_pi
  intro i
  exact selectedV7237Blend continuous_fst ((continuous_apply i).comp (selectedV7237Tail.comp continuous_snd))
    ((continuous_apply i).comp (selectedV7237Magnify.comp (selectedV7237Tail.comp continuous_snd)))⟩

def H₂237 : C(I × Shell236,Shell236) := ⟨second237,by
  unfold second237
  exact selectedV7237Mk (selectedV7237Blend continuous_fst (selectedV7237Head.comp continuous_snd)
    (selectedV7237Height.comp continuous_snd))
    (selectedV7237Magnify.comp (selectedV7237Tail.comp continuous_snd)) _⟩

def H₃237 : C(I × Shell236,Shell236) := ⟨third237,by
  unfold third237
  apply selectedV7237Mk (selectedV7237Height.comp continuous_snd)
  apply continuous_pi
  intro i
  exact selectedV7237Blend (selectedV7237Blend continuous_fst continuous_const
    (selectedV7237Scale.comp continuous_snd)) continuous_const
    ((continuous_apply i).comp (selectedV7237Magnify.comp (selectedV7237Tail.comp continuous_snd)))⟩

def stop237 (H : C(I × Shell236,Shell236)) : ShellMap237 :=
  ⟨fun x => H (1,x),H.continuous.comp (continuous_const.prodMk continuous_id)⟩
def pinch237 := stop237 H₃237


theorem selectedV7237MkEq {a b : I} {x y : Box235} {h : on237 a ∨ rim237 x}
    {k : on237 b ∨ rim237 y} (e : a = b) (f : ∀ i, x i = y i) :
    mk237 a x h = mk237 b y k := by
  subst b
  have t := funext f
  subst y
  rfl

theorem selectedV7237Pinch (z : Ch 3) (hz : dThree231 Sh z = 0) :
    mod237 Sh (action237 pinch237 z) = mod237 Sh z := by
  have a (v : Shell236) : H₁237 (0,v) = (ContinuousMap.id Shell236) v := by
    change first237 (0,v) = v
    refine Eq.trans ?_ (selectedV7237Restore v)
    unfold first237
    exact selectedV7237MkEq rfl (fun _ => selectedV7237Begin _ _)
  have b (v : Shell236) : H₂237 (0,v) = stop237 H₁237 v := by
    change second237 (0,v) = first237 (1,v)
    unfold second237 first237
    exact selectedV7237MkEq (selectedV7237Begin _ _) (fun _ => (selectedV7237End _ _).symm)
  have c (v : Shell236) : H₃237 (0,v) = stop237 H₂237 v := by
    change third237 (0,v) = second237 (1,v)
    unfold third237 second237
    apply selectedV7237MkEq (selectedV7237End _ _).symm
    intro i
    change blend237 (blend237 0 1 (scale237 v)) 0 (zoom237 (tail237 v) i) = _
    rw [selectedV7237Begin,selectedV7237End]
  have e : action237 (ContinuousMap.id Shell236) = AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    rw [action237,push236,selectedV7231Basis]
    rfl
  have t := selectedV7237Sweep H₁237 _ (stop237 H₁237) a (fun _ => rfl) z hz
  rw [e,AddMonoidHom.id_apply] at t
  exact (selectedV7237Sweep H₃237 _ pinch237 c (fun _ => rfl) z hz).trans
    ((selectedV7237Sweep H₂237 _ (stop237 H₂237) b (fun _ => rfl) z hz).trans t)

def origin237 := mk237 0 (fun _ => 0) (Or.inl (Or.inl rfl))

theorem selectedV7237Collapse (v : Shell236) (h : level237 v = 0) : pinch237 v = origin237 := by
  have a : height237 v = 0 := by
    rw [height237,h]
    exact selectedV7237Low _ (by change 2*(0:ℝ)-1 ≤ 0; norm_num)
  have b : scale237 v = 0 := by
    rw [scale237,h]
    exact selectedV7237Low _ (by change 2*(0:ℝ) ≤ 0; norm_num)
  change third237 (1,v) = _
  unfold third237 origin237
  apply selectedV7237MkEq a
  intro i
  change blend237 (blend237 1 1 (scale237 v)) 0 (zoom237 (tail237 v) i) = 0
  rw [selectedV7237End,b,selectedV7237Begin]

theorem selectedV7237Ordered (y : Box235) (h : depth237 y ≠ 0) :
    y 0 < 1 ∧ y 1 < y 0 ∧ y 2 < y 1 ∧ 0 < y 2 := by
  have a : 0 < 8 * min (min (1-(y 0).val) ((y 0).val-(y 1).val))
      (min ((y 1).val-(y 2).val) (y 2).val) := lt_of_not_ge fun e => h (selectedV7237Low _ e)
  have b := pos_of_mul_pos_right a (by norm_num)
  simp only [lt_min_iff,sub_pos] at b
  exact ⟨b.1.1,b.1.2,b.2.1,b.2.2⟩

theorem selectedV7237Outside (v : Shell236) (h : head237 v = 0 ∨ rim237 (tail237 v)) :
    pinch237 v = origin237 := by
  apply selectedV7237Collapse
  rcases h with h|⟨i,h⟩
  · rw [level237,h,min_eq_left (show (0:I) ≤ depth237 _ from (depth237 (tail237 v)).property.1)]
  have a : depth237 (tail237 v) = 0 := by
    by_contra k
    obtain ⟨p,q,r,s⟩ := selectedV7237Ordered _ k
    have e (j : Fin 3) : 0 < tail237 v j ∧ tail237 v j < 1 := by
      fin_cases j
      · exact ⟨(s.trans r).trans q,p⟩
      · exact ⟨s.trans r,q.trans p⟩
      exact ⟨s,r.trans (q.trans p)⟩
    exact h.elim (e i).1.ne' (e i).2.ne
  rw [level237,a,min_eq_right (show (0:I) ≤ head237 v from (head237 v).property.1)]

def upper237 : C(Box235,Shell236) := (P false false 1 (.inr rfl))

theorem selectedV7237Delete (z : Box235)
    (h : z 0 = 1 ∨ z 0 ≤ z 1 ∨ z 1 ≤ z 2 ∨ z 2 = 0) :
    pinch237 (upper237 z) = origin237 := by
  apply selectedV7237Collapse
  have a : depth237 z = 0 := by
    by_contra u
    obtain ⟨b,c,d,e⟩ := selectedV7237Ordered z u
    rcases h with h|h|h|h
    · exact b.ne h
    · exact c.not_ge h
    · exact d.not_ge h
    exact e.ne' h
  have k : tail237 (upper237 z) = z := by funext i; fin_cases i <;> rfl
  rw [level237,k,a,min_eq_right (show (0:I) ≤ head237 _ from (head237 (upper237 z)).property.1)]

def generator237 : Red235 (Y := Sh) origin237 :=
  ⟨pinch237.comp (upper237.comp (stair237 ![0,1,2])),by
    intro i
    apply ContinuousMap.ext
    intro v
    have e : stair237 ![0,1,2] (face228 i v) = cut237 i v := by
      refine Eq.trans ?_ (selectedV7237Cut i v)
      funext j
      fin_cases j <;> rfl
    change pinch237 (upper237 (stair237 ![0,1,2] (face228 i v))) = origin237
    rw [e]
    apply selectedV7237Delete
    fin_cases i
    · exact Or.inl rfl
    · exact Or.inr (Or.inl le_rfl)
    · exact Or.inr (Or.inr (Or.inl le_rfl))
    exact Or.inr (Or.inr (Or.inr rfl))⟩

theorem selectedV7237Rank (v : D) :
    staircase237 v 2 ≤ staircase237 v 1 ∧ staircase237 v 1 ≤ staircase237 v 0 := by
  have k {a b : ℝ} (e : a ≤ b) : clip232 a ≤ clip232 b :=
    max_le_max le_rfl (min_le_min le_rfl e)
  exact ⟨k (show v.val 3 ≤ v.val 2 + v.val 3 by linarith [v.property.1 2]),
    k (show v.val 2+v.val 3 ≤ v.val 1+v.val 2+v.val 3 by linarith [v.property.1 1])⟩

def image237 (f : C(Box235,Shell236)) (p : Fin 3 → Fin 3) : Raw237 Sh :=
  atom237 (X := Sh) (pinch237.comp (f.comp (stair237 p)))

theorem selectedV7237Top :
    mod237 Sh (action237 pinch237 (push236 (X := Bx) (Y := Sh) upper237 3 cube237)) =
      atom237 generator237.val := by
  have e (p : Fin 3 → Fin 3) (a : ∀ z : D, staircase237 z (p 0) ≤ staircase237 z (p 1) ∨
      staircase237 z (p 1) ≤ staircase237 z (p 2)) : image237 upper237 p = 0 := by
    have w : pinch237.comp (upper237.comp (stair237 p)) = ContinuousMap.const _ origin237 := by
      apply ContinuousMap.ext
      intro z
      exact selectedV7237Delete (stair237 p z)
        (Or.inr ((a z).imp_right (fun h => Or.inl h)))
    rw [image237,w,selectedV7237Const]
  have a := e ![0,2,1] (fun z => Or.inr (selectedV7237Rank z).1)
  have b := e ![1,0,2] (fun z => Or.inl (selectedV7237Rank z).2)
  have c := e ![1,2,0] (fun z => Or.inr ((selectedV7237Rank z).1.trans (selectedV7237Rank z).2))
  have d := e ![2,0,1] (fun z => Or.inl ((selectedV7237Rank z).1.trans (selectedV7237Rank z).2))
  have k := e ![2,1,0] (fun z => Or.inl (selectedV7237Rank z).1)
  simp only [cube237,action237,push236,map_add,map_sub,selectedV7231Basis]
  change image237 upper237 ![0,1,2] - image237 upper237 ![0,2,1] - image237 upper237 ![1,0,2] +
    image237 upper237 ![1,2,0] + image237 upper237 ![2,0,1] - image237 upper237 ![2,1,0] = _
  rw [a,b,c,d,k,sub_zero,sub_zero,add_zero,add_zero,sub_zero]
  rfl

theorem selectedV7237Side (f : C(Box235,Shell236))
    (h : ∀ z, head237 (f z) = 0 ∨ rim237 (tail237 (f z))) :
    mod237 Sh (action237 pinch237 (push236 (X := Bx) (Y := Sh) f 3 cube237)) = 0 := by
  have e (p : Fin 3 → Fin 3) :
      pinch237.comp (f.comp (stair237 p)) = ContinuousMap.const _ origin237 :=
    ContinuousMap.ext (fun z => selectedV7237Outside _ (h _))
  simp only [cube237,action237,push236,map_add,map_sub,selectedV7231Basis,e]
  abel

theorem selectedV7237Fundamental :
    ∃ c : Ch 4, dFour235 Sh c = B generator237.val - shell236 cube237 := by
  suffices h : mod237 Sh (B generator237.val) = mod237 Sh (shell236 cube237) by
    rw [← sub_eq_zero,← map_sub] at h
    exact (QuotientAddGroup.eq_zero_iff _).mp h
  rw [← selectedV7237Pinch _ selectedV7237Cycle]
  have h1 := selectedV7237Side (P false false 0 (.inl rfl)) (fun _ => Or.inl rfl)
  have h2 := selectedV7237Side (P false true 1 (.inr rfl)) (fun _ => Or.inr ⟨0,Or.inr rfl⟩)
  have h3 := selectedV7237Side (P false true 0 (.inl rfl)) (fun _ => Or.inr ⟨0,Or.inl rfl⟩)
  have h4 := selectedV7237Side (P true false 1 (.inr rfl)) (fun _ => Or.inr ⟨1,Or.inr rfl⟩)
  have h5 := selectedV7237Side (P true false 0 (.inl rfl)) (fun _ => Or.inr ⟨1,Or.inl rfl⟩)
  have h6 := selectedV7237Side (P true true 1 (.inr rfl)) (fun _ => Or.inr ⟨2,Or.inr rfl⟩)
  have h7 := selectedV7237Side (P true true 0 (.inl rfl)) (fun _ => Or.inr ⟨2,Or.inl rfl⟩)
  simp only [shell236,diff236,map_add,map_sub,h1,h2,h3,h4,h5,h6,h7,sub_zero,add_zero]
  exact selectedV7237Top.symm

def whitehead237 (p q : GenLoop (Fin 2) X o) : Pi235 (Y := X) (attachMap236 p q origin237) :=
  onPi235 (attachMap236 p q) origin237 (degree235 generator237)

theorem selectedV7237FundamentalKernel (p q : GenLoop (Fin 2) X o) :
    whitehead237 p q ∈ (hur235 (X := X) (attachMap236 p q origin237)).ker := by
  obtain ⟨c,h⟩ := selectedV7237Fundamental
  exact selectedV7236Whitehead p q generator237 cube237 c h

theorem selectedV7237Origin (p q : GenLoop (Fin 2) X o) : attachMap236 p q origin237 = o :=
  (selectedV7236Left p q origin237 ⟨0,Or.inl rfl⟩).trans (q.property _ ⟨0,Or.inl rfl⟩)

def rebase237 {x y : X} (e : x = y) (u : Pi235 x) : Pi235 y := e ▸ u

theorem selectedV7237Rebase {x y : X} (e : x = y) (u : Pi235 x) :
    hur235 y (rebase237 e u) = hur235 x u := by
  subst y
  rfl

def product237 (p q : GenLoop (Fin 2) X o) : Pi235 o :=
  rebase237 (selectedV7237Origin p q) (whitehead237 p q)

theorem selectedV7237Product (p q : GenLoop (Fin 2) X o) :
    hur235 o (product237 p q) = 0 := by
  rw [product237,selectedV7237Rebase]
  exact selectedV7237FundamentalKernel p q

theorem selectedV7237C60 (p q : GenLoop (Fin 2) target231 base230) :
    product237 (X := target231) p q = 0 := selectedV7237Zero _

theorem selectedV7237BaseZero (u : Pi235 (Y := X₀) o₀) : u = 0 :=
  Additive.toMul.injective ((selectedV7237Base (n := 3) le_rfl).elim _ _)

theorem selectedV7237Down (p q : GenLoop (Fin 2) X₀ o₀) :
    product237 (X := X₀) p q = 0 := selectedV7237BaseZero _

end Fundamental

section Conical
abbrev Box237 (k : ℕ) := Fin k → I
def tailBox237 (x : Box237 (n+1)) : Box237 n := fun i => x i.succ
def add237 (t : I) (x : Box237 n) : Box237 (n+1) := Fin.cons t x
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face

def ball237 : (k : ℕ) → C(Box237 k,S k)
  | 0 => ContinuousMap.const _ (_root_.stdSimplex.vertex 0)
  | k+1 => ⟨fun z => Cone (ball237 k (tailBox237 z)) (z 0),
      selectedV7232Cone.comp (((ball237 k).continuous.comp
        (continuous_pi fun i => continuous_apply i.succ)).prodMk (continuous_apply 0))⟩

theorem selectedV7237Cone (x : Box237 n) (t : I) :
    ball237 (n+1) (add237 t x) = Cone (ball237 n x) t := by
  have e : tailBox237 (add237 t x) = x := by funext i; simp [tailBox237,add237]
  change Cone (ball237 n (tailBox237 (add237 t x))) _ = _
  rw [e]
  rfl

theorem selectedV7237Point (y : S 0) : y = _root_.stdSimplex.vertex 0 := by
  apply Subtype.ext
  funext i
  fin_cases i
  have h := y.property.2
  simpa [_root_.stdSimplex.vertex] using h

theorem selectedV7237Onto (k : ℕ) : Function.Surjective (ball237 k) := by
  induction k with
  | zero => exact fun y => ⟨fun _ => 0,(selectedV7237Point y).symm⟩
  | succ k ih =>
    intro p
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
    obtain ⟨x,rfl⟩ := ih y
    exact ⟨_,selectedV7237Cone x t⟩

theorem selectedV7237Fibres (x y : Box237 n) (e : ball237 n x = ball237 n y) :
    x = y ∨ x ∈ Cube.boundary (Fin n) ∧ y ∈ Cube.boundary (Fin n) := by
  induction n with
  | zero => exact Or.inl (Subsingleton.elim _ _)
  | succ n ih =>
    obtain ⟨k,a⟩ := selectedV7232Fibres (ball237 n (tailBox237 x)) (ball237 n (tailBox237 y))
      (x 0) (y 0) e
    rcases a with h|h
    · exact Or.inr ⟨⟨0,.inl h⟩,⟨0,.inl (k.symm.trans h)⟩⟩
    rcases ih _ _ h with t|⟨⟨i,u⟩,⟨j,v⟩⟩
    · left
      funext i
      cases i using Fin.cases with
      | zero => exact k
      | succ j => exact congrFun t j
    exact Or.inr ⟨⟨i.succ,u⟩,⟨j.succ,v⟩⟩

theorem selectedV7237Boundary (i : Fin (n+2)) (y : S n) :
    ∃ z ∈ Cube.boundary (Fin (n+1)), ball237 (n+1) z = Face i y := by
  induction n with
  | zero =>
    rw [selectedV7237Point y]
    fin_cases i
    · exact ⟨fun _ => 1,⟨0,.inr rfl⟩,(selectedV7128Ends _).2⟩
    refine ⟨fun _ => 0,⟨0,.inl rfl⟩,?_⟩
    refine (selectedV7128Ends (_root_.stdSimplex.vertex 0 : S 0)).1.trans ?_
    rw [selectedV7128Vertex]
    rfl
  | succ n ih =>
    cases i using Fin.cases with
    | zero =>
      obtain ⟨z,rfl⟩ := selectedV7237Onto (n+1) y
      exact ⟨add237 1 z,⟨0,.inr rfl⟩,(selectedV7237Cone z 1).trans (selectedV7128Ends _).2⟩
    | succ j =>
      obtain ⟨u,t,rfl⟩ := selectedV7232Onto y
      obtain ⟨z,⟨k,h⟩,r⟩ := ih j u
      refine ⟨add237 t z,⟨k.succ,?_⟩,?_⟩
      · simpa [add237] using h
      rw [selectedV7237Cone,r,selectedV7128Natural]

theorem selectedV7237Family (g : C(I × Box237 (n+1),X))
    (h : ∀ t z, z ∈ Cube.boundary (Fin (n+1)) → g (t,z) = o) :
    ∃ H : C(Cylinder231 (n+1),X), (∀ t z, H (t,ball237 (n+1) z) = g (t,z)) ∧
      ∀ i t y, H (t,face228 i y) = o := by
  let f : C(I × Box237 (n+1),Cylinder231 (n+1)) :=
    ⟨fun z => (z.1,ball237 (n+1) z.2),
      continuous_fst.prodMk ((ball237 (n+1)).continuous.comp continuous_snd)⟩
  have a : Function.Surjective f := by
    rintro ⟨t,y⟩
    obtain ⟨z,rfl⟩ := selectedV7237Onto (n+1) y
    exact ⟨(t,z),rfl⟩
  obtain ⟨H,e⟩ := selectedV7231Descend f a g (by
    rintro ⟨t,z⟩ ⟨u,w⟩ k
    have b : t = u := congrArg Prod.fst k
    subst u
    rcases selectedV7237Fibres z w (congrArg Prod.snd k) with rfl|⟨j,l⟩
    · rfl
    exact (h t z j).trans (h t w l).symm)
  refine ⟨H,fun t z => e (t,z),?_⟩
  intro i t y
  obtain ⟨z,b,r⟩ := selectedV7237Boundary i y
  change H (t,Face i y) = o
  rw [← r]
  exact (e (t,z)).trans (h _ _ b)

theorem selectedV7237Represent (p : GenLoop (Fin (n+1)) X o) :
    ∃ s : reduced236 o n, ∀ z, s.val (ball237 (n+1) z) = p z := by
  obtain ⟨H,e,h⟩ := selectedV7237Family (o := o)
    (show C(I × Box237 (n+1),X) from ⟨fun z => p z.2,p.val.continuous.comp continuous_snd⟩)
    (fun _ => p.property)
  exact ⟨⟨⟨fun y => H (0,y),H.continuous.comp (continuous_const.prodMk continuous_id)⟩,
    fun i => ContinuousMap.ext (h i 0)⟩,e 0⟩

theorem selectedV7237RimImage (z : Box237 (n+1)) (h : z ∈ Cube.boundary (Fin (n+1))) :
    ∃ i : Fin (n+2), (ball237 (n+1) z).val i = 0 := by
  induction n with
  | zero =>
    obtain ⟨i,k⟩ := h
    fin_cases i
    change z 0 = 0 ∨ z 0 = 1 at k
    rcases k with k|k
    · refine ⟨1,?_⟩
      exact (selectedV7232Tail (ball237 0 (tailBox237 z)) (z 0) 0).trans (by rw [k]; exact zero_mul _)
    exact ⟨0,(selectedV7232Head (ball237 0 (tailBox237 z)) (z 0)).trans (by rw [k]; exact sub_self _)⟩
  | succ n ih =>
    obtain ⟨i,k⟩ := h
    cases i using Fin.cases with
    | zero =>
      rcases k with k|k
      · exact ⟨(0 : Fin (n+2)).succ,(selectedV7232Tail (ball237 (n+1) (tailBox237 z))
          (z 0) 0).trans (by rw [k]; exact zero_mul _)⟩
      exact ⟨0,(selectedV7232Head (ball237 (n+1) (tailBox237 z)) (z 0)).trans
        (by rw [k]; exact sub_self _)⟩
    | succ j =>
      obtain ⟨i,e⟩ := ih (tailBox237 z) ⟨j,k⟩
      exact ⟨i.succ,(selectedV7232Tail (ball237 (n+1) (tailBox237 z)) (z 0) i).trans
        (by rw [e,mul_zero])⟩

def loopN237 (s : reduced236 o n) : GenLoop (Fin (n+1)) X o :=
  ⟨s.val.comp (ball237 (n+1)),by
    intro z h
    obtain ⟨i,k⟩ := selectedV7237RimImage z h
    obtain ⟨y,e,_⟩ := selectedV7228Cover _ i k
    change s.val (ball237 (n+1) z) = o
    rw [← e]
    exact DFunLike.congr_fun (s.property i) y⟩

theorem selectedV7237Bijection (o : X) (n : ℕ) :
    Function.Bijective (loopN237 (o := o) (n := n)) := by
  constructor
  · intro s t e
    apply Subtype.ext
    apply ContinuousMap.ext
    intro x
    obtain ⟨z,rfl⟩ := selectedV7237Onto (n+1) x
    exact congrArg (fun p : GenLoop (Fin (n+1)) X o => p z) e
  intro p
  obtain ⟨s,e⟩ := selectedV7237Represent p
  exact ⟨s,GenLoop.ext _ _ e⟩

theorem selectedV7237Relative (s t : reduced236 o n) :
    GenLoop.Homotopic (loopN237 s) (loopN237 t) ↔
    ∃ H : C(Cylinder231 (n+1),X), (∀ y, H (0,y) = s.val y) ∧
      (∀ y, H (1,y) = t.val y) ∧ ∀ i u y, H (u,face228 i y) = o := by
  constructor
  · rintro ⟨F⟩
    obtain ⟨H,e,k⟩ := selectedV7237Family (o := o) F.toContinuousMap (fun u z hz =>
      (F.eq_fst u hz).trans ((loopN237 s).property z hz))
    refine ⟨H,?_,?_,k⟩
    · intro y
      obtain ⟨z,rfl⟩ := selectedV7237Onto (n+1) y
      exact (e 0 z).trans (F.apply_zero z)
    intro y
    obtain ⟨z,rfl⟩ := selectedV7237Onto (n+1) y
    exact (e 1 z).trans (F.apply_one z)
  rintro ⟨H,a,b,c⟩
  refine ⟨{ toFun := fun z => H (z.1,ball237 (n+1) z.2)
            continuous_toFun := H.continuous.comp (continuous_fst.prodMk
              ((ball237 (n+1)).continuous.comp continuous_snd))
            map_zero_left := fun z => a _
            map_one_left := fun z => b _
            prop' := ?_ }⟩
  intro u z hz
  obtain ⟨i,k⟩ := selectedV7237RimImage z hz
  obtain ⟨y,e,_⟩ := selectedV7228Cover _ i k
  change H (u,ball237 (n+1) z) = loopN237 s z
  rw [← e,c]
  exact ((loopN237 s).property z hz).symm

theorem selectedV7237CoverRelative (hn : 3 ≤ n+1)
    (s t : reduced236 (X := target231) base230 n) :
    ∃ H : C(Cylinder231 (n+1),target231), (∀ y, H (0,y) = s.val y) ∧
      (∀ y, H (1,y) = t.val y) ∧ ∀ i u y, H (u,face228 i y) = base230 := by
  apply (selectedV7237Relative s t).mp
  exact Quotient.exact (s := GenLoop.Homotopic.setoid (Fin (n+1)) base230)
    ((selectedV7237Up selectedV7230Point hn).elim ⟦loopN237 s⟧ ⟦loopN237 t⟧)

end Conical

#print axioms selectedV7237Reflect
#print axioms selectedV7237Base
#print axioms selectedV7237Up
#print axioms selectedV7237Zero
#print axioms selectedV7237Kernel
#print axioms selectedV7237Fill
#print axioms selectedV7237Classify
#print axioms selectedV7237Mixed
#print axioms selectedV7237Deck
#print axioms selectedV7237Action
#print axioms selectedV7237Facet
#print axioms selectedV7237Stable
#print axioms selectedV7237Star
#print axioms selectedV7237Move
#print axioms selectedV7237Panel
#print axioms selectedV7237Expand
#print axioms selectedV7237Shrink
#print axioms selectedV7237Iter
#print axioms selectedV7237Plane
#print axioms selectedV7237Global
#print axioms selectedV7237Face
#print axioms selectedV7237Id
#print axioms selectedV7237Probe
#print axioms selectedV7237Diameter
#print axioms selectedV7237PlaneMap
#print axioms selectedV7237Small
#print axioms selectedV7237Prism
#print axioms selectedV7237Const
#print axioms selectedV7237Trim
#print axioms selectedV7237Start
#print axioms selectedV7237TrimEdge
#print axioms selectedV7237Buffer
#print axioms selectedV7237Shift
#print axioms selectedV7237Walls
#print axioms selectedV7237Deform
#print axioms selectedV7237Square
#print axioms selectedV7237Separate
#print axioms selectedV7237Local
#print axioms selectedV7237Atom
#print axioms selectedV7237Whitehead
#print axioms selectedV7237Compare
#print axioms selectedV7237Stair
#print axioms selectedV7237Cut
#print axioms selectedV7237Section
#print axioms selectedV7237Border
#print axioms selectedV7237Cycle
#print axioms selectedV7237Sweep
#print axioms selectedV7237Rim
#print axioms selectedV7237Mk
#print axioms selectedV7237Head
#print axioms selectedV7237Tail
#print axioms selectedV7237Restore
#print axioms selectedV7237Begin
#print axioms selectedV7237End
#print axioms selectedV7237Fixed
#print axioms selectedV7237Low
#print axioms selectedV7237High
#print axioms selectedV7237Zoom
#print axioms selectedV7237Deep
#print axioms selectedV7237Outer
#print axioms selectedV7237Blend
#print axioms selectedV7237Magnify
#print axioms selectedV7237Level
#print axioms selectedV7237Height
#print axioms selectedV7237Scale
#print axioms selectedV7237MkEq
#print axioms selectedV7237Pinch
#print axioms selectedV7237Collapse
#print axioms selectedV7237Ordered
#print axioms selectedV7237Outside
#print axioms selectedV7237Delete
#print axioms selectedV7237Rank
#print axioms selectedV7237Top
#print axioms selectedV7237Side
#print axioms selectedV7237Fundamental
#print axioms selectedV7237FundamentalKernel
#print axioms selectedV7237Origin
#print axioms selectedV7237Rebase
#print axioms selectedV7237Product
#print axioms selectedV7237C60
#print axioms selectedV7237BaseZero
#print axioms selectedV7237Down
#print axioms selectedV7237Cone
#print axioms selectedV7237Point
#print axioms selectedV7237Onto
#print axioms selectedV7237Fibres
#print axioms selectedV7237Boundary
#print axioms selectedV7237Family
#print axioms selectedV7237Represent
#print axioms selectedV7237RimImage
#print axioms selectedV7237Bijection
#print axioms selectedV7237Relative
#print axioms selectedV7237CoverRelative
end
end KUOS.Architecture.QiC60KanV7237
