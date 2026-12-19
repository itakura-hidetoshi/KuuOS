import artifacts.«olean-r92».RepairObligationsR92

/- R92 candidate controls. UNVERIFIED. One obligation is not global admission. -/
namespace KuuOSR92
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let some row0 := rowAt p.2.1 0 | throwError "R92 expected first row"
  let some row1 := rowAt p.2.1 1 | throwError "R92 expected second row"
  let getNeed := fun (q : Packet Nat Nat Nat) => deriveNeed (batchKeys xs) reg xs q.2.1 q.2.2.1
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let missingAll : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let badFirst : Packet Nat Nat Nat := (p.1,([row0.drop 1,row1],p.2.2))
  let badSecond : Packet Nat Nat Nat := (p.1,([row0,row1.drop 1],p.2.2))
  let extra : Packet Nat Nat Nat := (p.1,(p.2.1 ++ [p.1],p.2.2))
  let wrongPending : Packet Nat Nat Nat := (p.1,(p.2.1,[[]],p.2.2.2))
  let multiple : Packet Nat Nat Nat := (p.1,([row0.drop 1],p.2.2))
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let dropped : Packet Nat Nat Nat := (blocked.1,(blocked.2.1,[],blocked.2.2.2))
  let blockedExtra : Packet Nat Nat Nat := (blocked.1,(blocked.2.1 ++ [blocked.1],blocked.2.2))
  let blockedNeed := fun (q : Packet Nat Nat Nat) =>
    deriveNeed (batchKeys blockedXs) reg blockedXs q.2.1 q.2.2.1
  let some firstNeed := getNeed missingAll | throwError "R92 expected first obligation"
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R92 missing actual route"
  let some req := first.2.head? | throwError "R92 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let some realRow := rowAt real.2.1 0 | throwError "R92 expected actual row"
  let checks : List (String × Bool) := [
    ("valid_history_no_need", (getNeed p).isNone),
    ("missing_second_exact_value", decide (getNeed missing = some ((1,.missingRow),.rowValue 1 row1))),
    ("missing_first_exact_value", decide (getNeed missingAll = some ((0,.missingRow),.rowValue 0 row0))),
    ("first_mismatch_exact_value", decide (getNeed badFirst = some ((0,.rowMismatch),.rowValue 0 row0))),
    ("second_mismatch_exact_value", decide (getNeed badSecond = some ((1,.rowMismatch),.rowValue 1 row1))),
    ("extra_exact_count", decide (getNeed extra = some ((2,.extraRows),.rowCount 2))),
    ("pending_exact_empty", decide (getNeed wrongPending = some ((2,.pendingMismatch),.pending []))),
    ("blocked_history_no_need", (blockedNeed blocked).isNone),
    ("blocked_pending_exact_suffix", decide (blockedNeed dropped = some ((1,.pendingMismatch),.pending blocked.2.2.1))),
    ("blocked_extra_exact_count", decide (blockedNeed blockedExtra = some ((1,.extraRows),.rowCount 1))),
    ("multiple_fault_first_value", decide (getNeed multiple = some ((0,.rowMismatch),.rowValue 0 row0))),
    ("canonical_satisfies_first_need", needCheck firstNeed.2 p.2.1 p.2.2.1),
    ("satisfied_first_need_not_global_admission", needCheck firstNeed.2 missing.2.1 missing.2.2.1 && !(packetCheck reg routes xs missing)),
    ("wrong_first_value_no_go", !(needCheck firstNeed.2 badFirst.2.1 badFirst.2.2.1) && !(packetCheck reg routes xs badFirst)),
    ("actual_missing_exact_value", decide (deriveNeed (batchKeys realXs) base realXs [] real.2.2.1 = some ((0,.missingRow),.rowValue 0 realRow))),
    ("actual_canonical_no_need", (deriveNeed (batchKeys realXs) base realXs real.2.1 real.2.2.1).isNone)]
  for (name, ok) in checks do
    unless ok do throwError "R92 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R92_COMPUTE " ++ payload.compress)

end KuuOSR92
