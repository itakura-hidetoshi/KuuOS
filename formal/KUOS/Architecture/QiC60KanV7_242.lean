import Mathlib.Algebra.Ring.TransferInstance
import Mathlib.Algebra.Polynomial.Coeff
import KUOS.Architecture.QiC60KanV7_241

/-! Integral powers and descent on the universal cover.

A matrix a presents triangle values a(j,k)-a(i,k)+a(i,j). Only its strictly
upper triangular part is read. Changing the vertex potentials is a gauge
change. Insert q auxiliary vertices before p base vertices. Deleting one
vertex gives the vertical and horizontal alternating sums below.

Translation by one has a right inverse on unrestricted cochains defined by
a signed finite sum. This lets the vertical contraction descend through
simultaneous translation above degree one. The remaining translation weight
contributes exactly the first-triangle cup factor (Dwt and Dlink).
For the reverse implication, Peel applies to a primitive, not to a putative
generator of homology. All these calculations allow arbitrary abelian groups.

Realize the matrix classes using the previous triangle and tetrahedron
constructions and relative fillings in higher dimensions. The compatible
prism sides in Move give the cochain correction in Universal. Apply this
to chains modulo boundaries, before restricting to cycles. The boundary of
the extracted coefficient and its evaluation minus one both give exact
powers, hence both vanish by Primitive. This step also tests torsion.

The ring is presented on the finite sum of homogeneous groups. Plus and
Times verify addition and the Alexander–Whitney product on all homogeneous
inclusions; Left and Right check independence of representatives.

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
set_option maxHeartbeats 900000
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

omit [AddCommGroup G] in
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

theorem selectedV7242Single (F : Bi242 G) (h : good242 p 1 F) (z : dv242 1 F = 0) :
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

omit [AddCommGroup G] in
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
  by_cases b : k < q
  · rw [if_pos b,if_pos b]
  rw [if_neg b,if_neg b,u k b]
  by_cases c : j < q
  · rw [if_pos c,if_pos c]
  rw [if_neg c,if_neg c,u j c]

theorem selectedV7242MixH (a r : Mat242) (i q : ℕ) :
    res242 (q+i) (mix242 q a r) = mix242 q (res242 i a) (hor242 i r) := by
  have t (x : ℕ) : skip242 (q+i) x < q ↔ x < q := by unfold skip242; split <;> omega
  have u (x : ℕ) (k : ¬x < q) : skip242 (q+i) x - q = skip242 i (x-q) := by
    unfold skip242; split_ifs <;> omega
  have v (x : ℕ) (k : x < q) : skip242 (q+i) x = x := by unfold skip242; split <;> omega
  funext j k
  simp only [res242,mix242,t,hor242]
  by_cases b : k < q
  · rw [if_pos b,if_pos b]
  rw [if_neg b,if_neg b,u k b]
  by_cases c : j < q
  · rw [if_pos c,if_pos c,v j c]
  rw [if_neg c,if_neg c,u j c]

theorem selectedV7242Split (q p : ℕ) (f : ℕ → G) :
    alt242 (q+p) f = alt242 q f + (-1:ℤ)^q • alt242 p (fun i => f (q+i)) := by
  induction q generalizing f with
  | zero => rw [Nat.zero_add]; simp [show alt242 0 f = 0 by simp [alt242]]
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
  obtain ⟨f,b,rfl'⟩ := selectedV7242Single L j l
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
      simp only [selectedV7239Skip,Fin.val_zero]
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
    congr 1
    · exact selectedV7242Tri (selectedV7242Restrict (3:Fin 4) h)
    · exact selectedV7242Tri (selectedV7242Restrict (2:Fin 4) h)
    · exact selectedV7242Tri (selectedV7242Restrict (1:Fin 4) h)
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


def pack242 (s : Sim231 U n) {m : ℕ} (f : Fin (m+1) → Fin (n+1)) : Sim231 U m :=
  s.comp ⟨M₀ f,_root_.stdSimplex.continuous_map _⟩

theorem selectedV7242Pack (s : Sim231 U n) {m : ℕ} (f : Fin (m+2) → Fin (n+1)) (i : Fin (m+2)) :
    face231 (pack242 s f) i = pack242 s (f ∘ i.succAbove) := by
  apply ContinuousMap.ext; intro y
  change s (M₀ f (M₀ (δ₀ i).toOrderHom y)) = s (M₀ (f ∘ i.succAbove) y)
  rw [_root_.stdSimplex.map_comp_apply]; rfl

def at242 (s : Sim231 U n) (i j k : Fin (n+1)) := tag238 (pack242 s ![i,j,k])

theorem selectedV7242At (s : Sim231 U n) (i j k l : Fin (n+1)) :
    at242 s j k l = at242 s i k l - at242 s i j l + at242 s i j k := by
  have e := selectedV7240Tag (pack242 s ![i,j,k,l])
  have a : (![i,j,k,l] : Fin 4 → Fin (n+1)) ∘ (0:Fin 4).succAbove = ![j,k,l] := by
    funext x; fin_cases x <;> rfl
  have b : (![i,j,k,l] : Fin 4 → Fin (n+1)) ∘ (1:Fin 4).succAbove = ![i,k,l] := by
    funext x; fin_cases x <;> rfl
  have c : (![i,j,k,l] : Fin 4 → Fin (n+1)) ∘ (2:Fin 4).succAbove = ![i,j,l] := by
    funext x; fin_cases x <;> rfl
  have d : (![i,j,k,l] : Fin 4 → Fin (n+1)) ∘ (3:Fin 4).succAbove = ![i,j,k] := by
    funext x; fin_cases x <;> rfl
  rw [selectedV7242Pack,selectedV7242Pack,selectedV7242Pack,selectedV7242Pack,a,b,c,d] at e
  unfold at242; omega

def ix242 (n i : ℕ) : Fin (n+1) := ⟨min i n,by omega⟩
def mat242 (s : Sim231 U n) : Mat242 := fun i j => at242 s 0 (ix242 n i) (ix242 n j)
def curv242 (a : Mat242) (i j k : ℕ) := a j k - a i k + a i j

theorem selectedV7242Curv (s : Sim231 U n) (i j k : ℕ) :
    curv242 (mat242 s) i j k = at242 s (ix242 n i) (ix242 n j) (ix242 n k) :=
  (selectedV7242At s 0 _ _ _).symm

theorem selectedV7242CurveEq {a b : Mat242}
    (h : ∀ i j k, i < j → j < k → k < n → curv242 a i j k = curv242 b i j k) :
    equal242 n a b := by
  refine ⟨fun i => if i = 0 then 0 else b 0 i - a 0 i,?_⟩
  intro i j x y
  dsimp only
  rw [if_neg (show j ≠ 0 by omega)]
  split
  · subst i; ring
  have t := h 0 i j (by omega) x y
  unfold curv242 at t; omega

theorem selectedV7242EqCurve {a b : Mat242} (h : equal242 n a b)
    (i j k : ℕ) (x : i < j) (y : j < k) (z : k < n) :
    curv242 a i j k = curv242 b i j k := by
  obtain ⟨u,e⟩ := h
  unfold curv242
  rw [e j k y z,e i k (by omega) z,e i j x (by omega)]; ring

theorem selectedV7242Label (s : Sim231 U (n+1)) (i : Fin (n+2)) :
    equal242 (n+1) (mat242 (face231 s i)) (res242 i.val (mat242 s)) := by
  have a (k : ℕ) (u : k < n+1) : i.succAbove (ix242 n k) = ix242 (n+1) (skip242 i.val k) := by
    apply Fin.ext
    rw [selectedV7239Skip]
    simp only [ix242,skip242]; split_ifs <;> omega
  apply selectedV7242CurveEq
  intro j k l x y z
  rw [selectedV7242Curv]
  change _ = curv242 (mat242 s) (skip242 i.val j) (skip242 i.val k) (skip242 i.val l)
  rw [selectedV7242Curv,← a _ (by omega : j < n+1),← a _ (by omega : k < n+1),← a _ z]
  unfold at242
  apply congrArg tag238
  apply ContinuousMap.ext; intro t
  change s (M₀ (δ₀ i).toOrderHom (M₀ ![ix242 n j,ix242 n k,ix242 n l] t)) =
    s (M₀ ![i.succAbove (ix242 n j),i.succAbove (ix242 n k),i.succAbove (ix242 n l)] t)
  rw [_root_.stdSimplex.map_comp_apply]
  congr 2
  funext r; fin_cases r <;> rfl

theorem selectedV7242Tag (s : Sim231 U 2) : tri242 (mat242 s) = tag238 s := by
  change curv242 (mat242 s) 0 1 2 = _
  rw [selectedV7242Curv]
  have e : (![ix242 2 0,ix242 2 1,ix242 2 2] : Fin 3 → Fin 3) = id := by
    funext i; fin_cases i <;> rfl
  unfold at242
  rw [e]
  apply congrArg tag238
  apply ContinuousMap.ext; intro x
  change s (M₀ id x) = _
  rw [_root_.stdSimplex.map_id_apply]

theorem selectedV7242Recover (n : ℕ) (a : Mat242) :
    equal242 (n+3) (mat242 (real242 n a)) a := by
  induction n generalizing a with
  | zero =>
    apply selectedV7242CurveEq
    intro i j k x y z
    obtain ⟨rfl,rfl,rfl⟩ : i = 0 ∧ j = 1 ∧ k = 2 := by omega
    change tri242 (mat242 (real242 0 a)) = tri242 a
    rw [selectedV7242Tag]
    exact selectedV7240Tile _
  | succ n ih =>
    let s := real242 (n+1) a
    have r (d : Fin (n+4)) (i j k : ℕ) (x : i < j) (y : j < k) (z : k < n+3) :
        curv242 (mat242 s) (skip242 d.val i) (skip242 d.val j) (skip242 d.val k) =
        curv242 a (skip242 d.val i) (skip242 d.val j) (skip242 d.val k) := by
      have e := selectedV7242EqCurve (selectedV7242Label s d) i j k x y z
      unfold s at e
      rw [selectedV7242Face] at e
      change curv242 (res242 d.val (mat242 (real242 (n+1) a))) i j k = curv242 (res242 d.val a) i j k
      rw [← e]
      exact selectedV7242EqCurve (ih (res242 d.val a)) i j k x y z
    apply selectedV7242CurveEq
    intro i j k x y z
    by_cases h : 0 < i
    · simpa [skip242,show i-1+1=i by omega,show j-1+1=j by omega,show k-1+1=k by omega] using
        r 0 (i-1) (j-1) (k-1) (by omega) (by omega) (by omega)
    have a₀ : i=0 := by omega
    subst i
    by_cases l : 1 < j
    · have e := r 1 0 (j-1) (k-1) (by omega) (by omega) (by omega)
      rw [show skip242 (1:Fin (n+4)).val 0 = 0 by rfl,
        show skip242 (1:Fin (n+4)).val (j-1) = j by simp only [Fin.val_one]; unfold skip242; split <;> omega,
        show skip242 (1:Fin (n+4)).val (k-1) = k by simp only [Fin.val_one]; unfold skip242; split <;> omega] at e
      exact e
    have a₁ : j=1 := by omega
    subst j
    by_cases m : 2 < k
    · have e := r ⟨2,by omega⟩ 0 1 (k-1) (by decide) (by omega) (by omega)
      rw [show skip242 (⟨2,by omega⟩:Fin (n+4)).val (k-1) = k by
        change skip242 2 (k-1) = k; unfold skip242; split <;> omega] at e
      exact e
    have a₂ : k=2 := by omega
    subst k
    exact r ⟨3,by omega⟩ 0 1 2 (by decide) (by decide) (by omega)


omit [AddCommGroup G] in
theorem selectedV7242Simple {f : Mat242 → G} :
    simple242 p f ↔ ∀ a b, equal242 p a b → f a = f b := by
  constructor
  · rintro h a b ⟨u,e⟩
    exact h a b 0 0 u e (by intros; omega)
  exact fun h a b _ _ u e _ => h a b ⟨u,e⟩

theorem selectedV7242Constant (n : ℕ) (x : G) :
    alt242 (n+1) (fun _ => x) = x - alt242 n (fun _ => x) :=
  selectedV7242Next _ _

theorem selectedV7242Normalize (n : ℕ) (W v : Mat242 → G)
    (h : simple242 (n+1) W) (c : cob242 (n+1) W = v) (e : v 0 = 0) :
    ∃ L, simple242 (n+1) L ∧ L 0 = 0 ∧ cob242 (n+1) L = v ∧
      W = L + cob242 n (fun _ => W 0) := by
  have r : alt242 (n+1+1) (fun _ => W 0) = 0 := (congrFun c 0).trans e
  have b := sub_eq_zero.mp ((selectedV7242Constant (n+1) (W 0)).symm.trans r)
  refine ⟨fun a => W a - W 0,selectedV7242Simple.mpr (fun a b k =>
    congrArg (· - W 0) (selectedV7242Simple.mp h a b k)),sub_self _,?_,?_⟩
  · funext a
    rw [← c]
    simp only [cob242,alt242,smul_sub,Finset.sum_sub_distrib] at r ⊢
    rw [r,sub_zero]
  funext a
  change W a = W a - W 0 + alt242 (n+1) (fun _ => W 0)
  rw [← b,sub_add_cancel]

def rep242 : ℕ → G → Mat242 → G
  | 0,x => fun _ => x
  | 1,_ => 0
  | n+2,x => cup242 (rep242 n x)

theorem selectedV7242Rep (n : ℕ) (x : G) :
    simple242 (n+1) (rep242 n x) ∧ cob242 (n+1) (rep242 n x) = 0 := by
  match n with
  | 0 =>
    refine ⟨selectedV7242Simple.mpr (by intros; rfl),?_⟩
    funext a; simp [cob242,alt242,Fin.sum_univ_two,rep242]
  | 1 =>
    refine ⟨selectedV7242Simple.mpr (by intros; rfl),?_⟩
    funext a; simp [cob242,alt242,rep242]
  | n+2 =>
    obtain ⟨b,k⟩ := selectedV7242Rep n x
    rw [rep242]
    refine ⟨selectedV7242CupGood b,?_⟩
    rw [selectedV7242CupD,k]
    funext a; simp [cup242]

omit [AddCommGroup G] in
theorem selectedV7242Tiny (f : Mat242 → G) (h : simple242 2 f) (a : Mat242) : f a = f 0 := by
  apply selectedV7242Simple.mp h
  refine ⟨fun i => if i = 0 then 0 else -a 0 1,?_⟩
  intro i j x y
  obtain ⟨rfl,rfl⟩ : i = 0 ∧ j = 1 := by omega
  simp

theorem selectedV7242Class (n : ℕ) (W : Mat242 → G)
    (h : simple242 (n+1) W) (c : cob242 (n+1) W = 0) :
    ∃ (x : G) (f : Mat242 → G), simple242 n f ∧ W = rep242 n x + cob242 n f := by
  match n with
  | 0 =>
    refine ⟨W 0,0,selectedV7242Simple.mpr (by intros; rfl),?_⟩
    funext a
    have e : W a = W 0 := selectedV7242Simple.mp h _ _ ⟨0,by intros; omega⟩
    simp [rep242,cob242,alt242,e]
  | 1 =>
    have r := congrFun c 0
    change alt242 3 (fun _ => W 0) = 0 at r
    norm_num [alt242,Fin.sum_univ_three] at r
    refine ⟨0,0,selectedV7242Simple.mpr (by intros; rfl),?_⟩
    funext a; rw [selectedV7242Tiny W h a,r]; simp [rep242,cob242,alt242]
  | n+2 =>
    obtain ⟨L,j,l,k,y⟩ := selectedV7242Normalize (n+2) W 0 h c rfl
    obtain ⟨g,f,b,e,m,d⟩ := selectedV7242Lower n L j l k
    have w : ∃ (x : G) (P : Mat242 → G), simple242 (n+2) P ∧ cup242 g =
        rep242 (n+2) x + cob242 (n+2) P := by
      cases n with
      | zero =>
        have a : g = rep242 0 (g 0) :=
          funext fun r => selectedV7242Simple.mp b _ 0 ⟨0,by intros; omega⟩
        refine ⟨g 0,0,selectedV7242Simple.mpr (by intros; rfl),?_⟩
        rw [rep242,← a]
        funext r; simp [cob242,alt242]
      | succ n =>
        obtain ⟨x,u,v,t⟩ := selectedV7242Class (n+1) g b e
        refine ⟨x,cup242 u,selectedV7242CupGood v,?_⟩
        rw [t,rep242,selectedV7242CupD]
        funext r; simp [cup242,smul_add]
    obtain ⟨x,P,u,v⟩ := w
    refine ⟨x,fun a => P a + f a + W 0,selectedV7242Simple.mpr (fun a b e => by
      rw [selectedV7242Simple.mp u a b e,selectedV7242Simple.mp m a b e]),?_⟩
    conv => lhs; rw [y,d,v]
    funext r
    simp only [Pi.add_apply,cob242,alt242,smul_add,Finset.sum_add_distrib]
    abel

theorem selectedV7242Nonzero (k : ℕ) (x : G) (f : Mat242 → G)
    (h : simple242 (2*k+2) f) (c : cob242 (2*k+2) f = rep242 (2*k+2) x) : x = 0 := by
  induction k generalizing f with
  | zero =>
    let a : Mat242 := fun i _ => if i = 1 then 1 else 0
    have t : tri242 a = 1 := by norm_num [tri242,a]
    have e := congrFun c a
    have y := congrFun c 0
    have m (b : Mat242) : cob242 2 f b = f 0 := by
      have z (i : ℕ) : f (res242 i b) = f 0 := selectedV7242Tiny f h _
      unfold cob242
      rw [selectedV7242Next,selectedV7242Next,selectedV7242Next]
      simp [z,alt242]
    change cob242 2 f a = tri242 a • x at e
    change cob242 2 f 0 = tri242 0 • x at y
    rw [m,t,one_smul] at e
    rw [m,show tri242 0 = 0 by simp [tri242],zero_smul] at y
    exact e.symm.trans y
  | succ k ih =>
    rw [Nat.mul_succ] at h c
    obtain ⟨L,b,r,d,_⟩ := selectedV7242Normalize (2*k+3) f _ h c (by
      rw [rep242,cup242,show tri242 0 = 0 by simp [tri242],zero_smul])
    rw [rep242] at d
    obtain ⟨_,g,_,j,y,_⟩ := selectedV7242Peel (2*k+1) L _ b r d
    exact ih g j y.symm


def paste242 (F H : C(Cylinder231 n,U)) (z : Cylinder231 n) :=
  if z.1.val ≤ 1/2 then F (clip232 (2*z.1.val),z.2) else H (clip232 (2*z.1.val-1),z.2)

theorem selectedV7242Paste (F H : C(Cylinder231 n,U)) (b : ∀ y, F (1,y) = H (0,y)) :
    Continuous (paste242 F H) := by
  unfold paste242
  apply continuous_if_le (continuous_subtype_val.comp continuous_fst) continuous_const
  · exact (F.continuous.comp ((selectedV7232Clip.comp
      (continuous_const.mul (continuous_subtype_val.comp continuous_fst))).prodMk continuous_snd)).continuousOn
  · exact (H.continuous.comp ((selectedV7232Clip.comp
      ((continuous_const.mul (continuous_subtype_val.comp continuous_fst)).sub continuous_const)).prodMk
      continuous_snd)).continuousOn
  intro z h
  change z.1.val = 1/2 at h
  rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,b]

theorem selectedV7242Ends (F H : C(Cylinder231 n,U)) (y : D n) :
    paste242 F H (0,y) = F (0,y) ∧ paste242 F H (1,y) = H (1,y) := by
  simp only [paste242,show (0:I).val = 0 from rfl,show (1:I).val = 1 from rfl,
    mul_zero,selectedV7232Ends.1,if_pos (by norm_num : (0:ℝ) ≤ 1/2),
    if_neg (by norm_num : ¬(1:ℝ) ≤ 1/2),show (2:ℝ)*1-1 = 1 by norm_num,selectedV7232Ends.2,and_self]

def canon242 (s : Sim231 U (n+2)) := real242 n (mat242 s)
theorem selectedV7242Canon (s : Sim231 U (n+3)) (i : Fin (n+4)) :
    face231 (canon242 s) i = canon242 (face231 s i) := by
  unfold canon242
  rw [selectedV7242Face]
  exact (selectedV7242Real _ _ _ (selectedV7242Label s i)).symm

theorem selectedV7242Move (n : ℕ) :
    ∃ (M : Sim231 U (n+2) → C(Cylinder231 (n+2),U)) (S : Sim231 U (n+1) → C(Cylinder231 (n+1),U)),
      ∀ s, (∀ y, M s (0,y) = s y) ∧ (∀ y, M s (1,y) = canon242 s y) ∧
        ∀ i t y, M s (t,face228 i y) = S (face231 s i) (t,y) := by
  induction n with
  | zero =>
    let F := F231 (X := U) O
    let E := E231 (X := U) O
    let C₀ := ContinuousMap.const (Cylinder231 1) O
    refine ⟨fun s => ⟨paste242 (F s) (stage238 s),
      selectedV7242Paste _ _ (fun y => ((selectedV7238Stage s).1 y).symm)⟩,
      fun s => ⟨paste242 (E s) C₀,selectedV7242Paste _ _ (selectedV7231Edge (X := U) O s).choose_spec.1.2.1⟩,?_⟩
    intro s
    have v := (selectedV7231Triangle (X := U) O s).choose_spec
    refine ⟨fun y => (selectedV7242Ends _ _ _).1.trans (v.1 y),fun y =>
      (selectedV7242Ends _ _ _).2.trans (((selectedV7238Stage s).2.1 y).trans ?_),?_⟩
    · change _ = (tile238 (tri242 (mat242 s))).val y
      rw [selectedV7242Tag]
    intro i t y
    change paste242 (F s) _ _ = paste242 (E _) _ _
    unfold paste242
    split
    · exact v.2.1 i _ _
    exact (selectedV7238Stage s).2.2 i _ _
  | succ n ih =>
    obtain ⟨M,S,h⟩ := ih
    have u (s : Sim231 U (n+3)) : ∃ H : C(Cylinder231 (n+3),U), (∀ y, H (0,y) = s y) ∧
        ∀ i t y, H (t,face228 i y) = M (face231 s i) (t,y) := by
      apply selectedV7231Extend s (fun i => M (face231 s i)) (fun i => (h _).1)
      intro i j l t y
      have e : face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
        ContinuousMap.ext fun z => congrArg s (selectedV7228Square i j l z)
      rw [(h _).2.2,(h _).2.2,e]
    choose H a b using u
    have v (s : Sim231 U (n+3)) (i : Fin (n+4)) : face231 (end234 (H s)) i = face231 (canon242 s) i := by
      rw [selectedV7242Canon]
      exact ContinuousMap.ext fun y => (b s i 1 y).trans ((h _).2.1 y)
    choose K d e l using fun s : Sim231 U (n+3) =>
      selectedV7242Relative _ _ (v s) ((level242 n).vertex _)
    let A (s : Sim231 U (n+2)) : C(Cylinder231 (n+2),U) :=
      ⟨fun z => canon242 s z.2,(canon242 s).continuous.comp continuous_snd⟩
    refine ⟨fun s => ⟨paste242 (H s) (K s),selectedV7242Paste _ _ (fun y => (d s y).symm)⟩,
      fun s => ⟨paste242 (M s) (A s),selectedV7242Paste _ _ (h s).2.1⟩,?_⟩
    intro s
    refine ⟨fun y => (selectedV7242Ends _ _ _).1.trans (a s y),
      fun y => (selectedV7242Ends _ _ _).2.trans (e s y),?_⟩
    intro i t y
    change paste242 (H s) _ _ = paste242 (M _) _ _
    unfold paste242
    split
    · exact b s i _ _
    rw [l,selectedV7242Canon]
    rfl


def read242 (n : ℕ) (f : Mat242 → G) : Ch231 U n →+ G :=
  extend231 (X := U) (fun s => f (mat242 s))

theorem selectedV7242Read (f : Mat242 → G) (h : simple242 (n+1) f) :
    (read242 n f).comp (boundary236 U n) = read242 (n+1) (cob242 (n+1) f) := by
  apply selectedV7231Ext
  intro s
  simp only [AddMonoidHom.comp_apply,boundary236,read242,selectedV7231Basis,map_sum,map_zsmul,cob242,alt242]
  exact Finset.sum_congr rfl fun i _ => congrArg ((-1:ℤ)^i.val • ·)
    (selectedV7242Simple.mp h _ _ (selectedV7242Label s i))

def eval242 (n : ℕ) (W : Ch231 U (n+2) →+ G) (a : Mat242) := W (B (real242 n a))

theorem selectedV7242Eval (n : ℕ) (W : Ch231 U (n+2) →+ G) :
    simple242 (n+3) (eval242 n W) ∧
      cob242 (n+3) (eval242 n W) = eval242 (n+1) (W.comp (boundary236 U (n+2))) := by
  refine ⟨selectedV7242Simple.mpr (fun a b e => congrArg (fun s => W (B s)) (selectedV7242Real n a b e)),?_⟩
  funext a
  simp only [eval242,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
    selectedV7242Face,cob242,alt242]

def form242 (n : ℕ) (x : G) := read242 n (rep242 n x)
def power242 (n : ℕ) := form242 n (1:ℤ)

theorem selectedV7242Closed (n : ℕ) (x : G) (c : Ch231 U (n+1)) :
    form242 n x (boundary236 U n c) = 0 := by
  have e := selectedV7242Read _ (selectedV7242Rep n x).1
  rw [(selectedV7242Rep n x).2] at e
  have t : read242 (n+1) (0 : Mat242 → G) = 0 := by
    apply selectedV7231Ext; intro s
    rw [read242,selectedV7231Basis]; rfl
  rw [t] at e
  exact DFunLike.congr_fun e c

theorem selectedV7242Scalar (n : ℕ) (x : G) (c : Ch231 U n) :
    form242 n x c = power242 n c • x := by
  let J : ℤ →+ G := ⟨⟨fun k => k • x,zero_zsmul _⟩,fun _ _ => add_zsmul _ _ _⟩
  have e (d : ℕ) (a : Mat242) : rep242 d x a = rep242 d (1:ℤ) a • x := by
    induction d using Nat.twoStepInduction generalizing a with
    | zero => exact (one_zsmul x).symm
    | one => exact (zero_zsmul x).symm
    | more d h _ =>
      rw [rep242,rep242,cup242,cup242,h,zsmul_eq_mul,Int.cast_id,mul_smul]
  have h : form242 n x = J.comp (power242 n) := by
    apply selectedV7231Ext; intro s
    simp only [form242,power242,read242,AddMonoidHom.comp_apply,selectedV7231Basis]
    exact e _ _
  exact DFunLike.congr_fun h c

theorem selectedV7242Universal (n : ℕ) (W : Ch231 U (n+2) →+ G)
    (h : ∀ c, W (boundary236 U (n+2) c) = 0) :
    ∃ (x : G) (P : Ch231 U (n+1) →+ G), ∀ c,
      W c = power242 (n+2) c • x + P (boundary236 U (n+1) c) := by
  obtain ⟨b,e⟩ := selectedV7242Eval n W
  obtain ⟨x,f,u,k⟩ := selectedV7242Class (n+2) _ b (e.trans (funext fun _ => h _))
  obtain ⟨M,S,l⟩ := selectedV7242Move n
  let Q := extend231 (X := U) (fun t => W (prism239 (S t)))
  let P := read242 (n+1) f - Q
  have m : W = form242 (n+2) x + P.comp (boundary236 U (n+1)) := by
    apply selectedV7231Ext; intro s
    have y := h (prism239 (M s))
    have a (i) : wall239 (M s) i = S (face231 s i) := ContinuousMap.ext fun z => (l s).2.2 i z.1 z.2
    rw [selectedV7239Prism _ s (canon242 s) (l s).1 (l s).2.1,map_sub,map_sub,map_sum] at y
    simp only [map_zsmul,a] at y
    have v : W (B (canon242 s)) = form242 (n+2) x (B s) + read242 (n+1) f (boundary236 U (n+1) (B s)) := by
      have d := DFunLike.congr_fun (selectedV7242Read f u) (B s)
      change read242 (n+1) f (boundary236 U (n+1) (B s)) = extend231 (X := U) (fun t : Sim231 U (n+2) => cob242 (n+2) f (mat242 t)) (B s) at d
      rw [selectedV7231Basis] at d
      rw [d,form242,read242,selectedV7231Basis]
      exact congrFun k (mat242 s)
    rw [v] at y
    simp only [AddMonoidHom.add_apply,AddMonoidHom.comp_apply,P,AddMonoidHom.sub_apply]
    have z : Q (boundary236 U (n+1) (B s)) =
        ∑ i : Fin (n+3), (-1:ℤ)^i.val • W (prism239 (S (face231 s i))) := by
      simp only [boundary236,selectedV7231Basis,map_sum,map_zsmul,Q]
    rw [z,← sub_eq_zero]
    exact Eq.trans (by abel) ((congrArg Neg.neg y).trans neg_zero)
  refine ⟨x,P,fun c => ?_⟩
  rw [m,AddMonoidHom.add_apply,selectedV7242Scalar]; rfl

theorem selectedV7242Primitive (k : ℕ) (x : G) (P : Ch231 U (2*k+3) →+ G)
    (h : ∀ c, form242 (2*k+4) x c = P (boundary236 U (2*k+3) c)) : x = 0 := by
  obtain ⟨b,e⟩ := selectedV7242Eval (2*k+1) P
  apply selectedV7242Nonzero (k+1) x (eval242 (2*k+1) P) (by rw [Nat.mul_succ]; exact b)
  rw [Nat.mul_succ,e]
  funext a
  unfold eval242
  rw [AddMonoidHom.comp_apply,← h,form242,read242,selectedV7231Basis]
  exact selectedV7242Simple.mp (selectedV7242Rep (2*k+4) x).1 _ _ (selectedV7242Recover _ a)


abbrev Raw242 (n : ℕ) := (Ch231 U n) ⧸ (boundary236 U n).range
def raw242 (n : ℕ) := QuotientAddGroup.mk' (boundary236 U n).range
def test242 (n : ℕ) : Raw242 n →+ ℤ :=
  QuotientAddGroup.lift _ (power242 n) (by
    rintro _ ⟨c,rfl⟩
    exact selectedV7242Closed n 1 c)

def edge242 (n : ℕ) : Raw242 (n+1) →+ Ch231 U n :=
  QuotientAddGroup.lift _ (boundary236 U n) (by
    rintro _ ⟨c,rfl⟩
    exact selectedV7236Complex c)

theorem selectedV7242Raw (n : ℕ) :
    ∃ (g : Raw242 (n+2)) (P : Ch231 U (n+1) →+ Raw242 (n+2)), ∀ c,
      raw242 (n+2) c = power242 (n+2) c • g + P (boundary236 U (n+1) c) :=
  selectedV7242Universal n _ (fun c => (QuotientAddGroup.eq_zero_iff _).mpr ⟨c,rfl⟩)

theorem selectedV7242Generator (k : ℕ) :
    ∃ z : Cy236 U (2*k+3), power242 (2*k+4) z.val = 1 ∧
      ∀ v : Cy236 U (2*k+3), (QuotientAddGroup.mk v : H236 U (2*k+3)) =
        power242 (2*k+4) v.val • (QuotientAddGroup.mk z : H236 U (2*k+3)) := by
  obtain ⟨g,P,h⟩ := selectedV7242Raw (2*k+2)
  let E := edge242 (2*k+3)
  let T := test242 (2*k+4)
  have a : E g = 0 := by
    apply selectedV7242Primitive k _ (AddMonoidHom.id _ - E.comp P)
    intro c
    have y := congrArg E (h c)
    rw [map_add,map_zsmul] at y
    change boundary236 U (2*k+3) c = _ at y
    rw [selectedV7242Scalar,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply]
    exact (eq_sub_of_add_eq y.symm)
  have b : T g = 1 := by
    apply sub_eq_zero.mp
    apply selectedV7242Primitive k _ (-(T.comp P))
    intro c
    have y := congrArg T (h c)
    rw [map_add,map_zsmul] at y
    change power242 (2*k+4) c = _ at y
    rw [selectedV7242Scalar,smul_sub,zsmul_eq_mul,zsmul_eq_mul,Int.cast_id,mul_one,
      AddMonoidHom.neg_apply,AddMonoidHom.comp_apply]
    rw [zsmul_eq_mul,Int.cast_id] at y
    change power242 (2*k+4) c = power242 (2*k+4) c * T g + T (P (boundary236 U (2*k+3) c)) at y
    linarith
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (boundary236 U (2*k+4)).range g
  let z : Cy236 U (2*k+3) := ⟨c,a⟩
  refine ⟨z,b,?_⟩
  intro v
  have e := h v.val
  rw [show boundary236 U (2*k+3) v.val = 0 from v.property,map_zero,add_zero] at e
  let l := power242 (2*k+4) v.val
  have m : raw242 (2*k+4) (v.val - l • c) = 0 := by
    rw [map_sub,map_zsmul]
    exact sub_eq_zero.mpr e
  change (QuotientAddGroup.mk' (Bd236 U (2*k+3))) v =
    l • (QuotientAddGroup.mk' (Bd236 U (2*k+3))) z
  rw [← map_zsmul,← sub_eq_zero,← map_sub]
  exact (QuotientAddGroup.eq_zero_iff _).mpr ((QuotientAddGroup.eq_zero_iff _).mp m :
    v.val - l • c ∈ (boundary236 U (2*k+4)).range)

def pair242 (n : ℕ) : H236 U n →+ ℤ :=
  QuotientAddGroup.lift (Bd236 U n) ((power242 (n+1)).comp (Cy236 U n).subtype) (by
    intro c h
    obtain ⟨u,hu⟩ := h
    change boundary236 U (n+1) u = c.val at hu
    change power242 (n+1) c.val = 0
    rw [← hu]
    exact selectedV7242Closed _ _ _)

theorem selectedV7242Even (k : ℕ) : Function.Bijective (pair242 (2*k+3)) := by
  obtain ⟨z,a,b⟩ := selectedV7242Generator k
  let u : H236 U (2*k+3) := QuotientAddGroup.mk z
  have e : pair242 (2*k+3) u = 1 := a
  have d (x : H236 U (2*k+3)) : x = pair242 (2*k+3) x • u := by
    obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 U (2*k+3)) x
    exact b v
  constructor
  · intro x y h
    exact (d x).trans ((congrArg (· • u) h).trans (d y).symm)
  intro x
  exact ⟨x • u,by rw [map_zsmul,e,zsmul_eq_mul,Int.cast_id,mul_one]⟩

def even242 (k : ℕ) : (functor236 (2*k+3)).obj U ≃+ ℤ :=
  (comparison236 _ U).symm.trans (AddEquiv.ofBijective _ (selectedV7242Even k))

theorem selectedV7242Six : Nonempty ((functor236 5).obj U ≃+ ℤ) := ⟨even242 1⟩

theorem selectedV7242OddRep (k : ℕ) (x : G) : rep242 (2*k+1) x = 0 := by
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [show 2*(k+1)+1=2*k+1+2 by omega,rep242,ih]
    funext a; simp [cup242]

theorem selectedV7242Odd (k : ℕ) : Subsingleton ((functor236 (2*k+2)).obj U) := by
  obtain ⟨g,P,h⟩ := selectedV7242Raw (2*k+1)
  have m (y : (functor236 (2*k+2)).obj U) : y = 0 := by
    obtain ⟨x,rfl⟩ := (comparison236 (2*k+2) U).surjective y
    obtain ⟨v,rfl⟩ := QuotientAddGroup.mk'_surjective (Bd236 U (2*k+2)) x
    have t : power242 (2*k+3) = 0 := by
      unfold power242 form242
      rw [show 2*k+3 = 2*(k+1)+1 by omega,selectedV7242OddRep]
      apply selectedV7231Ext; intro s; rw [read242,selectedV7231Basis]; rfl
    have e := h v.val
    rw [show boundary236 U (2*k+2) v.val = 0 from v.property,map_zero,add_zero,t,
      AddMonoidHom.zero_apply,zero_zsmul] at e
    rw [← map_zero (comparison236 (2*k+2) U)]
    apply congrArg
    exact (QuotientAddGroup.eq_zero_iff _).mpr ((QuotientAddGroup.eq_zero_iff _).mp e :
      v.val ∈ (boundary236 U (2*k+3)).range)
  exact ⟨fun x y => (m x).trans (m y).symm⟩


theorem selectedV7242D1 (c : Ch231 U 1) : boundary236 U 0 c = bd235 c := by
  have e : boundary236 U 0 = bd235 := by
    apply selectedV7231Ext; intro s
    rw [boundary236,bd235,selectedV7231Basis,selectedV7231Basis,Fin.sum_univ_two]
    norm_num [sub_eq_add_neg]
  exact DFunLike.congr_fun e c

theorem selectedV7242D2 (c : Ch231 U 2) : boundary236 U 1 c = dTwo231 U c := by
  have e : boundary236 U 1 = dTwo231 U := by
    apply selectedV7231Ext; intro s
    rw [boundary236,dTwo231,selectedV7231Basis,selectedV7231Basis,Fin.sum_univ_three]
    norm_num
    abel
  exact DFunLike.congr_fun e c

theorem selectedV7242LowZero (W : Ch231 U 0 →+ G) (h : ∀ c, W (boundary236 U 0 c) = 0) :
    W = form242 0 (W (B root235)) := by
  apply selectedV7231Ext; intro s
  have l := h (B (spoke235 s))
  rw [selectedV7242D1,selectedV7235Spoke,map_sub] at l
  rw [form242,read242,selectedV7231Basis]
  exact (sub_eq_zero.mp l).symm

theorem selectedV7242LowOne (W : Ch231 U 1 →+ G) (h : ∀ c, W (boundary236 U 1 c) = 0) :
    W = (-(W.comp join235)).comp (boundary236 U 0) := by
  apply selectedV7231Ext; intro s
  have a := h (B (flat235 2))
  rw [selectedV7242D2,dTwo231,selectedV7231Basis] at a
  change W (B (flat235 1) + B (flat235 1) - B (flat235 1)) = 0 at a
  rw [add_sub_cancel_right] at a
  have b := h (fill235 (B s))
  rw [selectedV7242D2,fill235,selectedV7231Basis,map_add,selectedV7235Panel] at b
  have k : dTwo231 U (B (flat235 2)) = B (flat235 1) := by
    rw [dTwo231,selectedV7231Basis]
    exact add_sub_cancel_right _ _
  rw [k,map_add,map_add,map_sub,a,sub_zero,add_zero] at b
  rw [AddMonoidHom.comp_apply,AddMonoidHom.neg_apply,AddMonoidHom.comp_apply,selectedV7242D1]
  exact eq_neg_of_add_eq_zero_left b

theorem selectedV7242Second (x : G) (P : Ch231 U 1 →+ G)
    (h : ∀ c, form242 2 x c = P (boundary236 U 1 c)) : x = 0 := by
  let z := B (tile238 1).val - B (tile238 0).val
  have a : boundary236 U 1 z = 0 := by
    unfold z
    rw [selectedV7242D2,map_sub,dTwo231,selectedV7231Basis,selectedV7231Basis]
    have u (k : ℤ) (i : Fin 3) : face231 (tile238 k).val i = ContinuousMap.const _ O := (tile238 k).property i
    simp only [u,sub_self]
  have e := h z
  rw [a,map_zero] at e
  simpa only [z,map_sub,form242,read242,selectedV7231Basis,rep242,cup242,
    selectedV7242Tag,selectedV7240Tile,one_zsmul,zero_smul,sub_zero] using e


abbrev Co242 (n : ℕ) := Ch231 U n →+ ℤ
def del242 (F : Co242 n) := F.comp (boundary236 U n)
def win242 (F : Co242 n) (s : Sim231 U p) (x : ℕ → Fin (p+1)) :=
  F (B (pack242 s (fun i => x i.val)))
def adv242 {T : Type} (n : ℕ) (x : ℕ → T) : ℕ → T := fun i => x (n+i)
def aw242 (F : Co242 p) (H : Co242 q) : Co242 (p+q) :=
  extend231 (X := U) (fun s => win242 F s (ix242 (p+q)) * win242 H s (adv242 p (ix242 (p+q))))

theorem selectedV7242Win (F : Co242 n) (s : Sim231 U p) {x y : ℕ → Fin (p+1)}
    (h : ∀ i, i ≤ n → x i = y i) : win242 F s x = win242 F s y := by
  unfold win242
  rw [show (fun i : Fin (n+1) => x i.val) = (fun i => y i.val) from funext fun i => h _ (by omega)]

theorem selectedV7242Id (F : Co242 n) (s : Sim231 U n) : win242 F s (ix242 n) = F (B s) := by
  unfold win242
  have e : (fun i : Fin (n+1) => ix242 n i.val) = id := by
    funext i; apply Fin.ext; exact min_eq_left (by omega)
  rw [e,show pack242 s (m := n) id = s by
    apply ContinuousMap.ext; intro y
    change s (M₀ id y) = _
    rw [_root_.stdSimplex.map_id_apply]]

theorem selectedV7242Window (F : Co242 n) (s : Sim231 U p) (x : ℕ → Fin (p+1)) (y : ℕ → Fin (q+1)) :
    win242 F (pack242 s (m := q) (fun i => x i.val)) y =
      win242 F s (fun j => x (y j).val) := by
  unfold win242
  apply congrArg F
  apply congrArg (basis231 (X := U))
  apply ContinuousMap.ext; intro z
  change s (M₀ (fun i : Fin (q+1) => x i.val) (M₀ (fun i : Fin (n+1) => y i.val) z)) = _
  rw [_root_.stdSimplex.map_comp_apply]; rfl

theorem selectedV7242AW (F : Co242 p) (H : Co242 q) (s : Sim231 U n) (x : ℕ → Fin (n+1)) :
    win242 (aw242 F H) s x = win242 F s x * win242 H s (adv242 p x) := by
  rw [win242,aw242,selectedV7231Basis,selectedV7242Window,selectedV7242Window]
  congr 1
  · apply selectedV7242Win; intro i h
    simp only [ix242,min_eq_left (by omega : i ≤ p+q)]
  apply selectedV7242Win; intro i h
  simp only [ix242,adv242,min_eq_left (by omega : p+i ≤ p+q)]

theorem selectedV7242Del (F : Co242 p) (s : Sim231 U n) (x : ℕ → Fin (n+1)) :
    win242 (del242 F) s x = alt242 (p+2) (fun i => win242 F s (x ∘ skip242 i)) := by
  simp only [win242,del242,AddMonoidHom.comp_apply,boundary236,selectedV7231Basis,map_sum,map_zsmul,
    selectedV7242Pack,alt242]
  apply Finset.sum_congr rfl; intro i _
  have e : (fun j : Fin (p+2) => x j.val) ∘ i.succAbove =
      (fun j : Fin (p+1) => (x ∘ skip242 i.val) j.val) := by
    funext j; simp only [Function.comp_apply,selectedV7239Skip,skip242]
  rw [e]

theorem selectedV7242Leibniz (F : Co242 p) (H : Co242 q) (s : Sim231 U n) (x : ℕ → Fin (n+1)) :
    win242 (del242 (aw242 F H)) s x =
      win242 (aw242 (del242 F) H) s x + (-1:ℤ)^p * win242 (aw242 F (del242 H)) s x := by
  let f (i : ℕ) := win242 F s (x ∘ skip242 i)
  let g (i : ℕ) := win242 H s (adv242 p x ∘ skip242 i)
  let A := win242 F s x
  let C := win242 H s (adv242 (p+1) x)
  let t (i : ℕ) := win242 (aw242 F H) s (x ∘ skip242 i)
  have a : alt242 (p+1) t = alt242 (p+1) f * C := by
    rw [alt242,alt242,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 i.val) = adv242 (p+1) x := by
      funext j; apply congrArg x; unfold skip242; split <;> omega
    unfold t f C
    rw [selectedV7242AW,e,zsmul_eq_mul,zsmul_eq_mul,mul_assoc]
  have b : alt242 (q+1) (fun i => t (p+1+i)) = A * alt242 (q+1) (fun i => g (i+1)) := by
    rw [alt242,alt242,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 (p+1+i.val)) = adv242 p x ∘ skip242 (i.val+1) := by
      funext j
      change x (skip242 _ _) = x (p+skip242 _ _)
      apply congrArg x; unfold skip242; split_ifs <;> omega
    have l : win242 F s (x ∘ skip242 (p+1+i.val)) = A := by
      apply selectedV7242Win; intro j h
      change x (skip242 _ _) = x j
      rw [skip242,if_pos (by omega)]
    unfold t g
    rw [selectedV7242AW,l,e,zsmul_eq_mul,zsmul_eq_mul]; ring
  have r : f (p+1) = A := by
    apply selectedV7242Win; intro j h
    change x (skip242 _ _) = x j
    rw [skip242,if_pos (by omega)]
  have m : g 0 = C := by
    have e : adv242 p x ∘ skip242 0 = adv242 (p+1) x := by
      funext i; change x (p+skip242 _ _) = x _
      apply congrArg x; unfold skip242; split <;> omega
    unfold g C; rw [e]
  rw [selectedV7242Del,selectedV7242AW,selectedV7242AW,selectedV7242Del,selectedV7242Del]
  change alt242 (p+q+2) t = alt242 (p+2) f * C + (-1:ℤ)^p * (A * alt242 (q+2) g)
  rw [show p+q+2=p+1+(q+1) by omega,selectedV7242Split,a,b,selectedV7242Split (p+1) 1,
    selectedV7242Next (q+1),m]
  simp only [show ∀ h : ℕ → ℤ, alt242 1 h = h 0 by simp [alt242],add_zero,r,zsmul_eq_mul,
    Int.cast_id,pow_succ]
  ring


def arr242 (s : Sim231 U n) (x : ℕ → Fin (n+1)) : Mat242 :=
  fun i j => at242 s (x 0) (x i) (x j)

theorem selectedV7242Arr (s : Sim231 U n) (x : ℕ → Fin (n+1)) (i j k : ℕ) :
    curv242 (arr242 s x) i j k = at242 s (x i) (x j) (x k) :=
  (selectedV7242At _ _ _ _ _).symm

theorem selectedV7242Shift (s : Sim231 U n) (x : ℕ → Fin (n+1)) (m : ℕ) :
    equal242 p (arr242 s (adv242 m x)) (fun i j => arr242 s x (m+i) (m+j)) := by
  apply selectedV7242CurveEq
  intro i j k _ _ _
  rw [selectedV7242Arr]
  exact (selectedV7242Arr s x (m+i) (m+j) (m+k)).symm

theorem selectedV7242Form (s : Sim231 U n) (x : ℕ → Fin (n+1)) (p : ℕ) (z : ℤ) :
    win242 (form242 p z) s x = rep242 p z (arr242 s x) := by
  rw [win242,form242,read242,selectedV7231Basis]
  apply selectedV7242Simple.mp (selectedV7242Rep _ _).1
  apply selectedV7242CurveEq
  intro i j k a b c
  rw [selectedV7242Curv,selectedV7242Arr]
  unfold at242
  apply congrArg tag238
  apply ContinuousMap.ext; intro y
  change s (M₀ (fun t : Fin (p+1) => x t.val) (M₀ ![ix242 p i,ix242 p j,ix242 p k] y)) =
    s (M₀ ![x i,x j,x k] y)
  rw [_root_.stdSimplex.map_comp_apply]
  congr 2
  funext t
  have e (l : ℕ) (h : l ≤ p) : (ix242 p l).val = l := min_eq_left h
  fin_cases t
  · exact congrArg x (e i (by omega))
  · exact congrArg x (e j (by omega))
  exact congrArg x (e k (by omega))

theorem selectedV7242Mul (k n : ℕ) (a : Mat242) (x y : ℤ) :
    rep242 (2*k+n) (x*y) a = rep242 (2*k) x a * rep242 n y (fun i j => a (2*k+i) (2*k+j)) := by
  induction k generalizing a with
  | zero =>
    have r (m : ℕ) (b : Mat242) : rep242 m (x*y) b = x * rep242 m y b := by
      induction m using Nat.twoStepInduction generalizing b with
      | zero => rfl
      | one => simp [rep242]
      | more m h _ =>
        rw [rep242,rep242,cup242,cup242,h,zsmul_eq_mul,zsmul_eq_mul]
        ring
    simpa only [Nat.mul_zero,Nat.zero_add,rep242] using r n a
  | succ k ih =>
    rw [Nat.mul_succ,show 2*k+2+n=2*k+n+2 by omega,rep242,rep242,cup242,cup242,ih]
    have e : (fun i j => tail242 (tail242 a) (2*k+i) (2*k+j)) =
        (fun i j => a (2*k+2+i) (2*k+2+j)) := by
      funext i j
      change a (2*k+i+2) (2*k+j+2) = _
      rw [show 2*k+i+2=2*k+2+i by omega,show 2*k+j+2=2*k+2+j by omega]
    rw [e,zsmul_eq_mul,zsmul_eq_mul,mul_assoc]

theorem selectedV7242Powers (k n : ℕ) (x y : ℤ) :
    aw242 (form242 (2*k) x) (form242 n y) = form242 (2*k+n) (x*y) := by
  apply selectedV7231Ext; intro s
  rw [← selectedV7242Id,← selectedV7242Id (form242 (2*k+n) _),selectedV7242AW,
    selectedV7242Form,selectedV7242Form,selectedV7242Form,selectedV7242Mul]
  exact congrArg (_ * ·) (selectedV7242Simple.mp (selectedV7242Rep n y).1 _ _
    (selectedV7242Shift s _ (2*k)))


def dprev242 : (n : ℕ) → Co242 (n-1) →+ Co242 n
  | 0 => 0
  | n+1 => {
    toFun := fun f => del242 (n := n) f
    map_zero' := rfl
    map_add' _ _ := rfl }

def closed242 (n : ℕ) : AddSubgroup (Co242 n) where
  carrier := {W | ∀ c, W (boundary236 U n c) = 0}
  zero_mem' := fun _ => rfl
  add_mem' := by
    intro a b ha hb c
    exact (congrArg₂ (· + ·) (ha c) (hb c)).trans (zero_add _)
  neg_mem' := by
    intro a ha c
    exact (congrArg Neg.neg (ha c)).trans neg_zero

def cobound242 (n : ℕ) := (dprev242 n).range.comap (closed242 n).subtype
abbrev Coh242 (n : ℕ) := (closed242 n) ⧸ cobound242 n

def unit242 (n : ℕ) (z : ℤ) : closed242 n := ⟨form242 n z,selectedV7242Closed _ _⟩
def class242 (n : ℕ) := QuotientAddGroup.mk' (cobound242 n)
def gen242 (n : ℕ) := class242 n (unit242 n 1)

theorem selectedV7242Unit (n : ℕ) (x : ℤ) : unit242 n x = x • unit242 n 1 := by
  apply Subtype.ext; apply AddMonoidHom.ext; intro c
  change form242 n x c = x • power242 n c
  rw [selectedV7242Scalar,zsmul_eq_mul,zsmul_eq_mul,Int.cast_id,Int.cast_id,mul_comm]

theorem selectedV7242Represent (n : ℕ) (W : closed242 n) :
    ∃ x : ℤ, class242 n W = class242 n (unit242 n x) := by
  match n with
  | 0 =>
    exact ⟨W.val (B root235),congrArg (class242 0) (Subtype.ext (selectedV7242LowZero W.val W.property))⟩
  | 1 =>
    refine ⟨0,?_⟩
    rw [selectedV7242Unit,zero_smul,map_zero]
    exact (QuotientAddGroup.eq_zero_iff _).mpr ⟨-(W.val.comp join235),
      (selectedV7242LowOne _ W.property).symm⟩
  | n+2 =>
    obtain ⟨x,P,h⟩ := selectedV7242Universal n W.val W.property
    refine ⟨x,?_⟩
    rw [← sub_eq_zero,← map_sub]
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨P,AddMonoidHom.ext fun c => ?_⟩
    change P (boundary236 U (n+1) c) = W.val c - form242 (n+2) x c
    rw [h,selectedV7242Scalar,add_sub_cancel_left]

theorem selectedV7242Vanishing (k : ℕ) : Subsingleton (Coh242 (2*k+1)) := by
  have h (x : Coh242 (2*k+1)) : x = 0 := by
    obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective _ x
    obtain ⟨t,b⟩ := selectedV7242Represent _ W
    have e : unit242 (2*k+1) t = 0 := by
      apply Subtype.ext
      change form242 (2*k+1) t = 0
      unfold form242
      rw [selectedV7242OddRep]
      apply selectedV7231Ext; intro s
      rw [read242,selectedV7231Basis]; rfl
    exact b.trans ((congrArg (class242 _) e).trans (map_zero _))
  exact ⟨fun x y => (h x).trans (h y).symm⟩

theorem selectedV7242Unique (k : ℕ) (x : ℤ)
    (h : class242 (2*k) (unit242 (2*k) x) = 0) : x = 0 := by
  obtain ⟨P,e⟩ := (QuotientAddGroup.eq_zero_iff _).mp h
  change dprev242 (2*k) P = form242 (2*k) x at e
  match k with
  | 0 =>
    have a := DFunLike.congr_fun e.symm (B root235)
    rw [form242,read242,selectedV7231Basis] at a
    exact a
  | 1 => exact selectedV7242Second x P (fun c => DFunLike.congr_fun e.symm c)
  | k+2 =>
    have m : 2*(k+2) = 2*k+4 := by omega
    revert P
    rw [m]
    intro Q l
    exact selectedV7242Primitive k x Q (fun c => DFunLike.congr_fun l.symm c)

def cyclic242 (k : ℕ) : ℤ →+ Coh242 (2*k) :=
  ⟨⟨fun z => z • gen242 (2*k),zero_zsmul _⟩,fun _ _ => add_zsmul _ _ _⟩

theorem selectedV7242Cycle (k : ℕ) (x : ℤ) :
    cyclic242 k x = class242 (2*k) (unit242 (2*k) x) := by
  rw [selectedV7242Unit,map_zsmul]; rfl

theorem selectedV7242Free (k : ℕ) : Function.Bijective (cyclic242 k) := by
  constructor
  · intro x y e
    apply sub_eq_zero.mp
    apply selectedV7242Unique k
    rw [← selectedV7242Cycle,map_sub,e,sub_self]
  intro x
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective _ x
  obtain ⟨z,e⟩ := selectedV7242Represent _ W
  exact ⟨z,(selectedV7242Cycle _ _).trans e.symm⟩

def cohom242 (k : ℕ) := (AddEquiv.ofBijective _ (selectedV7242Free k)).symm


theorem selectedV7242ClosedWin (F : closed242 p) (s : Sim231 U n) (x : ℕ → Fin (n+1)) :
    win242 (del242 F.val) s x = 0 := F.property _

def prod242 (F : closed242 p) (H : closed242 q) : closed242 (p+q) :=
  ⟨aw242 F.val H.val,by
    have e : del242 (aw242 F.val H.val) = 0 := by
      apply selectedV7231Ext; intro s
      rw [← selectedV7242Id,selectedV7242Leibniz,selectedV7242AW,selectedV7242AW,
        selectedV7242ClosedWin,selectedV7242ClosedWin,zero_mul,mul_zero,mul_zero,add_zero]
      rfl
    exact fun c => DFunLike.congr_fun e c⟩

theorem selectedV7242Left (A F : closed242 p) (H : closed242 q)
    (e : class242 p A = class242 p F) :
    class242 (p+q) (prod242 A H) = class242 (p+q) (prod242 F H) := by
  rw [← sub_eq_zero,← map_sub] at e ⊢
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change dprev242 p P = A.val - F.val at t
  cases p with
  | zero =>
    have a : A = F := Subtype.ext (sub_eq_zero.mp t.symm)
    rw [a,sub_self,map_zero]
  | succ p =>
    change Co242 p at P
    change del242 (n := p) P = A.val - F.val at t
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    change ∃ S, dprev242 (p+1+q) S = aw242 A.val H.val - aw242 F.val H.val
    have r : ∀ (m : ℕ) (u : m = p+q+1) (W : Co242 m),
        (∀ (s : Sim231 U m), W (B s) = win242 (del242 (aw242 P H.val)) s (ix242 m)) →
        ∃ S, dprev242 m S = W := by
      rintro _ rfl W h
      exact ⟨aw242 P H.val,selectedV7231Ext _ _ fun s =>
        (selectedV7242Id (del242 (aw242 P H.val)) s).symm.trans (h s).symm⟩
    apply r _ (by omega)
    intro s
    rw [selectedV7242Leibniz,selectedV7242AW,selectedV7242AW,selectedV7242ClosedWin,mul_zero,mul_zero,
      add_zero,t,AddMonoidHom.sub_apply,← selectedV7242Id,← selectedV7242Id (aw242 F.val H.val),
      selectedV7242AW,selectedV7242AW]
    simp only [win242,AddMonoidHom.sub_apply,sub_mul]

theorem selectedV7242Right (F : closed242 p) (A H : closed242 q)
    (e : class242 q A = class242 q H) :
    class242 (p+q) (prod242 F A) = class242 (p+q) (prod242 F H) := by
  rw [← sub_eq_zero,← map_sub] at e ⊢
  obtain ⟨P,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change dprev242 q P = A.val - H.val at t
  cases q with
  | zero =>
    have a : A = H := Subtype.ext (sub_eq_zero.mp t.symm)
    rw [a,sub_self,map_zero]
  | succ q =>
    change Co242 q at P
    change del242 (n := q) P = A.val - H.val at t
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨(-1:ℤ)^p • aw242 F.val P,?_⟩
    change del242 ((-1:ℤ)^p • aw242 F.val P) = aw242 F.val A.val - aw242 F.val H.val
    apply selectedV7231Ext; intro s
    change (-1:ℤ)^p • del242 (aw242 F.val P) (B s) = _
    rw [← selectedV7242Id,selectedV7242Leibniz,selectedV7242AW,selectedV7242AW,selectedV7242ClosedWin,
      zero_mul,zero_add,t,AddMonoidHom.sub_apply,← selectedV7242Id (aw242 F.val A.val),
      ← selectedV7242Id (aw242 F.val H.val),selectedV7242AW,selectedV7242AW,zsmul_eq_mul,Int.cast_id,
      ← mul_assoc,← mul_pow,neg_one_mul,neg_neg,one_pow,one_mul]
    simp only [win242,AddMonoidHom.sub_apply,mul_sub]
    rfl

theorem selectedV7242Product (k l : ℕ) (F : closed242 (2*k)) (H : closed242 (2*l))
    (x y : ℤ) (e : class242 _ F = cyclic242 k x) (d : class242 _ H = cyclic242 l y) :
    class242 _ (prod242 F H) = class242 _ (unit242 (2*k+2*l) (x*y)) := by
  rw [selectedV7242Cycle] at e d
  rw [selectedV7242Left _ _ H e,selectedV7242Right _ _ _ d]
  exact congrArg (class242 _) (Subtype.ext (selectedV7242Powers k (2*l) x y))


/-- Finite direct sum of the even integral cohomology groups. Odd groups vanish. -/
structure Total242 where
  piece : ∀ k, Coh242 (2*k)
  finite : ∃ s : Finset ℕ, ∀ k, k ∉ s → piece k = 0

def unpack242 (f : Polynomial ℤ) : Total242 where
  piece k := cyclic242 k (f.coeff k)
  finite := ⟨f.support,fun k h => by
    rw [Polynomial.notMem_support_iff.mp h,map_zero]⟩

theorem selectedV7242Total : Function.Bijective unpack242 := by
  constructor
  · intro f g h
    apply Polynomial.ext
    intro k
    exact (selectedV7242Free k).1 (congrArg (fun x : Total242 => x.piece k) h)
  intro x
  obtain ⟨s,h⟩ := x.finite
  let b (k : ℕ) := cohom242 k (x.piece k)
  let f := ∑ i ∈ s, Polynomial.monomial i (b i)
  have a (k : ℕ) : f.coeff k = b k := by
    let L : Polynomial ℤ →+ ℤ := {
      toFun := fun p => p.coeff k
      map_zero' := Polynomial.coeff_zero _
      map_add' := fun _ _ => Polynomial.coeff_add _ _ _ }
    change L f = _
    unfold f
    rw [map_sum,Finset.sum_eq_single k]
    · change (Polynomial.monomial k (b k)).coeff k = _
      simp
    · intro i _ e
      change (Polynomial.monomial i (b i)).coeff k = _
      simp [Polynomial.coeff_monomial,e]
    intro e
    simp [b,h k e]
  refine ⟨f,?_⟩
  have m : (unpack242 f).piece = x.piece := by
    funext k
    change cyclic242 k (f.coeff k) = _
    rw [a]
    exact (cohom242 k).symm_apply_apply _
  have same (u v : Total242) (e : u.piece = v.piece) : u = v := by
    cases u; cases v; congr 1
  exact same _ _ m

def totalEquiv242 : Total242 ≃ Polynomial ℤ := (Equiv.ofBijective unpack242 selectedV7242Total).symm
instance : CommRing Total242 := totalEquiv242.commRing
def ring242 : Total242 ≃+* Polynomial ℤ := totalEquiv242.ringEquiv

def incl242 (k : ℕ) (x : Coh242 (2*k)) : Total242 :=
  unpack242 (Polynomial.monomial k (cohom242 k x))

theorem selectedV7242Monomial (k : ℕ) (x : ℤ) :
    ring242 (incl242 k (cyclic242 k x)) = Polynomial.monomial k x := by
  have h : cohom242 k (cyclic242 k x) = x := (cohom242 k).apply_symm_apply x
  rw [incl242,h]
  exact totalEquiv242.apply_symm_apply _

theorem selectedV7242Piece (k : ℕ) (x : Coh242 (2*k)) :
    (incl242 k x).piece k = x ∧ ∀ j, j ≠ k → (incl242 k x).piece j = 0 := by
  constructor
  · change cyclic242 k ((Polynomial.monomial k (cohom242 k x)).coeff k) = x
    rw [Polynomial.coeff_monomial,if_pos rfl]
    exact (cohom242 k).symm_apply_apply _
  intro j h
  change cyclic242 j ((Polynomial.monomial k (cohom242 k x)).coeff j) = 0
  rw [Polynomial.coeff_monomial,if_neg (Ne.symm h),map_zero]

theorem selectedV7242Plus (k : ℕ) (x y : Coh242 (2*k)) :
    incl242 k (x+y) = incl242 k x + incl242 k y := by
  obtain ⟨i,rfl⟩ := (selectedV7242Free k).2 x
  obtain ⟨j,rfl⟩ := (selectedV7242Free k).2 y
  apply ring242.injective
  rw [← map_add (cyclic242 k),map_add ring242,selectedV7242Monomial,selectedV7242Monomial,selectedV7242Monomial,map_add]

theorem selectedV7242Times (k l : ℕ) (F : closed242 (2*k)) (H : closed242 (2*l)) :
    incl242 k (class242 _ F) * incl242 l (class242 _ H) =
      incl242 (k+l) (cast (congrArg Coh242 (Nat.mul_add 2 k l).symm)
        (class242 _ (prod242 F H))) := by
  obtain ⟨x,h⟩ := (selectedV7242Free k).2 (class242 _ F)
  obtain ⟨y,e⟩ := (selectedV7242Free l).2 (class242 _ H)
  have a (m n : ℕ) (d : m = n) :
      cast (congrArg Coh242 d) (class242 m (unit242 m (x*y))) =
        class242 n (unit242 n (x*y)) := by subst n; rfl
  rw [selectedV7242Product k l F H x y h.symm e.symm,a _ _ (Nat.mul_add 2 k l).symm,← selectedV7242Cycle,← h,← e]
  apply ring242.injective
  rw [map_mul,selectedV7242Monomial,selectedV7242Monomial,selectedV7242Monomial,
    Polynomial.monomial_mul_monomial]

theorem selectedV7242Polynomial :
    ∃ e : Total242 ≃+* Polynomial ℤ, e (incl242 1 (gen242 2)) = Polynomial.X := by
  refine ⟨ring242,?_⟩
  have a : cyclic242 1 1 = gen242 2 := one_zsmul _
  rw [← a,selectedV7242Monomial]
  exact Polynomial.monomial_one_one_eq_X


section Zigzag
local notation "T₂" => (extend231 (X := U) tag238)
local notation "B₁" => (extend231 (X := U) edge240)
local notation "τ" => swap233
local notation "d₂" => dTwo231 U

theorem selectedV7242Zig (c : C233 2) :
    B₁ (d₂ c) = T₂ c + T₂ (τ 2 c) := by
  have h : (B₁).comp (d₂) = T₂ + (T₂).comp (τ 2) := by
    apply selectedV7231Ext; intro s
    simp only [AddMonoidHom.comp_apply,AddMonoidHom.add_apply,dTwo231,swap233,
      selectedV7231Basis,map_sub,map_add]
    exact selectedV7240Correct _
  exact DFunLike.congr_fun h c

def obstruction242 (A : Co242 0) := A (B root235) + A (τ 0 (B root235))

theorem selectedV7242Zag :
    ∃ A : Co242 0, ∀ c, A (bd235 c) = B₁ c - B₁ (τ 1 c) := by
  let R := B₁ - (B₁).comp (τ 1)
  have h (c) : R (boundary236 U 1 c) = 0 := by
    rw [selectedV7242D2]
    change B₁ (d₂ c) - B₁ (τ 1 (d₂ c)) = 0
    rw [← show d₂ (τ 2 c) = τ 1 (d₂ c) from DFunLike.congr_fun selectedV7233Two c,
      selectedV7242Zig,selectedV7242Zig,selectedV7235Swap,add_comm,sub_self]
  refine ⟨-(R.comp join235),fun c => ?_⟩
  rw [← selectedV7242D1]
  exact (DFunLike.congr_fun (selectedV7242LowOne R h) c).symm

theorem selectedV7242Final (A : Co242 0) (h : ∀ c, A (bd235 c) = B₁ c - B₁ (τ 1 c))
    (c : C233 0) :
    A c + A (τ 0 c) = aug235 c * obstruction242 A := by
  let L := A + A.comp (τ 0)
  have z (t) : L (boundary236 U 0 t) = 0 := by
    rw [selectedV7242D1]
    change A (bd235 t) + A (τ 0 (bd235 t)) = 0
    rw [← selectedV7235Commute,h,h,selectedV7235Swap]
    abel
  have a := DFunLike.congr_fun (selectedV7242LowZero L z) c
  rw [selectedV7242Scalar,zsmul_eq_mul,Int.cast_id] at a
  exact a

theorem selectedV7242OddTrans (A : Co242 0) (h : ∀ c, A (bd235 c) = B₁ c - B₁ (τ 1 c)) :
    ¬ ∃ k : ℤ, obstruction242 A = 2*k := by
  rintro ⟨k,hk⟩
  let z : Z231 U := cell231 (X := U) O (tile238 1)
  obtain ⟨x,e⟩ := selectedV7235IndexOne.2 (QuotientAddGroup.mk z)
  obtain ⟨c,t,m,rfl⟩ := selectedV7235Lift x
  have a : T₂ c - T₂ (τ 2 c) = 1 := by
    have y := congrArg (pair233 tag238 selectedV7240Tag) e
    change T₂ (c - τ 2 c) = T₂ (B (tile238 1).val - B (zeroRed231 (X := U) O).val) at y
    have l : tag238 (zeroRed231 (X := U) O).val = 0 := by
      rw [tag238,selectedV7231Fix,num238,selectedV7232Zero,map_zero]
    rw [map_sub,map_sub,selectedV7231Basis,selectedV7231Basis,selectedV7240Tile,l,sub_zero] at y
    exact y
  have b := selectedV7242Zig c
  rw [m,norm235,map_add] at b
  have r : bd235 t + τ 0 (bd235 t) = 0 := by
    rw [← selectedV7235Commute,← map_add]
    exact (congrArg bd235 m.symm).trans (selectedV7235Zero c)
  have l := selectedV7242Final A h (take235 (bd235 t))
  rw [hk,mul_left_comm] at l
  have u := congrArg A (selectedV7235Half _ r)
  rw [map_sub,h] at u
  omega

theorem selectedV7242Transgression :
    ∃ A : Co242 0, (∀ c, A (bd235 c) = B₁ c - B₁ (τ 1 c)) ∧
      ∀ m : ℤ, (m * obstruction242 A) • postnikov207 =
        obstruction240 (m • number234.toAddMonoidHom) := by
  obtain ⟨A,h⟩ := selectedV7242Zag
  refine ⟨A,h,fun m => ?_⟩
  have k := selectedV7242OddTrans A h
  have u : obstruction242 A • postnikov207 = postnikov207 := by
    have a : obstruction242 A • postnikov207 ≠ 0 := by
      intro l
      apply k
      have e := selectedV7240Parity (obstruction242 A • number234.toAddMonoidHom)
      rw [map_zsmul,selectedV7240Primitive] at e
      simpa only [AddMonoidHom.smul_apply,AddEquiv.coe_toAddMonoidHom,
        AddEquiv.apply_symm_apply,zsmul_eq_mul,Int.cast_id,mul_one] using e.mp l
    exact (selectedV7238Dichotomy _).resolve_left a
  rw [mul_smul,u,map_zsmul,selectedV7240Primitive]



/-- Periodic C₂ resolution with the sign twist. The three equations are the
successive cochain lifts defining the transgression in bidegree (0,2). -/
def lifts242 (W : closed242 2) (L : Co242 1) (A : Co242 0) (d : ℤ) :=
  (∀ c, L (d₂ c) = W.val c + W.val (τ 2 c)) ∧
  (∀ c, A (bd235 c) = L c - L (τ 1 c)) ∧
  ∀ c, A c + A (τ 0 c) = aug235 c * d

theorem selectedV7242TagForm (m : ℤ) : (unit242 2 m).val = m • T₂ := by
  apply selectedV7231Ext; intro s
  change form242 2 m (B s) = m • T₂ (B s)
  simp only [form242,read242,selectedV7231Basis,rep242,cup242,selectedV7242Tag,zsmul_eq_mul,Int.cast_id]
  ring

theorem selectedV7242Lifts (W : closed242 2) (m : ℤ) (e : class242 2 W = cyclic242 1 m) :
    ∃ (L : Co242 1) (A : Co242 0) (d : ℤ), lifts242 W L A d ∧
      d • postnikov207 = obstruction240 (m • number234.toAddMonoidHom) := by
  rw [selectedV7242Cycle,← sub_eq_zero,← map_sub] at e
  obtain ⟨P,u⟩ := (QuotientAddGroup.eq_zero_iff _).mp e
  change del242 (n := 1) P = W.val - (unit242 2 m).val at u
  rw [selectedV7242TagForm] at u
  have y (c : C233 2) : P (d₂ c) = W.val c - m • T₂ c := by
    rw [← selectedV7242D2]; exact DFunLike.congr_fun u c
  obtain ⟨A,h,z⟩ := selectedV7242Transgression
  refine ⟨m • B₁ + P + P.comp (τ 1),m • A,m * obstruction242 A,⟨?_,?_,?_⟩,z m⟩
  · intro c
    simp only [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,AddMonoidHom.comp_apply,
      selectedV7242Zig,← show d₂ (τ 2 c) = τ 1 (d₂ c) from DFunLike.congr_fun selectedV7233Two c,
      y,smul_add]
    abel
  · intro c
    simp only [AddMonoidHom.add_apply,AddMonoidHom.smul_apply,AddMonoidHom.comp_apply,
      selectedV7235Swap,h,smul_sub]
    abel
  intro c
  simp only [AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id]
  rw [← mul_add,selectedV7242Final A h]
  ring

theorem selectedV7242Independent (W : closed242 2) {L M : Co242 1} {A C : Co242 0} {d e : ℤ}
    (h : lifts242 W L A d) (k : lifts242 W M C e) :
    d • postnikov207 = e • postnikov207 := by
  have a (t) : (L-M) (boundary236 U 1 t) = 0 := by
    rw [selectedV7242D2,AddMonoidHom.sub_apply,h.1,k.1,sub_self]
  let P := -((L-M).comp join235)
  have b (c) : P (bd235 c) = L c - M c := by
    rw [← selectedV7242D1]
    exact (DFunLike.congr_fun (selectedV7242LowOne _ a) c).symm
  let R := A - C - (P - P.comp (τ 0))
  have r (c) : R (boundary236 U 0 c) = 0 := by
    rw [selectedV7242D1]
    simp only [R,AddMonoidHom.sub_apply,AddMonoidHom.comp_apply,h.2.1,k.2.1,
      ← selectedV7235Commute,b]
    abel
  let x := B root235
  have t : R (τ 0 x) = R x := by
    have z := DFunLike.congr_fun (selectedV7242LowZero R r) (τ 0 x)
    rw [selectedV7242Scalar] at z
    have j : power242 0 (τ 0 x) = 1 := by
      rw [swap233]
      unfold x power242 form242 read242
      rw [selectedV7231Basis,selectedV7231Basis]
      rfl
    rw [j,one_zsmul] at z
    exact z
  have l : d-e = 2 * R x := by
    have i := h.2.2 x
    have j := k.2.2 x
    have v : aug235 x = 1 := selectedV7231Basis _ _
    rw [v,one_mul] at i j
    simp only [R,AddMonoidHom.sub_apply,AddMonoidHom.comp_apply,selectedV7235Swap] at t ⊢
    omega
  rw [← sub_eq_zero,← sub_smul,l,mul_comm,mul_smul,show (2:ℤ) • postnikov207 = 0 by
    rw [show (2:ℤ) = 1+1 by decide,add_zsmul,one_zsmul,selectedV7207Order.2],smul_zero]

theorem selectedV7242D3 (W : closed242 2) (m : ℤ) (e : class242 2 W = cyclic242 1 m)
    {L : Co242 1} {A : Co242 0} {d : ℤ} (h : lifts242 W L A d) :
    d • postnikov207 = obstruction240 (m • number234.toAddMonoidHom) := by
  obtain ⟨_,_,_,a,b⟩ := selectedV7242Lifts W m e
  exact (selectedV7242Independent W h a).trans b
end Zigzag


section Associahedron
local notation "J₅" => (Fin 4 → I)
local notation "P₅" => Path fivefold241 flip238
/-- Oriented boundary of K5. The first six cycles correspond to consecutive
blocks of length one or three in Loday coordinates, the last three to length two. -/
def dart242 : Fin 42 → Fin 14 := ![5,6,11,13,8,7,12,10,4,2,1,3,9,11,6,5,8,7,2,0,9,10,12,13,11,2,4,3,1,0,7,8,13,12,3,4,10,9,0,1,6,5]
def nextDart242 : Fin 42 → Fin 42 := ![1,2,3,4,0,6,7,8,9,5,11,12,13,14,10,16,17,18,19,15,21,22,23,24,20,26,27,28,29,25,31,32,33,30,35,36,37,34,39,40,41,38]
def reverse242 : Fin 42 → Fin 42 := ![40,13,23,31,15,33,21,35,25,17,27,37,24,1,39,4,30,9,29,41,36,6,32,2,12,8,34,10,38,18,16,3,22,5,26,7,20,11,28,14,0,19]
def panel242 : Fin 42 → Fin 9 := ![0,0,0,0,0,1,1,1,1,1,2,2,2,2,2,3,3,3,3,3,4,4,4,4,4,5,5,5,5,5,6,6,6,6,7,7,7,7,8,8,8,8]
def origin242 : Fin 9 → Fin 14 := ![5,7,1,5,9,2,7,3,0]

set_option maxHeartbeats 3200000 in
theorem selectedV7242Boundary : ∀ i : Fin 42,
    reverse242 (reverse242 i) = i ∧ reverse242 i ≠ i ∧
    panel242 (reverse242 i) ≠ panel242 i ∧ panel242 (nextDart242 i) = panel242 i ∧
    dart242 (reverse242 i) = dart242 (nextDart242 i) ∧
    dart242 (nextDart242 (reverse242 i)) = dart242 i := by decide

def segment242 (a b : J₅) (t : I) := segment241 a b t

theorem selectedV7242Reverse (a b : J₅) (t : I) :
    segment242 a b t = segment242 b a (σ t) := by
  funext i
  change clip232 ((1-t.val)*(a i).val+t.val*(b i).val) =
    clip232 ((1-(1-t.val))*(b i).val+(1-t.val)*(a i).val)
  congr 1; ring

def rim242 (i : Fin 42) := segment242 (trees241 (dart242 i)) (trees241 (dart242 (nextDart242 i)))
def fan242 (i : Fin 42) (u t : I) :=
  segment242 (trees241 (origin242 (panel242 i))) (rim242 i t) u
def solid242 (i : Fin 42) (r u t : I) :=
  family241 (segment242 (trees241 0) (fan242 i u t) r)

theorem selectedV7242Segment {T : Type} [TopologicalSpace T] (f g : T → J₅) (u : T → I)
    (a : Continuous f) (b : Continuous g) (c : Continuous u) :
    Continuous (fun x => segment242 (f x) (g x) (u x)) := by
  change Continuous (fun x => fun i => clip232
    ((1-(u x).val)*(f x i).val+(u x).val*(g x i).val))
  exact continuous_pi fun i => selectedV7232Clip.comp (by fun_prop)

theorem selectedV7242Solid (i : Fin 42) :
    Continuous (fun x : I × I × I => solid242 i x.1 x.2.1 x.2.2) := by
  unfold solid242
  apply family241.continuous.comp
  apply selectedV7242Segment _ _ _ continuous_const _ continuous_fst
  unfold fan242
  apply selectedV7242Segment _ _ _ continuous_const _ (continuous_fst.comp continuous_snd)
  exact (segment241 _ _).continuous.comp (continuous_snd.comp continuous_snd)

theorem selectedV7242Gluing (i : Fin 42) (r u t : I) :
    solid242 i r 1 t = solid242 (reverse242 i) r 1 (σ t) ∧
    solid242 i r u 1 = solid242 (nextDart242 i) r u 0 ∧
    solid242 i r 0 t = family241 (segment242 (trees241 0) (trees241 (origin242 (panel242 i))) r) ∧
    solid242 i 0 u t = family241 (trees241 0) ∧
    solid242 i 1 1 t = family241 (rim242 i t) := by
  obtain ⟨_,_,_,a,b,c⟩ := selectedV7242Boundary i
  have l : rim242 i t = rim242 (reverse242 i) (σ t) := by
    unfold rim242
    rw [b,c,selectedV7242Reverse]
  have e (x y : J₅) : segment242 x y 0 = x := (segment241 x y).source
  have f (x y : J₅) : segment242 x y 1 = y := (segment241 x y).target
  have k : rim242 i 1 = rim242 (nextDart242 i) 0 := by rw [rim242,rim242,f,e]
  simp only [solid242,fan242,e,f,a,k,← l,and_self]
end Associahedron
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
#print axioms selectedV7242Single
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
#print axioms selectedV7242Pack
#print axioms selectedV7242At
#print axioms selectedV7242Curv
#print axioms selectedV7242CurveEq
#print axioms selectedV7242EqCurve
#print axioms selectedV7242Label
#print axioms selectedV7242Tag
#print axioms selectedV7242Recover
#print axioms selectedV7242Simple
#print axioms selectedV7242Constant
#print axioms selectedV7242Normalize
#print axioms selectedV7242Rep
#print axioms selectedV7242Tiny
#print axioms selectedV7242Class
#print axioms selectedV7242Nonzero
#print axioms selectedV7242Paste
#print axioms selectedV7242Ends
#print axioms selectedV7242Canon
#print axioms selectedV7242Move
#print axioms selectedV7242Read
#print axioms selectedV7242Eval
#print axioms selectedV7242Closed
#print axioms selectedV7242Scalar
#print axioms selectedV7242Universal
#print axioms selectedV7242Primitive
#print axioms selectedV7242Raw
#print axioms selectedV7242Generator
#print axioms selectedV7242Even
#print axioms selectedV7242Six
#print axioms selectedV7242OddRep
#print axioms selectedV7242Odd
#print axioms selectedV7242D1
#print axioms selectedV7242D2
#print axioms selectedV7242LowZero
#print axioms selectedV7242LowOne
#print axioms selectedV7242Second
#print axioms selectedV7242Win
#print axioms selectedV7242Id
#print axioms selectedV7242Window
#print axioms selectedV7242AW
#print axioms selectedV7242Del
#print axioms selectedV7242Leibniz
#print axioms selectedV7242Arr
#print axioms selectedV7242Shift
#print axioms selectedV7242Form
#print axioms selectedV7242Mul
#print axioms selectedV7242Powers
#print axioms selectedV7242Unit
#print axioms selectedV7242Represent
#print axioms selectedV7242Vanishing
#print axioms selectedV7242Unique
#print axioms selectedV7242Cycle
#print axioms selectedV7242Free
#print axioms selectedV7242ClosedWin
#print axioms selectedV7242Left
#print axioms selectedV7242Right
#print axioms selectedV7242Product
#print axioms selectedV7242Total
#print axioms selectedV7242Monomial
#print axioms selectedV7242Piece
#print axioms selectedV7242Plus
#print axioms selectedV7242Times
#print axioms selectedV7242Polynomial
#print axioms selectedV7242Zig
#print axioms selectedV7242Zag
#print axioms selectedV7242Final
#print axioms selectedV7242OddTrans
#print axioms selectedV7242Transgression
#print axioms selectedV7242TagForm
#print axioms selectedV7242Lifts
#print axioms selectedV7242Independent
#print axioms selectedV7242D3
#print axioms selectedV7242Boundary
#print axioms selectedV7242Reverse
#print axioms selectedV7242Segment
#print axioms selectedV7242Solid
#print axioms selectedV7242Gluing
end
end KUOS.Architecture.QiC60KanV7242
