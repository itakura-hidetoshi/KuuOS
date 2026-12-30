import Build17

/-! Projective coordinates for the original open updates. Copyright Hidetoshi Itakura. -/
namespace Region18
open DHScale Close16
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 6000000

def box : Set (ℝ × ℝ) := Set.Icc ((42/100:ℝ),(99/100:ℝ)) (85/100,31/10)
def region : Set (ℝ × ℝ) :=
  box ∩ (fun p : ℝ × ℝ => p.1 - 3/20*p.2) ⁻¹' Set.Icc (22/100) (45/100)

theorem compact : IsCompact region := by
  have h : Continuous (fun p : ℝ × ℝ => p.1 - 3/20*p.2) := by fun_prop
  exact (show IsCompact box from isCompact_Icc).inter_right (isClosed_Icc.preimage h)

instance : CompactSpace region := isCompact_iff_compactSpace.mp compact

theorem anchors : ((65/100,145/100) : ℝ × ℝ) ∈ region ∧
    ((65/100,28/10) : ℝ × ℝ) ∈ region := by
  have test (x y : ℝ) : (x,y) ∈ region ↔
      ((42/100 ≤ x ∧ 99/100 ≤ y) ∧ (x ≤ 85/100 ∧ y ≤ 31/10)) ∧
      (22/100 ≤ x-3/20*y ∧ x-3/20*y ≤ 45/100) := Iff.rfl
  rw [test,test]
  norm_num

structure V where
  a : ℝ
  b : ℝ
  c : ℝ

def liftP (p : ℝ × ℝ) : V := ⟨p.1,1,p.2⟩
def proj (v : V) := (v.a/v.b,v.c/v.b)
def scale (r : ℝ) (v : V) : V := ⟨r*v.a,r*v.b,r*v.c⟩
def raw (s : State) : V := ⟨s.a,s.b,s.c⟩
def move (t : Bool) (v : V) : V :=
  if t then ⟨22*v.a+2*v.b+3*v.c,v.a+44*v.b+3*v.c,v.a+2*v.b+66*v.c⟩
  else ⟨66*v.a+2*v.b+v.c,3*v.a+44*v.b+v.c,3*v.a+2*v.b+22*v.c⟩

theorem actual (s : State) (h : gate s = true) (t : Bool) :
    raw (step gate s t) = move t (raw s) ∧ (step gate s t).k = 0 := by
  cases t <;> simp [step,h,update,raw,move] <;> (repeat' apply And.intro) <;> ring


def passes : State → List Bool → Prop
  | _, [] => True
  | s, t::w => gate s = true ∧ passes (step gate s t) w

def run (w : List Bool) (v : V) := w.foldl (fun z t => move t z) v

theorem simulate (w : List Bool) (s : State) (hk : s.k = 0) (h : passes s w) :
    raw (w.foldl (step gate) s) = run w (raw s) ∧ (w.foldl (step gate) s).k = 0 := by
  induction w generalizing s with
  | nil => exact ⟨rfl,hk⟩
  | cons t w ih =>
    obtain ⟨a,b⟩ := actual s h.1 t
    have e := ih _ b h.2
    rw [a] at e
    exact e

theorem homogeneous (w : List Bool) (r : ℝ) (v : V) :
    run w (scale r v) = scale r (run w v) := by
  induction w generalizing v with
  | nil => rfl
  | cons t w ih =>
    have e : move t (scale r v) = scale r (move t v) := by
      cases t <;> simp [move,scale] <;> (repeat' apply And.intro) <;> ring

    change run w (move t (scale r v)) = scale r (run w (move t v))
    rw [e,ih]

theorem projective (w : List Bool) (s : State) (hk : s.k = 0) (h : passes s w)
    (hb : 0 < (raw s).b) :
    proj (raw (w.foldl (step gate) s)) = proj (run w (liftP (proj (raw s)))) := by
  have e : raw s = scale (raw s).b (liftP (proj (raw s))) := by
    generalize raw s = v at *
    cases v with
    | mk a b c =>
      change 0 < b at hb
      simp only [scale,liftP,proj,mul_one,mul_div_cancel₀ _ hb.ne']
  rw [(simulate w s hk h).1]
  conv => lhs; rw [e,homogeneous]
  simp only [proj,scale,mul_div_mul_left _ _ hb.ne']

def word (n : ℕ) := List.replicate n true ++ [false]
def block (n : ℕ) (p : ℝ × ℝ) := run (word n) (liftP p)

theorem inside (v : V) (b : 0 < v.b)
    (a₁ : 42*v.b ≤ 100*v.a) (a₂ : 100*v.a ≤ 85*v.b)
    (c₁ : 99*v.b ≤ 100*v.c) (c₂ : 10*v.c ≤ 31*v.b)
    (l : 22*v.b ≤ 100*v.a-15*v.c) (u : 100*v.a-15*v.c ≤ 45*v.b) :
    proj v ∈ region := by
  change (((42/100 ≤ v.a/v.b ∧ 99/100 ≤ v.c/v.b) ∧
    (v.a/v.b ≤ 85/100 ∧ v.c/v.b ≤ 31/10)) ∧
    (22/100 ≤ v.a/v.b - 3/20*(v.c/v.b) ∧ v.a/v.b - 3/20*(v.c/v.b) ≤ 45/100))
  refine ⟨⟨⟨?_,?_⟩,⟨?_,?_⟩⟩,⟨?_,?_⟩⟩ <;> field_simp <;> linarith

def rights (n : ℕ) (p : ℝ × ℝ) := run (List.replicate n true) (liftP p)

theorem nextR (n : ℕ) (p : ℝ × ℝ) :
    rights (n+1) p = move true (rights n p) := by
  simp [rights,run,List.replicate_succ',List.foldl_append]

theorem finish (n : ℕ) (p : ℝ × ℝ) : block n p = move false (rights n p) := by
  simp [block,rights,run,word,List.foldl_append]

theorem r1 (p : ℝ × ℝ) : rights 1 p =
    ⟨22*p.1+2+3*p.2,
      1*p.1+44+3*p.2,
      1*p.1+2+66*p.2⟩ := by
  rw [nextR 0]
  change move true (liftP p) = _
  simp [move,liftP]

theorem r2 (p : ℝ × ℝ) : rights 2 p =
    ⟨489*p.1+138+270*p.2,
      69*p.1+1944+333*p.2,
      90*p.1+222+4365*p.2⟩ := by
  rw [nextR 1, r1]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem r3 (p : ℝ × ℝ) : rights 3 p =
    ⟨11166*p.1+7590+19701*p.2,
      3795*p.1+86340+28017*p.2,
      6567*p.1+18678+289026*p.2⟩ := by
  rw [nextR 2, r2]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem r4 (p : ℝ × ℝ) : rights 4 p =
    ⟨272943*p.1+395694+1356534*p.2,
      197847*p.1+3862584+2119527*p.2,
      452178*p.1+1413018+19151451*p.2⟩ := by
  rw [nextR 3, r3]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem r5 (p : ℝ × ℝ) : rights 5 p =
    ⟨7756974*p.1+20669490+91537155*p.2,
      10334745*p.1+174588444+152070075*p.2,
      30512385*p.1+101380050+1269591354*p.2⟩ := by
  rw [nextR 4, r4]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem r6 (p : ℝ × ℝ) : rights 6 p =
    ⟨282860073*p.1+1108045818+6126731622*p.2,
      554022909*p.1+8006701176+10591394517*p.2,
      2042243874*p.1+7060929678+84188706669*p.2⟩ := by
  rw [nextR 5, r5]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem r7 (p : ℝ × ℝ) : rights 7 p =
    ⟨13457699046*p.1+61573199382+408537004725*p.2,
      30786599691*p.1+374585686596+724714210377*p.2,
      136179001575*p.1+483142806918+5583764160810*p.2⟩ := by
  rw [nextR 6, r6]
  simp [move]
  (repeat' apply And.intro) <;> ring

theorem invariant (n : ℕ) (lo : 2 ≤ n) (hi : n ≤ 7) (p : ℝ × ℝ) (hp : p ∈ box) :
    0 < (block n p).b ∧ proj (block n p) ∈ region := by
  change (42/100 ≤ p.1 ∧ 99/100 ≤ p.2) ∧ (p.1 ≤ 85/100 ∧ p.2 ≤ 31/10) at hp
  obtain ⟨⟨a,b⟩,⟨c,d⟩⟩ := hp
  rw [finish]
  interval_cases n <;> (first | rw [r2] | rw [r3] | rw [r4] | rw [r5] | rw [r6] | rw [r7]) <;>
    refine ⟨?_,inside _ ?_ ?_ ?_ ?_ ?_ ?_ ?_⟩ <;>
    norm_num [move] <;> linarith only [a,b,c,d]

def action (n : ℕ) (lo : 2 ≤ n) (hi : n ≤ 7) (p : region) : region :=
  ⟨proj (block n p.val), (invariant n lo hi p.val p.property.1).2⟩

/-- The inverse slope map is increasing. Its exact secant identity
    gives the contraction directly without a mean value theorem. -/
def phi (A B C E t : ℝ) := (t*A-C)/(E-t*B)

theorem slopeDiff (A B C E t u : ℝ) (ht : 0 < E-t*B) (hu : 0 < E-u*B) :
    phi A B C E t - phi A B C E u =
      (A*E-B*C)/((E-t*B)*(E-u*B))*(t-u) := by
  have sub (x y d f : ℝ) (hd : 0 < d) (hf : 0 < f) :
      x/d-y/f = (x*f-y*d)/(d*f) := by
    field_simp
    <;> ring
  unfold phi
  rw [sub _ _ _ _ ht hu,div_mul_eq_mul_div]
  congr 1
  ring

theorem slopeBounds (A B C E t u m : ℝ) (hm : 0 < m)
    (ht : m ≤ E-t*B) (hu : m ≤ E-u*B)
    (hd : 0 < A*E-B*C) (hc : A*E-B*C ≤ 62/100*m^2) :
    (t ≠ u → phi A B C E t ≠ phi A B C E u) ∧
    |phi A B C E t - phi A B C E u| ≤ 62/100*|t-u| := by
  have a := hm.trans_le ht
  have b := hm.trans_le hu
  have p := mul_pos a b
  have k := div_pos hd p
  have h : (A*E-B*C)/((E-t*B)*(E-u*B)) ≤ 62/100 := by
    apply (div_le_iff₀ p).2
    refine hc.trans (mul_le_mul_of_nonneg_left ?_ (by norm_num))
    rw [sq]
    exact mul_le_mul ht hu hm.le a.le
  constructor
  · intro ne
    apply sub_ne_zero.mp
    rw [slopeDiff _ _ _ _ _ _ a b]
    exact mul_ne_zero k.ne' (sub_ne_zero.mpr ne)
  · rw [slopeDiff _ _ _ _ _ _ a b,abs_mul,abs_of_pos k]
    exact mul_le_mul_of_nonneg_right h (abs_nonneg _)

open Boundary15

theorem logSupport (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (ne : x ≠ y) :
    x*Real.log y - x*Real.log x < y-x := by
  have d : y/x ≠ 1 := fun e => ne ((div_eq_one_iff_eq hx.ne').mp e).symm
  have q := Real.log_lt_sub_one_of_pos (div_pos hy hx) d
  rw [Real.log_div hy.ne' hx.ne'] at q
  have h := mul_lt_mul_of_pos_left q hx
  rw [mul_sub,mul_sub,mul_div_cancel₀ _ hx.ne',mul_one] at h
  exact h

theorem entropySupport (x y : ℝ) (hx : 0 < x) (hx' : x < 1)
    (hy : 0 < y) (hy' : y < 1) (ne : x ≠ y) :
    entropy x * Real.log 2 < -(x*Real.log y + (1-x)*Real.log (1-y)) := by
  have a := logSupport x y hx hy ne
  have b := logSupport (1-x) (1-y) (by linarith) (by linarith) (by exact fun h => ne (by linarith))
  unfold entropy
  rw [div_mul_cancel₀ _ (Real.log_pos (by norm_num : (1:ℝ) < 2)).ne']
  linarith

theorem entropyStrict (x y t : ℝ) (hx : 0 < x) (hx' : x < 1)
    (hy : 0 < y) (hy' : y < 1) (ne : x ≠ y) (ht : 0 < t) (ht' : t < 1) :
    t*entropy x + (1-t)*entropy y < entropy (t*x+(1-t)*y) := by
  let z := t*x+(1-t)*y
  have u : 0 < 1-t := by linarith
  have hz : 0 < z := add_pos (mul_pos ht hx) (mul_pos u hy)
  have hz' : z < 1 := by
    unfold z
    nlinarith [mul_pos ht (sub_pos.mpr hx'),mul_pos u (sub_pos.mpr hy')]
  have xz : x ≠ z := by
    intro h
    apply mul_ne_zero u.ne' (sub_ne_zero.mpr ne)
    unfold z at h
    linarith
  have yz : y ≠ z := by
    intro h
    apply mul_ne_zero ht.ne' (sub_ne_zero.mpr ne)
    unfold z at h
    linarith
  have a := mul_lt_mul_of_pos_left (entropySupport x z hx hx' hz hz' xz) ht
  have b := mul_lt_mul_of_pos_left (entropySupport y z hy hy' hz hz' yz) u
  change _ < entropy z
  unfold entropy at a b ⊢
  apply (lt_div_iff₀ (Real.log_pos (by norm_num : (1:ℝ) < 2))).2
  have e : -(z*Real.log z+(1-z)*Real.log (1-z)) =
      t * -(x*Real.log z+(1-x)*Real.log (1-z)) +
      (1-t) * -(y*Real.log z+(1-y)*Real.log (1-z)) := by
    unfold z
    ring
  rw [e,add_mul,mul_assoc,mul_assoc (1-t)]
  exact add_lt_add a b

/-- Interior of a nonvertical chord between two ties lies strictly above threshold. -/
theorem chord (x y r s t : ℝ) (hx : 0 < x) (hx' : x < 1)
    (hy : 0 < y) (hy' : y < 1) (ne : x ≠ y) (ht : 0 < t) (ht' : t < 1)
    (a : score x r = 3/5) (b : score y s = 3/5) :
    3/5 < score (t*x+(1-t)*y) (t*r+(1-t)*s) := by
  have e := entropyStrict x y t hx hx' hy hy' ne ht ht'
  unfold score at a b ⊢
  linear_combination e - t*a - (1-t)*b

open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH

/-- A single reachable state defeats every code in the proposed finite list.
    The distinguishing query may depend on the code. -/
theorem memory {P I A : Type} [MetricSpace P] [CompactSpace P]
    (D : Build17.Data P I) (xs : List A) (decode : A → Query → Bool) :
    ∃ x, Here (step gate) root x ∧ ∀ a ∈ xs, ∃ q,
      decode a q ≠ obs (step gate) gate x q := by
  classical
  obtain ⟨t,ok,e⟩ := buildTree (step gate) gate (Here (step gate) root)
    (Build17.original D).2 xs.length
  by_contra! cover
  have h := treeBound (obs (step gate) gate) decode (Here (step gate) root) xs t ok cover
  omega

/-- A uniform lower bound, with no numerical logarithm approximation. -/
theorem gapQuarter : 3/16 < 1-entropy (1/4) := by
  have t : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have l : Real.log ((2:ℝ)^19) < Real.log ((3:ℝ)^12) :=
    Real.log_lt_log (by norm_num) (by norm_num)
  rw [Real.log_pow,Real.log_pow] at l
  norm_num at l
  rw [quarter]
  field_simp
  linarith

theorem chordLower (p : ℝ) (lo : 1/2 ≤ p) (hi : p < 3/4) :
    3/2 ≤ p + entropy p := by
  have a := Boundary15.half 0
  unfold score at a
  have b : entropy (3/4) = entropy (1/4) := by
    unfold entropy
    rw [show (1:ℝ)-3/4 = 1/4 by norm_num,show (1:ℝ)-1/4 = 3/4 by norm_num,add_comm]
  rcases lo.eq_or_lt with e | e
  · rw [← e]
    linarith
  have t : 0 < 4*p-2 := by linarith
  have h := entropyStrict (3/4) (1/2) (4*p-2) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) t (by linarith)
  rw [show (4*p-2)*(3/4)+(1-(4*p-2))*(1/2) = p by ring,b] at h
  have v : entropy (1/2) = 1 := by linarith
  rw [v] at h
  linarith [mul_pos t (sub_pos.mpr (show 3/4 < entropy (1/4) by linarith [Boundary15.slope.2]))]

def ready (s : State) : Prop :=
  s.k = 0 ∧ 0 < s.b ∧ s.a ≤ s.c ∧ 8*s.b ≤ 7*(s.a+s.c)

theorem readyGate (s : State) (h : ready s) : gate s = true := by
  obtain ⟨hk,hb,hac,hr⟩ := h
  have b : (0:ℝ) < s.b := by exact_mod_cast hb
  have ac : (s.a:ℝ) ≤ s.c := by exact_mod_cast hac
  have r : 8*(s.b:ℝ) ≤ 7*(s.a+s.c:ℝ) := by exact_mod_cast hr
  have m : 8/15 ≤ mix s := by
    unfold mix side mass
    push_cast
    field_simp
    linarith
  have q : 1/2 ≤ pr s ∧ pr s < 3/4 := by
    unfold pr num den mass
    push_cast
    constructor <;> field_simp <;> linarith [Nat.cast_nonneg (α := ℝ) s.a]
  have j := chordLower (pr s) q.1 q.2
  have gain := mul_le_mul m gapQuarter.le (by norm_num) (by linarith)
  simp [gate,hk]
  unfold score
  linarith

theorem readyNext (s : State) (h : ready s) : ready (step gate s true) := by
  have g := readyGate s h
  unfold ready at *
  simp [step,g,update]
  omega

theorem allRights (n : ℕ) (s : State) (h : ready s) : passes s (word n) := by
  induction n generalizing s with
  | zero => exact ⟨readyGate s h,trivial⟩
  | succ n ih =>
    rw [show word (n+1) = true :: word n by simp [word,List.replicate_succ]]
    exact ⟨readyGate s h,ih _ (readyNext s h)⟩

theorem initialWords (n : ℕ) : passes root (word n) :=
  allRights n root (by unfold ready root; norm_num)

theorem readyBox (s : State) (hk : s.k = 0) (hb : 0 < s.b)
    (h : proj (Region18.raw s) ∈ box) : ready s := by
  change (42/100 ≤ (s.a:ℝ)/s.b ∧ 99/100 ≤ (s.c:ℝ)/s.b) ∧
    ((s.a:ℝ)/s.b ≤ 85/100 ∧ (s.c:ℝ)/s.b ≤ 31/10) at h
  have b : (0:ℝ) < s.b := by exact_mod_cast hb
  obtain ⟨⟨u,v⟩,w,_⟩ := h
  field_simp at u v w
  refine ⟨hk,hb,?_,?_⟩
  · exact_mod_cast (show (s.a:ℝ) ≤ s.c by linarith)
  · exact_mod_cast (show 8*(s.b:ℝ) ≤ 7*(s.a+s.c:ℝ) by linarith)

theorem actualBlock (s : State) (hk : s.k = 0) (hb : 0 < s.b)
    (h : proj (Region18.raw s) ∈ box) (n : ℕ) (lo : 2 ≤ n) (hi : n ≤ 7) :
    let t := (word n).foldl (step gate) s
    t.k = 0 ∧ 0 < t.b ∧ proj (Region18.raw t) = proj (block n (proj (Region18.raw s))) ∧
      proj (Region18.raw t) ∈ region := by
  have pass := allRights n s (readyBox s hk hb h)
  have b : 0 < (Region18.raw s).b := by change (0:ℝ) < s.b; exact_mod_cast hb
  have eq := projective _ _ hk pass b
  have pos : ∀ w : List Bool, ∀ x : State, 0 < x.b → 0 < (w.foldl (step gate) x).b := by
    intro w
    induction w with
    | nil => exact fun _ a => a
    | cons i w ih =>
      intro x a
      apply ih
      cases i <;> cases g : gate x <;> simp [step,g,update] <;> omega
  dsimp only
  refine ⟨(simulate _ _ hk pass).2,pos _ _ hb,eq,?_⟩
  rw [eq]
  exact (invariant n lo hi _ h).2

theorem upperQuarter : 1-entropy (1/4) < 11/58 := by
  have t : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have l : Real.log ((3:ℝ)^29) < Real.log ((2:ℝ)^46) :=
    Real.log_lt_log (by norm_num) (by norm_num)
  rw [Real.log_pow,Real.log_pow] at l
  norm_num at l
  rw [quarter]
  field_simp
  linarith

theorem nearHalf (p : ℝ) (hp : 0 < p) (hq : p < 1) :
    1-2*(2*p-1)^2 ≤ entropy p := by
  have q := sub_pos.mpr hq
  have a := Real.log_le_sub_one_of_pos (mul_pos (by norm_num : (0:ℝ) < 2) hp)
  have b := Real.log_le_sub_one_of_pos (mul_pos (by norm_num : (0:ℝ) < 2) q)
  rw [Real.log_mul (by norm_num) hp.ne'] at a
  rw [Real.log_mul (by norm_num) q.ne'] at b
  have c := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 1/2)
  rw [Real.log_div (by norm_num) (by norm_num),Real.log_one] at c
  have d : 1 ≤ 2*Real.log 2 := by linarith
  unfold entropy
  apply (le_div_iff₀ (Real.log_pos (by norm_num : (1:ℝ) < 2))).2
  linarith only [mul_le_mul_of_nonneg_left a hp.le,mul_le_mul_of_nonneg_left b q.le,
    mul_le_mul_of_nonneg_left d (sq_nonneg (2*p-1))]

def prob (v : V) := (v.a+2*v.b+3*v.c)/(4*(v.a+v.b+v.c))
def ratio (v : V) := (v.a+v.c)/(v.a+v.b+v.c)
def test : List Bool := [true,true,true,false,true,true,false,true,true,false,false]
def endpoint (y : ℝ) := run test (liftP (65/100,y))

theorem lowEndpoint : score (prob (endpoint (145/100))) (ratio (endpoint (145/100))) < 3/5 := by
  let p := prob (endpoint (145/100))
  let r := ratio (endpoint (145/100))
  have data : 0 < p ∧ p < 1/2 ∧ 0 < r ∧ p + r*(11/58) < 3/5 := by
    norm_num [p,r,prob,ratio,endpoint,test,run,liftP,List.foldl,move]
  obtain ⟨a,b,c,d⟩ := data
  have e := entropySupport p (1/2) a (by linarith) (by norm_num) (by norm_num) b.ne
  rw [show (1:ℝ)-1/2 = 1/2 by norm_num,Real.log_div (by norm_num) (by norm_num),
    Real.log_one] at e
  have f : entropy p < 1 := by
    apply lt_of_mul_lt_mul_right _ (Real.log_pos (by norm_num : (1:ℝ) < 2)).le
    linarith
  change score p r < _
  unfold score
  linarith [mul_lt_mul_of_pos_left upperQuarter c]

theorem highEndpoint : 3/5 < score (prob (endpoint (28/10))) (ratio (endpoint (28/10))) := by
  let p := prob (endpoint (28/10))
  let r := ratio (endpoint (28/10))
  have data : 0 < p ∧ p < 1 ∧ 0 < r ∧ 3/5 < p - 2*(2*p-1)^2 + r*(3/16) := by
    norm_num [p,r,prob,ratio,endpoint,test,run,liftP,List.foldl,move]
  obtain ⟨a,b,c,d⟩ := data
  change _ < score p r
  unfold score
  linarith [nearHalf p a b,mul_lt_mul_of_pos_left gapQuarter c]

theorem passAppend (s : State) (v w : List Bool) (a : passes s v)
    (b : passes (v.foldl (step gate) s) w) : passes s (v++w) := by
  induction v generalizing s with
  | nil => exact b
  | cons i v ih => exact ⟨a.1,ih _ a.2 b⟩

def located (s : State) := s.k = 0 ∧ 0 < s.b ∧ proj (Region18.raw s) ∈ box

theorem extend (s : State) (h : located s) (n : ℕ) (lo : 2 ≤ n) (hi : n ≤ 7)
    (w : List Bool) (next : ∀ t, located t → passes t w) : passes s (word n ++ w) := by
  obtain ⟨k,b,p⟩ := h
  obtain ⟨k',b',_,r⟩ := actualBlock s k b p n lo hi
  exact passAppend s _ _ (allRights n s (readyBox s k b p)) (next _ ⟨k',b',r.1⟩)

theorem realTest (s : State) (h : located s) : passes s test := by
  change passes s (word 3 ++ (word 2 ++ (word 2 ++ [false])))
  refine extend s h 3 (by decide) (by decide) _ ?_
  intro a ha
  refine extend a ha 2 (by decide) (by decide) _ ?_
  intro b hb
  refine extend b hb 2 (by decide) (by decide) _ ?_
  intro c hc
  exact ⟨readyGate c (readyBox c hc.1 hc.2.1 hc.2.2),trivial⟩

end

#print axioms compact
#print axioms anchors
#print axioms actual
#print axioms simulate
#print axioms homogeneous
#print axioms projective
#print axioms inside
#print axioms nextR
#print axioms finish
#print axioms r1
#print axioms r2
#print axioms r3
#print axioms r4
#print axioms r5
#print axioms r6
#print axioms r7
#print axioms invariant
#print axioms slopeDiff
#print axioms slopeBounds
#print axioms logSupport
#print axioms entropySupport
#print axioms entropyStrict
#print axioms chord
#print axioms memory
#print axioms gapQuarter
#print axioms chordLower
#print axioms readyGate
#print axioms readyNext
#print axioms allRights
#print axioms initialWords
#print axioms readyBox
#print axioms actualBlock
#print axioms upperQuarter
#print axioms nearHalf
#print axioms lowEndpoint
#print axioms highEndpoint
#print axioms passAppend
#print axioms extend
#print axioms realTest
end Region18
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Region18.compact, ``Region18.anchors, ``Region18.actual, ``Region18.simulate, ``Region18.homogeneous, ``Region18.projective, ``Region18.inside, ``Region18.nextR, ``Region18.finish, ``Region18.r1, ``Region18.r2, ``Region18.r3, ``Region18.r4, ``Region18.r5, ``Region18.r6, ``Region18.r7, ``Region18.invariant, ``Region18.slopeDiff, ``Region18.slopeBounds, ``Region18.logSupport, ``Region18.entropySupport, ``Region18.entropyStrict, ``Region18.chord, ``Region18.memory, ``Region18.gapQuarter, ``Region18.chordLower, ``Region18.readyGate, ``Region18.readyNext, ``Region18.allRights, ``Region18.initialWords, ``Region18.readyBox, ``Region18.actualBlock, ``Region18.upperQuarter, ``Region18.nearHalf, ``Region18.lowEndpoint, ``Region18.highEndpoint, ``Region18.passAppend, ``Region18.extend, ``Region18.realTest]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"
