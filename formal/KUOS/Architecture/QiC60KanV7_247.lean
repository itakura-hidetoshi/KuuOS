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
    cases e : t k <;> cases f : t (k+1) <;> simp [bit247] <;> (first | omega | split_ifs <;> omega)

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
        intro t a b; apply h <;> simp [a,b]; omega),j _ (by
        intro t a b; apply h <;> simp [a,b]; omega),mul_zero,add_zero]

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
        apply h <;> simp [a,b,lead246]; omega
      rw [shuffle247,a,mul_zero,add_zero,ih]
      · simp only [List.replicate_succ,List.cons_append]
      intro t a b c; apply h <;> simp [a,b,lead246,c]; omega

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

section Period
def minus247 (n : ℕ) : AddSubgroup (Co242 n) where
  carrier := {A | ∀ c, A (sign244 true n c) = 0}
  zero_mem' := fun _ => rfl
  add_mem' := by
    intro A B' h k c
    rw [AddMonoidHom.add_apply,h c,k c,add_zero]
  neg_mem' := by
    intro A h c
    rw [AddMonoidHom.neg_apply,h c,neg_zero]

theorem selectedV7247Minus (A : Co242 n) : A ∈ minus247 n ↔ turn243 A = -A := by
  constructor
  · intro h; apply AddMonoidHom.ext; intro c
    have a : A (c + τ n c) = 0 := h c
    rw [map_add] at a
    exact eq_neg_of_add_eq_zero_right a
  intro e c
  change A (c + τ n c) = 0
  rw [map_add,show A (τ n c) = -A c from DFunLike.congr_fun e c,add_neg_cancel]

def signed247 (n : ℕ) := closed242 n ⊓ minus247 n
def bd247 (n : ℕ) := ((dprev242 (n+1)).comp (minus247 n).subtype).range.comap
  (signed247 (n+1)).subtype
abbrev Twist247 (n : ℕ) := signed247 (n+1) ⧸ bd247 n
def cls247 (n : ℕ) := QuotientAddGroup.mk' (bd247 n)

theorem selectedV7247Exact (W : signed247 (n+1)) :
    cls247 n W = 0 ↔ ∃ Q : minus247 n, ∀ x, W.val x = Q.val (d n x) := by
  change (QuotientAddGroup.mk W : Twist247 n) = 0 ↔ _
  rw [QuotientAddGroup.eq_zero_iff]
  constructor
  · rintro ⟨Q,e⟩
    exact ⟨Q,fun x => (DFunLike.congr_fun (show del242 Q.val = W.val from e) x).symm⟩
  rintro ⟨Q,e⟩
  exact ⟨Q,AddMonoidHom.ext fun x => (e x).symm⟩

def times247 (n : ℕ) : signed247 n →+ signed247 (n+4) where
  toFun A := ⟨A.val.comp (cap244 n),fun y => by
    rw [AddMonoidHom.comp_apply,← selectedV7244Chain]; exact A.property.1 _,
    fun y => by
      change A.val (cap244 n (y + τ _ y)) = 0
      rw [map_add,selectedV7244Turn]; exact A.property.2 _⟩
  map_zero' := rfl
  map_add' _ _ := rfl

theorem selectedV7247Cup (A : signed247 n) :
    (times247 n A).val = aw242 A.val F244.val := AddMonoidHom.ext (selectedV7244Pair A.val)

theorem selectedV7247Surj (W : signed247 (n+4)) :
    ∃ (A : signed247 n) (Q : minus247 (n+3)), ∀ x, W.val x = A.val (cap244 n x) + Q.val (d _ x) := by
  let T : E244 (n+1) →+ ℤ := W.val.comp (AddMonoidHom.fst _ _)
  obtain ⟨P,a,e⟩ := selectedV7247Dual T (fun y => W.property.1 y.1) (fun x => W.property.2 x.1)
  have u (c : C233 n) : P (0,sign244 true n c) = 0 := by
    have j := a (0,c)
    change P (sign244 true _ 0,sign244 true _ c) = 0 at j
    rw [map_zero] at j; exact j
  have v (c : C233 (n+3)) : P (sign244 true _ c,0) = 0 := by
    have j := a (c,0)
    change P (sign244 true _ c,sign244 true _ 0) = 0 at j
    rw [map_zero] at j; exact j
  refine ⟨⟨P.comp (AddMonoidHom.inr _ _),?_,u⟩,⟨P.comp (AddMonoidHom.inl _ _),v⟩,?_⟩
  · intro y
    have b := e (0,y)
    change W.val 0 = P (d _ 0,cap244 n 0 - d n y) at b
    rw [map_zero,map_zero,map_zero,zero_sub] at b
    change P (0,d n y) = 0
    rw [← neg_eq_zero,← map_neg P,Prod.neg_mk,neg_zero]; exact b.symm
  intro x
  have b := e (x,0)
  change W.val x = P (d _ x,cap244 n x - d n 0) at b
  change W.val x = P (0,cap244 n x) + P (d _ x,0)
  rw [b,← map_add]; simp

def trace247 (n : ℕ) := (cls247 (n+4)).comp (times247 (n+1))
theorem selectedV7247Ker (n : ℕ) : (trace247 n).ker = bd247 n := by
  ext A
  change cls247 _ (times247 (n+1) A) = 0 ↔ _
  rw [← QuotientAddGroup.eq_zero_iff]
  change _ ↔ cls247 n A = 0
  rw [selectedV7247Exact,selectedV7247Exact]
  constructor
  · rintro ⟨Q,e⟩
    let W : E244 (n+1) →+ ℤ :=
      Q.val.comp (AddMonoidHom.fst _ _) - A.val.comp (AddMonoidHom.snd _ _)
    have a (y : E244 (n+2)) : W (strip244 _ y) = 0 := by
      change Q.val (d _ y.1) - A.val (cap244 (n+1) y.1 - d _ y.2) = 0
      have t : A.val (cap244 (n+1) y.1) = Q.val (d _ y.1) := e _
      rw [map_sub,t,A.property.1 y.2,sub_zero,sub_self]
    have k (x : E244 (n+1)) : W (cross244 true _ x) = 0 := by
      change Q.val (sign244 true _ x.1) - A.val (sign244 true _ x.2) = 0
      rw [Q.property x.1,A.property.2 x.2,sub_zero]
    obtain ⟨P,h,b⟩ := selectedV7247Dual W a k
    refine ⟨⟨P.comp (AddMonoidHom.inr _ _),?_⟩,fun y => ?_⟩
    · intro c
      have j := h (0,c)
      change P (sign244 true _ 0,sign244 true _ c) = 0 at j
      rw [map_zero] at j; exact j
    have t := b (0,y)
    change Q.val 0 - A.val y = P (d _ 0,cap244 n 0 - d _ y) at t
    rw [map_zero,zero_sub,map_zero,map_zero,zero_sub] at t
    change A.val y = P (0,d _ y)
    rw [← neg_inj,← map_neg P,Prod.neg_mk,neg_zero]; exact t
  rintro ⟨Q,e⟩
  refine ⟨⟨Q.val.comp (cap244 n),?_⟩,fun y => ?_⟩
  · intro y
    change Q.val (cap244 n (y + τ _ y)) = 0
    rw [map_add,selectedV7244Turn]; exact Q.property _
  change A.val (cap244 (n+1) y) = Q.val (cap244 n (d _ y))
  rw [e,selectedV7244Chain]

theorem selectedV7247Onto (n : ℕ) : Function.Surjective (trace247 n) := by
  intro x
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 (n+4)) x
  obtain ⟨A,Q,e⟩ := selectedV7247Surj (n := n+1) W
  refine ⟨A,?_⟩
  change cls247 _ (times247 _ A) = cls247 _ W
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7247Exact]
  refine ⟨Q,fun b => ?_⟩
  change W.val b - A.val (cap244 _ b) = _
  rw [e]; abel

def period247 (n : ℕ) : Twist247 n ≃+ Twist247 (n+4) :=
  AddEquiv.ofBijective (QuotientAddGroup.lift _ (trace247 n)
    (le_of_eq (selectedV7247Ker n).symm)) (by
      constructor
      · intro a b
        obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 n) a
        obtain ⟨y,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 n) b
        let f := trace247 n
        change f x = f y → cls247 n x = cls247 n y
        intro e
        rw [← sub_eq_zero,← map_sub]
        apply (QuotientAddGroup.eq_zero_iff _).mpr
        rw [← selectedV7247Ker]
        exact show f (x-y) = 0 by rw [map_sub,e,sub_self]
      · intro z
        obtain ⟨x,e⟩ := selectedV7247Onto n z
        exact ⟨cls247 _ x,e⟩)

theorem selectedV7247Period (n : ℕ) (A : signed247 (n+1)) :
    period247 n (cls247 _ A) = cls247 _ (times247 _ A) := rfl
end Period

section Vanish
theorem selectedV7247Norm (A : Co242 n) : turn243 (N243 A) = N243 A := by
  apply AddMonoidHom.ext; intro c
  change A (τ _ c) + A (τ _ (τ _ c)) = A c + A (τ _ c)
  rw [selectedV7235Swap,add_comm]

theorem selectedV7247Desc (L : Co242 n) (h : turn243 (del242 L) = -del242 L) :
    ∃ P : coc244 n, P.val.comp (dn n) = N243 L := by
  have a (c : C233 (n+1)) : N243 L (d n c) = 0 := by
    change L (d n c) + L (τ n (d n c)) = 0
    rw [← selectedV7243Swap,show L (d n (τ _ c)) = -L (d n c) from DFunLike.congr_fun h c,
      add_neg_cancel]
  obtain ⟨P,e,b⟩ := selectedV7243Descend ⟨N243 L,a⟩ (selectedV7247Norm L)
  exact ⟨⟨P,e⟩,b⟩

theorem selectedV7247Adjust (L : Co242 (n+1)) (P : coc244 (n+1))
    (a : P.val.comp (dn _) = N243 L) (h : class245 _ P = 0) :
    ∃ R : minus247 (n+1), del242 R.val = del242 L := by
  obtain ⟨Q,e⟩ := (selectedV7244Exact P).mp ((selectedV7245Succ P).mp h)
  let K := (Q.comp (dn n)).comp (half238 n)
  have b (c : C233 n) : K c + K (τ n c) = Q (dn n c) := by
    change Q (dn n (half238 n c)) + Q (dn n (half238 n (τ n c))) = _
    rw [selectedV7238Half,map_sub,selectedV7243Down,selectedV7243Down,map_sub]; abel
  refine ⟨⟨L - del242 K,?_⟩,?_⟩
  · intro c
    have t : P.val (dn _ c) = L c + L (τ _ c) := DFunLike.congr_fun a c
    change L (c + τ _ c) - K (d _ (c + τ _ c)) = 0
    rw [map_add,← t,e,selectedV7240Push,map_add,selectedV7243Swap,map_add,b,sub_self]
  apply AddMonoidHom.ext; intro c
  change L (d _ c) - K (d _ (d _ c)) = L (d _ c)
  rw [selectedV7236Complex,map_zero,sub_zero]

theorem selectedV7247Transfer :
    ∃ P : coc244 2, P.val.comp (dn 2) = N243 (unit242 2 1).val ∧ class245 2 P ≠ 0 := by
  let A := unit242 2 1
  have z : del242 A.val = 0 := AddMonoidHom.ext A.property
  obtain ⟨P,a⟩ := selectedV7247Desc A.val (by rw [z,neg_zero]; rfl)
  refine ⟨P,a,fun h => ?_⟩
  obtain ⟨Q,e⟩ := (selectedV7244Exact P).mp ((selectedV7245Succ P).mp h)
  let K := (Q.comp (dn 1)).comp (half238 1)
  have b (c : C233 1) : K c + K (τ 1 c) = Q (dn 1 c) := by
    change Q (dn 1 (half238 1 c)) + Q (dn 1 (half238 1 (τ 1 c))) = _
    rw [selectedV7238Half,map_sub,selectedV7243Down,selectedV7243Down,map_sub]; abel
  let W : closed242 2 := ⟨A.val - del242 K,fun c => by
    change A.val (d 2 c) - K (d 1 (d 2 c)) = 0
    rw [A.property c,selectedV7236Complex,map_zero,sub_zero]⟩
  have u : anti246 W := by
    apply (selectedV7247Minus _).mp
    intro c
    have t : P.val (dn _ c) = A.val c + A.val (τ _ c) := DFunLike.congr_fun a c
    change A.val (c + τ _ c) - K (d _ (c + τ _ c)) = 0
    rw [map_add,← t,e,selectedV7240Push,map_add,selectedV7243Swap,map_add,b,sub_self]
  have v : class242 2 W = cyclic242 1 1 := by
    rw [selectedV7242Cycle]
    change class242 2 W = class242 2 A
    symm
    rw [← sub_eq_zero,← map_sub]
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨K,?_⟩
    change del242 K = A.val - (A.val - del242 K)
    rw [sub_sub_cancel]
  obtain ⟨k,l⟩ := selectedV7246Even W u 1 v
  omega

theorem selectedV7247Third (W : signed247 3) : cls247 2 W = 0 := by
  let T : closed242 3 := ⟨W.val,W.property.1⟩
  have z : class242 3 T = 0 := (selectedV7242Vanishing 1).elim _ _
  obtain ⟨L,a⟩ := (QuotientAddGroup.eq_zero_iff _).mp z
  change del242 (n := 2) L = W.val at a
  obtain ⟨P,b⟩ := selectedV7247Desc (n := 2) L (by rw [a]; exact (selectedV7247Minus _).mp W.property.2)
  apply (selectedV7247Exact W).mpr
  by_cases h : class245 2 P = 0
  · obtain ⟨R,e⟩ := selectedV7247Adjust L P b h
    exact ⟨R,fun x => DFunLike.congr_fun (e.trans a).symm x⟩
  obtain ⟨Q,c,k⟩ := selectedV7247Transfer
  have one (x : H245 2) (m : x ≠ 0) : mid245 x = 1 := by
    have cases2 : ∀ j : ZMod 2, j = 0 ∨ j = 1 := by decide
    exact (cases2 _).resolve_left (fun e => m (mid245.injective (e.trans (map_zero _).symm)))
  have e : class245 2 (P-Q) = 0 := by
    rw [map_sub,sub_eq_zero]; exact mid245.injective ((one _ h).trans (one _ k).symm)
  have f : (P-Q).val.comp (dn 2) = N243 (L - (unit242 2 1).val) := by
    change P.val.comp (dn 2) - Q.val.comp (dn 2) = _
    rw [b,c]
    apply AddMonoidHom.ext; intro x
    simp only [N243,turn243,AddMonoidHom.comp_apply,AddMonoidHom.add_apply,AddMonoidHom.sub_apply]
    abel
  obtain ⟨R,r⟩ := selectedV7247Adjust _ _ f e
  refine ⟨R,fun x => ?_⟩
  change W.val x = del242 R.val x
  rw [r,← a]
  change L (d 2 x) = L (d 2 x) - (unit242 2 1).val (d 2 x)
  rw [(unit242 2 1).property x,sub_zero]

theorem selectedV7247Fourth (W : signed247 4) : cls247 3 W = 0 := by
  let T : closed242 4 := ⟨W.val,W.property.1⟩
  obtain ⟨m,e⟩ := (selectedV7242Free 2).2 (class242 4 T)
  have b : class242 4 (T - m • F244) = 0 := by
    rw [map_sub,map_zsmul,selectedV7244Square,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_one,e,sub_self]
  obtain ⟨Q,t⟩ := (QuotientAddGroup.eq_zero_iff _).mp b
  change del242 (n := 3) Q = W.val - m • F244.val at t
  have g : class242 4 (-T - m • F244) = 0 := by
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨turn243 (n := 3) Q,?_⟩
    change del242 (turn243 (n := 3) Q) = -W.val - m • F244.val
    apply AddMonoidHom.ext; intro x
    change Q (τ _ (d 3 x)) = -W.val x - m • F244.val x
    rw [← selectedV7243Swap]
    have j := DFunLike.congr_fun t (τ 4 x)
    rw [AddMonoidHom.sub_apply,AddMonoidHom.smul_apply,
      show W.val (τ 4 x) = -W.val x from DFunLike.congr_fun ((selectedV7247Minus _).mp W.property.2) x,
      show F244.val (τ 4 x) = F244.val x from DFunLike.congr_fun selectedV7244Fixed x] at j
    exact j
  rw [map_sub,map_neg,map_zsmul,selectedV7244Square,← map_zsmul,zsmul_eq_mul,Int.cast_id,
    mul_one,← e,← map_neg,sub_eq_zero] at g
  have j := (selectedV7242Free 2).1 g
  rw [show m = 0 by omega,zero_smul,sub_zero] at t
  obtain ⟨P,l⟩ := selectedV7247Desc (n := 3) Q (by rw [t]; exact (selectedV7247Minus _).mp W.property.2)
  obtain ⟨R,k⟩ := selectedV7247Adjust _ _ l (selectedV7245Odd 1 _)
  exact (selectedV7247Exact W).mpr ⟨R,fun x => DFunLike.congr_fun (k.trans t).symm x⟩
end Vanish

section Polygon
/- Cone on a cycle of m intervals. The boundary is prescribed in
gap coordinates, with equality at adjacent endpoints. -/
variable {m : ℕ} [NeZero m]
abbrev Sector247 (m : ℕ) := Fin m × I × I
inductive seam247 (m : ℕ) [NeZero m] : Sector247 m → Sector247 m → Prop
  | radial (i : Fin m) (r : I) : seam247 m (i,r,1) (i+1,r,0)
  | centre (i j : Fin m) (s t : I) : seam247 m (i,0,s) (j,0,t)
abbrev Disk247 (m : ℕ) [NeZero m] := Quot (seam247 m)
def sector247 (i : Fin m) (r t : I) : Disk247 m := Quot.mk _ (i,r,t)

theorem selectedV7247Fill (f : Fin m → C(I,Fin n → I))
    (e : ∀ i, f i 1 = f (i+1) 0) :
    ∃ g : C(Disk247 m,Fin n → I), ∀ i t, g (sector247 i 1 t) = f i t := by
  let u : Sector247 m → Fin n → I := fun x k => x.2.1 * (f x.1 x.2.2 k)
  have a : Continuous u := by
    have b : Continuous (fun x : Sector247 m => f x.1 x.2.2) :=
      ((continuous_of_discreteTopology (f := f)).comp continuous_fst).eval
        (continuous_snd.comp continuous_snd)
    exact continuous_pi fun k => (continuous_fst.comp continuous_snd).mul ((continuous_apply k).comp b)
  have h : ∀ x y, seam247 m x y → u x = u y := by
    intro x y r
    cases r with
    | radial i r => funext k; simp [u,e i]
    | centre i j s t => funext k; simp [u]
  refine ⟨⟨Quot.lift u h,continuous_quot_lift h a⟩,fun i t => ?_⟩
  change u (i,1,t) = f i t
  funext k; simp [u]

theorem selectedV7247Pentagon (f : Fin 5 → C(I,Fin n → I))
    (e : ∀ i, f i 1 = f (i+1) 0) :
    ∃ g : C(Disk247 5,Fin n → I),
      (∀ i t, g (sector247 i 1 t) = f i t) ∧
      Continuous (fun x : Disk247 5 × SSet.toTop.obj K208 => cube243 n (g x.1) x.2) := by
  obtain ⟨g,h⟩ := selectedV7247Fill f e
  exact ⟨g,h,(selectedV7243Continuous n).comp
    ((g.continuous.comp continuous_fst).prodMk continuous_snd)⟩
end Polygon

section Classification
def b247 : signed247 1 := ⟨odd246.val,odd246.property,(selectedV7247Minus _).mpr selectedV7246Odd⟩
def c247 : signed247 2 := ⟨gen246.val,gen246.property,(selectedV7247Minus _).mpr selectedV7246Anti⟩

theorem selectedV7247Eq (W A : signed247 (n+1)) (m : ℤ) :
    cls247 n W = m • cls247 n A ↔
      ∃ P : Co242 n, turn243 P = -P ∧ W.val = m • A.val + del242 P := by
  rw [← map_zsmul,← sub_eq_zero,← map_sub,selectedV7247Exact]
  constructor
  · rintro ⟨Q,e⟩
    refine ⟨Q.val,(selectedV7247Minus _).mp Q.property,?_⟩
    have t : W.val - m • A.val = del242 Q.val := AddMonoidHom.ext e
    rw [← t,add_sub_cancel]
  rintro ⟨P,h,e⟩
  refine ⟨⟨P,(selectedV7247Minus _).mpr h⟩,fun x => ?_⟩
  change (W.val - m • A.val) x = del242 P x
  rw [e,add_sub_cancel_left]

theorem selectedV7247One : Nonempty (Twist247 0 ≃+ ZMod 2) := by
  apply selectedV7243Two (cls247 0 b247)
  · intro z
    obtain ⟨Q,e⟩ := (selectedV7247Exact _).mp z
    exact selectedV7246NoPrimitive _ ((selectedV7247Minus _).mp Q.property)
      (AddMonoidHom.ext fun c => (e c).symm)
  · obtain ⟨Q,h,e⟩ := selectedV7246Order
    rw [← map_add,selectedV7247Exact]
    refine ⟨⟨Q,(selectedV7247Minus _).mpr h⟩,fun x => ?_⟩
    rw [two_smul] at e
    exact (DFunLike.congr_fun e x).symm
  intro v
  obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 0) v
  obtain ⟨m,⟨_,_,h⟩,_⟩ := selectedV7246OddGenerate ⟨W.val,W.property.1⟩
    ((selectedV7247Minus _).mp W.property.2)
  exact ⟨m,(selectedV7247Eq W b247 m).mpr h⟩

theorem selectedV7247Two : Nonempty (Twist247 1 ≃+ ℤ) := by
  let f : ℤ →+ Twist247 1 :=
    ⟨⟨fun m => m • cls247 1 c247,zero_zsmul _⟩,fun a b => add_zsmul _ _ _⟩
  have t (v : Twist247 1) : ∃! k, v = f k := by
    obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 1) v
    obtain ⟨m,h,u⟩ := selectedV7246Generate ⟨W.val,W.property.1⟩
      ((selectedV7247Minus _).mp W.property.2)
    exact ⟨m,(selectedV7247Eq W c247 m).mpr h,
      fun k e => u k ((selectedV7247Eq W c247 k).mp e)⟩
  exact ⟨(AddEquiv.ofBijective f ⟨fun x y e => (t (f x)).unique rfl e,
    fun v => let ⟨x,h,_⟩ := t v; ⟨x,h.symm⟩⟩).symm⟩

def iterate247 (n : ℕ) : (k : ℕ) → Twist247 n ≃+ Twist247 (n+4*k)
  | 0 => AddEquiv.refl _
  | k+1 => (iterate247 n k).trans (period247 _)

theorem selectedV7247Groups (k : ℕ) :
    Nonempty (Twist247 (4*k) ≃+ ZMod 2) ∧ Nonempty (Twist247 (4*k+1) ≃+ ℤ) ∧
    Subsingleton (Twist247 (4*k+2)) ∧ Subsingleton (Twist247 (4*k+3)) := by
  have e (n : ℕ) : Nonempty (Twist247 (4*k+n) ≃+ Twist247 n) := by
    rw [Nat.add_comm]; exact ⟨(iterate247 n k).symm⟩
  have z (n : ℕ) (h : ∀ W : signed247 (n+1), cls247 n W = 0) :
      Subsingleton (Twist247 (4*k+n)) := by
    let f := (e n).some
    have b (x : Twist247 n) : x = 0 := by
      obtain ⟨W,rfl⟩ := QuotientAddGroup.mk'_surjective (bd247 n) x
      exact h W
    exact ⟨fun x y => f.injective ((b _).trans (b _).symm)⟩
  exact ⟨⟨(e 0).some.trans selectedV7247One.some⟩,⟨(e 1).some.trans selectedV7247Two.some⟩,
    z 2 selectedV7247Third,z 3 selectedV7247Fourth⟩

theorem selectedV7247Zero (A : signed247 0) : A = 0 := by
  have e := selectedV7246Constant A.val A.property.1
  have f := (selectedV7247Minus _).mp A.property.2
  apply Subtype.ext; apply AddMonoidHom.ext; intro x
  have h : A.val x = -A.val x := DFunLike.congr_fun (e.symm.trans f) x
  change A.val x = 0
  omega

theorem selectedV7247BC (W : closed242 p) (A : closed242 q)
    (h : anti246 W) (a : anti246 A) (k : ℕ) (e : p+q = 2*k+1) :
    ∃ P : coc244 (p+q), pull246 P = prod242 W A ∧ class245 _ P = 0 := by
  obtain ⟨P,b,t⟩ := selectedV7243Descend _ (selectedV7246Fixed W A h a)
  refine ⟨⟨P,b⟩,Subtype.ext t,?_⟩
  have z : ∀ x : H245 (p+q), x = 0 := by rw [e]; exact selectedV7245Odd k
  exact z _
end Classification

section Counterexample
/- On a mixed edge use the initial vertex. On the two triangles
sampled by back246 the diagonal coboundary vanishes, since the
second edge is vertical. The bar coboundary detects the change
of initial vertex. -/
def edge247 (t : List Bool) : Co242 1 := extend231 (X := U) fun s =>
  if t.headD false then atZero244 sheet246 s 0 else 0

def deltaEdge247 (i j : Bool) : Co242 2 := extend231 (X := U) fun s =>
  atOne244 (act243 i (edge247 [j])) s 1 2 - atOne244 (edge247 [xor i j]) s 0 2 +
    atOne244 (edge247 [i]) s 0 1

def diagonal247 (t : List Bool) := deltaEdge247 (t.headD false) (t.tail.headD false)

theorem selectedV7247Vertical (i : Bool) : deltaEdge247 i false = 0 := by
  have z : edge247 [false] = 0 := by
    apply selectedV7231Ext; intro s; simp [edge247,selectedV7231Basis]
  apply selectedV7231Ext; intro s
  rw [deltaEdge247,selectedV7231Basis,z,Bool.xor_false,show act243 i (0 : Co242 1) = 0 by
    cases i <;> simp [act243,show turn243 (0 : Co242 1) = 0 by rfl]]
  simp only [atOne244,AddMonoidHom.zero_apply,edge247,selectedV7231Basis,atZero244]
  rw [selectedV7244Pack _ ![0,2] ![0] ![0] (by funext u; fin_cases u; rfl),
    selectedV7244Pack _ ![0,1] ![0] ![0] (by funext u; fin_cases u; rfl)]
  abel

theorem selectedV7247Fibre : back246 edge247 0 = 0 := by
  apply selectedV7231Ext; intro s
  rw [back246,selectedV7231Basis,probe246,if_pos rfl,sub_zero]
  change edge247 [false] (B (pad246 (n := 1) 0 s)) = 0
  simp [edge247,selectedV7231Basis]

theorem selectedV7247Defect :
    back246 diagonal247 1 ≠ -del242 (back246 edge247 1) := by
  have a : back246 diagonal247 1 = 0 := by
    apply selectedV7231Ext; intro s
    rw [back246,selectedV7231Basis,probe246,if_neg (by decide)]
    change deltaEdge247 true false (B (pad246 (n := 2) 1 s)) -
      deltaEdge247 false false (B (pad246 (n := 2) 1 s)) = 0
    rw [selectedV7247Vertical,selectedV7247Vertical]; simp
  have b : back246 edge247 1 = sheet246 := by
    apply selectedV7231Ext; intro s
    rw [back246,selectedV7231Basis,probe246,if_neg (by decide)]
    let y := pad246 (n := 1) 1 s
    change edge247 [true] (B y) - edge247 [false] (B y) = _
    have e : pack242 y ![0] = s := by
      unfold y pad246
      rw [selectedV7244Pack _ _ _ id (by funext u; fin_cases u; rfl)]
      exact selectedV7244Identity _ _ rfl
    simp [edge247,selectedV7231Basis,atZero244,e]
  rw [a,b,Ne,eq_neg_iff_add_eq_zero,zero_add]
  intro h
  exact selectedV7246NoPrimitive 0 (by rw [neg_zero]; rfl) (by
    change del242 (0 : Co242 0) = del242 sheet246
    rw [h]; rfl)
end Counterexample

section Normalized
/- An order preserving map to a lower simplex factors through a
proper degeneracy, with no condition on nonmonotone vertex maps. -/
def vertical247 (W : Co242 n) :=
  ∀ m : ℕ, m < n → ∀ (s : Sim231 U m) (f : Fin (n+1) → Fin (m+1)),
    Monotone f → W (B (pack242 s f)) = 0

theorem selectedV7247Monotone (t : List Bool) :
    Monotone (fun j : ℕ => (t.take j).count false) := by
  intro i j h
  have a := congrArg (fun l : List Bool => l.count false) (List.take_append_drop i (t.take j))
  simp only [List.count_append,List.take_take,Nat.min_eq_left h] at a
  change (t.take i).count false ≤ (t.take j).count false
  omega

theorem selectedV7247Degenerate (F : Row246 n) (k : ℕ) (a : k ≤ n)
    (h : ∀ i, i < k → vertical247 (F i))
    (s : Sim231 U (n-k)) (t : List Bool) (i : ℕ) (u : i < k) :
    F i (B (tail246 i (path247 (n := n) k s t))) = 0 := by
  unfold tail246 path247
  rw [selectedV7244Pack _ _ _ _ rfl]
  apply h i u (n-k) (by omega)
  intro x y e
  have z : min (i+x.val) n ≤ min (i+y.val) n := by omega
  have b := selectedV7247Monotone t z
  change min ((t.take (min (i+x.val) n)).count false) (n-k) ≤
    min ((t.take (min (i+y.val) n)).count false) (n-k)
  change (t.take (min (i+x.val) n)).count false ≤ (t.take (min (i+y.val) n)).count false at b
  omega

theorem selectedV7247Inverse (F : Row246 n) (k : ℕ) (a : k ≤ n)
    (h : ∀ i, i < k → vertical247 (F i)) : sh247 (aw246 F) k = F k := by
  apply selectedV7231Ext; intro s
  rw [sh247,selectedV7231Basis,selectedV7247Unique]
  · let t := trial246 n k
    let y := path247 (n := n) k s t
    change aw246 F t (B y) = _
    rw [aw246,selectedV7231Basis,show lead246 t = k from (selectedV7246Trial k a).2.2,
      Finset.sum_range_succ]
    have z : (∑ i ∈ Finset.range k, F i (B (tail246 i y))) = 0 := by
      apply Finset.sum_eq_zero; intro i u
      exact selectedV7247Degenerate F k a h s t i (Finset.mem_range.mp u)
    rw [z,zero_add,show y = pad246 (n := n) k s from selectedV7247Path _ a s,selectedV7246Pad k a]
  intro t _ _ e
  rw [aw246,selectedV7231Basis]
  apply Finset.sum_eq_zero; intro i u
  rw [Finset.mem_range] at u
  exact selectedV7247Degenerate F k a h s t i (by omega)
end Normalized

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
#print axioms selectedV7247Minus
#print axioms selectedV7247Exact
#print axioms selectedV7247Cup
#print axioms selectedV7247Surj
#print axioms selectedV7247Ker
#print axioms selectedV7247Onto
#print axioms selectedV7247Period
#print axioms selectedV7247Norm
#print axioms selectedV7247Desc
#print axioms selectedV7247Adjust
#print axioms selectedV7247Transfer
#print axioms selectedV7247Third
#print axioms selectedV7247Fourth
#print axioms selectedV7247Fill
#print axioms selectedV7247Pentagon
#print axioms selectedV7247Eq
#print axioms selectedV7247One
#print axioms selectedV7247Two
#print axioms selectedV7247Groups
#print axioms selectedV7247Zero
#print axioms selectedV7247BC
#print axioms selectedV7247Vertical
#print axioms selectedV7247Fibre
#print axioms selectedV7247Defect
#print axioms selectedV7247Monotone
#print axioms selectedV7247Degenerate
#print axioms selectedV7247Inverse
end
end KUOS.Architecture.QiC60KanV7247
