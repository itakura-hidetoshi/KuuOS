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
    fun_prop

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
  fin_cases i <;> simp [staircase237] <;> apply selectedV7232Clip.comp <;> fun_prop

def cut237 (i : Fin 4) (v : S 2) : Box235 :=
  ![T (1:I) (side237 v 1) (side237 v 2),T (side237 v 1) (side237 v 1) (side237 v 2),
    T (side237 v 1) (side237 v 2) (side237 v 2),T (side237 v 1) (side237 v 2) (0:I)] i

theorem selectedV7237Cut (i : Fin 4) (v : S 2) :
    staircase237 (face228 i v) = cut237 i v := by
  have e := v.property.2
  simp only [Fin.sum_univ_succ] at e
  have h (j : Fin 3) := selectedV7228Read i v j
  have k := selectedV7228Zero i v
  have a := h 0
  have b := h 1
  have c := h 2
  fin_cases i
  · change (face228 0 v).val 1 = v.val 0 at a
    change (face228 0 v).val 2 = v.val 1 at b
    change (face228 0 v).val 3 = v.val 2 at c
    simp only [staircase237,a,b,c,show v.val 0 + v.val 1 + v.val 2 = 1 from by linarith,selectedV7232Ends.2]
    rfl
  · change (face228 1 v).val 1 = 0 at k
    change (face228 1 v).val 2 = v.val 1 at b
    change (face228 1 v).val 3 = v.val 2 at c
    simp only [staircase237,b,c,k,zero_add,add_zero,selectedV7232Ends.1]
    rfl
  · change (face228 2 v).val 2 = 0 at k
    change (face228 2 v).val 1 = v.val 1 at b
    change (face228 2 v).val 3 = v.val 2 at c
    simp only [staircase237,b,c,k,zero_add,add_zero,selectedV7232Ends.1]
    rfl
  · change (face228 3 v).val 3 = 0 at k
    change (face228 3 v).val 1 = v.val 1 at b
    change (face228 3 v).val 2 = v.val 2 at c
    simp only [staircase237,b,c,k,zero_add,add_zero,selectedV7232Ends.1]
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
      fin_cases m <;> simp [side237] <;> apply selectedV7232Clip.comp <;> fun_prop
    apply continuous_pi
    intro m
    fin_cases m
    · exact a i
    · exact a j
    exact a k⟩

end Fundamental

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
end
end KUOS.Architecture.QiC60KanV7237
