import artifacts.«olean-r114».UnitScheduleR114

namespace KuuOSR114
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113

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
  let f := contextFaults reg routes xs pending rows endpoint cr ce
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R114 missing actual route"
  let some req := realFirst.2.head? | throwError "R114 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let start := fun n => startRemaining reg routes xs pending rows endpoint cr ce prep n (cert n)
  let unit := advanceUnit reg routes xs pending rows endpoint cr ce prep
  let next := nextUnit reg routes xs pending rows endpoint cr ce prep
  let oldStep := advanceRemaining reg routes xs pending rows endpoint cr ce prep
  let finish := finishRemaining reg routes xs pending rows endpoint cr ce prep
  let samples : List ContextSchedule :=
    [([],[],[]),([.rows],[],[]),([],[.pending],[]),([],[],[.ids]),
      ([.rows,.rows],[.pending],[.values]),([.rows,.pending],[.endpoint,.ids],[.values])]
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let t := startRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 v
      match nextUnit base realRoutes [[req]] real realBad real ce cr ctx 0 t with
      | none => false
      | some out =>
        checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 out.1.val &&
        decide (out.2.val = suffixSchedule ctx.val.2 1)
  let checks : List (String × Bool) := [
    ("unit_head_exact", samples.all (fun s => decide ((unitSplit s).1 = takeRemaining s 1))),
    ("unit_tail_exact", samples.all (fun s => decide ((unitSplit s).2 = dropRemaining s 1))),
    ("unit_partition", samples.all (fun s => decide (concatSchedules (unitSplit s).1 (unitSplit s).2 = s))),
    ("unit_ready", samples.all (fun s => decide (unitReady s = decide (0 < scheduleLength s)))),
    ("unit_count", samples.all (fun s => decide (scheduleLength (unitSplit s).1 =
      if unitReady s then 1 else 0))),
    ("unit_empty", decide (unitReady ([],[],[]) = false) &&
      decide (unitSplit ([],[],[]) = (([],[],[]),([],[],[])))),
    ("priority_left", decide (unitSplit ([.rows,.pending],[.endpoint],[.ids]) =
      (([.rows],[],[]),([.pending],[.endpoint],[.ids])))),
    ("priority_right", decide (unitSplit ([],[.endpoint,.ids],[.rows]) =
      (([],[.endpoint],[]),([],[.ids],[.rows])))),
    ("priority_outside", decide (unitSplit ([],[],[.ids,.rows]) =
      (([],[],[.ids]),([],[],[.rows])))),
    ("unit_matches", budgets.all (fun n =>
      let u := unit n (start n)
      let v := oldStep n (n+1) (Nat.le_succ n) (start n)
      decide (u.1.val = v.1.val) && decide (u.2.val = v.2.val))),
    ("unit_tail", budgets.all (fun n => decide ((unit n (start n)).2.val = (start (n+1)).2.val))),
    ("unit_progress", budgets.all (fun n =>
      let t := start n
      match next n t with
      | none => decide (scheduleLength t.2.val = 0)
      | some out => decide (1 + scheduleLength out.2.val = scheduleLength t.2.val) &&
        decide (out.1.val.2.1 = t.1.val.2.1 + 1))),
    ("stop_budget", budgets.all (fun n => decide ((next n (start n)).isNone = decide (inventoryCount f ≤ n)))),
    ("finish_preserved", budgets.all (fun n => decide (finish (n+1) (unit n (start n)) = finish n (start n)))),
    ("next_admitted", budgets.all (fun n =>
      let t := start n
      match next n t with
      | none => decide (unitReady t.2.val = false) && decide (finish n t = t.1.val.1)
      | some out => decide (out.1.val = (start (n+1)).1.val) &&
        decide (out.2.val = (start (n+1)).2.val))),
    ("actual_next_unit", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R114 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R114_COMPUTE " ++ payload.compress)

end KuuOSR114
