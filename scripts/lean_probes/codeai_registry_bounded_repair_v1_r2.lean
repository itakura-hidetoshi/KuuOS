import artifacts.«olean-r98».ConcreteRepairR98

/- R99 R2 candidate, UNVERIFIED. R1 dependent induction failure retained. Bounded pure proposal iteration at fixed context.
Return the exact number of successful proposal transitions and the residual
packet. A spent budget is not itself acceptance. No live edits, operational
search completeness, minimum edit set or authority is asserted. -/
namespace KuuOSR99
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98
universe u v w

def runRepair {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α)) :
    Nat → Packet ι κ α → Nat × Packet ι κ α
  | 0, p => (0,p)
  | fuel + 1, p =>
    match proposeRepair reg routes xs p with
    | none => (0,p)
    | some q =>
      let result := runRepair reg routes xs fuel q
      (result.1 + 1,result.2)

theorem run_repair_zero {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) : runRepair reg routes xs 0 p = (0,p) := rfl

theorem run_repair_accepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) (h : packetCheck reg routes xs p = true) :
    runRepair reg routes xs fuel p = (0,p) := by
  cases fuel with
  | zero => rfl
  | succ fuel =>
    have hn := (proposal_none_iff reg routes xs p).mpr h
    simp only [runRepair,hn]

theorem run_repair_step {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p q : Packet ι κ α)
    (h : proposeRepair reg routes xs p = some q) :
    runRepair reg routes xs (fuel + 1) p =
      ((runRepair reg routes xs fuel q).1 + 1,(runRepair reg routes xs fuel q).2) := by
  simp only [runRepair,h]

/- Cons is derived from the certified snoc trace, preserving the actual
successor of the original proposal rather than jumping to the reference. -/
theorem trace_prepend {A : Type u} {step : A → A → Prop}
    {n : Nat} {p q r : A}
    (edge : step p q) (trace : RepairTrace step n q r) :
    RepairTrace step (n + 1) p r := by
  induction trace with
  | nil a => exact RepairTrace.snoc (RepairTrace.nil p) edge
  | snoc trace advance ih => exact RepairTrace.snoc (ih edge) advance

theorem run_repair_trace {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    RepairTrace (RepairStep reg routes xs) (runRepair reg routes xs fuel p).1
      p (runRepair reg routes xs fuel p).2 := by
  induction fuel generalizing p with
  | zero => exact RepairTrace.nil p
  | succ fuel ih =>
    cases h : proposeRepair reg routes xs p with
    | none =>
      have ha := (proposal_none_iff reg routes xs p).mp h
      rw [run_repair_accepted reg routes xs (fuel + 1) p ha]
      exact RepairTrace.nil p
    | some q =>
      rw [run_repair_step reg routes xs fuel p q h]
      exact trace_prepend (proposal_sound reg routes xs p q h) (ih q)

theorem run_repair_count_le_fuel {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    (runRepair reg routes xs fuel p).1 ≤ fuel := by
  induction fuel generalizing p with
  | zero => exact Nat.le_refl 0
  | succ fuel ih =>
    cases h : proposeRepair reg routes xs p with
    | none =>
      rw [run_repair_accepted reg routes xs (fuel + 1) p
        ((proposal_none_iff reg routes xs p).mp h)]
      exact Nat.zero_le (fuel + 1)
    | some q =>
      rw [run_repair_step reg routes xs fuel p q h]
      exact Nat.succ_le_succ (ih q)

theorem run_repair_residual_bound {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    (runRepair reg routes xs fuel p).1 +
        packetDefect reg routes xs (runRepair reg routes xs fuel p).2 ≤
      packetDefect reg routes xs p :=
  repair_trace_bound reg routes xs (runRepair reg routes xs fuel p).1 p
    (runRepair reg routes xs fuel p).2 (run_repair_trace reg routes xs fuel p)

theorem run_repair_enough_fuel {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) (enough : packetDefect reg routes xs p ≤ fuel) :
    packetCheck reg routes xs (runRepair reg routes xs fuel p).2 = true := by
  induction fuel generalizing p with
  | zero =>
    have hz : packetDefect reg routes xs p = 0 := by omega
    exact (packet_defect_zero_iff reg routes xs p).mp hz
  | succ fuel ih =>
    cases h : proposeRepair reg routes xs p with
    | none =>
      have ha := (proposal_none_iff reg routes xs p).mp h
      rw [run_repair_accepted reg routes xs (fuel + 1) p ha]
      exact ha
    | some q =>
      have hd := proposal_decreases reg routes xs p q h
      have enoughQ : packetDefect reg routes xs q ≤ fuel := by omega
      rw [run_repair_step reg routes xs fuel p q h]
      exact ih q enoughQ

theorem run_repair_rejected_uses_budget {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α)
    (bad : packetCheck reg routes xs (runRepair reg routes xs fuel p).2 = false) :
    (runRepair reg routes xs fuel p).1 = fuel := by
  induction fuel generalizing p with
  | zero => rfl
  | succ fuel ih =>
    cases h : proposeRepair reg routes xs p with
    | none =>
      have ha := (proposal_none_iff reg routes xs p).mp h
      rw [run_repair_accepted reg routes xs (fuel + 1) p ha] at bad
      change packetCheck reg routes xs p = false at bad
      rw [ha] at bad
      cases bad
    | some q =>
      rw [run_repair_step reg routes xs fuel p q h] at bad ⊢
      exact congrArg (fun n : Nat => n + 1) (ih q bad)

theorem run_repair_five_accepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) :
    packetCheck reg routes xs (runRepair reg routes xs 5 p).2 = true :=
  run_repair_enough_fuel reg routes xs 5 p (mask_defect_bound (packetMask reg routes xs p))

theorem run_repair_reference_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) (enough : packetDefect reg routes xs p ≤ fuel) :
    (runRepair reg routes xs fuel p).2 = expectedPacket reg routes xs :=
  (packet_check_iff_expected reg routes xs (runRepair reg routes xs fuel p).2).mp
    (run_repair_enough_fuel reg routes xs fuel p enough)

theorem run_repair_count_le_initial {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    (runRepair reg routes xs fuel p).1 ≤ packetDefect reg routes xs p := by
  have h := run_repair_residual_bound reg routes xs fuel p
  omega

theorem actual_run_repair_five_accepted
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p : Packet Nat (String × String) Nat) :
    packetCheck reg KuuOSR77.actualRoutes xs
      (runRepair reg KuuOSR77.actualRoutes xs 5 p).2 = true :=
  run_repair_five_accepted reg KuuOSR77.actualRoutes xs p

end KuuOSR99
