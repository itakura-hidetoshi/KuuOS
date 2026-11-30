import artifacts.«olean-r108».ContextPrefixR108

/- R109 candidate. Pure checkpoint equality and checked resume against a
fixed origin, target context, scopes and canonical prefix budget.
A matching checkpoint is not an authenticated execution history.
No live mutation, external authenticity, or action authority. -/
namespace KuuOSR109
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108
universe u v w

abbrev PrefixSources (ι : Type w) (κ : Type v) (α : Type u) :=
  Packet ι κ α × Packet ι κ α × Packet ι κ α

abbrev PrefixCheckpoint (ι : Type w) (κ : Type v) (α : Type u) :=
  PrefixSources ι κ α × Nat × ContextFaultInventory

def canonicalCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) : PrefixCheckpoint ι κ α :=
  let f := contextFaults reg routes xs p a b c d
  (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule f n),
    scheduleLength (prefixSchedule f n),scheduleCoverage (suffixSchedule f n))

def checkpointCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) : Bool :=
  let e := canonicalCheckpoint reg routes xs p a b c d n
  decide (z.1 = e.1) && (decide (z.2.1 = e.2.1) && decide (z.2.2 = e.2.2))

def CheckpointSpec {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) : Prop :=
  z.1 = runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n) ∧
    z.2.1 = min n (inventoryCount (contextFaults reg routes xs p a b c d)) ∧
    z.2.2 = contextFaults reg routes xs z.1.2.2 z.1.1 z.1.2.1 c d

def resumeCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) : Option (PrefixSources ι κ α) :=
  if checkpointCheck reg routes xs p a b c d n z then
    some (runSchedules (expectedPacket reg routes xs) z.1.2.2 z.1.1 z.1.2.1
      (suffixSchedule (contextFaults reg routes xs p a b c d) n))
  else none

theorem checkpoint_check_iff_equal {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    checkpointCheck reg routes xs p a b c d n z = true ↔ z = canonicalCheckpoint reg routes xs p a b c d n := by
  simp only [checkpointCheck,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · intro h
    exact Prod.ext h.1 (Prod.ext h.2.1 h.2.2)
  · intro h
    exact ⟨congrArg (fun x : PrefixCheckpoint ι κ α => x.1) h,
      congrArg (fun x : PrefixCheckpoint ι κ α => x.2.1) h,
      congrArg (fun x : PrefixCheckpoint ι κ α => x.2.2) h⟩

theorem canonical_checkpoint_spec {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :
    CheckpointSpec reg routes xs p a b c d n (canonicalCheckpoint reg routes xs p a b c d n) :=
  ⟨rfl,prefix_schedule_length (contextFaults reg routes xs p a b c d) n,
    (observed_prefix_faults reg routes xs p a b c d n).symm⟩

theorem checkpoint_spec_iff_equal {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    CheckpointSpec reg routes xs p a b c d n z ↔ z = canonicalCheckpoint reg routes xs p a b c d n := by
  constructor
  · intro h
    have hc := canonical_checkpoint_spec reg routes xs p a b c d n
    have he : z.1 = (canonicalCheckpoint reg routes xs p a b c d n).1 := h.1
    have hn : z.2.1 = (canonicalCheckpoint reg routes xs p a b c d n).2.1 := h.2.1.trans hc.2.1.symm
    have hf := congrArg (fun q : PrefixSources ι κ α => contextFaults reg routes xs q.2.2 q.1 q.2.1 c d) he
    exact Prod.ext he (Prod.ext hn (h.2.2.trans (hf.trans hc.2.2.symm)))
  · intro h
    rw [h]
    exact canonical_checkpoint_spec reg routes xs p a b c d n

theorem checkpoint_check_iff_spec {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    checkpointCheck reg routes xs p a b c d n z = true ↔ CheckpointSpec reg routes xs p a b c d n z :=
  (checkpoint_check_iff_equal reg routes xs p a b c d n z).trans
    (checkpoint_spec_iff_equal reg routes xs p a b c d n z).symm

theorem canonical_checkpoint_accepts {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :
    checkpointCheck reg routes xs p a b c d n (canonicalCheckpoint reg routes xs p a b c d n) = true :=
  (checkpoint_check_iff_equal reg routes xs p a b c d n _).mpr rfl

theorem checkpoint_reject_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    checkpointCheck reg routes xs p a b c d n z = false ↔ z ≠ canonicalCheckpoint reg routes xs p a b c d n := by
  constructor
  · intro h he
    have ht := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mpr he
    rw [h] at ht
    cases ht
  · intro h
    cases hb : checkpointCheck reg routes xs p a b c d n z with
    | false => rfl
    | true => exact False.elim (h ((checkpoint_check_iff_equal reg routes xs p a b c d n z).mp hb))

theorem checkpoint_state_mismatch {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : z.1 ≠ (canonicalCheckpoint reg routes xs p a b c d n).1) :
    checkpointCheck reg routes xs p a b c d n z = false :=
  (checkpoint_reject_iff reg routes xs p a b c d n z).mpr
    (fun he => h (congrArg (fun x : PrefixCheckpoint ι κ α => x.1) he))

theorem checkpoint_count_mismatch {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : z.2.1 ≠ (canonicalCheckpoint reg routes xs p a b c d n).2.1) :
    checkpointCheck reg routes xs p a b c d n z = false :=
  (checkpoint_reject_iff reg routes xs p a b c d n z).mpr
    (fun he => h (congrArg (fun x : PrefixCheckpoint ι κ α => x.2.1) he))

theorem checkpoint_fault_mismatch {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : z.2.2 ≠ (canonicalCheckpoint reg routes xs p a b c d n).2.2) :
    checkpointCheck reg routes xs p a b c d n z = false :=
  (checkpoint_reject_iff reg routes xs p a b c d n z).mpr
    (fun he => h (congrArg (fun x : PrefixCheckpoint ι κ α => x.2.2) he))

theorem checkpoint_count_balance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : checkpointCheck reg routes xs p a b c d n z = true) :
    z.2.1 + inventoryCount z.2.2 = inventoryCount (contextFaults reg routes xs p a b c d) := by
  have he := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mp h
  subst z
  change scheduleLength (prefixSchedule (contextFaults reg routes xs p a b c d) n) +
    inventoryCount (scheduleCoverage (suffixSchedule (contextFaults reg routes xs p a b c d) n)) = inventoryCount (contextFaults reg routes xs p a b c d)
  rw [← prefix_residual_exact]
  exact prefix_count_balance (contextFaults reg routes xs p a b c d) n

theorem checkpoint_residual_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : checkpointCheck reg routes xs p a b c d n z = true) :
    inventoryCount z.2.2 = inventoryCount (contextFaults reg routes xs p a b c d) - n := by
  have he := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mp h
  subst z
  change inventoryCount (scheduleCoverage (suffixSchedule (contextFaults reg routes xs p a b c d) n)) =
    inventoryCount (contextFaults reg routes xs p a b c d) - n
  rw [← prefix_residual_exact]
  exact prefix_residual_count (contextFaults reg routes xs p a b c d) n

theorem resume_checkpoint_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : checkpointCheck reg routes xs p a b c d n z = true) :
    resumeCheckpoint reg routes xs p a b c d n z = some (runSchedules (expectedPacket reg routes xs) p a b (leastSchedule (contextFaults reg routes xs p a b c d))) := by
  have he := (checkpoint_check_iff_equal reg routes xs p a b c d n z).mp h
  have hs := congrArg (fun x : PrefixCheckpoint ι κ α => x.1) he
  unfold resumeCheckpoint
  rw [if_pos h,hs]
  exact congrArg some (run_prefix_then_suffix (expectedPacket reg routes xs) p a b (contextFaults reg routes xs p a b c d) n)

theorem resume_checkpoint_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α)
    (h : checkpointCheck reg routes xs p a b c d n z = false) :
    resumeCheckpoint reg routes xs p a b c d n z = none := by
  simp [resumeCheckpoint,h]

theorem resume_some_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) (out : PrefixSources ι κ α) :
    resumeCheckpoint reg routes xs p a b c d n z = some out ↔
      checkpointCheck reg routes xs p a b c d n z = true ∧ (runSchedules (expectedPacket reg routes xs) p a b (leastSchedule (contextFaults reg routes xs p a b c d))) = out := by
  constructor
  · intro h
    cases hc : checkpointCheck reg routes xs p a b c d n z with
    | false =>
      have hn := resume_checkpoint_reject reg routes xs p a b c d n z hc
      rw [hn] at h
      cases h
    | true =>
      exact ⟨rfl,Option.some.inj ((resume_checkpoint_valid reg routes xs p a b c d n z hc).symm.trans h)⟩
  · intro h
    exact (resume_checkpoint_valid reg routes xs p a b c d n z h.1).trans (congrArg some h.2)

theorem resume_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    resumeCheckpoint reg routes xs p a b c d n z = none ↔ checkpointCheck reg routes xs p a b c d n z = false := by
  constructor
  · intro h
    cases hc : checkpointCheck reg routes xs p a b c d n z with
    | false => rfl
    | true =>
      have hs := resume_checkpoint_valid reg routes xs p a b c d n z hc
      rw [h] at hs
      cases hs
  · exact resume_checkpoint_reject reg routes xs p a b c d n z

theorem resume_output_clear {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) (out : PrefixSources ι κ α)
    (h : resumeCheckpoint reg routes xs p a b c d n z = some out) :
    contextFaults reg routes xs out.2.2 out.1 out.2.1 c d = emptyContextFaults := by
  have he := ((resume_some_iff reg routes xs p a b c d n z out).mp h).2
  rw [← he]
  exact (accepted_glue_iff_no_faults reg routes xs _ _ _ c d).mp
    (least_schedule_accepted reg routes xs p a b c d)

theorem resume_output_accepts {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) (out : PrefixSources ι κ α)
    (h : resumeCheckpoint reg routes xs p a b c d n z = some out) :
    packetCheck reg routes xs (gluePacket out.2.2 out.1 out.2.1 c d) = true :=
  coherence_implies_acceptance reg routes xs out.2.2 out.1 out.2.1 c d
    ((context_faults_empty_iff reg routes xs out.2.2 out.1 out.2.1 c d).mp
      (resume_output_clear reg routes xs p a b c d n z out h))

theorem resume_output_gluing {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) (z : PrefixCheckpoint ι κ α) (out : PrefixSources ι κ α)
    (h : resumeCheckpoint reg routes xs p a b c d n z = some out) :
    GluingSpec out.2.2 out.1 out.2.1 c d (gluePacket out.2.2 out.1 out.2.1 c d) :=
  glue_construct out.2.2 out.1 out.2.1 c d
    (coherence_implies_overlap reg routes xs out.2.2 out.1 out.2.1 c d
      ((context_faults_empty_iff reg routes xs out.2.2 out.1 out.2.1 c d).mp
        (resume_output_clear reg routes xs p a b c d n z out h)))

theorem actual_checkpoint_resume
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) (n : Nat)
    (z : PrefixCheckpoint Nat (String × String) Nat)
    (h : checkpointCheck reg KuuOSR77.actualRoutes xs p a b c d n z = true) :
    resumeCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n z =
      some (runSchedules (expectedPacket reg KuuOSR77.actualRoutes xs) p a b
        (leastSchedule (contextFaults reg KuuOSR77.actualRoutes xs p a b c d))) :=
  resume_checkpoint_valid reg KuuOSR77.actualRoutes xs p a b c d n z h

end KuuOSR109
