import artifacts.«olean-r93».TerminalObligationsR93

/- R94 R3 candidate, UNVERIFIED. R2 direct success and MCP warning evidence retained.
Fixed context: base registry, ordered batches, ordered routes, observed packet.
Preserve the first history fault (position and reason), otherwise the first
terminal fault. None means packetCheck succeeds, not external authorization.
A satisfied first obligation is necessary, not sufficient, for packet validity.
No automatic edits, global minimality, all-fault enumeration or authority. -/
namespace KuuOSR94
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93
universe u v w

inductive UnifiedNeed (ι : Type w) (κ : Type v) (α : Type u) where
  | history (fault : Fault) (need : RowNeed κ α)
  | terminal (need : TerminalNeed ι κ α)
  deriving DecidableEq

def unifiedNeedIssue {ι : Type w} {κ : Type v} {α : Type u} :
    UnifiedNeed ι κ α → PacketIssue
  | .history fault _ => .history fault
  | .terminal need => terminalNeedIssue need

def deriveUnifiedNeed {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) : Option (UnifiedNeed ι κ α) :=
  match diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | .error _ =>
    (deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1).map
      (fun x => .history x.1 x.2)
  | .ok endpoint =>
    (deriveTerminalNeed (batchKeys xs) routes endpoint packet).map UnifiedNeed.terminal

def UnifiedNeedSatisfied {ι : Type w} {κ : Type v} {α : Type u}
    (need : UnifiedNeed ι κ α) (packet : Packet ι κ α) : Prop :=
  match need with
  | .history _ n => NeedSatisfied n packet.2.1 packet.2.2.1
  | .terminal n => TerminalNeedSatisfied n packet.1 packet.2.2.2

def unifiedNeedCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (need : UnifiedNeed ι κ α) (packet : Packet ι κ α) : Bool :=
  match need with
  | .history _ n => needCheck n packet.2.1 packet.2.2.1
  | .terminal n => terminalNeedCheck n packet.1 packet.2.2.2

theorem unified_need_check_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (need : UnifiedNeed ι κ α) (packet : Packet ι κ α) :
    unifiedNeedCheck need packet = true ↔ UnifiedNeedSatisfied need packet := by
  cases need with
  | history fault n => exact need_check_iff n packet.2.1 packet.2.2.1
  | terminal n => exact terminal_need_check_iff n packet.1 packet.2.2.2

theorem unified_history_priority {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (fault : Fault) (need : RowNeed κ α)
    (h : deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some (fault,need)) :
    deriveUnifiedNeed reg routes xs packet = some (.history fault need) := by
  have hd := (derived_need_sound (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault need h).1
  unfold deriveUnifiedNeed
  rw [hd]
  change (deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1).map
    (fun x => (UnifiedNeed.history x.1 x.2 : UnifiedNeed ι κ α)) =
    some (.history fault need)
  exact congrArg (fun o : Option (Fault × RowNeed κ α) =>
    o.map (fun x => (UnifiedNeed.history x.1 x.2 : UnifiedNeed ι κ α))) h

theorem unified_terminal_after_history {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg endpoint : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (need : TerminalNeed ι κ α)
    (hd : diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = .ok endpoint)
    (h : deriveTerminalNeed (batchKeys xs) routes endpoint packet = some need) :
    deriveUnifiedNeed reg routes xs packet = some (.terminal need) := by
  unfold deriveUnifiedNeed
  rw [hd]
  change (deriveTerminalNeed (batchKeys xs) routes endpoint packet).map UnifiedNeed.terminal =
    some (.terminal need : UnifiedNeed ι κ α)
  exact congrArg (fun o : Option (TerminalNeed ι κ α) =>
    o.map UnifiedNeed.terminal) h

theorem unified_need_projection {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    (deriveUnifiedNeed reg routes xs packet).map unifiedNeedIssue = diagnosePacket reg routes xs packet := by
  unfold deriveUnifiedNeed diagnosePacket
  cases hd : diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | error fault =>
    obtain ⟨n,hn,_⟩ := derive_need_at_failure (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault hd
    change ((deriveNeed (batchKeys xs) reg xs packet.2.1 packet.2.2.1).map
      (fun x => (UnifiedNeed.history x.1 x.2 : UnifiedNeed ι κ α))).map
      unifiedNeedIssue = some (.history fault)
    exact congrArg (fun o : Option (Fault × RowNeed κ α) =>
      (o.map (fun x => (UnifiedNeed.history x.1 x.2 : UnifiedNeed ι κ α))).map
        unifiedNeedIssue) hn
  | ok endpoint =>
    change ((deriveTerminalNeed (batchKeys xs) routes endpoint packet).map UnifiedNeed.terminal).map
      unifiedNeedIssue = diagnoseTerminal (batchKeys xs) routes endpoint packet
    calc
      _ = (deriveTerminalNeed (batchKeys xs) routes endpoint packet).map terminalNeedIssue := by
        cases deriveTerminalNeed (batchKeys xs) routes endpoint packet <;> rfl
      _ = _ := terminal_need_projection (batchKeys xs) routes endpoint packet

theorem unified_need_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    deriveUnifiedNeed reg routes xs packet = none ↔ packetCheck reg routes xs packet = true := by
  have hp := unified_need_projection reg routes xs packet
  have hd := packet_diagnosis_none_iff reg routes xs packet
  have hc := packet_check_iff_expected reg routes xs packet
  constructor
  · intro h
    rw [h] at hp
    exact hc.mpr (hd.mp hp.symm)
  · intro h
    have hn := hd.mpr (hc.mp h)
    rw [hn] at hp
    cases hu : deriveUnifiedNeed reg routes xs packet with
    | none => rfl
    | some n =>
      rw [hu] at hp
      change some (unifiedNeedIssue n) = none at hp
      cases hp

theorem unified_need_some_iff_rejected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    (∃ n, deriveUnifiedNeed reg routes xs packet = some n) ↔ packetCheck reg routes xs packet = false := by
  have hn := unified_need_none_iff reg routes xs packet
  constructor
  · rintro ⟨n,h⟩
    cases hc : packetCheck reg routes xs packet with
    | false => rfl
    | true =>
      have hnone := hn.mpr hc
      rw [h] at hnone
      cases hnone
  · intro h
    cases hu : deriveUnifiedNeed reg routes xs packet with
    | none =>
      have hc := hn.mp hu
      rw [h] at hc
      cases hc
    | some n => exact ⟨n,rfl⟩

theorem unified_need_necessary {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need)
    (ok : packetCheck reg routes xs repaired = true) : UnifiedNeedSatisfied need repaired := by
  unfold deriveUnifiedNeed at h
  cases hd : diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | error fault =>
    obtain ⟨n,hn,_⟩ := derive_need_at_failure (batchKeys xs) reg xs packet.2.1 packet.2.2.1 fault hd
    rw [hd,hn] at h
    change some (.history fault n : UnifiedNeed ι κ α) = some need at h
    have he := Option.some.inj h
    subst need
    exact packet_repair_obligation_necessary reg routes xs packet repaired fault n hn ok
  | ok endpoint =>
    rw [hd] at h
    change (deriveTerminalNeed (batchKeys xs) routes endpoint packet).map UnifiedNeed.terminal =
      some need at h
    cases ht : deriveTerminalNeed (batchKeys xs) routes endpoint packet with
    | none =>
      rw [ht] at h
      change (none : Option (UnifiedNeed ι κ α)) = some need at h
      cases h
    | some n =>
      rw [ht] at h
      change some (.terminal n : UnifiedNeed ι κ α) = some need at h
      have he := Option.some.inj h
      subst need
      have hrow := diagnose_rows_projection (batchKeys xs) reg xs packet.2.1 packet.2.2.1
      rw [hd] at hrow
      change some endpoint = checkRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 at hrow
      exact packet_terminal_need_necessary reg endpoint routes xs packet repaired n hrow.symm ht ok

theorem unified_need_no_go {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need)
    (bad : ¬ UnifiedNeedSatisfied need repaired) : packetCheck reg routes xs repaired = false := by
  cases hc : packetCheck reg routes xs repaired with
  | false => rfl
  | true => exact False.elim (bad (unified_need_necessary reg routes xs packet repaired need h hc))

theorem unified_need_reference_satisfied {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need) :
    UnifiedNeedSatisfied need (expectedPacket reg routes xs) :=
  unified_need_necessary reg routes xs packet (expectedPacket reg routes xs) need h
    ((packet_check_iff_expected reg routes xs (expectedPacket reg routes xs)).mpr rfl)

theorem actual_unified_need_no_go
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet repaired : Packet Nat (String × String) Nat) (need : UnifiedNeed Nat (String × String) Nat)
    (h : deriveUnifiedNeed reg KuuOSR77.actualRoutes xs packet = some need)
    (bad : ¬ UnifiedNeedSatisfied need repaired) :
    packetCheck reg KuuOSR77.actualRoutes xs repaired = false :=
  unified_need_no_go reg KuuOSR77.actualRoutes xs packet repaired need h bad

end KuuOSR94
