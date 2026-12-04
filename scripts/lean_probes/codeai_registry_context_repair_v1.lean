import artifacts.«olean-r105».ContextFaultsR105

/- R106 candidate. Target-replacement repairs on separate source copies.
The target context, left/right scopes, outside scope, and four blocks are fixed.
Least means componentwise inclusion among these source-labelled replacement masks.
Original records are not mutated, and theorems imply no action authority. -/
namespace KuuOSR106
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105
universe u v w

def subtractScope (f k : RepairCoverage) : RepairCoverage :=
  ⟨f.rows && !k.rows,f.pending && !k.pending,f.endpoint && !k.endpoint,
    f.cache && !k.cache⟩

def ScopeIncludes (f k : RepairCoverage) : Prop :=
  (f.rows = true → k.rows = true) ∧
  (f.pending = true → k.pending = true) ∧
  (f.endpoint = true → k.endpoint = true) ∧
  (f.cache = true → k.cache = true)

def residualInventory (f k : ContextFaultInventory) : ContextFaultInventory :=
  (subtractScope f.1 k.1,subtractScope f.2.1 k.2.1,subtractScope f.2.2 k.2.2)

def InventoryIncludes (f k : ContextFaultInventory) : Prop :=
  ScopeIncludes f.1 k.1 ∧ ScopeIncludes f.2.1 k.2.1 ∧ ScopeIncludes f.2.2 k.2.2

def repairSources {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (k : ContextFaultInventory) :
    Packet ι κ α × Packet ι κ α × Packet ι κ α :=
  (selectRepairBlocks a target k.1,selectRepairBlocks b target k.2.1,
    selectRepairBlocks p target k.2.2)

def AcceptedAfterRepair {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (k : ContextFaultInventory) : Prop :=
  let s := repairSources (expectedPacket reg routes xs) p a b k
  ∃! q : Packet ι κ α, GluingSpec s.2.2 s.1 s.2.1 c d q ∧ packetCheck reg routes xs q = true

theorem residual_bit_clear_iff (f k : Bool) :
    (f && !k) = false ↔ (f = true → k = true) := by
  cases f <;> cases k <;> decide

theorem scope_residual_empty_iff (f k : RepairCoverage) :
    subtractScope f k = emptyScope ↔ ScopeIncludes f k := by
  rw [← clear_scope_iff_empty]
  constructor
  · intro h
    exact ⟨(residual_bit_clear_iff f.rows k.rows).mp h.1,
      (residual_bit_clear_iff f.pending k.pending).mp h.2.1,
      (residual_bit_clear_iff f.endpoint k.endpoint).mp h.2.2.1,
      (residual_bit_clear_iff f.cache k.cache).mp h.2.2.2⟩
  · intro h
    exact ⟨(residual_bit_clear_iff f.rows k.rows).mpr h.1,
      (residual_bit_clear_iff f.pending k.pending).mpr h.2.1,
      (residual_bit_clear_iff f.endpoint k.endpoint).mpr h.2.2.1,
      (residual_bit_clear_iff f.cache k.cache).mpr h.2.2.2⟩

theorem residual_inventory_empty_iff (f k : ContextFaultInventory) :
    residualInventory f k = emptyContextFaults ↔ InventoryIncludes f k := by
  constructor
  · intro h
    exact ⟨(scope_residual_empty_iff f.1 k.1).mp (congrArg (fun x : ContextFaultInventory => x.1) h),
      (scope_residual_empty_iff f.2.1 k.2.1).mp (congrArg (fun x : ContextFaultInventory => x.2.1) h),
      (scope_residual_empty_iff f.2.2 k.2.2).mp (congrArg (fun x : ContextFaultInventory => x.2.2) h)⟩
  · intro h
    exact Prod.ext ((scope_residual_empty_iff f.1 k.1).mpr h.1)
      (Prod.ext ((scope_residual_empty_iff f.2.1 k.2.1).mpr h.2.1)
        ((scope_residual_empty_iff f.2.2 k.2.2).mpr h.2.2))

theorem fault_after_bit (c m k : Bool) :
    (c && !(k || m)) = ((c && !m) && !k) := by
  cases c <;> cases m <;> cases k <;> decide

theorem cache_fault_after_bit (c i v k : Bool) :
    (c && !((k || i) && (k || v))) = ((c && !(i && v)) && !k) := by
  cases c <;> cases i <;> cases v <;> cases k <;> decide

theorem scope_faults_after_mask (c k : RepairCoverage) (m : MatchMask) :
    scopeFaultMask c (coverageMask k m) = subtractScope (scopeFaultMask c m) k := by
  simp only [scopeFaultMask,coverageMask,subtractScope,fault_after_bit,cache_fault_after_bit]

theorem scope_faults_after_repair {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (s : Packet ι κ α) (c k : RepairCoverage) :
    scopeFaultMask c (packetMask reg routes xs (selectRepairBlocks s (expectedPacket reg routes xs) k)) =
      subtractScope (scopeFaultMask c (packetMask reg routes xs s)) k := by
  rw [packet_mask_select_coverage,scope_faults_after_mask]

theorem context_faults_after_repair {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (k : ContextFaultInventory) :
    let s := repairSources (expectedPacket reg routes xs) p a b k
    contextFaults reg routes xs s.2.2 s.1 s.2.1 c d =
      residualInventory (contextFaults reg routes xs p a b c d) k := by
  exact Prod.ext (scope_faults_after_repair reg routes xs a c k.1)
    (Prod.ext (scope_faults_after_repair reg routes xs b d k.2.1)
      (scope_faults_after_repair reg routes xs p (outsideCoverage c d) k.2.2))

theorem repair_accepted_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (k : ContextFaultInventory) :
    AcceptedAfterRepair reg routes xs p a b c d k ↔ InventoryIncludes (contextFaults reg routes xs p a b c d) k := by
  unfold AcceptedAfterRepair
  rw [accepted_glue_iff_no_faults]
  rw [context_faults_after_repair]
  exact residual_inventory_empty_iff _ _

theorem scope_includes_self (f : RepairCoverage) : ScopeIncludes f f :=
  ⟨fun h => h,fun h => h,fun h => h,fun h => h⟩

theorem inventory_includes_self (f : ContextFaultInventory) : InventoryIncludes f f :=
  ⟨scope_includes_self f.1,scope_includes_self f.2.1,scope_includes_self f.2.2⟩

theorem least_repair_sufficient {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    AcceptedAfterRepair reg routes xs p a b c d (contextFaults reg routes xs p a b c d) :=
  (repair_accepted_iff reg routes xs p a b c d _).mpr (inventory_includes_self _)

theorem successful_plan_contains_faults {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (k : ContextFaultInventory)
    (h : AcceptedAfterRepair reg routes xs p a b c d k) :
    InventoryIncludes (contextFaults reg routes xs p a b c d) k :=
  (repair_accepted_iff reg routes xs p a b c d k).mp h

theorem missing_fault_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (k : ContextFaultInventory)
    (h : ¬ InventoryIncludes (contextFaults reg routes xs p a b c d) k) :
    ¬ AcceptedAfterRepair reg routes xs p a b c d k :=
  fun h' => h ((successful_plan_contains_faults reg routes xs p a b c d k h'))

theorem empty_repair_preserves_sources {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) :
    repairSources target p a b emptyContextFaults = (a,b,p) := rfl

theorem actual_least_repair_sufficient
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) :
    AcceptedAfterRepair reg KuuOSR77.actualRoutes xs p a b c d
      (contextFaults reg KuuOSR77.actualRoutes xs p a b c d) :=
  least_repair_sufficient reg KuuOSR77.actualRoutes xs p a b c d

end KuuOSR106
