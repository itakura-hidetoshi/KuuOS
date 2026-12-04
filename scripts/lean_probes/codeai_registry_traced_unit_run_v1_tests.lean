import artifacts.«olean-r116».TracedUnitRunR116

namespace KuuOSR116
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114 KuuOSR115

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
  let cr := coverageOf [.rows]
  let ce := coverageOf [.endpoint]
  let budgets := List.range 13
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R116 missing actual route"
  let some req := realFirst.2.head? | throwError "R116 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let start := fun n => startRemaining reg routes xs pending rows endpoint cr ce prep n (cert n)
  let run := runTraced reg routes xs pending rows endpoint cr ce prep
  let plain := runUnits reg routes xs pending rows endpoint cr ce prep
  let finish := finishRemaining reg routes xs pending rows endpoint cr ce prep
  let samples : List ContextSchedule :=
    [([],[],[]),([.rows],[],[]),([],[.pending],[]),([],[],[.ids]),
      ([.rows,.rows],[.pending],[.values]),([.rows,.pending],[.endpoint,.ids],[.values])]
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let z := startRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 v
      let t := runTraced base realRoutes [[req]] real realBad real ce cr ctx (scheduleLength z.2.val) 0 z
      checkpointCheck base realRoutes [[req]] real realBad real ce cr t.1.1 t.1.2.1.val &&
      decide (t.2 = linearSchedule z.2.val) && decide (t.1.2.2.val = ([],[],[]))
  let checks : List (String × Bool) := [
    ("linear_count", samples.all (fun s => decide ((linearSchedule s).length = scheduleLength s))),
    ("linear_unit_partition", samples.all (fun s => decide (linearSchedule (unitSplit s).1 ++ linearSchedule (unitSplit s).2 = linearSchedule s))),
    ("domain_identity", decide (linearSchedule ([.rows],[],[]) ≠ linearSchedule ([],[.rows],[]))),
    ("reject_reordered", let s : ContextSchedule := ([.rows,.pending],[.endpoint],[]); let t := (linearSchedule s).reverse; decide (t.length = (linearSchedule s).length) && !traceCheck s 9 t),
    ("reject_wrong_domain", !traceCheck ([.rows],[],[]) 1 (linearSchedule ([],[.rows],[]))),
    ("zero_trace", budgets.all (fun n => decide ((run 0 n (start n)).2 = []))),
    ("result_matrix", budgets.all (fun n => budgets.all (fun k => let t := run k n (start n); let u := plain k n (start n); decide (t.1.1 = u.1) && decide (t.1.2.1.val = u.2.1.val) && decide (t.1.2.2.val = u.2.2.val)))),
    ("trace_prefix_matrix", budgets.all (fun n => budgets.all (fun k => decide ((run k n (start n)).2 = (linearSchedule (start n).2.val).take k)))),
    ("trace_suffix_matrix", budgets.all (fun n => budgets.all (fun k => decide (linearSchedule (run k n (start n)).1.2.2.val = (linearSchedule (start n).2.val).drop k)))),
    ("trace_partition_matrix", budgets.all (fun n => budgets.all (fun k => let t := run k n (start n); decide (t.2 ++ linearSchedule t.1.2.2.val = linearSchedule (start n).2.val)))),
    ("trace_count_matrix", budgets.all (fun n => budgets.all (fun k => decide ((run k n (start n)).2.length = min k (scheduleLength (start n).2.val))))),
    ("trace_compose_matrix", budgets.all (fun n => [0,1,2,5].all (fun k => [0,1,2,5].all (fun l => let t := run k n (start n); let u := run l t.1.1 t.1.2; decide (t.2 ++ u.2 = (run (k+l) n (start n)).2))))),
    ("trace_check_matrix", budgets.all (fun n => budgets.all (fun k => traceCheck (start n).2.val k (run k n (start n)).2))),
    ("full_trace", budgets.all (fun n => let z := start n; decide ((run (scheduleLength z.2.val) n z).2 = linearSchedule z.2.val))),
    ("full_final", budgets.all (fun n => let z := start n; decide ((run (scheduleLength z.2.val) n z).1.2.1.val.1 = finish n z))),
    ("actual_trace_complete", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R116 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R116_COMPUTE " ++ payload.compress)

end KuuOSR116
