import artifacts.«olean-r110».ContextAdvanceR110

namespace KuuOSR110
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109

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
  let wrongCount : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1+1,first.2.2)
  let wrongFault : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1,(ce,z,cp))
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R109 missing actual route"
  let some req := realFirst.2.head? | throwError "R109 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let adv := advanceCheckpoint reg routes xs pending rows endpoint cr ce
  let q := mk pending rows endpoint cr ce
  let small := [0,1,2,3,9]
  let realExpected : PrefixCheckpoint Nat (String × String) Nat :=
    canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 1
  let realAdvanceOk : Bool :=
    match advanceCheckpoint base realRoutes [[req]] real realBad real ce cr 0 1 realCheckpoint with
    | none => false
    | some out =>
      checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 out &&
      checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 realExpected
  let checks : List (String × Bool) := [
    ("prefix_segment_concat_matrix", refs.all (fun a => budgets.all (fun n => budgets.all (fun m =>
      let fi := faults bad a endpoint cr ce
      if n ≤ m then decide (concatSchedules (prefixSchedule fi n) (segmentSchedule fi n m) = prefixSchedule fi m) else true)))),
    ("segment_length_matrix", refs.all (fun a => budgets.all (fun n => budgets.all (fun m =>
      let fi := faults bad a endpoint cr ce
      if n ≤ m then decide (scheduleLength (segmentSchedule fi n m) =
        min m (inventoryCount fi) - min n (inventoryCount fi)) else true)))),
    ("advance_matrix", small.all (fun n => small.all (fun m =>
      if n ≤ m then decide (adv n m (q n) = some (q m)) else decide (adv n m (q n) = none)))),
    ("advance_zero", decide (adv 0 1 start = some first)),
    ("advance_identity", decide (adv 1 1 first = some first)),
    ("advance_reverse", decide (adv 3 1 finish = none)),
    ("advance_wrong_state", decide (adv 1 2 alteredRight = none)),
    ("advance_wrong_count", decide (adv 1 2 wrongCount = none)),
    ("advance_wrong_mask", decide (inventoryCount wrongFault.2.2 = inventoryCount first.2.2) &&
      decide (adv 1 2 wrongFault = none)),
    ("advance_wrong_same_observation", decide (faults alteredLeft.1.2.2 alteredLeft.1.1 alteredLeft.1.2.1 cr ce = first.2.2) &&
      decide (adv 1 2 alteredLeft = none)),
    ("advance_composition_matrix", small.all (fun n => small.all (fun m => small.all (fun k =>
      if n ≤ m ∧ m ≤ k then decide ((adv n m (q n)).bind (adv m k) = adv n k (q n)) else true)))),
    ("resume_after_advance", decide (resume pending rows endpoint cr ce 1 first =
      resume pending rows endpoint cr ce 2 (q 2)) && decide (adv 1 2 first = some (q 2))),
    ("count_delta", small.all (fun n => small.all (fun m =>
      if n ≤ m then decide ((q n).2.1 + scheduleLength (segmentSchedule f n m) = (q m).2.1) else true))),
    ("saturated_segment", decide (adv 3 9 finish = some finish) && decide (scheduleLength (segmentSchedule f 3 9) = 0)),
    ("output_faults", check pending rows endpoint cr ce 2 (q 2) &&
      decide ((q 2).2.2 = faults (q 2).1.2.2 (q 2).1.1 (q 2).1.2.1 cr ce)),
    ("actual_checked_advance", realAdvanceOk)]
  for (name, ok) in checks do
    unless ok do throwError "R110 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R110_COMPUTE " ++ payload.compress)

end KuuOSR110
