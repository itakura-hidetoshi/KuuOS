import artifacts.«olean-r91».PacketDiagnosticsR91

/- R91 candidate controls. UNVERIFIED. No certified comparison counts. -/
namespace KuuOSR91
open KuuOSR69 KuuOSR72 KuuOSR73 KuuOSR77 KuuOSR79 KuuOSR80 KuuOSR81 KuuOSR82 KuuOSR83 KuuOSR84 KuuOSR85 KuuOSR86 KuuOSR87 KuuOSR88 KuuOSR89 KuuOSR90

set_option maxRecDepth 16384 in
set_option maxHeartbeats 12000000 in
run_cmd do
  let e : Basis Nat := ∅
  let g : Basis Nat := {∅}
  let reg : Registry Nat Nat := fun k => if k = 9 then some g else none
  let routes : List (Nat × Batch Nat Nat) := [(0,[]),(1,[(1,e)]),(2,[(9,g)]),(3,[(1,e),(1,g)])]
  let xs : List (Batch Nat Nat) := [[(1,e)],[(2,e)]]
  let p := expectedPacket reg routes xs
  let missing : Packet Nat Nat Nat := (p.1,(p.2.1.take 1,p.2.2))
  let missingAll : Packet Nat Nat Nat := (p.1,([],p.2.2))
  let shortRow : Packet Nat Nat Nat := (p.1,(p.2.1.map (fun row => row.drop 1),p.2.2))
  let secondRow : Packet Nat Nat Nat := (p.1,(p.2.1.take 1 ++ [p.1.drop 1],p.2.2))
  let extra : Packet Nat Nat Nat := (p.1,(p.2.1 ++ [p.1],p.2.2))
  let wrongPending : Packet Nat Nat Nat := (p.1,(p.2.1,[[]],p.2.2.2))
  let wrongEndpoint : Packet Nat Nat Nat := (p.1.drop 1,p.2)
  let wrongIds : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1+1,r.2))))
  let wrongValues : Packet Nat Nat Nat := (p.1,(p.2.1,p.2.2.1,p.2.2.2.map (fun r => (r.1,none))))
  let blockedXs : List (Batch Nat Nat) := [[(1,e)],[(1,g)],[(3,e)]]
  let blocked := expectedPacket reg routes blockedXs
  let dropped : Packet Nat Nat Nat := (blocked.1,(blocked.2.1,[],blocked.2.2.2))
  let blockedExtra : Packet Nat Nat Nat := (blocked.1,(blocked.2.1 ++ [blocked.1],blocked.2.2))
  let empty := expectedPacket reg routes []
  let realRoutes := KuuOSR77.actualRoutes
  let some first := realRoutes.head? | throwError "R91 missing actual route"
  let some req := first.2.head? | throwError "R91 missing actual requirement"
  let realReg := KuuOSR71.observedRegistry
  let base := fun k => if k = req.1 then none else realReg k
  let realXs := [[req]]
  let real := expectedPacket base realRoutes realXs
  let realBad : Packet Nat (String × String) Nat := (real.1,([],real.2.2))
  let checks : List (String × Bool) := [
    ("valid_packet_no_fault", (diagnosePacket reg routes xs p).isNone),
    ("missing_second_row_at_one", decide (diagnosePacket reg routes xs missing = some (.history (1,.missingRow)))),
    ("missing_first_row_at_zero", decide (diagnosePacket reg routes xs missingAll = some (.history (0,.missingRow)))),
    ("first_row_mismatch_at_zero", decide (diagnosePacket reg routes xs shortRow = some (.history (0,.rowMismatch)))),
    ("second_row_mismatch_at_one", decide (diagnosePacket reg routes xs secondRow = some (.history (1,.rowMismatch)))),
    ("extra_row_at_end", decide (diagnosePacket reg routes xs extra = some (.history (2,.extraRows)))),
    ("pending_mismatch_at_end", decide (diagnosePacket reg routes xs wrongPending = some (.history (2,.pendingMismatch)))),
    ("endpoint_mismatch", decide (diagnosePacket reg routes xs wrongEndpoint = some .endpointMismatch)),
    ("cache_ids_mismatch", decide (diagnosePacket reg routes xs wrongIds = some .cacheIdsMismatch)),
    ("cache_values_mismatch", decide (diagnosePacket reg routes xs wrongValues = some .cacheValuesMismatch)),
    ("correct_blocked_packet_no_fault", (diagnosePacket reg routes blockedXs blocked).isNone),
    ("dropped_blocked_suffix_at_one", decide (diagnosePacket reg routes blockedXs dropped = some (.history (1,.pendingMismatch)))),
    ("extra_blocked_row_at_one", decide (diagnosePacket reg routes blockedXs blockedExtra = some (.history (1,.extraRows)))),
    ("empty_packet_no_fault", (diagnosePacket reg routes [] empty).isNone),
    ("actual_packet_no_fault", (diagnosePacket base realRoutes realXs real).isNone),
    ("actual_missing_row_fault", decide (diagnosePacket base realRoutes realXs realBad = some (.history (0,.missingRow))))]
  for (name, ok) in checks do
    unless ok do throwError "R91 failed comparison: {name}"
  let payload := Lean.Json.mkObj (checks.map (fun (name, ok) => (name, Lean.toJson ok)))
  Lean.Elab.Command.liftIO <| IO.println ("KUUOS_R91_COMPUTE " ++ payload.compress)

end KuuOSR91
