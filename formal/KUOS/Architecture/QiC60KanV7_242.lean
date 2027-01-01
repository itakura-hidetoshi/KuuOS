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
  congr 1 <;> funext x y <;> simp only [res242,hor242,selectedV7242Skip i j _ e]

theorem selectedV7242VV (q : ℕ) (F : Bi242 G) : dv242 (q+1) (dv242 q F) = 0 := by
  funext a r
  unfold dv242
  apply selectedV7242Cancel (q+1) (fun i j => F a (ver242 j (ver242 i r)))
  intro i j e
  apply congrArg (F a)
  funext x y; simp only [ver242,selectedV7242Skip i j _ e]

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
    · simp [v,k,anchor242]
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


omit [AddCommGroup G] in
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
    have j : P 0 := by unfold P; rw [show shift242 r 0 = r by funext i t; simp [shift242]]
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
    simp only [Pi.sub_apply,b x y u v w z l t]
    apply congrArg (L y v - ·)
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
    simp only [Pi.sub_apply,b x y r s u z e l,R,n,m]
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
    refine ⟨0,by intro a b r s u e l; rfl,?_⟩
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
  rw [e,Pi.add_apply,Pi.add_apply]
  unfold dv242
  rw [selectedV7242Next 1,selectedV7242Next 0]
  have z (f : ℕ → G) : alt242 0 f = 0 := by simp [alt242]
  rw [z,sub_zero]
  unfold wt242 cob242
  rw [selectedV7242Next (p+1) (fun i => g (res242 i a)),smul_sub]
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
    funext j l; simp [tail242,res242,skip242]; split_ifs <;> rfl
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


def mix242 (q : ℕ) (a r : Mat242) : Mat242 := fun i j =>
  if j < q then 0 else if i < q then r i (j-q) else a (i-q) (j-q)
def row242 (q : ℕ) (W : Mat242 → G) : Bi242 G := fun a r => W (mix242 q a r)

theorem selectedV7242Row (p q : ℕ) (W : Mat242 → G) (h : simple242 (q+p) W) :
    good242 p q (row242 q W) := by
  intro a b r s u e l
  apply h (mix242 q a r) (mix242 q b s) 0 0 (fun i => if i < q then 0 else u (i-q))
  · intro i j x y
    unfold mix242
    split_ifs <;> first | omega | ring1 | exact e _ _ (by omega) (by omega) |
      rw [sub_zero]; exact l _ _ (by omega) (by omega)
  intros; omega

theorem selectedV7242MixV (a r : Mat242) (i q : ℕ) (h : i ≤ q) :
    res242 i (mix242 (q+1) a r) = mix242 q a (ver242 i r) := by
  have t (x : ℕ) : skip242 i x < q+1 ↔ x < q := by unfold skip242; split <;> omega
  have u (x : ℕ) (k : ¬x < q) : skip242 i x - (q+1) = x-q := by
    unfold skip242; split <;> omega
  funext j k
  simp only [res242,mix242,t,ver242]
  split_ifs <;> simp_all only [u]

theorem selectedV7242MixH (a r : Mat242) (i q : ℕ) :
    res242 (q+i) (mix242 q a r) = mix242 q (res242 i a) (hor242 i r) := by
  have t (x : ℕ) : skip242 (q+i) x < q ↔ x < q := by unfold skip242; split <;> omega
  have u (x : ℕ) (k : ¬x < q) : skip242 (q+i) x - q = skip242 i (x-q) := by
    unfold skip242; split_ifs <;> omega
  have v (x : ℕ) (k : x < q) : skip242 (q+i) x = x := by unfold skip242; split <;> omega
  funext j k
  simp only [res242,mix242,t,hor242]
  split_ifs <;> simp_all only [u,v]

theorem selectedV7242Split (q p : ℕ) (f : ℕ → G) :
    alt242 (q+p) f = alt242 q f + (-1:ℤ)^q • alt242 p (fun i => f (q+i)) := by
  induction q generalizing f with
  | zero => simp [alt242]
  | succ q ih =>
    rw [Nat.succ_add,selectedV7242Next,ih,selectedV7242Next]
    simp only [Nat.succ_add,Nat.succ_eq_add_one,pow_succ,mul_neg_one,neg_smul]
    abel

theorem selectedV7242Join (p q : ℕ) (W : Mat242 → G) (a r : Mat242) :
    cob242 (q+1+p) W (mix242 (q+1) a r) =
    dv242 q (row242 q W) a r + (-1:ℤ)^(q+1) • dh242 p (row242 (q+1) W) a r := by
  unfold cob242
  rw [Nat.add_assoc,selectedV7242Split (q+1) (p+1)]
  congr 1
  · exact selectedV7242Eq _ fun i e => congrArg W (selectedV7242MixV _ _ _ _ (by omega))
  simp only [selectedV7242MixH,dh242,row242]

theorem selectedV7242Neg (p q : ℕ) (F : Bi242 G) (h : tower242 p q F) : tower242 p q (-F) := by
  induction p generalizing q F with
  | zero => simp [tower242,show F = 0 from h]
  | succ p ih =>
    rw [tower242] at h ⊢
    obtain ⟨m,T,t,d⟩ := h
    refine ⟨fun a b r s u e l => congrArg Neg.neg (m a b r s u e l),-T,ih _ _ t,?_⟩
    funext a r
    have z := congrFun (congrFun d a) r
    simpa [dh242,dv242,alt242,Finset.sum_neg_distrib] using congrArg Neg.neg z

theorem selectedV7242Tower (p q : ℕ) (W : Mat242 → G) (h : simple242 (q+p) W)
    (w : W 0 = 0) (c : ∀ k, q+1 ≤ k → ∀ a r, cob242 (q+p) W (mix242 k a r) = 0) :
    tower242 p q (row242 q W) := by
  induction p generalizing q with
  | zero =>
    rw [tower242]
    funext a r
    refine Eq.trans ?_ w
    exact h (mix242 q a r) 0 0 0 0 (by
      intro i j x y
      simp [mix242,show j < q by omega]) (by intros; omega)
  | succ p ih =>
    rw [tower242]
    have e : q+(p+1) = q+1+p := by omega
    have t := ih (q+1) (e ▸ h) (by rw [← e]; exact fun k l => c k (by omega))
    have d (a r : Mat242) := (selectedV7242Join p q W a r).symm.trans
      (show cob242 (q+1+p) W (mix242 (q+1) a r) = 0 by rw [← e]; exact c _ le_rfl a r)
    refine ⟨selectedV7242Row _ _ _ h,?_⟩
    rcases neg_one_pow_eq_or ℤ (q+1) with l|l
    · refine ⟨_,selectedV7242Neg _ _ _ t,?_⟩
      funext a r
      have k := d a r
      rw [l,one_smul] at k
      simpa [dh242,alt242,Finset.sum_neg_distrib] using eq_neg_of_add_eq_zero_left k
    refine ⟨_,t,?_⟩
    funext a r
    have k := d a r
    rw [l,neg_one_smul,← sub_eq_add_neg] at k
    exact sub_eq_zero.mp k


theorem selectedV7242AddV (q : ℕ) (F H : Bi242 G) :
    dv242 q (F+H) = dv242 q F + dv242 q H := by
  funext a r; simp [dv242,alt242,smul_add,Finset.sum_add_distrib]

theorem selectedV7242AddH (p : ℕ) (F H : Bi242 G) :
    dh242 p (F+H) = dh242 p F + dh242 p H := by
  funext a r; simp [dh242,alt242,smul_add,Finset.sum_add_distrib]

theorem selectedV7242Add {F H : Bi242 G} (f : good242 p q F) (h : good242 p q H) :
    good242 p q (F+H) := fun a b r s u e l => congrArg₂ (· + ·) (f a b r s u e l) (h a b r s u e l)

theorem selectedV7242Peel (p : ℕ) (W v : Mat242 → G)
    (h : simple242 (p+3) W) (w : W 0 = 0) (c : cob242 (p+3) W = cup242 v) :
    ∃ (L : Bi242 G) (g : Mat242 → G), good242 (p+2) 1 L ∧ simple242 (p+1) g ∧
      v = cob242 (p+1) g ∧ dv242 1 L = 0 ∧
      dh242 (p+2) L = dh242 (p+2) (row242 1 W) + dh242 (p+2) (link242 g) := by
  have m : 2+(p+1) = p+3 := by omega
  have t : tower242 (p+1) 2 (row242 2 W) := by
    apply selectedV7242Tower _ _ _ (by rw [m]; exact h) w
    intro k l a r
    rw [m,c]
    have e : tri242 (mix242 k a r) = 0 := by
      simp [tri242,mix242,show 2 < k by omega,show 1 < k by omega]
    rw [cup242,e,zero_smul]
  obtain ⟨P,g,b,k,d⟩ := selectedV7242Reduce _ t
  have u : dv242 1 (row242 1 W) + dh242 (p+1) (row242 2 W) = wt242 v := by
    funext a r
    have e := selectedV7242Join (p+1) 1 W a r
    rw [m,c,show (-1:ℤ)^(1+1) = 1 by norm_num,one_smul] at e
    have y : tail242 (tail242 (mix242 2 a r)) = a := by
      funext i j; simp [tail242,res242,skip242,mix242]
    rw [cup242,y,show tri242 (mix242 2 a r) = r 1 0 - r 0 0 by simp [tri242,mix242]] at e
    exact e.symm
  let L := row242 1 W + dh242 (p+1) P + link242 g
  have j : good242 (p+2) 1 L :=
    selectedV7242Add (selectedV7242Add (selectedV7242Row _ _ _ (by rw [show 1+(p+2)=p+3 by omega]; exact h))
      (selectedV7242H _ b)) (selectedV7242Link k)
  have l : dv242 1 L = wt242 (v - cob242 (p+1) g) := by
    rw [d,selectedV7242Dwt,← add_assoc,← add_assoc] at u
    unfold L
    rw [selectedV7242AddV,selectedV7242AddV,eq_sub_of_add_eq u]
    funext a r
    simp only [wt242,Pi.sub_apply,smul_sub]
  have y := selectedV7242Detect L j _ l
  refine ⟨L,g,j,k,sub_eq_zero.mp y,?_,?_⟩
  · rw [l,y]; funext a r; simp [wt242]
  unfold L
  rw [selectedV7242AddH,selectedV7242AddH,selectedV7242HH,add_zero]

theorem selectedV7242Lower (p : ℕ) (W : Mat242 → G)
    (h : simple242 (p+3) W) (w : W 0 = 0) (c : cob242 (p+3) W = 0) :
    ∃ g f, simple242 (p+1) g ∧ cob242 (p+1) g = 0 ∧ simple242 (p+2) f ∧
      W = cup242 g + cob242 (p+2) f := by
  obtain ⟨L,g,j,k,e,l,u⟩ := selectedV7242Peel p W 0 h w (by rw [c]; funext a; simp [cup242])
  obtain ⟨f,b,rfl'⟩ := selectedV7242One' L j l
  refine ⟨g,f,k,e.symm,b,?_⟩
  rw [rfl',selectedV7242Dlink _ _ e.symm] at u
  funext a
  have m := selectedV7242Join (p+2) 0 W a 0
  rw [show 0+1+(p+2) = p+3 by omega,c,show (-1:ℤ)^(0+1) = -1 by norm_num,
    neg_one_smul,← sub_eq_add_neg] at m
  have y : W a = dh242 (p+2) (row242 1 W) a 0 := by
    have z := sub_eq_zero.mp m.symm
    simpa [dv242,alt242,row242,mix242] using z
  have t : cob242 (p+2) f a = dh242 (p+2) (row242 1 W) a 0 + -cup242 g a :=
    congrFun (congrFun u a) 0
  rw [Pi.add_apply,t,y]; abel

theorem selectedV7242CupGood {g : Mat242 → G} (h : simple242 (p+1) g) :
    simple242 (p+3) (cup242 g) := by
  intro a b r s u e _
  have m : g (tail242 (tail242 a)) = g (tail242 (tail242 b)) :=
    h _ _ 0 0 (fun i => u (i+2)) (fun i j x y => e _ _ (by change i+2 < j+2; omega)
      (by change j+2 < p+3; omega)) (by intros; omega)
  have t : tri242 b = tri242 a := by
    unfold tri242
    rw [e 1 2 (by decide) (by omega),e 0 2 (by decide) (by omega),e 0 1 (by decide) (by omega)]
    ring
  unfold lo242 cup242; rw [t,m]

theorem selectedV7242CupD (p : ℕ) (g : Mat242 → G) :
    cob242 (p+3) (cup242 g) = cup242 (cob242 (p+1) g) := by
  funext a
  let z := tail242 (tail242 a)
  have t (i : ℕ) : tail242 (tail242 (res242 (i+2) a)) = res242 i z := by
    have m (k : ℕ) : skip242 (i+2) (k+2) = skip242 i k + 2 := by unfold skip242; split_ifs <;> omega
    funext j k
    change a (skip242 (i+2) (j+2)) (skip242 (i+2) (k+2)) = _
    rw [m,m]; rfl
  have b (i : ℕ) : cup242 g (res242 (i+3) a) = tri242 a • g (res242 (i+1) z) := by
    rw [cup242,t (i+1)]
    simp [tri242,res242,skip242]
  change alt242 (p+3+1) _ = tri242 a • alt242 (p+1+1) (fun i => g (res242 i z))
  rw [selectedV7242Next,selectedV7242Next,selectedV7242Next,selectedV7242Next (p+1) (fun i => g (res242 i z))]
  simp only [b]
  rw [selectedV7242Factor,smul_sub]
  change (a 2 3-a 1 3+a 1 2) • g (res242 0 z) -
    ((a 2 3-a 0 3+a 0 2) • g (res242 0 z) -
    ((a 1 3-a 0 3+a 0 1) • g (res242 0 z) - _)) = _
  unfold tri242
  simp only [add_smul,sub_smul]
  abel


theorem selectedV7242Delay (n : ℕ) :
    ∃ g : C(Cylinder231 (n+3),D (n+3)), ∀ u t y, g (u,Cone y t) = Cone y (slow240 u t) := by
  let A := I × Cylinder231 (n+2)
  let f : C(A,Cylinder231 (n+3)) := ⟨fun z => (z.1,Cone z.2.2 z.2.1),
    continuous_fst.prodMk (selectedV7232Cone.comp
      ((continuous_snd.comp continuous_snd).prodMk (continuous_fst.comp continuous_snd)))⟩
  let g : C(A,D (n+3)) := ⟨fun z => Cone z.2.2 (slow240 z.1 z.2.1),
    selectedV7232Cone.comp ((continuous_snd.comp continuous_snd).prodMk
      (selectedV7232Clip.comp (by fun_prop)))⟩
  have b : Function.Surjective f := by
    rintro ⟨u,p⟩
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
    exact ⟨(u,t,y),rfl⟩
  obtain ⟨r,h⟩ := selectedV7231Descend (X := TopCat.of (D (n+3))) f b g (by
    rintro ⟨u,t,y⟩ ⟨v,s,x⟩ e
    change (u,Cone y t) = (v,Cone x s) at e
    obtain ⟨rfl,k⟩ := Prod.mk.inj e
    obtain ⟨rfl,w⟩ := selectedV7232Fibres y x t s k
    change Cone y (slow240 u t) = Cone x (slow240 u t)
    rcases w with rfl|rfl
    · rw [(selectedV7240Slow u).1,(selectedV7128Ends _).1,(selectedV7128Ends _).1]
    rfl)
  exact ⟨r,fun u t y => h (u,t,y)⟩

theorem selectedV7242Fill (w : Fin (n+5) → Sim231 U (n+3))
    (v : ∀ i : Fin (n+4), w i.succ (V 0) = O)
    (e : ∀ i j : Fin (n+4), i ≤ j → face231 (w j.succ) i = face231 (w i.castSucc) j) :
    ∃ q : Sim231 U (n+4), ∀ i, face231 q i = w i := by
  let L (i : Fin (n+4)) : C(Cylinder231 (n+2),U) := ⟨fun z => w i.succ (Cone z.2 (σ z.1)),
    (w i.succ).continuous.comp (selectedV7232Cone.comp
      (continuous_snd.prodMk (unitInterval.continuous_symm.comp continuous_fst)))⟩
  obtain ⟨H,l,r⟩ := selectedV7231Extend (w 0) L (by
    intro i p
    change w i.succ (Cone p (σ 0)) = _
    rw [unitInterval.symm_zero,(selectedV7128Ends p).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) p) (by
    intro i j h t p
    change w j.succ.succ (Cone (Face i p) (σ t)) = w i.castSucc.succ (Cone (Face j p) (σ t))
    rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (e i.succ j.succ (Nat.succ_le_succ h)) _)
  let s : reduced236 (X := U) O (n+2) := ⟨end234 H,fun i => ContinuousMap.ext fun y => by
    change H (1,face228 i y) = O
    rw [r]
    change w i.succ (Cone y (σ 1)) = O
    rw [unitInterval.symm_one,(selectedV7128Ends _).1,v]⟩
  obtain ⟨K,a,b,c⟩ := selectedV7237CoverRelative (by omega : 3 ≤ (n+2)+1) (point238 (X := U) O (n+2)) s
  let p (z : Cylinder231 (n+3)) := if z.1.val ≤ 1/2 then K (clip232 (2*z.1.val),z.2)
    else H (σ (clip232 (2*z.1.val-1)),z.2)
  have cp : Continuous p := by
    unfold p
    apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
    · exact (K.continuous.comp ((selectedV7232Clip.comp
        (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
    · exact (H.continuous.comp ((unitInterval.continuous_symm.comp (selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const))).prodMk
        continuous_snd)).continuousOn
    intro z h
    change z.1.val = 1/2 at h
    rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,
      unitInterval.symm_zero,b]
    rfl
  have start (x : D (n+3)) : p (0,x) = O := by
    simp only [p,show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2),a]
    rfl
  let F : C(Cylinder231 (n+3),D (n+4)) :=
    ⟨fun z => Cone z.2 z.1,selectedV7232Cone.comp (continuous_snd.prodMk continuous_fst)⟩
  have onto : Function.Surjective F := by
    intro y
    obtain ⟨x,t,rfl⟩ := selectedV7232Onto y
    exact ⟨(t,x),rfl⟩
  obtain ⟨q,k⟩ := selectedV7231Descend (X := U) F onto ⟨p,cp⟩ (by
    rintro ⟨t,y⟩ ⟨u,z⟩ h
    obtain ⟨rfl,m⟩ := selectedV7232Fibres y z t u h
    rcases m with rfl|rfl
    · exact (start y).trans (start z).symm
    rfl)
  obtain ⟨g,hg⟩ := selectedV7242Delay n
  let W : Fin (n+5) → C(Cylinder231 (n+3),U) := Fin.cons
    (⟨fun z => w 0 z.2,(w 0).continuous.comp continuous_snd⟩ : C(Cylinder231 (n+3),U))
    (fun i => (w i.succ).comp g)
  have zero (t : I) (x : D (n+3)) : W 0 (t,x) = w 0 x := rfl
  have succ (i : Fin (n+4)) (t : I) (x : D (n+3)) : W i.succ (t,x) = w i.succ (g (t,x)) := by
    rw [show W i.succ = (w i.succ).comp g from Fin.cons_succ _ _ _]; rfl
  have side (i : Fin (n+4)) (t : I) (y : D (n+2)) : W i.succ (t,Face 0 y) = w 0 (Face i y) := by
    rw [succ,← (selectedV7128Ends y).2,hg,(selectedV7240Slow t).2,(selectedV7128Ends y).2]
    exact DFunLike.congr_fun (e 0 i (Fin.zero_le i)) y
  obtain ⟨Q,_,d⟩ := selectedV7231Extend q W (by
    intro i x
    cases i using Fin.cases with
    | zero =>
      change w 0 x = q (Face 0 x)
      rw [← (selectedV7128Ends x).2]
      refine Eq.trans ?_ (k (1,x)).symm
      change w 0 x = p (1,x)
      simp only [p,show (1:I).val = 1 by rfl,if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),
        show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,unitInterval.symm_one,l]
    | succ i =>
      obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
      change W i.succ (0,Cone y t) = q (Face i.succ (Cone y t))
      rw [succ,hg,← selectedV7128Natural]
      refine Eq.trans ?_ (k (t,face228 i y)).symm
      change w i.succ (Cone y (slow240 0 t)) = p (t,face228 i y)
      unfold p slow240
      simp only [show (0:I).val = 0 from rfl,sub_zero]
      split
      · rename_i ht
        rw [c,show clip232 (2*t.val-1) = 0 from selectedV7240Clip _ (by linarith),
          (selectedV7128Ends _).1,v]
      rw [r]
      change _ = w i.succ (Cone y (σ (σ (clip232 (2*t.val-1)))))
      simp) (by
    intro i j a' u x
    cases i using Fin.cases with
    | zero => exact side j u x
    | succ i =>
      cases j using Fin.cases with
      | zero => exact False.elim (Fin.succ_ne_zero i (le_antisymm a' (Fin.zero_le _)))
      | succ j =>
        obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
        change W j.succ.succ (u,Face i.succ (Cone y t)) =
          W i.castSucc.succ (u,Face j.succ (Cone y t))
        rw [succ,succ,← selectedV7128Natural,← selectedV7128Natural,hg,hg,
          selectedV7128Natural,selectedV7128Natural]
        exact DFunLike.congr_fun (e i.succ j.succ a') _)
  refine ⟨end234 Q,fun i => ContinuousMap.ext fun x => (d i 1 x).trans ?_⟩
  cases i using Fin.cases with
  | zero => rfl
  | succ i =>
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto x
    rw [succ,hg,show slow240 1 t = t by
      unfold slow240
      rw [show (1:I).val = 1 from rfl,sub_self,sub_zero,show (2:ℝ)-1 = 1 by norm_num,one_mul]
      exact Set.projIcc_val _ _]

local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ

def fold242 {n : ℕ} : C(D (n+4),D (n+3)) := ⟨M₀ (drop239 (0 : Fin (n+4))), _root_.stdSimplex.continuous_map _⟩

theorem selectedV7242Fold (x : D (n+3)) :
    fold242 (n := n) (Face 0 x) = x ∧ fold242 (n := n) (Face 1 x) = x := by
  constructor
  · change M₀ (drop239 (0 : Fin (n+4))) (M₀ (δ₀ (0 : Fin (n+5))).toOrderHom x) = _
    rw [_root_.stdSimplex.map_comp_apply,show (⇑(drop239 (0 : Fin (n+4)))) ∘ (δ₀ (0 : Fin (n+5))).toOrderHom = id by
      funext j
      apply Fin.ext
      simp only [Function.comp_apply,id_eq]
      change (if ((0: Fin (n+5)).succAbove j).val ≤ (0:Fin (n+4)).val then
        ((0: Fin (n+5)).succAbove j).val else ((0: Fin (n+5)).succAbove j).val - 1) = j.val
      simp only [selectedV7239Skip,Fin.val_zero,Fin.val_one]
      split_ifs <;> omega,_root_.stdSimplex.map_id_apply]
  · change M₀ (drop239 (0 : Fin (n+4))) (M₀ (δ₀ (1 : Fin (n+5))).toOrderHom x) = _
    rw [_root_.stdSimplex.map_comp_apply,show (⇑(drop239 (0 : Fin (n+4)))) ∘ (δ₀ (1 : Fin (n+5))).toOrderHom = id by
      funext j
      apply Fin.ext
      simp only [Function.comp_apply,id_eq]
      change (if ((1: Fin (n+5)).succAbove j).val ≤ (0:Fin (n+4)).val then
        ((1: Fin (n+5)).succAbove j).val else ((1: Fin (n+5)).succAbove j).val - 1) = j.val
      simp only [selectedV7239Skip,Fin.val_zero,Fin.val_one]
      split_ifs <;> omega,_root_.stdSimplex.map_id_apply]

def slide242 (u : I) (x : D (n+3)) : D (n+4) :=
  ⟨(1-u.val) • (face228 0 x).val + u.val • (face228 1 x).val,
    convex_stdSimplex ℝ _ (face228 0 x).property (face228 1 x).property
      (sub_nonneg.mpr u.property.2) u.property.1 (sub_add_cancel _ _)⟩

theorem selectedV7242Slide (u : I) (x : D (n+3)) : fold242 (slide242 u x) = x := by
  apply Subtype.ext
  let L := FunOnFinite.linearMap ℝ ℝ (drop239 (0 : Fin (n+4)))
  have a : L (face228 0 x).val = x.val := congrArg Subtype.val (selectedV7242Fold x).1
  have b : L (face228 1 x).val = x.val := congrArg Subtype.val (selectedV7242Fold x).2
  change L ((1-u.val) • (face228 0 x).val + u.val • (face228 1 x).val) = _
  rw [map_add,map_smul,map_smul,a,b,← add_smul,sub_add_cancel,one_smul]

theorem selectedV7242Relative (s t : Sim231 U (n+3)) (e : ∀ i, face231 s i = face231 t i)
    (v : t (V 0) = O) :
    ∃ H : C(Cylinder231 (n+3),U), (∀ x, H (0,x) = s x) ∧ (∀ x, H (1,x) = t x) ∧
      ∀ i u y, H (u,face228 i y) = face231 t i y := by
  let p := t.comp (fold242 (n := n))
  have a : face231 p 0 = t := ContinuousMap.ext fun x => congrArg t (selectedV7242Fold x).1
  have b : face231 p 1 = t := ContinuousMap.ext fun x => congrArg t (selectedV7242Fold x).2
  let w : Fin (n+5) → Sim231 U (n+3) := Fin.cons s (fun i => face231 p i.succ)
  have d (i : Fin (n+4)) : w i.succ = face231 p i.succ := Fin.cons_succ _ _ _
  have c (i : Fin (n+4)) : w i.succ (V 0) = O := by
    rw [d]
    change p (Face i.succ (V 0)) = O
    rw [selectedV7128Vertex]
    have z := DFunLike.congr_fun b (V 0)
    change p (Face 1 (V 0)) = _ at z
    rw [selectedV7128Vertex] at z
    exact z.trans v
  obtain ⟨q,k⟩ := selectedV7242Fill w c (by
    intro i j h
    rw [d]
    have z : face231 (face231 p j.succ) i = face231 (face231 p i.castSucc) j :=
      ContinuousMap.ext fun y => congrArg p (selectedV7228Square i j h y)
    rw [z]
    cases i using Fin.cases with
    | zero => change face231 (face231 p 0) j = face231 s j; rw [a,e]
    | succ i => rw [show i.succ.castSucc = i.castSucc.succ by rfl,d])
  have l (i : Fin (n+4)) : face231 q i.succ = face231 p i.succ := (k _).trans (d i)
  have h : Continuous (fun z : Cylinder231 (n+3) => slide242 z.1 z.2) := by
    apply Continuous.subtype_mk
    exact ((continuous_const.sub (continuous_subtype_val.comp continuous_fst)).smul
      (continuous_subtype_val.comp ((face228 0).continuous.comp continuous_snd))).add
        ((continuous_subtype_val.comp continuous_fst).smul
          (continuous_subtype_val.comp ((face228 1).continuous.comp continuous_snd)))
  refine ⟨⟨_,q.continuous.comp h⟩,?_,?_,?_⟩
  · intro x
    change q (slide242 0 x) = _
    rw [show slide242 0 x = face228 0 x by apply Subtype.ext; simp [slide242]]
    exact DFunLike.congr_fun (k 0) x
  · intro x
    change q (slide242 1 x) = _
    rw [show slide242 1 x = face228 1 x by apply Subtype.ext; simp [slide242]]
    exact DFunLike.congr_fun ((l 0).trans b) x
  intro i u y
  change q (slide242 u (face228 i y)) = t (face228 i y)
  cases i using Fin.cases with
  | zero =>
    have z : face228 0 (face228 0 y) = face228 1 (face228 0 y) :=
      (selectedV7228Square 0 0 (le_refl _) y).symm
    rw [show slide242 u (face228 0 y) = face228 1 (face228 0 y) by
      apply Subtype.ext
      simp only [slide242,z,← add_smul,sub_add_cancel,one_smul]]
    exact DFunLike.congr_fun ((l 0).trans b) _
  | succ j =>
    have z : (slide242 u (face228 j.succ y)).val j.succ.succ = 0 := by
      have z₀ : face228 0 (face228 j.succ y) = face228 j.succ.succ (face228 0 y) :=
        (selectedV7228Square 0 j.succ (Fin.zero_le _) y).symm
      have z₁ : face228 1 (face228 j.succ y) = face228 j.succ.succ (face228 1 y) :=
        (selectedV7228Square 1 j.succ (Nat.succ_le_succ (Nat.zero_le _)) y).symm
      simp [slide242,z₀,z₁,selectedV7228Zero]
    obtain ⟨r,hr,_⟩ := selectedV7228Cover _ _ z
    refine Eq.trans ?_ (congrArg t (selectedV7242Slide u (face228 j.succ y)))
    change q _ = p _
    rw [← hr]
    exact DFunLike.congr_fun (l j.succ) r



def equal242 (p : ℕ) (a b : Mat242) := ∃ u : Row242,
  ∀ i j, i < j → j < p → b i j = a i j + u j - u i

theorem selectedV7242Restrict (i : Fin (p+1)) {a b : Mat242} (h : equal242 (p+1) a b) :
    equal242 p (res242 i.val a) (res242 i.val b) := by
  obtain ⟨u,e⟩ := h
  refine ⟨fun j => u (skip242 i.val j),?_⟩
  intro j k m l
  apply e <;> unfold skip242 <;> split_ifs <;> omega

theorem selectedV7242Tri {a b : Mat242} (h : equal242 3 a b) : tri242 a = tri242 b := by
  obtain ⟨u,e⟩ := h
  unfold tri242
  rw [e 1 2 (by decide) (by decide),e 0 2 (by decide) (by decide),e 0 1 (by decide) (by decide)]
  ring

structure Level242 (n : ℕ) where
  high : Mat242 → Sim231 U (n+3)
  low : Mat242 → Sim231 U (n+2)
  vertex : ∀ a, high a (V 0) = O
  same : ∀ a b, equal242 (n+4) a b → high a = high b
  side : ∀ a (i : Fin (n+4)), face231 (high a) i = low (res242 i.val a)

def first242 : Level242 0 where
  high a := tetra238 (tri242 (res242 3 a)) (tri242 (res242 2 a)) (tri242 (res242 1 a))
  low a := (tile238 (tri242 a)).val
  vertex _ := selectedV7238Vertex _ _ _
  same a b h := by
    rw [selectedV7242Tri (selectedV7242Restrict (3:Fin 4) h),
      selectedV7242Tri (selectedV7242Restrict (2:Fin 4) h),
      selectedV7242Tri (selectedV7242Restrict (1:Fin 4) h)]
  side a i := by
    rw [tetra238,(selectedV7238Tetra _ _ _).choose_spec]
    fin_cases i
    · have e : tri242 (res242 1 a) - tri242 (res242 2 a) + tri242 (res242 3 a) =
          tri242 (res242 0 a) := by norm_num [tri242,res242,skip242]; ring
      exact congrArg (fun k => (tile238 k).val) e
    all_goals rfl

def select242 (w : Fin (n+5) → Sim231 U (n+3)) : Sim231 U (n+4) := by
  classical
  exact if h : ∃ s : Sim231 U (n+4), ∀ i, face231 s i = w i then h.choose else ContinuousMap.const _ O

theorem selectedV7242Select (R : Level242 n) (a : Mat242) :
    ∀ i : Fin (n+5), face231 (select242 (fun i => R.high (res242 i.val a))) i =
      R.high (res242 i.val a) := by
  have h := selectedV7242Fill (fun i => R.high (res242 i.val a)) (fun _ => R.vertex _) (by
    intro i j l
    rw [R.side,R.side]
    have e : res242 i.val (res242 j.succ.val a) = res242 j.val (res242 i.castSucc.val a) := by
      funext k m
      simp only [res242,Fin.val_succ,Fin.val_castSucc,selectedV7242Skip i.val j.val _ l]
    rw [e])
  rw [select242,dif_pos h]
  exact h.choose_spec

def next242 (R : Level242 n) : Level242 (n+1) where
  high a := select242 (fun i => R.high (res242 i.val a))
  low := R.high
  vertex a := by
    have e := DFunLike.congr_fun (selectedV7242Select R a 1) (V 0)
    change select242 _ (Face 1 (V 0)) = _ at e
    rw [selectedV7128Vertex] at e
    exact e.trans (R.vertex _)
  same a b h := congrArg select242 (funext fun i => R.same _ _ (selectedV7242Restrict i h))
  side := selectedV7242Select R

def level242 : (n : ℕ) → Level242 n
  | 0 => first242
  | n+1 => next242 (level242 n)

def real242 (n : ℕ) := (level242 n).low

theorem selectedV7242Face (a : Mat242) (i : Fin (n+4)) :
    face231 (real242 (n+1) a) i = real242 n (res242 i.val a) := (level242 n).side a i

theorem selectedV7242Real (n : ℕ) (a b : Mat242) (h : equal242 (n+3) a b) :
    real242 n a = real242 n b := by
  cases n with
  | zero => exact congrArg (fun k => (tile238 k).val) (selectedV7242Tri h)
  | succ n => exact (level242 n).same a b h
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
#print axioms selectedV7242Row
#print axioms selectedV7242MixV
#print axioms selectedV7242MixH
#print axioms selectedV7242Split
#print axioms selectedV7242Join
#print axioms selectedV7242Neg
#print axioms selectedV7242Tower
#print axioms selectedV7242AddV
#print axioms selectedV7242AddH
#print axioms selectedV7242Add
#print axioms selectedV7242Peel
#print axioms selectedV7242Lower
#print axioms selectedV7242CupGood
#print axioms selectedV7242CupD
#print axioms selectedV7242Delay
#print axioms selectedV7242Fill
#print axioms selectedV7242Fold
#print axioms selectedV7242Slide
#print axioms selectedV7242Relative
#print axioms selectedV7242Restrict
#print axioms selectedV7242Tri
#print axioms selectedV7242Select
#print axioms selectedV7242Face
#print axioms selectedV7242Real
end
end KUOS.Architecture.QiC60KanV7242
