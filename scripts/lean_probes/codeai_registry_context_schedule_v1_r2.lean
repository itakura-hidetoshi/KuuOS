import artifacts.«olean-r106».ContextRepairR106

/- R107 candidate. Finite lists of single-block target replacements for three
separate source copies; the cache has one representative field, ids.
The lower bound is for this fixed target, scope and unit-step family only.
No live edits, global runtime claim or action authority. -/
namespace KuuOSR107
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106
universe u v w

def unitCount (b : Bool) : Nat := if b then 1 else 0

def scopeCount (f : RepairCoverage) : Nat :=
  unitCount f.rows + unitCount f.pending + unitCount f.endpoint + unitCount f.cache

def inventoryCount (f : ContextFaultInventory) : Nat :=
  scopeCount f.1 + scopeCount f.2.1 + scopeCount f.2.2

def scopeSchedule (f : RepairCoverage) : List RepairField :=
  (if f.rows then [.rows] else []) ++
  (if f.pending then [.pending] else []) ++
  (if f.endpoint then [.endpoint] else []) ++
  (if f.cache then [.ids] else [])

abbrev ContextSchedule := List RepairField × List RepairField × List RepairField

def scheduleCoverage (s : ContextSchedule) : ContextFaultInventory :=
  (coverageOf s.1,coverageOf s.2.1,coverageOf s.2.2)

def scheduleLength (s : ContextSchedule) : Nat :=
  s.1.length + s.2.1.length + s.2.2.length

def leastSchedule (f : ContextFaultInventory) : ContextSchedule :=
  (scopeSchedule f.1,scopeSchedule f.2.1,scopeSchedule f.2.2)

def runSchedules {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (s : ContextSchedule) :
    Packet ι κ α × Packet ι κ α × Packet ι κ α :=
  (applyRepairFields target s.1 a,applyRepairFields target s.2.1 b,
    applyRepairFields target s.2.2 p)

def ScheduleAccepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule) : Prop :=
  let q := runSchedules (expectedPacket reg routes xs) p a b s
  ∃! x : Packet ι κ α, GluingSpec q.2.2 q.1 q.2.1 c d x ∧ packetCheck reg routes xs x = true

def scopeUnitActive (f : RepairCoverage) : RepairField → Bool
  | .rows => f.rows
  | .pending => f.pending
  | .endpoint => f.endpoint
  | .ids => f.cache
  | .values => f.cache

theorem scope_schedule_coverage (f : RepairCoverage) :
    coverageOf (scopeSchedule f) = f := by
  rcases f with ⟨r,p,e,k⟩
  cases r <;> cases p <;> cases e <;> cases k <;> rfl

theorem scope_schedule_length (f : RepairCoverage) :
    (scopeSchedule f).length = scopeCount f := by
  rcases f with ⟨r,p,e,k⟩
  cases r <;> cases p <;> cases e <;> cases k <;> rfl

theorem least_schedule_coverage (f : ContextFaultInventory) :
    scheduleCoverage (leastSchedule f) = f := by
  exact Prod.ext (scope_schedule_coverage f.1)
    (Prod.ext (scope_schedule_coverage f.2.1) (scope_schedule_coverage f.2.2))

theorem least_schedule_length (f : ContextFaultInventory) :
    scheduleLength (leastSchedule f) = inventoryCount f := by
  simp only [scheduleLength,leastSchedule,inventoryCount,scope_schedule_length]

theorem unit_count_mono (a b : Bool) (h : a = true → b = true) :
    unitCount a ≤ unitCount b := by
  cases a <;> cases b
  · decide
  · decide
  · cases h rfl
  · decide

theorem scope_count_mono (f k : RepairCoverage) (h : ScopeIncludes f k) :
    scopeCount f ≤ scopeCount k := by
  have hr := unit_count_mono f.rows k.rows h.1
  have hp := unit_count_mono f.pending k.pending h.2.1
  have he := unit_count_mono f.endpoint k.endpoint h.2.2.1
  have hk := unit_count_mono f.cache k.cache h.2.2.2
  unfold scopeCount
  omega

theorem inventory_count_mono (f k : ContextFaultInventory) (h : InventoryIncludes f k) :
    inventoryCount f ≤ inventoryCount k := by
  have hl := scope_count_mono f.1 k.1 h.1
  have hr := scope_count_mono f.2.1 k.2.1 h.2.1
  have ho := scope_count_mono f.2.2 k.2.2 h.2.2
  unfold inventoryCount
  omega

theorem cover_field_count_le (f : RepairCoverage) (u : RepairField) :
    scopeCount (coverField f u) ≤ scopeCount f + 1 := by
  rcases f with ⟨r,p,e,k⟩
  cases u <;> cases r <;> cases p <;> cases e <;> cases k <;> decide

theorem coverage_count_le_length (fs : List RepairField) :
    scopeCount (coverageOf fs) ≤ fs.length := by
  induction fs with
  | nil => decide
  | cons u us ih =>
    have h := cover_field_count_le (coverageOf us) u
    change scopeCount (coverField (coverageOf us) u) ≤ us.length + 1
    omega

theorem schedule_coverage_count_le_length (s : ContextSchedule) :
    inventoryCount (scheduleCoverage s) ≤ scheduleLength s := by
  have hl := coverage_count_le_length s.1
  have hr := coverage_count_le_length s.2.1
  have ho := coverage_count_le_length s.2.2
  change scopeCount (coverageOf s.1) + scopeCount (coverageOf s.2.1) +
    scopeCount (coverageOf s.2.2) ≤ s.1.length + s.2.1.length + s.2.2.length
  exact Nat.add_le_add (Nat.add_le_add hl hr) ho

theorem active_unit_residual_count (f : RepairCoverage) (u : RepairField) :
    scopeUnitActive f u = true →
      scopeCount (subtractScope f (coverageOf [u])) + 1 = scopeCount f := by
  rcases f with ⟨r,p,e,k⟩
  cases u <;> cases r <;> cases p <;> cases e <;> cases k <;> decide

theorem run_schedules_exact {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (s : ContextSchedule) :
    runSchedules target p a b s = repairSources target p a b (scheduleCoverage s) := by
  exact Prod.ext (apply_fields_exact target s.1 a)
    (Prod.ext (apply_fields_exact target s.2.1 b) (apply_fields_exact target s.2.2 p))

theorem schedule_residual_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule) :
    let q := runSchedules (expectedPacket reg routes xs) p a b s
    contextFaults reg routes xs q.2.2 q.1 q.2.1 c d =
      residualInventory (contextFaults reg routes xs p a b c d) (scheduleCoverage s) := by
  rw [run_schedules_exact]
  exact context_faults_after_repair reg routes xs p a b c d (scheduleCoverage s)

theorem schedule_accepted_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule) :
    ScheduleAccepted reg routes xs p a b c d s ↔ InventoryIncludes (contextFaults reg routes xs p a b c d) (scheduleCoverage s) := by
  unfold ScheduleAccepted
  rw [run_schedules_exact]
  exact repair_accepted_iff reg routes xs p a b c d (scheduleCoverage s)

theorem least_schedule_accepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    ScheduleAccepted reg routes xs p a b c d (leastSchedule (contextFaults reg routes xs p a b c d)) := by
  rw [schedule_accepted_iff,least_schedule_coverage]
  exact inventory_includes_self _

theorem successful_schedule_length_lower_bound {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule)
    (h : ScheduleAccepted reg routes xs p a b c d s) :
    inventoryCount (contextFaults reg routes xs p a b c d) ≤ scheduleLength s := by
  have hi := (schedule_accepted_iff reg routes xs p a b c d s).mp h
  exact (inventory_count_mono _ _ hi).trans (schedule_coverage_count_le_length s)

theorem least_schedule_shortest {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule)
    (h : ScheduleAccepted reg routes xs p a b c d s) :
    scheduleLength (leastSchedule (contextFaults reg routes xs p a b c d)) ≤ scheduleLength s := by
  rw [least_schedule_length]
  exact successful_schedule_length_lower_bound reg routes xs p a b c d s h

theorem short_schedule_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (s : ContextSchedule)
    (h : scheduleLength s < inventoryCount (contextFaults reg routes xs p a b c d)) :
    ¬ ScheduleAccepted reg routes xs p a b c d s :=
  fun hs => (Nat.not_le_of_lt h) (successful_schedule_length_lower_bound reg routes xs p a b c d s hs)

theorem fault_block_count_bound (c d a b p : Bool) :
    unitCount (c && !a) + unitCount (d && !b) +
      unitCount (!(c || d) && !p) ≤ 2 := by
  cases c <;> cases d <;> cases a <;> cases b <;> cases p <;> decide

theorem context_fault_count_le_eight {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    inventoryCount (contextFaults reg routes xs p a b c d) ≤ 8 := by
  let ma := packetMask reg routes xs a
  let mb := packetMask reg routes xs b
  let mp := packetMask reg routes xs p
  have hr := fault_block_count_bound c.rows d.rows ma.rows mb.rows mp.rows
  have hp := fault_block_count_bound c.pending d.pending ma.pending mb.pending mp.pending
  have he := fault_block_count_bound c.endpoint d.endpoint ma.endpoint mb.endpoint mp.endpoint
  have hk := fault_block_count_bound c.cache d.cache (ma.ids && ma.values)
    (mb.ids && mb.values) (mp.ids && mp.values)
  change inventoryCount (scopeFaultMask c ma,scopeFaultMask d mb,
    scopeFaultMask (outsideCoverage c d) mp) ≤ 8
  simp only [inventoryCount,scopeCount,scopeFaultMask,outsideCoverage]
  omega

theorem least_schedule_le_eight {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    scheduleLength (leastSchedule (contextFaults reg routes xs p a b c d)) ≤ 8 := by
  rw [least_schedule_length]
  exact context_fault_count_le_eight reg routes xs p a b c d

theorem actual_least_schedule_accepted
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) :
    ScheduleAccepted reg KuuOSR77.actualRoutes xs p a b c d
      (leastSchedule (contextFaults reg KuuOSR77.actualRoutes xs p a b c d)) :=
  least_schedule_accepted reg KuuOSR77.actualRoutes xs p a b c d

end KuuOSR107
