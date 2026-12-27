import ReserveTrace

namespace K14Budget.Trace.Probe
set_option autoImplicit false

-- Applicable after a new local sample, with positive calibrated costs.
theorem restart (d c w u v x y : Nat) (hu : 0 < u) (hv : 0 < v) :
    0 < nextCount true true true d c w u v x y ↔
    0 < d ∧ u+x ≤ c ∧ v+y ≤ w := by
  have h := restored true d c w u v x y 1 hu hv
  simp only [Nat.one_mul] at h
  omega

-- The probe has to fit before it can be sent. The worker may only
-- spend what remains after the probe. Apply independently to each meter.
theorem paid {cap floor used probe work : Nat}
    (t : Ledger cap floor used)
    (p : probe ≤ cap - (used + floor))
    (w : work ≤ cap - (used + probe + floor)) :
    used + probe + work + floor ≤ cap :=
  invariant (.charge (.charge t p) w)

def quota (n : Nat) (limits : List Nat) : Nat :=
  match limits with
  | [] => n
  | a :: rest => min a (quota n rest)

theorem allLimits (n k : Nat) (limits : List Nat) :
    k ≤ quota n limits ↔ k ≤ n ∧ ∀ a ∈ limits, k ≤ a := by
  induction limits with
  | nil => simp [quota]
  | cons a rest ih =>
    simp only [quota, Nat.le_min, ih, List.forall_mem_cons]
    exact ⟨fun h => ⟨h.2.1,h.1,h.2.2⟩,fun h => ⟨h.2.1,h.1,h.2.2⟩⟩

theorem missing (n : Nat) (limits : List Nat) (h : 0 ∈ limits) :
    quota n limits = 0 :=
  Nat.eq_zero_of_le_zero (((allLimits n _ limits).mp (Nat.le_refl _)).2 0 h)

-- A process cannot spend a stale generation's clearance.
def generationQuota (issued current n : Nat) := if issued = current then n else 0

theorem stale (issued current n : Nat) (h : issued ≠ current) :
    generationQuota issued current n = 0 := by simp [generationQuota,h]

-- Counts are actual completions. No assumptions about a uniform delay.
def doneBy (f : Nat → Nat) : Nat → Nat
  | 0 => 0
  | t+1 => doneBy f t + f t

theorem eventual (f : Nat → Nat)
    (fair : ∀ t, ∃ s, t ≤ s ∧ 0 < f s) :
    ∀ n, ∃ t, n ≤ doneBy f t := by
  have mono : ∀ t s, t ≤ s → doneBy f t ≤ doneBy f s := by
    intro t s h
    induction h with
    | refl => exact Nat.le_refl _
    | step _ ih => exact Nat.le_trans ih (Nat.le_add_right _ _)
  intro n
  induction n with
  | zero => exact ⟨0,Nat.zero_le _⟩
  | succ n ih =>
    obtain ⟨t, ht⟩ := ih
    obtain ⟨s,hs,hpos⟩ := fair t
    have h := mono t s hs
    exact ⟨s+1, by rw [doneBy]; omega⟩

theorem exhausted (f : Nat → Nat) (h : ∀ t, f t = 0) (t : Nat) :
    doneBy f t = 0 := by
  induction t with
  | zero => rfl
  | succ t ih => simp [doneBy,h,ih]

#print axioms restart
#print axioms paid
#print axioms allLimits
#print axioms missing
#print axioms stale
#print axioms eventual
#print axioms exhausted

#eval show IO Unit from do
  for n in [0:9] do
    for a in [0:9] do
      for b in [0:9] do
        for g in [0:2] do
          IO.println s!"PROBE {n} {a} {b} {g} {generationQuota g 1 (quota n [a,b])}"
end K14Budget.Trace.Probe
