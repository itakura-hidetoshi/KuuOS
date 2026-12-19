import artifacts.«olean-r95».ResidualRecheckR95

/- R96 candidate, UNVERIFIED. Count mismatching whole packet components against
the fixed reference. Strict decrease requires preservation of every already
matching component and a newly matching component. A local row obligation
alone may be satisfied without a decrease. No automatic edits or authority. -/
namespace KuuOSR96
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95
universe u v w

inductive RepairField where
  | rows | pending | endpoint | ids | values
  deriving DecidableEq

structure MatchMask where
  rows : Bool
  pending : Bool
  endpoint : Bool
  ids : Bool
  values : Bool
  deriving DecidableEq

def maskGet (m : MatchMask) : RepairField → Bool
  | .rows => m.rows
  | .pending => m.pending
  | .endpoint => m.endpoint
  | .ids => m.ids
  | .values => m.values

def needField {ι : Type w} {κ : Type v} {α : Type u} :
    UnifiedNeed ι κ α → RepairField
  | .history _ (.rowCount _) => .rows
  | .history _ (.rowValue _ _) => .rows
  | .history _ (.pending _) => .pending
  | .terminal (.endpoint _) => .endpoint
  | .terminal (.cacheIds _) => .ids
  | .terminal (.cacheValues _) => .values

def packetMask {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) : MatchMask :=
  let reference := expectedPacket reg routes xs
  ⟨decide (packet.2.1 = reference.2.1),
    decide (packet.2.2.1 = reference.2.2.1),
    decide (packet.1 = reference.1),
    decide (packet.2.2.2.map Prod.fst = reference.2.2.2.map Prod.fst),
    decide (packet.2.2.2.map Prod.snd = reference.2.2.2.map Prod.snd)⟩

def defectBit (b : Bool) : Nat := if b then 0 else 1

def maskDefect (m : MatchMask) : Nat :=
  defectBit m.rows + defectBit m.pending + defectBit m.endpoint + defectBit m.ids + defectBit m.values

abbrev MaskComplete (m : MatchMask) : Prop :=
  m.rows = true ∧
    m.pending = true ∧
    m.endpoint = true ∧
    m.ids = true ∧
    m.values = true

abbrev MaskPreserved (old fresh : MatchMask) : Prop :=
  (old.rows = true → fresh.rows = true) ∧
    (old.pending = true → fresh.pending = true) ∧
    (old.endpoint = true → fresh.endpoint = true) ∧
    (old.ids = true → fresh.ids = true) ∧
    (old.values = true → fresh.values = true)

theorem defect_bit_zero_iff (b : Bool) : defectBit b = 0 ↔ b = true := by
  cases b <;> decide

theorem defect_bit_le_one (b : Bool) : defectBit b ≤ 1 := by
  cases b <;> decide

theorem defect_bit_le_of_preserved (a b : Bool) (h : a = true → b = true) :
    defectBit b ≤ defectBit a := by
  cases a with
  | false => cases b <;> decide
  | true =>
    have hb : b = true := h rfl
    simpa only [hb] using (Nat.le_refl (defectBit true))

theorem defect_bit_lt_of_gain (a b : Bool) (ha : a = false) (hb : b = true) :
    defectBit b < defectBit a := by
  subst a
  subst b
  decide

theorem mask_defect_bound (m : MatchMask) : maskDefect m ≤ 5 := by
  have hrows := defect_bit_le_one m.rows
  have hpending := defect_bit_le_one m.pending
  have hendpoint := defect_bit_le_one m.endpoint
  have hids := defect_bit_le_one m.ids
  have hvalues := defect_bit_le_one m.values
  unfold maskDefect
  omega

theorem mask_defect_zero_iff_complete (m : MatchMask) :
    maskDefect m = 0 ↔ MaskComplete m := by
  constructor
  · intro h
    unfold maskDefect at h
    have hrows : defectBit m.rows = 0 := by omega
    have hpending : defectBit m.pending = 0 := by omega
    have hendpoint : defectBit m.endpoint = 0 := by omega
    have hids : defectBit m.ids = 0 := by omega
    have hvalues : defectBit m.values = 0 := by omega
    exact ⟨(defect_bit_zero_iff m.rows).mp hrows,
      (defect_bit_zero_iff m.pending).mp hpending,
      (defect_bit_zero_iff m.endpoint).mp hendpoint,
      (defect_bit_zero_iff m.ids).mp hids,
      (defect_bit_zero_iff m.values).mp hvalues⟩
  · rintro ⟨hr,hp,he,hi,hv⟩
    have hrows := (defect_bit_zero_iff m.rows).mpr hr
    have hpending := (defect_bit_zero_iff m.pending).mpr hp
    have hendpoint := (defect_bit_zero_iff m.endpoint).mpr he
    have hids := (defect_bit_zero_iff m.ids).mpr hi
    have hvalues := (defect_bit_zero_iff m.values).mpr hv
    unfold maskDefect
    omega

theorem mask_defect_strict (old fresh : MatchMask) (f : RepairField)
    (preserve : MaskPreserved old fresh)
    (bad : maskGet old f = false) (good : maskGet fresh f = true) :
    maskDefect fresh < maskDefect old := by
  obtain ⟨hr,hp,he,hi,hv⟩ := preserve
  have hrows : defectBit fresh.rows ≤ defectBit old.rows :=
    defect_bit_le_of_preserved old.rows fresh.rows hr
  have hpending : defectBit fresh.pending ≤ defectBit old.pending :=
    defect_bit_le_of_preserved old.pending fresh.pending hp
  have hendpoint : defectBit fresh.endpoint ≤ defectBit old.endpoint :=
    defect_bit_le_of_preserved old.endpoint fresh.endpoint he
  have hids : defectBit fresh.ids ≤ defectBit old.ids :=
    defect_bit_le_of_preserved old.ids fresh.ids hi
  have hvalues : defectBit fresh.values ≤ defectBit old.values :=
    defect_bit_le_of_preserved old.values fresh.values hv
  have hs := defect_bit_lt_of_gain (maskGet old f) (maskGet fresh f) bad good
  unfold maskDefect
  cases f with
  | rows =>
    change defectBit fresh.rows < defectBit old.rows at hs
    omega
  | pending =>
    change defectBit fresh.pending < defectBit old.pending at hs
    omega
  | endpoint =>
    change defectBit fresh.endpoint < defectBit old.endpoint at hs
    omega
  | ids =>
    change defectBit fresh.ids < defectBit old.ids at hs
    omega
  | values =>
    change defectBit fresh.values < defectBit old.values at hs
    omega

theorem mask_complete_iff_packet_check {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    MaskComplete (packetMask reg routes xs packet) ↔ packetCheck reg routes xs packet = true := by
  rw [packet_check_iff_expected reg routes xs packet]
  simp only [MaskComplete,packetMask,decide_eq_true_eq]
  constructor
  · rintro ⟨hr,hp,he,hi,hv⟩
    have hc := cache_projections_injective packet.2.2.2 (expectedPacket reg routes xs).2.2.2 hi hv
    exact Prod.ext he (Prod.ext hr (Prod.ext hp hc))
  · intro he
    subst packet
    exact ⟨rfl,rfl,rfl,rfl,rfl⟩

theorem packet_defect_zero_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) :
    maskDefect (packetMask reg routes xs packet) = 0 ↔ packetCheck reg routes xs packet = true :=
  (mask_defect_zero_iff_complete (packetMask reg routes xs packet)).trans
    (mask_complete_iff_packet_check reg routes xs packet)

theorem matched_field_satisfies_need {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (observed candidate : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs observed = some need)
    (good : maskGet (packetMask reg routes xs candidate) (needField need) = true) :
    UnifiedNeedSatisfied need candidate := by
  have hs := unified_need_reference_satisfied reg routes xs observed need h
  cases need with
  | history fault rowNeed =>
    cases rowNeed with
    | rowCount count =>
      change decide (candidate.2.1 = (expectedPacket reg routes xs).2.1) = true at good
      have he : candidate.2.1 = (expectedPacket reg routes xs).2.1 := of_decide_eq_true good
      change candidate.2.1.length = count
      change (expectedPacket reg routes xs).2.1.length = count at hs
      exact (congrArg List.length he).trans hs
    | pending expected =>
      change decide (candidate.2.2.1 = (expectedPacket reg routes xs).2.2.1) = true at good
      have he : candidate.2.2.1 = (expectedPacket reg routes xs).2.2.1 := of_decide_eq_true good
      change candidate.2.2.1 = expected
      change (expectedPacket reg routes xs).2.2.1 = expected at hs
      exact he.trans hs
    | rowValue index expected =>
      change decide (candidate.2.1 = (expectedPacket reg routes xs).2.1) = true at good
      have he : candidate.2.1 = (expectedPacket reg routes xs).2.1 := of_decide_eq_true good
      change rowAt candidate.2.1 index = some expected
      change rowAt (expectedPacket reg routes xs).2.1 index = some expected at hs
      exact (congrArg (fun rs : List (Row α) => rowAt rs index) he).trans hs
  | terminal terminalNeed =>
    cases terminalNeed with
    | endpoint expected =>
      change decide (candidate.1 = (expectedPacket reg routes xs).1) = true at good
      have he : candidate.1 = (expectedPacket reg routes xs).1 := of_decide_eq_true good
      change candidate.1 = expected
      change (expectedPacket reg routes xs).1 = expected at hs
      exact he.trans hs
    | cacheIds expected =>
      change decide (candidate.2.2.2.map Prod.fst = (expectedPacket reg routes xs).2.2.2.map Prod.fst) = true at good
      have he : candidate.2.2.2.map Prod.fst = (expectedPacket reg routes xs).2.2.2.map Prod.fst :=
        of_decide_eq_true good
      change candidate.2.2.2.map Prod.fst = expected
      change (expectedPacket reg routes xs).2.2.2.map Prod.fst = expected at hs
      exact he.trans hs
    | cacheValues expected =>
      change decide (candidate.2.2.2.map Prod.snd = (expectedPacket reg routes xs).2.2.2.map Prod.snd) = true at good
      have he : candidate.2.2.2.map Prod.snd = (expectedPacket reg routes xs).2.2.2.map Prod.snd :=
        of_decide_eq_true good
      change candidate.2.2.2.map Prod.snd = expected
      change (expectedPacket reg routes xs).2.2.2.map Prod.snd = expected at hs
      exact he.trans hs

theorem derived_field_false {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need) :
    maskGet (packetMask reg routes xs packet) (needField need) = false := by
  cases hc : maskGet (packetMask reg routes xs packet) (needField need) with
  | false => rfl
  | true =>
    exact False.elim (derived_unified_need_violated reg routes xs packet need h
      (matched_field_satisfies_need reg routes xs packet packet need h hc))

theorem field_repair_decreases {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (packet repaired : Packet ι κ α) (need : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs packet = some need)
    (preserve : MaskPreserved (packetMask reg routes xs packet) (packetMask reg routes xs repaired))
    (good : maskGet (packetMask reg routes xs repaired) (needField need) = true) :
    maskDefect (packetMask reg routes xs repaired) < maskDefect (packetMask reg routes xs packet) :=
  mask_defect_strict (packetMask reg routes xs packet) (packetMask reg routes xs repaired)
    (needField need) preserve (derived_field_false reg routes xs packet need h) good

theorem actual_field_repair_decreases
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (packet repaired : Packet Nat (String × String) Nat) (need : UnifiedNeed Nat (String × String) Nat)
    (h : deriveUnifiedNeed reg KuuOSR77.actualRoutes xs packet = some need)
    (preserve : MaskPreserved (packetMask reg KuuOSR77.actualRoutes xs packet)
      (packetMask reg KuuOSR77.actualRoutes xs repaired))
    (good : maskGet (packetMask reg KuuOSR77.actualRoutes xs repaired) (needField need) = true) :
    maskDefect (packetMask reg KuuOSR77.actualRoutes xs repaired) <
      maskDefect (packetMask reg KuuOSR77.actualRoutes xs packet) :=
  field_repair_decreases reg KuuOSR77.actualRoutes xs packet repaired need h preserve good

end KuuOSR96
