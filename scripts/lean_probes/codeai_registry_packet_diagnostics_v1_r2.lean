import artifacts.«olean-r90».PacketReplayR90

/- R91 candidate, UNVERIFIED. Parent R90 R2 must receive independent
certification before this module is submitted to the pinned runner.
Distinguish a correctly represented blocked batch from corrupt replay data.
Indices count the number of locally accepted history rows, starting at zero.
No external authentication, action authority or runtime complexity claim. -/
namespace KuuOSR91
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90
universe u v w

inductive RowIssue where
  | extraRows
  | pendingMismatch
  | missingRow
  | rowMismatch
  deriving DecidableEq, Repr

abbrev Fault := Nat × RowIssue
abbrev RowResult (κ : Type v) (α : Type u) := Except Fault (Registry κ α)

def forgetRows {κ : Type v} {α : Type u} : RowResult κ α → Option (Registry κ α)
  | .ok reg => some reg
  | .error _ => none

def bumpFault {κ : Type v} {α : Type u} : RowResult κ α → RowResult κ α
  | .ok reg => .ok reg
  | .error fault => .error (fault.1 + 1, fault.2)

def finishRows {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (expected : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) : RowResult κ α :=
  if rows = [] then
    if pending = expected then .ok reg else .error (0, .pendingMismatch)
  else .error (0, .extraRows)

def diagnoseRows {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) : RowResult κ α :=
  match xs with
  | [] => finishRows reg [] rows pending
  | b :: bs =>
    match checkedBatch reg b with
    | none => finishRows reg (b :: bs) rows pending
    | some next =>
      match rows with
      | [] => .error (0, .missingRow)
      | row :: rs =>
        if row = registryView keys next then bumpFault (diagnoseRows keys next bs rs pending)
        else .error (0, .rowMismatch)

theorem forget_bump {κ : Type v} {α : Type u} (r : RowResult κ α) :
    forgetRows (bumpFault r) = forgetRows r := by
  cases r <;> rfl

theorem finish_rows_projection {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (expected : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    forgetRows (finishRows reg expected rows pending) =
      if rows = [] ∧ pending = expected then some reg else none := by
  unfold finishRows
  by_cases hr : rows = []
  · by_cases hp : pending = expected
    · have hc : rows = [] ∧ pending = expected := ⟨hr,hp⟩
      simp only [if_pos hr, if_pos hp, if_pos hc, forgetRows]
    · have hc : ¬ (rows = [] ∧ pending = expected) := fun h => hp h.2
      simp only [if_pos hr, if_neg hp, if_neg hc, forgetRows]
  · have hc : ¬ (rows = [] ∧ pending = expected) := fun h => hr h.1
    simp only [if_neg hr, if_neg hc, forgetRows]

theorem diagnose_rows_projection {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    forgetRows (diagnoseRows keys reg xs rows pending) = checkRows keys reg xs rows pending := by
  induction xs generalizing reg rows with
  | nil => exact finish_rows_projection reg [] rows pending
  | cons b bs ih =>
    cases hb : checkedBatch reg b with
    | none =>
      rw [diagnoseRows, checkRows, hb]
      exact finish_rows_projection reg (b :: bs) rows pending
    | some next =>
      rw [diagnoseRows, checkRows, hb]
      cases rows with
      | nil => rfl
      | cons row rs =>
        by_cases hr : row = registryView keys next
        · simpa only [if_pos hr, forget_bump] using ih next rs
        · simp only [if_neg hr, forgetRows]

def Stopped {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) : List (Batch κ α) → Prop
  | [] => True
  | b :: _ => checkedBatch reg b = none

-- The constructors record the local reason and the exact successful prefix.
-- A correctly recorded failure of checkedBatch is not itself a RowFailure.
inductive RowFailure {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) : Registry κ α → List (Batch κ α) →
      List (Row α) → List (Batch κ α) → Fault → Prop
  | extra (reg : Registry κ α) (xs : List (Batch κ α))
      (rows : List (Row α)) (pending : List (Batch κ α))
      (stop : Stopped reg xs) (bad : rows ≠ []) :
      RowFailure keys reg xs rows pending (0, .extraRows)
  | wrongPending (reg : Registry κ α) (xs pending : List (Batch κ α))
      (stop : Stopped reg xs) (bad : pending ≠ xs) :
      RowFailure keys reg xs [] pending (0, .pendingMismatch)
  | missing (reg next : Registry κ α) (b : Batch κ α) (bs pending : List (Batch κ α))
      (ok : checkedBatch reg b = some next) :
      RowFailure keys reg (b :: bs) [] pending (0, .missingRow)
  | mismatch (reg next : Registry κ α) (b : Batch κ α) (bs : List (Batch κ α))
      (row : Row α) (rs : List (Row α)) (pending : List (Batch κ α))
      (ok : checkedBatch reg b = some next) (bad : row ≠ registryView keys next) :
      RowFailure keys reg (b :: bs) (row :: rs) pending (0, .rowMismatch)
  | advance (reg next : Registry κ α) (b : Batch κ α) (bs : List (Batch κ α))
      (row : Row α) (rs : List (Row α)) (pending : List (Batch κ α)) (fault : Fault)
      (ok : checkedBatch reg b = some next) (same : row = registryView keys next)
      (tail : RowFailure keys next bs rs pending fault) :
      RowFailure keys reg (b :: bs) (row :: rs) pending (fault.1 + 1, fault.2)

theorem finish_rows_failure_sound {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault)
    (stop : Stopped reg xs) (h : finishRows reg xs rows pending = .error fault) :
    RowFailure keys reg xs rows pending fault := by
  unfold finishRows at h
  by_cases hr : rows = []
  · rw [if_pos hr] at h
    by_cases hp : pending = xs
    · rw [if_pos hp] at h
      cases h
    · rw [if_neg hp] at h
      have he := Except.error.inj h
      subst fault
      subst rows
      exact RowFailure.wrongPending reg xs pending stop hp
  · rw [if_neg hr] at h
    have he := Except.error.inj h
    subst fault
    exact RowFailure.extra reg xs rows pending stop hr

theorem diagnose_rows_failure_sound {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault)
    (h : diagnoseRows keys reg xs rows pending = .error fault) :
    RowFailure keys reg xs rows pending fault := by
  induction xs generalizing reg rows fault with
  | nil => exact finish_rows_failure_sound keys reg [] rows pending fault True.intro h
  | cons b bs ih =>
    cases hb : checkedBatch reg b with
    | none =>
      rw [diagnoseRows, hb] at h
      exact finish_rows_failure_sound keys reg (b :: bs) rows pending fault hb h
    | some next =>
      rw [diagnoseRows, hb] at h
      cases rows with
      | nil =>
        change (Except.error (0, RowIssue.missingRow) : RowResult κ α) = .error fault at h
        have he := Except.error.inj h
        subst fault
        exact RowFailure.missing reg next b bs pending hb
      | cons row rs =>
        change (if row = registryView keys next then bumpFault (diagnoseRows keys next bs rs pending)
          else .error (0, .rowMismatch)) = .error fault at h
        by_cases hr : row = registryView keys next
        · rw [if_pos hr] at h
          generalize hd : diagnoseRows keys next bs rs pending = result at h
          cases result with
          | ok endpoint =>
            change (Except.ok endpoint : RowResult κ α) = .error fault at h
            cases h
          | error cause =>
            change (Except.error (cause.1 + 1, cause.2) : RowResult κ α) = .error fault at h
            have he := Except.error.inj h
            subst fault
            exact RowFailure.advance reg next b bs row rs pending cause hb hr (ih next rs cause hd)
        · rw [if_neg hr] at h
          have he := Except.error.inj h
          subst fault
          exact RowFailure.mismatch reg next b bs row rs pending hb hr

theorem row_failure_complete {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) {reg : Registry κ α} {xs pending : List (Batch κ α)}
    {rows : List (Row α)} {fault : Fault} (h : RowFailure keys reg xs rows pending fault) :
    diagnoseRows keys reg xs rows pending = .error fault := by
  induction h with
  | extra reg xs rows pending stop bad =>
    cases xs with
    | nil => simp only [diagnoseRows, finishRows, if_neg bad]
    | cons b bs =>
      change checkedBatch reg b = none at stop
      simp only [diagnoseRows, stop, finishRows, if_neg bad]
  | wrongPending reg xs pending stop bad =>
    cases xs with
    | nil =>
      simp only [diagnoseRows, finishRows, if_pos rfl, if_neg bad]
      exact if_pos True.intro
    | cons b bs =>
      change checkedBatch reg b = none at stop
      simp only [diagnoseRows, stop, finishRows, if_pos rfl, if_neg bad]
      exact if_pos True.intro
  | missing reg next b bs pending ok => simp only [diagnoseRows, ok]
  | mismatch reg next b bs row rs pending ok bad =>
    simp only [diagnoseRows, ok, if_neg bad]
  | advance reg next b bs row rs pending cause ok same tail ih =>
    simp only [diagnoseRows, ok, if_pos same, ih, bumpFault]

theorem diagnose_rows_failure_iff {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (fault : Fault) :
    diagnoseRows keys reg xs rows pending = .error fault ↔ RowFailure keys reg xs rows pending fault :=
  ⟨diagnose_rows_failure_sound keys reg xs rows pending fault, row_failure_complete keys⟩

theorem row_failure_position_bound {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) {reg : Registry κ α} {xs pending : List (Batch κ α)}
    {rows : List (Row α)} {fault : Fault} (h : RowFailure keys reg xs rows pending fault) :
    fault.1 ≤ xs.length := by
  induction h with
  | extra reg xs rows pending stop bad => exact Nat.zero_le _
  | wrongPending reg xs pending stop bad => exact Nat.zero_le _
  | missing reg next b bs pending ok => exact Nat.zero_le _
  | mismatch reg next b bs row rs pending ok bad => exact Nat.zero_le _
  | advance reg next b bs row rs pending cause ok same tail ih =>
    exact Nat.succ_le_succ ih

theorem row_failure_unique {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (a b : Fault)
    (ha : RowFailure keys reg xs rows pending a) (hb : RowFailure keys reg xs rows pending b) :
    a = b :=
  Except.error.inj ((row_failure_complete keys ha).symm.trans (row_failure_complete keys hb))

theorem row_failure_iff_replay_rejected {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    (∃ fault, RowFailure keys reg xs rows pending fault) ↔ checkRows keys reg xs rows pending = none := by
  rw [← diagnose_rows_projection keys reg xs rows pending]
  constructor
  · rintro ⟨fault,h⟩
    rw [row_failure_complete keys h]
    rfl
  · intro h
    generalize hd : diagnoseRows keys reg xs rows pending = result at h
    cases result with
    | ok endpoint =>
      change some endpoint = none at h
      cases h
    | error fault => exact ⟨fault, diagnose_rows_failure_sound keys reg xs rows pending fault hd⟩

inductive PacketIssue where
  | history (fault : Fault)
  | endpointMismatch
  | cacheIdsMismatch
  | cacheValuesMismatch
  deriving DecidableEq, Repr

def diagnoseTerminal {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) : Option PacketIssue :=
  let cache := setRoutePlans endpoint routes
  if packet.1 = registryView keys endpoint then
    if packet.2.2.2.map Prod.fst = cache.map Prod.fst then
      if packet.2.2.2.map Prod.snd = cache.map Prod.snd then none else some .cacheValuesMismatch
    else some .cacheIdsMismatch
  else some .endpointMismatch

theorem terminal_diagnosis_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    (diagnoseTerminal keys routes endpoint packet).isNone = terminalCheck keys routes endpoint packet := by
  unfold diagnoseTerminal terminalCheck
  dsimp only
  by_cases he : packet.1 = registryView keys endpoint
  · by_cases hi : packet.2.2.2.map Prod.fst = (setRoutePlans endpoint routes).map Prod.fst
    · by_cases hv : packet.2.2.2.map Prod.snd = (setRoutePlans endpoint routes).map Prod.snd
      · simp [he,hi,hv]
      · simp [he,hi,hv]
    · simp [he,hi]
  · simp [he]

def diagnosePacket {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) : Option PacketIssue :=
  match diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | .error fault => some (.history fault)
  | .ok endpoint => diagnoseTerminal (batchKeys xs) routes endpoint packet

theorem packet_diagnosis_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    (diagnosePacket reg routes xs packet).isNone = packetCheck reg routes xs packet := by
  unfold diagnosePacket packetCheck
  rw [← diagnose_rows_projection (batchKeys xs) reg xs packet.2.1 packet.2.2.1]
  cases diagnoseRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | error fault => rfl
  | ok endpoint => exact terminal_diagnosis_exact (batchKeys xs) routes endpoint packet

theorem packet_diagnosis_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    diagnosePacket reg routes xs packet = none ↔ packet = expectedPacket reg routes xs := by
  have he := packet_diagnosis_exact reg routes xs packet
  have hcheck := packet_check_iff_expected reg routes xs packet
  constructor
  · intro h
    rw [h] at he
    exact hcheck.mp he.symm
  · intro h
    have ht := hcheck.mpr h
    rw [ht] at he
    generalize diagnosePacket reg routes xs packet = result at he ⊢
    cases result with
    | none => rfl
    | some issue =>
      change false = true at he
      cases he

theorem actual_packet_diagnosis_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet : Packet Nat (String × String) Nat) :
    diagnosePacket reg KuuOSR77.actualRoutes xs packet = none ↔
      packet = expectedPacket reg KuuOSR77.actualRoutes xs :=
  packet_diagnosis_none_iff reg KuuOSR77.actualRoutes xs packet

end KuuOSR91
