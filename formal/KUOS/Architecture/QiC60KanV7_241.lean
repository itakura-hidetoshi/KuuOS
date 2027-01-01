import Mathlib.RingTheory.PrincipalIdealDomain
import Mathlib.SetTheory.Cardinal.Order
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
  unfold top241 q s v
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
  unfold edge241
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
  rw [sub_add_cancel] at b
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
    exact add_left_cancel (e.symm.trans (add_zero _).symm)⟩,h⟩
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
  dsimp only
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
          (q b + (L 1 1 b)) - (q 0 + (L 1 1 0)) +
          (q a + (L 1 1 a))) := by abel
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
  dsimp only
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
    rw [selectedV7241Slope q L l,smul_add,mul_smul]
    simp only [add_smul,sub_smul]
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
  dsimp only
  abel
end Algebra

local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ

def fold241 : C(D 4,D 3) := ⟨M₀ (drop239 (0 : Fin 4)), _root_.stdSimplex.continuous_map _⟩

theorem selectedV7241Fold (x : D 3) :
    fold241 (Face 0 x) = x ∧ fold241 (Face 1 x) = x := by
  constructor
  · change M₀ (drop239 (0 : Fin 4)) (M₀ (δ₀ (0 : Fin 5)).toOrderHom x) = _
    rw [_root_.stdSimplex.map_comp_apply,show (⇑(drop239 (0 : Fin 4))) ∘ (δ₀ (0 : Fin 5)).toOrderHom = id by
      funext j; fin_cases j <;> rfl,_root_.stdSimplex.map_id_apply]
  · change M₀ (drop239 (0 : Fin 4)) (M₀ (δ₀ (1 : Fin 5)).toOrderHom x) = _
    rw [_root_.stdSimplex.map_comp_apply,show (⇑(drop239 (0 : Fin 4))) ∘ (δ₀ (1 : Fin 5)).toOrderHom = id by
      funext j; fin_cases j <;> rfl,_root_.stdSimplex.map_id_apply]

def slide241 (u : I) (x : D 3) : D 4 :=
  ⟨(1-u.val) • (face228 0 x).val + u.val • (face228 1 x).val,
    convex_stdSimplex ℝ _ (face228 0 x).property (face228 1 x).property
      (sub_nonneg.mpr u.property.2) u.property.1 (sub_add_cancel _ _)⟩

theorem selectedV7241Slide (u : I) (x : D 3) : fold241 (slide241 u x) = x := by
  apply Subtype.ext
  let L := FunOnFinite.linearMap ℝ ℝ (drop239 (0 : Fin 4))
  have a : L (face228 0 x).val = x.val := congrArg Subtype.val (selectedV7241Fold x).1
  have b : L (face228 1 x).val = x.val := congrArg Subtype.val (selectedV7241Fold x).2
  change L ((1-u.val) • (face228 0 x).val + u.val • (face228 1 x).val) = _
  rw [map_add,map_smul,map_smul,a,b,← add_smul,sub_add_cancel,one_smul]

theorem selectedV7241Relative (s t : Sim231 U 3) (e : ∀ i, face231 s i = face231 t i)
    (v : t (V 0) = O) :
    ∃ H : C(Cylinder231 3,U), (∀ x, H (0,x) = s x) ∧ (∀ x, H (1,x) = t x) ∧
      ∀ i u y, H (u,face228 i y) = face231 t i y := by
  let p := t.comp fold241
  have a : face231 p 0 = t := ContinuousMap.ext fun x => congrArg t (selectedV7241Fold x).1
  have b : face231 p 1 = t := ContinuousMap.ext fun x => congrArg t (selectedV7241Fold x).2
  let w : Fin 5 → Sim231 U 3 := Fin.cons s (fun i => face231 p i.succ)
  have d (i : Fin 4) : w i.succ = face231 p i.succ := Fin.cons_succ _ _ _
  have c (i : Fin 4) : w i.succ (V 0) = O := by
    rw [d]
    change p (Face i.succ (V 0)) = O
    rw [selectedV7128Vertex]
    have z := DFunLike.congr_fun b (V 0)
    change p (Face 1 (V 0)) = _ at z
    rw [selectedV7128Vertex] at z
    exact z.trans v
  obtain ⟨q,k⟩ := selectedV7240Fill w c (by
    intro i j h
    rw [d]
    have z : face231 (face231 p j.succ) i = face231 (face231 p i.castSucc) j :=
      ContinuousMap.ext fun y => congrArg p (selectedV7228Square i j h y)
    rw [z]
    cases i using Fin.cases with
    | zero => change face231 (face231 p 0) j = face231 s j; rw [a,e]
    | succ i => rw [show i.succ.castSucc = i.castSucc.succ by rfl,d])
  have l (i : Fin 4) : face231 q i.succ = face231 p i.succ := (k _).trans (d i)
  have h : Continuous (fun z : Cylinder231 3 => slide241 z.1 z.2) := by
    apply Continuous.subtype_mk
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).smul
      (continuous_subtype_val.comp ((face228 0).continuous.comp continuous_snd))).add
        ((continuous_subtype_val.comp continuous_fst).smul
          (continuous_subtype_val.comp ((face228 1).continuous.comp continuous_snd)))
  refine ⟨⟨_,q.continuous.comp h⟩,?_,?_,?_⟩
  · intro x
    change q (slide241 0 x) = _
    rw [show slide241 0 x = face228 0 x by apply Subtype.ext; simp [slide241]]
    exact DFunLike.congr_fun (k 0) x
  · intro x
    change q (slide241 1 x) = _
    rw [show slide241 1 x = face228 1 x by apply Subtype.ext; simp [slide241]]
    exact DFunLike.congr_fun ((l 0).trans b) x
  intro i u y
  change q (slide241 u (face228 i y)) = t (face228 i y)
  cases i using Fin.cases with
  | zero =>
    have z : face228 0 (face228 0 y) = face228 1 (face228 0 y) :=
      (selectedV7228Square 0 0 (le_refl _) y).symm
    rw [show slide241 u (face228 0 y) = face228 1 (face228 0 y) by
      apply Subtype.ext
      simp only [slide241,z,← add_smul,sub_add_cancel,one_smul]]
    exact DFunLike.congr_fun ((l 0).trans b) _
  | succ j =>
    have z : (slide241 u (face228 j.succ y)).val j.succ.succ = 0 := by
      have z₀ : face228 0 (face228 j.succ y) = face228 j.succ.succ (face228 0 y) :=
        (selectedV7228Square 0 j.succ (Fin.zero_le _) y).symm
      have z₁ : face228 1 (face228 j.succ y) = face228 j.succ.succ (face228 1 y) :=
        (selectedV7228Square 1 j.succ (Nat.succ_le_succ (Nat.zero_le _)) y).symm
      simp [slide241,z₀,z₁,selectedV7228Zero]
    obtain ⟨r,hr,_⟩ := selectedV7228Cover _ _ z
    refine Eq.trans ?_ (congrArg t (selectedV7241Slide u (face228 j.succ y)))
    change q _ = p _
    rw [← hr]
    exact DFunLike.congr_fun (l j.succ) r

section Cochain
variable {G : Type} [AddCommGroup G] (W : Ch231 U 4 →+ G)
    (hW : ∀ c, W (boundary236 U 4 c) = 0)
include hW

theorem selectedV7241Prism (s t : Sim231 U 4) (H : C(Cylinder231 4,U))
    (a : ∀ x, H (0,x) = s x) (b : ∀ x, H (1,x) = t x) :
    W (B s) = W (B t) - ∑ i : Fin 5, (-1:ℤ)^i.val • W (prism239 (wall239 H i)) := by
  have h := hW (prism239 H)
  rw [selectedV7239Prism H s t a b,map_sub,map_sub,map_sum] at h
  simp only [map_zsmul] at h
  rw [← sub_eq_zero]
  exact Eq.trans (by abel) (congrArg Neg.neg h |>.trans neg_zero)

theorem selectedV7241Same (s t : Sim231 U 4) (e : ∀ i, face231 s i = face231 t i)
    (v : t (V 0) = O) : W (B s) = W (B t) := by
  let F : C(Cylinder231 4,U) := ⟨fun z => t (ray232 z.2 (σ z.1)),t.continuous.comp
    (selectedV7232Ray.comp (continuous_snd.prodMk (unitInterval.continuous_symm.comp continuous_fst)))⟩
  have a (x : D 4) : F (0,x) = t x := by
    change t (ray232 x (σ 0)) = _
    apply congrArg t
    apply Subtype.ext
    simp [ray232]
  have b (x : D 4) : F (1,x) = O := by
    change t (ray232 x (σ 1)) = _
    rw [← v]
    apply congrArg t
    apply Subtype.ext
    simp [ray232]
  obtain ⟨H,l,r⟩ := selectedV7231Extend s (wall239 F) (by
    intro i p
    exact (a (face228 i p)).trans (DFunLike.congr_fun (e i).symm p)) (by
    intro i j h u p
    exact congrArg (fun x => F (u,x)) (selectedV7228Square i j h p))
  let q : reduced236 (X := U) O 3 := ⟨end234 H,fun i => ContinuousMap.ext fun p =>
    (r i 1 p).trans (b _)⟩
  obtain ⟨K,d,g,c⟩ := selectedV7237CoverRelative (by decide : 3 ≤ 3+1) q (point238 (X := U) O 3)
  let L := ContinuousMap.const (Cylinder231 4) O
  have z : W (B q.val) = W (B (ContinuousMap.const _ O)) := by
    have w (i : Fin 5) : wall239 K i = wall239 L i := ContinuousMap.ext fun u => c i u.1 u.2
    have h := selectedV7241Prism W hW (ContinuousMap.const _ O) (ContinuousMap.const _ O) L
      (fun _ => rfl) (fun _ => rfl)
    rw [selectedV7241Prism W hW q.val (ContinuousMap.const _ O) K d g]
    simp only [w]
    exact h.symm
  have w (i : Fin 5) : wall239 H i = wall239 F i := ContinuousMap.ext fun u => r i u.1 u.2
  rw [selectedV7241Prism W hW s q.val H l (fun _ => rfl),
    selectedV7241Prism W hW t (ContinuousMap.const _ O) F a b,z]
  simp only [w]

omit hW in
theorem selectedV7241Vertex (a b c d e f : ℤ) : four240 a b c d e f (V 0) = O := by
  have h := DFunLike.congr_fun ((selectedV7240Realize a b c d e f).choose_spec 1) (V 0)
  change four240 a b c d e f (Face 1 (V 0)) = _ at h
  rw [selectedV7128Vertex] at h
  exact h.trans (selectedV7238Vertex d e f)

def value241 : Six241 G := fun a b c d e f => W (B (four240 a b c d e f))

theorem selectedV7241Geometric : law241 (value241 W) := by
  intro a b c d e f g h i j
  let w : Fin 6 → Sim231 U 4 := ![four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c),
    four240 e f g h i j,
    four240 b c d h i j,
    four240 a c d f g j,
    four240 a b d e g i,
    four240 a b c e f h]
  have seam (k l : Fin 5) (hkl : k ≤ l) :
      face231 (w l.succ) k = face231 (w k.castSucc) l := by
    have u0 (a b c d e f : ℤ) : face231 (four240 a b c d e f) 0 = tetra238 (d-b+a) (e-c+a) (f-c+b) :=
      (selectedV7240Realize a b c d e f).choose_spec 0
    have u1 (a b c d e f : ℤ) : face231 (four240 a b c d e f) 1 = tetra238 d e f :=
      (selectedV7240Realize a b c d e f).choose_spec 1
    have u2 (a b c d e f : ℤ) : face231 (four240 a b c d e f) 2 = tetra238 b c f :=
      (selectedV7240Realize a b c d e f).choose_spec 2
    have u3 (a b c d e f : ℤ) : face231 (four240 a b c d e f) 3 = tetra238 a c e :=
      (selectedV7240Realize a b c d e f).choose_spec 3
    have u4 (a b c d e f : ℤ) : face231 (four240 a b c d e f) 4 = tetra238 a b d :=
      (selectedV7240Realize a b c d e f).choose_spec 4
    fin_cases k <;> fin_cases l
    · change face231 (four240 e f g h i j) 0 = face231 (four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c)) 0
      rw [u0,u0]
      congr 1 <;> ring
    · change face231 (four240 b c d h i j) 0 = face231 (four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c)) 1
      rw [u0,u1]
    · change face231 (four240 a c d f g j) 0 = face231 (four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c)) 2
      rw [u0,u2]
    · change face231 (four240 a b d e g i) 0 = face231 (four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c)) 3
      rw [u0,u3]
    · change face231 (four240 a b c e f h) 0 = face231 (four240 (e-b+a) (f-c+a) (g-d+a) (h-c+b) (i-d+b) (j-d+c)) 4
      rw [u0,u4]
    · exact False.elim ((by decide : ¬ (1 : Fin 5) ≤ 0) hkl)
    · change face231 (four240 b c d h i j) 1 = face231 (four240 e f g h i j) 1
      rw [u1,u1]
    · change face231 (four240 a c d f g j) 1 = face231 (four240 e f g h i j) 2
      rw [u1,u2]
    · change face231 (four240 a b d e g i) 1 = face231 (four240 e f g h i j) 3
      rw [u1,u3]
    · change face231 (four240 a b c e f h) 1 = face231 (four240 e f g h i j) 4
      rw [u1,u4]
    · exact False.elim ((by decide : ¬ (2 : Fin 5) ≤ 0) hkl)
    · exact False.elim ((by decide : ¬ (2 : Fin 5) ≤ 1) hkl)
    · change face231 (four240 a c d f g j) 2 = face231 (four240 b c d h i j) 2
      rw [u2,u2]
    · change face231 (four240 a b d e g i) 2 = face231 (four240 b c d h i j) 3
      rw [u2,u3]
    · change face231 (four240 a b c e f h) 2 = face231 (four240 b c d h i j) 4
      rw [u2,u4]
    · exact False.elim ((by decide : ¬ (3 : Fin 5) ≤ 0) hkl)
    · exact False.elim ((by decide : ¬ (3 : Fin 5) ≤ 1) hkl)
    · exact False.elim ((by decide : ¬ (3 : Fin 5) ≤ 2) hkl)
    · change face231 (four240 a b d e g i) 3 = face231 (four240 a c d f g j) 3
      rw [u3,u3]
    · change face231 (four240 a b c e f h) 3 = face231 (four240 a c d f g j) 4
      rw [u3,u4]
    · exact False.elim ((by decide : ¬ (4 : Fin 5) ≤ 0) hkl)
    · exact False.elim ((by decide : ¬ (4 : Fin 5) ≤ 1) hkl)
    · exact False.elim ((by decide : ¬ (4 : Fin 5) ≤ 2) hkl)
    · exact False.elim ((by decide : ¬ (4 : Fin 5) ≤ 3) hkl)
    · change face231 (four240 a b c e f h) 4 = face231 (four240 a b d e g i) 4
      rw [u4,u4]
  obtain ⟨q,r⟩ := selectedV7238Horn (X := U) (o := O) (n := 2) (fun i => w i.succ) (by
    intro k
    fin_cases k <;> exact selectedV7241Vertex _ _ _ _ _ _)
    (fun i j h => seam i.succ j.succ (Nat.succ_le_succ h))
  have k : W (B (face231 q 0)) = W (B (w 0)) := by
    apply selectedV7241Same W hW _ _ _ (selectedV7241Vertex _ _ _ _ _ _)
    intro j
    have l : face231 (face231 q j.succ) 0 = face231 (face231 q 0) j :=
      ContinuousMap.ext (fun y => congrArg q (selectedV7228Square 0 j (Fin.zero_le j) y))
    rw [← l,r]
    exact seam 0 j (Fin.zero_le j)
  have y := hW (B q)
  rw [boundary236,selectedV7231Basis,map_sum] at y
  simp only [map_zsmul] at y
  rw [Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one] at y
  norm_num at y
  let A := fun i => W (B (w i))
  change W (B (face231 q 0)) + (-W (B (face231 q (Fin.succ 0))) +
    (W (B (face231 q (Fin.succ 1))) + (-W (B (face231 q (Fin.succ 2))) +
      (W (B (face231 q (Fin.succ 3))) + -W (B (face231 q (Fin.succ 4))))))) = 0 at y
  rw [k,r,r,r,r,r] at y
  change A 0 + (-A 1 + (A 2 + (-A 3 + (A 4 + -A 5)))) = 0 at y
  change A 0 = A 1 - A 2 + A 3 - A 4 + A 5
  apply sub_eq_zero.mp
  exact Eq.trans (by abel) y
end Cochain

set_option maxHeartbeats 2500000

def label241 (t : Sim231 U 3) (i : Fin 4) := tag238 (face231 t i)
def canonical241 (t : Sim231 U 3) := tetra238 (label241 t 3) (label241 t 2) (label241 t 1)

theorem selectedV7241Stages (t : Sim231 U 3) :
    ∃ H K L : C(Cylinder231 3,U),
      (∀ y, H (0,y) = t y) ∧
      (∀ i u y, H (u,face228 i y) = F231 (X := U) O (face231 t i) (u,y)) ∧
      (∀ y, K (0,y) = end234 H y) ∧
      (∀ i u y, K (u,face228 i y) = stage238 (face231 t i) (u,y)) ∧
      (∀ y, L (0,y) = end234 K y) ∧
      (∀ i u y, L (u,face228 i y) = (tile238 (label241 t i)).val y) ∧
      end234 L = canonical241 t := by
  obtain ⟨H,l,r⟩ := selectedV7234First (X := U) O t
  have e (i : Fin 4) : face231 (end234 H) i = normal231 (X := U) O (face231 t i) :=
    ContinuousMap.ext fun y => r i 1 y
  obtain ⟨K,g,k⟩ := selectedV7231Extend (end234 H) (fun i => stage238 (face231 t i))
    (fun i y => ((selectedV7238Stage _).1 y).trans (DFunLike.congr_fun (e i).symm y))
    (fun i j _ u y => ((selectedV7238Stage _).2.2 i u y).trans
      ((selectedV7238Stage _).2.2 j u y).symm)
  have m (i : Fin 4) : face231 (end234 K) i = (tile238 (label241 t i)).val :=
    ContinuousMap.ext fun y => (k i 1 y).trans ((selectedV7238Stage _).2.1 y)
  have p (i : Fin 4) : face231 (canonical241 t) i = (tile238 (label241 t i)).val := by
    rw [canonical241,tetra238,(selectedV7238Tetra _ _ _).choose_spec]
    have w : label241 t i = labels238 (label241 t 3) (label241 t 2) (label241 t 1) i := by
      fin_cases i
      · exact (selectedV7238Reduce t).1
      all_goals rfl
    rw [w]
  obtain ⟨L,a,b,c⟩ := selectedV7241Relative (end234 K) (canonical241 t)
    (fun i => (m i).trans (p i).symm) (selectedV7238Vertex _ _ _)
  exact ⟨H,K,L,l,r,g,k,a,fun i u y => (c i u y).trans (DFunLike.congr_fun (p i) y),
    ContinuousMap.ext b⟩

section Normalize
variable {G : Type} [AddCommGroup G] (W : Ch231 U 4 →+ G)
    (hW : ∀ c, W (boundary236 U 4 c) = 0)
include hW

theorem selectedV7241Step (s : Sim231 U 4) (F : Fin 5 → C(Cylinder231 3,U))
    (a : ∀ i y, F i (0,y) = face231 s i y)
    (b : ∀ i j : Fin 4, i ≤ j → ∀ u y, F j.succ (u,face228 i y) = F i.castSucc (u,face228 j y)) :
    ∃ t : Sim231 U 4, (∀ i, face231 t i = end234 (F i)) ∧
      W (B s) = W (B t) - ∑ i : Fin 5, (-1:ℤ)^i.val • W (prism239 (F i)) := by
  obtain ⟨H,l,r⟩ := selectedV7231Extend s F a b
  refine ⟨end234 H,fun i => ContinuousMap.ext fun y => r i 1 y,?_⟩
  have e (i : Fin 5) : wall239 H i = F i := ContinuousMap.ext fun z => r i z.1 z.2
  rw [selectedV7241Prism W hW s (end234 H) H l (fun _ => rfl)]
  simp only [e]

theorem selectedV7241Normalize :
    ∃ R : Ch231 U 3 →+ G, ∀ s : Sim231 U 4, ∃ t : Sim231 U 4,
      (∀ i, face231 t i = canonical241 (face231 s i)) ∧
      W (B s) = W (B t) - R (boundary236 U 3 (B s)) := by
  choose H K L a b c d e f g using selectedV7241Stages
  let R := fun t => W (prism239 (H t)) + W (prism239 (K t)) + W (prism239 (L t))
  refine ⟨extend231 (X := U) R,?_⟩
  intro s
  let q := face231 s
  have m (i j : Fin 4) (h : i ≤ j) : face231 (q j.succ) i = face231 (q i.castSucc) j :=
    ContinuousMap.ext fun y => congrArg s (selectedV7228Square i j h y)
  obtain ⟨x,hx,px⟩ := selectedV7241Step W hW s (fun i => H (q i)) (fun i => a _) (by
    intro i j h u y
    rw [b,b,m i j h])
  obtain ⟨y,hy,py⟩ := selectedV7241Step W hW x (fun i => K (q i))
    (fun i p => (c _ p).trans (DFunLike.congr_fun (hx i).symm p)) (by
      intro i j h u p
      rw [d,d,m i j h])
  obtain ⟨z,hz,pz⟩ := selectedV7241Step W hW y (fun i => L (q i))
    (fun i p => (e _ p).trans (DFunLike.congr_fun (hy i).symm p)) (by
      intro i j h u p
      rw [f,f,label241,label241,m i j h])
  refine ⟨z,fun i => (hz i).trans (g _),?_⟩
  rw [px,py,pz,boundary236,selectedV7231Basis,map_sum]
  simp only [map_zsmul,selectedV7231Basis,R,smul_add,Finset.sum_add_distrib,q]
  abel

def read241 (P : ℤ → ℤ → ℤ → G) (t : Sim231 U 3) :=
  P (label241 t 3) (label241 t 2) (label241 t 1)

theorem selectedV7241Coordinates (g : G) (P : ℤ → ℤ → ℤ → G)
    (h : ∀ a b c d e f, value241 W a b c d e f =
      diff241 P a b c d e f + square241 g a b c d e f)
    (s t : Sim231 U 4) (k : ∀ i, face231 t i = canonical241 (face231 s i)) :
    W (B t) = extend231 (X := U) (read241 P) (boundary236 U 3 (B s)) +
      cup240 tag238 s • g := by
  let x := fun i => label241 (face231 s i)
  let a := x 4 3
  let b := x 4 2
  let c := x 3 2
  let d := x 4 1
  let e := x 3 1
  let f := x 2 1
  have r (i : Fin 5) : x i 0 = x i 1 - x i 2 + x i 3 := (selectedV7238Reduce _).1
  have p0 : x 3 3 = a := by
    have z : x 3 3 = x 4 3 := congrArg tag238 (selectedV7240Pair s 3 4 3 3 (by decide))
    exact z
  have p1 : x 2 3 = b := by
    have z : x 2 3 = x 4 2 := congrArg tag238 (selectedV7240Pair s 2 4 3 2 (by decide))
    exact z
  have p2 : x 1 3 = d := by
    have z : x 1 3 = x 4 1 := congrArg tag238 (selectedV7240Pair s 1 4 3 1 (by decide))
    exact z
  have p3 : x 2 2 = c := by
    have z : x 2 2 = x 3 2 := congrArg tag238 (selectedV7240Pair s 2 3 2 2 (by decide))
    exact z
  have p4 : x 1 2 = e := by
    have z : x 1 2 = x 3 1 := congrArg tag238 (selectedV7240Pair s 1 3 2 1 (by decide))
    exact z
  have p5 : x 1 1 = f := by
    have z : x 1 1 = x 2 1 := congrArg tag238 (selectedV7240Pair s 1 2 1 1 (by decide))
    exact z
  have p6 : x 0 3 = d-b+a := by
    have z : x 0 3 = x 4 0 := congrArg tag238 (selectedV7240Pair s 0 4 3 0 (by decide))
    exact z.trans (r _)
  have p7 : x 0 2 = e-c+a := by
    have z : x 0 2 = x 3 0 := congrArg tag238 (selectedV7240Pair s 0 3 2 0 (by decide))
    rw [z,r,p0]
  have p8 : x 0 1 = f-c+b := by
    have z : x 0 1 = x 2 0 := congrArg tag238 (selectedV7240Pair s 0 2 1 0 (by decide))
    rw [z,r,p1,p3]
  have p9 : x 0 0 = f-e+d := by
    have z : x 0 0 = x 1 0 := congrArg tag238 (selectedV7240Pair s 0 1 0 0 (by decide))
    rw [z,r,p5,p4,p2]
  have m : W (B t) = value241 W a b c d e f := by
    apply selectedV7241Same W hW t (four240 a b c d e f) _ (selectedV7241Vertex _ _ _ _ _ _)
    intro i
    rw [k,four240,(selectedV7240Realize a b c d e f).choose_spec]
    fin_cases i
    · change tetra238 (x 0 3) (x 0 2) (x 0 1) = tetra238 (d-b+a) (e-c+a) (f-c+b)
      rw [p6,p7,p8]
    · change tetra238 (x 1 3) (x 1 2) (x 1 1) = tetra238 d e f
      rw [p2,p4,p5]
    · change tetra238 (x 2 3) (x 2 2) (x 2 1) = tetra238 b c f
      rw [p1,p3]
    · change tetra238 (x 3 3) (x 3 2) (x 3 1) = tetra238 a c e
      rw [p0]
    · change tetra238 (x 4 3) (x 4 2) (x 4 1) = tetra238 a b d
      rfl
  have y (i : Fin 5) : extend231 (X := U) (read241 P) (B (face231 s i)) =
      P (x i 3) (x i 2) (x i 1) := selectedV7231Basis _ _
  have z : cup240 tag238 s = a * (f-e+d) := congrArg (a * ·) p9
  rw [m,h,z,selectedV7236Four,dFour235,selectedV7231Basis,map_sub,map_add,map_add,map_add,
    y,y,y,y,y,p0,p1,p2,p3,p4,p5,p6,p7,p8]
  unfold diff241 square241 a b c d e f
  abel

theorem selectedV7241Universal :
    ∃ (g : G) (P : Ch231 U 3 →+ G), ∀ c, W c = P (boundary236 U 3 c) +
      extend231 (X := U) (cup240 tag238) c • g := by
  obtain ⟨R,r⟩ := selectedV7241Normalize W hW
  obtain ⟨g,P,h⟩ := selectedV7241Potential _ (selectedV7241Geometric W hW)
  let Q := extend231 (X := U) (read241 P) - R
  let E := extend231 (X := U) (cup240 tag238)
  let J : ℤ →+ G := ⟨⟨fun k => k • g,zero_zsmul _⟩,fun _ _ => add_zsmul _ _ _⟩
  refine ⟨g,Q,?_⟩
  have m : W = Q.comp (boundary236 U 3) + J.comp E := by
    apply selectedV7231Ext
    intro s
    obtain ⟨t,k,u⟩ := r s
    change W (B s) = (extend231 (X := U) (read241 P) (boundary236 U 3 (B s)) -
      R (boundary236 U 3 (B s))) + extend231 (X := U) (cup240 tag238) (B s) • g
    rw [u,selectedV7241Coordinates W hW g P h s t k,selectedV7231Basis]
    abel
  intro c
  exact DFunLike.congr_fun m c
end Normalize

theorem selectedV7241Integral (z : Cy236 U 3) :
    (QuotientAddGroup.mk z : H236 U 3) =
      extend231 (X := U) (cup240 tag238) z.val • (QuotientAddGroup.mk up240 : H236 U 3) := by
  let W := QuotientAddGroup.mk' (boundary236 U 4).range
  obtain ⟨g,P,h⟩ := selectedV7241Universal W (fun c =>
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨c,rfl⟩)
  have a := h z.val
  have b := h generator240
  rw [show boundary236 U 3 z.val = 0 from z.property,map_zero,zero_add] at a
  rw [selectedV7240Cycle,map_zero,zero_add,selectedV7240Unit,one_zsmul] at b
  let k := extend231 (X := U) (cup240 tag238) z.val
  have m : W (z.val - k • generator240) = 0 := by
    rw [map_sub,map_zsmul,b,a,sub_self]
  change (QuotientAddGroup.mk' (Bd236 U 3)) z =
    k • (QuotientAddGroup.mk' (Bd236 U 3)) up240
  rw [← map_zsmul,← sub_eq_zero,← map_sub]
  exact (QuotientAddGroup.eq_zero_iff _).mpr ((QuotientAddGroup.eq_zero_iff _).mp m :
    z.val - k • generator240 ∈ (boundary236 U 4).range)

theorem selectedV7241Cyclic : ∀ x : (functor236 3).obj U, ∃ k : ℤ, k • classUp240 = x := by
  intro x
  obtain ⟨y,rfl⟩ := (comparison236 3 U).surjective x
  obtain ⟨z,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 U 3) y
  refine ⟨extend231 (X := U) (cup240 tag238) z.val,?_⟩
  unfold classUp240
  rw [← map_zsmul,← selectedV7241Integral]
  rfl


theorem selectedV7241Bijective :
    Function.Bijective (fun k : ℤ => k • classUp240) ∧
    Function.Bijective (fun k : ℤ => k • classDown240) :=
  selectedV7240Cyclic ⟨classUp240,selectedV7241Cyclic⟩

def up241 : (functor236 3).obj U ≃+ ℤ :=
  (AddEquiv.ofBijective (⟨⟨fun k : ℤ => k • classUp240,zero_zsmul _⟩,
    fun _ _ => add_zsmul _ _ _⟩ : ℤ →+ (functor236 3).obj U) selectedV7241Bijective.1).symm

def down241 : (functor236 3).obj X₀ ≃+ ℤ :=
  (AddEquiv.ofBijective (⟨⟨fun k : ℤ => k • classDown240,zero_zsmul _⟩,
    fun _ _ => add_zsmul _ _ _⟩ : ℤ →+ (functor236 3).obj X₀) selectedV7241Bijective.2).symm

theorem selectedV7241Fourth :
    Nonempty ((functor236 3).obj U ≃+ ℤ) ∧ Nonempty ((functor236 3).obj X₀ ≃+ ℤ) :=
  ⟨⟨up241⟩,⟨down241⟩⟩

theorem selectedV7241Projection (x : (functor236 3).obj U) :
    down241 ((functor236 3).map projection240 x) = up241 x ∧
    testUp240 x = halfPeriod240 ((functor236 3).map projection240 x) := by
  obtain ⟨k,rfl⟩ := selectedV7241Cyclic x
  rw [map_zsmul,selectedV7240Image,(selectedV7240Split k).1,(selectedV7240Split k).2]
  exact ⟨(down241.apply_symm_apply k).trans (up241.apply_symm_apply k).symm,rfl⟩

section Splitting
variable {A M : Type} [AddCommGroup M] [LinearOrder A]
def bounded241 (i : A) (x : A →₀ ℤ) := ∀ j, i < j → x j = 0

theorem selectedV7241Pivot (f : M →+ (A →₀ ℤ)) (i : A) :
    ∃ p : M, bounded241 i (f p) ∧ (f p i = 0 → p = 0) ∧
      ∀ x, bounded241 i (f x) → ∃ k : ℤ, f x i = k * f p i := by
  let J : Ideal ℤ := {
    carrier := {z | ∃ x, bounded241 i (f x) ∧ f x i = z}
    zero_mem' := ⟨0,by simp [bounded241],by simp⟩
    add_mem' := by
      rintro _ _ ⟨x,h,rfl⟩ ⟨y,k,rfl⟩
      exact ⟨x+y,fun j e => by simp [h j e,k j e],by simp⟩
    smul_mem' := by
      rintro a _ ⟨x,h,rfl⟩
      exact ⟨a • x,fun j e => by simp [h j e],by simp⟩ }
  let g := Submodule.IsPrincipal.generator J
  have m (x : M) (h : bounded241 i (f x)) : ∃ k : ℤ, f x i = k * g := by
    have l : f x i ∈ J := ⟨x,h,rfl⟩
    rw [← Ideal.span_singleton_generator J,Ideal.mem_span_singleton] at l
    obtain ⟨k,e⟩ := l
    exact ⟨k,e.trans (mul_comm _ _)⟩
  by_cases a : g = 0
  · refine ⟨0,by simp [bounded241],fun _ => rfl,?_⟩
    intro x h
    obtain ⟨k,e⟩ := m x h
    exact ⟨k,by rw [e,a,map_zero,Finsupp.zero_apply]⟩
  obtain ⟨p,hp,e⟩ := (Submodule.IsPrincipal.generator_mem J : g ∈ J)
  exact ⟨p,hp,fun h => (a (e.symm.trans h)).elim,fun x h => by rw [e]; exact m x h⟩

theorem selectedV7241Peak (x : A →₀ ℤ) (h : x ≠ 0) :
    ∃ i, x i ≠ 0 ∧ bounded241 i x := by
  have a : x.support.Nonempty := Finsupp.support_nonempty_iff.mpr h
  refine ⟨x.support.max' a,Finsupp.mem_support_iff.mp (Finset.max'_mem _ _),?_⟩
  intro j e
  by_contra b
  exact (not_le.mpr e) (Finset.le_max' _ _ (Finsupp.mem_support_iff.mpr b))

theorem selectedV7241Complement (wf : WellFounded ((· < ·) : A → A → Prop))
    (f : M →+ (A →₀ ℤ)) :
    ∃ L : (A →₀ ℤ) →+ M, (∀ x, ∃ c, f (L c) = f x) ∧ ∀ c, f (L c) = 0 → L c = 0 := by
  classical
  choose p hp hz div using selectedV7241Pivot f
  let L : (A →₀ ℤ) →+ M := Finsupp.liftAddHom (fun i => {
    toFun := fun k : ℤ => k • p i
    map_zero' := zero_zsmul _
    map_add' := fun _ _ => by rw [add_zsmul] })
  have single (i : A) (k : ℤ) : L (Finsupp.single i k) = k • p i := by
    unfold L
    exact (Finsupp.liftAddHom_apply_single _ _ _)
  refine ⟨L,?_,?_⟩
  · have step (i : A) : ∀ x, bounded241 i (f x) → ∃ c, f (L c) = f x := by
      induction i using wf.induction with
      | h i ih =>
        intro x hx
        obtain ⟨k,e⟩ := div i x hx
        let y := x - k • p i
        have a (j : A) (l : i ≤ j) : f y j = 0 := by
          rcases l.eq_or_lt with rfl|lt
          · simp [y,e]
          simp [y,hx j lt,hp i j lt]
        have t : ∃ c, f (L c) = f y := by
          by_cases b : f y = 0
          · exact ⟨0,by rw [map_zero,map_zero,b]⟩
          obtain ⟨j,hj,r⟩ := selectedV7241Peak _ b
          exact ih j (lt_of_not_ge fun l => hj (a j l)) y r
        obtain ⟨c,hc⟩ := t
        refine ⟨c + Finsupp.single i k,?_⟩
        rw [map_add,single,map_add,hc]
        unfold y
        rw [map_sub,sub_add_cancel]
    intro x
    by_cases b : f x = 0
    · exact ⟨0,by rw [map_zero,map_zero,b]⟩
    obtain ⟨i,_,h⟩ := selectedV7241Peak _ b
    exact step i x h
  have step (i : A) : ∀ c : A →₀ ℤ, bounded241 i c → f (L c) = 0 → L c = 0 := by
    induction i using wf.induction with
    | h i ih =>
      intro c hc e
      let g : (A →₀ ℤ) →+ ℤ := (Finsupp.applyAddHom i).comp (f.comp L)
      have z : g c = 0 := by simp [g,e]
      have a : g c = g (Finsupp.single i (c i)) := by
        calc
          _ = g (∑ j ∈ c.support, Finsupp.single j (c j)) := by
            change g c = g (c.sum Finsupp.single)
            rw [Finsupp.sum_single]
          _ = _ := by
            rw [map_sum]
            apply Finset.sum_eq_single i
            · intro j hj ne
              have t : j < i := lt_of_le_of_ne (le_of_not_gt fun l => Finsupp.mem_support_iff.mp hj (hc j l)) ne
              change f (L (Finsupp.single j (c j))) i = 0
              rw [single,map_zsmul,Finsupp.smul_apply,hp j i t,smul_zero]
            intro h
            rw [show c i = 0 from not_not.mp (mt Finsupp.mem_support_iff.mpr h),Finsupp.single_zero,map_zero]
      rw [a] at z
      change f (L (Finsupp.single i (c i))) i = 0 at z
      rw [single,map_zsmul,Finsupp.smul_apply,zsmul_eq_mul,Int.cast_id] at z
      have b : L (Finsupp.single i (c i)) = 0 := by
        rw [single]
        rcases mul_eq_zero.mp z with u|u
        · rw [u,zero_smul]
        rw [hz i u,smul_zero]
      let r := c - Finsupp.single i (c i)
      have hr : L r = L c := by unfold r; rw [map_sub,b,sub_zero]
      rw [← hr]
      by_cases u : r = 0
      · rw [u,map_zero]
      obtain ⟨j,hj,t⟩ := selectedV7241Peak _ u
      have l : j < i := by
        by_contra! h
        apply hj
        rcases h.eq_or_lt with rfl|lt
        · simp [r]
        simp [r,hc j lt,ne_of_lt lt]
      exact ih j l r t (by rw [hr,e])
  intro c e
  by_cases b : c = 0
  · rw [b,map_zero]
  obtain ⟨i,_,h⟩ := selectedV7241Peak _ b
  exact step i c h e
end Splitting

theorem selectedV7241Retract (Y : TopCat.{0}) (n : ℕ) :
    ∃ R : Ch231 Y (n+1) →+ Cy236 Y n, ∀ z : Cy236 Y n, R z.val = z := by
  classical
  have wf : WellFounded (@WellOrderingRel (Sim231 Y n)) := IsWellFounded.wf
  letI : LinearOrder (Sim231 Y n) := IsWellOrder.linearOrder WellOrderingRel
  let f := boundary236 Y n
  obtain ⟨L,s,k⟩ := selectedV7241Complement
    (show WellFounded ((· < ·) : Sim231 Y n → Sim231 Y n → Prop) from wf) f
  choose a e using s
  have eq (x y : Ch231 Y n) (h : f (L x) = f (L y)) : L x = L y := by
    rw [← sub_eq_zero,← map_sub]
    exact k _ (by rw [map_sub,map_sub,h,sub_self])
  let r : Ch231 Y (n+1) →+ Ch231 Y (n+1) := {
    toFun := fun x => x - L (a x)
    map_zero' := by rw [k _ ((e 0).trans (map_zero f)),sub_zero]
    map_add' := fun x y => by
      have w : L (a (x+y)) = L (a x) + L (a y) := by
        rw [← map_add]
        exact eq _ _ (by simp only [map_add,e])
      rw [w]; abel }
  have b (c : Ch231 Y (n+1)) : r c ∈ Cy236 Y n := by
    change f (c - L (a c)) = 0
    rw [map_sub,e,sub_self]
  refine ⟨r.codRestrict _ b,fun z => Subtype.ext ?_⟩
  change z.val - L (a z.val) = z.val
  rw [k _ ((e _).trans z.property),sub_zero]

section Cohomology
def closed241 (Y : TopCat.{0}) : AddSubgroup (Ch231 Y 4 →+ ℤ) where
  carrier := {W | ∀ c, W (boundary236 Y 4 c) = 0}
  zero_mem' := fun _ => rfl
  add_mem' := by
    intro a b ha hb c
    exact (congrArg₂ (· + ·) (ha c) (hb c)).trans (zero_add _)
  neg_mem' := by
    intro a ha c
    exact (congrArg Neg.neg (ha c)).trans neg_zero

def cob241 (Y : TopCat.{0}) : (Ch231 Y 3 →+ ℤ) →+ closed241 Y where
  toFun P := ⟨P.comp (boundary236 Y 3),fun c => by
    rw [AddMonoidHom.comp_apply,selectedV7236Complex,map_zero]⟩
  map_zero' := rfl
  map_add' _ _ := rfl

abbrev Coh241 (Y : TopCat.{0}) := (closed241 Y) ⧸ (cob241 Y).range

def period241Z (z : Cy236 Y 3) : closed241 Y →+ ℤ where
  toFun W := W.val z.val
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7241Exact (z : Cy236 Y 3)
    (hz : ∀ x : (functor236 3).obj Y, ∃ k : ℤ, k • comparison236 3 Y (QuotientAddGroup.mk z) = x)
    (h3 : ∀ c : Ch231 Y 3, dThree231 Y c = 0 → ∃ b : Ch231 Y 4, dFour235 Y b = c) :
    (period241Z z).ker = (cob241 Y).range := by
  ext W
  change W.val z.val = 0 ↔ ∃ P, cob241 Y P = W
  constructor
  · intro h
    have zero (c : Ch231 Y 4) (hc : boundary236 Y 3 c = 0) : W.val c = 0 := by
      let v : Cy236 Y 3 := ⟨c,hc⟩
      obtain ⟨k,e⟩ := hz (comparison236 3 Y (QuotientAddGroup.mk v))
      rw [← map_zsmul] at e
      have m := (comparison236 3 Y).injective e
      change k • QuotientAddGroup.mk' (Bd236 Y 3) z = QuotientAddGroup.mk' (Bd236 Y 3) v at m
      rw [← map_zsmul,← sub_eq_zero,← map_sub] at m
      obtain ⟨u,hu⟩ := (QuotientAddGroup.eq_zero_iff _).mp m
      change boundary236 Y 4 u = k • z.val - c at hu
      have l := W.property u
      rw [hu,map_sub,map_zsmul,h,smul_zero,zero_sub,neg_eq_zero] at l
      exact l
    obtain ⟨R,r⟩ := selectedV7241Retract Y 2
    have fill (x : Cy236 Y 2) : ∃ b, boundary236 Y 3 b = x.val := by
      obtain ⟨b,hb⟩ := h3 x.val ((selectedV7236Three _).symm.trans x.property)
      exact ⟨b,(selectedV7236Four b).trans hb⟩
    choose L l using fill
    have eq (a b : Ch231 Y 4) (e : boundary236 Y 3 a = boundary236 Y 3 b) : W.val a = W.val b := by
      rw [← sub_eq_zero,← map_sub]
      exact zero _ (by rw [map_sub,e,sub_self])
    let P : Cy236 Y 2 →+ ℤ := {
      toFun := fun x => W.val (L x)
      map_zero' := zero _ (l 0)
      map_add' := fun x y => by
        rw [← map_add]
        apply eq
        rw [map_add,l,l,l]; rfl }
    refine ⟨P.comp R,Subtype.ext (AddMonoidHom.ext fun c => ?_)⟩
    change W.val (L (R (boundary236 Y 3 c))) = W.val c
    apply eq
    rw [l]
    exact congrArg Subtype.val (r ⟨_,selectedV7236Complex c⟩)
  rintro ⟨P,rfl⟩
  change P (boundary236 Y 3 z.val) = 0
  rw [show boundary236 Y 3 z.val = 0 from z.property,map_zero]

def represent241 (A : (functor236 3).obj Y →+ ℤ) : closed241 Y :=
  let R := (selectedV7241Retract Y 3).choose
  ⟨A.comp ((comparison236 3 Y).toAddMonoidHom.comp ((QuotientAddGroup.mk' (Bd236 Y 3)).comp R)),
    fun c => by
      have e : R (boundary236 Y 4 c) = (⟨_,selectedV7236Complex c⟩ : Cy236 Y 3) :=
        (selectedV7241Retract Y 3).choose_spec ⟨_,selectedV7236Complex c⟩
      have h : QuotientAddGroup.mk' (Bd236 Y 3) (R (boundary236 Y 4 c)) = 0 := by
        rw [e]
        exact (QuotientAddGroup.eq_zero_iff _).mpr ⟨c,rfl⟩
      simp only [AddMonoidHom.comp_apply,h,map_zero]⟩

theorem selectedV7241Represent (A : (functor236 3).obj Y →+ ℤ) (z : Cy236 Y 3) :
    period241Z z (represent241 A) = A (comparison236 3 Y (QuotientAddGroup.mk z)) := by
  change A (comparison236 3 Y (QuotientAddGroup.mk ((selectedV7241Retract Y 3).choose z.val))) = _
  rw [(selectedV7241Retract Y 3).choose_spec]

def classify241 (z : Cy236 Y 3) (h : (period241Z z).ker = (cob241 Y).range)
    (A : (functor236 3).obj Y →+ ℤ) (a : A (comparison236 3 Y (QuotientAddGroup.mk z)) = 1) :
    Coh241 Y ≃+ ℤ :=
  (QuotientAddGroup.quotientAddEquivOfEq h.symm).trans
    (QuotientAddGroup.quotientKerEquivOfSurjective (period241Z z) (by
      intro k
      refine ⟨k • represent241 A,?_⟩
      rw [map_zsmul,selectedV7241Represent,a,zsmul_eq_mul,Int.cast_id,mul_one]))

theorem selectedV7241UpExact : (period241Z up240).ker = (cob241 U).range :=
  selectedV7241Exact up240 selectedV7241Cyclic selectedV7238Up

theorem selectedV7241DownExact : (period241Z down240).ker = (cob241 X₀).range :=
  selectedV7241Exact down240 selectedV7241Bijective.2.2 selectedV7238Down

def coUp241 : Coh241 U ≃+ ℤ :=
  classify241 up240 selectedV7241UpExact testUp240 selectedV7240Integral.1
def coDown241 : Coh241 X₀ ≃+ ℤ :=
  classify241 down240 selectedV7241DownExact halfPeriod240 (by
    change testDown240 classDown240 / 2 = 1
    rw [selectedV7240Integral.2]; rfl)

theorem selectedV7241Cohomology : Nonempty (Coh241 U ≃+ ℤ) ∧ Nonempty (Coh241 X₀ ≃+ ℤ) :=
  ⟨⟨coUp241⟩,⟨coDown241⟩⟩
end Cohomology

section Products
def cup241 (w v : Sim231 X 2 → ℤ) (s : Sim231 X 4) :=
  w (face231 (face231 s 4) 3) * v (face231 (face231 s 0) 0)
theorem selectedV7241Cup (w v : Sim231 X 2 → ℤ) (h : Closed233 w) (k : Closed233 v) (s : Sim231 X 5) :
    extend231 (cup241 w v) (boundary236 X 4 (basis231 s)) = 0 := by
  have a := h (face231 (face231 s 5) 4)
  have b := k (face231 (face231 s 0) 0)
  change w (tri240 s 5 4 0) + w (tri240 s 5 4 2) = w (tri240 s 5 4 3) + w (tri240 s 5 4 1) at a
  change v (tri240 s 0 0 0) + v (tri240 s 0 0 2) = v (tri240 s 0 0 3) + v (tri240 s 0 0 1) at b
  simp only [boundary236,selectedV7231Basis,map_sum,map_zsmul]
  rw [Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_one]
  norm_num [zsmul_eq_mul]
  change w (tri240 s 0 4 3) * v (tri240 s 0 0 0) + (-(w (tri240 s 1 4 3) * v (tri240 s 1 0 0)) + (w (tri240 s 2 4 3) * v (tri240 s 2 0 0) + (-(w (tri240 s 3 4 3) * v (tri240 s 3 0 0)) + (w (tri240 s 4 4 3) * v (tri240 s 4 0 0) + (-(w (tri240 s 5 4 3) * v (tri240 s 5 0 0))))))) = 0
  rw [selectedV7240Tri s 0 5 4 4 3 0 (by decide)]
  rw [selectedV7240Tri s 1 5 4 4 3 1 (by decide)]
  rw [selectedV7240Tri s 1 0 0 0 0 0 (by decide)]
  rw [selectedV7240Tri s 2 5 4 4 3 2 (by decide)]
  rw [selectedV7240Tri s 2 0 0 0 0 0 (by decide)]
  rw [selectedV7240Tri s 3 5 4 4 3 3 (by decide)]
  rw [selectedV7240Tri s 3 0 0 0 0 1 (by decide)]
  rw [selectedV7240Tri s 4 5 4 4 3 3 (by decide)]
  rw [selectedV7240Tri s 4 0 0 0 0 2 (by decide)]
  rw [selectedV7240Tri s 5 0 0 0 0 3 (by decide)]
  linear_combination v (tri240 s 0 0 0) * a + w (tri240 s 5 4 3) * b


def product241 (w v : Sim231 X 2 → ℤ) (h : Closed233 w) (k : Closed233 v) : closed241 X :=
  ⟨extend231 (cup241 w v),fun c => by
    have z : (extend231 (cup241 w v)).comp (boundary236 X 4) = 0 :=
      selectedV7231Ext _ _ (selectedV7241Cup w v h k)
    exact DFunLike.congr_fun z c⟩

def degree241 (w : Sim231 U 2 → ℤ) := w (tile238 1).val - w (tile238 0).val

theorem selectedV7241Tiles (w v : Sim231 U 2 → ℤ) (a b c d e f : ℤ) :
    cup241 w v (four240 a b c d e f) = w (tile238 a).val * v (tile238 (f-e+d)).val := by
  let q := four240 a b c d e f
  have l : face231 (face231 q 4) 3 = (tile238 a).val := by
    unfold q four240
    rw [(selectedV7240Realize a b c d e f).choose_spec]
    exact (selectedV7238Tetra a b d).choose_spec 3
  have r : face231 (face231 q 0) 0 = (tile238 (f-e+d)).val := by
    unfold q four240
    rw [(selectedV7240Realize a b c d e f).choose_spec]
    change face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 0 = _
    rw [tetra238,(selectedV7238Tetra _ _ _).choose_spec]
    change (tile238 (f-c+b-(e-c+a)+(d-b+a))).val = _
    rw [show f-c+b-(e-c+a)+(d-b+a) = f-e+d by ring]
  change w (face231 (face231 q 4) 3) * v (face231 (face231 q 0) 0) = _
  rw [l,r]

theorem selectedV7241Pairing (w v : Sim231 U 2 → ℤ) :
    extend231 (X := U) (cup241 w v) generator240 = degree241 w * degree241 v := by
  simp only [generator240,map_add,map_sub,selectedV7231Basis,selectedV7241Tiles]
  unfold degree241
  norm_num
  ring

theorem selectedV7241Ring (w v : Sim231 U 2 → ℤ) (h : Closed233 w) (k : Closed233 v) :
    coUp241 (QuotientAddGroup.mk (product241 w v h k)) = degree241 w * degree241 v :=
  selectedV7241Pairing w v

def lift241 (w : Sim231 X₀ 2 → ℤ) (s : Sim231 U 2) := w (down230.comp s)

theorem selectedV7241Zero (w : Sim231 X₀ 2 → ℤ) (h : Closed233 w) :
    degree241 (lift241 w) = 0 := by
  let z := B (tile238 1).val - B (tile238 0).val
  have a : dTwo231 U z = 0 := by
    unfold z
    rw [map_sub,dTwo231,selectedV7231Basis,selectedV7231Basis]
    have u (k : ℤ) (i : Fin 3) : face231 (tile238 k).val i = ContinuousMap.const _ O := (tile238 k).property i
    simp only [u,sub_self]
  obtain ⟨u,b⟩ := selectedV7240Second z a
  let E := extend231 (X := U) (lift241 w)
  have m : E.comp (swap233 2) = E := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,swap233,E,selectedV7231Basis]
    rfl
  have l : Closed233 (X := U) (lift241 w) := fun t => h (down230.comp t)
  have p : E (norm235 2 z) = 0 := by
    rw [← b]
    exact DFunLike.congr_fun ((selectedV7233Closed _).mp l) _
  rw [norm235,map_add,show E (swap233 2 z) = E z from DFunLike.congr_fun m z] at p
  have r : E z = 0 := by omega
  simpa only [E,z,map_sub,selectedV7231Basis,degree241] using r

theorem selectedV7241ProductZero (w v : Sim231 X₀ 2 → ℤ) (h : Closed233 w) (k : Closed233 v) :
    (QuotientAddGroup.mk (product241 w v h k) : Coh241 X₀) = 0 := by
  apply coDown241.injective
  rw [map_zero]
  let f := push236 (X := U) (Y := X₀) down230 4
  have a : (extend231 (cup241 w v)).comp f = extend231 (X := U) (cup241 (lift241 w) (lift241 v)) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,f,push236,selectedV7231Basis]
    rfl
  change ((extend231 (cup241 w v)).comp f) generator240 = 0
  rw [a,selectedV7241Pairing,selectedV7241Zero w h,zero_mul]

theorem selectedV7241SquareUnit :
    coUp241 (QuotientAddGroup.mk (product241 tag238 tag238 selectedV7240Tag selectedV7240Tag)) = 1 :=
  selectedV7240Unit
end Products

def pull241 (W : closed241 X₀) : closed241 U :=
  ⟨W.val.comp (push236 (X := U) (Y := X₀) down230 4),fun c => by
    rw [AddMonoidHom.comp_apply,← selectedV7240Push]
    exact W.property _⟩

theorem selectedV7241Pull (W : closed241 X₀) :
    coUp241 (QuotientAddGroup.mk (pull241 W)) = coDown241 (QuotientAddGroup.mk W) := rfl

theorem selectedV7241PrimitiveSquare :
    (QuotientAddGroup.mk (pull241 (represent241 halfPeriod240)) : Coh241 U) =
      QuotientAddGroup.mk (product241 tag238 tag238 selectedV7240Tag selectedV7240Tag) := by
  apply coUp241.injective
  rw [selectedV7241Pull,selectedV7241SquareUnit]
  change period241Z down240 (represent241 halfPeriod240) = 1
  rw [selectedV7241Represent]
  change testDown240 classDown240 / 2 = 1
  rw [selectedV7240Integral.2]; rfl

section Transgression
/-- Degree two to three in the filtered Postnikov model. A base correction
has filtration two. The characteristic term raises filtration by three. -/
def trans241 (k : cycles207) (a : Dual240) (b : C2₇) : cycles207 :=
  a (number234.symm 1) • k + ⟨delta207 b,selectedV7207Square b⟩

theorem selectedV7241Trans (k : cycles207) (a : Dual240) (b : C2₇) :
    cls207 (trans241 k a b) = a (number234.symm 1) • cls207 k := by
  let m := a (number234.symm 1)
  have e : cls207 (m • k) = m • cls207 k :=
    map_zsmul (QuotientAddGroup.mk' index207.ker) m k
  refine Eq.trans ?_ e
  apply (selectedV7207Equal _ _).mpr
  refine ⟨b,?_⟩
  change delta207 b = ((m • k).val + delta207 b) - (m • k).val
  abel

theorem selectedV7241Lift (k : cycles207) (hk : cls207 k = postnikov207) (a : Dual240) :
    (∃ b, trans241 k a b = 0) ↔ a ∈ restriction240.range := by
  rw [← selectedV7240Exact]
  change _ ↔ obstruction240 a = 0
  constructor
  · rintro ⟨b,h⟩
    have e := selectedV7241Trans k a b
    rw [h,hk] at e
    exact e.symm
  intro h
  let m := a (number234.symm 1)
  have y : cls207 (0 : cycles207) = cls207 (m • k) := by
    change 0 = QuotientAddGroup.mk' index207.ker (m • k)
    rw [map_zsmul]
    change 0 = m • cls207 k
    rw [hk]
    exact h.symm
  obtain ⟨b,e⟩ := (selectedV7207Equal _ _).mp y
  refine ⟨b,Subtype.ext ?_⟩
  change (m • k).val + delta207 b = (0 : cycles207).val
  rw [e]; abel

theorem selectedV7241Postnikov (s : Bool → ℤ) (t : Bool → Bool → ℤ × ℤ) (h : law207 s t)
    (a : Dual240) (b : C2₇) :
    cls207 (trans241 (characteristic207 s t h) a b) = obstruction240 a ∧
    ((∃ c, trans241 (characteristic207 s t h) a c = 0) ↔ a ∈ restriction240.range) := by
  refine ⟨?_,selectedV7241Lift _ (selectedV7207Intrinsic _ _ h) a⟩
  rw [selectedV7241Trans,selectedV7207Intrinsic]
  rfl
end Transgression

section Five
local notation "Z" => (SSet.toTop.obj K208)
local notation "W" => C(Z,Z)
local notation "D₉" => deck233.hom
local notation "F" => flip238
local notation "J₅" => (Fin 4 → I)

def fivefold241 : W := flip238.comp (flip238.comp (flip238.comp (flip238.comp F)))
def cube241 : C(J₅,W) := ⟨fun t =>
  (red209.comp D₉).comp ((bridge239 (t 0)).comp (deck233.hom.comp
    ((bridge239 (t 1)).comp (deck233.hom.comp ((bridge239 (t 2)).comp (deck233.hom.comp ((bridge239 (t 3)).comp (deck233.hom.comp inc209)))))))),by
  apply ContinuousMap.continuous_of_continuous_uncurry
  have step (i : Fin 4) (g : J₅ × Z → Cover230) (c : Continuous g) :
      Continuous (fun x : J₅ × Z => D₉ (bridge239 (x.1 i) (g x))) :=
    deck233.hom.continuous.comp (selectedV7239Bridge.comp
      (((continuous_apply i).comp continuous_fst).prodMk c))
  exact red209.continuous.comp (step 0 _ (step 1 _ (step 2 _ (step 3 _
    ((deck233.hom.comp inc209).continuous.comp continuous_snd)))))⟩

theorem selectedV7241FiveTop : cube241 (fun _ => 1) = fivefold241 := by
  apply ContinuousMap.ext; intro x
  change red209 (D₉ (bridge239 1 (D₉ (bridge239 1 (D₉ (bridge239 1 (D₉ (bridge239 1 (D₉ (inc209 x)))))))))) = _
  rw [Path.target]; rfl

theorem selectedV7241FiveBottom : cube241 (fun _ => 0) = flip238 := by
  apply ContinuousMap.ext; intro x
  change red209 (D₉ (bridge239 0 (D₉ (bridge239 0 (D₉ (bridge239 0 (D₉ (bridge239 0 (D₉ (inc209 x)))))))))) = _
  rw [Path.source]
  change red209 (D₉ (D₉ (D₉ (D₉ (D₉ (inc209 x)))))) = red209 (D₉ (inc209 x))
  rw [selectedV7239Involution,selectedV7239Involution]

def schedule241 (r : J₅) : Path fivefold241 flip238 where
  toFun t := cube241 (fun i => time240 (r i) t)
  continuous_toFun := cube241.continuous.comp (continuous_pi fun i =>
    selectedV7232Clip.comp (by fun_prop))
  source' := by simp only [selectedV7240Times,selectedV7241FiveTop]
  target' := by simp only [selectedV7240Times,selectedV7241FiveBottom]

def family241 : C(J₅,Path fivefold241 flip238) :=
  ⟨schedule241,Path.continuous_uncurry_iff.mp (show Continuous
    (fun x : J₅ × I => cube241 (fun i => time240 (x.1 i) x.2)) from
      cube241.continuous.comp (continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)))⟩

def segment241 (a b : J₅) : Path a b where
  toFun t i := clip232 ((1-t.val)*(a i).val+t.val*(b i).val)
  continuous_toFun := continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)
  source' := by
    funext i
    simp only [show (0:I).val = 0 from rfl,sub_zero,one_mul,zero_mul,add_zero]
    exact Set.projIcc_val _ _
  target' := by
    funext i
    simp only [show (1:I).val = 1 from rfl,sub_self,zero_mul,one_mul,zero_add]
    exact Set.projIcc_val _ _

def rotate241 (a b : J₅) : Path (family241 a) (family241 b) :=
  (segment241 a b).map family241.continuous

theorem selectedV7241Pentagon (a b c d e : J₅) :
    ((rotate241 a b).trans (rotate241 b c)).Homotopic
      ((rotate241 a d).trans ((rotate241 d e).trans (rotate241 e c))) := by
  have contract (p q : Path a c) : p.Homotopic q := by
    refine ⟨{ toFun := fun z => segment241 (p z.2) (q z.2) z.1
              continuous_toFun := ?_
              map_zero_left := fun t => (segment241 (p t) (q t)).source
              map_one_left := fun t => (segment241 (p t) (q t)).target
              prop' := ?_ }⟩
    · change Continuous (fun z : I × I => fun i => clip232
        ((1-z.1.val)*(p z.2 i).val+z.1.val*(q z.2 i).val))
      exact continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)
    intro t u h
    have k : q u = p u := by
      rcases h with rfl|rfl
      · rw [Path.source,Path.source]
      rw [Path.target,Path.target]
    funext i
    change clip232 ((1-t.val)*(p u i).val+t.val*(q u i).val) = p u i
    rw [k,show (1-t.val)*(p u i).val+t.val*(p u i).val = (p u i).val by ring]
    exact Set.projIcc_val _ _
  have h := (contract
    ((segment241 a b).trans (segment241 b c))
    ((segment241 a d).trans ((segment241 d e).trans (segment241 e c)))).map family241
  rw [Path.map_trans,Path.map_trans,Path.map_trans] at h
  exact h


/-- The fourteen Loday vertices scaled into the parameter cube. -/
def trees241 : Fin 14 → J₅ := ![
  ![clip232 (4/6),clip232 (3/6),clip232 (2/6),clip232 (1/6)],
  ![clip232 (4/6),clip232 (3/6),clip232 (1/6),clip232 (2/6)],
  ![clip232 (4/6),clip232 (1/6),clip232 (4/6),clip232 (1/6)],
  ![clip232 (4/6),clip232 (2/6),clip232 (1/6),clip232 (3/6)],
  ![clip232 (4/6),clip232 (1/6),clip232 (2/6),clip232 (3/6)],
  ![clip232 (1/6),clip232 (6/6),clip232 (2/6),clip232 (1/6)],
  ![clip232 (1/6),clip232 (6/6),clip232 (1/6),clip232 (2/6)],
  ![clip232 (2/6),clip232 (1/6),clip232 (6/6),clip232 (1/6)],
  ![clip232 (1/6),clip232 (2/6),clip232 (6/6),clip232 (1/6)],
  ![clip232 (3/6),clip232 (2/6),clip232 (1/6),clip232 (4/6)],
  ![clip232 (3/6),clip232 (1/6),clip232 (2/6),clip232 (4/6)],
  ![clip232 (1/6),clip232 (4/6),clip232 (1/6),clip232 (4/6)],
  ![clip232 (2/6),clip232 (1/6),clip232 (3/6),clip232 (4/6)],
  ![clip232 (1/6),clip232 (2/6),clip232 (3/6),clip232 (4/6)]]

/-- The entire convex realization maps continuously into the space of reductions.
The same interpolation fills two schedule faces relative to any common boundary. -/
theorem selectedV7241Volume {T : Type} [TopologicalSpace T] (A : Set T) (p q : C(T,J₅))
    (e : ∀ x ∈ A, p x = q x) :
    ∃ H : C(I × T,Path fivefold241 flip238),
      (∀ x, H (0,x) = family241 (p x)) ∧ (∀ x, H (1,x) = family241 (q x)) ∧
      ∀ t x, x ∈ A → H (t,x) = family241 (p x) := by
  have c : Continuous (fun z : I × T => segment241 (p z.2) (q z.2) z.1) := by
    change Continuous (fun z : I × T => fun i => clip232
      ((1-z.1.val)*(p z.2 i).val+z.1.val*(q z.2 i).val))
    exact continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)
  refine ⟨⟨_,family241.continuous.comp c⟩,fun x => congrArg family241 (segment241 (p x) (q x)).source,
    fun x => congrArg family241 (segment241 (p x) (q x)).target,?_⟩
  intro t x hx
  apply congrArg family241
  funext i
  change clip232 ((1-t.val)*(p x i).val+t.val*(q x i).val) = p x i
  rw [← e x hx,show (1-t.val)*(p x i).val+t.val*(p x i).val = (p x i).val by ring]
  exact Set.projIcc_val _ _
end Five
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
#print axioms selectedV7241Fold
#print axioms selectedV7241Slide
#print axioms selectedV7241Relative
#print axioms selectedV7241Prism
#print axioms selectedV7241Same
#print axioms selectedV7241Vertex
#print axioms selectedV7241Geometric
#print axioms selectedV7241Stages
#print axioms selectedV7241Step
#print axioms selectedV7241Normalize
#print axioms selectedV7241Coordinates
#print axioms selectedV7241Universal
#print axioms selectedV7241Integral
#print axioms selectedV7241Cyclic
#print axioms selectedV7241Bijective
#print axioms selectedV7241Fourth
#print axioms selectedV7241Projection
#print axioms selectedV7241Pivot
#print axioms selectedV7241Peak
#print axioms selectedV7241Complement
#print axioms selectedV7241Retract
#print axioms selectedV7241Exact
#print axioms selectedV7241Represent
#print axioms selectedV7241UpExact
#print axioms selectedV7241DownExact
#print axioms selectedV7241Cohomology
#print axioms selectedV7241Cup
#print axioms selectedV7241Tiles
#print axioms selectedV7241Pairing
#print axioms selectedV7241Ring
#print axioms selectedV7241Zero
#print axioms selectedV7241ProductZero
#print axioms selectedV7241SquareUnit
#print axioms selectedV7241Pull
#print axioms selectedV7241PrimitiveSquare
#print axioms selectedV7241Trans
#print axioms selectedV7241Lift
#print axioms selectedV7241Postnikov
#print axioms selectedV7241FiveTop
#print axioms selectedV7241FiveBottom
#print axioms selectedV7241Pentagon
#print axioms selectedV7241Volume
end
end KUOS.Architecture.QiC60KanV7241
