import artifacts.«olean-r105».ContextFaultsR105

namespace KuuOSR105
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104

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
  let cacheBad : Packet Nat Nat Nat := (target.1,(target.2.1,target.2.2.1,target.2.2.2 ++ [(999,none)]))
  let bad : Packet Nat Nat Nat := (target.1 ++ [none],(target.2.1 ++ [[]],target.2.2.1 ++ [[]],target.2.2.2 ++ [(999,none)]))
  let agrees := fun (q r : Packet Nat Nat Nat) (c : RepairCoverage) =>
    decide (selectRepairBlocks q r c = q)
  let coherent := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    agrees target a c && agrees target b d && agrees target p (outsideCoverage c d)
  let overlap := fun (a b : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    decide (selectRepairBlocks a b ⟨c.rows && d.rows,c.pending && d.pending,c.endpoint && d.endpoint,c.cache && d.cache⟩ = a)
  let accept := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    packetCheck reg routes xs (gluePacket p a b c d)
  let z := coverageOf []
  let cr := coverageOf [.rows]
  let ce := coverageOf [.endpoint]
  let cp := coverageOf [.pending]
  let ck := coverageOf [.ids]
  let cv := coverageOf [.values]
  let full := coverageOf [.rows,.pending,.endpoint,.ids]
  let masks := [z,cr,ce,cp,ck,cv,coverageOf [.rows,.endpoint],full]
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R105 missing actual route"
  let some req := first.2.head? | throwError "R105 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let faults := contextFaults reg routes xs
  let allMatch : MatchMask := ⟨true,true,true,true,true⟩
  let idsOnly : MatchMask := ⟨true,true,true,false,true⟩
  let valsOnly : MatchMask := ⟨true,true,true,true,false⟩
  let noMatch : MatchMask := ⟨false,false,false,false,false⟩
  let scopeExact := fun (s : Packet Nat Nat Nat) (c : RepairCoverage) =>
    decide ((decide (scopeFaultMask c (packetMask reg routes xs s) = emptyScope)) = agrees target s c)
  let ctxExact := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    decide ((decide (faults p a b c d = emptyContextFaults)) = coherent p a b c d)
  let checks : List (String × Bool) := [
    ("clear_target_mask", decide (scopeFaultMask full allMatch = emptyScope)),
    ("inactive_mismatch_ignored", decide (scopeFaultMask z noMatch = emptyScope)),
    ("full_scope_bad_mask", decide (scopeFaultMask full noMatch = full)),
    ("cache_id_only_obstruction", decide (scopeFaultMask ck idsOnly = ck)),
    ("cache_value_only_obstruction", decide (scopeFaultMask cv valsOnly = ck)),
    ("left_rows_provenance", decide (faults target rows target cr ce = (cr,z,z))),
    ("right_endpoint_provenance", decide (faults target target endpoint cr ce = (z,ce,z))),
    ("outside_pending_provenance", decide (faults pending target target cr ce = (z,z,cp))),
    ("both_overlap_faults_retained", decide (faults target rows rows cr cr = (cr,cr,z)) &&
      overlap rows rows cr cr && !(accept target rows rows cr cr)),
    ("overwrite_hides_left_fault", decide (faults target rows target cr cr = (cr,z,z)) &&
      accept target rows target cr cr && !(overlap rows target cr cr)),
    ("full_cover_outside_ignored", decide (faults bad target target full z = emptyContextFaults)),
    ("scope_clear_exact_matrix", refs.all (fun s => masks.all (scopeExact s))),
    ("context_clear_exact_matrix", refs.all (fun a => refs.all (fun b => masks.all (fun c =>
      masks.all (ctxExact bad a b c))))),
    ("accepted_glue_exact_matrix", refs.all (fun a => masks.all (fun c => masks.all (fun d =>
      decide ((decide (faults target a target c d = emptyContextFaults)) =
        (accept target a target c d && overlap a target c d)))))),
    ("actual_scope_clear", decide (contextFaults base realRoutes [[req]] realBad real real ce cr = emptyContextFaults)),
    ("actual_left_fault", decide (contextFaults base realRoutes [[req]] real realBad real ce cr = (ce,z,z)) &&
      !(packetCheck base realRoutes [[req]] (gluePacket real realBad real ce cr)))]
  for (name, ok) in checks do
    unless ok do throwError "R105 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R105_COMPUTE " ++ payload.compress)

end KuuOSR105
