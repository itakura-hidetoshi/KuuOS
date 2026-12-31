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
    fin_cases i <;> fin_cases j <;> norm_num [w,l,labels238] at h ⊢ <;> ring_nf
  obtain ⟨q,r⟩ := selectedV7238Horn (X := U) (o := O) (n := 1) (fun i => w i.succ) (by
    intro i
    fin_cases i <;> exact selectedV7238Vertex _ _ _)
    (fun i j h => seam i.succ j.succ (Fin.succ_le_succ h))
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
    rw [AddMonoidHom.comp_apply,lift238,selectedV7231Basis,push236,selectedV7231Basis,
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
  apply e _ _ h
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
    have r : B (deck233.hom.comp s) = swap233 n (B s) := (selectedV7231Basis _ _).symm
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
    rw [← selectedV7234Chain _ selectedV7233Two,a,selectedV7231Complex])⟩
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
end
end KUOS.Architecture.QiC60KanV7238
