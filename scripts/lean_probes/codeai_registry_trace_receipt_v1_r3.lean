import artifacts.«olean-r116».TracedUnitRunR116

/- R117 candidate: joint end index, checkpoint, ordered remainder and trace
validation relative to a fixed certified start and fuel. Restore typed state
from checked values. No claim of authentic external execution or authority. -/
namespace KuuOSR117
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114 KuuOSR115 KuuOSR116
universe u v w

abbrev TraceReceipt (ι : Type w) (κ : Type v) (α : Type u) :=
  Nat × PrefixCheckpoint ι κ α × ContextSchedule × RepairTrace

def packTraceResult {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (t : TracedRunResult reg routes xs p a b c d) : TraceReceipt ι κ α :=
  (t.1.1,t.1.2.1.val,t.1.2.2.val,t.2)

def expectedTraceReceipt {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : TraceReceipt ι κ α :=
  let m := (n + min fuel (scheduleLength z.2.val))
  (m,canonicalCheckpoint reg routes xs p a b c d m,suffixSchedule (contextFaults reg routes xs p a b c d) m,
    (linearSchedule z.2.val).take fuel)

def receiptCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) : Bool :=
  decide (q.1 = (n + min fuel (scheduleLength z.2.val))) &&
    (checkpointCheck reg routes xs p a b c d q.1 q.2.1 &&
      (decide (q.2.2.1 = suffixSchedule (contextFaults reg routes xs p a b c d) q.1) &&
        traceCheck z.2.val fuel q.2.2.2))

theorem receipt_components {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) :
    receiptCheck reg routes xs p a b c d fuel n z q = true ↔
      q.1 = (n + min fuel (scheduleLength z.2.val)) ∧
      q.2.1 = canonicalCheckpoint reg routes xs p a b c d q.1 ∧
      q.2.2.1 = suffixSchedule (contextFaults reg routes xs p a b c d) q.1 ∧
      q.2.2.2 = (linearSchedule z.2.val).take fuel := by
  simp only [receiptCheck,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · intro h
    exact ⟨h.1,
      (KuuOSR109.checkpoint_check_iff_equal reg routes xs p a b c d q.1 q.2.1).mp h.2.1,
      h.2.2.1,
      (KuuOSR116.trace_check_iff z.2.val fuel q.2.2.2).mp h.2.2.2⟩
  · intro h
    exact ⟨h.1,
      (KuuOSR109.checkpoint_check_iff_equal reg routes xs p a b c d q.1 q.2.1).mpr h.2.1,
      h.2.2.1,
      (KuuOSR116.trace_check_iff z.2.val fuel q.2.2.2).mpr h.2.2.2⟩

theorem receipt_check_iff_expected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) :
    receiptCheck reg routes xs p a b c d fuel n z q = true ↔ q = expectedTraceReceipt reg routes xs p a b c d fuel n z := by
  rw [receipt_components]
  constructor
  · intro h
    exact Prod.ext h.1
      (Prod.ext (h.2.1.trans (congrArg (canonicalCheckpoint reg routes xs p a b c d) h.1))
        (Prod.ext (h.2.2.1.trans (congrArg (suffixSchedule (contextFaults reg routes xs p a b c d)) h.1)) h.2.2.2))
  · intro h
    subst q
    exact ⟨rfl,rfl,rfl,rfl⟩

theorem pack_traced_expected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    packTraceResult reg routes xs p a b c d (runTraced reg routes xs p a b c d ctx fuel n z) = expectedTraceReceipt reg routes xs p a b c d fuel n z := by
  let t := (runTraced reg routes xs p a b c d ctx fuel n z)
  have hi : t.1.1 = (n + min fuel (scheduleLength z.2.val)) :=
    (traced_index reg routes xs p a b c d ctx fuel n z).trans
      (congrArg (fun k : Nat => n+k) (traced_count reg routes xs p a b c d ctx fuel n z))
  exact Prod.ext hi
    (Prod.ext (t.1.2.1.property.trans (congrArg (canonicalCheckpoint reg routes xs p a b c d) hi))
      (Prod.ext (t.1.2.2.property.trans (congrArg (suffixSchedule (contextFaults reg routes xs p a b c d)) hi))
        (traced_prefix reg routes xs p a b c d ctx fuel n z)))

theorem receipt_check_generated {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    receiptCheck reg routes xs p a b c d fuel n z (packTraceResult reg routes xs p a b c d (runTraced reg routes xs p a b c d ctx fuel n z)) = true :=
  (receipt_check_iff_expected reg routes xs p a b c d fuel n z _).mpr
    (pack_traced_expected reg routes xs p a b c d ctx fuel n z)

theorem receipt_check_iff_run {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) :
    receiptCheck reg routes xs p a b c d fuel n z q = true ↔ q = packTraceResult reg routes xs p a b c d (runTraced reg routes xs p a b c d ctx fuel n z) := by
  rw [pack_traced_expected reg routes xs p a b c d ctx fuel n z]
  exact receipt_check_iff_expected reg routes xs p a b c d fuel n z q

theorem receipt_bad_index {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q.1 ≠ (n + min fuel (scheduleLength z.2.val))) :
    receiptCheck reg routes xs p a b c d fuel n z q = false := by
  cases he : receiptCheck reg routes xs p a b c d fuel n z q with
  | false => rfl
  | true => exact False.elim (h ((receipt_components reg routes xs p a b c d fuel n z q).mp he).1)

theorem receipt_bad_checkpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q.2.1 ≠ canonicalCheckpoint reg routes xs p a b c d q.1) :
    receiptCheck reg routes xs p a b c d fuel n z q = false := by
  cases he : receiptCheck reg routes xs p a b c d fuel n z q with
  | false => rfl
  | true => exact False.elim (h ((receipt_components reg routes xs p a b c d fuel n z q).mp he).2.1)

theorem receipt_bad_remaining {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q.2.2.1 ≠ suffixSchedule (contextFaults reg routes xs p a b c d) q.1) :
    receiptCheck reg routes xs p a b c d fuel n z q = false := by
  cases he : receiptCheck reg routes xs p a b c d fuel n z q with
  | false => rfl
  | true => exact False.elim (h ((receipt_components reg routes xs p a b c d fuel n z q).mp he).2.2.1)

theorem receipt_bad_trace {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q.2.2.2 ≠ (linearSchedule z.2.val).take fuel) :
    receiptCheck reg routes xs p a b c d fuel n z q = false := by
  cases he : receiptCheck reg routes xs p a b c d fuel n z q with
  | false => rfl
  | true => exact False.elim (h ((receipt_components reg routes xs p a b c d fuel n z q).mp he).2.2.2)

abbrev CertifiedTraceReceipt {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :=
  {q : TraceReceipt ι κ α // q = expectedTraceReceipt reg routes xs p a b c d fuel n z}

def admitTraceReceipt {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) : Option (CertifiedTraceReceipt reg routes xs p a b c d fuel n z) :=
  if h : receiptCheck reg routes xs p a b c d fuel n z q = true then
    some ⟨q,(receipt_check_iff_expected reg routes xs p a b c d fuel n z q).mp h⟩
  else none

theorem admit_receipt_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q = expectedTraceReceipt reg routes xs p a b c d fuel n z) :
    admitTraceReceipt reg routes xs p a b c d fuel n z q = some ⟨q,h⟩ := by
  unfold admitTraceReceipt
  rw [dif_pos ((receipt_check_iff_expected reg routes xs p a b c d fuel n z q).mpr h)]

theorem admit_receipt_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : TraceReceipt ι κ α) (h : q ≠ expectedTraceReceipt reg routes xs p a b c d fuel n z) :
    admitTraceReceipt reg routes xs p a b c d fuel n z q = none := by
  unfold admitTraceReceipt
  rw [dif_neg (fun he => h ((receipt_check_iff_expected reg routes xs p a b c d fuel n z q).mp he))]

theorem admitted_receipt_checked {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : CertifiedTraceReceipt reg routes xs p a b c d fuel n z) :
    receiptCheck reg routes xs p a b c d fuel n z q.val = true :=
  (receipt_check_iff_expected reg routes xs p a b c d fuel n z q.val).mpr q.property

theorem certified_receipt_unique {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q t : CertifiedTraceReceipt reg routes xs p a b c d fuel n z) : q = t :=
  Subtype.ext (q.property.trans t.property.symm)

def restoreTraceReceipt {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : CertifiedTraceReceipt reg routes xs p a b c d fuel n z) : TracedRunResult reg routes xs p a b c d :=
  let h := (receipt_components reg routes xs p a b c d fuel n z q.val).mp
    (admitted_receipt_checked reg routes xs p a b c d fuel n z q)
  (⟨q.val.1,(⟨q.val.2.1,h.2.1⟩,⟨q.val.2.2.1,h.2.2.1⟩)⟩,q.val.2.2.2)

theorem restored_receipt_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : CertifiedTraceReceipt reg routes xs p a b c d fuel n z) :
    packTraceResult reg routes xs p a b c d (restoreTraceReceipt reg routes xs p a b c d fuel n z q) = q.val := by
  rcases q with ⟨⟨m,k,s,t⟩,_⟩
  rfl

theorem pack_trace_injective {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (x y : TracedRunResult reg routes xs p a b c d) (h : packTraceResult reg routes xs p a b c d x = packTraceResult reg routes xs p a b c d y) : x = y := by
  rcases x with ⟨⟨i,u⟩,tx⟩
  rcases y with ⟨⟨j,v⟩,ty⟩
  have hi : i = j := congrArg Prod.fst h
  subst j
  have ht : tx = ty := congrArg (fun q : TraceReceipt ι κ α => q.2.2.2) h
  exact Prod.ext
    (congrArg (fun w : RemainingCheckpoint reg routes xs p a b c d i => (⟨i,w⟩ : UnitRunResult reg routes xs p a b c d))
      (remaining_unique reg routes xs p a b c d i u v)) ht

theorem restored_matches_run {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (fuel : Nat) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) (q : CertifiedTraceReceipt reg routes xs p a b c d fuel n z) :
    restoreTraceReceipt reg routes xs p a b c d fuel n z q = (runTraced reg routes xs p a b c d ctx fuel n z) :=
  pack_trace_injective reg routes xs p a b c d _ _
    ((restored_receipt_exact reg routes xs p a b c d fuel n z q).trans
      (q.property.trans (pack_traced_expected reg routes xs p a b c d ctx fuel n z).symm))

theorem actual_receipt_valid
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (fuel n : Nat) (z : RemainingCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    receiptCheck reg KuuOSR77.actualRoutes xs p a b c d fuel n z
      (packTraceResult reg KuuOSR77.actualRoutes xs p a b c d
        (runTraced reg KuuOSR77.actualRoutes xs p a b c d ctx fuel n z)) = true :=
  receipt_check_generated reg KuuOSR77.actualRoutes xs p a b c d ctx fuel n z

end KuuOSR117
