import artifacts.«olean-r108».ContextPrefixR108

namespace KuuOSR108
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107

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
  let full := coverageOf [.rows,.pending,.endpoint,.ids]
  let masks := ([false,true].flatMap (fun r => [false,true].flatMap (fun p =>
    [false,true].flatMap (fun e => [false,true].map (fun k => (⟨r,p,e,k⟩ : RepairCoverage))))))
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let budgets := List.range 13
  let faults := contextFaults reg routes xs
  let after := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) (n : Nat) =>
    let f := faults p a b c d
    let q := runSchedules target p a b (prefixSchedule f n)
    faults q.2.2 q.1 q.2.1 c d
  let success := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) (n : Nat) =>
    let q := runSchedules target p a b (prefixSchedule (faults p a b c d) n)
    let g := gluePacket q.2.2 q.1 q.2.1 c d
    packetCheck reg routes xs g &&
      decide (selectRepairBlocks g q.1 c = g) &&
      decide (selectRepairBlocks g q.2.1 d = g) &&
      decide (selectRepairBlocks g q.2.2 (outsideCoverage c d) = g)
  let f := faults pending rows endpoint cr ce
  let worst := faults bad bad bad full full
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R108 missing actual route"
  let some req := first.2.head? | throwError "R108 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realFault := contextFaults base realRoutes [[req]] real realBad real ce cr
  let realFixed := runSchedules real real realBad real (prefixSchedule realFault 1)
  let checks : List (String × Bool) := [
    ("zero_prefix_identity", decide (prefixSchedule f 0 = (([],[],[]) : ContextSchedule)) &&
      decide (after pending rows endpoint cr ce 0 = f)),
    ("scope_partition_matrix", masks.all (fun m => budgets.all (fun n =>
      decide (subtractScope m (coverageOf ((scopeSchedule m).take n)) =
        coverageOf ((scopeSchedule m).drop n))))),
    ("scope_prefix_count_matrix", masks.all (fun m => budgets.all (fun n =>
      decide (((scopeSchedule m).take n).length = min n (scopeCount m))))),
    ("left_first", decide (after pending rows endpoint cr ce 1 = (z,ce,cp))),
    ("right_second", decide (after pending rows endpoint cr ce 2 = (z,z,cp))),
    ("outside_third", decide (after pending rows endpoint cr ce 3 = emptyContextFaults)),
    ("overlap_one_left_residual", decide (after target rows rows cr cr 1 = (z,cr,z))),
    ("overlap_two_accept", !(success target rows rows cr cr 1) && success target rows rows cr cr 2),
    ("worst_eight_count", budgets.all (fun n => decide (scheduleLength (prefixSchedule worst n) = min n 8))),
    ("worst_residual_counts", budgets.all (fun n => decide (inventoryCount (after bad bad bad full full n) = 8-n))),
    ("seven_rejected_eight_accepted", !(success bad bad bad full full 7) && success bad bad bad full full 8),
    ("prefix_suffix_concat_matrix", masks.all (fun m => budgets.all (fun n =>
      let k : ContextFaultInventory := (m,full,cp)
      decide (concatSchedules (prefixSchedule k n) (suffixSchedule k n) = leastSchedule k)))),
    ("residual_exact_observation", refs.all (fun a => budgets.all (fun n =>
      let k := faults bad a endpoint cr ce
      decide (after bad a endpoint cr ce n = scheduleCoverage (suffixSchedule k n))))),
    ("prefix_resume_equal", budgets.all (fun n =>
      let q := runSchedules target pending rows endpoint (prefixSchedule f n)
      decide (runSchedules target q.2.2 q.1 q.2.1 (suffixSchedule f n) =
        runSchedules target pending rows endpoint (leastSchedule f)))),
    ("budget_success_matrix", refs.all (fun a => budgets.all (fun n =>
      decide (success bad a endpoint cr ce n = decide (inventoryCount (faults bad a endpoint cr ce) ≤ n))))),
    ("actual_prefix_one", decide (scheduleLength (prefixSchedule realFault 1) = 1) &&
      decide (contextFaults base realRoutes [[req]] realFixed.2.2 realFixed.1 realFixed.2.1 ce cr = emptyContextFaults) &&
      packetCheck base realRoutes [[req]] (gluePacket realFixed.2.2 realFixed.1 realFixed.2.1 ce cr))]
  for (name, ok) in checks do
    unless ok do throwError "R108 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R108_COMPUTE " ++ payload.compress)

end KuuOSR108
