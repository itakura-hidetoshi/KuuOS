import artifacts.«olean-r94».UnifiedObligationsR94

/- R94 candidate controls, UNVERIFIED. The first need is not a complete repair. -/
namespace KuuOSR94
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93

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
  let getNeed := deriveUnifiedNeed reg routes xs
  let badRows : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let badEndpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let badIds : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let badValues : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let badBoth : Packet Nat Nat Nat := (badEndpoint.1,badRows.2)
  let badTerminalBoth : Packet Nat Nat Nat := (badEndpoint.1,badIds.2)
  let some (fault,rowNeed) := deriveNeed keys reg xs badRows.2.1 badRows.2.2.1 |
    throwError "R94 expected history need"
  let some hist := getNeed badRows | throwError "R94 unified history need"
  let some endpointNeed := getNeed badEndpoint | throwError "R94 endpoint need"
  let some idsNeed := getNeed badIds | throwError "R94 IDs need"
  let some valuesNeed := getNeed badValues | throwError "R94 values need"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R94 missing actual route"
  let some req := first.2.head? | throwError "R94 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let some realNeed := deriveUnifiedNeed base realRoutes realXs realBad |
    throwError "R94 actual need"
  let checks : List (String × Bool) := [
    ("valid_no_need", (getNeed p).isNone && packetCheck reg routes xs p),
    ("history_fault_and_value_retained", decide (hist = .history fault rowNeed)),
    ("history_priority_over_terminal", decide (getNeed badBoth = some hist)),
    ("endpoint_exact", decide (endpointNeed = .terminal (.endpoint p.1))),
    ("ids_exact", decide (idsNeed = .terminal (.cacheIds (p.2.2.2.map Prod.fst)))),
    ("values_exact", decide (valuesNeed = .terminal (.cacheValues (p.2.2.2.map Prod.snd)))),
    ("terminal_priority_retained", decide (getNeed badTerminalBoth = some endpointNeed)),
    ("history_issue_projection", decide ((getNeed badRows).map unifiedNeedIssue = diagnosePacket reg routes xs badRows)),
    ("terminal_issue_projection", decide ((getNeed badIds).map unifiedNeedIssue = diagnosePacket reg routes xs badIds)),
    ("all_selected_needs_satisfied_by_reference", unifiedNeedCheck hist p && unifiedNeedCheck endpointNeed p && unifiedNeedCheck idsNeed p && unifiedNeedCheck valuesNeed p),
    ("wrong_history_rejected", !(unifiedNeedCheck hist badRows) && !(packetCheck reg routes xs badRows)),
    ("wrong_terminal_rejected", !(unifiedNeedCheck endpointNeed badEndpoint) && !(packetCheck reg routes xs badEndpoint)),
    ("history_need_satisfied_but_terminal_rejected", unifiedNeedCheck hist badEndpoint && !(packetCheck reg routes xs badEndpoint)),
    ("terminal_need_satisfied_but_history_rejected", unifiedNeedCheck endpointNeed badRows && !(packetCheck reg routes xs badRows)),
    ("correctly_blocked_packet_has_no_need", (deriveUnifiedNeed reg routes blockedXs blocked).isNone && packetCheck reg routes blockedXs blocked),
    ("actual_endpoint_necessary_not_authority", decide (realNeed = .terminal (.endpoint real.1)) && unifiedNeedCheck realNeed real && !(unifiedNeedCheck realNeed realBad) && !(packetCheck base realRoutes realXs realBad))]
  for (name, ok) in checks do
    unless ok do throwError "R94 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R94_COMPUTE " ++ payload.compress)

end KuuOSR94
