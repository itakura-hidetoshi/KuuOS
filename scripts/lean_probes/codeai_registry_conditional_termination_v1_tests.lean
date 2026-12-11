import artifacts.«olean-r97».ConditionalTerminationR97

/- R97 candidate controls. Check a five-edge example, not arbitrary search. -/
namespace KuuOSR97
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96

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
  let step := repairStepCheck reg routes xs
  let badCache := p.2.2.2.map (fun r => (r.1+1,none))
  let idFixedCache := p.2.2.2.map (fun r => (r.1,none))
  let q0 : Packet Nat Nat Nat := (p.1.drop 1,([],xs,badCache))
  let q1 : Packet Nat Nat Nat := (q0.1,(p.2.1,xs,badCache))
  let q2 : Packet Nat Nat Nat := (q0.1,(p.2.1,p.2.2.1,badCache))
  let q3 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,badCache))
  let q4 : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,idFixedCache))
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let missingAll : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let some firstNeed := deriveUnifiedNeed reg routes xs missingAll |
    throwError "R97 missing first row need"
  let some endNeed := deriveUnifiedNeed reg routes xs endpoint |
    throwError "R97 missing endpoint need"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R97 missing actual route"
  let some req := first.2.head? | throwError "R97 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let checks : List (String × Bool) := [
    ("start_five", decide (defect q0 = 5)),
    ("row_step", step q0 q1),
    ("pending_step", step q1 q2),
    ("endpoint_step", step q2 q3),
    ("ids_step", step q3 q4),
    ("values_step", step q4 p),
    ("all_five_edges", step q0 q1 && step q1 q2 && step q2 q3 && step q3 q4 && step q4 p),
    ("defect_sequence", decide ([defect q0,defect q1,defect q2,defect q3,defect q4,defect p] = [5,4,3,2,1,0])),
    ("no_step_from_valid", packetCheck reg routes xs p && !(step p q0) && !(step p p)),
    ("no_self_step_bad", !(step q0 q0)),
    ("local_row_only_rejected", unifiedNeedCheck firstNeed missing && !(step missingAll missing)),
    ("regression_rejected", unifiedNeedCheck endNeed missing && !(step endpoint missing)),
    ("reference_one_step", step q0 p && packetCheck reg routes xs p),
    ("blocked_no_step", packetCheck reg routes blockedXs blocked && !(repairStepCheck reg routes blockedXs blocked blocked)),
    ("actual_repair_step", repairStepCheck base realRoutes realXs realBad real),
    ("actual_accept_no_step", packetCheck base realRoutes realXs real && !(repairStepCheck base realRoutes realXs real realBad))]
  for (name, ok) in checks do
    unless ok do throwError "R97 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R97_COMPUTE " ++ payload.compress)

end KuuOSR97
