import artifacts.«olean-r93».TerminalObligationsR93

/- R93 candidate controls. UNVERIFIED. A terminal obligation is not global admission. -/
namespace KuuOSR93
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let keys := batchKeys xs
  let p := expectedPacket reg routes xs
  let some endpoint := checkRows keys reg xs p.2.1 p.2.2.1 | throwError "R93 expected endpoint"
  let getNeed := deriveTerminalNeed keys routes endpoint
  let badEndpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let badIds : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let badValues : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let badBoth : Packet Nat Nat Nat := (badEndpoint.1,badIds.2)
  let badCacheBoth : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,none))))
  let badHistory : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let some endpointNeed := getNeed badEndpoint | throwError "R93 endpoint need"
  let some idsNeed := getNeed badIds | throwError "R93 ids need"
  let some valuesNeed := getNeed badValues | throwError "R93 values need"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let some blockedEndpoint := checkRows (batchKeys blockedXs) reg blockedXs blocked.2.1 blocked.2.2.1 |
    throwError "R93 expected blocked endpoint"
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R93 missing actual route"
  let some req := first.2.head? | throwError "R93 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let some realEndpoint := checkRows (batchKeys realXs) base realXs real.2.1 real.2.2.1 |
    throwError "R93 missing actual endpoint"
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let checks : List (String × Bool) := [
    ("valid_terminal_no_need", (getNeed p).isNone),
    ("endpoint_exact_value", decide (getNeed badEndpoint = some (.endpoint p.1))),
    ("cache_ids_exact_order", decide (getNeed badIds = some (.cacheIds (p.2.2.2.map Prod.fst)))),
    ("cache_values_exact_order", decide (getNeed badValues = some (.cacheValues (p.2.2.2.map Prod.snd)))),
    ("endpoint_priority_over_cache", decide (getNeed badBoth = some endpointNeed)),
    ("ids_priority_over_values", decide (getNeed badCacheBoth = some idsNeed)),
    ("endpoint_projection", decide ((getNeed badEndpoint).map terminalNeedIssue = diagnoseTerminal keys routes endpoint badEndpoint)),
    ("canonical_satisfies_endpoint", terminalNeedCheck endpointNeed p.1 p.2.2.2),
    ("canonical_satisfies_ids", terminalNeedCheck idsNeed p.1 p.2.2.2),
    ("canonical_satisfies_values", terminalNeedCheck valuesNeed p.1 p.2.2.2),
    ("wrong_endpoint_no_go", !(terminalNeedCheck endpointNeed badEndpoint.1 badEndpoint.2.2.2) && !(packetCheck reg routes xs badEndpoint)),
    ("satisfied_endpoint_not_global_admission", terminalNeedCheck endpointNeed badIds.1 badIds.2.2.2 && !(packetCheck reg routes xs badIds)),
    ("terminal_no_need_history_not_admitted", (getNeed badHistory).isNone && !(packetCheck reg routes xs badHistory)),
    ("blocked_terminal_no_need", (deriveTerminalNeed (batchKeys blockedXs) routes blockedEndpoint blocked).isNone),
    ("actual_endpoint_exact_value", decide (deriveTerminalNeed (batchKeys realXs) realRoutes realEndpoint realBad = some (.endpoint real.1))),
    ("actual_valid_terminal_no_need", (deriveTerminalNeed (batchKeys realXs) realRoutes realEndpoint real).isNone)]
  for (name, ok) in checks do
    unless ok do throwError "R93 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R93_COMPUTE " ++ payload.compress)

end KuuOSR93
