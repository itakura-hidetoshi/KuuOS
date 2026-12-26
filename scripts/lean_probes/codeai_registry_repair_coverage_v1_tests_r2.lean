import artifacts.«olean-r101».RepairCoverageR101

/- R101 candidate controls. Same-reference coverage is not permission to
ignore the current diagnosis, nor compatibility across distinct references. -/
namespace KuuOSR101
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100

-- The comparison-only instance is computable from the original proposition.
-- No change to CoversDefects or its theorem statements.
local instance coversDefectsDecidable (c : RepairCoverage) (m : MatchMask) :
    Decidable (CoversDefects c m) := by
  unfold CoversDefects
  infer_instance

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let badCache := p.2.2.2.map (fun r => (r.1+1,none))
  let q0 : Packet Nat Nat Nat := (p.1.drop 1,([],xs,badCache))
  let endpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let rowsOnly : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let fields : List RepairField := [.rows,.pending,.endpoint,.ids,.values]
  let orders : List (List RepairField) := [
    [.rows,.pending,.endpoint,.ids],
    [.rows,.pending,.ids,.endpoint],
    [.rows,.endpoint,.pending,.ids],
    [.rows,.endpoint,.ids,.pending],
    [.rows,.ids,.pending,.endpoint],
    [.rows,.ids,.endpoint,.pending],
    [.pending,.rows,.endpoint,.ids],
    [.pending,.rows,.ids,.endpoint],
    [.pending,.endpoint,.rows,.ids],
    [.pending,.endpoint,.ids,.rows],
    [.pending,.ids,.rows,.endpoint],
    [.pending,.ids,.endpoint,.rows],
    [.endpoint,.rows,.pending,.ids],
    [.endpoint,.rows,.ids,.pending],
    [.endpoint,.pending,.rows,.ids],
    [.endpoint,.pending,.ids,.rows],
    [.endpoint,.ids,.rows,.pending],
    [.endpoint,.ids,.pending,.rows],
    [.ids,.rows,.pending,.endpoint],
    [.ids,.rows,.endpoint,.pending],
    [.ids,.pending,.rows,.endpoint],
    [.ids,.pending,.endpoint,.rows],
    [.ids,.endpoint,.rows,.pending],
    [.ids,.endpoint,.pending,.rows]]
  let schedules : List (List RepairField) :=
    [[],[.rows],[.pending],[.endpoint],[.ids],[.values],[.rows,.pending],
      [.endpoint,.ids],[.rows,.pending,.endpoint],[.rows,.pending,.endpoint,.ids],
      [.values,.endpoint,.rows,.pending,.ids,.rows]]
  let applyFields := applyRepairFields p
  let controls := [p,q0,endpoint,rowsOnly]
  let acceptExact := fun (q : Packet Nat Nat Nat) (fs : List RepairField) =>
    decide (packetCheck reg routes xs (applyFields fs q) =
      decide (CoversDefects (coverageOf fs) (packetMask reg routes xs q)))
  let firstEndpoint := applyFields [.endpoint] q0
  let mixedA := replaceRepairField (replaceRepairField q0 p .endpoint) endpoint .endpoint
  let mixedB := replaceRepairField (replaceRepairField q0 endpoint .endpoint) p .endpoint
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R101 missing actual route"
  let some req := first.2.head? | throwError "R101 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := ([],real.2)
  let realFixed := applyRepairFields real [.endpoint] realBad
  let checks : List (String × Bool) := [
    ("empty_schedule_identity", decide (applyFields [] q0 = q0)),
    ("pairwise_commutation_matrix", fields.all (fun f => fields.all (fun h =>
      decide (applyFields [f,h] q0 = applyFields [h,f] q0)))),
    ("all_twenty_four_orders", orders.all (fun fs => decide (applyFields fs q0 = p))),
    ("coverage_normal_form_matrix", controls.all (fun q => schedules.all (fun fs =>
      decide (applyFields fs q = selectRepairBlocks q p (coverageOf fs))))),
    ("acceptance_coverage_matrix", controls.all (fun q => schedules.all (acceptExact q))),
    ("cache_alias_same_endpoint", decide (applyFields [.ids] q0 = applyFields [.values] q0)),
    ("duplicates_same_coverage", decide (coverageOf [.rows,.ids,.rows,.values] = coverageOf [.ids,.rows]) &&
      decide (applyFields [.rows,.ids,.rows,.values] q0 = applyFields [.ids,.rows] q0)),
    ("batch_order_commutes", decide (applyFields [.endpoint,.values] (applyFields [.rows,.pending] q0) =
      applyFields [.rows,.pending] (applyFields [.endpoint,.values] q0))),
    ("missing_unit_rejected", !(packetCheck reg routes xs (applyFields [.rows,.pending,.ids] q0))),
    ("cover_only_defective_unit", packetCheck reg routes xs (applyFields [.endpoint] endpoint) &&
      packetCheck reg routes xs (applyFields [.rows] rowsOnly)),
    ("same_coverage_full_reference", decide (applyFields [.values,.endpoint,.rows,.pending,.ids,.rows] q0 = p)),
    ("priority_not_implied_by_commutation", !(repairStepCheck reg routes xs q0 firstEndpoint)),
    ("different_reference_noncommutation", decide (mixedA ≠ mixedB)),
    ("valid_schedule_stable", schedules.all (fun fs => decide (applyFields fs p = p))),
    ("blocked_schedule_stable", decide (applyRepairFields blocked [.values,.rows,.endpoint] blocked = blocked) &&
      packetCheck reg routes blockedXs blocked),
    ("actual_schedule_repair", decide (realFixed = real) && packetCheck base realRoutes realXs realFixed)]
  for (name, ok) in checks do
    unless ok do throwError "R101 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R101_COMPUTE " ++ payload.compress)

end KuuOSR101
