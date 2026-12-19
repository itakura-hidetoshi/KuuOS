import artifacts.«olean-r115».BoundedUnitRunR115

/- R116 candidate. Explicit chronological trace of the pure bounded unit run.
Domain tags 0/1/2 retain left/right/outside identity. Matching a saved trace
does not authenticate external execution, confer authority, or certify
unrestricted search. -/
namespace KuuOSR116
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114 KuuOSR115
universe u v w

abbrev RepairTrace := List (Nat × RepairField)

def linearSchedule (s : ContextSchedule) : RepairTrace :=
  (s.1.map (fun x => (0,x)) ++ s.2.1.map (fun x => (1,x))) ++
    s.2.2.map (fun x => (2,x))

theorem linear_schedule_length (s : ContextSchedule) :
    (linearSchedule s).length = scheduleLength s := by
  simp [linearSchedule,scheduleLength,Nat.add_assoc]

theorem linear_unit_partition (s : ContextSchedule) :
    linearSchedule (unitSplit s).1 ++ linearSchedule (unitSplit s).2 = linearSchedule s := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> simp [linearSchedule,unitSplit]

theorem linear_unit_count (s : ContextSchedule) :
    (linearSchedule (unitSplit s).1).length = if unitReady s then 1 else 0 :=
  (linear_schedule_length (unitSplit s).1).trans (unit_head_count s)

abbrev TracedRunResult {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :=
  UnitRunResult reg routes xs p a b c d × RepairTrace

def runTraced {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) : (fuel : Nat) → (n : Nat) → RemainingCheckpoint reg routes xs p a b c d n → TracedRunResult reg routes xs p a b c d
  | 0,n,z => (⟨n,z⟩,[])
  | k+1,n,z =>
    if unitReady z.2.val then
      let t := runTraced reg routes xs p a b c d ctx k (n+1) (advanceUnit reg routes xs p a b c d ctx n z)
      (t.1,linearSchedule (unitSplit z.2.val).1 ++ t.2)
    else (⟨n,z⟩,[])

theorem traced_zero {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    runTraced reg routes xs p a b c d ctx 0 n z = (⟨n,z⟩,[]) := rfl

theorem traced_stopped {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (h : unitReady z.2.val = false) :
    (runTraced reg routes xs p a b c d ctx fuel n z) = (⟨n,z⟩,[]) := by
  cases fuel with
  | zero => rfl
  | succ k => simp [runTraced,h]

theorem traced_result_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).1 = (runUnits reg routes xs p a b c d ctx fuel n z) := by
  induction fuel generalizing n with
  | zero => rfl
  | succ k ih =>
    cases hr : unitReady z.2.val with
    | false =>
      exact (congrArg Prod.fst (traced_stopped reg routes xs p a b c d ctx (k+1) n z hr)).trans
        (run_units_stopped reg routes xs p a b c d ctx (k+1) n z hr).symm
    | true =>
      simp only [runTraced,runUnits,if_pos hr]
      exact ih (n+1) (advanceUnit reg routes xs p a b c d ctx n z)

theorem traced_partition {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).2 ++ linearSchedule (runTraced reg routes xs p a b c d ctx fuel n z).1.2.2.val = linearSchedule z.2.val := by
  induction fuel generalizing n with
  | zero => rfl
  | succ k ih =>
    cases hr : unitReady z.2.val with
    | false =>
      exact congrArg
        (fun t : TracedRunResult reg routes xs p a b c d => t.2 ++ linearSchedule t.1.2.2.val)
        (traced_stopped reg routes xs p a b c d ctx (k+1) n z hr)
    | true =>
      rw [runTraced,if_pos hr]
      change (linearSchedule (unitSplit z.2.val).1 ++ (runTraced reg routes xs p a b c d ctx k (n+1) (advanceUnit reg routes xs p a b c d ctx n z)).2) ++
        linearSchedule (runTraced reg routes xs p a b c d ctx k (n+1) (advanceUnit reg routes xs p a b c d ctx n z)).1.2.2.val = linearSchedule z.2.val
      rw [List.append_assoc,ih (n+1) (advanceUnit reg routes xs p a b c d ctx n z),advance_unit_tail reg routes xs p a b c d ctx n z]
      exact linear_unit_partition z.2.val

theorem traced_remaining_length {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    scheduleLength (runTraced reg routes xs p a b c d ctx fuel n z).1.2.2.val = scheduleLength z.2.val - fuel :=
  (congrArg (fun t : UnitRunResult reg routes xs p a b c d => scheduleLength t.2.2.val)
    (traced_result_exact reg routes xs p a b c d ctx fuel n z)).trans
    (run_units_length reg routes xs p a b c d ctx fuel n z)

theorem traced_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).2.length = min fuel (scheduleLength z.2.val) := by
  have he := congrArg List.length (traced_partition reg routes xs p a b c d ctx fuel n z)
  rw [List.length_append,linear_schedule_length (runTraced reg routes xs p a b c d ctx fuel n z).1.2.2.val,
    linear_schedule_length z.2.val,traced_remaining_length reg routes xs p a b c d ctx fuel n z] at he
  by_cases h : fuel ≤ scheduleLength z.2.val
  · rw [Nat.min_eq_left h]
    omega
  · have h' : scheduleLength z.2.val ≤ fuel := by omega
    rw [Nat.min_eq_right h']
    omega

theorem traced_prefix {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).2 = (linearSchedule z.2.val).take fuel := by
  have he := (traced_partition reg routes xs p a b c d ctx fuel n z).trans
    (List.take_append_drop fuel (linearSchedule z.2.val)).symm
  apply List.append_inj_left he
  rw [traced_count reg routes xs p a b c d ctx fuel n z,List.length_take,linear_schedule_length]

theorem traced_suffix {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    linearSchedule (runTraced reg routes xs p a b c d ctx fuel n z).1.2.2.val = (linearSchedule z.2.val).drop fuel := by
  have he := (traced_partition reg routes xs p a b c d ctx fuel n z).trans
    (List.take_append_drop fuel (linearSchedule z.2.val)).symm
  apply List.append_inj_right he
  rw [traced_count reg routes xs p a b c d ctx fuel n z,List.length_take,linear_schedule_length]

theorem traced_index {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).1.1 = n + (runTraced reg routes xs p a b c d ctx fuel n z).2.length := by
  exact (congrArg (fun t : UnitRunResult reg routes xs p a b c d => t.1)
    (traced_result_exact reg routes xs p a b c d ctx fuel n z)).trans
    ((run_units_index reg routes xs p a b c d ctx fuel n z).trans
      (congrArg (fun k : Nat => n + k)
        (traced_count reg routes xs p a b c d ctx fuel n z).symm))

theorem traced_compose {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel more : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx fuel n z).2 ++ (runTraced reg routes xs p a b c d ctx more (runTraced reg routes xs p a b c d ctx fuel n z).1.1 (runTraced reg routes xs p a b c d ctx fuel n z).1.2).2 = (runTraced reg routes xs p a b c d ctx (fuel+more) n z).2 := by
  rw [traced_prefix reg routes xs p a b c d ctx more (runTraced reg routes xs p a b c d ctx fuel n z).1.1 (runTraced reg routes xs p a b c d ctx fuel n z).1.2,
    traced_suffix reg routes xs p a b c d ctx fuel n z,traced_prefix reg routes xs p a b c d ctx fuel n z,
    traced_prefix reg routes xs p a b c d ctx (fuel+more) n z,List.take_drop]
  exact list_prefix_segment (linearSchedule z.2.val) fuel (fuel+more) (Nat.le_add_right fuel more)

theorem traced_full_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx (scheduleLength z.2.val) n z).2 = linearSchedule z.2.val := by
  rw [traced_prefix reg routes xs p a b c d ctx]
  apply List.take_of_length_le
  rw [linear_schedule_length]

theorem traced_full_final {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (runTraced reg routes xs p a b c d ctx (scheduleLength z.2.val) n z).1.2.1.val.1 = finishRemaining reg routes xs p a b c d ctx n z :=
  (congrArg (fun t : UnitRunResult reg routes xs p a b c d => t.2.1.val.1)
    (traced_result_exact reg routes xs p a b c d ctx (scheduleLength z.2.val) n z)).trans
    (run_all_final reg routes xs p a b c d ctx n z)

def traceCheck (s : ContextSchedule) (fuel : Nat) (t : RepairTrace) : Bool :=
  decide (t = (linearSchedule s).take fuel)

theorem trace_check_iff (s : ContextSchedule) (fuel : Nat) (t : RepairTrace) :
    traceCheck s fuel t = true ↔ t = (linearSchedule s).take fuel := by
  simp [traceCheck]

theorem trace_check_reject (s : ContextSchedule) (fuel : Nat) (t : RepairTrace)
    (h : t ≠ (linearSchedule s).take fuel) : traceCheck s fuel t = false := by
  simp [traceCheck,h]

theorem traced_check_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    traceCheck z.2.val fuel (runTraced reg routes xs p a b c d ctx fuel n z).2 = true :=
  (trace_check_iff z.2.val fuel _).mpr (traced_prefix reg routes xs p a b c d ctx fuel n z)

theorem actual_trace_complete
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (n : Nat) (z : RemainingCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    (runTraced reg KuuOSR77.actualRoutes xs p a b c d ctx (scheduleLength z.2.val) n z).2 =
      linearSchedule z.2.val :=
  traced_full_exact reg KuuOSR77.actualRoutes xs p a b c d ctx n z

end KuuOSR116
