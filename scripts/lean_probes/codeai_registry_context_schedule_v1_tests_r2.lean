import artifacts.«olean-r107».ContextScheduleR107

namespace KuuOSR107
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106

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
  let full := coverageOf [.rows,.pending,.endpoint,.ids]
  let masks := ([false,true].flatMap (fun r => [false,true].flatMap (fun p =>
    [false,true].flatMap (fun e => [false,true].map (fun k => (⟨r,p,e,k⟩ : RepairCoverage))))))
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let fields : List RepairField := [.rows,.pending,.endpoint,.ids,.values]
  let faults := contextFaults reg routes xs
  let success := fun (p a b : Packet Nat Nat Nat) (c d : RepairCoverage) (s : ContextSchedule) =>
    let r := runSchedules target p a b s
    let q := gluePacket r.2.2 r.1 r.2.1 c d
    packetCheck reg routes xs q &&
      decide (selectRepairBlocks q r.1 c = q) &&
      decide (selectRepairBlocks q r.2.1 d = q) &&
      decide (selectRepairBlocks q r.2.2 (outsideCoverage c d) = q)
  let firstPlan := leastSchedule (faults pending rows endpoint cr ce)
  let both := leastSchedule (faults target rows rows cr cr)
  let worst := leastSchedule (faults bad bad bad full full)
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R107 missing actual route"
  let some req := first.2.head? | throwError "R107 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realPlan := leastSchedule (contextFaults base realRoutes [[req]] real realBad real ce cr)
  let realFixed := runSchedules real real realBad real realPlan
  let checks : List (String × Bool) := [
    ("empty_schedule_identity", decide (runSchedules target pending rows endpoint ([],[],[]) = (rows,endpoint,pending))),
    ("canonical_scope_coverage", masks.all (fun m => decide (coverageOf (scopeSchedule m) = m))),
    ("canonical_scope_length", masks.all (fun m => decide ((scopeSchedule m).length = scopeCount m))),
    ("three_source_plan_count", decide (scheduleCoverage firstPlan = (cr,ce,cp)) &&
      decide (scheduleLength firstPlan = 3) && success pending rows endpoint cr ce firstPlan),
    ("overlap_two_steps_necessary", decide (scheduleLength both = 2) &&
      success target rows rows cr cr both && !(success target rows rows cr cr ([.rows],[],[])) &&
      !(success target rows rows cr cr ([],[.rows],[]))),
    ("cache_one_step", decide (scopeCount ck = 1) &&
      decide (coverageOf [.ids,.values] = ck) && decide (scopeCount (coverageOf [.ids,.values]) = 1)),
    ("duplicate_is_extra_step", decide (scheduleLength ([.ids,.values],[],[]) = 2) &&
      decide (scheduleCoverage ([.ids,.values],[],[]) = (ck,z,z))),
    ("active_step_exact_decrease", masks.all (fun m => fields.all (fun f =>
      !(scopeUnitActive m f) || decide (scopeCount (subtractScope m (coverageOf [f])) + 1 = scopeCount m)))),
    ("all_masks_coverage_count_bound", masks.all (fun m => decide (scopeCount (coverageOf (scopeSchedule m ++ [RepairField.ids,RepairField.ids])) ≤
      (scopeSchedule m ++ [RepairField.ids,RepairField.ids]).length))),
    ("eight_steps_attained", decide (scheduleLength worst = 8) && success bad bad bad full full worst),
    ("seven_steps_insufficient_worst", !(success bad bad bad full full
      ([.rows,.pending,.endpoint,.ids],[.rows,.pending,.endpoint],[]))),
    ("no_outside_when_full", decide ((faults bad bad bad full full).2.2 = z)),
    ("exact_source_schedule_matrix", refs.all (fun a => masks.all (fun m =>
      let s : ContextSchedule := (scopeSchedule m,[.endpoint,.rows],[.values,.ids])
      decide (runSchedules target bad a endpoint s = repairSources target bad a endpoint (scheduleCoverage s))))),
    ("least_success_matrix", refs.all (fun a => refs.all (fun b => masks.all (fun c => masks.all (fun d =>
      success bad a b c d (leastSchedule (faults bad a b c d))))))),
    ("least_count_bound_matrix", refs.all (fun a => masks.all (fun c => masks.all (fun d =>
      decide (scheduleLength (leastSchedule (faults bad a bad c d)) ≤ 8))))),
    ("actual_schedule", decide (scheduleLength realPlan = 1) && decide (realFixed.1 = real) &&
      packetCheck base realRoutes [[req]] (gluePacket realFixed.2.2 realFixed.1 realFixed.2.1 ce cr))]
  for (name, ok) in checks do
    unless ok do throwError "R107 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R107_COMPUTE " ++ payload.compress)

end KuuOSR107
