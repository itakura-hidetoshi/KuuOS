import artifacts.«olean-r112».PreparedContextR112

namespace KuuOSR112
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110 KuuOSR111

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
  let refs := [target,endpoint,rows,pending,cacheBad,bad]
  let budgets := List.range 13
  let faults := contextFaults reg routes xs
  let f := faults pending rows endpoint cr ce
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R112 missing actual route"
  let some req := realFirst.2.head? | throwError "R112 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let prep := prepareContext reg routes xs pending rows endpoint cr ce
  let enter := admitPrepared reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let step := advancePrepared reg routes xs pending rows endpoint cr ce prep
  let oldStep := advanceCertified reg routes xs pending rows endpoint cr ce
  let finish := finishPrepared reg routes xs pending rows endpoint cr ce prep
  let oldFinish := finishCertified reg routes xs pending rows endpoint cr ce
  let small := [0,1,2,3,9]
  let wrongMask : ContextFaultInventory := (ce,cr,cp)
  let enterOk : Bool :=
    match enter (target,f) with
    | none => false
    | some v => decide (v.val = (target,f))
  let realOk : Bool :=
    let ctx := prepareContext base realRoutes [[req]] real realBad real ce cr
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let out := advancePrepared base realRoutes [[req]] real realBad real ce cr ctx 0 1 (by decide) v
      checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 out.val
  let checks : List (String × Bool) := [
    ("prepared_target", decide (prep.val.1 = target)),
    ("prepared_faults", decide (prep.val.2 = f)),
    ("admit_exact_cache", enterOk),
    ("reject_wrong_target", (enter (endpoint,f)).isNone),
    ("reject_wrong_mask", (enter (target,(z,z,z))).isNone),
    ("reject_same_count_mask", decide (inventoryCount wrongMask = inventoryCount f) &&
      (enter (target,wrongMask)).isNone),
    ("prepared_cache_matrix", refs.all (fun a =>
      let ctx := prepareContext reg routes xs bad a endpoint cr ce
      decide (ctx.val.1 = target) && decide (ctx.val.2 = faults bad a endpoint cr ce) &&
      (admitPrepared reg routes xs bad a endpoint cr ce ctx.val).isSome)),
    ("cached_core_matrix", budgets.all (fun n => budgets.all (fun m =>
      decide (cachedCore prep.val n m (cert n).val =
        advanceCore reg routes xs pending rows endpoint cr ce n m (cert n).val)))),
    ("prepared_advance_matrix", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((step n m h (cert n)).val = (oldStep n m h (cert n)).val) else true))),
    ("prepared_identity", small.all (fun n => decide ((step n n (Nat.le_refl n) (cert n)).val = (cert n).val))),
    ("prepared_compose", small.all (fun n => small.all (fun m => small.all (fun k =>
      if h : n ≤ m ∧ m ≤ k then decide ((step m k h.2 (step n m h.1 (cert n))).val =
        (step n k (h.1.trans h.2) (cert n)).val) else true)))),
    ("prepared_delta_count", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((cert n).val.2.1 + scheduleLength (segmentSchedule prep.val.2 n m) =
        (step n m h (cert n)).val.2.1) else true))),
    ("prepared_residual_count", small.all (fun n => decide (inventoryCount (cert n).val.2.2 =
      inventoryCount prep.val.2 - n))),
    ("prepared_finish_matches", small.all (fun n => decide (finish n (cert n) = oldFinish n (cert n)))),
    ("prepared_finish_after_advance", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide (finish m (step n m h (cert n)) = finish n (cert n)) else true))),
    ("actual_prepared_advance", realOk)]
  for (name, ok) in checks do
    unless ok do throwError "R112 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R112_COMPUTE " ++ payload.compress)

end KuuOSR112
