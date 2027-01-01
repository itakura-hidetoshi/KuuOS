import KUOS.Architecture.QiC60KanV7_241

/-! Integral powers and descent on the universal cover.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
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


abbrev Mat242 := ℕ → ℕ → ℤ
abbrev Row242 := ℕ → ℤ
abbrev Bi242 (G : Type) := Mat242 → Mat242 → G
variable {G : Type} [AddCommGroup G] {p q : ℕ}
def skip242 (i j : ℕ) := if j < i then j else j+1
def res242 (i : ℕ) (a : Mat242) : Mat242 := fun j k => a (skip242 i j) (skip242 i k)
def hor242 (i : ℕ) (r : Mat242) : Mat242 := fun j k => r j (skip242 i k)
def ver242 (i : ℕ) (r : Mat242) : Mat242 := fun j => r (skip242 i j)
def ins242 (x : Row242) (r : Mat242) : Mat242
  | 0 => x
  | i+1 => r i

def alt242 (m : ℕ) (f : ℕ → G) := ∑ i : Fin m, (-1 : ℤ)^i.val • f i.val
theorem selectedV7242Next (m : ℕ) (f : ℕ → G) :
    alt242 (m+1) f = f 0 - alt242 m (fun i => f (i+1)) := by
  unfold alt242
  rw [Fin.sum_univ_succ]
  simp [pow_succ,sub_eq_add_neg,Finset.sum_neg_distrib]

theorem selectedV7242Eq (m : ℕ) {f g : ℕ → G} (h : ∀ i, i < m → f i = g i) :
    alt242 m f = alt242 m g := Finset.sum_congr rfl fun i _ => by rw [h i i.isLt]

theorem selectedV7242Cancel (m : ℕ) (f : ℕ → ℕ → G)
    (h : ∀ i j, i ≤ j → f (j+1) i = f i j) :
    alt242 (m+1) (fun i => alt242 m (f i)) = 0 := by
  induction m generalizing f with
  | zero => simp [alt242]
  | succ m ih =>
    rw [selectedV7242Next]
    have a := ih (fun i j => f (i+1) (j+1)) (fun i j e => h _ _ (Nat.succ_le_succ e))
    have b (i : ℕ) : alt242 (m+1) (f (i+1)) =
        f 0 i - alt242 m (fun j => f (i+1) (j+1)) := by
      rw [selectedV7242Next,h 0 i (Nat.zero_le _)]
    simp only [b]
    simp only [alt242,smul_sub,Finset.sum_sub_distrib] at a ⊢
    rw [a,sub_zero,sub_self]

def dh242 (p : ℕ) (F : Bi242 G) : Bi242 G := fun a r =>
  alt242 (p+1) fun i => F (res242 i a) (hor242 i r)
def dv242 (q : ℕ) (F : Bi242 G) : Bi242 G := fun a r =>
  alt242 (q+1) fun i => F a (ver242 i r)

theorem selectedV7242Skip (i j k : ℕ) (h : i ≤ j) :
    skip242 (j+1) (skip242 i k) = skip242 i (skip242 j k) := by
  unfold skip242; split_ifs <;> omega

theorem selectedV7242HH (p : ℕ) (F : Bi242 G) : dh242 (p+1) (dh242 p F) = 0 := by
  funext a r
  unfold dh242
  apply selectedV7242Cancel (p+1)
    (fun i j => F (res242 j (res242 i a)) (hor242 j (hor242 i r)))
  intro i j e
  simp only [res242,hor242,selectedV7242Skip i j _ e]

theorem selectedV7242VV (q : ℕ) (F : Bi242 G) : dv242 (q+1) (dv242 q F) = 0 := by
  funext a r
  unfold dv242
  apply selectedV7242Cancel (q+1) (fun i j => F a (ver242 j (ver242 i r)))
  intro i j e
  simp only [ver242,selectedV7242Skip i j _ e]

theorem selectedV7242HV (p q : ℕ) (F : Bi242 G) :
    dh242 p (dv242 q F) = dv242 q (dh242 p F) := by
  funext a r
  simp only [dh242,dv242,alt242,Finset.smul_sum,smul_smul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl; intro i _
  apply Finset.sum_congr rfl; intro j _
  rw [mul_comm]; rfl

theorem selectedV7242SubH (p : ℕ) (F H : Bi242 G) :
    dh242 p (F-H) = dh242 p F - dh242 p H := by
  funext a r; simp [dh242,alt242,smul_sub,Finset.sum_sub_distrib]
theorem selectedV7242SubV (q : ℕ) (F H : Bi242 G) :
    dv242 q (F-H) = dv242 q F - dv242 q H := by
  funext a r; simp [dv242,alt242,smul_sub,Finset.sum_sub_distrib]

def good242 (p q : ℕ) (F : Bi242 G) := ∀ (a b r s : Mat242) (u : Row242),
  (∀ i j, i < j → j < p → b i j = a i j + u j - u i) →
  (∀ i j, i < q → j < p → s i j = r i j + u j) → F a r = F b s

theorem selectedV7242H (F : Bi242 G) (h : good242 p q F) :
    good242 (p+1) q (dh242 p F) := by
  intro a b r s u e l
  apply selectedV7242Eq
  intro k _
  apply h _ _ _ _ (fun i => u (skip242 k i))
  · intro i j m n
    apply e <;> unfold skip242 <;> split_ifs <;> omega
  intro i j m n
  apply l _ _ m
  unfold skip242; split <;> omega

theorem selectedV7242V (F : Bi242 G) (h : good242 p q F) :
    good242 p (q+1) (dv242 q F) := by
  intro a b r s u e l
  apply selectedV7242Eq
  intro k _
  apply h _ _ _ _ u e
  intro i j m n
  exact l _ _ (by unfold skip242; split <;> omega) n

theorem selectedV7242Sub {F H : Bi242 G} (f : good242 p q F) (h : good242 p q H) :
    good242 p q (F-H) := fun a b r s u e l => congrArg₂ (· - ·) (f a b r s u e l) (h a b r s u e l)

def anchor242 (a : Mat242) (j : ℕ) := if j = 0 then 0 else a 0 j
def shift242 (r : Mat242) (k : ℤ) : Mat242 := fun i j => r i j + k
def diff242 (F : Bi242 G) : Bi242 G := fun a r => F a (shift242 r 1) - F a r
def con242 (F : Bi242 G) : Bi242 G := fun a r => F a (ins242 (anchor242 a) r)
def based242 (p q : ℕ) (F : Bi242 G) := ∀ (a b r s : Mat242) (u : Row242), u 0 = 0 →
  (∀ i j, i < j → j < p → b i j = a i j + u j - u i) →
  (∀ i j, i < q → j < p → s i j = r i j + u j) → F a r = F b s

theorem selectedV7242Con (F : Bi242 G) (h : based242 p (q+1) F) :
    based242 p q (con242 F) := by
  intro a b r s u k e l
  apply h _ _ _ _ u k e
  intro i j m n
  cases i with
  | zero =>
    change anchor242 b j = anchor242 a j + u j
    by_cases v : j = 0
    · simp [v,k]
    simp [anchor242,v,e 0 j (by omega) n,k]
  | succ i => exact l i j (by omega) n

theorem selectedV7242Contract (q : ℕ) (F : Bi242 G) (e : dv242 (q+1) F = 0) :
    dv242 q (con242 F) = F := by
  funext a r
  have h := congrFun (congrFun e a) (ins242 (anchor242 a) r)
  change alt242 (q+1+1) _ = 0 at h
  rw [selectedV7242Next] at h
  have l (i : ℕ) : ver242 (i+1) (ins242 (anchor242 a) r) =
      ins242 (anchor242 a) (ver242 i r) := by
    funext j
    cases j with
    | zero => rfl
    | succ j =>
                change ins242 (anchor242 a) r (skip242 (i+1) (j+1)) = r (skip242 i j)
                rw [show skip242 (i+1) (j+1) = skip242 i j + 1 by unfold skip242; split_ifs <;> omega]; rfl
  have k : ver242 0 (ins242 (anchor242 a) r) = r := by funext i; rfl
  simp only [l,k] at h
  exact (sub_eq_zero.mp h).symm


theorem selectedV7242Base {F : Bi242 G} (h : good242 p q F) :
    based242 p q F := fun a b r s u _ => h a b r s u

theorem selectedV7242Diff {F : Bi242 G} (h : based242 p q F) :
    based242 p q (diff242 F) := by
  intro a b r s u z e l
  unfold diff242
  rw [h a b r s u z e l,h a b (shift242 r 1) (shift242 s 1) u z e (by
    intro i j m n; unfold shift242; rw [l i j m n]; ring)]

theorem selectedV7242VD (q : ℕ) (F : Bi242 G) :
    dv242 q (diff242 F) = diff242 (dv242 q F) := by
  funext a r
  simp only [dv242,alt242,diff242,smul_sub,Finset.sum_sub_distrib]
  rfl

theorem selectedV7242Fixed {F : Bi242 G} (h : good242 p q F) : diff242 F = 0 := by
  funext a r
  exact sub_eq_zero.mpr (h a a r (shift242 r 1) (fun _ => 1)
    (by intros; ring) (by intros; rfl)).symm

theorem selectedV7242Full {F : Bi242 G} (h : based242 p q F) (d : diff242 F = 0) :
    good242 p q F := by
  intro a b r s u e l
  have m (k : ℤ) : F a (shift242 r k) = F a r := by
    let P (x : ℤ) := F a (shift242 r x) = F a r
    have j : P 0 := by simp [P,shift242]
    have c (x : ℤ) : P (x+1) ↔ P x := by
      have y := sub_eq_zero.mp (show F a (shift242 (shift242 r x) 1) - F a (shift242 r x) = 0 from
        congrFun (congrFun d a) (shift242 r x))
      unfold P
      rw [show shift242 r (x+1) = shift242 (shift242 r x) 1 by funext i t; simp [shift242,add_assoc],y]
    change P k
    cases k with
    | ofNat m =>
      induction m with
      | zero => exact j
      | succ m ih => exact (c (Int.ofNat m)).mpr ih
    | negSucc m =>
      induction m with
      | zero => exact (c (-1)).mp (by norm_num; exact j)
      | succ m ih => exact (c (Int.negSucc (m+1))).mp ih
  rw [← m (u 0)]
  apply h _ _ _ _ (fun i => u i - u 0) (sub_self _)
  · intro i j x y; rw [e i j x y]; ring
  intro i j x y; unfold shift242; rw [l i j x y]; ring

def anti242 (F : Bi242 G) : Bi242 G := fun a r =>
  potential238 (fun k _ => F a (shift242 r (k-r 0 0))) (r 0 0)

theorem selectedV7242Anti (F : Bi242 G) : diff242 (anti242 F) = F := by
  funext a r
  have e (k : ℤ) : shift242 (shift242 r 1) (k-shift242 r 1 0 0) = shift242 r (k-r 0 0) := by
    funext i j; unfold shift242; ring
  unfold diff242 anti242
  simp only [e]
  change potential238 _ (r 0 0 + 1) - _ = _
  rw [selectedV7238Step,sub_self,show shift242 r 0 = r by funext i j; simp [shift242]]
  abel

theorem selectedV7242AntiBase {F : Bi242 G} (h : based242 (p+1) (q+1) F) :
    based242 (p+1) (q+1) (anti242 F) := by
  intro a b r s u z e l
  have t : s 0 0 = r 0 0 := by rw [l 0 0 (by omega) (by omega),z,add_zero]
  unfold anti242
  rw [t]
  congr 1
  funext k _
  apply h _ _ _ _ u z e
  intro i j x y
  unfold shift242; rw [l i j x y]; ring

theorem selectedV7242Vertical (F : Bi242 G) (h : good242 (p+1) (q+3) F)
    (c : dv242 (q+3) F = 0) :
    ∃ P : Bi242 G, good242 (p+1) (q+2) P ∧ dv242 (q+2) P = F := by
  let L := con242 F
  have b : based242 (p+1) (q+2) L := selectedV7242Con _ (selectedV7242Base h)
  have a : dv242 (q+2) L = F := selectedV7242Contract _ _ c
  have k : dv242 (q+2) (diff242 L) = 0 := by rw [selectedV7242VD,a,selectedV7242Fixed h]
  let R := anti242 (con242 (diff242 L))
  have r := selectedV7242AntiBase (selectedV7242Con _ (selectedV7242Diff b))
  have e : diff242 R = con242 (diff242 L) := selectedV7242Anti _
  refine ⟨L - dv242 (q+1) R,selectedV7242Full ?_ ?_,?_⟩
  · intro x y u v w z l t
    apply congrArg₂ (· - ·) (b x y u v w z l t)
    apply selectedV7242Eq
    intro i _
    apply r _ _ _ _ w z l
    intro j m f g
    exact t _ _ (by unfold skip242; split <;> omega) g
  · have j : diff242 (dv242 (q+1) R) = diff242 L := by
      rw [← selectedV7242VD,e,selectedV7242Contract _ _ k]
    funext x u
    have m := congrFun (congrFun j x) u
    simp only [diff242,Pi.sub_apply,Pi.zero_apply] at m ⊢
    rw [sub_sub_sub_comm,m,sub_self]
  rw [selectedV7242SubV,selectedV7242VV,a,sub_zero]


def wt242 (g : Mat242 → G) : Bi242 G := fun a r => (r 1 0 - r 0 0) • g a
def lo242 (g : Mat242 → G) : Bi242 G := fun a _ => g a
def simple242 (p : ℕ) (g : Mat242 → G) := good242 p 0 (lo242 g)

theorem selectedV7242One (F : Bi242 G) (b : based242 p 1 F) (z : dv242 1 F = 0) :
    ∀ a r, F a r = F a 0 := by
  intro a r
  rw [← selectedV7242Contract 0 F z]
  have h := selectedV7242Con _ b
  unfold dv242
  apply selectedV7242Eq
  intro i _
  apply h _ _ _ _ (fun _ => 0) rfl (by intros; ring)
  intros; omega

theorem selectedV7242Two (F : Bi242 G) (h : good242 (p+1) 2 F) (c : dv242 2 F = 0) :
    ∃ (P : Bi242 G) (g : Mat242 → G), good242 (p+1) 1 P ∧ simple242 (p+1) g ∧
      F = dv242 1 P + wt242 g := by
  let L := con242 F
  have b : based242 (p+1) 1 L := selectedV7242Con _ (selectedV7242Base h)
  have a : dv242 1 L = F := selectedV7242Contract _ _ c
  have k : dv242 1 (diff242 L) = 0 := by rw [selectedV7242VD,a,selectedV7242Fixed h]
  let g := fun x => diff242 L x 0
  have t (x r) : diff242 L x r = g x := selectedV7242One _ (selectedV7242Diff b) k x r
  have j : simple242 (p+1) g := by
    intro x y r s u e _
    change diff242 L x 0 = g y
    rw [← t y (fun _ i => u i - u 0)]
    apply selectedV7242Diff b _ _ _ _ (fun i => u i - u 0) (sub_self _)
    · intro i j m n; rw [e i j m n]; ring
    intros; simp
  let R : Bi242 G := fun x r => r 0 0 • g x
  refine ⟨L-R,g,selectedV7242Full ?_ ?_,j,?_⟩
  · intro x y r s u z e l
    have m : g x = g y := j x y r s u e (by intros; omega)
    have n : s 0 0 = r 0 0 := by rw [l 0 0 (by decide) (by omega),z,add_zero]
    exact congrArg₂ (· - ·) (b x y r s u z e l) (by unfold R; rw [n,m])
  · funext x r
    change (L x (shift242 r 1) - (r 0 0+1) • g x) - (L x r - r 0 0 • g x) = 0
    rw [sub_sub_sub_comm,add_smul,one_zsmul,show L x (shift242 r 1)-L x r = g x from t x r]
    abel
  have m : dv242 1 R = wt242 g := by
    funext x r
    simp [dv242,selectedV7242Next,show ∀ f : ℕ → G, alt242 0 f = 0 by simp [alt242],
      R,wt242,ver242,skip242,sub_smul]
  rw [selectedV7242SubV,a,m,sub_add_cancel]

theorem selectedV7242One' (F : Bi242 G) (h : good242 p 1 F) (z : dv242 1 F = 0) :
    ∃ f, simple242 p f ∧ F = lo242 f := by
  refine ⟨fun a => F a 0,?_,funext fun a => funext fun r => selectedV7242One _ (selectedV7242Base h) z a r⟩
  intro a b r s u e _
  change F a 0 = F b 0
  rw [← selectedV7242One F (selectedV7242Base h) z b (fun _ => u)]
  exact h _ _ _ _ u e (by intros; simp)

theorem selectedV7242Detect (F : Bi242 G) (h : good242 (p+1) 1 F)
    (g : Mat242 → G) (e : dv242 1 F = wt242 g) : g = 0 := by
  let r : Mat242 := fun i _ => i
  funext a
  have m := congrFun (congrFun e a) r
  have k : F a (ver242 0 r) = F a (ver242 1 r) := by
    apply h _ _ _ _ (fun _ => -1) (by intros; ring)
    intro i j l _
    have u : i = 0 := by omega
    subst i; norm_num [ver242,r,skip242]
  change alt242 (1+1) _ = _ at m
  rw [selectedV7242Next,selectedV7242Next,k] at m
  simpa [alt242,wt242,r] using m.symm


def tower242 : ℕ → ℕ → Bi242 G → Prop
  | 0, _, F => F = 0
  | p+1,q,F => good242 (p+1) q F ∧
    ∃ T, tower242 p (q+1) T ∧ dv242 q F = dh242 p T

theorem selectedV7242Clear (p q : ℕ) (F : Bi242 G)
    (t : tower242 p (q+3) F) :
    ∃ P, good242 p (q+2) P ∧ dh242 p F = dv242 (q+2) (dh242 p P) := by
  induction p generalizing q F with
  | zero =>
    rw [tower242] at t
    subst F
    refine ⟨0,by intros; rfl,?_⟩
    funext a r; simp [dh242,dv242,alt242]
  | succ p ih =>
    rw [tower242] at t
    obtain ⟨h,T,e,d⟩ := t
    obtain ⟨P,b,k⟩ := ih (q+1) T e
    have z : dv242 (q+3) (F - dh242 p P) = 0 := by rw [selectedV7242SubV,d,k,sub_self]
    obtain ⟨L,l,m⟩ := selectedV7242Vertical _ (selectedV7242Sub h (selectedV7242H _ b)) z
    refine ⟨L,l,?_⟩
    rw [← selectedV7242HV,m,selectedV7242SubH,selectedV7242HH,sub_zero]

theorem selectedV7242Reduce (F : Bi242 G) (t : tower242 (p+1) 2 F) :
    ∃ (P : Bi242 G) (g : Mat242 → G), good242 (p+1) 1 P ∧ simple242 (p+1) g ∧
      dh242 (p+1) F = dv242 1 (dh242 (p+1) P) + dh242 (p+1) (wt242 g) := by
  rw [tower242] at t
  obtain ⟨h,T,e,d⟩ := t
  obtain ⟨P,b,k⟩ := selectedV7242Clear p 0 T e
  have z : dv242 2 (F - dh242 p P) = 0 := by rw [selectedV7242SubV,d,k,sub_self]
  obtain ⟨L,g,l,m,u⟩ := selectedV7242Two _ (selectedV7242Sub h (selectedV7242H _ b)) z
  refine ⟨L,g,l,m,?_⟩
  have r := congrArg (dh242 (p+1)) u
  rw [selectedV7242SubH,selectedV7242HH,sub_zero] at r
  rw [r,← selectedV7242HV]
  funext a x; simp [dh242,alt242,smul_add,Finset.sum_add_distrib]

def cob242 (p : ℕ) (g : Mat242 → G) (a : Mat242) := alt242 (p+1) fun i => g (res242 i a)
def tail242 (a : Mat242) := res242 0 a
def tri242 (a : Mat242) := a 1 2 - a 0 2 + a 0 1
def cup242 (g : Mat242 → G) (a : Mat242) := tri242 a • g (tail242 (tail242 a))
def link242 (g : Mat242 → G) : Bi242 G := fun a r =>
  (r 0 1 - r 0 0 - a 0 1) • g (tail242 a)

theorem selectedV7242Link {g : Mat242 → G} (h : simple242 (p+1) g) :
    good242 (p+2) 1 (link242 g) := by
  intro a b r s u e l
  have m : g (tail242 a) = g (tail242 b) :=
    h _ _ 0 0 (fun i => u (i+1)) (fun i j x y => e _ _ (Nat.succ_lt_succ x) (Nat.succ_lt_succ y))
      (by intros; omega)
  unfold link242
  rw [m,l 0 1 (by decide) (by omega),l 0 0 (by decide) (by omega),e 0 1 (by decide) (by omega)]
  congr 1; ring

theorem selectedV7242Factor (p : ℕ) (k : ℤ) (f : ℕ → G) :
    alt242 p (fun i => k • f i) = k • alt242 p f := by
  unfold alt242
  rw [Finset.smul_sum]
  exact Finset.sum_congr rfl fun i _ => smul_comm _ _ _

theorem selectedV7242Dwt (p : ℕ) (g : Mat242 → G) :
    dh242 (p+1) (wt242 g) = dv242 1 (link242 g) + wt242 (cob242 (p+1) g) := by
  funext a r
  have b (i : ℕ) (j : ℕ) : hor242 (i+1) r j 0 = r j 0 := by simp [hor242,skip242]
  have e : dh242 (p+1) (wt242 g) a r =
      (r 1 1 - r 0 1) • g (tail242 a) -
      (r 1 0 - r 0 0) • alt242 (p+1) (fun i => g (res242 (i+1) a)) := by
    unfold dh242
    rw [selectedV7242Next,← selectedV7242Factor]
    simp only [wt242,b]
    rfl
  rw [e,Pi.add_apply]
  unfold dv242
  rw [selectedV7242Next,selectedV7242Next]
  have z (f : ℕ → G) : alt242 0 f = 0 := by simp [alt242]
  rw [z,sub_zero]
  unfold wt242 cob242
  rw [selectedV7242Next,smul_sub]
  change _ = ((r 1 1 - r 1 0 - a 0 1) • g (tail242 a) -
    (r 0 1 - r 0 0 - a 0 1) • g (tail242 a)) + _
  simp only [tail242,sub_smul]
  abel

theorem selectedV7242Dlink (p : ℕ) (g : Mat242 → G) (c : cob242 (p+1) g = 0) :
    dh242 (p+2) (link242 g) = -lo242 (cup242 g) := by
  funext a r
  have e := congrFun c (tail242 a)
  unfold cob242 at e
  rw [selectedV7242Next] at e
  have k : alt242 (p+1) (fun i => g (res242 (i+1) (tail242 a))) =
      g (tail242 (tail242 a)) := (sub_eq_zero.mp e).symm
  have t (i : ℕ) : tail242 (res242 (i+1) a) = res242 i (tail242 a) := by
    funext j l; simp [tail242,res242,skip242,apply_ite]
  have b (i : ℕ) : link242 g (res242 (i+2) a) (hor242 (i+2) r) =
      (r 0 1 - r 0 0 - a 0 1) • g (res242 (i+1) (tail242 a)) := by
    unfold link242
    rw [t]
    simp [res242,hor242,skip242]
  unfold dh242
  rw [selectedV7242Next,selectedV7242Next]
  simp only [b]
  rw [selectedV7242Factor,k]
  change ((r 0 2-r 0 1-a 1 2) • g (tail242 (tail242 a)) -
    ((r 0 2-r 0 0-a 0 2) • g (tail242 (res242 1 a)) -
      (r 0 1-r 0 0-a 0 1) • g (tail242 (tail242 a)))) = -(tri242 a • g (tail242 (tail242 a)))
  rw [t 0]
  simp only [tri242,tail242,sub_smul,add_smul]
  abel
#print axioms selectedV7242Next
#print axioms selectedV7242Eq
#print axioms selectedV7242Cancel
#print axioms selectedV7242Skip
#print axioms selectedV7242HH
#print axioms selectedV7242VV
#print axioms selectedV7242HV
#print axioms selectedV7242SubH
#print axioms selectedV7242SubV
#print axioms selectedV7242H
#print axioms selectedV7242V
#print axioms selectedV7242Sub
#print axioms selectedV7242Con
#print axioms selectedV7242Contract
#print axioms selectedV7242Base
#print axioms selectedV7242Diff
#print axioms selectedV7242VD
#print axioms selectedV7242Fixed
#print axioms selectedV7242Full
#print axioms selectedV7242Anti
#print axioms selectedV7242AntiBase
#print axioms selectedV7242Vertical
#print axioms selectedV7242One
#print axioms selectedV7242Two
#print axioms selectedV7242One
#print axioms selectedV7242Detect
#print axioms selectedV7242Clear
#print axioms selectedV7242Reduce
#print axioms selectedV7242Link
#print axioms selectedV7242Factor
#print axioms selectedV7242Dwt
#print axioms selectedV7242Dlink
end
end KUOS.Architecture.QiC60KanV7242
