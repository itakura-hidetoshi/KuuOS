import artifacts.«olean-r106».ContextRepairR106

namespace KuuOSR106
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105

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
  let z := coverageOf []
  let cr := coverageOf [.rows]
  let ce := coverageOf [.endpoint]
  let cp := coverageOf [.pending]
  let ck := coverageOf [.ids]
  let cv := coverageOf [.values]
  let full := coverageOf [.rows,.pending,.endpoint,.ids]
  let masks := [z,cr,ce,cp,ck,cv,coverageOf [.rows,.endpoint],full]
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let faults := contextFaults reg routes xs
  let residual := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) (k : ContextFaultInventory) =>
    let s := repairSources target p a b k
    faults s.2.2 s.1 s.2.1 c d
  let success := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) (k : ContextFaultInventory) =>
    let s := repairSources target p a b k
    let q := gluePacket s.2.2 s.1 s.2.1 c d
    packetCheck reg routes xs q &&
      decide (selectRepairBlocks q s.1 c = q) &&
      decide (selectRepairBlocks q s.2.1 d = q) &&
      decide (selectRepairBlocks q s.2.2 (outsideCoverage c d) = q)
  let contains := fun (f k : RepairCoverage) => decide (mergeCoverage f k = k)
  let includes := fun (f k : ContextFaultInventory) =>
    contains f.1 k.1 && contains f.2.1 k.2.1 && contains f.2.2 k.2.2
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R106 missing actual route"
  let some req := first.2.head? | throwError "R106 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realFault := contextFaults base realRoutes [[req]] real realBad real ce cr
  let realFixed := repairSources real real realBad real realFault
  let checks : List (String × Bool) := [
    ("empty_preserves_sources", decide (repairSources target pending rows endpoint emptyContextFaults = (rows,endpoint,pending))),
    ("left_exact_repair", decide (residual target rows target cr ce (cr,z,z) = emptyContextFaults) &&
      success target rows target cr ce (cr,z,z)),
    ("right_exact_repair", success target target endpoint cr ce (z,ce,z)),
    ("outside_exact_repair", success pending target target cr ce (z,z,cp)),
    ("all_three_sources_repaired", success pending rows endpoint cr ce (cr,ce,cp)),
    ("left_missing_rejected", !(success target rows target cr ce (z,full,full))),
    ("right_missing_rejected", !(success target target endpoint cr ce (full,z,full))),
    ("outside_missing_rejected", !(success pending target target cr ce (full,full,z))),
    ("overlap_double_faults_both_needed", !(success target rows rows cr cr (cr,z,z)) &&
      !(success target rows rows cr cr (z,cr,z)) && success target rows rows cr cr (cr,cr,z)),
    ("overwritten_fault_still_needed", !(success target rows target cr cr emptyContextFaults) &&
      success target rows target cr cr (cr,z,z)),
    ("cache_alias_same_repair", decide (repairSources target target cacheBad target (ck,z,z) =
      repairSources target target cacheBad target (cv,z,z)) && success target cacheBad target ck cv (cv,z,z)),
    ("out_of_scope_value_preserved", decide ((repairSources target target endpoint rows
      (faults target endpoint rows cr ce)).1 = endpoint)),
    ("least_repair_matrix", refs.all (fun a => refs.all (fun b => masks.all (fun c => masks.all (fun d =>
      success bad a b c d (faults bad a b c d)))))),
    ("residual_exact_matrix", refs.all (fun a => masks.all (fun c => masks.all (fun k =>
      decide (residual bad a endpoint c ce (k,ce,z) =
        residualInventory (faults bad a endpoint c ce) (k,ce,z)))))),
    ("inclusion_success_matrix", refs.all (fun a => masks.all (fun c => masks.all (fun k =>
      decide (success bad a endpoint c ce (k,ce,full) =
        includes (faults bad a endpoint c ce) (k,ce,full)))))),
    ("actual_least_repair", decide (realFixed.1 = real) &&
      decide (contextFaults base realRoutes [[req]] realFixed.2.2 realFixed.1 realFixed.2.1 ce cr = emptyContextFaults) &&
      packetCheck base realRoutes [[req]] (gluePacket realFixed.2.2 realFixed.1 realFixed.2.1 ce cr))]
  for (name, ok) in checks do
    unless ok do throwError "R106 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R106_COMPUTE " ++ payload.compress)

end KuuOSR106
