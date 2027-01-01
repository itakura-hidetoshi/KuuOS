import artifacts.«olean-r102».OverlapCompatibilityR102

/- R103 candidate. Pure local gluing with a fixed outside base.
Existence and uniqueness are relative to these exact block constraints;
no shared registry validity, diagnostic eligibility, or authority follows. -/
namespace KuuOSR103
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102
universe u v w

def outsideCoverage (c d : RepairCoverage) : RepairCoverage :=
  ⟨!(c.rows || d.rows),!(c.pending || d.pending),
    !(c.endpoint || d.endpoint),!(c.cache || d.cache)⟩

def AgreesOn {ι : Type w} {κ : Type v} {α : Type u}
    (q a : Packet ι κ α) (c : RepairCoverage) : Prop :=
  selectRepairBlocks q a c = q

def GluingSpec {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) (q : Packet ι κ α) : Prop :=
  AgreesOn q a c ∧ AgreesOn q b d ∧ AgreesOn q p (outsideCoverage c d)

def gluePacket {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) : Packet ι κ α :=
  selectRepairBlocks (selectRepairBlocks p a c) b d

theorem block_glue_iff {β : Type u} (p a b q : β) (c d : Bool) :
    ((if c then a else q) = q ∧ (if d then b else q) = q ∧
      (if !(c || d) then p else q) = q) ↔
    (q = (if d then b else if c then a else p) ∧
      ((c = true ∧ d = true) → a = b)) := by
  cases c <;> cases d
  · simp [eq_comm]
  · simp [eq_comm]
  · simp [eq_comm]
  · exact ⟨fun h => ⟨h.2.1.symm,fun _ => h.1.trans h.2.1.symm⟩,
      fun h => ⟨(h.2 ⟨rfl,rfl⟩).trans h.1.symm,h.1.symm,rfl⟩⟩

theorem glue_spec_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) (q : Packet ι κ α) :
    GluingSpec p a b c d q ↔
      q = gluePacket p a b c d ∧ OverlapCompatible a b c d := by
  constructor
  · intro h
    have hr := (block_glue_iff p.2.1 a.2.1 b.2.1 q.2.1 c.rows d.rows).mp
      ⟨congrArg (fun x : Packet ι κ α => x.2.1) h.1,
        congrArg (fun x : Packet ι κ α => x.2.1) h.2.1,
        congrArg (fun x : Packet ι κ α => x.2.1) h.2.2⟩
    have hpn := (block_glue_iff p.2.2.1 a.2.2.1 b.2.2.1 q.2.2.1 c.pending d.pending).mp
      ⟨congrArg (fun x : Packet ι κ α => x.2.2.1) h.1,
        congrArg (fun x : Packet ι κ α => x.2.2.1) h.2.1,
        congrArg (fun x : Packet ι κ α => x.2.2.1) h.2.2⟩
    have he := (block_glue_iff p.1 a.1 b.1 q.1 c.endpoint d.endpoint).mp
      ⟨congrArg (fun x : Packet ι κ α => x.1) h.1,
        congrArg (fun x : Packet ι κ α => x.1) h.2.1,
        congrArg (fun x : Packet ι κ α => x.1) h.2.2⟩
    have hk := (block_glue_iff p.2.2.2 a.2.2.2 b.2.2.2 q.2.2.2 c.cache d.cache).mp
      ⟨congrArg (fun x : Packet ι κ α => x.2.2.2) h.1,
        congrArg (fun x : Packet ι κ α => x.2.2.2) h.2.1,
        congrArg (fun x : Packet ι κ α => x.2.2.2) h.2.2⟩
    exact ⟨Prod.ext he.1 (Prod.ext hr.1 (Prod.ext hpn.1 hk.1)),
      ⟨hr.2,hpn.2,he.2,hk.2⟩⟩
  · intro h
    have hr := (block_glue_iff p.2.1 a.2.1 b.2.1 q.2.1 c.rows d.rows).mpr
      ⟨congrArg (fun x : Packet ι κ α => x.2.1) h.1,h.2.1⟩
    have hpn := (block_glue_iff p.2.2.1 a.2.2.1 b.2.2.1 q.2.2.1 c.pending d.pending).mpr
      ⟨congrArg (fun x : Packet ι κ α => x.2.2.1) h.1,h.2.2.1⟩
    have he := (block_glue_iff p.1 a.1 b.1 q.1 c.endpoint d.endpoint).mpr
      ⟨congrArg (fun x : Packet ι κ α => x.1) h.1,h.2.2.2.1⟩
    have hk := (block_glue_iff p.2.2.2 a.2.2.2 b.2.2.2 q.2.2.2 c.cache d.cache).mpr
      ⟨congrArg (fun x : Packet ι κ α => x.2.2.2) h.1,h.2.2.2.2⟩
    exact ⟨Prod.ext he.1 (Prod.ext hr.1 (Prod.ext hpn.1 hk.1)),
      Prod.ext he.2.1 (Prod.ext hr.2.1 (Prod.ext hpn.2.1 hk.2.1)),
      Prod.ext he.2.2 (Prod.ext hr.2.2 (Prod.ext hpn.2.2 hk.2.2))⟩

theorem glue_construct {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    GluingSpec p a b c d (gluePacket p a b c d) :=
  (glue_spec_iff p a b c d _).mpr ⟨rfl,h⟩

theorem glue_agrees_left {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    AgreesOn (gluePacket p a b c d) a c :=
  (glue_construct p a b c d h).1

theorem glue_agrees_right {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    AgreesOn (gluePacket p a b c d) b d :=
  (glue_construct p a b c d h).2.1

theorem glue_preserves_outside {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    AgreesOn (gluePacket p a b c d) p (outsideCoverage c d) :=
  (glue_construct p a b c d h).2.2

theorem glue_unique {ι : Type w} {κ : Type v} {α : Type u}
    (p a b q r : Packet ι κ α) (c d : RepairCoverage)
    (hq : GluingSpec p a b c d q) (hr : GluingSpec p a b c d r) : q = r :=
  ((glue_spec_iff p a b c d q).mp hq).1.trans
    ((glue_spec_iff p a b c d r).mp hr).1.symm

theorem glue_exists_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (∃ q : Packet ι κ α, GluingSpec p a b c d q) ↔ OverlapCompatible a b c d := by
  constructor
  · rintro ⟨q,h⟩
    exact ((glue_spec_iff p a b c d q).mp h).2
  · intro h
    exact ⟨gluePacket p a b c d,glue_construct p a b c d h⟩

theorem glue_exists_unique_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (∃! q : Packet ι κ α, GluingSpec p a b c d q) ↔ OverlapCompatible a b c d := by
  constructor
  · rintro ⟨q,h,_⟩
    exact ((glue_spec_iff p a b c d q).mp h).2
  · intro h
    exact ⟨gluePacket p a b c d,glue_construct p a b c d h,
      fun q hq => ((glue_spec_iff p a b c d q).mp hq).1⟩

theorem glue_no_go {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ OverlapCompatible a b c d) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q) :=
  fun e => h ((glue_exists_iff p a b c d).mp e)

theorem glue_swap {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    gluePacket p a b c d = gluePacket p b a d c :=
  (select_commute_iff p a b c d).mpr h

theorem glue_batches_spec_iff {ι : Type w} {κ : Type v} {α : Type u}
    (p a b q : Packet ι κ α) (fs gs : List RepairField) :
    GluingSpec p a b (coverageOf fs) (coverageOf gs) q ↔
      q = applyRepairFields b gs (applyRepairFields a fs p) ∧
      OverlapCompatible a b (coverageOf fs) (coverageOf gs) := by
  simpa only [gluePacket,apply_fields_exact] using
    (glue_spec_iff p a b (coverageOf fs) (coverageOf gs) q)

theorem glue_batches_construct {ι : Type w} {κ : Type v} {α : Type u}
    (p a b : Packet ι κ α) (fs gs : List RepairField)
    (h : OverlapCompatible a b (coverageOf fs) (coverageOf gs)) :
    GluingSpec p a b (coverageOf fs) (coverageOf gs)
      (applyRepairFields b gs (applyRepairFields a fs p)) :=
  (glue_batches_spec_iff p a b _ fs gs).mpr ⟨rfl,h⟩

theorem actual_gluing_exists_unique_iff
    (regA regB : Registry (String × String) Nat)
    (xs ys : List (Batch (String × String) Nat))
    (p : Packet Nat (String × String) Nat) (fs gs : List RepairField) :
    let a := expectedPacket regA KuuOSR77.actualRoutes xs
    let b := expectedPacket regB KuuOSR77.actualRoutes ys
    (∃! q : Packet Nat (String × String) Nat,
      GluingSpec p a b (coverageOf fs) (coverageOf gs) q) ↔
      OverlapCompatible a b (coverageOf fs) (coverageOf gs) :=
  glue_exists_unique_iff p _ _ (coverageOf fs) (coverageOf gs)

end KuuOSR103
