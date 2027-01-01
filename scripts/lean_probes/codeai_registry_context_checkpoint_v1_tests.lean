import artifacts.«olean-r109».ContextCheckpointR109

namespace KuuOSR109
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let target := expectedPacket reg routes xs
  let endpoint : Packet Nat Nat Nat := (target.1 ++ [none],target.2)
  let rows : Packet Nat Nat Nat := (target.1,(target.2.1 ++ [[]],target.2.2))
  let pending : Packet Nat Nat Nat := (target.1,(target.2.1,target.2.2.1 ++ [[]],target.2.2.2))
  let cacheBad : Packet Nat Nat Nat := (target.1,(target.2.1,target.2.2.1,target.2.2.2 ++ [(999,none)]))
  let bad : Packet Nat Nat Nat := (target.1 ++ [none],(target.2.1 ++ [[]],target.2.2.1 ++ [[]],target.2.2.2 ++ [(999,none)]))
  let z := coverageOf []
  let cr := coverageOf [.rows]
  let ce := coverageOf [.endpoint]
  let cp := coverageOf [.pending]
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let budgets := List.range 13
  let faults := contextFaults reg routes xs
  let mk := canonicalCheckpoint reg routes xs
  let check := checkpointCheck reg routes xs
  let resume := resumeCheckpoint reg routes xs
  let f := faults pending rows endpoint cr ce
  let start := mk pending rows endpoint cr ce 0
  let first := mk pending rows endpoint cr ce 1
  let finish := mk pending rows endpoint cr ce 3
  let alteredLeft : PrefixCheckpoint Nat Nat Nat := ((endpoint,first.1.2.1,first.1.2.2),first.2)
  let alteredRight : PrefixCheckpoint Nat Nat Nat := ((first.1.1,target,first.1.2.2),first.2)
  let alteredOutside : PrefixCheckpoint Nat Nat Nat := ((first.1.1,first.1.2.1,target),first.2)
  let wrongCount : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1+1,first.2.2)
  let wrongFault : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1,(ce,z,cp))
  let expected := runSchedules target pending rows endpoint (leastSchedule f)
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R109 missing actual route"
  let some req := realFirst.2.head? | throwError "R109 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let realExpected := runSchedules real real realBad real
    (leastSchedule (contextFaults base realRoutes [[req]] real realBad real ce cr))
  let checks : List (String × Bool) := [
    ("zero_checkpoint", check pending rows endpoint cr ce 0 start &&
      decide (start.1 = (rows,endpoint,pending)) && decide (start.2.1 = 0)),
    ("first_checkpoint_exact", check pending rows endpoint cr ce 1 first &&
      decide (first.1 = (target,endpoint,pending)) && decide (first.2 = (1,(z,ce,cp)))),
    ("canonical_acceptance_matrix", refs.all (fun a => budgets.all (fun n =>
      check bad a endpoint cr ce n (mk bad a endpoint cr ce n)))),
    ("same_observation_wrong_state", decide (faults alteredLeft.1.2.2 alteredLeft.1.1 alteredLeft.1.2.1 cr ce = first.2.2) &&
      !(check pending rows endpoint cr ce 1 alteredLeft)),
    ("right_state_rejected", !(check pending rows endpoint cr ce 1 alteredRight)),
    ("outside_state_rejected", !(check pending rows endpoint cr ce 1 alteredOutside)),
    ("count_rejected", !(check pending rows endpoint cr ce 1 wrongCount)),
    ("equal_count_wrong_fault_mask", decide (inventoryCount wrongFault.2.2 = inventoryCount first.2.2) &&
      !(check pending rows endpoint cr ce 1 wrongFault)),
    ("resume_first_exact", decide (resume pending rows endpoint cr ce 1 first = some expected)),
    ("resume_state_rejected", decide (resume pending rows endpoint cr ce 1 alteredLeft = none)),
    ("resume_claims_rejected", decide (resume pending rows endpoint cr ce 1 wrongCount = none) &&
      decide (resume pending rows endpoint cr ce 1 wrongFault = none)),
    ("resume_all_budgets", budgets.all (fun n => decide
      (resume pending rows endpoint cr ce n (mk pending rows endpoint cr ce n) = some expected))),
    ("checkpoint_balance_matrix", refs.all (fun a => budgets.all (fun n =>
      let q := mk bad a endpoint cr ce n
      decide (q.2.1 + inventoryCount q.2.2 = inventoryCount (faults bad a endpoint cr ce))))),
    ("checkpoint_residual_matrix", refs.all (fun a => budgets.all (fun n =>
      let q := mk bad a endpoint cr ce n
      decide (inventoryCount q.2.2 = inventoryCount (faults bad a endpoint cr ce) - n)))),
    ("saturated_budget", check pending rows endpoint cr ce 9 finish &&
      decide (finish.2.1 = 3) && decide (finish.2.2 = emptyContextFaults) &&
      decide (resume pending rows endpoint cr ce 9 finish = some expected)),
    ("actual_checked_resume", checkpointCheck base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint &&
      decide (resumeCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint = some realExpected) &&
      packetCheck base realRoutes [[req]] (gluePacket realExpected.2.2 realExpected.1 realExpected.2.1 ce cr))]
  for (name, ok) in checks do
    unless ok do throwError "R109 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R109_COMPUTE " ++ payload.compress)

end KuuOSR109
