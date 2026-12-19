import artifacts.«olean-r102».OverlapCompatibilityR102

namespace KuuOSR102
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101

-- Independent single-selection control, not a decision by exchange.
private def overlapMaskControl (c d : RepairCoverage) : RepairCoverage :=
  ⟨c.rows && d.rows,c.pending && d.pending,c.endpoint && d.endpoint,c.cache && d.cache⟩

private theorem maskedBlockEqControl {β : Type} (a b : β) (c d : Bool) :
    (if c && d then b else a) = a ↔
      ((c = true ∧ d = true) → a = b) := by
  cases c <;> cases d
  · simp
  · simp
  · simp
  · exact ⟨fun h _ => h.symm,fun h => (h ⟨rfl,rfl⟩).symm⟩

private theorem overlapEqControl (a b : Packet Nat Nat Nat) (c d : RepairCoverage) :
    selectRepairBlocks a b (overlapMaskControl c d) = a ↔
      OverlapCompatible a b c d := by
  constructor
  · intro h
    exact ⟨(maskedBlockEqControl a.2.1 b.2.1 c.rows d.rows).mp
        (congrArg (fun q : Packet Nat Nat Nat => q.2.1) h),
      (maskedBlockEqControl a.2.2.1 b.2.2.1 c.pending d.pending).mp
        (congrArg (fun q : Packet Nat Nat Nat => q.2.2.1) h),
      (maskedBlockEqControl a.1 b.1 c.endpoint d.endpoint).mp
        (congrArg (fun q : Packet Nat Nat Nat => q.1) h),
      (maskedBlockEqControl a.2.2.2 b.2.2.2 c.cache d.cache).mp
        (congrArg (fun q : Packet Nat Nat Nat => q.2.2.2) h)⟩
  · intro h
    have hr := (maskedBlockEqControl a.2.1 b.2.1 c.rows d.rows).mpr h.1
    have hp := (maskedBlockEqControl a.2.2.1 b.2.2.1 c.pending d.pending).mpr h.2.1
    have he := (maskedBlockEqControl a.1 b.1 c.endpoint d.endpoint).mpr h.2.2.1
    have hc := (maskedBlockEqControl a.2.2.2 b.2.2.2 c.cache d.cache).mpr h.2.2.2
    exact Prod.ext he (Prod.ext hr (Prod.ext hp hc))

local instance overlapCompatibleDecidable (a b : Packet Nat Nat Nat) (c d : RepairCoverage) :
    Decidable (OverlapCompatible a b c d) :=
  decidable_of_iff (selectRepairBlocks a b (overlapMaskControl c d) = a)
    (overlapEqControl a b c d)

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
  let q : Packet Nat Nat Nat := ([],([],xs,[]))
  let comm := fun (p x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    decide (applyRepairFields y gs (applyRepairFields x fs p) =
      applyRepairFields x fs (applyRepairFields y gs p))
  let compat := fun (x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    decide (OverlapCompatible x y (coverageOf fs) (coverageOf gs))
  let schedules : List (List RepairField) :=
    [[],[.rows],[.pending],[.endpoint],[.ids],[.values],[.rows,.endpoint],[.rows,.ids,.values]]
  let refs := [a,endpoint,rows,pending,cacheA,cacheB,cacheC]
  let agrees := fun (p x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    decide (comm p x y fs gs = compat x y fs gs)
  let conflict := fun (x y : Packet Nat Nat Nat) (fs gs : List RepairField) =>
    !(compat x y fs gs) && !(comm q x y fs gs)
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R102 missing actual route"
  let some req := first.2.head? | throwError "R102 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let checks : List (String × Bool) := [
    ("same_reference", schedules.all (fun fs => schedules.all (fun gs => comm q a a fs gs))),
    ("empty_coverage", comm q a endpoint [] [.endpoint] && compat a endpoint [] [.endpoint]),
    ("disjoint_coverage", comm q a endpoint [.rows] [.endpoint] && compat a endpoint [.rows] [.endpoint]),
    ("different_reference_compatible_overlap", decide (a ≠ endpoint) &&
      comm q a endpoint [.rows] [.rows,.endpoint] && compat a endpoint [.rows] [.rows,.endpoint]),
    ("endpoint_conflict", conflict a endpoint [.endpoint] [.endpoint]),
    ("rows_conflict", conflict a rows [.rows] [.rows]),
    ("pending_conflict", conflict a pending [.pending] [.pending]),
    ("cache_conflict", conflict cacheB cacheC [.values] [.values]),
    ("same_ids_different_values", decide (cacheA.2.2.2.map Prod.fst = cacheB.2.2.2.map Prod.fst) &&
      conflict cacheA cacheB [.ids] [.ids]),
    ("same_values_different_ids", decide (cacheA.2.2.2.map Prod.snd = cacheC.2.2.2.map Prod.snd) &&
      conflict cacheA cacheC [.values] [.values]),
    ("ids_values_alias_conflict", conflict cacheA cacheB [.ids] [.values]),
    ("duplicate_coverage", comm q a endpoint [.rows,.rows] [.rows,.endpoint] &&
      compat a endpoint [.rows,.rows] [.rows,.endpoint]),
    ("necessary_sufficient_matrix", refs.all (fun y => schedules.all (fun fs => schedules.all (agrees q a y fs)))),
    ("base_independent_matrix", refs.all (fun y => schedules.all (fun fs => schedules.all (fun gs =>
      decide (comm q a y fs gs = comm a a y fs gs))))),
    ("commutation_not_global_acceptance", comm q a endpoint [.rows] [.endpoint] &&
      !(packetCheck reg routes xs (applyRepairFields endpoint [.endpoint] (applyRepairFields a [.rows] q)))),
    ("actual_reference_conflict", decide (
      applyRepairFields realBad [.endpoint] (applyRepairFields real [.rows] real) =
      applyRepairFields real [.rows] (applyRepairFields realBad [.endpoint] real)) &&
      decide (applyRepairFields realBad [.endpoint] (applyRepairFields real [.endpoint] real) ≠
      applyRepairFields real [.endpoint] (applyRepairFields realBad [.endpoint] real)))]
  for (name, ok) in checks do
    unless ok do throwError "R102 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R102_COMPUTE " ++ payload.compress)

end KuuOSR102
