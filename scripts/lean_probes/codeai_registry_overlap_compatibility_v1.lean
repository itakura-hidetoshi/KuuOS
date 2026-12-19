import artifacts.«olean-r101».RepairCoverageR101

/- R102 candidate. Pure two-reference endpoint exchange only.
No diagnostic eligibility, global validity or authority is inferred. -/
namespace KuuOSR102
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101
universe u v w

def OverlapCompatible {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (c d : RepairCoverage) : Prop :=
  ((c.rows = true ∧ d.rows = true) → a.2.1 = b.2.1) ∧
  ((c.pending = true ∧ d.pending = true) → a.2.2.1 = b.2.2.1) ∧
  ((c.endpoint = true ∧ d.endpoint = true) → a.1 = b.1) ∧
  ((c.cache = true ∧ d.cache = true) → a.2.2.2 = b.2.2.2)

def ProjectedOverlap {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (c d : RepairCoverage) : Prop :=
  ((c.rows = true ∧ d.rows = true) → a.2.1 = b.2.1) ∧
  ((c.pending = true ∧ d.pending = true) → a.2.2.1 = b.2.2.1) ∧
  ((c.endpoint = true ∧ d.endpoint = true) → a.1 = b.1) ∧
  ((c.cache = true ∧ d.cache = true) →
    a.2.2.2.map Prod.fst = b.2.2.2.map Prod.fst ∧
    a.2.2.2.map Prod.snd = b.2.2.2.map Prod.snd)

def DisjointCoverage (c d : RepairCoverage) : Prop :=
  ¬ (c.rows = true ∧ d.rows = true) ∧
  ¬ (c.pending = true ∧ d.pending = true) ∧
  ¬ (c.endpoint = true ∧ d.endpoint = true) ∧
  ¬ (c.cache = true ∧ d.cache = true)

theorem block_exchange_iff {β : Type u} (p a b : β) (c d : Bool) :
    (if d then b else if c then a else p) =
      (if c then a else if d then b else p) ↔
    ((c = true ∧ d = true) → a = b) := by
  cases c <;> cases d
  · simp
  · simp
  · simp
  · exact ⟨fun h _ => h.symm,fun h => (h ⟨rfl,rfl⟩).symm⟩

theorem overlap_same_reference {ι : Type w} {κ : Type v} {α : Type u}
    (a : Packet ι κ α) (c d : RepairCoverage) : OverlapCompatible a a c d :=
  ⟨fun _ => rfl,fun _ => rfl,fun _ => rfl,fun _ => rfl⟩

theorem overlap_symm {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) : OverlapCompatible b a d c :=
  ⟨fun x => (h.1 ⟨x.2,x.1⟩).symm,
    fun x => (h.2.1 ⟨x.2,x.1⟩).symm,
    fun x => (h.2.2.1 ⟨x.2,x.1⟩).symm,
    fun x => (h.2.2.2 ⟨x.2,x.1⟩).symm⟩

theorem overlap_empty_left {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (d : RepairCoverage) :
    OverlapCompatible a b ⟨false,false,false,false⟩ d := by
  simp [OverlapCompatible]

theorem overlap_disjoint {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (c d : RepairCoverage)
    (h : DisjointCoverage c d) : OverlapCompatible a b c d :=
  ⟨fun x => (h.1 x).elim,
    fun x => (h.2.1 x).elim,
    fun x => (h.2.2.1 x).elim,
    fun x => (h.2.2.2 x).elim⟩

theorem projected_overlap_iff {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) (c d : RepairCoverage) :
    ProjectedOverlap a b c d ↔ OverlapCompatible a b c d := by
  constructor
  · intro h
    refine ⟨h.1,h.2.1,h.2.2.1,?_⟩
    intro x
    exact cache_projections_injective a.2.2.2 b.2.2.2 (h.2.2.2 x).1 (h.2.2.2 x).2
  · intro h
    refine ⟨h.1,h.2.1,h.2.2.1,?_⟩
    intro x
    have e := h.2.2.2 x
    exact ⟨congrArg (fun z : RouteCache ι κ α => z.map Prod.fst) e,
      congrArg (fun z : RouteCache ι κ α => z.map Prod.snd) e⟩

theorem select_commute_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    selectRepairBlocks (selectRepairBlocks p a c) b d =
      selectRepairBlocks (selectRepairBlocks p b d) a c ↔
    OverlapCompatible a b c d := by
  constructor
  · intro h
    exact ⟨(block_exchange_iff p.2.1 a.2.1 b.2.1 c.rows d.rows).mp
        (congrArg (fun q : Packet ι κ α => q.2.1) h),
      (block_exchange_iff p.2.2.1 a.2.2.1 b.2.2.1 c.pending d.pending).mp
        (congrArg (fun q : Packet ι κ α => q.2.2.1) h),
      (block_exchange_iff p.1 a.1 b.1 c.endpoint d.endpoint).mp
        (congrArg (fun q : Packet ι κ α => q.1) h),
      (block_exchange_iff p.2.2.2 a.2.2.2 b.2.2.2 c.cache d.cache).mp
        (congrArg (fun q : Packet ι κ α => q.2.2.2) h)⟩
  · intro h
    have hrows := (block_exchange_iff p.2.1 a.2.1 b.2.1 c.rows d.rows).mpr h.1
    have hpending := (block_exchange_iff p.2.2.1 a.2.2.1 b.2.2.1 c.pending d.pending).mpr h.2.1
    have hendpoint := (block_exchange_iff p.1 a.1 b.1 c.endpoint d.endpoint).mpr h.2.2.1
    have hcache := (block_exchange_iff p.2.2.2 a.2.2.2 b.2.2.2 c.cache d.cache).mpr h.2.2.2
    exact Prod.ext hendpoint (Prod.ext hrows (Prod.ext hpending hcache))

theorem select_commute_nogo {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ OverlapCompatible a b c d) :
    selectRepairBlocks (selectRepairBlocks p a c) b d ≠
      selectRepairBlocks (selectRepairBlocks p b d) a c :=
  fun e => h ((select_commute_iff p a b c d).mp e)

theorem apply_batches_commute_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (fs gs : List RepairField) :
    applyRepairFields b gs (applyRepairFields a fs p) =
      applyRepairFields a fs (applyRepairFields b gs p) ↔
    OverlapCompatible a b (coverageOf fs) (coverageOf gs) := by
  simpa only [apply_fields_exact] using
    (select_commute_iff p a b (coverageOf fs) (coverageOf gs))

theorem apply_batches_nogo {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (fs gs : List RepairField)
    (h : ¬ OverlapCompatible a b (coverageOf fs) (coverageOf gs)) :
    applyRepairFields b gs (applyRepairFields a fs p) ≠
      applyRepairFields a fs (applyRepairFields b gs p) :=
  fun e => h ((apply_batches_commute_iff p a b fs gs).mp e)

theorem cache_alias_commute_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) :
    applyRepairFields b [.values] (applyRepairFields a [.ids] p) =
      applyRepairFields a [.ids] (applyRepairFields b [.values] p) ↔
    a.2.2.2 = b.2.2.2 := by
  simpa [coverageOf,coverField,OverlapCompatible] using
    (apply_batches_commute_iff p a b [.ids] [.values])

theorem base_independent_commutation {ι : Type w} {κ : Type v} {α : Type u}
    (p q a b : Packet ι κ α) (fs gs : List RepairField) :
    (applyRepairFields b gs (applyRepairFields a fs p) =
      applyRepairFields a fs (applyRepairFields b gs p)) ↔
    (applyRepairFields b gs (applyRepairFields a fs q) =
      applyRepairFields a fs (applyRepairFields b gs q)) :=
  (apply_batches_commute_iff p a b fs gs).trans
    (apply_batches_commute_iff q a b fs gs).symm

theorem overlap_full_iff {ι : Type w} {κ : Type v} {α : Type u}
    (a b : Packet ι κ α) :
    OverlapCompatible a b ⟨true,true,true,true⟩ ⟨true,true,true,true⟩ ↔ a = b := by
  constructor
  · intro h
    exact Prod.ext (h.2.2.1 ⟨rfl,rfl⟩)
      (Prod.ext (h.1 ⟨rfl,rfl⟩) (Prod.ext (h.2.1 ⟨rfl,rfl⟩) (h.2.2.2 ⟨rfl,rfl⟩)))
  · intro h
    subst b
    exact overlap_same_reference a _ _

theorem actual_batches_commute_iff
    (regA regB : Registry (String × String) Nat)
    (xs ys : List (Batch (String × String) Nat))
    (p : Packet Nat (String × String) Nat) (fs gs : List RepairField) :
    let a := expectedPacket regA KuuOSR77.actualRoutes xs
    let b := expectedPacket regB KuuOSR77.actualRoutes ys
    applyRepairFields b gs (applyRepairFields a fs p) =
      applyRepairFields a fs (applyRepairFields b gs p) ↔
    OverlapCompatible a b (coverageOf fs) (coverageOf gs) :=
  apply_batches_commute_iff p _ _ fs gs

end KuuOSR102
