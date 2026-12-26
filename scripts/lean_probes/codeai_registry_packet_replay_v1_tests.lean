import artifacts.«olean-r90».PacketReplayR90

/- R90: independently check rows against the fixed input, including the
first failure. A reference is used only as a test oracle, not by verifyPacket. -/
namespace KuuOSR90
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89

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
  let some restored := verifyPacket reg routes xs p |
    throwError "R90 expected restore"
  let short : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let long : Packet Nat Nat Nat := (p.1 ++ [none],p.2)
  let badValue : Packet Nat Nat Nat := (some g :: p.1.drop 1,p.2)
  let shortTrace : Packet Nat Nat Nat := (p.1,(p.2.1.drop 1,p.2.2))
  let badRow : Packet Nat Nat Nat := (p.1,(p.2.1.map (fun row => row.drop 1),p.2.2))
  let badPending : Packet Nat Nat Nat := (p.1,(p.2.1,[[]],p.2.2.2))
  let badCache : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,[]))
  let stoppedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let stopped := constructVerified reg routes stoppedXs
  let stoppedPacket := encodePacket (batchKeys stoppedXs) stopped.val
  let droppedPending : Packet Nat Nat Nat := (stoppedPacket.1,(stoppedPacket.2.1,[],stoppedPacket.2.2.2))
  let extraRow : Packet Nat Nat Nat :=
    (stoppedPacket.1,(stoppedPacket.2.1 ++ [stoppedPacket.1],stoppedPacket.2.2))
  let emptyPacket := expectedPacket reg routes []
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R90 missing actual route"
  let some req := first.2.head? | throwError "R90 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let missing := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let realPacket := encodePacket (batchKeys realXs) (constructVerified missing realRoutes realXs).val
  let some realRestored := verifyPacket missing realRoutes realXs realPacket |
    throwError "R90 expected actual restore"
  let realBad : Packet Nat (String × String) Nat := ([],realPacket.2)
  let checks : List (String × Bool) := [
    ("expected_packet_exact", decide (expectedPacket reg routes xs = p)),
    ("reference_free_accept", packetCheck reg routes xs p),
    ("typed_restore_reencode", decide (encodePacket keys restored.val = p)),
    ("outside_baseline_preserved", decide (restored.val.1 9 = some g)),
    ("short_endpoint_reject", (verifyPacket reg routes xs short).isNone),
    ("long_endpoint_reject", (verifyPacket reg routes xs long).isNone),
    ("changed_endpoint_reject", (verifyPacket reg routes xs badValue).isNone),
    ("short_history_reject", (verifyPacket reg routes xs shortTrace).isNone),
    ("short_history_row_reject", (verifyPacket reg routes xs badRow).isNone),
    ("pending_change_reject", (verifyPacket reg routes xs badPending).isNone),
    ("cache_change_reject", (verifyPacket reg routes xs badCache).isNone),
    ("blocked_exact_accept", packetCheck reg routes stoppedXs stoppedPacket),
    ("blocked_suffix_and_extra_row_reject", !packetCheck reg routes stoppedXs droppedPending && !packetCheck reg routes stoppedXs extraRow),
    ("empty_packet_accept", (verifyPacket reg routes [] emptyPacket).isSome),
    ("actual_reference_free_restore", decide (encodePacket (batchKeys realXs) realRestored.val = realPacket) && decide (realRestored.val.1 req.1 = some req.2)),
    ("actual_missing_row_reject", (verifyPacket missing realRoutes realXs realBad).isNone)]
  for (name, ok) in checks do
    unless ok do throwError "R90 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R90_COMPUTE " ++ payload.compress)

end KuuOSR90
