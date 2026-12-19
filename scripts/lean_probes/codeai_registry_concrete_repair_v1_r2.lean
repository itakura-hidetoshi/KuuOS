import artifacts.«olean-r97».ConditionalTerminationR97

/- R98 R2 candidate, UNVERIFIED. R1 equality and finite-product diagnostics retained. Pure proposal construction in the fixed context.
Rows, pending and endpoint are independently replaced. Cache IDs and values
share a list of pairs, so either cache need repairs the entire cache together.
No claim of minimal edits, live writes, external authenticity or authority. -/
namespace KuuOSR98
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97
universe u v w

def replaceRepairField {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) : RepairField → Packet ι κ α
  | .rows => (p.1,(reference.2.1,p.2.2))
  | .pending => (p.1,(p.2.1,reference.2.2.1,p.2.2.2))
  | .endpoint => (reference.1,p.2)
  | .ids => (p.1,(p.2.1,p.2.2.1,reference.2.2.2))
  | .values => (p.1,(p.2.1,p.2.2.1,reference.2.2.2))

theorem replace_scope {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (f : RepairField) :
    let q := replaceRepairField p reference f
    match f with
    | .rows => q.1 = p.1 ∧ q.2.1 = reference.2.1 ∧
        q.2.2.1 = p.2.2.1 ∧ q.2.2.2 = p.2.2.2
    | .pending => q.1 = p.1 ∧ q.2.1 = p.2.1 ∧
        q.2.2.1 = reference.2.2.1 ∧ q.2.2.2 = p.2.2.2
    | .endpoint => q.1 = reference.1 ∧ q.2.1 = p.2.1 ∧
        q.2.2.1 = p.2.2.1 ∧ q.2.2.2 = p.2.2.2
    | .ids => q.1 = p.1 ∧ q.2.1 = p.2.1 ∧
        q.2.2.1 = p.2.2.1 ∧ q.2.2.2 = reference.2.2.2
    | .values => q.1 = p.1 ∧ q.2.1 = p.2.1 ∧
        q.2.2.1 = p.2.2.1 ∧ q.2.2.2 = reference.2.2.2 := by
  cases f <;> exact ⟨rfl,rfl,rfl,rfl⟩

theorem replace_field_idempotent {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (f : RepairField) :
    replaceRepairField (replaceRepairField p reference f) reference f =
      replaceRepairField p reference f := by
  cases f <;> rfl

def maskAfterField (m : MatchMask) : RepairField → MatchMask
  | .rows => {m with rows := true}
  | .pending => {m with pending := true}
  | .endpoint => {m with endpoint := true}
  | .ids => {m with ids := true, values := true}
  | .values => {m with ids := true, values := true}

theorem mask_after_preserved (m : MatchMask) (f : RepairField) :
    MaskPreserved m (maskAfterField m f) := by
  cases f with
  | rows => exact ⟨fun _ => rfl,fun h => h,fun h => h,fun h => h,fun h => h⟩
  | pending => exact ⟨fun h => h,fun _ => rfl,fun h => h,fun h => h,fun h => h⟩
  | endpoint => exact ⟨fun h => h,fun h => h,fun _ => rfl,fun h => h,fun h => h⟩
  | ids => exact ⟨fun h => h,fun h => h,fun h => h,fun _ => rfl,fun _ => rfl⟩
  | values => exact ⟨fun h => h,fun h => h,fun h => h,fun _ => rfl,fun _ => rfl⟩

theorem mask_after_selected (m : MatchMask) (f : RepairField) :
    maskGet (maskAfterField m f) f = true := by
  cases f <;> rfl

theorem packet_mask_replace_field {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (f : RepairField) :
    packetMask reg routes xs (replaceRepairField p (expectedPacket reg routes xs) f) =
      maskAfterField (packetMask reg routes xs p) f := by
  cases f <;> simp [packetMask,replaceRepairField,maskAfterField]

def proposeRepair {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) : Option (Packet ι κ α) :=
  (deriveUnifiedNeed reg routes xs p).map
    (fun n => replaceRepairField p (expectedPacket reg routes xs) (needField n))

theorem proposal_of_need {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (n : UnifiedNeed ι κ α)
    (h : deriveUnifiedNeed reg routes xs p = some n) :
    proposeRepair reg routes xs p =
      some (replaceRepairField p (expectedPacket reg routes xs) (needField n)) :=
  congrArg (Option.map (fun need : UnifiedNeed ι κ α =>
    replaceRepairField p (expectedPacket reg routes xs) (needField need))) h

theorem proposal_some_witness {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : proposeRepair reg routes xs p = some q) :
    ∃ n, deriveUnifiedNeed reg routes xs p = some n ∧
      q = replaceRepairField p (expectedPacket reg routes xs) (needField n) := by
  cases hn : deriveUnifiedNeed reg routes xs p with
  | none =>
    unfold proposeRepair at h
    rw [hn] at h
    cases h
  | some n =>
    have he := proposal_of_need reg routes xs p n hn
    exact ⟨n,rfl,Option.some.inj (h.symm.trans he)⟩

theorem proposal_none_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) :
    proposeRepair reg routes xs p = none ↔ packetCheck reg routes xs p = true := by
  have hd := unified_need_none_iff reg routes xs p
  constructor
  · intro h
    cases hn : deriveUnifiedNeed reg routes xs p with
    | none => exact hd.mp hn
    | some n =>
      have he := proposal_of_need reg routes xs p n hn
      rw [h] at he
      cases he
  · intro h
    have hn := hd.mpr h
    exact congrArg (Option.map (fun need : UnifiedNeed ι κ α =>
      replaceRepairField p (expectedPacket reg routes xs) (needField need))) hn

theorem proposal_sound {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : proposeRepair reg routes xs p = some q) :
    RepairStep reg routes xs p q := by
  obtain ⟨n,hn,hq⟩ := proposal_some_witness reg routes xs p q h
  refine ⟨n,hn,?_,?_⟩
  · rw [hq,packet_mask_replace_field]
    exact mask_after_preserved (packetMask reg routes xs p) (needField n)
  · rw [hq,packet_mask_replace_field]
    exact mask_after_selected (packetMask reg routes xs p) (needField n)

theorem proposal_step_check {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : proposeRepair reg routes xs p = some q) :
    repairStepCheck reg routes xs p q = true :=
  (repair_step_check_iff reg routes xs p q).mpr (proposal_sound reg routes xs p q h)

theorem proposal_decreases {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : proposeRepair reg routes xs p = some q) :
    packetDefect reg routes xs q < packetDefect reg routes xs p :=
  repair_step_decreases reg routes xs p q (proposal_sound reg routes xs p q h)

theorem proposal_exists_if_rejected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (h : packetCheck reg routes xs p = false) :
    ∃ q, proposeRepair reg routes xs p = some q := by
  obtain ⟨n,hn⟩ := (unified_need_some_iff_rejected reg routes xs p).mpr h
  exact ⟨replaceRepairField p (expectedPacket reg routes xs) (needField n),
    proposal_of_need reg routes xs p n hn⟩

theorem proposal_obligation_satisfied {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (n : UnifiedNeed ι κ α)
    (hn : deriveUnifiedNeed reg routes xs p = some n)
    (hq : proposeRepair reg routes xs p = some q) :
    UnifiedNeedSatisfied n q := by
  have he : q = replaceRepairField p (expectedPacket reg routes xs) (needField n) :=
    Option.some.inj (hq.symm.trans (proposal_of_need reg routes xs p n hn))
  apply matched_field_satisfies_need reg routes xs p q n hn
  rw [he,packet_mask_replace_field]
  exact mask_after_selected (packetMask reg routes xs p) (needField n)

theorem proposal_not_repeated {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (n : UnifiedNeed ι κ α)
    (hn : deriveUnifiedNeed reg routes xs p = some n)
    (hq : proposeRepair reg routes xs p = some q) :
    deriveUnifiedNeed reg routes xs q ≠ some n :=
  satisfied_need_not_repeated reg routes xs q n
    (proposal_obligation_satisfied reg routes xs p q n hn hq)

theorem actual_proposal_decreases
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p q : Packet Nat (String × String) Nat)
    (h : proposeRepair reg KuuOSR77.actualRoutes xs p = some q) :
    packetDefect reg KuuOSR77.actualRoutes xs q <
      packetDefect reg KuuOSR77.actualRoutes xs p :=
  proposal_decreases reg KuuOSR77.actualRoutes xs p q h

end KuuOSR98
