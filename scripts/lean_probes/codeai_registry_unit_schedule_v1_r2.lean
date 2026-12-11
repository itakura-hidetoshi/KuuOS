import artifacts.«olean-r113».RemainingScheduleR113

/- R114 candidate. Select one repair by inspecting list heads only.
The tail coverage is still computed. Completion is scoped to the fixed
certified schedule; no general runtime or external authority claim. -/
namespace KuuOSR114
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113
universe u v w

def unitReady (s : ContextSchedule) : Bool :=
  match s with
  | ([],[],[]) => false
  | _ => true

def unitSplit (s : ContextSchedule) : ContextSchedule × ContextSchedule :=
  match s with
  | (x::xs,r,o) => (([x],[],[]),(xs,r,o))
  | ([],y::ys,o) => (([],[y],[]),([],ys,o))
  | ([],[],z::zs) => (([],[],[z]),([],[],zs))
  | ([],[],[]) => (([],[],[]),([],[],[]))

theorem unit_split_head (s : ContextSchedule) :
    (unitSplit s).1 = takeRemaining s 1 := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> simp [unitSplit,takeRemaining]

theorem unit_split_tail (s : ContextSchedule) :
    (unitSplit s).2 = dropRemaining s 1 := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> simp [unitSplit,dropRemaining]

theorem unit_ready_iff_length (s : ContextSchedule) :
    unitReady s = true ↔ 0 < scheduleLength s := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> simp [unitReady,scheduleLength] <;> omega

theorem unit_not_ready_empty (s : ContextSchedule) :
    unitReady s = false ↔ s = ([],[],[]) := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> simp [unitReady]

theorem unit_head_count (s : ContextSchedule) :
    scheduleLength (unitSplit s).1 = if unitReady s then 1 else 0 := by
  rcases s with ⟨l,r,o⟩
  cases l <;> cases r <;> cases o <;> rfl

theorem unit_partition (s : ContextSchedule) :
    concatSchedules (unitSplit s).1 (unitSplit s).2 = s := by
  rw [unit_split_head,unit_split_tail]
  exact remaining_partition s 1

theorem unit_tail_count (s : ContextSchedule) (h : unitReady s = true) :
    1 + scheduleLength (unitSplit s).2 = scheduleLength s := by
  have he := congrArg scheduleLength (unit_partition s)
  rw [concat_schedule_length,unit_head_count,h] at he
  exact he

theorem unit_tail_decreases (s : ContextSchedule) (h : unitReady s = true) :
    scheduleLength (unitSplit s).2 < scheduleLength s := by
  have he := unit_tail_count s h
  omega

def unitCore {ι : Type w} {κ : Type v} {α : Type u}
    (target : Packet ι κ α) (q : ContextSchedule × ContextSchedule)
    (z : PrefixCheckpoint ι κ α) : PrefixCheckpoint ι κ α :=
  (runSchedules target z.1.2.2 z.1.1 z.1.2.1 q.1,
    z.2.1 + scheduleLength q.1,scheduleCoverage q.2)

theorem unit_core_exact {ι : Type w} {κ : Type v} {α : Type u}
    (target : Packet ι κ α) (s : ContextSchedule) (z : PrefixCheckpoint ι κ α) :
    unitCore target (unitSplit s) z = remainingCore target s 1 z := by
  unfold unitCore remainingCore
  rw [unit_split_head,unit_split_tail]

def advanceUnit {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : RemainingCheckpoint reg routes xs p a b c d (n+1) :=
  let q := unitSplit z.2.val
  (⟨unitCore ctx.val.1 q z.1.val, by
      have he : unitCore ctx.val.1 q z.1.val = (advanceRemaining reg routes xs p a b c d ctx n (n+1) (Nat.le_succ n) z).1.val := by
        change unitCore ctx.val.1 q z.1.val = remainingCore ctx.val.1 z.2.val (n+1-n) z.1.val
        rw [show n+1-n=1 by omega]
        exact unit_core_exact ctx.val.1 z.2.val z.1.val
      exact he.trans (advanceRemaining reg routes xs p a b c d ctx n (n+1) (Nat.le_succ n) z).1.property⟩,
    ⟨q.2, by
      change (unitSplit z.2.val).2 = suffixSchedule (contextFaults reg routes xs p a b c d) (n+1)
      rw [unit_split_tail,z.2.property]
      have he := drop_remaining_suffix (contextFaults reg routes xs p a b c d) n (n+1) (Nat.le_succ n)
      rw [show n+1-n=1 by omega] at he
      exact he⟩)

theorem advance_unit_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    advanceUnit reg routes xs p a b c d ctx n z = advanceRemaining reg routes xs p a b c d ctx n (n+1) (Nat.le_succ n) z :=
  remaining_unique reg routes xs p a b c d (n+1) _ _

theorem advance_unit_tail {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (advanceUnit reg routes xs p a b c d ctx n z).2.val = (unitSplit z.2.val).2 := rfl

theorem advance_unit_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n)
    (h : unitReady z.2.val = true) :
    (advanceUnit reg routes xs p a b c d ctx n z).1.val.2.1 = z.1.val.2.1 + 1 := by
  change z.1.val.2.1 + scheduleLength (unitSplit z.2.val).1 = z.1.val.2.1 + 1
  rw [unit_head_count,h]
  rfl

theorem advance_unit_progress {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n)
    (h : unitReady z.2.val = true) :
    1 + scheduleLength (advanceUnit reg routes xs p a b c d ctx n z).2.val = scheduleLength z.2.val :=
  unit_tail_count z.2.val h

theorem certified_unit_ready_iff_budget {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    unitReady z.2.val = true ↔ n < inventoryCount (contextFaults reg routes xs p a b c d) := by
  rw [unit_ready_iff_length,z.2.property,remaining_length]
  omega

def nextUnit {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : Option (RemainingCheckpoint reg routes xs p a b c d (n+1)) :=
  if unitReady z.2.val then some (advanceUnit reg routes xs p a b c d ctx n z) else none

theorem next_unit_accept {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (h : unitReady z.2.val = true) :
    nextUnit reg routes xs p a b c d ctx n z = some (advanceUnit reg routes xs p a b c d ctx n z) := by
  unfold nextUnit
  rw [if_pos h]

theorem next_unit_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (h : unitReady z.2.val = false) :
    nextUnit reg routes xs p a b c d ctx n z = none := by
  simp [nextUnit,h]

theorem next_unit_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    nextUnit reg routes xs p a b c d ctx n z = none ↔ inventoryCount (contextFaults reg routes xs p a b c d) ≤ n := by
  cases hr : unitReady z.2.val with
  | false =>
    have hn : ¬ n < inventoryCount (contextFaults reg routes xs p a b c d) := by
      intro hl
      have ht := (certified_unit_ready_iff_budget reg routes xs p a b c d n z).mpr hl
      rw [hr] at ht
      cases ht
    exact ⟨fun _ => Nat.le_of_not_gt hn,fun _ => next_unit_reject reg routes xs p a b c d ctx n z hr⟩
  | true =>
    have ht := (certified_unit_ready_iff_budget reg routes xs p a b c d n z).mp hr
    rw [next_unit_accept reg routes xs p a b c d ctx n z hr]
    constructor
    · intro he
      cases he
    · intro hl
      omega

theorem next_unit_progress {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (out : RemainingCheckpoint reg routes xs p a b c d (n+1))
    (h : nextUnit reg routes xs p a b c d ctx n z = some out) :
    1 + scheduleLength out.2.val = scheduleLength z.2.val := by
  cases hr : unitReady z.2.val with
  | false =>
    rw [next_unit_reject reg routes xs p a b c d ctx n z hr] at h
    cases h
  | true =>
    have he := Option.some.inj ((next_unit_accept reg routes xs p a b c d ctx n z hr).symm.trans h)
    rw [← he]
    exact advance_unit_progress reg routes xs p a b c d ctx n z hr

theorem unit_finish_invariant {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    finishRemaining reg routes xs p a b c d ctx (n+1) (advanceUnit reg routes xs p a b c d ctx n z) = finishRemaining reg routes xs p a b c d ctx n z := by
  rw [advance_unit_matches reg routes xs p a b c d ctx n z]
  exact remaining_finish_after_advance reg routes xs p a b c d ctx n (n+1) (Nat.le_succ n) z

theorem stopped_finish_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (h : unitReady z.2.val = false) :
    finishRemaining reg routes xs p a b c d ctx n z = z.1.val.1 := by
  unfold finishRemaining
  rw [(unit_not_ready_empty z.2.val).mp h] <;> rfl

theorem actual_next_unit
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (n : Nat) (z : RemainingCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n)
    (h : unitReady z.2.val = true) :
    nextUnit reg KuuOSR77.actualRoutes xs p a b c d ctx n z =
      some (advanceRemaining reg KuuOSR77.actualRoutes xs p a b c d ctx n (n+1) (Nat.le_succ n) z) := by
  rw [next_unit_accept reg KuuOSR77.actualRoutes xs p a b c d ctx n z h,
    advance_unit_matches reg KuuOSR77.actualRoutes xs p a b c d ctx n z]

end KuuOSR114
