import artifacts.«olean-r98».ConcreteRepairR98

/- R98 candidate controls: pure scoped replacement, paired cache repair. -/
namespace KuuOSR98
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let defect := packetDefect reg routes xs
  let propose := proposeRepair reg routes xs
  let step := repairStepCheck reg routes xs
  let badCache := p.2.2.2.map (fun r => (r.1+1,none))
  let idFixedCache := p.2.2.2.map (fun r => (r.1,none))
  let valuesFixedCache := p.2.2.2.map (fun r => (r.1+1,r.2))
  let q0 : Packet Nat Nat Nat := (p.1.drop 1,([],xs,badCache))
  let q1 : Packet Nat Nat Nat := (q0.1,(p.2.1,xs,badCache))
  let q2 : Packet Nat Nat Nat := (q0.1,(p.2.1,p.2.2.1,badCache))
  let q3 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,badCache))
  let q4 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,idFixedCache))
  let idsBad : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,valuesFixedCache))
  let shortCache : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.drop 1))
  let some firstNeed := deriveUnifiedNeed reg routes xs q0 |
    throwError "R98 expected first obligation"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R98 missing actual route"
  let some req := first.2.head? | throwError "R98 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let checks : List (String × Bool) := [
    ("accepted_no_proposal", (propose p).isNone && packetCheck reg routes xs p),
    ("rows_exact_proposal", decide (propose q0 = some q1)),
    ("pending_exact_proposal", decide (propose q1 = some q2)),
    ("endpoint_exact_proposal", decide (propose q2 = some q3)),
    ("cache_joint_exact_proposal", decide (propose q3 = some p)),
    ("values_only_need_exact", decide (propose q4 = some p)),
    ("ids_only_need_exact", decide (propose idsBad = some p)),
    ("short_cache_joint_repair", decide (propose shortCache = some p)),
    ("four_proposals_all_eligible", step q0 q1 && step q1 q2 && step q2 q3 && step q3 p),
    ("defect_sequence_joint_cache", decide ([defect q0,defect q1,defect q2,defect q3,defect p] = [5,4,3,2,0])),
    ("rows_preserve_unrelated", decide (q1.1 = q0.1) &&
      decide (q1.2.2.1 = q0.2.2.1) &&
      decide (q1.2.2.2.map Prod.fst = q0.2.2.2.map Prod.fst) &&
      decide (q1.2.2.2.map Prod.snd = q0.2.2.2.map Prod.snd) &&
      decide (q1.2.1 = p.2.1)),
    ("replacement_idempotent", decide (replaceRepairField (replaceRepairField q0 p .rows) p .rows = replaceRepairField q0 p .rows)),
    ("first_obligation_not_repeated", unifiedNeedCheck firstNeed q1 && decide (deriveUnifiedNeed reg routes xs q1 ≠ some firstNeed)),
    ("paired_cache_preserves_noncache", decide (q3.1 = p.1 ∧ q3.2.1 = p.2.1 ∧ q3.2.2.1 = p.2.2.1)),
    ("blocked_no_proposal", (proposeRepair reg routes blockedXs blocked).isNone && packetCheck reg routes blockedXs blocked),
    ("actual_repair_proposal", decide (proposeRepair base realRoutes realXs realBad = some real) && repairStepCheck base realRoutes realXs realBad real)]
  for (name, ok) in checks do
    unless ok do throwError "R98 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R98_COMPUTE " ++ payload.compress)

end KuuOSR98
