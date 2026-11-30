import artifacts.«olean-r110».ContextAdvanceR110

/- R111 candidate: proof-bearing checkpoints in a fixed origin and context.
The executable advance uses the segment core, not the prior checkpoint checker.
No claim about external authenticity, action authority or asymptotic runtime. -/
namespace KuuOSR111
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110
universe u v w

abbrev CertifiedCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :=
  {z : PrefixCheckpoint ι κ α // z = canonicalCheckpoint reg routes xs p a b c d n}

def admitCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) : Option (CertifiedCheckpoint reg routes xs p a b c d n) :=
  if h : checkpointCheck reg routes xs p a b c d n z = true then
    some ⟨z,(checkpoint_check_iff_equal reg routes xs p a b c d n z).mp h⟩
  else none

def certifiedCanonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) : CertifiedCheckpoint reg routes xs p a b c d n :=
  ⟨canonicalCheckpoint reg routes xs p a b c d n,rfl⟩

def advanceCertified {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) : CertifiedCheckpoint reg routes xs p a b c d m :=
  ⟨advanceCore reg routes xs p a b c d n m z.val, by
    rw [z.property]
    exact advance_core_canonical reg routes xs p a b c d n m h⟩

def finishCertified {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) : PrefixSources ι κ α :=
  runSchedules (expectedPacket reg routes xs) z.val.1.2.2 z.val.1.1 z.val.1.2.1
    (suffixSchedule (contextFaults reg routes xs p a b c d) n)

theorem admit_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) (h : checkpointCheck reg routes xs p a b c d n z = true) :
    admitCheckpoint reg routes xs p a b c d n z = some ⟨z,(checkpoint_check_iff_equal reg routes xs p a b c d n z).mp h⟩ := by
  unfold admitCheckpoint
  rw [dif_pos h]

theorem admit_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) (h : checkpointCheck reg routes xs p a b c d n z = false) :
    admitCheckpoint reg routes xs p a b c d n z = none := by
  simp [admitCheckpoint,h]

theorem admit_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) :
    admitCheckpoint reg routes xs p a b c d n z = none ↔ checkpointCheck reg routes xs p a b c d n z = false := by
  constructor
  · intro h
    cases hc : checkpointCheck reg routes xs p a b c d n z with
    | false => rfl
    | true =>
      have he := admit_valid reg routes xs p a b c d n z hc
      rw [h] at he
      cases he
  · exact admit_reject reg routes xs p a b c d n z

theorem admit_some_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : PrefixCheckpoint ι κ α) (q : CertifiedCheckpoint reg routes xs p a b c d n)
    (h : admitCheckpoint reg routes xs p a b c d n z = some q) : q.val = z := by
  cases hc : checkpointCheck reg routes xs p a b c d n z with
  | false =>
    rw [admit_reject reg routes xs p a b c d n z hc] at h
    cases h
  | true =>
    have he := (admit_valid reg routes xs p a b c d n z hc).symm.trans h
    exact congrArg (fun x : CertifiedCheckpoint reg routes xs p a b c d n => x.val) (Option.some.inj he).symm

theorem certified_unique {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (x y : CertifiedCheckpoint reg routes xs p a b c d n) : x = y :=
  Subtype.ext (x.property.trans y.property.symm)

theorem certified_checked {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) : checkpointCheck reg routes xs p a b c d n z.val = true :=
  (checkpoint_check_iff_equal reg routes xs p a b c d n z.val).mpr z.property

theorem certified_advance_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    (advanceCertified reg routes xs p a b c d n m h z).val = advanceCore reg routes xs p a b c d n m z.val := rfl

theorem certified_advance_canonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    (advanceCertified reg routes xs p a b c d n m h z).val = canonicalCheckpoint reg routes xs p a b c d m :=
  (advanceCertified reg routes xs p a b c d n m h z).property

theorem certified_advance_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advanceCheckpoint reg routes xs p a b c d n m z.val = some (advanceCertified reg routes xs p a b c d n m h z).val :=
  (advance_valid reg routes xs p a b c d n m z.val h (certified_checked reg routes xs p a b c d n z)).trans
    (congrArg some (certified_advance_canonical reg routes xs p a b c d n m h z).symm)

theorem certified_advance_identity {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advanceCertified reg routes xs p a b c d n n (Nat.le_refl n) z = z :=
  certified_unique reg routes xs p a b c d n _ _

theorem certified_advance_compose {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m k : Nat) (hnm : n ≤ m) (hmk : m ≤ k) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advanceCertified reg routes xs p a b c d m k hmk (advanceCertified reg routes xs p a b c d n m hnm z) =
      advanceCertified reg routes xs p a b c d n k (hnm.trans hmk) z :=
  certified_unique reg routes xs p a b c d k _ _

theorem certified_count_delta {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    z.val.2.1 + scheduleLength (segmentSchedule (contextFaults reg routes xs p a b c d) n m) =
      (advanceCertified reg routes xs p a b c d n m h z).val.2.1 :=
  advance_count_delta reg routes xs p a b c d n m z.val _ (certified_advance_matches reg routes xs p a b c d n m h z)

theorem certified_residual_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    inventoryCount z.val.2.2 = inventoryCount (contextFaults reg routes xs p a b c d) - n :=
  checkpoint_residual_count reg routes xs p a b c d n z.val (certified_checked reg routes xs p a b c d n z)

theorem finish_certified_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    resumeCheckpoint reg routes xs p a b c d n z.val = some (finishCertified reg routes xs p a b c d n z) := by
  unfold resumeCheckpoint finishCertified
  rw [if_pos (certified_checked reg routes xs p a b c d n z)]

theorem finish_certified_canonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    finishCertified reg routes xs p a b c d n z =
      runSchedules (expectedPacket reg routes xs) p a b (leastSchedule (contextFaults reg routes xs p a b c d)) :=
  Option.some.inj ((finish_certified_matches reg routes xs p a b c d n z).symm.trans
    (resume_checkpoint_valid reg routes xs p a b c d n z.val (certified_checked reg routes xs p a b c d n z)))

theorem finish_after_certified_advance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    finishCertified reg routes xs p a b c d m (advanceCertified reg routes xs p a b c d n m h z) = finishCertified reg routes xs p a b c d n z :=
  (finish_certified_canonical reg routes xs p a b c d m _).trans
    (finish_certified_canonical reg routes xs p a b c d n z).symm

theorem certified_count_balance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    z.val.2.1 + inventoryCount z.val.2.2 = inventoryCount (contextFaults reg routes xs p a b c d) :=
  checkpoint_count_balance reg routes xs p a b c d n z.val (certified_checked reg routes xs p a b c d n z)

theorem actual_certified_advance
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (n m : Nat) (h : n ≤ m)
    (z : CertifiedCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    (advanceCertified reg KuuOSR77.actualRoutes xs p a b c d n m h z).val =
      canonicalCheckpoint reg KuuOSR77.actualRoutes xs p a b c d m :=
  certified_advance_canonical reg KuuOSR77.actualRoutes xs p a b c d n m h z

end KuuOSR111
