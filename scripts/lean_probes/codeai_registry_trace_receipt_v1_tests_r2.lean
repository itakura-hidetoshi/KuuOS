import artifacts.«olean-r117».TraceReceiptR117

namespace KuuOSR117
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111 KuuOSR112 KuuOSR113 KuuOSR114 KuuOSR115 KuuOSR116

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
  let some realFirst := realRoutes.head? | throwError "R117 missing actual route"
  let some req := realFirst.2.head? | throwError "R117 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let start := fun n => startRemaining reg routes xs pending rows endpoint cr ce prep n (cert n)
  let run := runTraced reg routes xs pending rows endpoint cr ce prep
  let pack := packTraceResult reg routes xs pending rows endpoint cr ce
  let make := fun k n z => pack (run k n z)
  let expected := expectedTraceReceipt reg routes xs pending rows endpoint cr ce
  let check := receiptCheck reg routes xs pending rows endpoint cr ce
  let enter := admitTraceReceipt reg routes xs pending rows endpoint cr ce
  let restore := restoreTraceReceipt reg routes xs pending rows endpoint cr ce
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let z := startRemaining base realRoutes [[req]] real realBad real ce cr ctx 0 v
      let t := runTraced base realRoutes [[req]] real realBad real ce cr ctx 9 0 z
      let q := packTraceResult base realRoutes [[req]] real realBad real ce cr t
      match admitTraceReceipt base realRoutes [[req]] real realBad real ce cr 9 0 z q with
      | none => false
      | some w =>
        let u := restoreTraceReceipt base realRoutes [[req]] real realBad real ce cr 9 0 z w
        checkpointCheck base realRoutes [[req]] real realBad real ce cr u.1.1 u.1.2.1.val &&
        decide (u.2 = t.2) && decide (u.1.2.2.val = t.1.2.2.val) &&
        receiptCheck base realRoutes [[req]] real realBad real ce cr 9 0 z q
  let sameReceipt := fun (x y : TraceReceipt Nat Nat Nat) =>
    decide (x.1 = y.1) &&
      (decide (x.2.1.1 = y.2.1.1) &&
        (decide (x.2.1.2.1 = y.2.1.2.1) &&
          (decide (x.2.1.2.2 = y.2.1.2.2) &&
            (decide (x.2.2.1 = y.2.2.1) &&
              decide (x.2.2.2 = y.2.2.2)))))
  let checks : List (String × Bool) := [
    ("pack_expected", budgets.all (fun n => budgets.all (fun k => let z := start n; sameReceipt (make k n z) (expected k n z)))),
    ("generated_valid", budgets.all (fun n => budgets.all (fun k => let z := start n; check k n z (make k n z)))),
    ("expected_valid", budgets.all (fun n => budgets.all (fun k => let z := start n; check k n z (expected k n z)))),
    ("zero_fuel", budgets.all (fun n => let z := start n; let q := make 0 n z; decide (q.1 = n) && decide (q.2.1 = z.1.val) && decide (q.2.2.1 = z.2.val) && decide (q.2.2.2 = []))),
    ("bad_index", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; !(check k n z (q.1+1,q.2))))),
    ("bad_count", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; let bad : TraceReceipt Nat Nat Nat := (q.1,(q.2.1.1,q.2.1.2.1+1,q.2.1.2.2),q.2.2); !(check k n z bad)))),
    ("bad_packet", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; let a := q.2.1.1.1; let altered : Packet Nat Nat Nat := (a.1 ++ [none],a.2); !(check k n z (q.1,((altered,q.2.1.1.2),q.2.1.2),q.2.2))))),
    ("bad_remaining", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; let s := q.2.2.1; !(check k n z (q.1,q.2.1,(s.1 ++ [.rows],s.2),q.2.2.2))))),
    ("bad_trace", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; !(check k n z (q.1,q.2.1,q.2.2.1,q.2.2.2 ++ [(3,.rows)]))))),
    ("same_count_wrong_domain", let z := start 0; let q := make 13 0 z; let t := q.2.2.2.map (fun x => (x.1+3,x.2)); decide (t ≠ q.2.2.2) && decide (t.length = q.2.2.2.length) && !(check 13 0 z (q.1,q.2.1,q.2.2.1,t))),
    ("wrong_budget", let z := start 0; let q := make 1 0 z; decide (q.1 > 0) && !(check 0 0 z q)),
    ("admission_matrix", budgets.all (fun n => budgets.all (fun k => let z := start n; (enter k n z (make k n z)).isSome))),
    ("admission_reject", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; (enter k n z (q.1+1,q.2)).isNone))),
    ("restore_exact", budgets.all (fun n => budgets.all (fun k => let z := start n; let q := make k n z; match enter k n z q with | none => false | some v => sameReceipt (pack (restore k n z v)) q))),
    ("restore_continue", budgets.all (fun n => let z := start n; let q := make 1 n z; match enter 1 n z q with | none => false | some v => let t := restore 1 n z v; let s := run 2 t.1.1 t.1.2; let u := run 3 n z; decide (t.2 ++ s.2 = u.2) && sameReceipt (pack (s.1,t.2 ++ s.2)) (pack u))),
    ("actual_receipt_valid", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R117 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R117_COMPUTE " ++ payload.compress)

end KuuOSR117
