import artifacts.«olean-r94».UnifiedObligationsR94

/- R95 R2 candidate, UNVERIFIED. R1 projection equality failure retained. At fixed context an extracted first obligation is
violated by the input. Satisfying it excludes exactly that obligation on recheck;
another or earlier fault may remain. No termination, automatic edit or authority. -/
namespace KuuOSR95
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94
universe u v w

def HistoryViolation {κ : Type v} {α : Type u}
    (reference observed : List (Row α)) (expected pending : List (Batch κ α))
    (fault : Fault) : Prop :=
  match fault.2 with
  | .extraRows => observed.length ≠ fault.1
  | .pendingMismatch => pending ≠ expected
  | .missingRow => rowAt observed fault.1 ≠ rowAt reference fault.1
  | .rowMismatch => rowAt observed fault.1 ≠ rowAt reference fault.1

theorem history_violation_cons {κ : Type v} {α : Type u}
    (a b : Row α) (reference observed : List (Row α))
    (expected pending : List (Batch κ α)) (fault : Fault)
    (h : HistoryViolation reference observed expected pending fault) :
    HistoryViolation (a :: reference) (b :: observed) expected pending
      (fault.1 + 1,fault.2) := by
  rcases fault with ⟨n,issue⟩
  cases issue with
  | extraRows =>
    intro he
    exact h (Nat.succ.inj he)
  | pendingMismatch => exact h
  | missingRow => exact h
  | rowMismatch => exact h

theorem row_failure_violation {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (keys : List κ) {reg : Registry κ α} {xs pending : List (Batch κ α)}
    {rows : List (Row α)} {fault : Fault} (h : RowFailure keys reg xs rows pending fault) :
    HistoryViolation (traceView keys (checkBatches reg xs).1) rows (checkBatches reg xs).2 pending fault := by
  induction h with
  | extra reg xs rows pending stop bad =>
    change rows.length ≠ 0
    intro he
    cases rows with
    | nil => exact bad rfl
    | cons row rs =>
      change Nat.succ rs.length = 0 at he
      cases he
  | wrongPending reg xs pending stop bad =>
    change pending ≠ (checkBatches reg xs).2
    rw [stopped_trace_eq reg xs stop]
    exact bad
  | missing reg next b bs pending ok =>
    change rowAt ([] : List (Row α)) 0 ≠ rowAt (traceView keys (checkBatches reg (b :: bs)).1) 0
    rw [successful_trace_step reg next b bs ok]
    change (none : Option (Row α)) ≠ some (registryView keys next)
    intro he
    cases he
  | mismatch reg next b bs row rs pending ok bad =>
    change rowAt (row :: rs) 0 ≠ rowAt (traceView keys (checkBatches reg (b :: bs)).1) 0
    rw [successful_trace_step reg next b bs ok]
    change some row ≠ some (registryView keys next)
    intro he
    exact bad (Option.some.inj he)
  | advance reg next b bs row rs pending cause ok same tail ih =>
    rw [successful_trace_step reg next b bs ok]
    exact history_violation_cons (registryView keys next) row
      (traceView keys (checkBatches next bs).1) rs (checkBatches next bs).2 pending cause ih

theorem row_need_for_violated {κ : Type v} {α : Type u}
    (reference observed : List (Row α)) (expected pending : List (Batch κ α))
    (fault : Fault) (need : RowNeed κ α)
    (h : needFor reference expected fault = some need)
    (bad : HistoryViolation reference observed expected pending fault) :
    ¬ NeedSatisfied need observed pending := by
  have hv (n : Nat) (hm : (rowAt reference n).map (RowNeed.rowValue n) = some need)
      (hb : rowAt observed n ≠ rowAt reference n) : ¬ NeedSatisfied need observed pending := by
    cases he : rowAt reference n with
    | none =>
      rw [he] at hm
      cases hm
    | some row =>
      rw [he] at hm
      change some (.rowValue n row : RowNeed κ α) = some need at hm
      have eq := Option.some.inj hm
      subst need
      intro hs
      change rowAt observed n = some row at hs
      exact hb (hs.trans he.symm)
  rcases fault with ⟨n,issue⟩
  cases issue with
  | extraRows =>
    change some (.rowCount n : RowNeed κ α) = some need at h
    have eq := Option.some.inj h
    subst need
    exact bad
  | pendingMismatch =>
    change some (.pending expected : RowNeed κ α) = some need at h
    have eq := Option.some.inj h
    subst need
    exact bad
  | missingRow => exact hv n h bad
  | rowMismatch => exact hv n h bad

theorem derived_row_need_violated {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed keys reg xs rows pending = some (fault,need)) :
    ¬ NeedSatisfied need rows pending := by
  have hd := (derived_need_sound keys reg xs rows pending fault need h).1
  have bad := row_failure_violation keys (diagnose_rows_failure_sound keys reg xs rows pending fault hd)
  unfold deriveNeed at h
  rw [hd] at h
  change (needFor (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 fault).map
    (fun n => (fault,n)) = some (fault,need) at h
  cases hn : needFor (traceView keys (checkBatches reg xs).1) (checkBatches reg xs).2 fault with
  | none =>
    rw [hn] at h
    cases h
  | some n =>
    rw [hn] at h
    change some (fault,n) = some (fault,need) at h
    have eq : n = need := congrArg Prod.snd (Option.some.inj h)
    rw [← eq]
    exact row_need_for_violated _ _ _ _ fault n hn bad

theorem derived_terminal_need_violated {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) (need : TerminalNeed ι κ α)
    (h : deriveTerminalNeed keys routes endpoint packet = some need) :
    ¬ TerminalNeedSatisfied need packet.1 packet.2.2.2 := by
  have hp := terminal_need_projection keys routes endpoint packet
  rw [h] at hp
  have hr := derived_terminal_need_sound keys routes endpoint packet need h
  cases need with
  | endpoint expected =>
    change some PacketIssue.endpointMismatch = diagnoseTerminal keys routes endpoint packet at hp
    change registryView keys endpoint = expected at hr
    intro hs
    change packet.1 = expected at hs
    exact ((terminal_endpoint_iff keys routes endpoint packet).mp hp.symm) (hs.trans hr.symm)
  | cacheIds expected =>
    change some PacketIssue.cacheIdsMismatch = diagnoseTerminal keys routes endpoint packet at hp
    change (setRoutePlans endpoint routes).map Prod.fst = expected at hr
    intro hs
    change packet.2.2.2.map Prod.fst = expected at hs
    exact ((terminal_ids_iff keys routes endpoint packet).mp hp.symm).2 (hs.trans hr.symm)
  | cacheValues expected =>
    change some PacketIssue.cacheValuesMismatch = diagnoseTerminal keys routes endpoint packet at hp
    change (setRoutePlans endpoint routes).map Prod.snd = expected at hr
    intro hs
    change packet.2.2.2.map Prod.snd = expected at hs
    exact ((terminal_values_iff keys routes endpoint packet).mp hp.symm).2.2 (hs.trans hr.symm)

theorem derived_unified_need_violated {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need) :
    ¬ UnifiedNeedSatisfied need packet := by
  cases hd : diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | error fault =>
    obtain ⟨n,hn,_⟩ := derive_need_at_failure (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault hd
    have he := Option.some.inj ((unified_history_priority reg routes xs packet fault n hn).symm.trans h)
    subst need
    exact derived_row_need_violated (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault n hn
  | ok endpoint =>
    unfold deriveUnifiedNeed at h
    rw [hd] at h
    change (deriveTerminalNeed (batchKeys xs) routes endpoint packet).map UnifiedNeed.terminal = some need at h
    cases ht : deriveTerminalNeed (batchKeys xs) routes endpoint packet with
    | none =>
      rw [ht] at h
      cases h
    | some n =>
      rw [ht] at h
      change some (.terminal n : UnifiedNeed ι κ α) = some need at h
      have he := Option.some.inj h
      subst need
      exact derived_terminal_need_violated (batchKeys xs) routes endpoint packet n ht

theorem derived_unified_check_false {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need) :
    unifiedNeedCheck need packet = false := by
  cases hc : unifiedNeedCheck need packet with
  | false => rfl
  | true =>
    exact False.elim (derived_unified_need_violated reg routes xs packet need h
      ((unified_need_check_iff need packet).mp hc))

theorem satisfied_need_not_repeated {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (repaired : Packet ι κ α) (old : UnifiedNeed ι κ α)
    (sat : UnifiedNeedSatisfied old repaired) :
    deriveUnifiedNeed reg routes xs repaired ≠ some old := by
  intro h
  exact derived_unified_need_violated reg routes xs repaired old h sat

theorem satisfied_recheck_residual_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (repaired : Packet ι κ α) (old : UnifiedNeed ι κ α)
    (sat : UnifiedNeedSatisfied old repaired) :
    packetCheck reg routes xs repaired = false ↔
      ∃ next, deriveUnifiedNeed reg routes xs repaired = some next ∧ next ≠ old := by
  have hx := unified_need_some_iff_rejected reg routes xs repaired
  constructor
  · intro h
    obtain ⟨next,hn⟩ := hx.mpr h
    refine ⟨next,hn,?_⟩
    intro he
    exact satisfied_need_not_repeated reg routes xs repaired old sat (he ▸ hn)
  · rintro ⟨next,hn,_⟩
    exact hx.mp ⟨next,hn⟩

theorem actual_recheck_residual_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (repaired : Packet Nat (String × String) Nat) (old : UnifiedNeed Nat (String × String) Nat)
    (sat : UnifiedNeedSatisfied old repaired) :
    packetCheck reg KuuOSR77.actualRoutes xs repaired = false ↔
      ∃ next, deriveUnifiedNeed reg KuuOSR77.actualRoutes xs repaired = some next ∧ next ≠ old :=
  satisfied_recheck_residual_iff reg KuuOSR77.actualRoutes xs repaired old sat

end KuuOSR95
