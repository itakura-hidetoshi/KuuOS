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
  simp [move] <;> (repeat' apply And.intro) <;> ring

theorem r3 (p : ℝ × ℝ) : rights 3 p =
    ⟨11166*p.1+7590+19701*p.2,
      3795*p.1+86340+28017*p.2,
      6567*p.1+18678+289026*p.2⟩ := by
  rw [nextR 2, r2]
  simp [move] <;> (repeat' apply And.intro) <;> ring

theorem r4 (p : ℝ × ℝ) : rights 4 p =
    ⟨272943*p.1+395694+1356534*p.2,
      197847*p.1+3862584+2119527*p.2,
      452178*p.1+1413018+19151451*p.2⟩ := by
  rw [nextR 3, r3]
  simp [move] <;> (repeat' apply And.intro) <;> ring

theorem r5 (p : ℝ × ℝ) : rights 5 p =
    ⟨7756974*p.1+20669490+91537155*p.2,
      10334745*p.1+174588444+152070075*p.2,
      30512385*p.1+101380050+1269591354*p.2⟩ := by
  rw [nextR 4, r4]
  simp [move] <;> (repeat' apply And.intro) <;> ring

theorem r6 (p : ℝ × ℝ) : rights 6 p =
    ⟨282860073*p.1+1108045818+6126731622*p.2,
      554022909*p.1+8006701176+10591394517*p.2,
      2042243874*p.1+7060929678+84188706669*p.2⟩ := by
  rw [nextR 5, r5]
  simp [move] <;> (repeat' apply And.intro) <;> ring

theorem r7 (p : ℝ × ℝ) : rights 7 p =
    ⟨13457699046*p.1+61573199382+408537004725*p.2,
      30786599691*p.1+374585686596+724714210377*p.2,
      136179001575*p.1+483142806918+5583764160810*p.2⟩ := by
  rw [nextR 6, r6]
  simp [move] <;> (repeat' apply And.intro) <;> ring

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
end Region18
