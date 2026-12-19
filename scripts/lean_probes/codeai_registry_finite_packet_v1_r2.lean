import artifacts.«olean-r88».RelativeSupportR88

/- R89: a finite, function-free checkpoint packet relative to a fixed initial
registry and exact ordered input keys. Comparison is with an already valid
reference. No claim of external byte decoding, authentication, or authority. -/
namespace KuuOSR89
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88
universe u v w

abbrev Packet (ι : Type w) (κ : Type v) (α : Type u) :=
  List (Option (Basis α)) ×
    (List (List (Option (Basis α))) × List (Batch κ α) × RouteCache ι κ α)

-- A computable equality instance: inspect all finite fields, keeping cache
-- row order and identifiers exact. No Classical.decEq or proof erasure.
instance packetDecidableEq {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α] :
    DecidableEq (Packet ι κ α) := fun p q =>
  decidable_of_iff
    (p.1 = q.1 ∧ p.2.1 = q.2.1 ∧ p.2.2.1 = q.2.2.1 ∧
      p.2.2.2.map Prod.fst = q.2.2.2.map Prod.fst ∧
      p.2.2.2.map Prod.snd = q.2.2.2.map Prod.snd)
    (by
      constructor
      · intro h
        have hc := cache_projections_injective p.2.2.2 q.2.2.2 h.2.2.2.1 h.2.2.2.2
        exact Prod.ext h.1 (Prod.ext h.2.1 (Prod.ext h.2.2.1 hc))
      · intro h
        subst q
        exact ⟨rfl,rfl,rfl,rfl,rfl⟩)

def unpackRegistry {κ : Type v} {α : Type u} [DecidableEq κ]
    (base : Registry κ α) : List κ → List (Option (Basis α)) → Registry κ α
  | k :: ks, b :: bs => fun q => if q = k then b else unpackRegistry base ks bs q
  | _, _ => base

theorem unpack_registry_view {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base r : Registry κ α) :
    unpackRegistry base keys (registryView keys r) = maskRegistry keys base r := by
  funext q
  induction keys with
  | nil => simp [unpackRegistry, registryView, maskRegistry]
  | cons k ks ih =>
      by_cases h : q = k
      · subst q
        simp [unpackRegistry, registryView, maskRegistry]
      · change (if q = k then r k else unpackRegistry base ks (registryView ks r) q) = _
        rw [if_neg h, ih]
        simp [maskRegistry, List.mem_cons, h]

theorem mask_registry_id {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base r : Registry κ α) (h : OutsideBase keys base r) :
    maskRegistry keys base r = r := by
  funext k
  unfold maskRegistry
  by_cases hk : k ∈ keys
  · exact if_pos hk
  · exact (if_neg hk).trans (h k hk).symm

theorem unpack_trace_view {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (rs : List (Registry κ α)) :
    (traceView keys rs).map (unpackRegistry base keys) = rs.map (maskRegistry keys base) := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
      change unpackRegistry base keys (registryView keys r) ::
          (traceView keys rs).map (unpackRegistry base keys) =
        maskRegistry keys base r :: rs.map (maskRegistry keys base)
      rw [unpack_registry_view keys base r, ih]

theorem mask_trace_id {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (rs : List (Registry κ α))
    (h : ∀ r ∈ rs, OutsideBase keys base r) :
    rs.map (maskRegistry keys base) = rs := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
      change maskRegistry keys base r :: rs.map (maskRegistry keys base) = r :: rs
      rw [mask_registry_id keys base r (h r List.mem_cons_self),
        ih (fun s hs => h s (List.mem_cons.mpr (Or.inr hs)))]

theorem mask_checkpoint_id {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α)
    (h : SupportedCheckpoint keys base p) :
    maskCheckpoint keys base p = p :=
  Prod.ext (mask_registry_id keys base p.1 h.1)
    (Prod.ext (Prod.ext (mask_trace_id keys base p.2.1.1 h.2) rfl) rfl)

def encodePacket {ι : Type w} {κ : Type v} {α : Type u}
    (keys : List κ) (p : Checkpoint ι κ α) : Packet ι κ α :=
  (registryView keys p.1, traceView keys p.2.1.1, p.2.1.2, p.2.2)

def decodePacket {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Packet ι κ α) : Checkpoint ι κ α :=
  (unpackRegistry base keys p.1,
    ((p.2.1.map (unpackRegistry base keys),p.2.2.1),p.2.2.2))

theorem decode_encode_mask {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α) :
    decodePacket keys base (encodePacket keys p) = maskCheckpoint keys base p :=
  Prod.ext (unpack_registry_view keys base p.1)
    (Prod.ext (Prod.ext (unpack_trace_view keys base p.2.1.1) rfl) rfl)

theorem decode_encode_supported {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p : Checkpoint ι κ α)
    (h : SupportedCheckpoint keys base p) :
    decodePacket keys base (encodePacket keys p) = p :=
  (decode_encode_mask keys base p).trans (mask_checkpoint_id keys base p h)

theorem encode_eq_supported {ι : Type w} {κ : Type v} {α : Type u} [DecidableEq κ]
    (keys : List κ) (base : Registry κ α) (p q : Checkpoint ι κ α)
    (hp : SupportedCheckpoint keys base p) (hq : SupportedCheckpoint keys base q)
    (h : encodePacket keys p = encodePacket keys q) : p = q :=
  (decode_encode_supported keys base p hp).symm.trans
    ((congrArg (decodePacket keys base) h).trans (decode_encode_supported keys base q hq))

def restorePacket {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α) :
    Option (VerifiedCheckpoint reg routes xs) :=
  if h : packet = encodePacket (batchKeys xs) reference.val then
    some ⟨decodePacket (batchKeys xs) reg packet, by
      rw [h, decode_encode_supported (batchKeys xs) reg reference.val
        (valid_supported reg routes xs reference.val reference.property)]
      exact reference.property⟩
  else none

theorem restore_packet_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α) :
    (restorePacket reg routes xs reference packet).isSome = true ↔
      packet = encodePacket (batchKeys xs) reference.val := by
  unfold restorePacket
  by_cases h : packet = encodePacket (batchKeys xs) reference.val
  · rw [dif_pos h]
    exact ⟨fun _ => h, fun _ => rfl⟩
  · rw [dif_neg h]
    constructor
    · intro hn
      change false = true at hn
      cases hn
    · intro hp
      exact False.elim (h hp)

theorem restore_packet_value {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α)
    (out : VerifiedCheckpoint reg routes xs)
    (h : restorePacket reg routes xs reference packet = some out) :
    out.val = decodePacket (batchKeys xs) reg packet := by
  unfold restorePacket at h
  by_cases hc : packet = encodePacket (batchKeys xs) reference.val
  · rw [dif_pos hc] at h
    exact congrArg Subtype.val (Option.some.inj h).symm
  · rw [dif_neg hc] at h
    cases h

theorem restore_packet_reencode {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α)
    (out : VerifiedCheckpoint reg routes xs)
    (h : restorePacket reg routes xs reference packet = some out) :
    encodePacket (batchKeys xs) out.val = packet := by
  have hs : (restorePacket reg routes xs reference packet).isSome = true := by rw [h]; rfl
  have he := (restore_packet_iff reg routes xs reference packet).mp hs
  exact (congrArg (encodePacket (batchKeys xs))
    (valid_unique reg routes xs out.val reference.val out.property reference.property)).trans he.symm

theorem restore_packet_endpoint_length {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α)
    (h : (restorePacket reg routes xs reference packet).isSome = true) :
    packet.1.length = (batchKeys xs).length := by
  rw [(restore_packet_iff reg routes xs reference packet).mp h]
  change ((batchKeys xs).map reference.val.1).length = (batchKeys xs).length
  exact List.length_map reference.val.1

theorem restore_packet_history_lengths {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (reference : VerifiedCheckpoint reg routes xs) (packet : Packet ι κ α)
    (h : (restorePacket reg routes xs reference packet).isSome = true)
    (row : List (Option (Basis α))) (hr : row ∈ packet.2.1) :
    row.length = (batchKeys xs).length := by
  rw [(restore_packet_iff reg routes xs reference packet).mp h] at hr
  change row ∈ (reference.val.2.1.1.map (registryView (batchKeys xs))) at hr
  obtain ⟨r, _, he⟩ := List.mem_map.mp hr
  rw [← he]
  change ((batchKeys xs).map r).length = (batchKeys xs).length
  exact List.length_map r

theorem actual_packet_restore_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (reference : VerifiedCheckpoint reg KuuOSR77.actualRoutes xs)
    (packet : Packet Nat (String × String) Nat) :
    (restorePacket reg KuuOSR77.actualRoutes xs reference packet).isSome = true ↔
      packet = encodePacket (batchKeys xs) reference.val :=
  restore_packet_iff reg KuuOSR77.actualRoutes xs reference packet

theorem actual_packet_roundtrip
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (reference : VerifiedCheckpoint reg KuuOSR77.actualRoutes xs) :
    decodePacket (batchKeys xs) reg (encodePacket (batchKeys xs) reference.val) = reference.val :=
  decode_encode_supported (batchKeys xs) reg reference.val
    (valid_supported reg KuuOSR77.actualRoutes xs reference.val reference.property)

end KuuOSR89
