import artifacts.«olean-r109».ContextCheckpointR109

/- R110 candidate: fixed-origin, forward-only checkpoint intervals.
No external authentication, runtime speed bound, or action authority. -/
namespace KuuOSR110
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109
universe u v w

def segmentSchedule (f : ContextFaultInventory) (n m : Nat) : ContextSchedule :=
  ((prefixSchedule f m).1.drop n,
    (prefixSchedule f m).2.1.drop (n - scopeCount f.1),
    (prefixSchedule f m).2.2.drop (n - scopeCount f.1 - scopeCount f.2.1))

theorem list_prefix_segment {β : Type u} (l : List β) (n m : Nat) (h : n ≤ m) :
    l.take n ++ (l.take m).drop n = l.take m := by
  induction l generalizing n m with
  | nil => simp
  | cons x xs ih =>
    cases n with
    | zero => simp
    | succ n =>
      cases m with
      | zero => omega
      | succ m =>
        have h' : n ≤ m := by omega
        simp only [List.take_succ_cons, List.drop_succ_cons, List.cons_append]
        exact congrArg (List.cons x) (ih n m h')

theorem prefix_segment_concat (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    concatSchedules (prefixSchedule f n) (segmentSchedule f n m) = prefixSchedule f m := by
  have hr : n - scopeCount f.1 ≤ m - scopeCount f.1 := by omega
  have ho : n - scopeCount f.1 - scopeCount f.2.1 ≤
      m - scopeCount f.1 - scopeCount f.2.1 := by omega
  exact Prod.ext (list_prefix_segment (scopeSchedule f.1) n m h)
    (Prod.ext (list_prefix_segment (scopeSchedule f.2.1) _ _ hr)
      (list_prefix_segment (scopeSchedule f.2.2) _ _ ho))

theorem concat_schedule_length (s t : ContextSchedule) :
    scheduleLength (concatSchedules s t) = scheduleLength s + scheduleLength t := by
  simp only [scheduleLength, concatSchedules, List.length_append]
  omega

theorem segment_count_balance (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    scheduleLength (prefixSchedule f n) + scheduleLength (segmentSchedule f n m) =
      scheduleLength (prefixSchedule f m) := by
  have he := congrArg scheduleLength (prefix_segment_concat f n m h)
  rw [concat_schedule_length] at he
  exact he

theorem segment_schedule_length (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    scheduleLength (segmentSchedule f n m) =
      min m (inventoryCount f) - min n (inventoryCount f) := by
  have he := segment_count_balance f n m h
  simp only [prefix_schedule_length] at he
  omega

theorem run_prefix_segment {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    let q := runSchedules target p a b (prefixSchedule f n)
    runSchedules target q.2.2 q.1 q.2.1 (segmentSchedule f n m) =
      runSchedules target p a b (prefixSchedule f m) := by
  have he := run_concat_schedules target p a b (prefixSchedule f n) (segmentSchedule f n m)
  rw [prefix_segment_concat f n m h] at he
  exact he.symm

def advanceCore {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) : PrefixCheckpoint ι κ α :=
  let f := contextFaults reg routes xs p a b c d
  let s := segmentSchedule f n m
  (runSchedules (expectedPacket reg routes xs) z.1.2.2 z.1.1 z.1.2.1 s,
    z.2.1 + scheduleLength s, scheduleCoverage (suffixSchedule f m))

def advanceCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) : Option (PrefixCheckpoint ι κ α) :=
  if n ≤ m ∧ checkpointCheck reg routes xs p a b c d n z = true then some (advanceCore reg routes xs p a b c d n m z) else none

theorem advance_core_canonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) :
    advanceCore reg routes xs p a b c d n m (canonicalCheckpoint reg routes xs p a b c d n) = canonicalCheckpoint reg routes xs p a b c d m := by
  apply Prod.ext
  · exact run_prefix_segment (expectedPacket reg routes xs) p a b (contextFaults reg routes xs p a b c d) n m h
  · apply Prod.ext
    · exact segment_count_balance (contextFaults reg routes xs p a b c d) n m h
    · rfl

theorem advance_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) (ho : n ≤ m) (hc : checkpointCheck reg routes xs p a b c d n z = true) :
    advanceCheckpoint reg routes xs p a b c d n m z = some (canonicalCheckpoint reg routes xs p a b c d m) := by
  have he := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mp hc
  unfold advanceCheckpoint
  rw [if_pos ⟨ho,hc⟩,he]
  exact congrArg some (advance_core_canonical reg routes xs p a b c d n m ho)

theorem advance_reverse_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) (h : ¬ n ≤ m) :
    advanceCheckpoint reg routes xs p a b c d n m z = none := by
  simp [advanceCheckpoint,h]

theorem advance_bad_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) (h : checkpointCheck reg routes xs p a b c d n z = false) :
    advanceCheckpoint reg routes xs p a b c d n m z = none := by
  simp [advanceCheckpoint,h]

theorem advance_some_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z out : PrefixCheckpoint ι κ α) :
    advanceCheckpoint reg routes xs p a b c d n m z = some out ↔
      n ≤ m ∧ checkpointCheck reg routes xs p a b c d n z = true ∧ canonicalCheckpoint reg routes xs p a b c d m = out := by
  by_cases ho : n ≤ m
  · cases hc : checkpointCheck reg routes xs p a b c d n z with
    | false => simp [advance_bad_reject reg routes xs p a b c d n m z hc,ho,hc]
    | true => simp [advance_valid reg routes xs p a b c d n m z ho hc,ho,hc]
  · simp [advance_reverse_reject reg routes xs p a b c d n m z ho,ho]

theorem advance_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z : PrefixCheckpoint ι κ α) :
    advanceCheckpoint reg routes xs p a b c d n m z = none ↔
      ¬ n ≤ m ∨ checkpointCheck reg routes xs p a b c d n z = false := by
  by_cases ho : n ≤ m
  · cases hc : checkpointCheck reg routes xs p a b c d n z with
    | false => simp [advance_bad_reject reg routes xs p a b c d n m z hc,ho,hc]
    | true => simp [advance_valid reg routes xs p a b c d n m z ho hc,ho,hc]
  · simp [advance_reverse_reject reg routes xs p a b c d n m z ho,ho]

theorem advance_identity {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) (hc : checkpointCheck reg routes xs p a b c d n z = true) :
    advanceCheckpoint reg routes xs p a b c d n n z = some z :=
  (advance_valid reg routes xs p a b c d n n z (Nat.le_refl n) hc).trans
    (congrArg some ((checkpoint_check_iff_equal reg routes xs p a b c d n z).mp hc).symm)

theorem advance_output_checked {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z out : PrefixCheckpoint ι κ α)
    (h : advanceCheckpoint reg routes xs p a b c d n m z = some out) :
    checkpointCheck reg routes xs p a b c d m out = true := by
  have he := (advance_some_iff reg routes xs p a b c d n m z out).mp h
  rw [← he.2.2]
  exact canonical_checkpoint_accepts reg routes xs p a b c d m

theorem advance_count_delta {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z out : PrefixCheckpoint ι κ α)
    (h : advanceCheckpoint reg routes xs p a b c d n m z = some out) :
    z.2.1 + scheduleLength (segmentSchedule (contextFaults reg routes xs p a b c d) n m) = out.2.1 := by
  have he := (advance_some_iff reg routes xs p a b c d n m z out).mp h
  have hz := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mp he.2.1
  rw [hz,← he.2.2]
  exact segment_count_balance (contextFaults reg routes xs p a b c d) n m he.1

theorem advance_compose {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m k : Nat) (z : PrefixCheckpoint ι κ α) (hnm : n ≤ m) (hmk : m ≤ k) :
    (advanceCheckpoint reg routes xs p a b c d n m z).bind (advanceCheckpoint reg routes xs p a b c d m k) =
      advanceCheckpoint reg routes xs p a b c d n k z := by
  cases hc : checkpointCheck reg routes xs p a b c d n z with
  | false =>
    rw [advance_bad_reject reg routes xs p a b c d n m z hc,advance_bad_reject reg routes xs p a b c d n k z hc]
    rfl
  | true =>
    rw [advance_valid reg routes xs p a b c d n m z hnm hc,advance_valid reg routes xs p a b c d n k z (hnm.trans hmk) hc]
    exact advance_valid reg routes xs p a b c d m k (canonicalCheckpoint reg routes xs p a b c d m) hmk
      (canonical_checkpoint_accepts reg routes xs p a b c d m)

theorem resume_after_advance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (z out : PrefixCheckpoint ι κ α)
    (h : advanceCheckpoint reg routes xs p a b c d n m z = some out) :
    resumeCheckpoint reg routes xs p a b c d m out = resumeCheckpoint reg routes xs p a b c d n z := by
  have hn := ((advance_some_iff reg routes xs p a b c d n m z out).mp h).2.1
  have hm := advance_output_checked reg routes xs p a b c d n m z out h
  rw [resume_checkpoint_valid reg routes xs p a b c d m out hm,resume_checkpoint_valid reg routes xs p a b c d n z hn]

theorem actual_advance
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) (n m : Nat)
    (z : PrefixCheckpoint Nat (String × String) Nat) (ho : n ≤ m)
    (hc : checkpointCheck reg KuuOSR77.actualRoutes xs p a b c d n z = true) :
    advanceCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n m z =
      some (canonicalCheckpoint reg KuuOSR77.actualRoutes xs p a b c d m) :=
  advance_valid reg KuuOSR77.actualRoutes xs p a b c d n m z ho hc

end KuuOSR110
