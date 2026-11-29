import artifacts.«olean-r104».ContextGluingR104

/- R105 candidate. Exact target-relative fault inventory with source provenance.
Left, right and outside obligations remain distinct even on overlap.
No live repair, registration or action authority is inferred. -/
namespace KuuOSR105
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104
universe u v w

def emptyScope : RepairCoverage := ⟨false,false,false,false⟩

def ClearScope (m : RepairCoverage) : Prop :=
  m.rows = false ∧ m.pending = false ∧ m.endpoint = false ∧ m.cache = false

def scopeFaultMask (c : RepairCoverage) (m : MatchMask) : RepairCoverage :=
  ⟨c.rows && !m.rows,c.pending && !m.pending,c.endpoint && !m.endpoint,
    c.cache && !(m.ids && m.values)⟩

abbrev ContextFaultInventory := RepairCoverage × RepairCoverage × RepairCoverage

def emptyContextFaults : ContextFaultInventory :=
  (emptyScope,emptyScope,emptyScope)

def contextFaults {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) : ContextFaultInventory :=
  (scopeFaultMask c (packetMask reg routes xs a),
    scopeFaultMask d (packetMask reg routes xs b),
    scopeFaultMask (outsideCoverage c d) (packetMask reg routes xs p))

theorem fault_bit_set_iff (c m : Bool) :
    (c && !m) = true ↔ c = true ∧ m = false := by
  cases c <;> cases m <;> decide

theorem fault_bit_selected_iff {β : Type u} (target source : β) (c m : Bool)
    (h : m = true ↔ source = target) :
    (c && !m) = false ↔ (if c then source else target) = target := by
  cases c with
  | false => simp
  | true => simpa using h

theorem clear_scope_iff_empty (f : RepairCoverage) :
    ClearScope f ↔ f = emptyScope := by
  constructor
  · intro h
    rcases f with ⟨r,p,e,k⟩
    rcases h with ⟨hr,hp,he,hk⟩
    change r = false at hr
    change p = false at hp
    change e = false at he
    change k = false at hk
    subst r
    subst p
    subst e
    subst k
    rfl
  · intro h
    subst f
    exact ⟨rfl,rfl,rfl,rfl⟩

theorem scope_rows_fault_iff (c : RepairCoverage) (m : MatchMask) :
    (scopeFaultMask c m).rows = true ↔ c.rows = true ∧ m.rows = false :=
  fault_bit_set_iff c.rows m.rows

theorem scope_pending_fault_iff (c : RepairCoverage) (m : MatchMask) :
    (scopeFaultMask c m).pending = true ↔ c.pending = true ∧ m.pending = false :=
  fault_bit_set_iff c.pending m.pending

theorem scope_endpoint_fault_iff (c : RepairCoverage) (m : MatchMask) :
    (scopeFaultMask c m).endpoint = true ↔ c.endpoint = true ∧ m.endpoint = false :=
  fault_bit_set_iff c.endpoint m.endpoint

theorem scope_cache_fault_iff (c : RepairCoverage) (m : MatchMask) :
    (scopeFaultMask c m).cache = true ↔
      c.cache = true ∧ (m.ids = false ∨ m.values = false) := by
  change (c.cache && !(m.ids && m.values)) = true ↔ _
  rw [fault_bit_set_iff]
  cases m.ids <;> cases m.values <;> simp

theorem cache_match_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (s : Packet ι κ α) :
    ((packetMask reg routes xs s).ids && (packetMask reg routes xs s).values) = true ↔
      s.2.2.2 = (expectedPacket reg routes xs).2.2.2 := by
  simp only [packetMask,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · intro h
    exact cache_projections_injective s.2.2.2 (expectedPacket reg routes xs).2.2.2 h.1 h.2
  · intro h
    exact ⟨congrArg (fun z : RouteCache ι κ α => z.map Prod.fst) h,
      congrArg (fun z : RouteCache ι κ α => z.map Prod.snd) h⟩

theorem scope_faults_clear_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (s : Packet ι κ α) (c : RepairCoverage) :
    scopeFaultMask c (packetMask reg routes xs s) = emptyScope ↔
      AgreesOn (expectedPacket reg routes xs) s c := by
  have hr : (packetMask reg routes xs s).rows = true ↔ s.2.1 = (expectedPacket reg routes xs).2.1 := by
    simp only [packetMask,decide_eq_true_eq]
  have hp : (packetMask reg routes xs s).pending = true ↔ s.2.2.1 = (expectedPacket reg routes xs).2.2.1 := by
    simp only [packetMask,decide_eq_true_eq]
  have he : (packetMask reg routes xs s).endpoint = true ↔ s.1 = (expectedPacket reg routes xs).1 := by
    simp only [packetMask,decide_eq_true_eq]
  have hk := cache_match_iff reg routes xs s
  have brows := fault_bit_selected_iff (expectedPacket reg routes xs).2.1 s.2.1 c.rows
    (packetMask reg routes xs s).rows hr
  have bpending := fault_bit_selected_iff (expectedPacket reg routes xs).2.2.1 s.2.2.1 c.pending
    (packetMask reg routes xs s).pending hp
  have bendpoint := fault_bit_selected_iff (expectedPacket reg routes xs).1 s.1 c.endpoint
    (packetMask reg routes xs s).endpoint he
  have bcache := fault_bit_selected_iff (expectedPacket reg routes xs).2.2.2 s.2.2.2 c.cache
    ((packetMask reg routes xs s).ids && (packetMask reg routes xs s).values) hk
  rw [← clear_scope_iff_empty]
  constructor
  · intro h
    exact Prod.ext (bendpoint.mp h.2.2.1) (Prod.ext (brows.mp h.1)
      (Prod.ext (bpending.mp h.2.1) (bcache.mp h.2.2.2)))
  · intro h
    exact ⟨brows.mpr (congrArg (fun q : Packet ι κ α => q.2.1) h),
      bpending.mpr (congrArg (fun q : Packet ι κ α => q.2.2.1) h),
      bendpoint.mpr (congrArg (fun q : Packet ι κ α => q.1) h),
      bcache.mpr (congrArg (fun q : Packet ι κ α => q.2.2.2) h)⟩

theorem context_faults_empty_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    contextFaults reg routes xs p a b c d = emptyContextFaults ↔ ContextCoherent reg routes xs p a b c d := by
  constructor
  · intro h
    exact ⟨(scope_faults_clear_iff reg routes xs a c).mp
        (congrArg (fun z : ContextFaultInventory => z.1) h),
      (scope_faults_clear_iff reg routes xs b d).mp
        (congrArg (fun z : ContextFaultInventory => z.2.1) h),
      (scope_faults_clear_iff reg routes xs p (outsideCoverage c d)).mp
        (congrArg (fun z : ContextFaultInventory => z.2.2) h)⟩
  · intro h
    exact Prod.ext ((scope_faults_clear_iff reg routes xs a c).mpr h.1)
      (Prod.ext ((scope_faults_clear_iff reg routes xs b d).mpr h.2.1)
        ((scope_faults_clear_iff reg routes xs p (outsideCoverage c d)).mpr h.2.2))

theorem accepted_glue_iff_no_faults {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (∃! q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) ↔
      contextFaults reg routes xs p a b c d = emptyContextFaults :=
  (accepted_gluing_unique_iff reg routes xs p a b c d).trans
    (context_faults_empty_iff reg routes xs p a b c d).symm

theorem nonempty_faults_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : contextFaults reg routes xs p a b c d ≠ emptyContextFaults) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  fun e => h ((context_faults_empty_iff reg routes xs p a b c d).mpr
    ((accepted_gluing_exists_iff reg routes xs p a b c d).mp e))

theorem left_fault_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : (contextFaults reg routes xs p a b c d).1 ≠ emptyScope) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  left_obstruction_nogo reg routes xs p a b c d
    (fun ha => h ((scope_faults_clear_iff reg routes xs a c).mpr ha))

theorem right_fault_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : (contextFaults reg routes xs p a b c d).2.1 ≠ emptyScope) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  right_obstruction_nogo reg routes xs p a b c d
    (fun ha => h ((scope_faults_clear_iff reg routes xs b d).mpr ha))

theorem outside_fault_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : (contextFaults reg routes xs p a b c d).2.2 ≠ emptyScope) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  outside_obstruction_nogo reg routes xs p a b c d
    (fun ha => h ((scope_faults_clear_iff reg routes xs p (outsideCoverage c d)).mpr ha))

theorem actual_context_faults_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) :
    (∃! q : Packet Nat (String × String) Nat,
      GluingSpec p a b c d q ∧ packetCheck reg KuuOSR77.actualRoutes xs q = true) ↔
      contextFaults reg KuuOSR77.actualRoutes xs p a b c d = emptyContextFaults :=
  accepted_glue_iff_no_faults reg KuuOSR77.actualRoutes xs p a b c d

end KuuOSR105
