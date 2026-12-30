import Std
-- a0 KUOS.Architecture.DependentOriginationEtaV139.claims.eq_1
-- a1 KUOS.Architecture.DependentOriginationEtaV139.counter.eq_2
-- a2 KUOS.Architecture.DependentOriginationEtaV139.difference
-- a3 KUOS.Architecture.DependentOriginationEtaV139.firstContact
-- a4 KUOS.Architecture.KanshoBlindV1.blindRank
-- a5 KUOS.Architecture.KanshoGroundV1.blockExcludes
-- a6 KUOS.Architecture.KanshoGroundV1.closed
-- a7 KUOS.Architecture.KanshoGroundV1.seed
-- a8 KUOS.Architecture.MandalaInclusionV1.boundedHit
-- a9 KUOS.Architecture.MandalaInclusionV1.noTrapIff
-- a10 KUOS.Architecture.MandalaInclusionV1.rankOfCover
set_option maxHeartbeats 20000000
theorem lower10 : ∀ a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 : Bool, ((a0 || a1) && (a2 || a3) && (a9 || a10) && (a6 || a7) && (a6 || a7) && (a4 || a9) && (a5 || a7) && (a4 || a8 || a9) && (a9 || a10) && (a8 || a10)) = true → 5 ≤ (a0.toNat) + (a1.toNat) + (a2.toNat) + (a3.toNat) + (a4.toNat) + (a5.toNat) + (a6.toNat) + (a7.toNat) + (a8.toNat) + (a9.toNat) + (a10.toNat) := by
  decide +kernel
#print axioms lower10
