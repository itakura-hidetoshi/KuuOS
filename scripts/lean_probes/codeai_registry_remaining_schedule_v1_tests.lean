import artifacts.«olean-r113».RemainingScheduleR113

namespace KuuOSR113
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112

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
  let cr := coverageOf [.rows]
  let ce := coverageOf [.endpoint]
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let budgets := List.range 13
  let faults := contextFaults reg routes xs
  let f := faults pending rows endpoint cr ce
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R113 missing actual route"
  let some req := realFirst.2.head? | throwError "R113 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let start := fun n => startRemaining reg routes xs pending rows endpoint cr ce prep n (cert n)
  let step := advanceRemaining reg routes xs pending rows endpoint cr ce prep
  let oldStep := advancePrepared reg routes xs pending rows endpoint cr ce prep
  let finish := finishRemaining reg routes xs pending rows endpoint cr ce prep
  let oldFinish := finishPrepared reg routes xs pending rows endpoint cr ce prep
  let enter := admitRemaining reg routes xs pending rows endpoint cr ce
  let small := [0,1,2,3,9]
  let fullMask : ContextFaultInventory := (coverageOf [.rows,.pending],coverageOf [.endpoint],coverageOf [.ids])
  let full := leastSchedule fullMask
  let wrongOrder : ContextSchedule := (full.1.reverse,full.2)
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let t := startRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 v
      let out := advanceRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 1 (by decide) t
      checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 out.1.val &&
      decide (out.2.val = suffixSchedule ctx.val.2 1)
  let checks : List (String × Bool) := [
    ("remaining_partition_matrix", budgets.all (fun n => budgets.all (fun b =>
      let s := suffixSchedule fullMask n
      decide (concatSchedules (takeRemaining s b) (dropRemaining s b) = s)))),
    ("take_remaining_matrix", refs.all (fun a => budgets.all (fun n => budgets.all (fun m =>
      if n ≤ m then
        let g := faults bad a endpoint cr ce
        decide (takeRemaining (suffixSchedule g n) (m-n) = segmentSchedule g n m)
      else true)))),
    ("drop_remaining_matrix", refs.all (fun a => budgets.all (fun n => budgets.all (fun m =>
      if n ≤ m then
        let g := faults bad a endpoint cr ce
        decide (dropRemaining (suffixSchedule g n) (m-n) = suffixSchedule g m)
      else true)))),
    ("same_coverage_different_order", decide (wrongOrder ≠ full) &&
      decide (scheduleCoverage wrongOrder = scheduleCoverage full) &&
      decide (scheduleLength wrongOrder = scheduleLength full)),
    ("admit_exact_remaining", (enter 0 (cert 0) (start 0).2.val).isSome),
    ("reject_wrong_remaining", (enter 0 (cert 0) ([],[],[])).isNone &&
      (enter 1 (cert 1) (start 0).2.val).isNone),
    ("reject_reordered_remaining", let cm := coverageOf [.rows,.pending]
      let ff := faults bad bad target cm ce
      let ss := suffixSchedule ff 0
      let zz := certifiedCanonical reg routes xs bad bad target cm ce 0
      let rr : ContextSchedule := (ss.1.reverse,ss.2)
      decide (rr ≠ ss) && decide (scheduleCoverage rr = scheduleCoverage ss) &&
      (admitRemaining reg routes xs bad bad target cm ce 0 zz rr).isNone),
    ("remaining_advance_matches", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((step n m h (start n)).1.val = (oldStep n m h (cert n)).val) else true))),
    ("remaining_tail_matches", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((step n m h (start n)).2.val = (start m).2.val) else true))),
    ("remaining_identity", small.all (fun n =>
      let out := step n n (Nat.le_refl n) (start n)
      decide (out.1.val = (start n).1.val) && decide (out.2.val = (start n).2.val))),
    ("remaining_composition", small.all (fun n => small.all (fun m => small.all (fun k =>
      if h : n ≤ m ∧ m ≤ k then
        let x := step m k h.2 (step n m h.1 (start n))
        let y := step n k (h.1.trans h.2) (start n)
        decide (x.1.val = y.1.val) && decide (x.2.val = y.2.val)
      else true)))),
    ("remaining_count", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then
        decide (scheduleLength (takeRemaining (start n).2.val (m-n)) +
          scheduleLength (step n m h (start n)).2.val = scheduleLength (start n).2.val)
      else true))),
    ("remaining_coverage", small.all (fun n =>
      decide (scheduleCoverage (start n).2.val = (start n).1.val.2.2) &&
      decide (scheduleLength (start n).2.val = inventoryCount f - n))),
    ("remaining_finish_matches", small.all (fun n => decide (finish n (start n) = oldFinish n (cert n)))),
    ("remaining_finish_after_advance", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide (finish m (step n m h (start n)) = finish n (start n)) else true))),
    ("actual_remaining_advance", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R113 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R113_COMPUTE " ++ payload.compress)

end KuuOSR113
