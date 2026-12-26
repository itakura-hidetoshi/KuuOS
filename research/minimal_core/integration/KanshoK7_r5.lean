import KanshoK6
open KanshoK5 KanshoK6 Kuu.F112.Physical
namespace KanshoK7
set_option autoImplicit false
set_option maxHeartbeats 8000000
noncomputable section

inductive Expr where
  | atom (w : List Bool)
  | join (left right : Expr)

def spell : Expr → List Bool
  | .atom w => w
  | .join a b => spell a ++ spell b

def accepts (n : Nat) (t : Expr) (w : List Bool) := decide (w.take n = spell t)

def occurs (u v : List Bool) := ∃ l r, v = l ++ u ++ r
variable {X : Type} (word : X → List Bool) (seen : X → Prop)
def licensed (w : List Bool) := ∃ x, seen x ∧ occurs w (word x)
def grammar : Expr → Prop
  | .atom w => licensed word seen w
  | .join a b => licensed word seen (spell a ++ spell b) ∧ grammar a ∧ grammar b

theorem origin (e : Expr) (h : grammar word seen e) : licensed word seen (spell e) := by
  cases e with
  | atom _ => exact h
  | join a b => exact (show licensed word seen (spell a ++ spell b) ∧ _ from h).1

theorem splitRule (a b : List Bool) :
    grammar word seen (.join (.atom a) (.atom b)) ↔ licensed word seen (a ++ b) := by
  constructor
  · exact fun h => origin word seen _ h
  · rintro ⟨x,h,l,r,e⟩
    change licensed word seen (a ++ b) ∧ licensed word seen a ∧ licensed word seen b
    exact ⟨⟨x,h,l,r,e⟩,⟨x,h,l,b++r,by rw [e]; simp [List.append_assoc]⟩,
      ⟨x,h,l++a,r,by rw [e]; simp [List.append_assoc]⟩⟩

theorem withdrawn (e : Expr) (off : ∀ x, seen x → ¬ occurs (spell e) (word x)) :
    ¬ grammar word seen e := by
  intro g
  obtain ⟨x,h,d⟩ := origin word seen e g
  exact off x h d

theorem rotate (n : Nat) (a b c : Expr) (w : List Bool) :
    accepts n (.join (.join a b) c) w = accepts n (.join a (.join b c)) w := by
  simp [accepts,spell,List.append_assoc]

theorem replacement (n : Nat) (a b : List Bool) (w : List Bool) :
    accepts n (.join (.atom a) (.atom b)) w = accepts n (.atom (a++b)) w := rfl

variable (s : KanshoK3.Env) (r : Polygon)
theorem generate (known : KanshoK4.Paths s r → Prop) (x y : KanshoK4.Paths s r)
    (hx : known x) (same : prior s r x = prior s r y) (diff : trace s r x ≠ trace s r y) :
    ∃ n a b, grammar (trace s r) known (.join (.atom a) (.atom b)) ∧
      accepts n (.join (.atom a) (.atom b)) (trace s r x) ≠
      accepts n (.join (.atom a) (.atom b)) (trace s r y) := by
  let i := (synthesize s r x y same diff).val
  refine ⟨i.1,i.2.take 1,i.2.drop 1,?_,?_⟩
  · rw [splitRule,List.take_append_drop]
    refine ⟨x,hx,[],(trace s r x).drop i.1,?_⟩
    exact (List.take_append_drop i.1 (trace s r x)).symm
  · rw [replacement,replacement,List.take_append_drop]
    exact (firstSplit s r x y same diff).1

section Growth
-- No finiteness on the state or bound on memory length.
variable {O C M : Type} (update : (O × List M) → C → (O × List M))
  (review : (O × List M) → C → C)
local notation "F" => mutualStep update review
variable (debt reserve : ((O × List M) × C) → Nat)
theorem stabilize (x : (O × List M) × C)
    (pay : ∀ z, F z ≠ z → debt (F z) + reserve (F z) < debt z + reserve z)
    (k : Nat) :
    run F x (debt x + reserve x + k) = run F x (debt x + reserve x) := by
  rw [after]
  exact settled F _ (bounded F (fun z => debt z + reserve z) pay x _ (Nat.le_refl _)) k

theorem visible (observe : (O × List M) × C → X) (move : X → X)
    (factor : ∀ z, observe (F z) = move (observe z))
    (rank : X → Nat) (drop : ∀ a, move a ≠ a → rank (move a) < rank a)
    (x : (O × List M) × C) (k : Nat) :
    observe (run F x (rank (observe x)+k)) = observe (run F x (rank (observe x))) := by
  have liftRun : ∀ n, observe (run F x n) = run move (observe x) n := by
    intro n
    induction n with
    | zero => rfl
    | succ n ih => rw [run,factor,ih,run]
  rw [liftRun,liftRun,after]
  exact settled move _ (bounded move rank drop _ _ (Nat.le_refl _)) k
end Growth

def grow (z : List Bool × Bool) := (z.2 :: z.1,z.2)
theorem noRest (z : List Bool × Bool) : ¬ rests grow z := by
  rintro ⟨i,h⟩
  have len := congrArg (fun a : List Bool × Bool => a.1.length) h
  change (run grow z i).1.length + 1 = (run grow z i).1.length at len
  omega

-- Per concept and freshness epoch. Rent one per probe, buy for B once.
def online (B n : Nat) := if n < B then n else (B-1)+B
def offline (B n : Nat) := min n B
def chargeNow (B past : Nat) :=
  if past+1 < B then 1 else if past+1 = B then B else 0

theorem causal (B n : Nat) (pos : 0 < B) :
    online B (n+1) = online B n + chargeNow B n := by
  unfold online chargeNow
  split_ifs <;> omega

theorem competitive (B n : Nat) (pos : 0 < B) :
    offline B n ≤ online B n ∧ online B n ≤ 2 * offline B n := by
  unfold online offline
  split <;> omega

theorem combined (B : Nat) (pos : 0 < B) (durations : List Nat) :
    (durations.map (online B)).sum ≤ 2 * (durations.map (offline B)).sum := by
  induction durations with
  | nil => simp
  | cons n ns ih =>
    simp only [List.map_cons,List.sum_cons]
    have h := (competitive B n pos).2
    omega

theorem incompatible (first : Bool) :
    ¬ ((if first then 2 else 1 : Nat) = offline 2 1 ∧
       (if first then 2 else 3 : Nat) = offline 2 3) := by
  cases first <;> decide

-- If an episode ends on the first purchase, any deterministic threshold
-- pays at least (2 B - 1)/B times the hindsight optimum in that episode.
def threshold (B t n : Nat) := if n < t then n else (t-1)+B

theorem inHindsight (B n : Nat) (pos : 0 < B) :
    (∃ t, 0 < t ∧ threshold B t n = offline B n) ∧
    ∀ t, 0 < t → offline B n ≤ threshold B t n := by
  constructor
  · by_cases h : n < B
    · exact ⟨B,pos,by simp [threshold,offline,h,min_eq_left (Nat.le_of_lt h)]⟩
    · refine ⟨1,by decide,?_⟩
      unfold threshold offline
      split <;> omega
  · intro t _
    unfold threshold offline
    split <;> omega

theorem sharp (B n : Nat) (pos : 0 < B) :
    B * online B n ≤ (2*B-1) * offline B n := by
  unfold online offline
  split
  · rename_i h
    rw [min_eq_left (Nat.le_of_lt h)]
    exact Nat.mul_le_mul_right n (by omega)
  · rename_i h
    rw [min_eq_right (Nat.le_of_not_gt h),Nat.mul_comm B,show B-1+B = 2*B-1 by omega]

theorem worst (B t : Nat) (pos : 0 < B) (ht : 0 < t) :
    (2*B-1) * offline B t ≤ B * threshold B t t := by
  unfold threshold offline
  rw [if_neg (Nat.lt_irrefl t)]
  by_cases h : t ≤ B
  · rw [min_eq_left h]
    have v := Nat.mul_le_mul_left (B-1) h
    rw [Nat.sub_mul,Nat.sub_mul,one_mul,one_mul] at v
    rw [Nat.sub_mul,one_mul,Nat.mul_assoc, Nat.mul_add B, Nat.mul_sub, Nat.mul_one]
    have a := Nat.mul_le_mul_right t pos
    have b := Nat.mul_le_mul_left B ht
    have c := Nat.mul_le_mul_left B pos
    change 1 * t ≤ B * t at a
    change B * 1 ≤ B * t at b
    change B * 1 ≤ B * B at c
    rw [one_mul] at a
    rw [Nat.mul_one] at b c
    omega
  · rw [min_eq_right (by omega),Nat.mul_comm B (t-1+B)]
    exact Nat.mul_le_mul_right B (by omega)

theorem noPurchase (B : Nat) (pos : 0 < B) :
    (2*B-1) * offline B (2*B) < B * (2*B) := by
  unfold offline
  rw [min_eq_right (by omega), Nat.mul_comm B (2*B)]
  exact Nat.mul_lt_mul_of_pos_right (by omega) pos

theorem epochs (B : Nat) (pos : 0 < B) (durations : List Nat) :
    B * (durations.map (online B)).sum ≤ (2*B-1) * (durations.map (offline B)).sum := by
  induction durations with
  | nil => simp
  | cons n ns ih =>
    simp only [List.map_cons,List.sum_cons,Nat.mul_add]
    exact Nat.add_le_add (sharp B n pos) ih

section Ground
variable (known : KanshoK4.Paths s r → Prop)
abbrev Rule := Nat × {e : Expr // grammar (trace s r) known e}
def testRule (i : Rule s r known) (x : KanshoK4.Paths s r) :=
  accepts i.1 i.2.val (trace s r x)

theorem completeOnSupport :
    ∃ d : KanshoK3.Reading × (Rule s r known → Bool) → List Bool,
      ∀ x : Subtype known, d (prior s r x.val,fun i => testRule s r known i x.val) = trace s r x.val := by
  have h : ∀ x y : Subtype known, prior s r x.val = prior s r y.val →
      trace s r x.val ≠ trace s r y.val → ∃ i, True ∧
        testRule s r known i x.val ≠ testRule s r known i y.val := by
    intro x y e ne
    obtain ⟨n,a,b,ok,h⟩ := generate s r known x.val y.val x.property e ne
    exact ⟨(n,⟨_,ok⟩),trivial,h⟩
  obtain ⟨d,hd⟩ := (R85CU.hitIff (fun x : Subtype known => prior s r x.val)
    (fun x => trace s r x.val) (fun i x => testRule s r known i x.val)
    (fun _ => True) []).mpr h
  exact ⟨fun a => d (a.1,fun i => a.2 i.val),fun x => hd x⟩

theorem cannotPostprocess (x y : KanshoK4.Paths s r) (e : prior s r x = prior s r y)
    (d : trace s r x ≠ trace s r y) (blind : ∀ i, testRule s r known i x = testRule s r known i y)
    {Z : Type} (post : KanshoK3.Reading × (Rule s r known → Bool) → Z) :
    ¬ ∃ dec : Z → List Bool, ∀ w, dec (post (prior s r w,fun i => testRule s r known i w)) =
      trace s r w :=
  gap (prior s r) (trace s r) (testRule s r known) x y e d blind post

theorem noGhost (empty : ∀ x, ¬ known x) : IsEmpty (Rule s r known) := by
  refine ⟨fun i => ?_⟩
  obtain ⟨x,h,_⟩ := origin _ _ _ i.2.property
  exact empty x h

theorem forgetSafe (keep : Rule s r known → Prop) :
    (∃ d : KanshoK3.Reading × (Subtype keep → Bool) → List Bool,
      ∀ x, d (prior s r x,R85CU.extra (testRule s r known) keep x) = trace s r x) ↔
    ∀ x y, prior s r x = prior s r y → trace s r x ≠ trace s r y →
      ∃ i, keep i ∧ testRule s r known i x ≠ testRule s r known i y :=
  R85CU.hitIff _ _ _ _ []
end Ground

section Infinite
variable (f : X → X) (x : X)
def stopsAt (u : X) (n : Nat) := f (run f u n) = run f u n
open Classical in
noncomputable def delay (u : X) :=
  if h : ∃ n, stopsAt f u n then Nat.find h else 0

theorem shiftRun (u : X) (k : Nat) : run f u (k+1) = run f (f u) k := by
  exact (congrArg (run f u) (Nat.add_comm k 1)).trans (after f u 1 k)

theorem rankIff :
    rests f x ↔ ∃ R : X → Nat, ∀ n, f (run f x n) ≠ run f x n →
      R (run f x (n+1)) < R (run f x n) := by
  classical
  constructor
  · rintro ⟨k,h⟩
    have total : ∀ n, ∃ j, stopsAt f (run f x n) j := by
      intro n
      refine ⟨k,?_⟩
      unfold stopsAt
      rw [← after,Nat.add_comm,after,settled f _ h]
      exact h
    refine ⟨delay f,?_⟩
    intro n ne
    unfold delay
    rw [dif_pos (total (n+1)),dif_pos (total n)]
    have v := Nat.find_spec (total n)
    generalize Nat.find (total n) = j at v ⊢
    cases j with
    | zero => exact False.elim (ne v)
    | succ j =>
      unfold stopsAt at v
      rw [shiftRun f (run f x n) j] at v
      have step : stopsAt f (run f x (n+1)) j := v
      exact Nat.lt_succ_of_le (Nat.find_min' (total (n+1)) step)
  · rintro ⟨R,h⟩
    by_contra never
    have dec : ∀ n, R (run f x n) + n ≤ R x := by
      intro n
      induction n with
      | zero => exact Nat.le_refl _
      | succ n ih =>
        have lt := h n (fun e => never ⟨n,e⟩)
        omega
    have z := dec (R x + 1)
    omega
end Infinite

-- For one common prefix depth d>0, the immutable suffixes and
-- request-length fields are identical under both representations.
def headerCost (d count : Nat) (useDef : Bool) :=
  if useDef then d + 1 + count else d * count
def compress (d count : Nat) := decide (d+1 < (d-1)*count)

theorem beneficial (d count : Nat) (hd : 0 < d) :
    compress d count = true ↔ headerCost d count true < headerCost d count false := by
  simp only [compress,decide_eq_true_eq,headerCost,if_true,Bool.false_eq_true,if_false]
  rw [Nat.sub_mul,one_mul]
  omega

theorem byGroup (d : Nat) (hd : 0 < d) (counts : List Nat) (policy : Nat → Bool) :
    (counts.map (fun n => headerCost d n (compress d n))).sum ≤
      (counts.map (fun n => headerCost d n (policy n))).sum := by
  induction counts with
  | nil => simp
  | cons n ns ih =>
    simp only [List.map_cons,List.sum_cons]
    refine Nat.add_le_add ?_ ih
    have h := beneficial d n hd
    cases e : compress d n <;> cases policy n <;> simp [e] at h ⊢ <;> omega

section Guard
-- cash already spent plus a reserve for emptying the cache.
def guard (allowance spent stock clock fee next : Nat) (hit : Bool) : Nat × Nat :=
  if spent + fee + next ≤ 4*(clock+1)+allowance then (spent+fee,next)
  else (spent+stock+(if hit then 0 else 4),0)
theorem guardStep (a p s t fee next : Nat) (hit : Bool)
    (ok : p + s ≤ 4*t+a) :
    (guard a p s t fee next hit).1 + (guard a p s t fee next hit).2 ≤ 4*(t+1)+a := by
  unfold guard
  split
  · rename_i h
    exact h
  · cases hit <;> simp <;> omega

def guarded (a : Nat) (proposal : Nat → Nat × Nat → Nat × Nat × Bool) :
    Nat → Nat × Nat
  | 0 => (0,0)
  | t+1 =>
    let p := guarded a proposal t
    let q := proposal t p
    guard a p.1 p.2 t q.1 q.2.1 q.2.2

theorem lossBound (a : Nat) (proposal : Nat → Nat × Nat → Nat × Nat × Bool) (n : Nat) :
    (guarded a proposal n).1 + (guarded a proposal n).2 ≤ 4*n+a := by
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    let q := proposal n (guarded a proposal n)
    exact guardStep a _ _ n q.1 q.2.1 q.2.2 ih

theorem initialBarrier (a : Nat) (small : a < 7) :
    guard a 0 0 0 10 1 false = (4,0) := by
  unfold guard
  split
  · omega
  · rfl
end Guard
end
end KanshoK7


#print axioms KanshoK7.origin
#print axioms KanshoK7.splitRule
#print axioms KanshoK7.withdrawn
#print axioms KanshoK7.rotate
#print axioms KanshoK7.replacement
#print axioms KanshoK7.generate
#print axioms KanshoK7.stabilize
#print axioms KanshoK7.visible
#print axioms KanshoK7.noRest
#print axioms KanshoK7.causal
#print axioms KanshoK7.competitive
#print axioms KanshoK7.combined
#print axioms KanshoK7.incompatible
#print axioms KanshoK7.inHindsight
#print axioms KanshoK7.sharp
#print axioms KanshoK7.worst
#print axioms KanshoK7.noPurchase
#print axioms KanshoK7.epochs
#print axioms KanshoK7.completeOnSupport
#print axioms KanshoK7.cannotPostprocess
#print axioms KanshoK7.noGhost
#print axioms KanshoK7.forgetSafe
#print axioms KanshoK7.shiftRun
#print axioms KanshoK7.rankIff
#print axioms KanshoK7.beneficial
#print axioms KanshoK7.byGroup
#print axioms KanshoK7.guardStep
#print axioms KanshoK7.lossBound
#print axioms KanshoK7.initialBarrier
