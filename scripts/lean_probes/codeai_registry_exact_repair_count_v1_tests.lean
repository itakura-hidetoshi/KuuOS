import artifacts.«olean-r100».ExactRepairCountR100

/- R100 candidate controls: four replacement units, exact bounded counts. -/
namespace KuuOSR100
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99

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
  let blocks := packetBlockDefect reg routes xs
  let defect := packetDefect reg routes xs
  let badCache := p.2.2.2.map (fun r => (r.1+1,none))
  let q0 : Packet Nat Nat Nat := (p.1.drop 1,([],xs,badCache))
  let q1 : Packet Nat Nat Nat := (q0.1,(p.2.1,xs,badCache))
  let q2 : Packet Nat Nat Nat := (q0.1,(p.2.1,p.2.2.1,badCache))
  let q3 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,badCache))
  let idsBad : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let valuesBad : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let shortCache : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.drop 1))
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let controls := [p,q0,q1,q2,q3,idsBad,valuesBad,shortCache,missing,endpoint]
  let fuels := [0,1,2,3,4,5,8]
  let countExact := fun (q : Packet Nat Nat Nat) (b : Nat) =>
    decide ((run b q).1 = min b (blocks q))
  let balanceExact := fun (q : Packet Nat Nat Nat) (b : Nat) =>
    decide ((run b q).1 + blocks (run b q).2 = blocks q)
  let residualExact := fun (q : Packet Nat Nat Nat) (b : Nat) =>
    decide (blocks (run b q).2 = blocks q - b)
  let acceptExact := fun (q : Packet Nat Nat Nat) (b : Nat) =>
    decide (packetCheck reg routes xs (run b q).2 = decide (blocks q ≤ b))
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R100 missing actual route"
  let some req := first.2.head? | throwError "R100 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let realRun := runRepair base realRoutes realXs 4 realBad
  let checks : List (String × Bool) := [
    ("four_block_bound_attained", decide (blocks q0 = 4) && decide (defect q0 = 5)),
    ("block_sequence", decide ([blocks q0,blocks q1,blocks q2,blocks q3,blocks p] = [4,3,2,1,0])),
    ("joint_cache_one_unit", decide (blocks q3 = 1) && decide (defect q3 = 2)),
    ("ids_only_one_unit", decide (blocks idsBad = 1) && decide ((run 1 idsBad).1 = 1) && packetCheck reg routes xs (run 1 idsBad).2),
    ("values_only_one_unit", decide (blocks valuesBad = 1) && decide ((run 1 valuesBad).1 = 1) && packetCheck reg routes xs (run 1 valuesBad).2),
    ("short_cache_one_unit", decide (blocks shortCache = 1) && packetCheck reg routes xs (run 1 shortCache).2),
    ("row_field_one_unit", decide (blocks missing = 1) && packetCheck reg routes xs (run 1 missing).2),
    ("three_insufficient_for_four", !(packetCheck reg routes xs (run 3 q0).2) && decide (blocks (run 3 q0).2 = 1)),
    ("four_sufficient_for_four", packetCheck reg routes xs (run 4 q0).2 && decide ((run 4 q0).1 = 4)),
    ("count_formula_matrix", controls.all (fun q => fuels.all (countExact q))),
    ("balance_formula_matrix", controls.all (fun q => fuels.all (balanceExact q))),
    ("residual_formula_matrix", controls.all (fun q => fuels.all (residualExact q))),
    ("acceptance_iff_matrix", controls.all (fun q => fuels.all (acceptExact q))),
    ("accepted_zero_block", decide (blocks p = 0) && decide ((run 8 p).1 = 0)),
    ("blocked_zero_block", decide (packetBlockDefect reg routes blockedXs blocked = 0) && packetCheck reg routes blockedXs blocked),
    ("actual_exact_count", decide (packetBlockDefect base realRoutes realXs realBad = 1) && decide (realRun.1 = 1) && decide (realRun.2 = real) && packetCheck base realRoutes realXs realRun.2)]
  for (name, ok) in checks do
    unless ok do throwError "R100 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R100_COMPUTE " ++ payload.compress)

end KuuOSR100
