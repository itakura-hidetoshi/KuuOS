import AxisRules

namespace K14Budget.Trace.Probe.Derived.Frontier.Axis.Marginal
set_option autoImplicit false

def count (f : Nat → Bool) (xs : List Nat) := (xs.filter f).length
def delta (s a : Nat → Bool) := count (fun i => a i && !s i)
def overlap (s a : Nat → Bool) := count (fun i => a i && s i)

theorem increase (s a : Nat → Bool) (xs : List Nat) :
    count (fun i => s i || a i) xs = count s xs + delta s a xs := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    unfold delta count at *
    cases hs : s i <;> cases ha : a i <;>
      simp [List.filter_cons,hs,ha] <;> omega

theorem decompose (s a : Nat → Bool) (xs : List Nat) :
    count a xs = delta s a xs + overlap s a xs := by
  induction xs with
  | nil => rfl
  | cons i xs ih =>
    unfold delta overlap count at *
    cases hs : s i <;> cases ha : a i <;>
      simp [List.filter_cons,hs,ha] <;> omega

theorem redundant (s a : Nat → Bool) (xs : List Nat) :
    delta s a xs = 0 ↔ count a xs = overlap s a xs := by
  have := decompose s a xs
  omega

theorem diminishing (s t a : Nat → Bool) (h : ∀ i, s i = true → t i = true)
    (xs : List Nat) : delta t a xs ≤ delta s a xs := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons i xs ih =>
    have e := h i
    unfold delta count at *
    cases hs : s i <;> cases ht : t i <;> cases ha : a i <;>
      simp [List.filter_cons,hs,ht,ha] at e ⊢ <;> omega

-- A production is present only with a current witness for its two symbols.
def edge (a b : Nat → Bool) (xs : List Nat) := decide (0 < overlap a b xs)

theorem supported (a b : Nat → Bool) (xs : List Nat) :
    edge a b xs = true ↔ ∃ i ∈ xs, a i = true ∧ b i = true := by
  unfold edge overlap count
  have pos : ∀ l : List Nat, 0 < l.length ↔ ∃ i, i ∈ l := by
    intro l
    cases l with
    | nil => simp
    | cons i l => exact ⟨fun _ => ⟨i,by simp⟩,fun _ => Nat.zero_lt_succ _⟩
  rw [decide_eq_true_eq, pos]
  simp only [List.mem_filter, Bool.and_eq_true]
  constructor
  · rintro ⟨i, hi, hb, ha⟩
    exact ⟨i,hi,ha,hb⟩
  · rintro ⟨i, hi, ha, hb⟩
    exact ⟨i,hi,hb,ha⟩

theorem expire (a b : Nat → Bool) (xs : List Nat)
    (h : ∀ i ∈ xs, a i = true → b i = false) : edge a b xs = false := by
  cases e : edge a b xs with
  | false => rfl
  | true =>
    obtain ⟨i,hi,ha,hb⟩ := (supported a b xs).mp e
    have := h i hi ha
    simp_all

theorem replaceRule (r : Rule) (ks ls : List Nat) (f : Nat → Nat) :
    evalRule f (generate ks r) + (ls.map f).sum =
    evalRule f (generate ls r) + (ks.map f).sum := by
  rw [generated,generated]
  omega

-- Delivery order within an epoch is immaterial for a common value.
theorem delivery (a b : Option Nat)
    (h : ∀ x y, a = some x → b = some y → x = y) : join a b = join b a := by
  cases a with
  | none => cases b <;> rfl
  | some x =>
    cases b with
    | none => rfl
    | some y => exact congrArg some (h x y rfl rfl)

theorem recycle (used supply reclaimed cost : Nat)
    (h : reclaimed ≤ used) (ok : used - reclaimed + cost ≤ supply) :
    used + cost ≤ supply + reclaimed := by omega

theorem renewNecessary (f refill : Nat → Nat) (initial : Nat)
    (cap : ∀ t, doneBy f t ≤ initial + refill t)
    (liveWork : ∀ t, ∃ s, t ≤ s ∧ 0 < f s) :
    ∀ n, ∃ t, n ≤ refill t := by
  intro n
  obtain ⟨t,ht⟩ := (unboundedIff f).mpr liveWork (initial+n)
  have := cap t
  exact ⟨t,by omega⟩

theorem observerLoss (g n : Nat) (xs : List Nat) (lost : 0 ∈ xs) :
    batch g g n xs = 0 := hold g n xs lost

#print axioms increase
#print axioms decompose
#print axioms redundant
#print axioms diminishing
#print axioms supported
#print axioms expire
#print axioms replaceRule
#print axioms delivery
#print axioms recycle
#print axioms renewNecessary
#print axioms observerLoss

def testBit (n i : Nat) := decide (n / 2^i % 2 = 1)
#eval show IO Unit from do
  for i in [0:32] do
    for j in [0:32] do
      let xs := List.range 5
      IO.println s!"GAIN {i} {j} {delta (testBit i) (testBit j) xs} {overlap (testBit i) (testBit j) xs}"
end K14Budget.Trace.Probe.Derived.Frontier.Axis.Marginal
