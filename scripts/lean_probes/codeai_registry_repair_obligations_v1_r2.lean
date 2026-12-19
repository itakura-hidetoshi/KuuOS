import artifacts.«olean-r91».PacketDiagnosticsR91

/- R92 candidate, UNVERIFIED.
Extract necessary local obligations from the first observed history fault.
The reference trace is recomputed from the fixed base and input; no speed,
external authenticity, globally minimal edit set or action authority claim.
A necessary obligation is not a certificate of a repaired packet. -/
namespace KuuOSR92
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91
universe u v w

def rowAt {α : Type u} : List (Row α) → Nat → Option (Row α)
  | [], _ => none
  | row :: _, 0 => some row
  | _ :: rest, n + 1 => rowAt rest n

def AtBoundary {α : Type u} (rows : List (Row α)) (fault : Fault) : Prop :=
  match fault.2 with
  | .extraRows => rows.length = fault.1
  | .pendingMismatch => rows.length = fault.1
  | .missingRow => ∃ row, rowAt rows fault.1 = some row
  | .rowMismatch => ∃ row, rowAt rows fault.1 = some row

theorem boundary_cons {α : Type u} (row : Row α) (rows : List (Row α))
    (fault : Fault) (h : AtBoundary rows fault) :
    AtBoundary (row :: rows) (fault.1 + 1, fault.2) := by
  rcases fault with ⟨n,issue⟩
  cases issue with
  | extraRows => exact congrArg Nat.succ h
  | pendingMismatch => exact congrArg Nat.succ h
  | missingRow => exact h
  | rowMismatch => exact h

theorem stopped_trace_eq {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (xs : List (Batch κ α)) (h : Stopped reg xs) :
    checkBatches reg xs = ([],xs) := by
  cases xs with
  | nil => rfl
  | cons b bs =>
    change checkedBatch reg b = none at h
    rw [checkBatches,h]

theorem successful_trace_step {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (reg next : Registry κ α) (b : Batch κ α) (bs : List (Batch κ α))
    (h : checkedBatch reg b = some next) :
    checkBatches reg (b :: bs) = (next :: (checkBatches next bs).1,(checkBatches next bs).2) := by
  rw [checkBatches,h]

theorem row_failure_boundary {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) {reg : Registry κ α} {xs pending : List (Batch κ α)}
    {rows : List (Row α)} {fault : Fault} (h : RowFailure keys reg xs rows pending fault) :
    AtBoundary (traceView keys (checkBatches reg xs).1) fault := by
  induction h with
  | extra reg xs rows pending stop bad =>
    change (traceView keys (checkBatches reg xs).1).length = 0
    exact congrArg (fun t : List (Registry κ α) × List (Batch κ α) =>
      (traceView keys t.1).length) (stopped_trace_eq reg xs stop)
  | wrongPending reg xs pending stop bad =>
    change (traceView keys (checkBatches reg xs).1).length = 0
    exact congrArg (fun t : List (Registry κ α) × List (Batch κ α) =>
      (traceView keys t.1).length) (stopped_trace_eq reg xs stop)
  | missing reg next b bs pending ok =>
    change ∃ row, rowAt (traceView keys (checkBatches reg (b :: bs)).1) 0 = some row
    exact ⟨registryView keys next,congrArg (fun t : List (Registry κ α) × List (Batch κ α) =>
      rowAt (traceView keys t.1) 0) (successful_trace_step reg next b bs ok)⟩
  | mismatch reg next b bs row rs pending ok bad =>
    change ∃ target, rowAt (traceView keys (checkBatches reg (b :: bs)).1) 0 = some target
    exact ⟨registryView keys next,congrArg (fun t : List (Registry κ α) × List (Batch κ α) =>
      rowAt (traceView keys t.1) 0) (successful_trace_step reg next b bs ok)⟩
  | advance reg next b bs row rs pending cause ok same tail ih =>
    rw [successful_trace_step reg next b bs ok]
    exact boundary_cons (registryView keys next) (traceView keys (checkBatches next bs).1) cause ih

inductive RowNeed (κ : Type v) (α : Type u) where
  | rowCount (count : Nat)
  | pending (expected : List (Batch κ α))
  | rowValue (index : Nat) (expected : Row α)
  deriving DecidableEq

def NeedSatisfied {κ : Type v} {α : Type u}
    (need : RowNeed κ α) (rows : List (Row α)) (pending : List (Batch κ α)) : Prop :=
  match need with
  | .rowCount n => rows.length = n
  | .pending expected => pending = expected
  | .rowValue n expected => rowAt rows n = some expected

def needCheck {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (need : RowNeed κ α) (rows : List (Row α)) (pending : List (Batch κ α)) : Bool :=
  match need with
  | .rowCount n => decide (rows.length = n)
  | .pending expected => decide (pending = expected)
  | .rowValue n expected => decide (rowAt rows n = some expected)

theorem need_check_iff {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (need : RowNeed κ α) (rows : List (Row α)) (pending : List (Batch κ α)) :
    needCheck need rows pending = true ↔ NeedSatisfied need rows pending := by
  cases need with
  | rowCount n => simp [needCheck,NeedSatisfied]
  | pending expected => simp [needCheck,NeedSatisfied]
  | rowValue n expected => simp [needCheck,NeedSatisfied]

def needFor {κ : Type v} {α : Type u}
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault) :
    Option (RowNeed κ α) :=
  match fault.2 with
  | .extraRows => some (.rowCount fault.1)
  | .pendingMismatch => some (.pending pending)
  | .missingRow => (rowAt rows fault.1).map (RowNeed.rowValue fault.1)
  | .rowMismatch => (rowAt rows fault.1).map (RowNeed.rowValue fault.1)

theorem need_for_boundary {κ : Type v} {α : Type u}
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault)
    (h : AtBoundary rows fault) :
    ∃ need, needFor rows pending fault = some need ∧ NeedSatisfied need rows pending := by
  rcases fault with ⟨n,issue⟩
  cases issue with
  | extraRows => exact ⟨.rowCount n,rfl,h⟩
  | pendingMismatch => exact ⟨.pending pending,rfl,rfl⟩
  | missingRow =>
    obtain ⟨row,hr⟩ := h
    exact ⟨.rowValue n row,congrArg (Option.map (RowNeed.rowValue n)) hr,hr⟩
  | rowMismatch =>
    obtain ⟨row,hr⟩ := h
    exact ⟨.rowValue n row,congrArg (Option.map (RowNeed.rowValue n)) hr,hr⟩

def deriveNeed {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) : Option (Fault × RowNeed κ α) :=
  match diagnoseRows keys reg xs rows pending with
  | .ok _ => none
  | .error fault =>
    (needFor (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 fault).map
      (fun need => (fault,need))

theorem derive_need_at_failure {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault)
    (h : diagnoseRows keys reg xs rows pending = .error fault) :
    ∃ need, deriveNeed keys reg xs rows pending = some (fault,need) ∧
      NeedSatisfied need (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 := by
  have hb := row_failure_boundary keys (diagnose_rows_failure_sound keys reg xs rows pending fault h)
  obtain ⟨need,hn,hs⟩ := need_for_boundary (traceView keys (checkBatches reg xs).1)
    (checkBatches reg xs).2 fault hb
  refine ⟨need,?_,hs⟩
  unfold deriveNeed
  rw [h]
  exact congrArg (Option.map (fun n : RowNeed κ α => (fault,n))) hn

theorem derived_need_sound {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed keys reg xs rows pending = some (fault,need)) :
    diagnoseRows keys reg xs rows pending = .error fault ∧
      NeedSatisfied need (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 := by
  cases hd : diagnoseRows keys reg xs rows pending with
  | ok endpoint =>
    have hn : deriveNeed keys reg xs rows pending = none := by
      unfold deriveNeed
      rw [hd]
    rw [hn] at h
    cases h
  | error found =>
    obtain ⟨target,ht,hs⟩ := derive_need_at_failure keys reg xs rows pending found hd
    have he : (found,target) = (fault,need) := Option.some.inj (ht.symm.trans h)
    have hf : found = fault := congrArg Prod.fst he
    have hv : target = need := congrArg Prod.snd he
    exact ⟨congrArg (fun f : Fault => (Except.error f : RowResult κ α)) hf,hv ▸ hs⟩

theorem derive_need_none_iff {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    deriveNeed keys reg xs rows pending = none ↔
      ∃ endpoint, checkRows keys reg xs rows pending = some endpoint := by
  cases hd : diagnoseRows keys reg xs rows pending with
  | ok endpoint =>
    have hn : deriveNeed keys reg xs rows pending = none := by
      unfold deriveNeed
      rw [hd]
    have hp := diagnose_rows_projection keys reg xs rows pending
    rw [hd] at hp
    change some endpoint = checkRows keys reg xs rows pending at hp
    exact ⟨fun _ => ⟨endpoint,hp.symm⟩,fun _ => hn⟩
  | error fault =>
    obtain ⟨need,hn,_⟩ := derive_need_at_failure keys reg xs rows pending fault hd
    have hp := diagnose_rows_projection keys reg xs rows pending
    rw [hd] at hp
    change none = checkRows keys reg xs rows pending at hp
    constructor
    · intro h
      rw [hn] at h
      cases h
    · rintro ⟨endpoint,h⟩
      rw [← hp] at h
      cases h

theorem row_repair_obligation_necessary {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows fixedRows : List (Row α)) (pending fixedPending : List (Batch κ α))
    (fault : Fault) (need : RowNeed κ α) (endpoint : Registry κ α)
    (h : deriveNeed keys reg xs rows pending = some (fault,need))
    (ok : checkRows keys reg xs fixedRows fixedPending = some endpoint) :
    NeedSatisfied need fixedRows fixedPending := by
  have hc := (check_rows_some_iff keys reg xs fixedRows fixedPending endpoint).mp ok
  rw [hc.1,hc.2.1]
  exact (derived_need_sound keys reg xs rows pending fault need h).2

theorem row_repair_obligation_no_go {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows fixedRows : List (Row α)) (pending fixedPending : List (Batch κ α))
    (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed keys reg xs rows pending = some (fault,need))
    (bad : ¬ NeedSatisfied need fixedRows fixedPending) :
    checkRows keys reg xs fixedRows fixedPending = none := by
  cases hc : checkRows keys reg xs fixedRows fixedPending with
  | none => rfl
  | some endpoint => exact False.elim (bad
      (row_repair_obligation_necessary keys reg xs rows fixedRows pending fixedPending fault need endpoint h hc))

theorem packet_repair_obligation_necessary {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some (fault,need))
    (ok : packetCheck reg routes xs repaired = true) :
    NeedSatisfied need repaired.2.1 repaired.2.2.1 := by
  have he := (packet_check_iff_expected reg routes xs repaired).mp ok
  rw [he]
  exact (derived_need_sound (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault need h).2

theorem packet_repair_obligation_no_go {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some (fault,need))
    (bad : ¬ NeedSatisfied need repaired.2.1 repaired.2.2.1) :
    packetCheck reg routes xs repaired = false := by
  cases hc : packetCheck reg routes xs repaired with
  | false => rfl
  | true => exact False.elim (bad
      (packet_repair_obligation_necessary reg routes xs packet repaired fault need h hc))

theorem actual_packet_obligation_no_go
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet repaired : Packet Nat (String × String) Nat) (fault : Fault)
    (need : RowNeed (String × String) Nat)
    (h : deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some (fault,need))
    (bad : ¬ NeedSatisfied need repaired.2.1 repaired.2.2.1) :
    packetCheck reg KuuOSR77.actualRoutes xs repaired = false :=
  packet_repair_obligation_no_go reg KuuOSR77.actualRoutes xs packet repaired fault need h bad

end KuuOSR92
