import artifacts.«olean-r96».FieldProgressR96

/- R97 candidate, UNVERIFIED. The eligible repair relation is fixed-context,
preserves all matching fields and repairs the selected whole field. Finite
and infinite trace bounds apply only to this relation. A reference witness is
mathematical existence, not an approved or resource-feasible operation. -/
namespace KuuOSR97
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96
universe u v w

def packetDefect {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) : Nat :=
  maskDefect (packetMask reg routes xs p)

def RepairStep {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) : Prop :=
  ∃ n, deriveUnifiedNeed reg routes xs p = some n ∧
    MaskPreserved (packetMask reg routes xs p) (packetMask reg routes xs q) ∧
    maskGet (packetMask reg routes xs q) (needField n) = true

def repairStepCheck {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) : Bool :=
  match deriveUnifiedNeed reg routes xs p with
  | none => false
  | some n => decide
      (MaskPreserved (packetMask reg routes xs p) (packetMask reg routes xs q) ∧
        maskGet (packetMask reg routes xs q) (needField n) = true)

theorem repair_step_check_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) :
    repairStepCheck reg routes xs p q = true ↔ RepairStep reg routes xs p q := by
  unfold repairStepCheck
  cases hn : deriveUnifiedNeed reg routes xs p with
  | none =>
    change false = true ↔ RepairStep reg routes xs p q
    constructor
    · intro h
      cases h
    · rintro ⟨n,he,_,_⟩
      rw [hn] at he
      cases he
  | some need =>
    change decide (MaskPreserved (packetMask reg routes xs p) (packetMask reg routes xs q) ∧
      maskGet (packetMask reg routes xs q) (needField need) = true) = true ↔
      RepairStep reg routes xs p q
    rw [decide_eq_true_eq]
    constructor
    · intro h
      exact ⟨need,hn,h.1,h.2⟩
    · rintro ⟨n,he,hp,hg⟩
      have eq : need = n := Option.some.inj (hn.symm.trans he)
      rw [← eq] at hg
      exact ⟨hp,hg⟩

theorem repair_step_decreases {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : RepairStep reg routes xs p q) :
    packetDefect reg routes xs q < packetDefect reg routes xs p := by
  obtain ⟨n,hn,hp,hg⟩ := h
  exact field_repair_decreases reg routes xs p q n hn hp hg

theorem repair_step_source_rejected {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : RepairStep reg routes xs p q) :
    packetCheck reg routes xs p = false := by
  obtain ⟨n,hn,_,_⟩ := h
  exact (unified_need_some_iff_rejected reg routes xs p).mp ⟨n,hn⟩

theorem repair_step_to_reference {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) (bad : packetCheck reg routes xs p = false) :
    RepairStep reg routes xs p (expectedPacket reg routes xs) := by
  obtain ⟨need,hn⟩ := (unified_need_some_iff_rejected reg routes xs p).mpr bad
  have ha : packetCheck reg routes xs (expectedPacket reg routes xs) = true :=
    (packet_check_iff_expected reg routes xs (expectedPacket reg routes xs)).mpr rfl
  obtain ⟨hr,hp,he,hi,hv⟩ :=
    (mask_complete_iff_packet_check reg routes xs (expectedPacket reg routes xs)).mpr ha
  refine ⟨need,hn,⟨fun _ => hr,fun _ => hp,fun _ => he,fun _ => hi,fun _ => hv⟩,?_⟩
  cases needField need with
  | rows => exact hr
  | pending => exact hp
  | endpoint => exact he
  | ids => exact hi
  | values => exact hv

theorem no_repair_step_iff_accepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) :
    (¬ ∃ q, RepairStep reg routes xs p q) ↔ packetCheck reg routes xs p = true := by
  constructor
  · intro h
    cases hc : packetCheck reg routes xs p with
    | true => rfl
    | false =>
      exact False.elim (h ⟨expectedPacket reg routes xs,repair_step_to_reference reg routes xs p hc⟩)
  · intro ha
    rintro ⟨q,hq⟩
    have hb := repair_step_source_rejected reg routes xs p q hq
    rw [ha] at hb
    cases hb

inductive RepairTrace {A : Type u} (step : A → A → Prop) : Nat → A → A → Prop where
  | nil (p : A) : RepairTrace step 0 p p
  | snoc {n : Nat} {p q r : A} (trace : RepairTrace step n p q) (advance : step q r) :
      RepairTrace step (n + 1) p r

theorem repair_trace_bound {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (n : Nat) (p q : Packet ι κ α) (h : RepairTrace (RepairStep reg routes xs) n p q) :
    n + packetDefect reg routes xs q ≤ packetDefect reg routes xs p := by
  induction h with
  | nil a => simp
  | snoc trace advance ih =>
    have hs := repair_step_decreases reg routes xs _ _ advance
    omega

theorem repair_trace_length_le {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (n : Nat) (p q : Packet ι κ α) (h : RepairTrace (RepairStep reg routes xs) n p q) :
    n ≤ packetDefect reg routes xs p := by
  have hb := repair_trace_bound reg routes xs n p q h
  omega

theorem repair_trace_le_five {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (n : Nat) (p q : Packet ι κ α) (h : RepairTrace (RepairStep reg routes xs) n p q) :
    n ≤ 5 := by
  have hb := repair_trace_length_le reg routes xs n p q h
  have hm : packetDefect reg routes xs p ≤ 5 := mask_defect_bound (packetMask reg routes xs p)
  exact Nat.le_trans hb hm

theorem repair_trace_budget_exhausted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (n : Nat) (p q : Packet ι κ α) (h : RepairTrace (RepairStep reg routes xs) n p q)
    (used : n = packetDefect reg routes xs p) :
    packetCheck reg routes xs q = true := by
  have hb := repair_trace_bound reg routes xs n p q h
  have hz : packetDefect reg routes xs q = 0 := by omega
  exact (packet_defect_zero_iff reg routes xs q).mp hz

theorem repair_trace_of_sequence {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (f : Nat → Packet ι κ α)
    (h : ∀ k, RepairStep reg routes xs (f k) (f (k + 1))) (n : Nat) :
    RepairTrace (RepairStep reg routes xs) n (f 0) (f n) := by
  induction n with
  | zero => exact RepairTrace.nil (f 0)
  | succ n ih => exact RepairTrace.snoc ih (h n)

theorem no_infinite_repair_sequence {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (f : Nat → Packet ι κ α) :
    ¬ (∀ k, RepairStep reg routes xs (f k) (f (k + 1))) := by
  intro h
  have hb := repair_trace_le_five reg routes xs 6 (f 0) (f 6)
    (repair_trace_of_sequence reg routes xs f h 6)
  omega

theorem actual_repair_trace_le_five
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (n : Nat) (p q : Packet Nat (String × String) Nat)
    (h : RepairTrace (RepairStep reg KuuOSR77.actualRoutes xs) n p q) :
    n ≤ 5 :=
  repair_trace_le_five reg KuuOSR77.actualRoutes xs n p q h

end KuuOSR97
