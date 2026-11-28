import artifacts.«olean-r87».CheckpointComparisonR87

/- R87: exact comparisons on finite covered Bool keys, negative controls
on incomplete Nat observations, and local comparisons on actual String keys. -/
namespace KuuOSR87
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Bool Nat := fun _ => none
  let routes : List (Nat × Batch Bool Nat) := [(0,[]),(1,[(false,e)]),(2,[(false,e),(false,g)])]
  let keys := [false,true]
  let q := constructVerified reg routes []
  let good := restoreVerified reg routes [] keys bool_key_cover q q.val
  let advanced := advanceVerified reg routes [] [[(false,e)]] q
  let fresh := constructVerified reg routes [[(false,e)]]
  let wrongEndpoint : Checkpoint Nat Bool Nat := (setBinding reg true e,q.val.2)
  let wrongPending : Checkpoint Nat Bool Nat := (q.val.1,(([],[[]]),q.val.2.2))
  let wrongLength : Checkpoint Nat Bool Nat := (q.val.1,(([reg],[]),q.val.2.2))
  let wrongTrace : Checkpoint Nat Bool Nat :=
    (advanced.val.1,(([reg],[]),advanced.val.2.2))
  let wrongIds : Checkpoint Nat Bool Nat :=
    (q.val.1,(q.val.2.1,q.val.2.2.map (fun p => (p.1+10,p.2))))
  let wrongRows : Checkpoint Nat Bool Nat := (q.val.1,(q.val.2.1,q.val.2.2.reverse))
  let wrongNone : Checkpoint Nat Bool Nat :=
    (q.val.1,(q.val.2.1,(0,none)::q.val.2.2.drop 1))
  let nreg : Registry Nat Nat := fun _ => none
  let np : Checkpoint Nat Nat Nat := (nreg,(([],[]),[]))
  let nq : Checkpoint Nat Nat Nat := (setBinding nreg 1 e,(([],[]),[]))
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R87 missing actual route"
  let some req := first.2.head? | throwError "R87 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let missing := fun k => if k = req.1 then none else realReg k
  let realStart := constructVerified missing realRoutes []
  let realA := advanceVerified missing realRoutes [] [[req]] realStart
  let realB := constructVerified missing realRoutes [[req]]
  let realBad : Checkpoint Nat (String × String) Nat :=
    (realA.val.1,(realA.val.2.1,[]))
  let checks : List (String × Bool) := [
    ("covered_identical_accept", checkpointCheck keys q.val q.val),
    ("typed_restore_accept", good.isSome),
    ("covered_advanced_equal", checkpointCheck keys advanced.val fresh.val),
    ("endpoint_change_reject", !checkpointCheck keys wrongEndpoint q.val),
    ("typed_restore_wrong_endpoint_reject", (restoreVerified reg routes [] keys bool_key_cover q wrongEndpoint).isNone),
    ("pending_change_reject", !checkpointCheck keys wrongPending q.val),
    ("trace_length_change_reject", !checkpointCheck keys wrongLength q.val),
    ("trace_value_change_reject", !checkpointCheck keys wrongTrace advanced.val),
    ("cache_id_change_reject", !checkpointCheck keys wrongIds q.val),
    ("cache_order_change_reject", !checkpointCheck keys wrongRows q.val),
    ("none_empty_distinguished", !checkpointCheck keys wrongNone q.val),
    ("typed_restore_wrong_cache_reject", (restoreVerified reg routes [] keys bool_key_cover q wrongNone).isNone),
    ("partial_key_false_positive", checkpointCheck [0] np nq && decide (np.1 1 ≠ nq.1 1)),
    ("added_key_detects_difference", !checkpointCheck [0,1] np nq),
    ("actual_local_match", checkpointCheck [req.1] realA.val realB.val),
    ("actual_local_cache_reject", !checkpointCheck [req.1] realBad realA.val)]
  for (name, ok) in checks do
    unless ok do throwError "R87 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R87_COMPUTE " ++ payload.compress)

end KuuOSR87
