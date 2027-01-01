import artifacts.«olean-r99».BoundedRepairR99

/- R99 candidate controls: preserve partial result and actual transition count. -/
namespace KuuOSR99
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let run := runRepair reg routes xs
  let defect := packetDefect reg routes xs
  let badCache := p.2.2.2.map (fun r => (r.1+1,none))
  let q0 : Packet Nat Nat Nat := (p.1.drop 1,([],xs,badCache))
  let q1 : Packet Nat Nat Nat := (q0.1,(p.2.1,xs,badCache))
  let q2 : Packet Nat Nat Nat := (q0.1,(p.2.1,p.2.2.1,badCache))
  let q3 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,badCache))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let r0 := run 0 q0
  let r1 := run 1 q0
  let r2 := run 2 q0
  let r3 := run 3 q0
  let r4 := run 4 q0
  let r5 := run 5 q0
  let r8 := run 8 q0
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let blockedRun := runRepair reg routes blockedXs 5 blocked
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R99 missing actual route"
  let some req := first.2.head? | throwError "R99 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let realRun := runRepair base realRoutes realXs 5 realBad
  let checks : List (String × Bool) := [
    ("zero_budget_exact", decide (r0.1 = 0) && decide (r0.2 = q0)),
    ("one_step_exact", decide (r1.1 = 1) && decide (r1.2 = q1)),
    ("two_steps_exact", decide (r2.1 = 2) && decide (r2.2 = q2)),
    ("three_steps_exact", decide (r3.1 = 3) && decide (r3.2 = q3)),
    ("four_steps_exact", decide (r4.1 = 4) && decide (r4.2 = p)),
    ("five_budget_early_stop", decide (r5.1 = 4) && decide (r5.2 = p)),
    ("extra_budget_stable", decide (r8.1 = r5.1) && decide (r8.2 = r5.2)),
    ("partial_rejected", !(packetCheck reg routes xs r3.2) && decide (r3.1 = 3)),
    ("complete_accepted", packetCheck reg routes xs r4.2 && packetCheck reg routes xs r5.2),
    ("residual_measure_sequence", decide ([defect r0.2,defect r1.2,defect r2.2,defect r3.2,defect r4.2] = [5,4,3,2,0])),
    ("count_plus_residual_bound", decide (r3.1 + defect r3.2 ≤ defect q0) && decide (r4.1 + defect r4.2 ≤ defect q0)),
    ("accepted_stops_zero", decide ((run 5 p).1 = 0) && decide ((run 5 p).2 = p)),
    ("single_defect_one_step", decide ((run 5 endpoint).1 = 1) && decide ((run 5 endpoint).2 = p)),
    ("valid_blocked_stops_zero", decide (blockedRun.1 = 0) && decide (blockedRun.2 = blocked)),
    ("actual_repair_count", decide (realRun.1 = 1)),
    ("actual_repair_accepted", decide (realRun.2 = real) && packetCheck base realRoutes realXs realRun.2)]
  for (name, ok) in checks do
    unless ok do throwError "R99 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R99_COMPUTE " ++ payload.compress)

end KuuOSR99
