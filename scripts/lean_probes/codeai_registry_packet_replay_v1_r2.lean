import artifacts.«olean-r89».FinitePacketR89

/- R90: validate finite packet rows against checked transitions, stopping at
the first failure. The checker does not construct a reference checkpoint or
call checkBatches. It requires the fixed base, routes and ordered input.
No external byte decoder, identity authentication or action authority. -/
namespace KuuOSR90
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89
universe u v w

abbrev Row (α : Type u) := List (Option (Basis α))

def checkRows {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) : Option (Registry κ α) :=
  match xs with
  | [] => if rows = [] ∧ pending = [] then some reg else none
  | b :: bs =>
    match checkedBatch reg b with
    | none => if rows = [] ∧ pending = b :: bs then some reg else none
    | some next =>
      match rows with
      | [] => none
      | row :: rs =>
        if row = registryView keys next then checkRows keys next bs rs pending else none

theorem check_rows_exact {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    checkRows keys reg xs rows pending =
      if rows = traceView keys (checkBatches reg xs).1 ∧ pending = (checkBatches reg xs).2
      then some (chainEnd reg (checkBatches reg xs).1) else none := by
  induction xs generalizing reg rows with
  | nil => rfl
  | cons b bs ih =>
    cases h : checkedBatch reg b with
    | none =>
      rw [checkRows, checkBatches, h]
      rfl
    | some next =>
      rw [checkRows, checkBatches, h]
      cases rows with
      | nil =>
        change none = (if ([] : List (Row α)) =
            registryView keys next :: traceView keys (checkBatches next bs).1 ∧
            pending = (checkBatches next bs).2
          then some (chainEnd next (checkBatches next bs).1) else none)
        simp
      | cons row rs =>
        change (if row = registryView keys next then checkRows keys next bs rs pending else none) =
          (if row :: rs = registryView keys next :: traceView keys (checkBatches next bs).1 ∧
            pending = (checkBatches next bs).2
          then some (chainEnd next (checkBatches next bs).1) else none)
        rw [ih next rs]
        by_cases hr : row = registryView keys next
        · simp [hr]
        · simp [hr]

theorem check_rows_some_iff {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) (endpoint : Registry κ α) :
    checkRows keys reg xs rows pending = some endpoint ↔
      rows = traceView keys (checkBatches reg xs).1 ∧ pending = (checkBatches reg xs).2 ∧
        endpoint = chainEnd reg (checkBatches reg xs).1 := by
  rw [check_rows_exact keys reg xs rows pending]
  by_cases h : rows = traceView keys (checkBatches reg xs).1 ∧ pending = (checkBatches reg xs).2
  · rw [if_pos h]
    constructor
    · intro he
      exact ⟨h.1,h.2,(Option.some.inj he).symm⟩
    · intro he
      exact congrArg some he.2.2.symm
  · rw [if_neg h]
    constructor
    · intro he
      cases he
    · intro he
      exact False.elim (h ⟨he.1,he.2.1⟩)

theorem check_rows_none_iff {κ : Type v} {α : Type u} [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (reg : Registry κ α) (xs : List (Batch κ α))
    (rows : List (Row α)) (pending : List (Batch κ α)) :
    checkRows keys reg xs rows pending = none ↔
      ¬ (rows = traceView keys (checkBatches reg xs).1 ∧ pending = (checkBatches reg xs).2) := by
  rw [check_rows_exact keys reg xs rows pending]
  by_cases h : rows = traceView keys (checkBatches reg xs).1 ∧ pending = (checkBatches reg xs).2
  · rw [if_pos h]
    constructor
    · intro he
      cases he
    · intro hn
      exact False.elim (hn h)
  · rw [if_neg h]
    exact ⟨fun _ => h, fun _ => rfl⟩

def expectedPacket {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α)) : Packet ι κ α :=
  let t := checkBatches reg xs
  let e := chainEnd reg t.1
  (registryView (batchKeys xs) e, traceView (batchKeys xs) t.1, t.2, setRoutePlans e routes)

theorem expected_packet_eq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α)) :
    expectedPacket reg routes xs =
      encodePacket (batchKeys xs) (liftCheckpoint reg (canonicalStream reg routes xs)) :=
  Prod.ext rfl (Prod.ext rfl (Prod.ext rfl (checked_chain_cache_exact reg routes xs).symm))

def terminalCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) : Bool :=
  let cache := setRoutePlans endpoint routes
  decide (packet.1 = registryView keys endpoint ∧
    packet.2.2.2.map Prod.fst = cache.map Prod.fst ∧
    packet.2.2.2.map Prod.snd = cache.map Prod.snd)

theorem terminal_check_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (keys : List κ) (routes : List (ι × Batch κ α)) (endpoint : Registry κ α)
    (packet : Packet ι κ α) :
    terminalCheck keys routes endpoint packet = true ↔
      packet.1 = registryView keys endpoint ∧ packet.2.2.2 = setRoutePlans endpoint routes := by
  unfold terminalCheck
  rw [decide_eq_true_eq]
  constructor
  · intro h
    exact ⟨h.1,cache_projections_injective packet.2.2.2 (setRoutePlans endpoint routes) h.2.1 h.2.2⟩
  · intro h
    exact ⟨h.1,congrArg (List.map Prod.fst) h.2,congrArg (List.map Prod.snd) h.2⟩

def packetCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) : Bool :=
  match checkRows (batchKeys xs) reg xs packet.2.1 packet.2.2.1 with
  | none => false
  | some endpoint => terminalCheck (batchKeys xs) routes endpoint packet

theorem packet_check_iff_expected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    packetCheck reg routes xs packet = true ↔ packet = expectedPacket reg routes xs := by
  unfold packetCheck
  rw [check_rows_exact (batchKeys xs) reg xs packet.2.1 packet.2.2.1]
  by_cases ht : packet.2.1 = traceView (batchKeys xs) (checkBatches reg xs).1 ∧
      packet.2.2.1 = (checkBatches reg xs).2
  · rw [if_pos ht]
    change terminalCheck (batchKeys xs) routes (chainEnd reg (checkBatches reg xs).1) packet = true ↔ _
    rw [terminal_check_iff]
    constructor
    · intro h
      exact Prod.ext h.1 (Prod.ext ht.1 (Prod.ext ht.2 h.2))
    · intro h
      exact ⟨congrArg Prod.fst h,congrArg (fun p : Packet ι κ α => p.2.2.2) h⟩
  · rw [if_neg ht]
    constructor
    · intro h
      change false = true at h
      cases h
    · intro h
      exact False.elim (ht ⟨congrArg (fun p : Packet ι κ α => p.2.1) h,
        congrArg (fun p : Packet ι κ α => p.2.2.1) h⟩)

theorem packet_check_iff_canonical {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    packetCheck reg routes xs packet = true ↔
      packet = encodePacket (batchKeys xs) (liftCheckpoint reg (canonicalStream reg routes xs)) := by
  rw [packet_check_iff_expected reg routes xs packet, expected_packet_eq reg routes xs]

theorem packet_check_reference_equiv {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α) :
    packetCheck reg routes xs packet = true ↔
      (restorePacket reg routes xs reference packet).isSome = true := by
  rw [packet_check_iff_canonical reg routes xs packet, restore_packet_iff reg routes xs reference packet]
  rw [(valid_iff_canonical reg routes xs reference.val).mp reference.property]

theorem accepted_decode_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (h : packetCheck reg routes xs packet = true) :
    ValidCheckpoint reg routes xs (decodePacket (batchKeys xs) reg packet) := by
  rw [(packet_check_iff_canonical reg routes xs packet).mp h]
  rw [decode_encode_supported (batchKeys xs) reg _
    (canonical_supported reg routes xs)]
  exact canonical_valid reg routes xs

def verifyPacket {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) : Option (VerifiedCheckpoint reg routes xs) :=
  if h : packetCheck reg routes xs packet = true then
    some ⟨decodePacket (batchKeys xs) reg packet, accepted_decode_valid reg routes xs packet h⟩
  else none

theorem verify_packet_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    (verifyPacket reg routes xs packet).isSome = true ↔ packet = expectedPacket reg routes xs := by
  have he := packet_check_iff_expected reg routes xs packet
  unfold verifyPacket
  by_cases hc : packetCheck reg routes xs packet = true
  · rw [dif_pos hc]
    exact ⟨fun _ => he.mp hc, fun _ => rfl⟩
  · rw [dif_neg hc]
    constructor
    · intro hn
      change false = true at hn
      cases hn
    · intro hp
      exact False.elim (hc (he.mpr hp))

theorem verify_packet_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (out : VerifiedCheckpoint reg routes xs)
    (h : verifyPacket reg routes xs packet = some out) :
    out.val = decodePacket (batchKeys xs) reg packet := by
  unfold verifyPacket at h
  by_cases hc : packetCheck reg routes xs packet = true
  · rw [dif_pos hc] at h
    exact congrArg Subtype.val (Option.some.inj h).symm
  · rw [dif_neg hc] at h
    cases h

theorem verify_packet_reencode {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (out : VerifiedCheckpoint reg routes xs)
    (h : verifyPacket reg routes xs packet = some out) :
    encodePacket (batchKeys xs) out.val = packet := by
  have hs : (verifyPacket reg routes xs packet).isSome = true := by rw [h]; rfl
  have hp := (verify_packet_iff reg routes xs packet).mp hs
  exact (congrArg (encodePacket (batchKeys xs))
    ((valid_iff_canonical reg routes xs out.val).mp out.property)).trans
      ((expected_packet_eq reg routes xs).symm.trans hp.symm)

theorem verify_packet_frontier {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (out : VerifiedCheckpoint reg routes xs)
    (h : verifyPacket reg routes xs packet = some out) :
    setFrontier (presentPlans packet.2.2.2) = freshSetFrontier out.val.1 routes := by
  have hp := verify_packet_reencode reg routes xs packet out h
  have hc : out.val.2.2 = packet.2.2.2 :=
    congrArg (fun p : Packet ι κ α => p.2.2.2) hp
  rw [← hc]
  exact valid_frontier reg routes xs out.val out.property

theorem actual_packet_check_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet : Packet Nat (String × String) Nat) :
    packetCheck reg KuuOSR77.actualRoutes xs packet = true ↔
      packet = expectedPacket reg KuuOSR77.actualRoutes xs :=
  packet_check_iff_expected reg KuuOSR77.actualRoutes xs packet

theorem actual_verified_frontier
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet : Packet Nat (String × String) Nat)
    (out : VerifiedCheckpoint reg KuuOSR77.actualRoutes xs)
    (h : verifyPacket reg KuuOSR77.actualRoutes xs packet = some out) :
    setFrontier (presentPlans packet.2.2.2) = freshSetFrontier out.val.1 KuuOSR77.actualRoutes :=
  verify_packet_frontier reg KuuOSR77.actualRoutes xs packet out h

end KuuOSR90
