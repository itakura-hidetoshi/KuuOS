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
    | zero => exact (e (-1)).mp (by norm_num; exact j)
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
    simp only [zero_sub,neg_add_cancel,sub_zero,zero_add,q,add_zero] at l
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

def num238 (s : R) := coord233 (degree232 s)
def tile238 (x : ℤ) : R :=
  (selectedV7232OntoDegree (X := U) O (coord233.symm x)).choose
theorem selectedV7238Tile (x : ℤ) : num238 (tile238 x) = x := by
  rw [num238,tile238,(selectedV7232OntoDegree (X := U) O (coord233.symm x)).choose_spec,
    AddEquiv.apply_symm_apply]

theorem selectedV7238Hom (s t : R) (h : num238 s = num238 t) :
    ∃ H : C(Cylinder231 2,U), (∀ y, H (0,y) = s.val y) ∧
      (∀ y, H (1,y) = t.val y) ∧ ∀ i u y, H (u,face228 i y) = O := by
  have a : degree232 s = degree232 t := coord233.injective h
  have b : GenLoop.Homotopic (loop232 s) (loop232 t) :=
    Quotient.exact (show (⟦loop232 s⟧ : HomotopyGroup.Pi 2 U O) = ⟦loop232 t⟧ from
      congrArg Additive.toMul a)
  obtain ⟨H⟩ := b
  obtain ⟨F,e,k⟩ := selectedV7232Family (o := O) H.toContinuousMap (fun u z hz =>
    (H.eq_fst u hz).trans ((loop232 s).property z hz))
  refine ⟨F,?_,?_,fun i u => k u i⟩
  · intro y
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
    exact (e 0 z).trans (H.apply_zero z)
  intro y
  obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
  exact (e 1 z).trans (H.apply_one z)

theorem selectedV7238Replace (q : Sim231 U 3) (s t : Fin 4 → R)
    (b : ∀ i, face231 q i = (s i).val) (e : ∀ i, num238 (s i) = num238 (t i)) :
    ∃ u : Sim231 U 3, ∀ i, face231 u i = (t i).val := by
  choose F l r k using fun i => selectedV7238Hom (s i) (t i) (e i)
  obtain ⟨H,_,w⟩ := selectedV7231Extend q F (fun i y =>
    (l i y).trans (DFunLike.congr_fun (b i).symm y))
    (fun i j _ u y => (k j.succ i u y).trans (k i.castSucc j u y).symm)
  exact ⟨end234 H,fun i => ContinuousMap.ext fun x => (w i 1 x).trans (r i x)⟩

def labels238 (a b c : ℤ) : Fin 4 → ℤ := ![c-b+a,c,b,a]

theorem selectedV7238Tetra (a b c : ℤ) :
    ∃ q : Sim231 U 3, ∀ i : Fin 4, face231 q i = (tile238 (labels238 a b c i)).val := by
  let f (i : Fin 4) := tile238 (labels238 a b c i)
  obtain ⟨q,e⟩ := selectedV7238Horn (X := U) (o := O) (n := 0)
    (fun i => (f i.succ).val) (fun i => selectedV7232Tip _) (by
    intro i j _
    exact ((f j.succ.succ).property i.succ).trans ((f i.castSucc.succ).property j.succ).symm)
  have w (i : Fin 4) : reduced231 (X := U) O (face231 q i) := by
    cases i using Fin.cases with
    | zero =>
      intro j
      have l : face231 (face231 q j.succ) 0 = face231 (face231 q 0) j :=
        ContinuousMap.ext (fun y => congrArg q (selectedV7228Square 0 j (Fin.zero_le j) y))
      rw [← l,e]
      exact (f j.succ).property 0
    | succ j => rw [e]; exact (f j.succ).property
  let g (i : Fin 4) : R := ⟨face231 q i,w i⟩
  have k (i : Fin 3) : g i.succ = f i.succ := Subtype.ext (e i)
  refine selectedV7238Replace q g f (fun _ => rfl) ?_
  intro i
  cases i using Fin.cases with
  | succ j => rw [k]
  | zero =>
    have h := congrArg coord233 (selectedV7232Tetra q w)
    rw [map_add,map_add] at h
    change num238 (g 0) + num238 (g (Fin.succ 1)) =
      num238 (g (Fin.succ 2)) + num238 (g (Fin.succ 0)) at h
    rw [k,k,k] at h
    have d (j : Fin 4) : num238 (f j) = labels238 a b c j := selectedV7238Tile _
    rw [d,d,d] at h
    change num238 (g 0) + b = a + c at h
    rw [d]
    change num238 (g 0) = c-b+a
    omega

def tetra238 (a b c : ℤ) := (selectedV7238Tetra a b c).choose
def val238 (a b c : ℤ) := A (tetra238 a b c)

theorem selectedV7238Vertex (a b c : ℤ) : tetra238 a b c (V 0) = O := by
  have h := DFunLike.congr_fun ((selectedV7238Tetra a b c).choose_spec 1) (V 0)
  change tetra238 a b c (Face 1 (V 0)) = _ at h
  rw [selectedV7128Vertex] at h
  exact h.trans (selectedV7232Tip _)

theorem selectedV7238Law : law238 val238 := by
  intro a b c d e f
  let w : Fin 5 → Sim231 U 3 := ![tetra238 (d-b+a) (e-c+a) (f-c+b),tetra238 d e f,
    tetra238 b c f,tetra238 a c e,tetra238 a b d]
  have seam (i j : Fin 4) (h : i ≤ j) :
      face231 (w j.succ) i = face231 (w i.castSucc) j := by
    have l (x y z : ℤ) (r : Fin 4) : face231 (tetra238 x y z) r =
        (tile238 (labels238 x y z r)).val := (selectedV7238Tetra x y z).choose_spec r
    fin_cases i <;> fin_cases j
    · change face231 (tetra238 d e f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 0
      rw [l,l]
      change (tile238 (f-e+d)).val = (tile238 (f-c+b-(e-c+a)+(d-b+a))).val
      rw [show f-c+b-(e-c+a)+(d-b+a) = f-e+d by ring]
    · change face231 (tetra238 b c f) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 0 = face231 (tetra238 (d-b+a) (e-c+a) (f-c+b)) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (1 : Fin 4) ≤ 0) h)
    · change face231 (tetra238 b c f) 1 = face231 (tetra238 d e f) 1
      rw [l,l]
      rfl
    · change face231 (tetra238 a c e) 1 = face231 (tetra238 d e f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 1 = face231 (tetra238 d e f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (2 : Fin 4) ≤ 1) h)
    · change face231 (tetra238 a c e) 2 = face231 (tetra238 b c f) 2
      rw [l,l]
      rfl
    · change face231 (tetra238 a b d) 2 = face231 (tetra238 b c f) 3
      rw [l,l]
      rfl
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 0) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 1) h)
    · exact False.elim ((by decide : ¬ (3 : Fin 4) ≤ 2) h)
    · change face231 (tetra238 a b d) 3 = face231 (tetra238 a c e) 3
      rw [l,l]
      rfl
  obtain ⟨q,r⟩ := selectedV7238Horn (X := U) (o := O) (n := 1) (fun i => w i.succ) (by
    intro i
    fin_cases i <;> exact selectedV7238Vertex _ _ _)
    (fun i j h => seam i.succ j.succ (Nat.succ_le_succ h))
  have k : A (face231 q 0) = A (w 0) := by
    apply selectedV7238Same _ _ _ (selectedV7238Vertex _ _ _)
    intro j
    have l : face231 (face231 q j.succ) 0 = face231 (face231 q 0) j :=
      ContinuousMap.ext (fun y => congrArg q (selectedV7228Square 0 j (Fin.zero_le j) y))
    rw [← l,r]
    exact seam 0 j (Fin.zero_le j)
  have y : M (dFour235 U (B q)) = 0 := (QuotientAddGroup.eq_zero_iff _).mpr ⟨B q,rfl⟩
  have p : dFour235 U (B q) = B (face231 q 0) + B (face231 q 2) + B (face231 q 4) -
      (B (face231 q 1) + B (face231 q 3)) := by rw [dFour235,selectedV7231Basis]
  rw [p,map_sub,map_add,map_add,map_add] at y
  change A (face231 q 0) + A (face231 q (Fin.succ 1)) + A (face231 q (Fin.succ 3)) -
    (A (face231 q (Fin.succ 0)) + A (face231 q (Fin.succ 2))) = 0 at y
  rw [k,r,r,r,r] at y
  exact sub_eq_zero.mp y

def tag238 (s : Sim231 U 2) := num238 (red231 (X := U) O s)
def stage238 (s : Sim231 U 2) :=
  (selectedV7238Hom (red231 (X := U) O s) (tile238 (tag238 s))
    (selectedV7238Tile _).symm).choose

theorem selectedV7238Stage (s : Sim231 U 2) :
    (∀ y, stage238 s (0,y) = normal231 (X := U) O s y) ∧
    (∀ y, stage238 s (1,y) = (tile238 (tag238 s)).val y) ∧
    ∀ i u y, stage238 s (u,face228 i y) = O :=
  (selectedV7238Hom (red231 (X := U) O s) (tile238 (tag238 s))
    (selectedV7238Tile _).symm).choose_spec

def cost238 (s : Sim231 U 2) : Raw237 U :=
  M (prism231 (X := U) (F231 (X := U) O s)) + M (prism231 (X := U) (stage238 s))

theorem selectedV7238Reduce (s : Sim231 U 3) :
    let x := fun i => tag238 (face231 s i)
    x 0 = x 1 - x 2 + x 3 ∧
      A s = val238 (x 3) (x 2) (x 1) -
        (cost238 (face231 s 0) + cost238 (face231 s 2) -
          (cost238 (face231 s 3) + cost238 (face231 s 1))) := by
  intro x
  obtain ⟨H,l,r⟩ := selectedV7234First (X := U) O s
  have e (i : Fin 4) : face231 (end234 H) i = normal231 (X := U) O (face231 s i) :=
    ContinuousMap.ext fun y => r i 1 y
  have a (i : Fin 4) : reduced231 (X := U) O (face231 (end234 H) i) := by
    rw [e]
    exact selectedV7231Reduced _ _
  have p (i : Fin 4) : piece232 (end234 H) a i = red231 (X := U) O (face231 s i) :=
    Subtype.ext (e i)
  have d := congrArg coord233 (selectedV7232Tetra (end234 H) a)
  rw [map_add,map_add,p,p,p,p] at d
  change x 0 + x 2 = x 3 + x 1 at d
  have b : x 0 = x 1 - x 2 + x 3 := by omega
  refine ⟨b,?_⟩
  obtain ⟨G,g,k⟩ := selectedV7231Extend (end234 H) (fun i => stage238 (face231 s i))
    (fun i y => ((selectedV7238Stage _).1 y).trans (DFunLike.congr_fun (e i).symm y))
    (fun i j _ t y => ((selectedV7238Stage _).2.2 i t y).trans
      ((selectedV7238Stage _).2.2 j t y).symm)
  have m (i : Fin 4) : face231 (end234 G) i = (tile238 (x i)).val :=
    ContinuousMap.ext fun y => (k i 1 y).trans ((selectedV7238Stage _).2.1 y)
  have u : A (end234 G) = val238 (x 3) (x 2) (x 1) := by
    apply selectedV7238Same _ _ _ (selectedV7238Vertex _ _ _)
    intro i
    rw [m,tetra238,(selectedV7238Tetra _ _ _).choose_spec]
    have w : x i = labels238 (x 3) (x 2) (x 1) i := by
      fin_cases i
      · exact b
      all_goals rfl
    rw [w]
  have w (i : Fin 4) : wall235 H i = F231 (X := U) O (face231 s i) :=
    ContinuousMap.ext fun y => r i y.1 y.2
  have v (i : Fin 4) : wall235 G i = stage238 (face231 s i) :=
    ContinuousMap.ext fun y => k i y.1 y.2
  rw [selectedV7238Prism s (end234 H) H l (fun _ => rfl),
    selectedV7238Prism (end234 H) (end234 G) G g (fun _ => rfl),u]
  simp only [w,v,map_sub,map_add,cost238]
  abel

theorem selectedV7238Exact :
    ∃ l : C233 2 →+ Raw237 U, M = l.comp (dThree231 U) := by
  obtain ⟨u,h⟩ := selectedV7238Potential val238 selectedV7238Law
  refine ⟨extend231 (X := U) (fun s => u (tag238 s) - cost238 s),?_⟩
  apply selectedV7231Ext
  intro s
  obtain ⟨a,b⟩ := selectedV7238Reduce s
  rw [AddMonoidHom.comp_apply,dThree231,selectedV7231Basis,map_sub,map_add,map_add,
    selectedV7231Basis,selectedV7231Basis,selectedV7231Basis,selectedV7231Basis]
  change A s = _
  rw [b,h,← a]
  abel

theorem selectedV7238Up (c : C233 3) (h : dThree231 U c = 0) :
    ∃ b : C233 4, dFour235 U b = c := by
  obtain ⟨l,e⟩ := selectedV7238Exact
  have k : M c = 0 := by rw [e,AddMonoidHom.comp_apply,h,map_zero]
  exact (QuotientAddGroup.eq_zero_iff _).mp k

section Descent
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "J" => (fun i : ℕ => Sim231 U i)

def pick238 (s : Sim231 X₀ n) : J n := (selectedV7212TotalLift s).choose
def lift238 (n : ℕ) : Ch231 X₀ n →+ C233 n :=
  extend231 (X := X₀) fun s => B (pick238 s)

theorem selectedV7238Pick (s : Sim231 X₀ n) : down230.comp (pick238 s) = s :=
  ContinuousMap.ext (selectedV7212TotalLift s).choose_spec

theorem selectedV7238Lift (c : Ch231 X₀ n) : dn n (lift238 n c) = c := by
  have e : (dn n).comp (lift238 n) = AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,lift238,selectedV7231Basis,push236,selectedV7231Basis,
      selectedV7238Pick,AddMonoidHom.id_apply]
  exact DFunLike.congr_fun e c

theorem selectedV7238Sheet (s t : J n) (h : down230.comp s = down230.comp t) :
    s = t ∨ s = deck233.hom.comp t := by
  have e (u v : J n) (a : down230.comp u = down230.comp v)
      (b : (code230 u).2 = (code230 v).2) : u = v := by
    have k : (code230 u).1 = (code230 v).1 := by
      unfold code230 KUOS.Architecture.QiC60KanV7227.project227
      simp only [a]
    exact (selectedV7230Decode u).symm.trans (by rw [k,b,selectedV7230Decode])
  by_cases a : (code230 s).2 = (code230 t).2
  · exact Or.inl (e s t h a)
  right
  apply e s (deck233.hom.comp t) h
  have k : (code230 (deck233.hom.comp t)).2 = !(code230 t).2 :=
    selectedV7212Flip (over209 (t (V 0)))
  rw [k]
  revert a
  cases (code230 s).2 <;> cases (code230 t).2 <;> decide

theorem selectedV7238Norm (c : C233 n) (h : dn n c = 0) : c + swap233 n c = 0 := by
  let N := AddMonoidHom.id (C233 n) + swap233 n
  have e : N.comp ((lift238 n).comp (dn n)) = N := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,lift238,push236,selectedV7231Basis]
    rcases selectedV7238Sheet (pick238 (down230.comp s)) s (selectedV7238Pick _) with k|k
    · rw [k]
    rw [k]
    have r : B (deck233.hom.comp s) = swap233 n (B s) := by rw [swap233,selectedV7231Basis]
    rw [r]
    change swap233 n (B s) + swap233 n (swap233 n (B s)) = B s + swap233 n (B s)
    rw [selectedV7235Swap,add_comm]
  have k := DFunLike.congr_fun e c
  rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,h,map_zero,map_zero] at k
  exact k.symm

def half238 (n : ℕ) : C233 n →+ C233 n :=
  extend231 (X := U) fun s => if (code230 s).2 then B s else 0

theorem selectedV7238Half (c : C233 n) :
    half238 n (swap233 n c) = swap233 n c - swap233 n (half238 n c) := by
  have e : (half238 n).comp (swap233 n) = swap233 n - (swap233 n).comp (half238 n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,half238,swap233,selectedV7231Basis]
    have k : (code230 (deck233.hom.comp s)).2 = !(code230 s).2 :=
      selectedV7212Flip (over209 (s (V 0)))
    rw [k]
    cases (code230 s).2 <;> simp [selectedV7231Basis]
  exact DFunLike.congr_fun e c

theorem selectedV7238Anti (c : C233 n) (h : dn n c = 0) :
    ∃ x : Tw233 n, transfer234 n x = c := by
  have k : swap233 n c = -c := by rw [eq_neg_iff_add_eq_zero,add_comm,selectedV7238Norm _ h]
  have e := selectedV7238Half c
  rw [k,map_neg] at e
  refine ⟨proj233 n (half238 n c),?_⟩
  change half238 n c - swap233 n (half238 n c) = c
  calc
    _ = -(-half238 n c) - swap233 n (half238 n c) := by rw [neg_neg]
    _ = c := by rw [e]; abel

theorem selectedV7238Faithful (x : Tw233 n) (h : transfer234 n x = 0) : x = 0 := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 n) x
  change c - swap233 n c = 0 at h
  have b := selectedV7238Half c
  have e := sub_eq_zero.mp h
  rw [← e] at b
  apply (QuotientAddGroup.eq_zero_iff _).mpr
  refine ⟨half238 n c,?_⟩
  change half238 n c + swap233 n (half238 n c) = c
  exact sub_eq_iff_eq_add.mp b.symm |>.symm

theorem selectedV7238Vanish (x : Tw233 n) : dn n (transfer234 n x) = 0 := by
  have e : (dn n).comp (swap233 n) = dn n := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,swap233,push236,selectedV7231Basis]
    rfl
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 n) x
  change dn n (c - swap233 n c) = 0
  rw [map_sub,show dn n (swap233 n c) = dn n c from DFunLike.congr_fun e c,sub_self]

theorem selectedV7238Down (c : Ch231 X₀ 3) (h : dThree231 X₀ c = 0) :
    ∃ b : Ch231 X₀ 4, dFour235 X₀ b = c := by
  let u := lift238 3 c
  have e : (dn 2).comp (dThree231 U) = (dThree231 X₀).comp (dn 3) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,dThree231,map_sub,map_add,selectedV7231Basis]
    rfl
  obtain ⟨x,a⟩ := selectedV7238Anti (dThree231 U u) (by
    change ((dn 2).comp (dThree231 U)) u = 0
    rw [e,AddMonoidHom.comp_apply,show dn 3 u = c from selectedV7238Lift c,h])
  let z : d2tw233.ker := ⟨x,selectedV7238Faithful (d2tw233 x) (by
    rw [d2tw233,← selectedV7234Chain _ selectedV7233Two,a,selectedV7231Complex])⟩
  have k : (QuotientAddGroup.mk z : TwH233) = 0 := by
    apply selectedV7235IndexOne.1
    rw [map_zero]
    change (QuotientAddGroup.mk (back234 z) : H231 U) = 0
    exact (QuotientAddGroup.eq_zero_iff _).mpr ⟨u,a.symm⟩
  obtain ⟨w,r⟩ := (QuotientAddGroup.eq_zero_iff _).mp k
  change descend233 (dThree231 U) selectedV7233Three w = x at r
  obtain ⟨b,hb⟩ := selectedV7238Up (u - transfer234 3 w) (by
    rw [map_sub,selectedV7234Chain _ selectedV7233Three,r,a,sub_self])
  refine ⟨dn 4 b,?_⟩
  rw [selectedV7236Push,hb,map_sub,selectedV7238Vanish,sub_zero]
  exact selectedV7238Lift c
end Descent

theorem selectedV7238Third (Y : TopCat.{0})
    (h : ∀ c : Ch231 Y 3, dThree231 Y c = 0 → ∃ b : Ch231 Y 4, dFour235 Y b = c) :
    Subsingleton (functor235.obj Y) := by
  have k (x : H235 Y) : x = 0 := by
    obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (B235 Y) x
    exact (QuotientAddGroup.eq_zero_iff _).mpr (h c.val c.property)
  constructor
  intro x y
  obtain ⟨a,rfl⟩ := (comparison235 Y).surjective x
  obtain ⟨b,rfl⟩ := (comparison235 Y).surjective y
  rw [k a,k b]

theorem selectedV7238Integral :
    Subsingleton (functor235.obj U) ∧ Subsingleton (functor235.obj X₀) :=
  ⟨selectedV7238Third U selectedV7238Up,selectedV7238Third X₀ selectedV7238Down⟩

open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
section Invariant

theorem selectedV7238Dichotomy (x : H3₇) : x = 0 ∨ x = postnikov207 := by
  have e : ∀ y : ZMod 2, y = 0 ∨ y = 1 := by decide
  rcases e (classify207 x) with h|h
  · exact Or.inl (classify207.injective (h.trans (map_zero _).symm))
  exact Or.inr (classify207.injective (h.trans
    (show classify207 postnikov207 = 1 from selectedV7207One).symm))

def residue238 : TwH233 →+ H3₇ where
  toFun x := twisted235 x • postnikov207
  map_zero' := by rw [map_zero,zero_smul]
  map_add' x y := by rw [map_add,add_zsmul]

theorem selectedV7238Odd : residue238 (twisted235.symm 1) = postnikov207 := by
  change twisted235 (twisted235.symm 1) • postnikov207 = _
  rw [AddEquiv.apply_symm_apply,one_zsmul]

theorem selectedV7238Surjective : Function.Surjective residue238 := by
  intro x
  rcases selectedV7238Dichotomy x with rfl|rfl
  · exact ⟨0,map_zero _⟩
  exact ⟨_,selectedV7238Odd⟩

theorem selectedV7238Period (x : TwH233) :
    residue238 x = 0 ↔ x ∈ localHur233.range := by
  rw [selectedV7236Even]
  have e (k : ℤ) : (2*k) • postnikov207 = 0 := by
    rw [two_mul,add_zsmul,← zsmul_add,selectedV7207Order.2,smul_zero]
  change twisted235 x • postnikov207 = 0 ↔ _
  constructor
  · intro h
    let k := twisted235 x / 2
    have a : twisted235 x = 2*k ∨ twisted235 x = 2*k+1 := by unfold k; omega
    rcases a with a|a
    · exact ⟨k,a⟩
    rw [a,add_zsmul,e,zero_add,one_zsmul] at h
    exact (selectedV7207Order.1 h).elim
  rintro ⟨k,h⟩
  rw [h,e]

theorem selectedV7238Ker : residue238.ker = localHur233.range := by
  ext x
  exact selectedV7238Period x

def parity238 : (TwH233 ⧸ residue238.ker) ≃+ H3₇ :=
  QuotientAddGroup.quotientKerEquivOfSurjective residue238 selectedV7238Surjective

theorem selectedV7238Obstruction (s : Bool → ℤ) (t : Bool → Bool → ℤ × ℤ) (a : law207 s t)
    (b : Bool → Bool → ℝ) (h : ∀ x y, (b x y : AddCircle (1:ℝ)) = rot210 x y) :
    ∃! k : cycles207, represents210 b k ∧
      cls207 k = cls207 (characteristic207 s t a) ∧
      cls207 k = residue238 (twisted235.symm 1) := by
  rw [selectedV7207Intrinsic,selectedV7238Odd]
  simp only [and_self]
  exact selectedV7210Bockstein b h

theorem selectedV7238Detect (k : cycles207) (x : TwH233) (e : cls207 k = residue238 x) :
    (∃ b : C2₇,
      ∀ a c d, b a c + b (a*c) d =
      action206 a (b c d) + b a (c*d) + k.val a c d) ↔ x ∈ localHur233.range := by
  rw [selectedV7207NoGlobal,e,selectedV7238Period]
end Invariant

section Model
local notation "Z" => (SSet.toTop.obj K208)
def flip238 : C(Z,Z) := red209.comp (deck233.hom.comp inc209)

theorem selectedV7238Through {Y W : Type} [TopologicalSpace Y] [TopologicalSpace W]
    (f : C(Cover230,W)) (g : C(Y,Cover230)) :
    ContinuousMap.Homotopic ((f.comp inc209).comp (red209.comp g)) (f.comp g) := by
  obtain ⟨H⟩ := selectedV7209CoverModel
  exact ⟨{ toFun := fun z => f (H (z.1,g z.2))
           continuous_toFun := f.continuous.comp (H.continuous.comp
             (continuous_fst.prodMk (g.continuous.comp continuous_snd)))
           map_zero_left := fun y => congrArg f (H.apply_zero (g y))
           map_one_left := fun y => congrArg f (H.apply_one (g y)) }⟩

theorem selectedV7238Equivariant :
    ContinuousMap.Homotopic (flip238.comp red209) (red209.comp deck233.hom) ∧
    ContinuousMap.Homotopic (inc209.comp flip238) (deck233.hom.comp inc209) :=
  ⟨selectedV7238Through (red209.comp deck233.hom) (ContinuousMap.id _),
    selectedV7238Through (ContinuousMap.id _) (deck233.hom.comp inc209)⟩

theorem selectedV7238Square :
    ContinuousMap.Homotopic (flip238.comp flip238) (ContinuousMap.id Z) := by
  have h := selectedV7238Through (red209.comp deck233.hom) (deck233.hom.comp inc209)
  have e : (red209.comp deck233.hom).comp (deck233.hom.comp inc209) = ContinuousMap.id Z := by
    apply ContinuousMap.ext
    intro x
    exact (congrArg red209 (ConcreteCategory.congr_hom selectedV7233Deck (inc209 x))).trans
      (selectedV7209Retract x)
  rw [e] at h
  exact h

def involution238 : ContinuousMap.HomotopyEquiv Z Z where
  toFun := flip238
  invFun := flip238
  left_inv := selectedV7238Square
  right_inv := selectedV7238Square
end Model

section Higher
variable {n : ℕ}

structure Stage238 (o : X) (n : ℕ) where
  move : Sim231 X (n+1) → C(Cylinder231 (n+1),X)
  side : Sim231 X n → I → D n → X
  start : ∀ s y, move s (0,y) = s y
  stop : ∀ s y, move s (1,y) = o
  wall : ∀ s i t y, move s (t,face228 i y) = side (face231 s i) t y
  fixed : ∀ s, s = ContinuousMap.const _ o → ∀ z, move s z = o

def base238 (o : X) [SimplyConnectedSpace X] [Subsingleton (Pi232 o)] : Stage238 o 1 where
  move := tri235 o
  side := side235 o
  start s := (selectedV7235Triangle o s).choose_spec.1
  stop s := (selectedV7235Triangle o s).choose_spec.2.1
  wall s := (selectedV7235Triangle o s).choose_spec.2.2.1
  fixed s := (selectedV7235Triangle o s).choose_spec.2.2.2

variable (P : Stage238 o n)
theorem selectedV7238Extend (s : Sim231 X (n+2)) :
    ∃ H : C(Cylinder231 (n+2),X), (∀ y, H (0,y) = s y) ∧
      (∀ i t y, H (t,face228 i y) = P.move (face231 s i) (t,y)) ∧
      ((∀ i, face231 s i = ContinuousMap.const _ o) → ∀ y, H (1,y) = s y) := by
  by_cases a : ∀ i, face231 s i = ContinuousMap.const _ o
  · refine ⟨⟨fun z => s z.2,s.continuous.comp continuous_snd⟩,fun _ => rfl,?_,fun _ _ => rfl⟩
    intro i t y
    exact (DFunLike.congr_fun (a i) y).trans (P.fixed _ (a i) _).symm
  have e (i j : Fin (n+2)) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,l,r⟩ := selectedV7231Extend s (fun i => P.move (face231 s i))
    (fun i => P.start _) (by
      intro i j h t y
      rw [P.wall,P.wall,e i j h])
  exact ⟨H,l,r,fun b => (a b).elim⟩

def norm238 (s : Sim231 X (n+2)) : reduced236 o (n+1) :=
  ⟨end234 (selectedV7238Extend P s).choose,fun i => ContinuousMap.ext fun y =>
    ((selectedV7238Extend P s).choose_spec.2.1 i 1 y).trans (P.stop _ y)⟩

theorem selectedV7238Fix (s : reduced236 o (n+1)) : norm238 P s.val = s :=
  Subtype.ext (ContinuousMap.ext ((selectedV7238Extend P s.val).choose_spec.2.2 s.property))

theorem selectedV7238Normalize (s : Sim231 X (n+3)) :
    ∃ q : Sim231 X (n+3), ∀ i, face231 q i = (norm238 P (face231 s i)).val := by
  have e (i j : Fin (n+3)) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,_,r⟩ := selectedV7231Extend s (fun i => (selectedV7238Extend P (face231 s i)).choose)
    (fun i => (selectedV7238Extend P _).choose_spec.1) (by
      intro i j h t y
      rw [(selectedV7238Extend P _).choose_spec.2.1,(selectedV7238Extend P _).choose_spec.2.1,e i j h])
  exact ⟨end234 H,fun i => ContinuousMap.ext fun y => r i 1 y⟩

def point238 (o : X) (n : ℕ) : reduced236 o n := ⟨ContinuousMap.const _ o,fun _ => rfl⟩

def delay238 (s : Sim231 X (n+1)) (t : I) (y : D (n+1)) : X :=
  if t.val ≤ 1/2 then P.move s (clip232 (2*t.val),y) else o

theorem selectedV7238Advance [Subsingleton (HomotopyGroup.Pi (n+2) X o)] (s : Sim231 X (n+2)) :
    ∃ H : C(Cylinder231 (n+2),X), (∀ y, H (0,y) = s y) ∧ (∀ y, H (1,y) = o) ∧
      (∀ i t y, H (t,face228 i y) = delay238 P (face231 s i) t y) ∧
      (s = ContinuousMap.const _ o → ∀ z, H z = o) := by
  by_cases k : s = ContinuousMap.const _ o
  · subst s
    refine ⟨ContinuousMap.const _ o,fun _ => rfl,fun _ => rfl,?_,fun _ _ => rfl⟩
    intro i t y
    unfold delay238
    split
    · exact (P.fixed _ rfl _).symm
    rfl
  let a := (selectedV7238Extend P s).choose
  obtain ⟨b,l,r,e⟩ := (selectedV7237Relative (norm238 P s) (point238 o (n+1))).mp
    (Quotient.exact (s := GenLoop.Homotopic.setoid (Fin (n+2)) o)
      ((inferInstance : Subsingleton (HomotopyGroup.Pi (n+2) X o)).elim (⟦loopN237 (norm238 P s)⟧ : HomotopyGroup.Pi (n+2) X o)
        ⟦loopN237 (point238 o (n+1))⟧))
  let f (z : Cylinder231 (n+2)) := if z.1.val ≤ 1/2 then a (clip232 (2*z.1.val),z.2)
    else b (clip232 (2*z.1.val-1),z.2)
  have c : Continuous f := by
    unfold f
    apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
    · exact (a.continuous.comp ((selectedV7232Clip.comp
        (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
    · exact (b.continuous.comp ((selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const)).prodMk
        continuous_snd)).continuousOn
    intro z h
    change z.1.val = 1/2 at h
    rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,l]
    rfl
  refine ⟨⟨f,c⟩,?_,?_,?_,fun u => (k u).elim⟩
  · intro y
    change f (0,y) = _
    simp only [f,show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2)]
    exact (selectedV7238Extend P s).choose_spec.1 _
  · intro y
    change f (1,y) = _
    simp only [f,show (1:I).val = 1 by rfl,if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),
      show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,r]
    rfl
  intro i t y
  change f (t,face228 i y) = _
  dsimp only [f,delay238]
  split
  · exact (selectedV7238Extend P s).choose_spec.2.1 _ _ _
  exact e _ _ _


def step238 [Subsingleton (HomotopyGroup.Pi (n+2) X o)] : Stage238 o (n+1) where
  move s := (selectedV7238Advance P s).choose
  side := delay238 P
  start s := (selectedV7238Advance P s).choose_spec.1
  stop s := (selectedV7238Advance P s).choose_spec.2.1
  wall s := (selectedV7238Advance P s).choose_spec.2.2.1
  fixed s := (selectedV7238Advance P s).choose_spec.2.2.2

theorem selectedV7238Stages (o : X) [SimplyConnectedSpace X] (m : ℕ)
    (h : ∀ i : ℕ, i ≤ m → Subsingleton (HomotopyGroup.Pi (i+2) X o)) :
    Nonempty (Stage238 o (m+1)) := by
  induction m with
  | zero =>
    letI : Subsingleton (Pi232 o) := ⟨fun x y => Additive.toMul.injective ((h 0 le_rfl).elim x.toMul y.toMul)⟩
    exact ⟨base238 o⟩
  | succ m ih =>
    obtain ⟨Q⟩ := ih (fun i hi => h i (by omega))
    letI := h (m+1) le_rfl
    exact ⟨step238 Q⟩

abbrev Group238 (o : X) (n : ℕ) := Additive (HomotopyGroup.Pi (n+2) X o)
def deg238 (s : reduced236 o (n+1)) : Group238 o n := Additive.ofMul ⟦loopN237 s⟧

theorem selectedV7238Onto (o : X) (n : ℕ) : Function.Surjective (deg238 (o := o) (n := n)) := by
  intro u
  obtain ⟨p,h⟩ := Quotient.exists_rep u.toMul
  obtain ⟨s,rfl⟩ := (selectedV7237Bijection o (n+1)).2 p
  exact ⟨s,congrArg Additive.ofMul h⟩

theorem selectedV7238Zero : deg238 (point238 o (n+1)) = 0 := by rfl

def Alt238 (o : X) (n : ℕ) := ∀ (s : Sim231 X (n+3)) (f : Fin (n+4) → reduced236 o (n+1)),
  (∀ i, (f i).val = face231 s i) → ∑ i : Fin (n+4), (-1:ℤ)^i.val • deg238 (f i) = 0

theorem selectedV7238Closed (a : Alt238 o n) (s : Sim231 X (n+3)) :
    ∑ i : Fin (n+4), (-1:ℤ)^i.val • deg238 (norm238 P (face231 s i)) = 0 := by
  obtain ⟨q,h⟩ := selectedV7238Normalize P s
  exact a q _ (fun i => (h i).symm)

include P in
theorem selectedV7238Inverse (a : Alt238 o n) :
    ∃ g : H236 X (n+1) →+ Group238 o n, Function.Surjective g ∧
      ∀ s : reduced236 o (n+1), g (cl236 s) = deg238 s := by
  let L := extend231 (fun s => deg238 (norm238 P s))
  have kill : L.comp (boundary236 X (n+2)) = 0 := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
      L,AddMonoidHom.zero_apply]
    exact selectedV7238Closed P a s
  let g : H236 X (n+1) →+ Group238 o n := QuotientAddGroup.lift (Bd236 X (n+1))
    (L.comp (Cy236 X (n+1)).subtype) (by
      intro z hz
      obtain ⟨c,e⟩ := hz
      change boundary236 X (n+2) c = z.val at e
      change L z.val = 0
      rw [← e]
      exact DFunLike.congr_fun kill c)
  have rep (s : reduced236 o (n+1)) : g (cl236 s) = deg238 s := by
    change L (delta236 o s.val) = _
    have k := selectedV7238Fix P (point238 o (n+1))
    change norm238 P (ContinuousMap.const _ o) = _ at k
    dsimp only [L]
    rw [delta236,map_sub,selectedV7231Basis,selectedV7231Basis,selectedV7238Fix,k,selectedV7238Zero,sub_zero]
  refine ⟨g,?_,rep⟩
  intro u
  obtain ⟨s,rfl⟩ := selectedV7238Onto o n u
  exact ⟨_,rep s⟩

theorem selectedV7238Tip (s : reduced236 o (n+1)) : s.val (V 0) = o := by
  have h : s.val (Face 1 (V 0)) = o := DFunLike.congr_fun (s.property 1) (V 0)
  rw [selectedV7128Vertex] at h
  exact h

theorem selectedV7238Rel (s t : reduced236 o (n+1)) (h : deg238 s = deg238 t) :
    ∃ H : C(Cylinder231 (n+2),X), (∀ y, H (0,y) = s.val y) ∧
      (∀ y, H (1,y) = t.val y) ∧ ∀ i u y, H (u,face228 i y) = o := by
  apply (selectedV7237Relative s t).mp
  exact Quotient.exact (s := GenLoop.Homotopic.setoid (Fin (n+2)) o) (congrArg Additive.toMul h)

theorem selectedV7238Fill (a : Alt238 o n) (f : Fin (n+4) → reduced236 o (n+1))
    (z : ∑ i : Fin (n+4), (-1:ℤ)^i.val • deg238 (f i) = 0) :
    ∃ q : Sim231 X (n+3), ∀ i, (f i).val = face231 q i := by
  obtain ⟨q,e⟩ := selectedV7238Horn (o := o) (n := n) (fun i => (f i.succ).val)
    (fun i => selectedV7238Tip _) (by
      intro i j _
      exact ((f j.succ.succ).property i.succ).trans ((f i.castSucc.succ).property j.succ).symm)
  have w (i : Fin (n+4)) : ∀ j, face231 (face231 q i) j = ContinuousMap.const _ o := by
    cases i using Fin.cases with
    | zero =>
      intro j
      have l : face231 (face231 q j.succ) 0 = face231 (face231 q 0) j :=
        ContinuousMap.ext (fun y => congrArg q (selectedV7228Square 0 j (Fin.zero_le j) y))
      rw [← l,e]
      exact (f j.succ).property 0
    | succ j => rw [e]; exact (f j.succ).property
  let g (i : Fin (n+4)) : reduced236 o (n+1) := ⟨face231 q i,w i⟩
  have k (i : Fin (n+3)) : g i.succ = f i.succ := Subtype.ext (e i)
  have b (i : Fin (n+4)) : deg238 (g i) = deg238 (f i) := by
    cases i using Fin.cases with
    | succ j => rw [k]
    | zero =>
      have h := a q g (fun _ => rfl)
      rw [Fin.sum_univ_succ] at h z
      simp only [k,Fin.val_zero,pow_zero,one_smul] at h z
      exact add_right_cancel (h.trans z.symm)
  choose F l r d using fun i => selectedV7238Rel (g i) (f i) (b i)
  obtain ⟨H,_,u⟩ := selectedV7231Extend q F (fun i => l i)
    (fun i j _ t y => (d j.succ i t y).trans (d i.castSucc j t y).symm)
  exact ⟨end234 H,fun i => ContinuousMap.ext fun y => ((u i 1 y).trans (r i y)).symm⟩

def four238 (s t r : reduced236 o (n+1)) : Fin (n+4) → reduced236 o (n+1) :=
  Fin.cons r (Fin.cons s (Fin.cons (point238 o (n+1)) (Fin.cons t (fun _ => point238 o (n+1)))))

theorem selectedV7238Sum {G : Type} [AddCommGroup G] (d : reduced236 o (n+1) → G)
    (h : d (point238 o (n+1)) = 0) (s t r : reduced236 o (n+1)) :
    (∑ i : Fin (n+4), (-1:ℤ)^i.val • d (four238 s t r i)) = 0 ↔ d r = d s + d t := by
  rw [Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ,Fin.sum_univ_succ]
  simp only [four238,Fin.cons_zero,Fin.cons_succ,h,smul_zero,Finset.sum_const_zero,
    Fin.val_zero,Fin.val_succ,pow_succ,pow_zero,one_mul,neg_mul,neg_neg,one_smul,neg_smul,add_zero,zero_add]
  constructor
  · intro e
    calc
      d r = (d r + (-d s + -d t)) + (d s + d t) := by abel
      _ = _ := by rw [e,zero_add]
  intro e
  rw [e]
  abel

theorem selectedV7238Point : cl236 (point238 o n) = 0 := by
  have h : cell236 (point238 o n) = 0 := by
    apply Subtype.ext
    exact sub_self _
  rw [cl236,h]
  rfl

theorem selectedV7238Join (a : Alt238 o n) (s t r : reduced236 o (n+1))
    (e : deg238 r = deg238 s + deg238 t) : cl236 r = cl236 s + cl236 t := by
  obtain ⟨q,h⟩ := selectedV7238Fill a (four238 s t r) ((selectedV7238Sum deg238 selectedV7238Zero s t r).mpr e)
  exact (selectedV7238Sum cl236 selectedV7238Point s t r).mp (selectedV7236Faces q _ h)

theorem selectedV7238Iso (a : Alt238 o n)
    (sweep : ∀ z : Cy236 X (n+1), ∃ c : Ch231 X (n+3),
      boundary236 X (n+2) c = (extend231 (fun s => cell236 (norm238 P s)) z.val).val - z.val) :
    ∃ e : Group238 o n ≃+ (functor236 (n+1)).obj X,
      ∀ s, e (deg238 s) = comparison236 (n+1) X (cl236 s) := by
  refine selectedV7236Criterion deg238 (selectedV7238Onto o n) ?_ (selectedV7238Join a)
    (norm238 P) (selectedV7238Fix P) ?_ (selectedV7238Closed P a) sweep
  · intro s t h
    have e := selectedV7238Join a t (point238 o (n+1)) s (by rw [selectedV7238Zero,add_zero,h])
    rwa [selectedV7238Point,add_zero] at e
  change deg238 (norm238 P (point238 o (n+1)).val) = 0
  rw [selectedV7238Fix,selectedV7238Zero]
end Higher

#print axioms selectedV7238Step
#print axioms selectedV7238Split
#print axioms selectedV7238Potential
#print axioms selectedV7238Horn
#print axioms selectedV7238Prism
#print axioms selectedV7238Same
#print axioms selectedV7238Tile
#print axioms selectedV7238Hom
#print axioms selectedV7238Replace
#print axioms selectedV7238Tetra
#print axioms selectedV7238Vertex
#print axioms selectedV7238Law
#print axioms selectedV7238Stage
#print axioms selectedV7238Reduce
#print axioms selectedV7238Exact
#print axioms selectedV7238Up
#print axioms selectedV7238Pick
#print axioms selectedV7238Lift
#print axioms selectedV7238Sheet
#print axioms selectedV7238Norm
#print axioms selectedV7238Half
#print axioms selectedV7238Anti
#print axioms selectedV7238Faithful
#print axioms selectedV7238Vanish
#print axioms selectedV7238Down
#print axioms selectedV7238Third
#print axioms selectedV7238Integral
#print axioms selectedV7238Dichotomy
#print axioms selectedV7238Odd
#print axioms selectedV7238Surjective
#print axioms selectedV7238Period
#print axioms selectedV7238Ker
#print axioms selectedV7238Obstruction
#print axioms selectedV7238Detect
#print axioms selectedV7238Through
#print axioms selectedV7238Equivariant
#print axioms selectedV7238Square
#print axioms selectedV7238Extend
#print axioms selectedV7238Fix
#print axioms selectedV7238Normalize
#print axioms selectedV7238Advance
#print axioms selectedV7238Stages
#print axioms selectedV7238Onto
#print axioms selectedV7238Zero
#print axioms selectedV7238Closed
#print axioms selectedV7238Inverse
#print axioms selectedV7238Tip
#print axioms selectedV7238Rel
#print axioms selectedV7238Fill
#print axioms selectedV7238Sum
#print axioms selectedV7238Point
#print axioms selectedV7238Join
#print axioms selectedV7238Iso
end
end KUOS.Architecture.QiC60KanV7238
