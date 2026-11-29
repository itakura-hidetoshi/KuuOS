import artifacts.«olean-r104».ContextGluingR104

namespace KuuOSR104
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103

-- Computational controls compare exact packet equality and the replay checker.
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
  let spec := fun (p a b q : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    agrees q a c && agrees q b d && agrees q p (outsideCoverage c d)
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
  let some first := realRoutes.head? | throwError "R104 missing actual route"
  let some req := first.2.head? | throwError "R104 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realGood := gluePacket realBad real real ce cr
  let realWrong := gluePacket real realBad real ce cr
  let checks : List (String × Bool) := [
    ("empty_scope_target_accepts", coherent target rows endpoint z z && accept target rows endpoint z z),
    ("empty_scope_bad_base_rejected", !(coherent bad target target z z) && !(accept bad target target z z)),
    ("left_obstruction", !(agrees target rows cr) && agrees target target ce &&
      overlap rows target cr ce && !(accept target rows target cr ce)),
    ("right_obstruction", !(agrees target endpoint ce) && agrees target target cr &&
      overlap target endpoint cr ce && !(accept target target endpoint cr ce)),
    ("outside_obstruction", agrees target target cr && agrees target target ce &&
      !(agrees target pending (outsideCoverage cr ce)) && !(accept pending target target cr ce)),
    ("different_refs_local_only", coherent target endpoint rows cr ce &&
      decide (endpoint ≠ rows) && accept target endpoint rows cr ce),
    ("full_cover_repairs_bad_base", coherent bad target target full z && accept bad target target full z),
    ("cache_alias_coherence", coherent cacheBad target target ck cv && accept cacheBad target target ck cv),
    ("cache_alias_obstruction", !(overlap cacheBad target ck cv) && !(coherent target cacheBad target ck cv)),
    ("overwrite_can_accept_without_gluing", accept target rows target cr cr &&
      !(overlap rows target cr cr) && !(coherent target rows target cr cr)),
    ("compatible_but_invalid", overlap rows endpoint cr ce && !(accept target rows endpoint cr ce)),
    ("acceptance_overlap_iff_matrix", refs.all (fun a => refs.all (fun b => masks.all (fun c => masks.all (fun d =>
      decide ((accept bad a b c d && overlap a b c d) = coherent bad a b c d)))))),
    ("accepted_gluing_controls", refs.all (fun a => masks.all (fun c => masks.all (fun d =>
      let q := gluePacket target a target c d
      decide ((spec target a target q c d && packetCheck reg routes xs q) = coherent target a target c d))))),
    ("batch_context_equivalence", decide (applyRepairFields target [.values] (applyRepairFields rows [.endpoint] cacheBad) =
      gluePacket cacheBad rows target ce cv) && coherent cacheBad rows target ce cv &&
      packetCheck reg routes xs (applyRepairFields target [.values] (applyRepairFields rows [.endpoint] cacheBad))),
    ("actual_coherent_gluing", decide (realGood = real) && packetCheck base realRoutes [[req]] realGood),
    ("actual_context_obstruction", decide (realWrong = realBad) && !(packetCheck base realRoutes [[req]] realWrong))]
  for (name, ok) in checks do
    unless ok do throwError "R104 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R104_COMPUTE " ++ payload.compress)

end KuuOSR104
