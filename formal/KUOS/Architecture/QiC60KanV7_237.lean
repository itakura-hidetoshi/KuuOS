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
  rw [selectedV7237Kernel,selectedV7237Zero]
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
  ⟨fun i => (a.val i+b.val i)/2,fun i => half_nonneg (add_nonneg (a.property.1 i) (b.property.1 i)),by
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
end
end KUOS.Architecture.QiC60KanV7237
