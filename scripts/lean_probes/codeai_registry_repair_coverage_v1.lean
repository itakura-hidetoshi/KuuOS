import artifacts.«olean-r100».ExactRepairCountR100

/- R101 candidate, UNVERIFIED. Pure replacements from ONE fixed reference.
Schedules with identical four-block coverage have identical endpoints,
including repeated fields and the two cache aliases. This does not assert
that arbitrary orders are eligible diagnostic RepairSteps or that different
reference contexts glue. No live edits, authority or runtime-cost claim. -/
namespace KuuOSR101
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100
universe u v w

structure RepairCoverage where
  rows : Bool
  pending : Bool
  endpoint : Bool
  cache : Bool
  deriving DecidableEq

def coverField (c : RepairCoverage) : RepairField → RepairCoverage
  | .rows => {c with rows := true}
  | .pending => {c with pending := true}
  | .endpoint => {c with endpoint := true}
  | .ids => {c with cache := true}
  | .values => {c with cache := true}

def mergeCoverage (a b : RepairCoverage) : RepairCoverage :=
  ⟨a.rows || b.rows,a.pending || b.pending,a.endpoint || b.endpoint,a.cache || b.cache⟩

def coverageOf : List RepairField → RepairCoverage
  | [] => ⟨false,false,false,false⟩
  | f :: fs => coverField (coverageOf fs) f

def selectRepairBlocks {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (c : RepairCoverage) : Packet ι κ α :=
  (if c.endpoint then reference.1 else p.1,
    if c.rows then reference.2.1 else p.2.1,
    if c.pending then reference.2.2.1 else p.2.2.1,
    if c.cache then reference.2.2.2 else p.2.2.2)

def applyRepairFields {ι : Type w} {κ : Type v} {α : Type u}
    (reference : Packet ι κ α) : List RepairField → Packet ι κ α → Packet ι κ α
  | [], p => p
  | f :: fs, p => applyRepairFields reference fs (replaceRepairField p reference f)

theorem replace_fields_commute {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (f g : RepairField) :
    replaceRepairField (replaceRepairField p reference f) reference g =
      replaceRepairField (replaceRepairField p reference g) reference f := by
  cases f <;> cases g <;> rfl

theorem cache_replacement_alias {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) :
    replaceRepairField p reference .ids = replaceRepairField p reference .values := rfl

theorem merge_coverage_commute (a b : RepairCoverage) :
    mergeCoverage a b = mergeCoverage b a := by
  simp [mergeCoverage,Bool.or_comm]

theorem merge_cover_left (a b : RepairCoverage) (f : RepairField) :
    mergeCoverage (coverField a f) b = coverField (mergeCoverage a b) f := by
  cases f <;> rfl

theorem coverage_append (fs gs : List RepairField) :
    coverageOf (fs ++ gs) = mergeCoverage (coverageOf fs) (coverageOf gs) := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    change coverField (coverageOf (fs ++ gs)) f =
      mergeCoverage (coverField (coverageOf fs) f) (coverageOf gs)
    exact (congrArg (fun c => coverField c f) ih).trans
      (merge_cover_left (coverageOf fs) (coverageOf gs) f).symm

theorem select_after_replace {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (c : RepairCoverage) (f : RepairField) :
    selectRepairBlocks (replaceRepairField p reference f) reference c =
      selectRepairBlocks p reference (coverField c f) := by
  cases f <;> simp [selectRepairBlocks,replaceRepairField,coverField]

theorem apply_fields_exact {ι : Type w} {κ : Type v} {α : Type u}
    (reference : Packet ι κ α) (fs : List RepairField) (p : Packet ι κ α) :
    applyRepairFields reference fs p = selectRepairBlocks p reference (coverageOf fs) := by
  induction fs generalizing p with
  | nil => rfl
  | cons f fs ih =>
    change applyRepairFields reference fs (replaceRepairField p reference f) =
      selectRepairBlocks p reference (coverField (coverageOf fs) f)
    exact (ih (replaceRepairField p reference f)).trans
      (select_after_replace p reference (coverageOf fs) f)

theorem apply_fields_append {ι : Type w} {κ : Type v} {α : Type u}
    (reference : Packet ι κ α) (fs gs : List RepairField) (p : Packet ι κ α) :
    applyRepairFields reference (fs ++ gs) p =
      applyRepairFields reference gs (applyRepairFields reference fs p) := by
  induction fs generalizing p with
  | nil => rfl
  | cons f fs ih => exact ih (replaceRepairField p reference f)

theorem apply_fields_same_coverage {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (fs gs : List RepairField)
    (h : coverageOf fs = coverageOf gs) :
    applyRepairFields reference fs p = applyRepairFields reference gs p :=
  (apply_fields_exact reference fs p).trans
    ((congrArg (selectRepairBlocks p reference) h).trans (apply_fields_exact reference gs p).symm)

theorem apply_batches_commute {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (fs gs : List RepairField) :
    applyRepairFields reference gs (applyRepairFields reference fs p) =
      applyRepairFields reference fs (applyRepairFields reference gs p) := by
  have h : coverageOf (fs ++ gs) = coverageOf (gs ++ fs) :=
    (coverage_append fs gs).trans ((merge_coverage_commute (coverageOf fs) (coverageOf gs)).trans
      (coverage_append gs fs).symm)
  exact (apply_fields_append reference fs gs p).symm.trans
    ((apply_fields_same_coverage p reference (fs ++ gs) (gs ++ fs) h).trans
      (apply_fields_append reference gs fs p))

theorem full_coverage_reference {ι : Type w} {κ : Type v} {α : Type u}
    (p reference : Packet ι κ α) (fs : List RepairField)
    (h : coverageOf fs = ⟨true,true,true,true⟩) :
    applyRepairFields reference fs p = reference :=
  (apply_fields_exact reference fs p).trans (congrArg (selectRepairBlocks p reference) h)

def coverageMask (c : RepairCoverage) (m : MatchMask) : MatchMask :=
  ⟨c.rows || m.rows,c.pending || m.pending,c.endpoint || m.endpoint,
    c.cache || m.ids,c.cache || m.values⟩

def CoversDefects (c : RepairCoverage) (m : MatchMask) : Prop :=
  (c.rows || m.rows) = true ∧ (c.pending || m.pending) = true ∧
    (c.endpoint || m.endpoint) = true ∧ (c.cache || (m.ids && m.values)) = true

theorem coverage_mask_complete_iff (c : RepairCoverage) (m : MatchMask) :
    MaskComplete (coverageMask c m) ↔ CoversDefects c m := by
  rcases c with ⟨r,p,e,b⟩
  cases b <;> simp [MaskComplete,coverageMask,CoversDefects,Bool.and_eq_true]

theorem packet_mask_select_coverage {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (c : RepairCoverage) :
    packetMask reg routes xs (selectRepairBlocks p (expectedPacket reg routes xs) c) =
      coverageMask c (packetMask reg routes xs p) := by
  rcases c with ⟨r,pn,e,b⟩
  cases r <;> cases pn <;> cases e <;> cases b <;>
    simp [packetMask,selectRepairBlocks,coverageMask]

theorem schedule_accept_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (fs : List RepairField) :
    packetCheck reg routes xs (applyRepairFields (expectedPacket reg routes xs) fs p) = true ↔
      CoversDefects (coverageOf fs) (packetMask reg routes xs p) := by
  calc
    _ ↔ MaskComplete (packetMask reg routes xs
        (applyRepairFields (expectedPacket reg routes xs) fs p)) :=
      (mask_complete_iff_packet_check reg routes xs _).symm
    _ ↔ MaskComplete (coverageMask (coverageOf fs) (packetMask reg routes xs p)) := by
      rw [apply_fields_exact,packet_mask_select_coverage]
    _ ↔ _ := coverage_mask_complete_iff (coverageOf fs) (packetMask reg routes xs p)

theorem actual_schedule_accept_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p : Packet Nat (String × String) Nat) (fs : List RepairField) :
    packetCheck reg KuuOSR77.actualRoutes xs
      (applyRepairFields (expectedPacket reg KuuOSR77.actualRoutes xs) fs p) = true ↔
      CoversDefects (coverageOf fs) (packetMask reg KuuOSR77.actualRoutes xs p) :=
  schedule_accept_iff reg KuuOSR77.actualRoutes xs p fs

end KuuOSR101
