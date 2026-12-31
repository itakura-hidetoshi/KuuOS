import KUOS.Architecture.QiC60KanV7_237

/-! Cyclic second homotopy, integral third homology and descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7238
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
set_option maxHeartbeats 2400000
noncomputable section
variable {X : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local notation "M" => mod237 U
local notation "A" => atom237 (X := U)
local notation "R" => Red231 (X := U) O
local instance : SimplyConnectedSpace target231 := selectedV7230Simply
variable {n : ℕ}

section Algebra
variable {G : Type} [AddCommGroup G]

def pos238 (k : ℤ → ℤ → G) : ℕ → G
  | 0 => 0
  | m+1 => pos238 k m + k m 1

def neg238 (k : ℤ → ℤ → G) : ℕ → G
  | 0 => -k (-1) 1
  | m+1 => neg238 k m - k (Int.negSucc (m+1)) 1

def potential238 (k : ℤ → ℤ → G) : ℤ → G
  | Int.ofNat m => pos238 k m
  | Int.negSucc m => neg238 k m

theorem selectedV7238Step (k : ℤ → ℤ → G) (x : ℤ) :
    potential238 k (x+1) = potential238 k x + k x 1 := by
  cases x with
  | ofNat m => rfl
  | negSucc m =>
    cases m with
    | zero => exact (neg_add_cancel (k (-1) 1)).symm
    | succ m => exact (sub_add_cancel (neg238 k m) (k (Int.negSucc (m+1)) 1)).symm

theorem selectedV7238Split (k : ℤ → ℤ → G) (z : ∀ a, k a 0 = 0)
    (h : ∀ a b c, k (a+b) c = k b c - k a b + k a (b+c)) (a b : ℤ) :
    k a b = potential238 k (a+b) - potential238 k a - potential238 k b := by
  let P (t : ℤ) := k a t = potential238 k (a+t) - potential238 k a - potential238 k t
  have e (t : ℤ) : P (t+1) ↔ P t := by
    unfold P
    rw [← add_assoc,selectedV7238Step,selectedV7238Step k t,h a t 1]
    constructor
    · intro q
      rw [← sub_eq_zero] at q ⊢
      rw [← q]
      abel
    intro q
    rw [q]
    abel
  have j : P 0 := by
    unfold P
    rw [z,add_zero,sub_self,show potential238 k 0 = 0 from rfl,sub_zero]
  change P b
  cases b with
  | ofNat m =>
    induction m with
    | zero => exact j
    | succ m ih => exact (e (Int.ofNat m)).mpr ih
  | negSucc m =>
    induction m with
    | zero => exact (e (-1)).mp j
    | succ m ih => exact (e (Int.negSucc (m+1))).mp ih

def law238 (t : ℤ → ℤ → ℤ → G) :=
  ∀ a b c d e f, t (d-b+a) (e-c+a) (f-c+b) + t b c f + t a b d = t d e f + t a c e

theorem selectedV7238Potential (t : ℤ → ℤ → ℤ → G) (h : law238 t) :
    ∃ u : ℤ → G, ∀ a b c, t a b c = u (c-b+a) + u b - (u c + u a) := by
  let k := fun a b => t a 0 b
  have z (x : ℤ) : t 0 0 x = 0 := by
    have l := h 0 0 0 x x x
    simp only [sub_zero,add_zero] at l
    exact add_left_cancel (l.trans (add_zero _).symm)
  have m (a d e f : ℤ) : t (d+a) (e+a) f = t d e f + k a e - k a d := by
    have l := h a 0 0 d e f
    simp only [sub_zero,add_zero,z] at l
    exact eq_sub_of_add_eq l
  have q (x : ℤ) : t x x 0 = 0 := by
    simpa [z] using m x 0 0 0
  have r (x : ℤ) : t 0 x x = 0 := by
    have l := h x x 0 0 0 0
    simp only [zero_sub,neg_add_cancel,sub_zero,zero_add,q,z,add_zero] at l
    exact add_right_cancel (l.trans (zero_add _).symm)
  have w (a : ℤ) : k a 0 = 0 := by
    have l := m a 0 (-a) (-a)
    change t (0+a) (-a+a) (-a) = _ at l
    rw [zero_add,neg_add_cancel,r,zero_add] at l
    exact (sub_eq_self.mp l.symm)
  have tr (a b c : ℤ) : t a b c = k (a-b) c - k b (a-b) := by
    have l := m b (a-b) 0 c
    rw [sub_add_cancel,zero_add,w,add_zero] at l
    exact l
  have coc (a b c : ℤ) : k (a+b) c = k b c - k a b + k a (b+c) := by
    have l := m a (b+c) b 0
    rw [tr,tr,show b+c+a-(b+a) = c by omega,show b+c-b = c by omega,w,add_comm b a] at l
    rw [← sub_eq_zero] at l ⊢
    rw [← (neg_eq_zero.mpr l)]
    abel
  refine ⟨potential238 k,fun a b c => ?_⟩
  rw [tr,selectedV7238Split k w coc,selectedV7238Split k w coc,
    show a-b+c = c-b+a by omega,show b+(a-b) = a by omega]
  abel
end Algebra

theorem selectedV7238Horn (f : Fin (n+3) → Sim231 X (n+2))
    (v : ∀ i, f i (V 0) = o)
    (e : ∀ i j : Fin (n+2), i ≤ j → face231 (f j.succ) i.succ = face231 (f i.castSucc) j.succ) :
    ∃ t : Sim231 X (n+3), ∀ i, face231 t i.succ = f i := by
  let L (i : Fin (n+3)) : C(Cylinder231 (n+1),X) :=
    ⟨fun z => f i (Cone z.2 z.1),(f i).continuous.comp
      (selectedV7232Cone.comp (continuous_snd.prodMk continuous_fst))⟩
  obtain ⟨H,a,b⟩ := selectedV7231Extend (X := X) (ContinuousMap.const _ o) L (by
    intro i p
    change f i (Cone p 0) = o
    rw [(selectedV7128Ends p).1,v]) (by
    intro i j h t p
    change f j.succ (Cone (Face i p) t) = f i.castSucc (Cone (Face j p) t)
    rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (e i j h) (Cone p t))
  let F : C(Cylinder231 (n+2),D (n+3)) :=
    ⟨fun z => Cone z.2 z.1,selectedV7232Cone.comp (continuous_snd.prodMk continuous_fst)⟩
  have s : Function.Surjective F := by
    intro y
    obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
    exact ⟨(t,x),rfl⟩
  obtain ⟨g,k⟩ := selectedV7231Descend F s H (by
    rintro ⟨t,y⟩ ⟨u,z⟩ h
    obtain ⟨rfl,w⟩ := selectedV7232Fibres y z t u h
    rcases w with rfl|rfl
    · exact (a y).trans (a z).symm
    rfl)
  refine ⟨g,fun i => ContinuousMap.ext fun x => ?_⟩
  obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
  change g (Face i.succ (Cone y t)) = _
  rw [← selectedV7128Natural]
  exact (k (t,face228 i y)).trans (b i t y)

theorem selectedV7238Prism (s t : Sim231 U 3) (H : C(Cylinder231 3,U))
    (a : ∀ y, H (0,y) = s y) (b : ∀ y, H (1,y) = t y) :
    A s = A t - M (prism231 (wall235 H 0) + prism231 (wall235 H 2) -
        (prism231 (wall235 H 3) + prism231 (wall235 H 1))) := by
  have k : M (dFour235 U (prism235 H)) = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr ⟨prism235 H,rfl⟩
  rw [selectedV7235Prism H s t a b,map_sub,map_sub] at k
  unfold atom237
  rw [← sub_eq_zero,← (neg_eq_zero.mpr k)]
  abel

theorem selectedV7238Same (s t : Sim231 U 3) (e : ∀ i, face231 s i = face231 t i)
    (v : t (V 0) = O) : A s = A t := by
  let F : C(Cylinder231 3,U) := ⟨fun z => t (ray232 z.2 (σ z.1)),t.continuous.comp
    (selectedV7232Ray.comp (continuous_snd.prodMk (unitInterval.continuous_symm.comp continuous_fst)))⟩
  have a (x : D 3) : F (0,x) = t x := by
    change t (ray232 x (σ 0)) = _
    apply congrArg t
    apply Subtype.ext
    simp [ray232]
  have b (x : D 3) : F (1,x) = O := by
    change t (ray232 x (σ 1)) = _
    rw [← v]
    apply congrArg t
    apply Subtype.ext
    simp [ray232]
  obtain ⟨H,l,r⟩ := selectedV7231Extend s (wall235 F) (by
    intro i p
    exact (a (face228 i p)).trans (DFunLike.congr_fun (e i).symm p)) (by
    intro i j h u p
    exact congrArg (fun x => F (u,x)) (selectedV7228Square i j h p))
  let q : Red235 (Y := U) O := ⟨end234 H,fun i => ContinuousMap.ext fun p =>
    (r i 1 p).trans (b _)⟩
  have z : A q.val = 0 :=
    (QuotientAddGroup.eq_zero_iff _).mpr (selectedV7237Fill q)
  have w (i : Fin 4) : wall235 H i = wall235 F i := ContinuousMap.ext fun u => r i u.1 u.2
  rw [selectedV7238Prism s q.val H l (fun _ => rfl),selectedV7238Prism t (ContinuousMap.const _ O) F a b,
    w,w,w,w,z,selectedV7237Const]

#print axioms selectedV7238Step
#print axioms selectedV7238Split
#print axioms selectedV7238Potential
#print axioms selectedV7238Horn
#print axioms selectedV7238Prism
#print axioms selectedV7238Same
end
end KUOS.Architecture.QiC60KanV7238
