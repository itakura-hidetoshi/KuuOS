import artifacts.«olean-r92».RepairObligationsR92

/- R93 candidate, UNVERIFIED.
Terminal obligations complement R92 history obligations. Keep the R91 priority:
endpoint, then route IDs, then cache values. The fixed endpoint is justified by
successful row replay when reasoning about a whole repaired packet.
No automatic repair, globally minimal edit set, or action authority. -/
namespace KuuOSR93
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92
universe u v w

theorem terminal_no_history {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) (fault : Fault) :
    diagnoseTerminal keys routes endpoint packet ≠ some (.history fault) := by
  unfold diagnoseTerminal
  dsimp only
  by_cases he : packet.1 = registryView keys endpoint
  · by_cases hi : packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst
    · by_cases hv : packet.2.2.2.map Prod.snd = (setRoutePlans endpoint routes).map Prod.snd
      · simp [he,hi,hv]
      · simp [he,hi,hv]
    · simp [he,hi]
  · simp [he]

theorem terminal_endpoint_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    diagnoseTerminal keys routes endpoint packet = some .endpointMismatch ↔
      packet.1 ≠ registryView keys endpoint := by
  unfold diagnoseTerminal
  dsimp only
  by_cases he : packet.1 = registryView keys endpoint
  · by_cases hi : packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst
    · by_cases hv : packet.2.2.2.map Prod.snd = (setRoutePlans endpoint routes).map Prod.snd
      · simp [he,hi,hv]
      · simp [he,hi,hv]
    · simp [he,hi]
  · simp [he]

theorem terminal_ids_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    diagnoseTerminal keys routes endpoint packet = some .cacheIdsMismatch ↔
      packet.1 = registryView keys endpoint ∧
      packet.2.2.2.map Prod.fst ≠ (setRoutePlans endpoint routes).map Prod.fst := by
  unfold diagnoseTerminal
  dsimp only
  by_cases he : packet.1 = registryView keys endpoint
  · by_cases hi : packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst
    · by_cases hv : packet.2.2.2.map Prod.snd = (setRoutePlans endpoint routes).map Prod.snd
      · simp [he,hi,hv]
      · simp [he,hi,hv]
    · simp [he,hi]
  · simp [he]

theorem terminal_values_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    diagnoseTerminal keys routes endpoint packet = some .cacheValuesMismatch ↔
      packet.1 = registryView keys endpoint ∧
      packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst ∧
      packet.2.2.2.map Prod.snd ≠ (setRoutePlans endpoint routes).map Prod.snd := by
  unfold diagnoseTerminal
  dsimp only
  by_cases he : packet.1 = registryView keys endpoint
  · by_cases hi : packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst
    · by_cases hv : packet.2.2.2.map Prod.snd = (setRoutePlans endpoint routes).map Prod.snd
      · simp [he,hi,hv]
      · simp [he,hi,hv]
    · simp [he,hi]
  · simp [he]

inductive TerminalNeed (ι : Type w) (κ : Type v) (α : Type u) where
  | endpoint (expected : Row α)
  | cacheIds (expected : List ι)
  | cacheValues (expected : List (Option (Finset (κ × Basis α))))
  deriving DecidableEq

def terminalNeedIssue {ι : Type w} {κ : Type v} {α : Type u} :
    TerminalNeed ι κ α → PacketIssue
  | .endpoint _ => .endpointMismatch
  | .cacheIds _ => .cacheIdsMismatch
  | .cacheValues _ => .cacheValuesMismatch

def TerminalNeedSatisfied {ι : Type w} {κ : Type v} {α : Type u}
    (need : TerminalNeed ι κ α) (row : Row α) (cache : RouteCache ι κ α) : Prop :=
  match need with
  | .endpoint expected => row = expected
  | .cacheIds expected => cache.map Prod.fst = expected
  | .cacheValues expected => cache.map Prod.snd = expected

def terminalNeedCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (need : TerminalNeed ι κ α) (row : Row α) (cache : RouteCache ι κ α) : Bool :=
  match need with
  | .endpoint expected => decide (row = expected)
  | .cacheIds expected => decide (cache.map Prod.fst = expected)
  | .cacheValues expected => decide (cache.map Prod.snd = expected)

theorem terminal_need_check_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (need : TerminalNeed ι κ α) (row : Row α) (cache : RouteCache ι κ α) :
    terminalNeedCheck need row cache = true ↔ TerminalNeedSatisfied need row cache := by
  cases need with
  | endpoint expected => simp [terminalNeedCheck,TerminalNeedSatisfied]
  | cacheIds expected => simp [terminalNeedCheck,TerminalNeedSatisfied]
  | cacheValues expected => simp [terminalNeedCheck,TerminalNeedSatisfied]

def terminalNeedOf {ι : Type w} {κ : Type v} {α : Type u}
    (row : Row α) (cache : RouteCache ι κ α) : PacketIssue → Option (TerminalNeed ι κ α)
  | .history _ => none
  | .endpointMismatch => some (.endpoint row)
  | .cacheIdsMismatch => some (.cacheIds (cache.map Prod.fst))
  | .cacheValuesMismatch => some (.cacheValues (cache.map Prod.snd))

theorem terminal_need_of_sound {ι : Type w} {κ : Type v} {α : Type u}
    (row : Row α) (cache : RouteCache ι κ α) (issue : PacketIssue)
    (need : TerminalNeed ι κ α) (h : terminalNeedOf row cache issue = some need) :
    TerminalNeedSatisfied need row cache := by
  cases issue with
  | history fault =>
    change (none : Option (TerminalNeed ι κ α)) = some need at h
    cases h
  | endpointMismatch =>
    change some (.endpoint row : TerminalNeed ι κ α) = some need at h
    have he := Option.some.inj h
    subst need
    rfl
  | cacheIdsMismatch =>
    change some (.cacheIds (cache.map Prod.fst) : TerminalNeed ι κ α) = some need at h
    have he := Option.some.inj h
    subst need
    rfl
  | cacheValuesMismatch =>
    change some (.cacheValues (cache.map Prod.snd) : TerminalNeed ι κ α) = some need at h
    have he := Option.some.inj h
    subst need
    rfl

def deriveTerminalNeed {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) : Option (TerminalNeed ι κ α) :=
  (diagnoseTerminal keys routes endpoint packet).bind
    (terminalNeedOf (registryView keys endpoint) (setRoutePlans endpoint routes))

theorem terminal_need_projection {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    (deriveTerminalNeed keys routes endpoint packet).map terminalNeedIssue =
      diagnoseTerminal keys routes endpoint packet := by
  unfold deriveTerminalNeed
  cases hd : diagnoseTerminal keys routes endpoint packet with
  | none => rfl
  | some issue =>
    cases issue with
    | history fault => exact False.elim (terminal_no_history keys routes endpoint packet fault hd)
    | endpointMismatch => rfl
    | cacheIdsMismatch => rfl
    | cacheValuesMismatch => rfl

theorem derived_terminal_need_sound {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) (need : TerminalNeed ι κ α)
    (h : deriveTerminalNeed keys routes endpoint packet = some need) :
    TerminalNeedSatisfied need (registryView keys endpoint) (setRoutePlans endpoint routes) := by
  cases hd : diagnoseTerminal keys routes endpoint packet with
  | none =>
    unfold deriveTerminalNeed at h
    rw [hd] at h
    change (none : Option (TerminalNeed ι κ α)) = some need at h
    cases h
  | some issue =>
    unfold deriveTerminalNeed at h
    rw [hd] at h
    exact terminal_need_of_sound (registryView keys endpoint) (setRoutePlans endpoint routes) issue need h

theorem terminal_need_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    deriveTerminalNeed keys routes endpoint packet = none ↔
      terminalCheck keys routes endpoint packet = true := by
  have ht := terminal_diagnosis_exact keys routes endpoint packet
  cases hd : deriveTerminalNeed keys routes endpoint packet with
  | none =>
    have hp := terminal_need_projection keys routes endpoint packet
    rw [hd] at hp
    change none = diagnoseTerminal keys routes endpoint packet at hp
    rw [← hp] at ht
    exact ⟨fun _ => ht.symm,fun _ => rfl⟩
  | some need =>
    have hp := terminal_need_projection keys routes endpoint packet
    rw [hd] at hp
    change some (terminalNeedIssue need) = diagnoseTerminal keys routes endpoint packet at hp
    rw [← hp] at ht
    constructor
    · intro h
      cases h
    · intro h
      rw [h] at ht
      change false = true at ht
      cases ht

theorem terminal_need_necessary {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet repaired : Packet ι κ α) (need : TerminalNeed ι κ α)
    (h : deriveTerminalNeed keys routes endpoint packet = some need)
    (ok : terminalCheck keys routes endpoint repaired = true) :
    TerminalNeedSatisfied need repaired.1 repaired.2.2.2 := by
  have hc := (terminal_check_iff keys routes endpoint repaired).mp ok
  rw [hc.1,hc.2]
  exact derived_terminal_need_sound keys routes endpoint packet need h

theorem terminal_need_no_go {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet repaired : Packet ι κ α) (need : TerminalNeed ι κ α)
    (h : deriveTerminalNeed keys routes endpoint packet = some need)
    (bad : ¬ TerminalNeedSatisfied need repaired.1 repaired.2.2.2) :
    terminalCheck keys routes endpoint repaired = false := by
  cases hc : terminalCheck keys routes endpoint repaired with
  | false => rfl
  | true => exact False.elim (bad (terminal_need_necessary keys routes endpoint packet repaired need h hc))

theorem packet_terminal_need_necessary {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg endpoint : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (need : TerminalNeed ι κ α)
    (historyOk : checkRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some endpoint)
    (h : deriveTerminalNeed (batchKeys xs) routes endpoint packet = some need)
    (ok : packetCheck reg routes xs repaired = true) :
    TerminalNeedSatisfied need repaired.1 repaired.2.2.2 := by
  have hc := (check_rows_some_iff (batchKeys xs) reg xs packet.2.1 packet.2.2.1 endpoint).mp historyOk
  have hp := (packet_check_iff_expected reg routes xs repaired).mp ok
  have hs := derived_terminal_need_sound (batchKeys xs) routes endpoint packet need h
  rw [hc.2.2] at hs
  rw [hp]
  exact hs

theorem packet_terminal_need_no_go {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg endpoint : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (need : TerminalNeed ι κ α)
    (historyOk : checkRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some endpoint)
    (h : deriveTerminalNeed (batchKeys xs) routes endpoint packet = some need)
    (bad : ¬ TerminalNeedSatisfied need repaired.1 repaired.2.2.2) :
    packetCheck reg routes xs repaired = false := by
  cases hc : packetCheck reg routes xs repaired with
  | false => rfl
  | true => exact False.elim (bad
      (packet_terminal_need_necessary reg endpoint routes xs packet repaired need historyOk h hc))

theorem actual_packet_terminal_need_no_go
    (reg endpoint : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet repaired : Packet Nat (String × String) Nat) (need : TerminalNeed Nat (String × String) Nat)
    (historyOk : checkRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 = some endpoint)
    (h : deriveTerminalNeed (batchKeys xs) KuuOSR77.actualRoutes endpoint packet = some need)
    (bad : ¬ TerminalNeedSatisfied need repaired.1 repaired.2.2.2) :
    packetCheck reg KuuOSR77.actualRoutes xs repaired = false :=
  packet_terminal_need_no_go reg endpoint KuuOSR77.actualRoutes xs packet repaired need historyOk h bad

end KuuOSR93
