import artifacts.«olean-r103».RepairGluingR103

/- R104 candidate. A fixed target context is specified explicitly.
The local obligations concern the expected packet on both selected scopes
and the preserved outside. They do not assert live write or action authority. -/
namespace KuuOSR104
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103
universe u v w

def ContextCoherent {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) : Prop :=
  AgreesOn (expectedPacket reg routes xs) a c ∧
  AgreesOn (expectedPacket reg routes xs) b d ∧
  AgreesOn (expectedPacket reg routes xs) p (outsideCoverage c d)

theorem coherence_gluing_spec {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    ContextCoherent reg routes xs p a b c d ↔
      GluingSpec p a b c d (expectedPacket reg routes xs) :=
  Iff.rfl

theorem coherence_iff_target {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    ContextCoherent reg routes xs p a b c d ↔
      (expectedPacket reg routes xs) = gluePacket p a b c d ∧ OverlapCompatible a b c d :=
  (coherence_gluing_spec reg routes xs p a b c d).trans
    (glue_spec_iff p a b c d (expectedPacket reg routes xs))

theorem coherence_implies_overlap {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ContextCoherent reg routes xs p a b c d) :
    OverlapCompatible a b c d :=
  ((coherence_iff_target reg routes xs p a b c d).mp h).2

theorem coherence_implies_acceptance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ContextCoherent reg routes xs p a b c d) :
    packetCheck reg routes xs (gluePacket p a b c d) = true :=
  (packet_check_iff_expected reg routes xs (gluePacket p a b c d)).mpr
    ((coherence_iff_target reg routes xs p a b c d).mp h).1.symm

theorem acceptance_and_overlap_iff_coherence {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (packetCheck reg routes xs (gluePacket p a b c d) = true ∧ OverlapCompatible a b c d) ↔
      ContextCoherent reg routes xs p a b c d := by
  constructor
  · intro h
    exact (coherence_iff_target reg routes xs p a b c d).mpr
      ⟨((packet_check_iff_expected reg routes xs (gluePacket p a b c d)).mp h.1).symm,h.2⟩
  · intro h
    exact ⟨coherence_implies_acceptance reg routes xs p a b c d h,
      coherence_implies_overlap reg routes xs p a b c d h⟩

theorem compatible_glue_accept_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : OverlapCompatible a b c d) :
    packetCheck reg routes xs (gluePacket p a b c d) = true ↔ ContextCoherent reg routes xs p a b c d := by
  constructor
  · intro hc
    exact (acceptance_and_overlap_iff_coherence reg routes xs p a b c d).mp ⟨hc,h⟩
  · exact coherence_implies_acceptance reg routes xs p a b c d

theorem accepted_gluing_exists_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) ↔
      ContextCoherent reg routes xs p a b c d := by
  constructor
  · rintro ⟨q,hg,hq⟩
    have he := (packet_check_iff_expected reg routes xs q).mp hq
    rw [he] at hg
    exact (coherence_gluing_spec reg routes xs p a b c d).mpr hg
  · intro h
    exact ⟨expectedPacket reg routes xs,(coherence_gluing_spec reg routes xs p a b c d).mp h,
      (packet_check_iff_expected reg routes xs (expectedPacket reg routes xs)).mpr rfl⟩

theorem accepted_gluing_unique_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) :
    (∃! q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) ↔
      ContextCoherent reg routes xs p a b c d := by
  constructor
  · rintro ⟨q,hq,_⟩
    exact (accepted_gluing_exists_iff reg routes xs p a b c d).mp ⟨q,hq⟩
  · intro h
    obtain ⟨q,hq⟩ := (accepted_gluing_exists_iff reg routes xs p a b c d).mpr h
    exact ⟨q,hq,fun r hr => glue_unique p a b r q c d hr.1 hq.1⟩

theorem coherence_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ ContextCoherent reg routes xs p a b c d) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  fun ex => h ((accepted_gluing_exists_iff reg routes xs p a b c d).mp ex)

theorem left_obstruction_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ AgreesOn (expectedPacket reg routes xs) a c) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  coherence_nogo reg routes xs p a b c d (fun hc => h hc.1)

theorem right_obstruction_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ AgreesOn (expectedPacket reg routes xs) b d) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  coherence_nogo reg routes xs p a b c d (fun hc => h hc.2.1)

theorem outside_obstruction_nogo {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (h : ¬ AgreesOn (expectedPacket reg routes xs) p (outsideCoverage c d)) :
    ¬ (∃ q : Packet ι κ α, GluingSpec p a b c d q ∧ packetCheck reg routes xs q = true) :=
  coherence_nogo reg routes xs p a b c d (fun hc => h hc.2.2)

theorem compatible_batches_accept_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (fs gs : List RepairField)
    (h : OverlapCompatible a b (coverageOf fs) (coverageOf gs)) :
    packetCheck reg routes xs (applyRepairFields b gs (applyRepairFields a fs p)) = true ↔
      ContextCoherent reg routes xs p a b (coverageOf fs) (coverageOf gs) := by
  simpa only [gluePacket,apply_fields_exact] using
    (compatible_glue_accept_iff reg routes xs p a b (coverageOf fs) (coverageOf gs) h)

theorem actual_context_gluing_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) :
    (∃! q : Packet Nat (String × String) Nat,
      GluingSpec p a b c d q ∧ packetCheck reg KuuOSR77.actualRoutes xs q = true) ↔
      ContextCoherent reg KuuOSR77.actualRoutes xs p a b c d :=
  accepted_gluing_unique_iff reg KuuOSR77.actualRoutes xs p a b c d

end KuuOSR104
