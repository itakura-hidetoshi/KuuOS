import artifacts.«olean-r95».ResidualRecheckR95

/- R95 candidate controls: distinct residual is not monotone progress. -/
namespace KuuOSR95
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let getNeed := deriveUnifiedNeed reg routes xs
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let mismatch : Packet Nat Nat Nat := (p.1,(p.2.1.take 1 ++ [[]],p.2.2))
  let extra : Packet Nat Nat Nat := (p.1,(p.2.1 ++ [p.1],p.2.2))
  let pending : Packet Nat Nat Nat := (p.1,(p.2.1,xs,p.2.2.2))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let ids : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let values : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let both : Packet Nat Nat Nat := (endpoint.1,missing.2)
  let violated := fun (q : Packet Nat Nat Nat) =>
    match getNeed q with
    | none => false
    | some n => !(unifiedNeedCheck n q)
  let some old := getNeed both | throwError "R95 missing original history obligation"
  let some next := getNeed endpoint | throwError "R95 missing residual endpoint obligation"
  let some earlier := getNeed missing | throwError "R95 missing earlier history obligation"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R95 missing actual route"
  let some req := first.2.head? | throwError "R95 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let some realNeed := deriveUnifiedNeed base realRoutes realXs realBad |
    throwError "R95 missing actual obligation"
  let checks : List (String × Bool) := [
    ("missing_row_violated", violated missing),
    ("wrong_row_violated", violated mismatch),
    ("extra_rows_violated", violated extra),
    ("pending_mismatch_violated", violated pending),
    ("endpoint_violated", violated endpoint),
    ("cache_ids_violated", violated ids),
    ("cache_values_violated", violated values),
    ("valid_has_no_obligation", (getNeed p).isNone && packetCheck reg routes xs p),
    ("unchanged_still_same_obligation", decide (getNeed both = some old) && !(unifiedNeedCheck old both)),
    ("history_repair_distinct_residual", unifiedNeedCheck old endpoint && decide (next ≠ old) && !(packetCheck reg routes xs endpoint)),
    ("terminal_repair_can_regress_to_history", unifiedNeedCheck next missing && decide (earlier ≠ next) && !(packetCheck reg routes xs missing)),
    ("canonical_satisfies_both", unifiedNeedCheck old p && unifiedNeedCheck next p),
    ("recheck_canonical_accepts", (getNeed p).isNone && packetCheck reg routes xs p),
    ("blocked_is_not_corruption", (deriveUnifiedNeed reg routes blockedXs blocked).isNone && packetCheck reg routes blockedXs blocked),
    ("actual_obligation_violated", !(unifiedNeedCheck realNeed realBad)),
    ("actual_repaired_has_no_need", unifiedNeedCheck realNeed real && (deriveUnifiedNeed base realRoutes realXs real).isNone && packetCheck base realRoutes realXs real)]
  for (name, ok) in checks do
    unless ok do throwError "R95 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R95_COMPUTE " ++ payload.compress)

end KuuOSR95
