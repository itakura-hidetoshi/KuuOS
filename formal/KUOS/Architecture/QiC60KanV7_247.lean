import KUOS.Architecture.QiC60KanV7_246

/-! Normalized bar differential and shuffles.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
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
set_option maxHeartbeats 3200000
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



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ



abbrev Labels247 := ℕ → Bool
def bit247 (a b : Bool) : ℤ := if a = b then 0 else 1
def weight247 (t : Labels247) : ℕ → ℤ
  | 0 => 1
  | k+1 => weight247 t k * bit247 (t k) (t (k+1))

theorem selectedV7247Prefix (p : ℕ) (t : Labels247) (i : ℕ) (h : p < i) :
    weight247 (t ∘ skip242 i) p = weight247 t p := by
  induction p with
  | zero => rfl
  | succ p ih =>
    rw [weight247,weight247,ih (by omega),Function.comp_apply,Function.comp_apply,
      skip242,if_pos (by omega),skip242,if_pos (by omega)]

theorem selectedV7247Bit (a b c : Bool) :
    bit247 a c = bit247 a b + bit247 b c - 2 * bit247 a b * bit247 b c := by
  cases a <;> cases b <;> cases c <;> decide

def base247 (t : Labels247) (p : ℕ) (f : Bool → ℤ) :=
  alt242 (p+1) fun i => weight247 (t ∘ skip242 i) p * f (t (skip242 i 0))

theorem selectedV7247Rec (t : Labels247) (p : ℕ) (f : Bool → ℤ) :
    base247 t (p+1) f = base247 t p f * bit247 (t (p+1)) (t (p+2)) +
      (-1:ℤ)^(p+1) * (weight247 t p * bit247 (t p) (t (p+2)) * f (t 0)) := by
  unfold base247
  rw [selectedV7242Split (p+1) 1,show ∀ g : ℕ → ℤ, alt242 1 g = g 0 by simp [alt242],
    Nat.add_zero,zsmul_eq_mul,Int.cast_id]
  congr 1
  · rw [alt242,alt242,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro i _
    rw [weight247,Function.comp_apply,Function.comp_apply,
      show skip242 i.val p = p+1 by unfold skip242; split <;> omega,
      show skip242 i.val (p+1) = p+2 by unfold skip242; split <;> omega,
      zsmul_eq_mul,zsmul_eq_mul]
    ring
  rw [weight247,selectedV7247Prefix _ _ _ (by omega),Function.comp_apply,Function.comp_apply,
    show skip242 (p+1) p = p by simp [skip242],
    show skip242 (p+1) (p+1) = p+2 by simp [skip242],
    show skip242 (p+1) 0 = 0 by simp [skip242]]

theorem selectedV7247Horizontal (t : Labels247) (p : ℕ) (f : Bool → ℤ) :
    base247 t p f = weight247 t (p+1) * (f (!t 0) - (-1:ℤ)^p * f (t 0)) +
      (-1:ℤ)^p * (weight247 t p * f (t 0)) := by
  induction p with
  | zero =>
    simp [base247,alt242,weight247,skip242,bit247]
    cases h : t 0 <;> cases k : t 1 <;> simp
  | succ p ih =>
    rw [selectedV7247Rec,ih,selectedV7247Bit (t p) (t (p+1)) (t (p+2)),pow_succ]
    simp only [weight247]
    ring

def col247 (p : ℕ) (W : Co242 q) (s : Sim231 U n) (t : Labels247) (x : ℕ → Fin (n+1)) :=
  weight247 t p * win242 (act243 (t 0) W) s (adv242 p x)

theorem selectedV7247Act (W : Co242 q) (a : Bool) :
    del242 (act243 a W) = act243 a (del242 W) := by
  cases a
  · rfl
  apply AddMonoidHom.ext; intro c
  change -W (τ q (d q c)) = -W (d q (τ _ c))
  rw [selectedV7243Swap]

theorem selectedV7247Column (p : ℕ) (W : Co242 q) (s : Sim231 U n)
    (t : Labels247) (x : ℕ → Fin (n+1)) :
    (alt242 (p+q+2) fun i => col247 p W s (t ∘ skip242 i) (x ∘ skip242 i)) =
      (col247 (p+1) W s (fun i => !t i) x -
        (-1:ℤ)^p * col247 (p+1) W s t x) +
      (-1:ℤ)^p * col247 p (del242 W) s t x := by
  let f (a : Bool) := win242 (act243 a W) s (adv242 (p+1) x)
  let g (i : ℕ) := win242 (act243 (t 0) W) s (adv242 p x ∘ skip242 i)
  let u (i : ℕ) := col247 p W s (t ∘ skip242 i) (x ∘ skip242 i)
  have a : alt242 (p+1) u = base247 t p f := by
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 i.val) = adv242 (p+1) x := by
      funext j; apply congrArg x; unfold skip242; split <;> omega
    unfold u col247; rw [e]; rfl
  have b : alt242 (q+1) (fun i => u (p+1+i)) =
      weight247 t p * alt242 (q+1) (fun i => g (i+1)) := by
    rw [alt242,alt242,Finset.mul_sum]
    apply Finset.sum_congr rfl; intro i _
    have e : adv242 p (x ∘ skip242 (p+1+i.val)) = adv242 p x ∘ skip242 (i.val+1) := by
      funext j
      change x (skip242 _ _) = x (p+skip242 _ _)
      apply congrArg x; unfold skip242; split_ifs <;> omega
    unfold u col247 g
    rw [e,selectedV7247Prefix _ _ _ (by omega),Function.comp_apply,
      show skip242 (p+1+i.val) 0 = 0 by simp [skip242],zsmul_eq_mul,zsmul_eq_mul]
    ring
  have m : g 0 = f (t 0) := by
    have e : adv242 p x ∘ skip242 0 = adv242 (p+1) x := by
      funext i; change x (p+skip242 _ _) = x _
      apply congrArg x; unfold skip242; split <;> omega
    unfold g f; rw [e]
  have z (k : ℕ) : weight247 (fun i => !t i) k = weight247 t k := by
    induction k with
    | zero => rfl
    | succ k ih => rw [weight247,weight247,ih]; simp [bit247]
  have l : col247 p (del242 W) s t x = weight247 t p * alt242 (q+2) g := by
    rw [col247,← selectedV7247Act,selectedV7242Del]
  change alt242 (p+q+2) u = _
  rw [show p+q+2=p+1+(q+1) by omega,selectedV7242Split,a,b,selectedV7247Horizontal,l,
    selectedV7242Next (q+1),m,zsmul_eq_mul,Int.cast_id,pow_succ,col247,col247,z]
  unfold f
  ring

section Total
def edges247 (t : Labels247) : ℕ → List Bool
  | 0 => []
  | k+1 => edges247 t k ++ [xor (t k) (t (k+1))]

theorem selectedV7247Length (t : Labels247) (k : ℕ) : (edges247 t k).length = k := by
  induction k <;> simp_all [edges247]

theorem selectedV7247Lead (l : List Bool) (b : Bool) :
    lead246 (l ++ [b]) = if lead246 l = l.length ∧ b = true then l.length+1 else lead246 l := by
  induction l with
  | nil => cases b <;> rfl
  | cons a l ih =>
    cases a
    · simp [lead246]
    simp [lead246,ih]; split <;> rfl

theorem selectedV7247Indicator (t : Labels247) (k i : ℕ) (h : i ≤ k) :
    weight247 t i = if i ≤ lead246 (edges247 t k) then 1 else 0 := by
  induction k generalizing i with
  | zero => obtain rfl := Nat.eq_zero_of_le_zero h; rfl
  | succ k ih =>
    have a := selectedV7246Count (edges247 t k)
    rw [selectedV7247Length] at a
    rw [edges247,selectedV7247Lead,selectedV7247Length]
    by_cases u : i ≤ k
    · rw [ih i u]; split_ifs <;> omega
    obtain rfl : i = k+1 := by omega
    rw [weight247,ih k le_rfl]
    cases e : t k <;> cases f : t (k+1) <;> simp [bit247] <;> split_ifs <;> omega

def total247 (F : Row246 p) (s : Sim231 U n) (t : Labels247) (x : ℕ → Fin (n+1)) :=
  ∑ i ∈ Finset.range (p+1), col247 i (F i) s t x

theorem selectedV7247Actual (F : Row246 p) (s : Sim231 U p) (t : Labels247) (a : t 0 = false) :
    total247 F s t (ix242 p) = aw246 F (edges247 t p) (B s) := by
  rw [total247,aw246,selectedV7231Basis]
  have h := selectedV7246Count (edges247 t p)
  rw [selectedV7247Length] at h
  symm
  refine Eq.trans (b := ∑ i ∈ Finset.range (lead246 (edges247 t p)+1), col247 i (F i) s t (ix242 p)) ?_ ?_
  swap
  · apply Finset.sum_subset (Finset.range_mono (by omega))
    intro i hi hj
    rw [Finset.mem_range] at hi
    rw [Finset.mem_range] at hj
    rw [col247,selectedV7247Indicator t p i (by omega),if_neg (by omega),zero_mul]
  apply Finset.sum_congr rfl; intro i hi
  rw [Finset.mem_range] at hi
  rw [col247,selectedV7247Indicator t p i (by omega),if_pos (by omega),one_mul,a]
  rfl

/- The total differential is written as the finite sum of the two
output columns from each summand. No inverse or convergence is used. -/
def imageD247 (F : Row246 p) (s : Sim231 U n) (t : Labels247) (x : ℕ → Fin (n+1)) :=
  ∑ i ∈ Finset.range (p+1),
    (col247 (i+1) (F i) s (fun j => !t j) x - (-1:ℤ)^i * col247 (i+1) (F i) s t x +
      (-1:ℤ)^i * col247 i (del242 (F i)) s t x)

theorem selectedV7247Chain (F : Row246 p) (s : Sim231 U n) (t : Labels247)
    (x : ℕ → Fin (n+1)) :
    (alt242 (p+2) fun j => total247 F s (t ∘ skip242 j) (x ∘ skip242 j)) =
      imageD247 F s t x := by
  unfold alt242 total247 imageD247
  simp only [Finset.smul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl; intro i hi
  rw [Finset.mem_range] at hi
  have e := selectedV7247Column i (F i) s t x
  rw [show i+(p-i)+2 = p+2 by omega] at e
  exact e
end Total

section Shuffle
/- A vertical step commutes past p remaining horizontal steps. -/
def shuffle247 : ℕ → ℕ → (List Bool → ℤ) → ℤ
  | 0,q,g => g (List.replicate q false)
  | p+1,0,g => g (List.replicate (p+1) true)
  | p+1,q+1,g => shuffle247 p (q+1) (fun t => g (true :: t)) +
      (-1:ℤ)^(p+1) * shuffle247 (p+1) q (fun t => g (false :: t))

theorem selectedV7247Support (p q : ℕ) (g : List Bool → ℤ)
    (h : ∀ t : List Bool, t.length = p+q → t.count true = p → g t = 0) :
    shuffle247 p q g = 0 := by
  induction p generalizing q g with
  | zero => rw [shuffle247]; apply h <;> simp [List.count_replicate]
  | succ p ih =>
    induction q generalizing g with
    | zero => rw [shuffle247]; apply h <;> simp
    | succ q j =>
      rw [shuffle247,ih _ _ (by
        intro t a b; apply h <;> simp [a,b] <;> omega),j _ (by
        intro t a b; apply h <;> simp [a,b] <;> omega),mul_zero,add_zero]

theorem selectedV7247Unique (p q : ℕ) (g : List Bool → ℤ)
    (h : ∀ t : List Bool, t.length = p+q → t.count true = p → lead246 t < p → g t = 0) :
    shuffle247 p q g = g (List.replicate p true ++ List.replicate q false) := by
  induction p generalizing q g with
  | zero => simp [shuffle247]
  | succ p ih =>
    cases q with
    | zero => simp [shuffle247]
    | succ q =>
      have a : shuffle247 (p+1) q (fun t => g (false :: t)) = 0 := by
        apply selectedV7247Support; intro t a b
        apply h <;> simp [a,b,lead246]
      rw [shuffle247,a,mul_zero,add_zero,ih]
      · simp only [List.replicate_succ,List.cons_append]
      intro t a b c; apply h <;> simp [a,b,lead246,c] <;> omega

def path247 (i : ℕ) (s : Sim231 U (n-i)) (t : List Bool) : Sim231 U n :=
  pack242 s fun j => ix242 (n-i) ((t.take j.val).count false)

def sh247 (C : Sheet246 n) : Row246 n := fun i => extend231 (X := U) fun s =>
  shuffle247 i (n-i) fun t => C t (B (path247 (n := n) i s t))

theorem selectedV7247Filtered (k : ℕ) (C : Sheet246 n) (h : skel246 k C) :
    barLevel246 k (sh247 C) := by
  intro i a b
  apply selectedV7231Ext; intro s
  rw [sh247,selectedV7231Basis,AddMonoidHom.zero_apply]
  apply selectedV7247Support; intro t e f
  rw [h t (by omega) (by omega),AddMonoidHom.zero_apply]

theorem selectedV7247Steps (i j k : ℕ) (a : k ≤ i+j) :
    ((List.replicate i true ++ List.replicate j false).take k).count false = k-i := by
  induction i generalizing k with
  | zero =>
    simp [List.take_replicate,Nat.min_eq_left (show k ≤ j by omega)]
  | succ i ih =>
    cases k with
    | zero => simp
    | succ k =>
      rw [List.replicate_succ,List.cons_append,List.take_succ_cons]
      simp [ih k (by omega)]

theorem selectedV7247Path (i : ℕ) (a : i ≤ n) (s : Sim231 U (n-i)) :
    path247 (n := n) i s (trial246 n i) = pad246 (n := n) i s := by
  unfold path247 pad246 trial246
  congr 1
  funext j; apply Fin.ext
  simp only [ix242,selectedV7247Steps i (n-i) j.val (by omega)]
  omega

theorem selectedV7247Graded (F : Row246 n) (k : ℕ) (a : k ≤ n) (h : barLevel246 k F) :
    sh247 (aw246 F) k = F k := by
  apply selectedV7231Ext; intro s
  rw [sh247,selectedV7231Basis,selectedV7247Unique]
  · change aw246 F (trial246 n k) (B (path247 (n := n) k s (trial246 n k))) = _
    rw [selectedV7247Path k a,aw246,selectedV7231Basis,(selectedV7246Trial k a).2.2,
      Finset.sum_range_succ,selectedV7246Pad k a]
    have z : (∑ i ∈ Finset.range k, F i (B (tail246 i (pad246 (n := n) k s)))) = 0 := by
      apply Finset.sum_eq_zero; intro i u
      rw [Finset.mem_range] at u
      rw [h i (by omega) u,AddMonoidHom.zero_apply]
    rw [z,zero_add]
  intro t _ _ e
  rw [aw246,selectedV7231Basis]
  apply Finset.sum_eq_zero; intro i u
  rw [Finset.mem_range] at u
  rw [h i (by omega) (by omega),AddMonoidHom.zero_apply]
end Shuffle

section Signed
variable {M : Type} [AddCommGroup M]
def split247 (P : M → Prop) :=
  ∃ R : M →+ M, (∀ x, P (R x)) ∧ ∀ x, P x → R x = x

theorem selectedV7247Refine {P : M → Prop} (h : split247 P) (f : M →+ C233 n) :
    split247 (fun x => P x ∧ f x = 0) := by
  classical
  obtain ⟨R,a,b⟩ := h
  have wf : WellFounded (@WellOrderingRel (Sim231 U n)) := IsWellFounded.wf
  letI : LinearOrder (Sim231 U n) := IsWellOrder.linearOrder WellOrderingRel
  let g := f.comp R
  obtain ⟨L,s,k⟩ := selectedV7241Complement
    (show WellFounded ((· < ·) : Sim231 U n → Sim231 U n → Prop) from wf) g
  choose u e using s
  have eq (x y : C233 n) (t : g (L x) = g (L y)) : L x = L y := by
    rw [← sub_eq_zero,← map_sub]
    exact k _ (by rw [map_sub,map_sub,t,sub_self])
  let r : M →+ M := {
    toFun := fun x => x - L (u x)
    map_zero' := by rw [k _ ((e 0).trans (map_zero g)),sub_zero]
    map_add' := fun x y => by
      have w : L (u (x+y)) = L (u x) + L (u y) := by
        rw [← map_add]; exact eq _ _ (by simp only [map_add,e])
      rw [w]; abel }
  refine ⟨R.comp r,fun x => ⟨a _,?_⟩,fun x hx => ?_⟩
  · change g (x-L (u x)) = 0
    rw [map_sub,e,sub_self]
  change R (x-L (u x)) = x
  have z : g x = 0 := by rw [show g x = f (R x) from rfl,b _ hx.1,hx.2]
  rw [k _ ((e x).trans z),sub_zero,b _ hx.1]

theorem selectedV7247Closed (n : ℕ) : split247 (closed244 n) := by
  have base (j : ℕ) : split247 (fun _ : E244 j => True) := ⟨AddMonoidHom.id _,fun _ => trivial,fun _ _ => rfl⟩
  cases n with
  | zero =>
    obtain ⟨R,a,b⟩ := selectedV7247Refine (base 0) ((d 2).comp (AddMonoidHom.fst _ _))
    exact ⟨R,fun x => ⟨(a x).2,fun k e => by omega⟩,fun x h => b x ⟨trivial,h.1⟩⟩
  | succ n =>
    obtain ⟨R,a,b⟩ := selectedV7247Refine (selectedV7247Refine (base (n+1))
      ((AddMonoidHom.fst _ _).comp (strip244 n))) ((AddMonoidHom.snd _ _).comp (strip244 n))
    refine ⟨R,fun x => (selectedV7244Next _).mpr (Prod.ext (a x).1.2 (a x).2),fun x h => ?_⟩
    have e := (selectedV7244Next _).mp h
    exact b x ⟨⟨trivial,congrArg Prod.fst e⟩,congrArg Prod.snd e⟩

def signLine247 (n : ℕ) := (strip244 n).comp (cross244 false (n+1))
theorem selectedV7247Split (n : ℕ) :
    ∃ J : E244 n →+ E244 (n+1), ∀ x, signLine247 n (J (signLine247 n x)) = signLine247 n x := by
  obtain ⟨R,a,b⟩ := selectedV7247Refine (selectedV7247Refine (selectedV7247Closed n)
    ((AddMonoidHom.fst _ _).comp (cross244 true n))) ((AddMonoidHom.snd _ _).comp (cross244 true n))
  have t (x : E244 n) : ∃ y, signLine247 n y = R x :=
    selectedV7244Signed n true _ (a x).1.1 (Prod.ext (a x).1.2 (a x).2)
  choose f e using t
  let A : C233 (n+3) →+ E244 (n+1) := extend231 (X := U) fun s => f (B s,0)
  let K : C233 n →+ E244 (n+1) := extend231 (X := U) fun s => f (0,B s)
  have u : (signLine247 n).comp A = R.comp (AddMonoidHom.inl _ _) := by
    apply selectedV7231Ext; intro s
    unfold A; rw [AddMonoidHom.comp_apply,selectedV7231Basis]; exact e _
  have v : (signLine247 n).comp K = R.comp (AddMonoidHom.inr _ _) := by
    apply selectedV7231Ext; intro s
    unfold K; rw [AddMonoidHom.comp_apply,selectedV7231Basis]; exact e _
  have j (x : E244 n) : signLine247 n ((A.coprod K) x) = R x := by
    change signLine247 n (A x.1 + K x.2) = _
    rw [map_add,show signLine247 n (A x.1) = R (x.1,0) from DFunLike.congr_fun u _,
      show signLine247 n (K x.2) = R (0,x.2) from DFunLike.congr_fun v _,← map_add]
    simp
  refine ⟨A.coprod K,fun x => (j _).trans (b _ ⟨⟨selectedV7244Complex _,?_⟩,?_⟩)⟩
  · change sign244 true _ (strip244 n (cross244 false _ x)).1 = 0
    rw [selectedV7244Commute]; exact selectedV7244Zero true _
  change sign244 true _ (strip244 n (cross244 false _ x)).2 = 0
  rw [selectedV7244Commute]; exact selectedV7244Zero true _

theorem selectedV7247Dual (W : E244 (n+1) →+ ℤ)
    (h : ∀ y, W (strip244 (n+1) y) = 0) (k : ∀ x, W (cross244 true (n+1) x) = 0) :
    ∃ P : E244 n →+ ℤ, (∀ x, P (cross244 true n x) = 0) ∧ ∀ x, W x = P (strip244 n x) := by
  obtain ⟨J,j⟩ := selectedV7247Split n
  refine ⟨(W.comp J).comp (cross244 false n),fun x => ?_,fun x => ?_⟩
  · have z : cross244 false n (cross244 true n x) = 0 :=
      Prod.ext (selectedV7244Zero false _) (selectedV7244Zero false _)
    rw [AddMonoidHom.comp_apply,z,map_zero]
  let v := x - J (signLine247 n x)
  have a : closed244 (n+1) (cross244 false _ v) := by
    apply (selectedV7244Next _).mpr
    change signLine247 n (x - J (signLine247 n x)) = 0
    rw [map_sub,j,sub_self]
  obtain ⟨y,e⟩ := selectedV7244Signed _ true _ a
    (Prod.ext (selectedV7244Zero true _) (selectedV7244Zero true _))
  have z : W (cross244 false _ v) = 0 := by rw [← e,h]
  have o : cross244 false _ v + cross244 true _ v = v + v := by
    apply Prod.ext
    · change v.1 - τ _ v.1 + (v.1 + τ _ v.1) = v.1 + v.1
      abel
    change v.2 - τ _ v.2 + (v.2 + τ _ v.2) = v.2 + v.2
    abel
  have r := congrArg W o
  rw [map_add,map_add,z,k] at r
  have l : W v = 0 := by omega
  unfold v signLine247 at l
  rw [map_sub,AddMonoidHom.comp_apply,selectedV7244Commute] at l
  exact sub_eq_zero.mp l
end Signed

#print axioms selectedV7247Prefix
#print axioms selectedV7247Bit
#print axioms selectedV7247Rec
#print axioms selectedV7247Horizontal
#print axioms selectedV7247Act
#print axioms selectedV7247Column
#print axioms selectedV7247Length
#print axioms selectedV7247Lead
#print axioms selectedV7247Indicator
#print axioms selectedV7247Actual
#print axioms selectedV7247Chain
#print axioms selectedV7247Support
#print axioms selectedV7247Unique
#print axioms selectedV7247Filtered
#print axioms selectedV7247Steps
#print axioms selectedV7247Path
#print axioms selectedV7247Graded
#print axioms selectedV7247Refine
#print axioms selectedV7247Closed
#print axioms selectedV7247Split
#print axioms selectedV7247Dual
end
end KUOS.Architecture.QiC60KanV7247
