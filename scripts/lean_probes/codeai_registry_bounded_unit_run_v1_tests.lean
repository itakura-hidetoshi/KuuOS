import artifacts.«olean-r115».BoundedUnitRunR115

namespace KuuOSR115
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114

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
  let some realFirst := realRoutes.head? | throwError "R115 missing actual route"
  let some req := realFirst.2.head? | throwError "R115 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let start := fun n => startRemaining reg routes xs pending rows endpoint cr ce prep n (cert n)
  let run := runUnits reg routes xs pending rows endpoint cr ce prep
  let complete := runAllUnits reg routes xs pending rows endpoint cr ce prep
  let next := nextUnit reg routes xs pending rows endpoint cr ce prep
  let finish := finishRemaining reg routes xs pending rows endpoint cr ce prep
  let batch := advanceRemaining reg routes xs pending rows endpoint cr ce prep
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let z := startRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 v
      let out := runAllUnits base realRoutes [[req]] real realBad real ce cr ctx 0 z
      checkpointCheck base realRoutes [[req]] real realBad real ce cr out.1 out.2.1.val &&
      decide (out.2.2.val = ([],[],[])) &&
      (nextUnit base realRoutes [[req]] real realBad real ce cr ctx out.1 out.2).isNone
  let checks : List (String × Bool) := [
    ("zero_fuel", budgets.all (fun n => let t := run 0 n (start n); decide (t.1 = n) && decide (t.2.1.val = (start n).1.val) && decide (t.2.2.val = (start n).2.val))),
    ("stop_without_fuel", budgets.all (fun n => decide (unitReady (run 0 n (start n)).2.2.val = unitReady (start n).2.val))),
    ("index_matrix", budgets.all (fun n => budgets.all (fun k => decide ((run k n (start n)).1 = n + min k (scheduleLength (start n).2.val))))),
    ("remaining_length_matrix", budgets.all (fun n => budgets.all (fun k => decide (scheduleLength (run k n (start n)).2.2.val = scheduleLength (start n).2.val - k)))),
    ("stop_matrix", budgets.all (fun n => budgets.all (fun k => decide (unitReady (run k n (start n)).2.2.val = false) == decide (scheduleLength (start n).2.val ≤ k)))),
    ("canonical_matrix", budgets.all (fun n => budgets.all (fun k => let t := run k n (start n); decide (t.2.1.val = (start t.1).1.val) && decide (t.2.2.val = (start t.1).2.val)))),
    ("finish_invariant", budgets.all (fun n => budgets.all (fun k => let t := run k n (start n); decide (finish t.1 t.2 = finish n (start n))))),
    ("batch_equivalence", budgets.all (fun n => budgets.all (fun k => let z := start n; let t := run k n z; let m := n + min k (scheduleLength z.2.val); let q := batch n m (Nat.le_add_right n _) z; decide (t.2.1.val = q.1.val) && decide (t.2.2.val = q.2.val)))),
    ("composition_matrix", budgets.all (fun n => [0,1,2,5].all (fun k => [0,1,2,5].all (fun l => let a := run k n (start n); let b := run l a.1 a.2; let c := run (k+l) n (start n); decide (b.1 = c.1) && decide (b.2.1.val = c.2.1.val) && decide (b.2.2.val = c.2.2.val))))),
    ("full_index", budgets.all (fun n => decide ((complete n (start n)).1 = n + scheduleLength (start n).2.val))),
    ("full_empty", budgets.all (fun n => decide ((complete n (start n)).2.2.val = ([],[],[])))),
    ("full_next_none", budgets.all (fun n => let t := complete n (start n); (next t.1 t.2).isNone)),
    ("full_final", budgets.all (fun n => decide ((complete n (start n)).2.1.val.1 = finish n (start n)))),
    ("over_budget", budgets.all (fun n => let a := complete n (start n); let b := run (inventoryCount f + 3) n (start n); decide (a.1 = b.1) && decide (a.2.1.val = b.2.1.val) && decide (a.2.2.val = b.2.2.val))),
    ("stopped_idempotent", budgets.all (fun n => let a := complete n (start n); let b := run 9 a.1 a.2; decide (a.1 = b.1) && decide (a.2.1.val = b.2.1.val) && decide (a.2.2.val = b.2.2.val))),
    ("actual_run_all", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R115 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R115_COMPUTE " ++ payload.compress)

end KuuOSR115
