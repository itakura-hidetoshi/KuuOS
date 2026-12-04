import artifacts.«olean-r99».BoundedRepairR99

/- R100 candidate, UNVERIFIED. R98 repairs four units: rows, pending, endpoint
and the paired cache. Count the cache as one unit iff either projection
mismatches. The exact step count is for this fixed pure proposal algorithm,
not for arbitrary edits or minimum cost, and confers no action authority. -/
namespace KuuOSR100
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99
universe u v w

def blockMaskDefect (m : MatchMask) : Nat :=
  defectBit m.rows + defectBit m.pending + defectBit m.endpoint +
    defectBit (m.ids && m.values)

def packetBlockDefect {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) : Nat :=
  blockMaskDefect (packetMask reg routes xs p)

theorem block_mask_defect_le_four (m : MatchMask) : blockMaskDefect m ≤ 4 := by
  have hr := defect_bit_le_one m.rows
  have hp := defect_bit_le_one m.pending
  have he := defect_bit_le_one m.endpoint
  have hc := defect_bit_le_one (m.ids && m.values)
  unfold blockMaskDefect
  omega

theorem block_mask_le_field_defect (m : MatchMask) :
    blockMaskDefect m ≤ maskDefect m := by
  rcases m with ⟨r,p,e,i,v⟩
  cases r <;> cases p <;> cases e <;> cases i <;> cases v <;> decide

theorem block_mask_zero_iff_complete (m : MatchMask) :
    blockMaskDefect m = 0 ↔ MaskComplete m := by
  rcases m with ⟨r,p,e,i,v⟩
  cases r <;> cases p <;> cases e <;> cases i <;> cases v <;> decide

theorem block_mask_replacement_exact (m : MatchMask) (f : RepairField) :
    maskGet m f = false →
      blockMaskDefect (maskAfterField m f) + 1 = blockMaskDefect m := by
  rcases m with ⟨r,p,e,i,v⟩
  cases f <;> cases r <;> cases p <;> cases e <;> cases i <;> cases v <;> decide

theorem packet_block_zero_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) :
    packetBlockDefect reg routes xs p = 0 ↔ packetCheck reg routes xs p = true :=
  (block_mask_zero_iff_complete (packetMask reg routes xs p)).trans
    (mask_complete_iff_packet_check reg routes xs p)

theorem proposal_block_defect_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p q : Packet ι κ α) (h : proposeRepair reg routes xs p = some q) :
    packetBlockDefect reg routes xs q + 1 = packetBlockDefect reg routes xs p := by
  obtain ⟨n,hn,hq⟩ := proposal_some_witness reg routes xs p q h
  have hb := derived_field_false reg routes xs p n hn
  unfold packetBlockDefect
  rw [hq,packet_mask_replace_field]
  exact block_mask_replacement_exact (packetMask reg routes xs p) (needField n) hb

theorem run_repair_block_balance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    (runRepair reg routes xs fuel p).1 +
      packetBlockDefect reg routes xs (runRepair reg routes xs fuel p).2 =
        packetBlockDefect reg routes xs p := by
  induction fuel generalizing p with
  | zero =>
    rw [run_repair_zero reg routes xs p]
    exact Nat.zero_add _
  | succ fuel ih =>
    cases h : proposeRepair reg routes xs p with
    | none =>
      have ha := (proposal_none_iff reg routes xs p).mp h
      rw [run_repair_accepted reg routes xs (fuel + 1) p ha]
      exact Nat.zero_add _
    | some q =>
      have hd := proposal_block_defect_exact reg routes xs p q h
      have he := ih q
      rw [run_repair_step reg routes xs fuel p q h]
      change (runRepair reg routes xs fuel q).1 + 1 +
        packetBlockDefect reg routes xs (runRepair reg routes xs fuel q).2 =
          packetBlockDefect reg routes xs p
      omega

theorem run_repair_block_count_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    (runRepair reg routes xs fuel p).1 = min fuel (packetBlockDefect reg routes xs p) := by
  have hb := run_repair_block_balance reg routes xs fuel p
  have hf := run_repair_count_le_fuel reg routes xs fuel p
  cases hc : packetCheck reg routes xs (runRepair reg routes xs fuel p).2 with
  | true =>
    have hz := (packet_block_zero_iff reg routes xs (runRepair reg routes xs fuel p).2).mpr hc
    have he : (runRepair reg routes xs fuel p).1 = packetBlockDefect reg routes xs p := by omega
    have hle : packetBlockDefect reg routes xs p ≤ fuel := by omega
    exact he.trans (Nat.min_eq_right hle).symm
  | false =>
    have hn := run_repair_rejected_uses_budget reg routes xs fuel p hc
    have hle : fuel ≤ packetBlockDefect reg routes xs p := by omega
    exact hn.trans (Nat.min_eq_left hle).symm

theorem run_repair_block_residual_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    packetBlockDefect reg routes xs (runRepair reg routes xs fuel p).2 =
      packetBlockDefect reg routes xs p - fuel := by
  have hb := run_repair_block_balance reg routes xs fuel p
  have hc := run_repair_block_count_exact reg routes xs fuel p
  by_cases h : fuel ≤ packetBlockDefect reg routes xs p
  · rw [Nat.min_eq_left h] at hc
    omega
  · have hl : packetBlockDefect reg routes xs p ≤ fuel := by omega
    rw [Nat.min_eq_right hl] at hc
    omega

theorem run_repair_block_accept_iff {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (fuel : Nat) (p : Packet ι κ α) :
    packetCheck reg routes xs (runRepair reg routes xs fuel p).2 = true ↔
      packetBlockDefect reg routes xs p ≤ fuel := by
  rw [← packet_block_zero_iff reg routes xs (runRepair reg routes xs fuel p).2,
    run_repair_block_residual_exact reg routes xs fuel p]
  omega

theorem run_repair_four_accepted {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p : Packet ι κ α) :
    packetCheck reg routes xs (runRepair reg routes xs 4 p).2 = true :=
  (run_repair_block_accept_iff reg routes xs 4 p).mpr
    (block_mask_defect_le_four (packetMask reg routes xs p))

theorem actual_run_repair_count_exact
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (fuel : Nat) (p : Packet Nat (String × String) Nat) :
    (runRepair reg KuuOSR77.actualRoutes xs fuel p).1 =
      min fuel (packetBlockDefect reg KuuOSR77.actualRoutes xs p) :=
  run_repair_block_count_exact reg KuuOSR77.actualRoutes xs fuel p

end KuuOSR100
