import artifacts.«olean-r111».CertifiedCheckpointR111

/- R112 candidate: retain the exact prepared target and initial fault inventory
in a proof-bearing value. Subsequent value-level transitions use the prepared
pair and certified checkpoint, not expectedPacket or contextFaults.
External identity, execution history and general runtime bounds are out of scope. -/
namespace KuuOSR112
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111
universe u v w

abbrev ContextCache (ι : Type w) (κ : Type v) (α : Type u) :=
  Packet ι κ α × ContextFaultInventory

abbrev PreparedContext {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :=
  {q : ContextCache ι κ α // q = (expectedPacket reg routes xs,contextFaults reg routes xs p a b c d)}

def prepareContext {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) : PreparedContext reg routes xs p a b c d :=
  ⟨(expectedPacket reg routes xs,contextFaults reg routes xs p a b c d),rfl⟩

def admitPrepared {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (q : ContextCache ι κ α) : Option (PreparedContext reg routes xs p a b c d) :=
  if h : q.1 = expectedPacket reg routes xs ∧ q.2 = contextFaults reg routes xs p a b c d then
    some ⟨q,Prod.ext h.1 h.2⟩
  else none

def cachedCore {ι : Type w} {κ : Type v} {α : Type u}
    (q : ContextCache ι κ α) (n m : Nat) (z : PrefixCheckpoint ι κ α) :
    PrefixCheckpoint ι κ α :=
  let s := segmentSchedule q.2 n m
  (runSchedules q.1 z.1.2.2 z.1.1 z.1.2.1 s,
    z.2.1 + scheduleLength s,scheduleCoverage (suffixSchedule q.2 m))

def cachedFinish {ι : Type w} {κ : Type v} {α : Type u}
    (q : ContextCache ι κ α) (n : Nat) (z : PrefixCheckpoint ι κ α) :
    PrefixSources ι κ α :=
  runSchedules q.1 z.1.2.2 z.1.1 z.1.2.1 (suffixSchedule q.2 n)

theorem prepared_checked {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) : ctx.val = (expectedPacket reg routes xs,contextFaults reg routes xs p a b c d) :=
  ctx.property

theorem prepared_target_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) : ctx.val.1 = expectedPacket reg routes xs :=
  congrArg (fun q : ContextCache ι κ α => q.1) ctx.property

theorem prepared_faults_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) : ctx.val.2 = contextFaults reg routes xs p a b c d :=
  congrArg (fun q : ContextCache ι κ α => q.2) ctx.property

theorem admit_prepared_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (q : ContextCache ι κ α) (h : q = (expectedPacket reg routes xs,contextFaults reg routes xs p a b c d)) :
    admitPrepared reg routes xs p a b c d q = some ⟨q,h⟩ := by
  have hc : q.1 = expectedPacket reg routes xs ∧ q.2 = contextFaults reg routes xs p a b c d :=
    ⟨congrArg (fun x : ContextCache ι κ α => x.1) h,
      congrArg (fun x : ContextCache ι κ α => x.2) h⟩
  unfold admitPrepared
  rw [dif_pos hc]

theorem admit_prepared_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (q : ContextCache ι κ α) (h : q ≠ (expectedPacket reg routes xs,contextFaults reg routes xs p a b c d)) :
    admitPrepared reg routes xs p a b c d q = none := by
  have hc : ¬ (q.1 = expectedPacket reg routes xs ∧ q.2 = contextFaults reg routes xs p a b c d) :=
    fun he => h (Prod.ext he.1 he.2)
  unfold admitPrepared
  rw [dif_neg hc]

theorem admit_prepared_some_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (q : ContextCache ι κ α) (ctx : PreparedContext reg routes xs p a b c d)
    (h : admitPrepared reg routes xs p a b c d q = some ctx) : ctx.val = q := by
  by_cases he : q = (expectedPacket reg routes xs,contextFaults reg routes xs p a b c d)
  · have hs := (admit_prepared_valid reg routes xs p a b c d q he).symm.trans h
    exact congrArg (fun x : PreparedContext reg routes xs p a b c d => x.val) (Option.some.inj hs).symm
  · rw [admit_prepared_reject reg routes xs p a b c d q he] at h
    cases h

theorem prepared_unique {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (x y : PreparedContext reg routes xs p a b c d) : x = y :=
  Subtype.ext (x.property.trans y.property.symm)

theorem cached_core_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (z : PrefixCheckpoint ι κ α) :
    cachedCore ctx.val n m z = advanceCore reg routes xs p a b c d n m z :=
  congrArg (fun q : ContextCache ι κ α => cachedCore q n m z) ctx.property

theorem cached_finish_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    cachedFinish ctx.val n z.val = finishCertified reg routes xs p a b c d n z :=
  congrArg (fun q : ContextCache ι κ α => cachedFinish q n z.val) ctx.property

def advancePrepared {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) : CertifiedCheckpoint reg routes xs p a b c d m :=
  ⟨cachedCore ctx.val n m z.val,
    (cached_core_exact reg routes xs p a b c d ctx n m z.val).trans
      (advanceCertified reg routes xs p a b c d n m h z).property⟩

def finishPrepared {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) : PrefixSources ι κ α :=
  cachedFinish ctx.val n z.val

theorem prepared_advance_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    (advancePrepared reg routes xs p a b c d ctx n m h z).val = cachedCore ctx.val n m z.val := rfl

theorem prepared_advance_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advancePrepared reg routes xs p a b c d ctx n m h z = advanceCertified reg routes xs p a b c d n m h z :=
  Subtype.ext (cached_core_exact reg routes xs p a b c d ctx n m z.val)

theorem prepared_advance_identity {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advancePrepared reg routes xs p a b c d ctx n n (Nat.le_refl n) z = z :=
  certified_unique reg routes xs p a b c d n _ _

theorem prepared_advance_compose {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m k : Nat) (hnm : n ≤ m) (hmk : m ≤ k) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    advancePrepared reg routes xs p a b c d ctx m k hmk (advancePrepared reg routes xs p a b c d ctx n m hnm z) =
      advancePrepared reg routes xs p a b c d ctx n k (hnm.trans hmk) z :=
  certified_unique reg routes xs p a b c d k _ _

theorem prepared_count_delta {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    z.val.2.1 + scheduleLength (segmentSchedule ctx.val.2 n m) =
      (advancePrepared reg routes xs p a b c d ctx n m h z).val.2.1 := by
  rw [prepared_faults_exact reg routes xs p a b c d ctx,prepared_advance_matches reg routes xs p a b c d ctx n m h z]
  exact certified_count_delta reg routes xs p a b c d n m h z

theorem prepared_residual_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    inventoryCount z.val.2.2 = inventoryCount ctx.val.2 - n := by
  rw [prepared_faults_exact reg routes xs p a b c d ctx]
  exact certified_residual_count reg routes xs p a b c d n z

theorem prepared_finish_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    finishPrepared reg routes xs p a b c d ctx n z = finishCertified reg routes xs p a b c d n z :=
  cached_finish_exact reg routes xs p a b c d ctx n z

theorem prepared_finish_after_advance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : CertifiedCheckpoint reg routes xs p a b c d n) :
    finishPrepared reg routes xs p a b c d ctx m (advancePrepared reg routes xs p a b c d ctx n m h z) = finishPrepared reg routes xs p a b c d ctx n z := by
  rw [prepared_finish_matches reg routes xs p a b c d ctx m _,prepared_finish_matches reg routes xs p a b c d ctx n z,
    prepared_advance_matches reg routes xs p a b c d ctx n m h z]
  exact finish_after_certified_advance reg routes xs p a b c d n m h z

theorem actual_prepared_advance
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (n m : Nat) (h : n ≤ m)
    (z : CertifiedCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    advancePrepared reg KuuOSR77.actualRoutes xs p a b c d ctx n m h z =
      advanceCertified reg KuuOSR77.actualRoutes xs p a b c d n m h z :=
  prepared_advance_matches reg KuuOSR77.actualRoutes xs p a b c d ctx n m h z

end KuuOSR112
