import artifacts.«olean-r111».CertifiedCheckpointR111

namespace KuuOSR111
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR74 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90 KuuOSR91 KuuOSR92 KuuOSR93 KuuOSR94 KuuOSR95 KuuOSR96 KuuOSR97 KuuOSR98 KuuOSR99 KuuOSR100 KuuOSR101 KuuOSR102 KuuOSR103 KuuOSR104 KuuOSR105 KuuOSR106 KuuOSR107 KuuOSR108 KuuOSR109 KuuOSR110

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
  let mk := canonicalCheckpoint reg routes xs
  let check := checkpointCheck reg routes xs
  let f := faults pending rows endpoint cr ce
  let first := mk pending rows endpoint cr ce 1
  let alteredLeft : PrefixCheckpoint Nat Nat Nat := ((endpoint,first.1.2.1,first.1.2.2),first.2)
  let alteredRight : PrefixCheckpoint Nat Nat Nat := ((first.1.1,target,first.1.2.2),first.2)
  let wrongCount : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1+1,first.2.2)
  let wrongFault : PrefixCheckpoint Nat Nat Nat := (first.1,first.2.1,(ce,z,cp))
  let realRoutes := KuuOSR77.actualRoutes
  let some realFirst := realRoutes.head? | throwError "R111 missing actual route"
  let some req := realFirst.2.head? | throwError "R111 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let real := expectedPacket base realRoutes [[req]]
  let realBad : Packet Nat (String × String) Nat := (real.1 ++ [none],real.2)
  let realCheckpoint := canonicalCheckpoint base realRoutes [[req]] real realBad real ce cr 0
  let enter := admitCheckpoint reg routes xs pending rows endpoint cr ce
  let cert := certifiedCanonical reg routes xs pending rows endpoint cr ce
  let step := advanceCertified reg routes xs pending rows endpoint cr ce
  let finish := finishCertified reg routes xs pending rows endpoint cr ce
  let guarded := advanceCheckpoint reg routes xs pending rows endpoint cr ce
  let q := mk pending rows endpoint cr ce
  let small := [0,1,2,3,9]
  let admissionOk : Bool :=
    match enter 1 first with
    | none => false
    | some v => decide (v.val = first)
  let realAdvanceOk : Bool :=
    match admitCheckpoint base realRoutes [[req]] real realBad real ce cr 0 realCheckpoint with
    | none => false
    | some v =>
      let out := advanceCertified base realRoutes [[req]] real realBad real ce cr 0 1 (by decide) v
      checkpointCheck base realRoutes [[req]] real realBad real ce cr 1 out.val
  let checks : List (String × Bool) := [
    ("admit_canonical", admissionOk),
    ("reject_wrong_state", (enter 1 alteredRight).isNone),
    ("reject_wrong_count", (enter 1 wrongCount).isNone),
    ("reject_wrong_mask", decide (inventoryCount wrongFault.2.2 = inventoryCount first.2.2) &&
      (enter 1 wrongFault).isNone),
    ("reject_same_observation", decide (faults alteredLeft.1.2.2 alteredLeft.1.1 alteredLeft.1.2.1 cr ce = first.2.2) &&
      (enter 1 alteredLeft).isNone),
    ("admission_matrix", refs.all (fun a => budgets.all (fun n =>
      (admitCheckpoint reg routes xs bad a endpoint cr ce n (mk bad a endpoint cr ce n)).isSome))),
    ("certified_advance_matrix", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((step n m h (cert n)).val = q m) else true))),
    ("certified_composition_matrix", small.all (fun n => small.all (fun m => small.all (fun k =>
      if h : n ≤ m ∧ m ≤ k then decide ((step m k h.2 (step n m h.1 (cert n))).val =
        (step n k (h.1.trans h.2) (cert n)).val) else true)))),
    ("certified_identity", small.all (fun n => decide ((step n n (Nat.le_refl n) (cert n)).val = (cert n).val))),
    ("certified_matches_guarded", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide (guarded n m (cert n).val = some (step n m h (cert n)).val) else true))),
    ("certified_delta_count", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide ((cert n).val.2.1 + scheduleLength (segmentSchedule f n m) =
        (step n m h (cert n)).val.2.1) else true))),
    ("certified_finish_matches", small.all (fun n => decide (resumeCheckpoint reg routes xs pending rows endpoint cr ce n (cert n).val =
      some (finish n (cert n))))),
    ("finish_after_advance", small.all (fun n => small.all (fun m =>
      if h : n ≤ m then decide (finish m (step n m h (cert n)) = finish n (cert n)) else true))),
    ("saturated_certified", decide ((step 3 9 (by decide) (cert 3)).val = (cert 3).val)),
    ("residual_checked", small.all (fun n => check pending rows endpoint cr ce n (cert n).val &&
      decide (inventoryCount (cert n).val.2.2 = inventoryCount f - n))),
    ("actual_certified_advance", realAdvanceOk)]
  for (name, ok) in checks do
    unless ok do throwError "R111 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R111_COMPUTE " ++ payload.compress)

end KuuOSR111
