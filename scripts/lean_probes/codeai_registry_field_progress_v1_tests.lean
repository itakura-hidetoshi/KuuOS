import artifacts.«olean-r96».FieldProgressR96

/- R96 candidate controls. A satisfied row obligation need not fix the whole field. -/
namespace KuuOSR96
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let mask := packetMask reg routes xs
  let defect := fun q => maskDefect (mask q)
  let getNeed := deriveUnifiedNeed reg routes xs
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let missingAll : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let ids : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let values : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let pending : Packet Nat Nat Nat := (p.1,(p.2.1,xs,p.2.2.2))
  let both : Packet Nat Nat Nat := (endpoint.1,missing.2)
  let allBad : Packet Nat Nat Nat := (endpoint.1,([],xs,p.2.2.2.map (fun r => (r.1+1,none))))
  let some old := getNeed both | throwError "R96 missing history need"
  let some firstNeed := getNeed missingAll | throwError "R96 missing first row need"
  let some next := getNeed endpoint | throwError "R96 missing endpoint need"
  let some idNeed := getNeed ids | throwError "R96 missing ID need"
  let some valueNeed := getNeed values | throwError "R96 missing value need"
  let some pendingNeed := getNeed pending | throwError "R96 missing pending need"
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R96 missing actual route"
  let some req := first.2.head? | throwError "R96 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let some realNeed := deriveUnifiedNeed base realRoutes realXs realBad |
    throwError "R96 missing actual need"
  let checks : List (String × Bool) := [
    ("canonical_zero", decide (defect p = 0) && packetCheck reg routes xs p),
    ("five_component_bound_attained", decide (defect allBad = 5)),
    ("rows_mismatch_one", decide (defect missing = 1)),
    ("pending_mismatch_one", decide (defect pending = 1)),
    ("endpoint_mismatch_one", decide (defect endpoint = 1)),
    ("ids_mismatch_one", decide (defect ids = 1)),
    ("values_mismatch_one", decide (defect values = 1)),
    ("two_mismatches", decide (defect both = 2)),
    ("selected_fields_false", !(maskGet (mask both) (needField old)) && !(maskGet (mask pending) (needField pendingNeed)) && !(maskGet (mask endpoint) (needField next)) && !(maskGet (mask ids) (needField idNeed)) && !(maskGet (mask values) (needField valueNeed))),
    ("history_field_repair_decreases", decide (MaskPreserved (mask both) (mask endpoint)) && maskGet (mask endpoint) (needField old) && decide (defect endpoint < defect both)),
    ("endpoint_field_repair_decreases", decide (MaskPreserved (mask endpoint) (mask p)) && maskGet (mask p) (needField next) && decide (defect p < defect endpoint)),
    ("regression_rejected_by_preservation", unifiedNeedCheck next missing && !(decide (MaskPreserved (mask endpoint) (mask missing))) && decide (defect endpoint = defect missing)),
    ("local_row_fix_not_whole_field_gain", unifiedNeedCheck firstNeed missing && !(maskGet (mask missing) (needField firstNeed)) && decide (defect missingAll = defect missing)),
    ("blocked_is_zero_not_corruption", decide (maskDefect (packetMask reg routes blockedXs blocked) = 0) && packetCheck reg routes blockedXs blocked),
    ("actual_selected_field_false", !(maskGet (packetMask base realRoutes realXs realBad) (needField realNeed))),
    ("actual_field_repair_decreases", decide (MaskPreserved (packetMask base realRoutes realXs realBad) (packetMask base realRoutes realXs real)) && maskGet (packetMask base realRoutes realXs real) (needField realNeed) && decide (maskDefect (packetMask base realRoutes realXs real) < maskDefect (packetMask base realRoutes realXs realBad)))]
  for (name, ok) in checks do
    unless ok do throwError "R96 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R96_COMPUTE " ++ payload.compress)

end KuuOSR96
