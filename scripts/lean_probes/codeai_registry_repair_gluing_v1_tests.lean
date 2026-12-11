import artifacts.«olean-r103».RepairGluingR103

namespace KuuOSR103
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102

-- Computational controls are separate from the existence/uniqueness proof.
-- Use whole Packet equality, as in R89 and the successful R102 R2 controls.
set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let a := expectedPacket reg routes xs
  let endpoint : Packet Nat Nat Nat := (a.1 ++ [none],a.2)
  let rows : Packet Nat Nat Nat := (a.1,(a.2.1 ++ [[]],a.2.2))
  let pending : Packet Nat Nat Nat := (a.1,(a.2.1,a.2.2.1 ++ [[]],a.2.2.2))
  let cacheA : Packet Nat Nat Nat := (a.1,(a.2.1,a.2.2.1,[(0,none)]))
  let cacheB : Packet Nat Nat Nat := (a.1,(a.2.1,a.2.2.1,[(0,some ∅)]))
  let cacheC : Packet Nat Nat Nat := (a.1,(a.2.1,a.2.2.1,[(1,none)]))
  let p : Packet Nat Nat Nat := ([],([],xs,[]))
  let agrees := fun (q r : Packet Nat Nat Nat) (c : RepairCoverage) =>
    decide (selectRepairBlocks q r c = q)
  let spec := fun (q x y : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    agrees q x c && agrees q y d && agrees q p (outsideCoverage c d)
  let compatible := fun (x y : Packet Nat Nat Nat) (c d : RepairCoverage) =>
    decide (selectRepairBlocks x y
      ⟨c.rows && d.rows,c.pending && d.pending,c.endpoint && d.endpoint,c.cache && d.cache⟩ = x)
  let build := fun (x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    gluePacket p x y (coverageOf fs) (coverageOf gs)
  let good := fun (x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    spec (build x y fs gs) x y (coverageOf fs) (coverageOf gs)
  let conflict := fun (x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    !(compatible x y (coverageOf fs) (coverageOf gs)) &&
    !(good x y fs gs) && !(good y x gs fs)
  let schedules : List (List RepairField) :=
    [[],[.rows],[.pending],[.endpoint],[.ids],[.values],[.rows,.endpoint],
      [.rows,.ids,.values],[.rows,.pending,.endpoint,.ids]]
  let refs := [a,endpoint,rows,pending,cacheA,cacheB,cacheC]
  let r := build a endpoint [.rows] [.endpoint]
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R103 missing actual route"
  let some req := first.2.head? | throwError "R103 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realC := coverageOf [.rows]
  let realD := coverageOf [.endpoint]
  let realGlue := gluePacket real real realBad realC realD
  let checks : List (String × Bool) := [
    ("same_reference_gluing", schedules.all (fun fs => schedules.all (fun gs => good a a fs gs))),
    ("empty_union_keeps_base", decide (build a endpoint [] [] = p) && good a endpoint [] []),
    ("disjoint_preserves_both", good a endpoint [.rows] [.endpoint] &&
      decide (r.2.1 = a.2.1) && decide (r.1 = endpoint.1)),
    ("overlapping_compatible_glue", good a endpoint [.rows] [.rows,.endpoint]),
    ("outside_base_preserved", decide (r.2.2.1 = p.2.2.1) &&
      decide (selectRepairBlocks r p (outsideCoverage (coverageOf [.rows]) (coverageOf [.endpoint])) = r)),
    ("rows_obstruction", conflict a rows [.rows] [.rows]),
    ("pending_obstruction", conflict a pending [.pending] [.pending]),
    ("endpoint_obstruction", conflict a endpoint [.endpoint] [.endpoint]),
    ("cache_alias_obstruction", conflict cacheA cacheB [.ids] [.values] &&
      conflict cacheA cacheC [.values] [.ids]),
    ("full_union_same_reference", decide (build a a [.rows,.pending] [.endpoint,.ids] = a) &&
      good a a [.rows,.pending] [.endpoint,.ids]),
    ("glue_spec_compatibility_matrix", refs.all (fun y => schedules.all (fun fs => schedules.all (fun gs =>
      decide (good a y fs gs = compatible a y (coverageOf fs) (coverageOf gs)))))),
    ("unique_candidate_controls", refs.all (fun y => schedules.all (fun fs => schedules.all (fun gs =>
      let z := build a y fs gs
      (z :: p :: refs).all (fun q => !(spec q a y (coverageOf fs) (coverageOf gs)) || decide (q = z)))))),
    ("swap_order_under_compatibility", refs.all (fun y => schedules.all (fun fs => schedules.all (fun gs =>
      !(compatible a y (coverageOf fs) (coverageOf gs)) || decide (build a y fs gs = build y a gs fs))))),
    ("batch_endpoint_matches_glue", refs.all (fun y => schedules.all (fun fs => schedules.all (fun gs =>
      decide (build a y fs gs = applyRepairFields y gs (applyRepairFields a fs p)))))),
    ("gluing_not_global_acceptance", good a endpoint [.rows] [.endpoint] &&
      !(packetCheck reg routes xs r)),
    ("actual_scope_gluing", decide (selectRepairBlocks realGlue real realC = realGlue) &&
      decide (selectRepairBlocks realGlue realBad realD = realGlue) &&
      decide (selectRepairBlocks realGlue real (outsideCoverage realC realD) = realGlue) &&
      !(packetCheck base realRoutes [[req]] realGlue))]
  for (name, ok) in checks do
    unless ok do throwError "R103 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R103_COMPUTE " ++ payload.compress)

end KuuOSR103
