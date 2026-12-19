import artifacts.«olean-r112».PreparedContextR112

/- R113 candidate. Preserve the ordered unexecuted schedule, not only its
coverage. A value-level step consumes a prefix of the retained remainder.
Proof fields tie it to the fixed origin and budget. No external identity,
arbitrary context mutation, authenticated execution history or runtime bound. -/
namespace KuuOSR113
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112
universe u v w

def takeRemaining (s : ContextSchedule) (b : Nat) : ContextSchedule :=
  (s.1.take b, s.2.1.take (b - s.1.length),
    s.2.2.take (b - s.1.length - s.2.1.length))

def dropRemaining (s : ContextSchedule) (b : Nat) : ContextSchedule :=
  (s.1.drop b, s.2.1.drop (b - s.1.length),
    s.2.2.drop (b - s.1.length - s.2.1.length))

theorem remaining_partition (s : ContextSchedule) (b : Nat) :
    concatSchedules (takeRemaining s b) (dropRemaining s b) = s :=
  Prod.ext (List.take_append_drop b s.1)
    (Prod.ext (List.take_append_drop (b - s.1.length) s.2.1)
      (List.take_append_drop (b - s.1.length - s.2.1.length) s.2.2))

theorem residual_budget_alignment (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    (n - scopeCount f.1) + (m - n - (suffixSchedule f n).1.length) =
      m - scopeCount f.1 ∧
    (n - scopeCount f.1 - scopeCount f.2.1) +
      (m - n - (suffixSchedule f n).1.length - (suffixSchedule f n).2.1.length) =
      m - scopeCount f.1 - scopeCount f.2.1 := by
  simp only [suffixSchedule,List.length_drop,scope_schedule_length]
  constructor <;> omega

theorem list_take_segment {β : Type u} (l : List β) (i j k : Nat)
    (h : i + k = j) : (l.drop i).take k = (l.take j).drop i := by
  rw [List.take_drop,h]

theorem list_drop_segment {β : Type u} (l : List β) (i j k : Nat)
    (h : i + k = j) : (l.drop i).drop k = l.drop j := by
  rw [List.drop_drop,h]

theorem take_remaining_segment (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    takeRemaining (suffixSchedule f n) (m-n) = segmentSchedule f n m := by
  have he := residual_budget_alignment f n m h
  exact Prod.ext (list_take_segment (scopeSchedule f.1) n m (m-n) (by omega))
    (Prod.ext (list_take_segment (scopeSchedule f.2.1) _ _ _ he.1)
      (list_take_segment (scopeSchedule f.2.2) _ _ _ he.2))

theorem drop_remaining_suffix (f : ContextFaultInventory) (n m : Nat) (h : n ≤ m) :
    dropRemaining (suffixSchedule f n) (m-n) = suffixSchedule f m := by
  have he := residual_budget_alignment f n m h
  exact Prod.ext (list_drop_segment (scopeSchedule f.1) n m (m-n) (by omega))
    (Prod.ext (list_drop_segment (scopeSchedule f.2.1) _ _ _ he.1)
      (list_drop_segment (scopeSchedule f.2.2) _ _ _ he.2))

theorem remaining_length (f : ContextFaultInventory) (n : Nat) :
    scheduleLength (suffixSchedule f n) = inventoryCount f - n := by
  have he := congrArg scheduleLength (prefix_suffix_concat f n)
  rw [concat_schedule_length,prefix_schedule_length,least_schedule_length] at he
  omega

abbrev CertifiedRemaining (f : ContextFaultInventory) (n : Nat) :=
  {s : ContextSchedule // s = suffixSchedule f n}

abbrev RemainingCheckpoint {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :=
  CertifiedCheckpoint reg routes xs p a b c d n × CertifiedRemaining (contextFaults reg routes xs p a b c d) n

def startRemaining {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) : RemainingCheckpoint reg routes xs p a b c d n :=
  (z,⟨suffixSchedule ctx.val.2 n,
    congrArg (fun f => suffixSchedule f n) (prepared_faults_exact reg routes xs p a b c d ctx)⟩)

def admitRemaining {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) (s : ContextSchedule) : Option (RemainingCheckpoint reg routes xs p a b c d n) :=
  if h : s = suffixSchedule (contextFaults reg routes xs p a b c d) n then some (z,⟨s,h⟩) else none

theorem admit_remaining_valid {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) (s : ContextSchedule) (h : s = suffixSchedule (contextFaults reg routes xs p a b c d) n) :
    admitRemaining reg routes xs p a b c d n z s = some (z,⟨s,h⟩) := by
  unfold admitRemaining
  rw [dif_pos h]

theorem admit_remaining_reject {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : CertifiedCheckpoint reg routes xs p a b c d n) (s : ContextSchedule) (h : s ≠ suffixSchedule (contextFaults reg routes xs p a b c d) n) :
    admitRemaining reg routes xs p a b c d n z s = none := by
  unfold admitRemaining
  rw [dif_neg h]

theorem remaining_unique {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (x y : RemainingCheckpoint reg routes xs p a b c d n) : x = y :=
  Prod.ext (certified_unique reg routes xs p a b c d n x.1 y.1)
    (Subtype.ext (x.2.property.trans y.2.property.symm))

def remainingCore {ι : Type w} {κ : Type v} {α : Type u}
    (target : Packet ι κ α) (s : ContextSchedule) (b : Nat) (z : PrefixCheckpoint ι κ α) :
    PrefixCheckpoint ι κ α :=
  let u := takeRemaining s b
  let v := dropRemaining s b
  (runSchedules target z.1.2.2 z.1.1 z.1.2.1 u,
    z.2.1 + scheduleLength u,scheduleCoverage v)

theorem remaining_core_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    remainingCore ctx.val.1 z.2.val (m-n) z.1.val = cachedCore ctx.val n m z.1.val := by
  unfold remainingCore cachedCore
  rw [prepared_faults_exact reg routes xs p a b c d ctx,z.2.property,
    take_remaining_segment (contextFaults reg routes xs p a b c d) n m h,drop_remaining_suffix (contextFaults reg routes xs p a b c d) n m h]

def advanceRemaining {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) : RemainingCheckpoint reg routes xs p a b c d m :=
  (⟨remainingCore ctx.val.1 z.2.val (m-n) z.1.val,
    (remaining_core_exact reg routes xs p a b c d ctx n m h z).trans
      (advancePrepared reg routes xs p a b c d ctx n m h z.1).property⟩,
   ⟨dropRemaining z.2.val (m-n), by
     rw [z.2.property]
     exact drop_remaining_suffix (contextFaults reg routes xs p a b c d) n m h⟩)

def finishRemaining {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) : PrefixSources ι κ α :=
  runSchedules ctx.val.1 z.1.val.1.2.2 z.1.val.1.1 z.1.val.1.2.1 z.2.val

theorem remaining_advance_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (advanceRemaining reg routes xs p a b c d ctx n m h z).1 = advancePrepared reg routes xs p a b c d ctx n m h z.1 :=
  Subtype.ext (remaining_core_exact reg routes xs p a b c d ctx n m h z)

theorem remaining_advance_tail {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    (advanceRemaining reg routes xs p a b c d ctx n m h z).2.val = dropRemaining z.2.val (m-n) := rfl

theorem remaining_advance_identity {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    advanceRemaining reg routes xs p a b c d ctx n n (Nat.le_refl n) z = z :=
  remaining_unique reg routes xs p a b c d n _ _

theorem remaining_advance_compose {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m k : Nat) (hnm : n ≤ m) (hmk : m ≤ k) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    advanceRemaining reg routes xs p a b c d ctx m k hmk (advanceRemaining reg routes xs p a b c d ctx n m hnm z) =
      advanceRemaining reg routes xs p a b c d ctx n k (hnm.trans hmk) z :=
  remaining_unique reg routes xs p a b c d k _ _

theorem remaining_count_balance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    scheduleLength (takeRemaining z.2.val (m-n)) +
      scheduleLength (advanceRemaining reg routes xs p a b c d ctx n m h z).2.val = scheduleLength z.2.val := by
  have he := congrArg scheduleLength (remaining_partition z.2.val (m-n))
  rw [concat_schedule_length] at he
  exact he

theorem remaining_coverage_exact {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    scheduleCoverage z.2.val = z.1.val.2.2 :=
  (congrArg scheduleCoverage z.2.property).trans
    (congrArg (fun q : PrefixCheckpoint ι κ α => q.2.2) z.1.property).symm

theorem remaining_finish_matches {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n : Nat) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    finishRemaining reg routes xs p a b c d ctx n z = finishPrepared reg routes xs p a b c d ctx n z.1 := by
  unfold finishRemaining finishPrepared cachedFinish
  rw [z.2.property,prepared_faults_exact reg routes xs p a b c d ctx]

theorem remaining_finish_after_advance {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage)
    (ctx : PreparedContext reg routes xs p a b c d) (n m : Nat) (h : n ≤ m) (z : RemainingCheckpoint reg routes xs p a b c d n) :
    finishRemaining reg routes xs p a b c d ctx m (advanceRemaining reg routes xs p a b c d ctx n m h z) = finishRemaining reg routes xs p a b c d ctx n z := by
  rw [remaining_finish_matches reg routes xs p a b c d ctx m _,remaining_finish_matches reg routes xs p a b c d ctx n z,
    remaining_advance_matches reg routes xs p a b c d ctx n m h z]
  exact prepared_finish_after_advance reg routes xs p a b c d ctx n m h z.1

theorem actual_remaining_advance
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage)
    (ctx : PreparedContext reg KuuOSR77.actualRoutes xs p a b c d)
    (n m : Nat) (h : n ≤ m)
    (z : RemainingCheckpoint reg KuuOSR77.actualRoutes xs p a b c d n) :
    (advanceRemaining reg KuuOSR77.actualRoutes xs p a b c d ctx n m h z).1 =
      advancePrepared reg KuuOSR77.actualRoutes xs p a b c d ctx n m h z.1 :=
  remaining_advance_matches reg KuuOSR77.actualRoutes xs p a b c d ctx n m h z

end KuuOSR113
