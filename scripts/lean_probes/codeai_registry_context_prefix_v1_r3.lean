import artifacts.«olean-r107».ContextScheduleR107

/- R108 candidate. Prefixes of the exact R107 schedule, left then right then
outside. Fixed target and scopes, pure copies, no live execution authority.
The budget counts unit replacements, not wall time or arbitrary actions. -/
namespace KuuOSR108
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107
universe u v w

def prefixSchedule (f : ContextFaultInventory) (n : Nat) : ContextSchedule :=
  ((scopeSchedule f.1).take n,
    (scopeSchedule f.2.1).take (n - scopeCount f.1),
    (scopeSchedule f.2.2).take (n - scopeCount f.1 - scopeCount f.2.1))

def suffixSchedule (f : ContextFaultInventory) (n : Nat) : ContextSchedule :=
  ((scopeSchedule f.1).drop n,
    (scopeSchedule f.2.1).drop (n - scopeCount f.1),
    (scopeSchedule f.2.2).drop (n - scopeCount f.1 - scopeCount f.2.1))

def concatSchedules (s u : ContextSchedule) : ContextSchedule :=
  (s.1 ++ u.1,s.2.1 ++ u.2.1,s.2.2 ++ u.2.2)

theorem scope_schedule_le_four (f : RepairCoverage) :
    (scopeSchedule f).length ≤ 4 := by
  rcases f with ⟨r,p,e,k⟩
  cases r <;> cases p <;> cases e <;> cases k <;> decide

theorem scope_prefix_certificate (f : RepairCoverage) (n : Nat) :
    subtractScope f (coverageOf ((scopeSchedule f).take n)) =
      coverageOf ((scopeSchedule f).drop n) ∧
    scopeCount (coverageOf ((scopeSchedule f).take n)) = ((scopeSchedule f).take n).length ∧
    scopeCount (coverageOf ((scopeSchedule f).drop n)) = ((scopeSchedule f).drop n).length := by
  by_cases h : 4 ≤ n
  · have hl : (scopeSchedule f).length ≤ n := (scope_schedule_le_four f).trans h
    rw [List.take_of_length_le hl,List.drop_of_length_le hl,scope_schedule_coverage]
    exact ⟨(scope_residual_empty_iff f f).mpr (scope_includes_self f),
      (scope_schedule_length f).symm,rfl⟩
  · have hn : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 := by omega
    rcases hn with h0 | h1 | h2 | h3 <;> subst n <;>
      rcases f with ⟨r,p,e,k⟩ <;>
      cases r <;> cases p <;> cases e <;> cases k <;> decide

theorem scope_prefix_residual (f : RepairCoverage) (n : Nat) :
    subtractScope f (coverageOf ((scopeSchedule f).take n)) =
      coverageOf ((scopeSchedule f).drop n) :=
  (scope_prefix_certificate f n).1

theorem scope_prefix_length (f : RepairCoverage) (n : Nat) :
    ((scopeSchedule f).take n).length = min n (scopeCount f) := by
  have h := congrArg (fun l : List RepairField => l.length) (List.take_append_drop n (scopeSchedule f))
  simp only [List.length_append,List.length_drop,scope_schedule_length] at h
  by_cases hn : n ≤ scopeCount f
  · rw [Nat.min_eq_left hn]
    omega
  · have hn' : scopeCount f ≤ n := by omega
    rw [Nat.min_eq_right hn']
    omega

theorem scope_prefix_balance (f : RepairCoverage) (n : Nat) :
    ((scopeSchedule f).take n).length +
      scopeCount (subtractScope f (coverageOf ((scopeSchedule f).take n))) = scopeCount f := by
  rw [scope_prefix_residual,(scope_prefix_certificate f n).2.2]
  have h := congrArg (fun l : List RepairField => l.length) (List.take_append_drop n (scopeSchedule f))
  simpa only [List.length_append,scope_schedule_length] using h

theorem split_budget_min (n a b : Nat) :
    min n a + min (n - a) b = min n (a + b) := by
  by_cases ha : n ≤ a
  · have hz : n - a = 0 := Nat.sub_eq_zero_of_le ha
    have hab : n ≤ a + b := by omega
    rw [Nat.min_eq_left ha,hz,Nat.min_eq_left (Nat.zero_le b),Nat.min_eq_left hab]
    exact Nat.add_zero n
  · have ha' : a ≤ n := by omega
    by_cases hb : n - a ≤ b
    · have hab : n ≤ a + b := by omega
      rw [Nat.min_eq_right ha',Nat.min_eq_left hb,Nat.min_eq_left hab]
      omega
    · have hb' : b ≤ n - a := by omega
      have hab : a + b ≤ n := by omega
      rw [Nat.min_eq_right ha',Nat.min_eq_right hb',Nat.min_eq_right hab]

theorem prefix_schedule_length (f : ContextFaultInventory) (n : Nat) :
    scheduleLength (prefixSchedule f n) = min n (inventoryCount f) := by
  change ((scopeSchedule f.1).take n).length +
    ((scopeSchedule f.2.1).take (n - scopeCount f.1)).length +
    ((scopeSchedule f.2.2).take (n - scopeCount f.1 - scopeCount f.2.1)).length =
      min n (scopeCount f.1 + scopeCount f.2.1 + scopeCount f.2.2)
  simp only [scope_prefix_length,Nat.sub_sub]
  rw [split_budget_min n (scopeCount f.1) (scopeCount f.2.1)]
  exact split_budget_min n (scopeCount f.1 + scopeCount f.2.1) (scopeCount f.2.2)

theorem prefix_suffix_concat (f : ContextFaultInventory) (n : Nat) :
    concatSchedules (prefixSchedule f n) (suffixSchedule f n) = leastSchedule f :=
  Prod.ext (List.take_append_drop n (scopeSchedule f.1))
    (Prod.ext (List.take_append_drop (n - scopeCount f.1) (scopeSchedule f.2.1))
      (List.take_append_drop (n - scopeCount f.1 - scopeCount f.2.1) (scopeSchedule f.2.2)))

theorem prefix_residual_exact (f : ContextFaultInventory) (n : Nat) :
    residualInventory f (scheduleCoverage (prefixSchedule f n)) =
      scheduleCoverage (suffixSchedule f n) :=
  Prod.ext (scope_prefix_residual f.1 n)
    (Prod.ext (scope_prefix_residual f.2.1 (n - scopeCount f.1))
      (scope_prefix_residual f.2.2 (n - scopeCount f.1 - scopeCount f.2.1)))

theorem prefix_count_balance (f : ContextFaultInventory) (n : Nat) :
    scheduleLength (prefixSchedule f n) +
      inventoryCount (residualInventory f (scheduleCoverage (prefixSchedule f n))) =
        inventoryCount f := by
  have hl := scope_prefix_balance f.1 n
  have hr := scope_prefix_balance f.2.1 (n - scopeCount f.1)
  have ho := scope_prefix_balance f.2.2 (n - scopeCount f.1 - scopeCount f.2.1)
  change (((scopeSchedule f.1).take n).length +
    ((scopeSchedule f.2.1).take (n - scopeCount f.1)).length +
    ((scopeSchedule f.2.2).take (n - scopeCount f.1 - scopeCount f.2.1)).length) +
      (scopeCount (subtractScope f.1 (coverageOf ((scopeSchedule f.1).take n))) +
       scopeCount (subtractScope f.2.1 (coverageOf ((scopeSchedule f.2.1).take (n - scopeCount f.1)))) +
       scopeCount (subtractScope f.2.2 (coverageOf ((scopeSchedule f.2.2).take (n - scopeCount f.1 - scopeCount f.2.1))))) =
      scopeCount f.1 + scopeCount f.2.1 + scopeCount f.2.2
  omega

theorem prefix_residual_count (f : ContextFaultInventory) (n : Nat) :
    inventoryCount (residualInventory f (scheduleCoverage (prefixSchedule f n))) =
      inventoryCount f - n := by
  have h := prefix_count_balance f n
  rw [prefix_schedule_length] at h
  by_cases hn : n ≤ inventoryCount f
  · rw [Nat.min_eq_left hn] at h
    omega
  · have hn' : inventoryCount f ≤ n := by omega
    rw [Nat.min_eq_right hn'] at h
    omega

theorem scope_count_zero_iff (f : RepairCoverage) :
    scopeCount f = 0 ↔ f = emptyScope := by
  rcases f with ⟨r,p,e,k⟩
  cases r <;> cases p <;> cases e <;> cases k <;> decide

theorem inventory_count_zero_iff (f : ContextFaultInventory) :
    inventoryCount f = 0 ↔ f = emptyContextFaults := by
  constructor
  · intro h
    change scopeCount f.1 + scopeCount f.2.1 + scopeCount f.2.2 = 0 at h
    have hl : scopeCount f.1 = 0 := by omega
    have hr : scopeCount f.2.1 = 0 := by omega
    have ho : scopeCount f.2.2 = 0 := by omega
    exact Prod.ext ((scope_count_zero_iff f.1).mp hl)
      (Prod.ext ((scope_count_zero_iff f.2.1).mp hr) ((scope_count_zero_iff f.2.2).mp ho))
  · intro h
    subst f
    rfl

theorem run_concat_schedules {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (s u : ContextSchedule) :
    let q := runSchedules target p a b s
    runSchedules target p a b (concatSchedules s u) =
      runSchedules target q.2.2 q.1 q.2.1 u :=
  Prod.ext (apply_fields_append target s.1 u.1 a)
    (Prod.ext (apply_fields_append target s.2.1 u.2.1 b)
      (apply_fields_append target s.2.2 u.2.2 p))

theorem run_prefix_then_suffix {ι : Type w} {κ : Type v} {α : Type u}
    (target p a b : Packet ι κ α) (f : ContextFaultInventory) (n : Nat) :
    let q := runSchedules target p a b (prefixSchedule f n)
    runSchedules target q.2.2 q.1 q.2.1 (suffixSchedule f n) =
      runSchedules target p a b (leastSchedule f) := by
  have h := run_concat_schedules target p a b (prefixSchedule f n) (suffixSchedule f n)
  rw [prefix_suffix_concat] at h
  exact h.symm

theorem observed_prefix_faults {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :
    let f := contextFaults reg routes xs p a b c d
    let q := runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule f n)
    contextFaults reg routes xs q.2.2 q.1 q.2.1 c d = scheduleCoverage (suffixSchedule f n) := by
  exact (schedule_residual_exact reg routes xs p a b c d (prefixSchedule (contextFaults reg routes xs p a b c d) n)).trans
    (prefix_residual_exact (contextFaults reg routes xs p a b c d) n)

theorem observed_prefix_count {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :
    let f := contextFaults reg routes xs p a b c d
    let q := runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule f n)
    inventoryCount (contextFaults reg routes xs q.2.2 q.1 q.2.1 c d) = inventoryCount f - n := by
  change inventoryCount (contextFaults reg routes xs
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.2
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).1
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.1 c d) =
      inventoryCount (contextFaults reg routes xs p a b c d) - n
  rw [show contextFaults reg routes xs
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.2
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).1
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.1 c d =
      residualInventory (contextFaults reg routes xs p a b c d) (scheduleCoverage (prefixSchedule (contextFaults reg routes xs p a b c d) n)) from
        schedule_residual_exact reg routes xs p a b c d (prefixSchedule (contextFaults reg routes xs p a b c d) n)]
  exact prefix_residual_count (contextFaults reg routes xs p a b c d) n

theorem prefix_accepted_iff_budget {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat) :
    ScheduleAccepted reg routes xs p a b c d (prefixSchedule (contextFaults reg routes xs p a b c d) n) ↔
      inventoryCount (contextFaults reg routes xs p a b c d) ≤ n := by
  rw [schedule_accepted_iff,← residual_inventory_empty_iff,← inventory_count_zero_iff,prefix_residual_count]
  omega

theorem prefix_active_progress {ι : Type w} {κ : Type v} {α : Type u}
    [DecidableEq ι] [DecidableEq κ] [DecidableEq α]
    (reg : Registry κ α) (routes : List (ι × Batch κ α)) (xs : List (Batch κ α))
    (p a b : Packet ι κ α) (c d : RepairCoverage) (n : Nat)
    (h : n < inventoryCount (contextFaults reg routes xs p a b c d)) :
    let f := contextFaults reg routes xs p a b c d
    let q := runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule f n)
    let r := runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule f (n+1))
    inventoryCount (contextFaults reg routes xs r.2.2 r.1 r.2.1 c d) + 1 =
      inventoryCount (contextFaults reg routes xs q.2.2 q.1 q.2.1 c d) := by
  have hq := observed_prefix_count reg routes xs p a b c d n
  have hr := observed_prefix_count reg routes xs p a b c d (n+1)
  change inventoryCount (contextFaults reg routes xs
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) (n+1))).2.2
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) (n+1))).1
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) (n+1))).2.1 c d) + 1 =
      inventoryCount (contextFaults reg routes xs
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.2
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).1
    (runSchedules (expectedPacket reg routes xs) p a b (prefixSchedule (contextFaults reg routes xs p a b c d) n)).2.1 c d)
  rw [hr,hq]
  omega

theorem actual_prefix_budget_iff
    (reg : Registry (String × String) Nat) (xs : List (Batch (String × String) Nat))
    (p a b : Packet Nat (String × String) Nat) (c d : RepairCoverage) (n : Nat) :
    ScheduleAccepted reg KuuOSR77.actualRoutes xs p a b c d
      (prefixSchedule (contextFaults reg KuuOSR77.actualRoutes xs p a b c d) n) ↔
      inventoryCount (contextFaults reg KuuOSR77.actualRoutes xs p a b c d) ≤ n :=
  prefix_accepted_iff_budget reg KuuOSR77.actualRoutes xs p a b c d n

end KuuOSR108
