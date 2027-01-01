import KUOS.Architecture.QiC60KanV7_240

/-! Integral fourth homology by descent on edge labels.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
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
set_option maxHeartbeats 5600000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply

section Algebra
variable {G : Type} [AddCommGroup G]
abbrev Six241 (G : Type) := ℤ → ℤ → ℤ → ℤ → ℤ → ℤ → G
def law241 (F : Six241 G) :=
  ∀ a b c d e f g h i j, F (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c) =
    F e f g h i j - F b c d h i j + F a c d f g j - F a b d e g i + F a b c e f h

def diff241 (b : ℤ → ℤ → ℤ → G) : Six241 G := fun a b' c d e f =>
  b (d-b'+a) (e-c+a) (f-c+b') - b d e f + b b' c f - b a c e + b a b' d

theorem selectedV7241Law (b : ℤ → ℤ → ℤ → G) : law241 (diff241 b) := by
  intro a x c d e f g h i j
  unfold diff241
  rw [show h-c+x-(f-c+a)+(e-x+a) = h-f+e by ring,
    show i-d+x-(g-d+a)+(e-x+a) = i-g+e by ring,
    show j-d+c-(g-d+a)+(f-c+a) = j-g+f by ring]
  abel

theorem selectedV7241Rec (P : ℤ → Prop) (a : P 0) (b : ∀ x, P (x+1) ↔ P x) (x : ℤ) : P x := by
  cases x with
  | ofNat m =>
    induction m with
    | zero => exact a
    | succ m ih => exact (b (Int.ofNat m)).mpr ih
  | negSucc m =>
    induction m with
    | zero => exact (b (-1)).mp (by norm_num; exact a)
    | succ m ih => exact (b (Int.negSucc (m+1))).mp ih

def groupLaw241 (c : ℤ → ℤ → ℤ → G) :=
  ∀ x y z t, c y z t = c (x+y) z t - c x (y+z) t + c x y (z+t) - c x y z

def primitive241 (c : ℤ → ℤ → ℤ → G) (x y : ℤ) :=
  potential238 (fun a _ => c x a 1) y - c x 0 0

theorem selectedV7241Bar (c : ℤ → ℤ → ℤ → G) (h : groupLaw241 c) (x y z : ℤ) :
    c x y z = primitive241 c y z - primitive241 c (x+y) z +
      primitive241 c x (y+z) - primitive241 c x y := by
  have step (u v : ℤ) : primitive241 c u (v+1) = primitive241 c u v + c u v 1 := by
    unfold primitive241
    rw [selectedV7238Step]
    abel
  have zero (u : ℤ) : primitive241 c u 0 = -c u 0 0 := zero_sub _
  revert z
  apply selectedV7241Rec
  · simp only [zero,add_zero]
    have e := h x y 0 0
    simp only [add_zero] at e
    rw [e]; abel
  intro z
  rw [step,step,← add_assoc,step]
  have e : c x y (z+1) = c y z 1 - c (x+y) z 1 + c x (y+z) 1 + c x y z := by
    rw [h x y z 1]; abel
  rw [e]
  constructor
  · intro k
    calc
      _ = (c y z 1 - c (x+y) z 1 + c x (y+z) 1 + c x y z) -
        (c y z 1 - c (x+y) z 1 + c x (y+z) 1) := by abel
      _ = _ := by rw [k]; abel
  intro k
  rw [k]; abel

def top241 (F : Six241 G) (x y z : ℤ) :=
  F 0 0 x 0 (x+y) (x+y+z) - F 0 0 0 0 0 0

theorem selectedV7241Top (F : Six241 G) (h : law241 F) : groupLaw241 (top241 F) := by
  intro x y z t
  have e := h 0 0 0 x 0 0 (x+y) 0 (x+y+z) (x+y+z+t)
  simp only [sub_zero,add_zero,add_sub_cancel_left,
    show x+y+z-x = y+z by ring,show x+y+z+t-x = y+z+t by ring] at e
  unfold top241
  rw [← add_assoc x y z,← add_assoc (x+y) z t,e]
  abel

abbrev Five241 (G : Type) := ℤ → ℤ → ℤ → ℤ → ℤ → G
def edgeLaw241 (b : Five241 G) :=
  ∀ x y z t p r u, b y z t r u = b x z t (p+r) u - b x y t p (r+u) + b x y z p r

def edge241 (F : Six241 G) : Five241 G := fun x y z p r =>
  F 0 p (x-y+p) (p+r) (x-z+(p+r)) x -
    primitive241 (top241 F) p r + primitive241 (top241 F) (x-y+p) (y-z+r)

theorem selectedV7241Edge (F : Six241 G) (h : law241 F) : edgeLaw241 (edge241 F) := by
  intro x y z t p r u
  let q := x-y+p
  let s := y-z+r
  let v := z-t+u
  have e := h 0 0 p q 0 (p+r) (q+s) (p+r+u) (q+s+v) x
  simp only [sub_zero,add_zero,add_sub_cancel_left,
    show p+r+u-p = r+u by ring,show q+s+v-q = s+v by ring,
    show x-q+p = y by unfold q; ring] at e
  have a := selectedV7241Bar _ (selectedV7241Top F h) p r u
  have b := selectedV7241Bar _ (selectedV7241Top F h) q s v
  unfold top241 at a b
  unfold edge241
  rw [show y-t+(r+u) = s+v by unfold s v; ring,
    show x-z+(p+r) = q+s by unfold q s; ring,
    show x-t+(p+r+u) = q+s+v by unfold q s v; ring,
    ← add_assoc p r u,show x-t+(p+r+u) = q+s+v by unfold q s v; ring]
  have f : F 0 0 p 0 (p+r) (p+r+u) =
      primitive241 (top241 F) r u - primitive241 (top241 F) (p+r) u +
      primitive241 (top241 F) p (r+u) - primitive241 (top241 F) p r + F 0 0 0 0 0 0 :=
    sub_eq_iff_eq_add.mp a
  have g := sub_eq_iff_eq_add.mp b
  change F 0 r s (r+u) (s+v) y - _ + _ = _
  rw [e,f,g]
  abel

def edgePrim241 (b : Five241 G) (x y p : ℤ) :=
  b 0 x y 0 p - b 0 0 y p 0 - potential238 (fun i j => b 0 0 0 i j - b 0 0 0 0 0) p +
    b 0 0 0 0 0

theorem selectedV7241Split (b : Five241 G) (h : edgeLaw241 b) (x y z p r : ℤ) :
    b x y z p r = edgePrim241 b x y p + edgePrim241 b y z r - edgePrim241 b x z (p+r) := by
  let k := fun i j => b 0 0 0 i j - b 0 0 0 0 0
  have zero (i : ℤ) : k i 0 = 0 := by
    have e := h 0 0 0 0 i 0 0
    simp only [add_zero,sub_self,zero_add] at e
    exact sub_eq_zero.mpr e.symm
  have coc (i j l : ℤ) : k (i+j) l = k j l - k i j + k i (j+l) := by
    unfold k
    rw [h 0 0 0 0 i j l]; abel
  have a := h 0 x y z 0 p r
  have e := h 0 0 y z p 0 r
  have f := h 0 0 0 z p r 0
  simp only [zero_add,add_zero] at a e f
  have m := selectedV7238Split k zero coc p r
  have w := sub_eq_iff_eq_add.mp (show b 0 0 0 p r - b 0 0 0 0 0 = _ from m)
  unfold edgePrim241
  change _ = b 0 x y 0 p - b 0 0 y p 0 - potential238 k p + b 0 0 0 0 0 +
    (b 0 y z 0 r - b 0 0 z r 0 - potential238 k r + b 0 0 0 0 0) -
    (b 0 x z 0 (p+r) - b 0 0 z (p+r) 0 - potential238 k (p+r) + b 0 0 0 0 0)
  rw [a,e,f,w]
  abel

def adjust241 (F : Six241 G) (p q x : ℤ) := edgePrim241 (edge241 F) x (x-q+p) p
def clean241 (F : Six241 G) : Six241 G :=
  fun p q r x y z => F p q r x y z -
    (adjust241 F q r z - adjust241 F p r y + adjust241 F p q x)

def action241 (T : Six241 G) := ∀ p q r u v w x y z,
  T u v w (x-q+p) (y-r+p) (z-r+q) =
    T (p+u) (q+v) (r+w) x y z - T p q r x y z

theorem selectedV7241Local (F : Six241 G) (h : law241 F) (p q u v x : ℤ) :
    F 0 p q (p+u) (q+v) x =
      adjust241 F p q x + adjust241 F u v (x-q+p) - adjust241 F (p+u) (q+v) x +
      primitive241 (top241 F) p u - primitive241 (top241 F) q v := by
  have e := selectedV7241Split _ (selectedV7241Edge F h) x (x-q+p) (x-(q+v)+(p+u)) p u
  unfold edge241 at e
  rw [show x-(x-q+p)+p = q by ring,show x-(x-(q+v)+(p+u))+(p+u) = q+v by ring,
      show x-q+p-(x-(q+v)+(p+u))+u = v by ring] at e
  unfold adjust241
  rw [show x-q+p-v+u = x-(q+v)+(p+u) by ring]
  rw [show F 0 p q (p+u) (q+v) x = (F 0 p q (p+u) (q+v) x -
    primitive241 (top241 F) p u + primitive241 (top241 F) q v) +
    primitive241 (top241 F) p u - primitive241 (top241 F) q v by abel,e]
  abel

theorem selectedV7241Action (F : Six241 G) (h : law241 F) : action241 (clean241 F) := by
  intro p q r u v w x y z
  have e := h 0 p q r (p+u) (q+v) (r+w) x y z
  simp only [add_sub_cancel_left,add_zero] at e
  unfold clean241
  rw [e,selectedV7241Local F h,selectedV7241Local F h,selectedV7241Local F h]
  abel

def normal241 (T : Six241 G) (x y z : ℤ) := T 0 (-x) (-y) 0 0 (z-y+x)
def period241 (T : Six241 G) (a t : ℤ) := T a a a 0 0 t

theorem selectedV7241Normal (T : Six241 G) (h : action241 T) (p q r x y z : ℤ) :
    T p q r x y z = normal241 T (x-q+p) (y-r+p) (z-r+q) -
      normal241 T x y z + period241 T p (z-y+x) := by
  have a := h 0 (-x) (-y) p q r 0 0 (z-y+x)
  have b := h p p p 0 (-(x-q+p)) (-(y-r+p)) 0 0 (z-y+x)
  rw [zero_sub,neg_neg,add_zero,zero_sub,neg_neg,add_zero,
      show z-y+x - -y + -x = z by ring,zero_add] at a
  rw [sub_add_cancel,show p + -(x-q+p) = -x+q by ring,show p + -(y-r+p) = -y+r by ring,add_zero] at b
  unfold normal241 period241
  rw [show z-r+q-(y-r+p)+(x-q+p) = z-y+x by ring,a,b]
  abel


def partial241 (L : ℤ → ℤ → ℤ → G) : Six241 G :=
  fun a b c d e f => L b c f - L a c e + L a b d

theorem selectedV7241Linear (q : ℤ → G) (h : ∀ a b, q (a+b) = q a + q b) (x : ℤ) :
    q x = x • q 1 := by
  let f : ℤ →+ G := ⟨⟨q,by
    have e := h 0 0
    rw [add_zero] at e
    exact (self_eq_add_right.mp e)⟩,h⟩
  have e := map_zsmul f x (1:ℤ)
  rw [zsmul_eq_mul,Int.cast_id,mul_one] at e
  exact e

theorem selectedV7241Period (T : Six241 G) (h : action241 T) (x y : ℤ) :
    period241 T x y = x • period241 T 1 y := by
  apply selectedV7241Linear (fun a => period241 T a y)
  intro a b
  have e := h a a a b b b 0 0 y
  simp only [sub_add_cancel] at e
  unfold period241
  rw [e]; abel

theorem selectedV7241Minus (F H : Six241 G) (a : law241 F) (b : law241 H) :
    law241 (fun p q r x y z => F p q r x y z - H p q r x y z) := by
  intro p q r s x y z i j k
  rw [a p q r s x y z i j k,b p q r s x y z i j k]
  abel

def shape241 (q : ℤ → G) (L : ℤ → ℤ → ℤ → G) : Six241 G :=
  fun a b c d e f => a • q (f-e+d) + partial241 L a b c d e f

theorem selectedV7241Shape (F : Six241 G) (h : law241 F) :
    ∃ (N L : ℤ → ℤ → ℤ → G) (q : ℤ → G), law241 (shape241 q L) ∧
      ∀ a b c d e f, F a b c d e f = diff241 N a b c d e f + shape241 q L a b c d e f := by
  let T := clean241 F
  let N := normal241 T
  let L := fun a b c => adjust241 F a b c - N a b c
  let q := period241 T 1
  have act := selectedV7241Action F h
  have e (a b c d j f : ℤ) : F a b c d j f = diff241 N a b c d j f + shape241 q L a b c d j f := by
    have k := selectedV7241Normal T act a b c d j f
    rw [selectedV7241Period T act] at k
    change F a b c d j f - partial241 (adjust241 F) a b c d j f =
      N (d-b+a) (j-c+a) (f-c+b) - N d j f + a • q (f-j+d) at k
    rw [sub_eq_iff_eq_add.mp k]
    unfold diff241 shape241 partial241 L
    abel
  refine ⟨N,L,q,?_,e⟩
  have l : shape241 q L = (fun a b c d j f => F a b c d j f - diff241 N a b c d j f) := by
    funext a b c d j f
    rw [e]; abel
  rw [l]
  exact selectedV7241Minus _ _ h (selectedV7241Law N)

theorem selectedV7241Slope (q : ℤ → G) (L : ℤ → ℤ → ℤ → G) (h : law241 (shape241 q L))
    (x : ℤ) : q x = x • (q 1 - q 0) + q 0 := by
  have e (a b : ℤ) : (q (a+b) - q 0) = (q a - q 0) + (q b - q 0) := by
    have k := h 1 1 1 1 0 0 0 a 0 b
    simp only [sub_add_cancel,shape241,partial241,sub_zero,add_zero,zero_smul,one_smul,
      zero_add,add_comm b a] at k
    have r : q (a+b) = q a + q b - q 0 := by
      apply sub_eq_zero.mp
      calc
        _ = (L 0 0 b - L 0 0 0 + L 0 0 a) -
          (L 0 0 b - L 0 0 0 + L 0 0 a - (q (a+b) + (L 1 1 b - L 1 1 0 + L 1 1 a)) +
          (q b + (L 1 1 b - L 1 1 0 + L 1 1 0)) - (q 0 + (L 1 1 0 - L 1 1 0 + L 1 1 0)) +
          (q a + (L 1 1 a - L 1 1 0 + L 1 1 0))) := by abel
        _ = 0 := sub_eq_zero.mpr k
    rw [r]; abel
  exact sub_eq_iff_eq_add.mp (selectedV7241Linear (fun y => q y - q 0) e x)

def square241 (g : G) : Six241 G := fun a _ _ d e f => (a*(f-e+d)) • g

theorem selectedV7241Square (g : G) : law241 (square241 g) := by
  intro a b c d e f h i j k
  unfold square241
  rw [← sub_smul,← add_smul,← sub_smul,← add_smul]
  congr 1
  ring

theorem selectedV7241Partial (L : ℤ → ℤ → ℤ → G) (h : law241 (partial241 L)) :
    ∃ P, ∀ a b c d e f, partial241 L a b c d e f = diff241 P a b c d e f := by
  refine ⟨fun a b c => L 0 0 c - L 0 0 b + L 0 0 a,?_⟩
  intro a b c d e f
  have k := h 0 (-a) (-b) (-c) 0 0 0 (d-b+a) (e-c+a) (f-c+b)
  rw [zero_sub,neg_neg,add_zero,zero_sub,neg_neg,add_zero,zero_sub,neg_neg,add_zero,
    show d-b+a - -b + -a = d by ring,show e-c+a - -c + -a = e by ring,
    show f-c+b - -c + -b = f by ring] at k
  rw [k]
  unfold partial241 diff241
  abel

theorem selectedV7241Potential (F : Six241 G) (h : law241 F) :
    ∃ (g : G) (P : ℤ → ℤ → ℤ → G), ∀ a b c d e f,
      F a b c d e f = diff241 P a b c d e f + square241 g a b c d e f := by
  obtain ⟨N,L,q,l,e⟩ := selectedV7241Shape F h
  let V₀ := fun (a _ _ : ℤ) => a • q 0
  let g := q 1 - q 0
  have r (a b c d i f : ℤ) : shape241 q L a b c d i f =
      partial241 L a b c d i f + square241 g a b c d i f + diff241 V₀ a b c d i f := by
    unfold shape241 square241 diff241 V₀ g
    rw [selectedV7241Slope q L l,smul_add,mul_smul,add_smul,sub_smul]
    abel
  have m : law241 (partial241 L) := by
    have k : partial241 L = (fun a b c d i f => shape241 q L a b c d i f -
        diff241 V₀ a b c d i f - square241 g a b c d i f) := by
      funext a b c d i f
      rw [r]; abel
    rw [k]
    exact selectedV7241Minus _ _ (selectedV7241Minus _ _ l (selectedV7241Law V₀)) (selectedV7241Square g)
  obtain ⟨P,a⟩ := selectedV7241Partial L m
  refine ⟨g,fun x y z => N x y z + P x y z + V₀ x y z,?_⟩
  intro x y z d i f
  rw [e,r,a]
  unfold diff241
  abel
end Algebra
#print axioms selectedV7241Law
#print axioms selectedV7241Rec
#print axioms selectedV7241Bar
#print axioms selectedV7241Top
#print axioms selectedV7241Edge
#print axioms selectedV7241Split
#print axioms selectedV7241Local
#print axioms selectedV7241Action
#print axioms selectedV7241Normal
#print axioms selectedV7241Linear
#print axioms selectedV7241Period
#print axioms selectedV7241Minus
#print axioms selectedV7241Shape
#print axioms selectedV7241Slope
#print axioms selectedV7241Square
#print axioms selectedV7241Partial
#print axioms selectedV7241Potential
end
end KUOS.Architecture.QiC60KanV7241
