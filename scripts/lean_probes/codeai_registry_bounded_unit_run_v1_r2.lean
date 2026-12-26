import artifacts.«olean-r114».UnitScheduleR114

/- R115: fuel-bounded early-stopping certified unit iteration.
Only the fixed finite context and schedule are covered. No external authority,
unrestricted search termination, or runtime-complexity assertion. -/
namespace KuuOSR115
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114
universe u v w

abbrev UnitRunResult {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :=
  Σ n : Nat, RemainingCheckpoint reg routes xs p a b c d n

def runUnits {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) : (fuel : Nat) → (n : Nat) → RemainingCheckpoint reg routes xs p a b c d n → UnitRunResult reg routes xs p a b c d
  | 0, n, z => ⟨n,z⟩
  | k+1, n, z =>
    if unitReady z.2.val then
      runUnits reg routes xs p a b c d ctx k (n+1) (advanceUnit reg routes xs p a b c d ctx n z)
    else ⟨n,z⟩

def runAllUnits {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : UnitRunResult reg routes xs p a b c d :=
  runUnits reg routes xs p a b c d ctx (scheduleLength z.2.val) n z

theorem min_unit_succ (k l t : Nat) (h : 1 + t = l) :
    min (k+1) l = 1 + min k t := by
  by_cases hk : k ≤ t
  · have hl : k+1 ≤ l := by omega
    rw [Nat.min_eq_left hl,Nat.min_eq_left hk]
    omega
  · have ht : t ≤ k := by omega
    have hl : l ≤ k+1 := by omega
    rw [Nat.min_eq_right hl,Nat.min_eq_right ht]
    omega

theorem unit_false_length (s : ContextSchedule) (h : unitReady s = false) :
    scheduleLength s = 0 :=
  congrArg scheduleLength ((unit_not_ready_empty s).mp h)

theorem length_zero_not_ready (s : ContextSchedule) (h : scheduleLength s = 0) :
    unitReady s = false := by
  cases hr : unitReady s with
  | false => rfl
  | true =>
    have hp := (unit_ready_iff_length s).mp hr
    omega

theorem certified_remaining_length {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : scheduleLength z.2.val = inventoryCount (contextFaults reg routes xs p a b c d) - n :=
  (congrArg scheduleLength z.2.property).trans (remaining_length (contextFaults reg routes xs p a b c d) n)

theorem run_units_zero {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    runUnits reg routes xs p a b c d ctx 0 n z = ⟨n,z⟩ := rfl

theorem run_units_stopped {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (h : unitReady z.2.val = false) :
    (runUnits reg routes xs p a b c d ctx fuel n z) = ⟨n,z⟩ := by
  cases fuel with
  | zero => rfl
  | succ k => simp [runUnits,h]

theorem run_units_index {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runUnits reg routes xs p a b c d ctx fuel n z).1 = n + min fuel (scheduleLength z.2.val) := by
  induction fuel generalizing n with
  | zero => simp [runUnits]
  | succ k ih =>
    cases hr : unitReady z.2.val with
    | false =>
      have hz := unit_false_length z.2.val hr
      simp [runUnits,hr,hz]
    | true =>
      rw [runUnits,if_pos hr]
      rw [ih (n+1) (advanceUnit reg routes xs p a b c d ctx n z)]
      have he := advance_unit_progress reg routes xs p a b c d ctx n z hr
      rw [min_unit_succ k _ _ he]
      omega

theorem run_units_length {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    scheduleLength (runUnits reg routes xs p a b c d ctx fuel n z).2.2.val = scheduleLength z.2.val - fuel := by
  have h0 := certified_remaining_length reg routes xs p a b c d n z
  have h1 := certified_remaining_length reg routes xs p a b c d (runUnits reg routes xs p a b c d ctx fuel n z).1 (runUnits reg routes xs p a b c d ctx fuel n z).2
  rw [h1,run_units_index reg routes xs p a b c d ctx fuel n z,← Nat.sub_sub,← h0]
  by_cases h : fuel ≤ scheduleLength z.2.val
  · rw [Nat.min_eq_left h]
  · have h' : scheduleLength z.2.val ≤ fuel := by omega
    rw [Nat.min_eq_right h']
    omega

theorem run_units_finish {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    finishRemaining reg routes xs p a b c d ctx (runUnits reg routes xs p a b c d ctx fuel n z).1 (runUnits reg routes xs p a b c d ctx fuel n z).2 = finishRemaining reg routes xs p a b c d ctx n z := by
  induction fuel generalizing n with
  | zero => rfl
  | succ k ih =>
    cases hr : unitReady z.2.val with
    | false =>
      exact congrArg
        (fun t : UnitRunResult reg routes xs p a b c d =>
          finishRemaining reg routes xs p a b c d ctx t.1 t.2)
        (run_units_stopped reg routes xs p a b c d ctx (k+1) n z hr)
    | true =>
      rw [runUnits,if_pos hr]
      exact (ih (n+1) (advanceUnit reg routes xs p a b c d ctx n z)).trans (unit_finish_invariant reg routes xs p a b c d ctx n z)

theorem run_units_stop_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    unitReady (runUnits reg routes xs p a b c d ctx fuel n z).2.2.val = false ↔ scheduleLength z.2.val ≤ fuel := by
  constructor
  · intro h
    have he := unit_false_length (runUnits reg routes xs p a b c d ctx fuel n z).2.2.val h
    rw [run_units_length reg routes xs p a b c d ctx fuel n z] at he
    omega
  · intro h
    apply length_zero_not_ready
    rw [run_units_length reg routes xs p a b c d ctx fuel n z]
    omega

theorem run_units_checkpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runUnits reg routes xs p a b c d ctx fuel n z).2.1.val = canonicalCheckpoint reg routes xs p a b c d (n+min fuel (scheduleLength z.2.val)) :=
  (runUnits reg routes xs p a b c d ctx fuel n z).2.1.property.trans
    (congrArg (canonicalCheckpoint reg routes xs p a b c d) (run_units_index reg routes xs p a b c d ctx fuel n z))

theorem run_units_tail {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runUnits reg routes xs p a b c d ctx fuel n z).2.2.val = suffixSchedule (contextFaults reg routes xs p a b c d) (n+min fuel (scheduleLength z.2.val)) :=
  (runUnits reg routes xs p a b c d ctx fuel n z).2.2.property.trans
    (congrArg (suffixSchedule (contextFaults reg routes xs p a b c d)) (run_units_index reg routes xs p a b c d ctx fuel n z))

theorem run_units_batch {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runUnits reg routes xs p a b c d ctx fuel n z).2.1.val =
      (advanceRemaining reg routes xs p a b c d ctx n (n+min fuel (scheduleLength z.2.val)) (Nat.le_add_right n _) z).1.val :=
  (run_units_checkpoint reg routes xs p a b c d ctx fuel n z).trans
    (advanceRemaining reg routes xs p a b c d ctx n (n+min fuel (scheduleLength z.2.val)) (Nat.le_add_right n _) z).1.property.symm

theorem run_all_index {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runAllUnits reg routes xs p a b c d ctx n z).1 = n + scheduleLength z.2.val := by
  unfold runAllUnits
  rw [run_units_index reg routes xs p a b c d ctx,Nat.min_self]

theorem run_all_stopped {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    unitReady (runAllUnits reg routes xs p a b c d ctx n z).2.2.val = false :=
  (run_units_stop_iff reg routes xs p a b c d ctx (scheduleLength z.2.val) n z).mpr (Nat.le_refl _)

theorem run_all_next_none {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    nextUnit reg routes xs p a b c d ctx (runAllUnits reg routes xs p a b c d ctx n z).1 (runAllUnits reg routes xs p a b c d ctx n z).2 = none :=
  next_unit_reject reg routes xs p a b c d ctx _ _ (run_all_stopped reg routes xs p a b c d ctx n z)

theorem run_all_final {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runAllUnits reg routes xs p a b c d ctx n z).2.1.val.1 = finishRemaining reg routes xs p a b c d ctx n z :=
  (stopped_finish_exact reg routes xs p a b c d ctx (runAllUnits reg routes xs p a b c d ctx n z).1 (runAllUnits reg routes xs p a b c d ctx n z).2 (run_all_stopped reg routes xs p a b c d ctx n z)).symm.trans
    (run_units_finish reg routes xs p a b c d ctx (scheduleLength z.2.val) n z)

theorem actual_run_all
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (n : Nat) (z : RemainingCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    (runAllUnits reg KuuOSR77.actualRoutes xs p a b c d ctx n z).2.1.val.1 =
      finishRemaining reg KuuOSR77.actualRoutes xs p a b c d ctx n z :=
  run_all_final reg KuuOSR77.actualRoutes xs p a b c d ctx n z

end KuuOSR115
