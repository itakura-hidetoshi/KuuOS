import artifacts.«olean-r89».FinitePacketR89

/- R89 controls compare exact finite packets, including duplicate input keys.
The data model is finite, but it is not yet an external byte codec. -/
namespace KuuOSR89
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88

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
  let p := encodePacket keys ref.val
  let rebuilt := decodePacket keys reg p
  let some restored := restorePacket reg routes xs ref p |
    throwError "R89 expected restore"
  let short : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let long : Packet Nat Nat Nat := (p.1 ++ [none],p.2)
  let badValue : Packet Nat Nat Nat := (some g :: p.1.drop 1,p.2)
  let shortTrace : Packet Nat Nat Nat := (p.1,(p.2.1.drop 1,p.2.2))
  let badRow : Packet Nat Nat Nat := (p.1,(p.2.1.map (fun row => row.drop 1),p.2.2))
  let badPending : Packet Nat Nat Nat := (p.1,(p.2.1,[[]],p.2.2.2))
  let badCache : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,[]))
  let stoppedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let stopped := constructVerified reg routes stoppedXs
  let stopKeys := batchKeys stoppedXs
  let stoppedPacket := encodePacket stopKeys stopped.val
  let duplicateConflict : Packet Nat Nat Nat :=
    ([some e,some g,none],stoppedPacket.2)
  let emptyRef := constructVerified reg routes []
  let emptyPacket := encodePacket [] emptyRef.val
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R89 missing actual route"
  let some req := first.2.head? | throwError "R89 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let missing := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let realRef := constructVerified missing realRoutes realXs
  let realKeys := batchKeys realXs
  let realPacket := encodePacket realKeys realRef.val
  let some realRestored := restorePacket missing realRoutes realXs realRef realPacket |
    throwError "R89 expected actual restore"
  let realBad : Packet Nat (String × String) Nat := ([],realPacket.2)
  let checks : List (String × Bool) := [
    ("finite_endpoint_length", decide (p.1.length = keys.length)),
    ("finite_history_lengths", p.2.1.all (fun row => decide (row.length = keys.length))),
    ("packet_reencode", decide (encodePacket keys rebuilt = p)),
    ("restore_reencode", decide (encodePacket keys restored.val = p)),
    ("outside_baseline_preserved", decide (restored.val.1 9 = some g)),
    ("short_endpoint_reject", (restorePacket reg routes xs ref short).isNone),
    ("long_endpoint_reject", (restorePacket reg routes xs ref long).isNone),
    ("changed_endpoint_reject", (restorePacket reg routes xs ref badValue).isNone),
    ("short_history_reject", (restorePacket reg routes xs ref shortTrace).isNone),
    ("short_history_row_reject", (restorePacket reg routes xs ref badRow).isNone),
    ("pending_change_reject", (restorePacket reg routes xs ref badPending).isNone),
    ("cache_change_reject", (restorePacket reg routes xs ref badCache).isNone),
    ("duplicate_key_conflict_reject", decide (stopKeys = [1,1,3]) && (restorePacket reg routes stoppedXs stopped duplicateConflict).isNone && (restorePacket reg routes stoppedXs stopped stoppedPacket).isSome),
    ("empty_packet_accept", (restorePacket reg routes [] emptyRef emptyPacket).isSome),
    ("actual_packet_roundtrip", decide (encodePacket realKeys realRestored.val = realPacket) && decide (realRestored.val.1 req.1 = some req.2)),
    ("actual_missing_row_reject", (restorePacket missing realRoutes realXs realRef realBad).isNone)]
  for (name, ok) in checks do
    unless ok do throwError "R89 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R89_COMPUTE " ++ payload.compress)

end KuuOSR89
