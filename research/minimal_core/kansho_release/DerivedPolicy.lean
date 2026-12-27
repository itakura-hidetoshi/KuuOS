import ClosedProbe
namespace K14Budget.Trace.Probe.Derived
set_option autoImplicit false

def cushion (floor previous current : Nat) := floor + (current - previous)
def pauseUs (unit misses : Nat) := min 8000 (unit + 250 * (misses + 1))
def patience (longest : Nat) := min 8 (longest + 2)
def request (rate unresolved pressure : Nat) :=
  if pressure + 1 ≤ unresolved + 1 then 8 * rate else 8
def renew (misses : Nat) := decide (2 ≤ misses)
def batch (issued current demand : Nat) (limits : List Nat) :=
  generationQuota issued current (quota demand limits)

theorem covers (f a b : Nat) :
    f ≤ cushion f a b ∧ f + b ≤ cushion f a b + a := by
  unfold cushion
  omega

theorem boundedWait (u k : Nat) : 0 < pauseUs u k ∧ pauseUs u k ≤ 8000 := by
  unfold pauseUs
  omega

theorem cutoff (h : Nat) : 2 ≤ patience h ∧ patience h ≤ 8 := by
  unfold patience
  omega

theorem decreases (h k : Nat) (openGate : k < patience h) :
    patience h - (k+1) < patience h - k := by omega

theorem retry (h k : Nat) (small : k ≤ h+1) (hard : k < 8) :
    k < patience h := by unfold patience; omega

theorem pressureBound (r u p q : Nat) (hr : 1 ≤ r) (hp : p ≤ q) :
    request r u q ≤ request r u p := by
  unfold request
  split <;> split <;> omega

theorem eligible (i g d : Nat) (ls : List Nat) :
    1 ≤ batch i g d ls ↔ i = g ∧ 1 ≤ d ∧ ∀ a ∈ ls, 1 ≤ a := by
  by_cases h : i = g
  · simp [batch, generationQuota, h, allLimits]
  · simp [batch, generationQuota, h]

theorem noOverride (i g r u p : Nat) (ls : List Nat) (h : 0 ∈ ls) :
    batch i g (request r u p) ls = 0 := by
  unfold batch
  rw [missing _ _ h]
  simp [generationQuota]

theorem successor (g k n : Nat) (h : renew k = true) :
    generationQuota g (g + (if renew k then 1 else 0)) n = 0 := by
  apply stale
  rw [h]
  simp

theorem unboundedIff (f : Nat → Nat) :
    (∀ n, ∃ t, n ≤ doneBy f t) ↔ ∀ t, ∃ s, t ≤ s ∧ 0 < f s := by
  refine ⟨?_,eventual f⟩
  intro progress t
  apply Classical.byContradiction
  intro absent
  have zero : ∀ s, t ≤ s → f s = 0 := by
    intro s hs
    apply Classical.byContradiction
    intro nz
    exact absent ⟨s,hs,by omega⟩
  have bound : ∀ s, doneBy f s ≤ doneBy f t := by
    intro s
    by_cases h : t ≤ s
    · induction h with
      | refl => exact Nat.le_refl _
      | step h ih => rw [doneBy, zero _ h, Nat.add_zero]; exact ih
    · have h' : s ≤ t := by omega
      clear h zero absent
      induction h' with
      | refl => exact Nat.le_refl _
      | step _ ih => exact Nat.le_trans ih (Nat.le_add_right _ _)
  obtain ⟨s,hs⟩ := progress (doneBy f t + 1)
  have b := bound s
  omega

-- Only a system actually completing its admitted batches may use this equivalence.
theorem availableIff (i g d : Nat → Nat) (ls : Nat → List Nat) :
    (∀ n, ∃ t, n ≤ doneBy (fun s => batch (i s) (g s) (d s) (ls s)) t) ↔
    ∀ t, ∃ s, t ≤ s ∧ i s = g s ∧ 1 ≤ d s ∧ ∀ a ∈ ls s, 1 ≤ a := by
  rw [unboundedIff]
  simp only [Nat.lt_iff_add_one_le, Nat.zero_add, eligible]

#print axioms covers
#print axioms boundedWait
#print axioms cutoff
#print axioms decreases
#print axioms retry
#print axioms pressureBound
#print axioms eligible
#print axioms noOverride
#print axioms successor
#print axioms unboundedIff
#print axioms availableIff

#eval show IO Unit from do
  for h in [0:10] do
    for k in [0:9] do
      for u in [0,1,3,9000] do
        for p in [0:5] do
          for r in [1,4,8] do
            IO.println s!"RULE {h} {k} {u} {p} {r} {cushion 16 p u} {pauseUs u k} {patience h} {request r u p} {renew k}"
end K14Budget.Trace.Probe.Derived
