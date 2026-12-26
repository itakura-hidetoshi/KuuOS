import artifacts.«olean-r88».RelativeSupportR88

/- R88 controls: restoration returns an explicitly rebuilt candidate.
Off-support modifications are discarded, not certified. -/
namespace KuuOSR88
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let keys := batchKeys xs
  let ref := constructVerified reg routes xs
  let p := ref.val
  let off : Checkpoint Nat Nat Nat := (setBinding p.1 9 e,p.2)
  let offTrace : Checkpoint Nat Nat Nat :=
    (off.1,((p.2.1.1.map (fun r => setBinding r 9 e),p.2.1.2),p.2.2))
  let rebuilt := maskCheckpoint keys reg offTrace
  let some restored := restoreForInput reg routes xs ref offTrace |
    throwError "R88 expected reconstructed restore"
  let wrong : Checkpoint Nat Nat Nat := (setBinding p.1 1 g,p.2)
  let wrongTrace : Checkpoint Nat Nat Nat :=
    (p.1,((p.2.1.1.map (fun r => setBinding r 1 g),p.2.1.2),p.2.2))
  let wrongPending : Checkpoint Nat Nat Nat := (p.1,((p.2.1.1,[[]]),p.2.2))
  let wrongCache : Checkpoint Nat Nat Nat := (p.1,(p.2.1,[]))
  let stoppedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let stopped := constructVerified reg routes stoppedXs
  let emptyRef := constructVerified reg routes []
  let emptyOff : Checkpoint Nat Nat Nat := (setBinding reg 9 e,emptyRef.val.2)
  let some emptyRestored := restoreForInput reg routes [] emptyRef emptyOff |
    throwError "R88 expected empty-input restore"
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R88 missing actual route"
  let some req := first.2.head? | throwError "R88 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let missing := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let realRef := constructVerified missing realRoutes realXs
  let outside := (req.1.1 ++ "!",req.1.2)
  let modified := fun k => if k = outside then
    (if missing outside = none then some e else none) else realRef.val.1 k
  let realOff : Checkpoint Nat (String × String) Nat := (modified,realRef.val.2)
  let some realRestored := restoreForInput missing realRoutes realXs realRef realOff |
    throwError "R88 expected actual reconstructed restore"
  let realWrong : Checkpoint Nat (String × String) Nat :=
    ((fun k => if k = req.1 then none else realRef.val.1 k),realRef.val.2)
  let checks : List (String × Bool) := [
    ("input_support_exact", decide (keys = [1,2])),
    ("reference_accept", (restoreForInput reg routes xs ref p).isSome),
    ("unobserved_raw_difference", checkpointCheck keys offTrace p && decide (offTrace.1 9 ≠ p.1 9)),
    ("rebuild_preserves_observed", checkpointCheck keys rebuilt p),
    ("rebuild_restores_baseline", decide (rebuilt.1 9 = reg 9) && decide (rebuilt.1 9 = some g)),
    ("history_rebuild_baseline", rebuilt.2.1.1.all (fun r => decide (r 9 = some g))),
    ("typed_output_is_rebuilt", decide (restored.val.1 9 = some g) && decide (restored.val.1 9 ≠ offTrace.1 9)),
    ("inside_endpoint_rejected", (restoreForInput reg routes xs ref wrong).isNone),
    ("inside_trace_rejected", (restoreForInput reg routes xs ref wrongTrace).isNone),
    ("pending_change_rejected", (restoreForInput reg routes xs ref wrongPending).isNone),
    ("cache_change_rejected", (restoreForInput reg routes xs ref wrongCache).isNone),
    ("blocked_prefix_preserved", decide (stopped.val.2.1.1.length = 1) && decide (stopped.val.2.1.2 = stoppedXs.drop 1) && decide (stopped.val.1 3 = none)),
    ("empty_input_restores_base", decide (emptyRestored.val.1 9 = some g) && emptyRestored.val.2.1.1.isEmpty),
    ("actual_key_outside", decide (outside ∉ batchKeys realXs) && decide (realOff.1 outside ≠ missing outside)),
    ("actual_reconstructed_restore", decide (realRestored.val.1 outside = missing outside) && decide (realRestored.val.1 req.1 = some req.2) && checkpointCheck (batchKeys realXs) realRestored.val realRef.val),
    ("actual_inside_rejected", (restoreForInput missing realRoutes realXs realRef realWrong).isNone)]
  for (name, ok) in checks do
    unless ok do throwError "R88 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R88_COMPUTE " ++ payload.compress)

end KuuOSR88
