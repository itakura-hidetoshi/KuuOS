# R38 exact shared-scope archival readout

An additive shadow candidate, not a new layer of trust or a retirement of
R34–R37. Reuse the unchanged coordinator fence, unanimous group pin,
durable projection, authenticated terminal replay and archive Gate.

The scope (coordinator term, witness membership, configuration epoch) is
common to a batch. Retain the original per-root ReadEvidence: point,
binding, content digest and authority flag. Packing and expansion are
lossless for a nonempty legacy collection with the same scope and unique
root keys. Wire decoding checks canonical structure, not authorization.
All actual reads recheck the live scope and genuine per-root Gate.

Hold the existing fence, group pin and projection transaction once per
batch operation instead of separately for every root. The terminal
journal is still authenticated for each root, and a local refusal is
preserved as its root key, exception type and reason. A common-scope
failure blocks the entire operation before returning its results; it is
not an assertion that every local root has been evaluated. In mixed
multi-fault cases the error priority can differ from sequential reads.
There is no claim of all-input observational equivalence, a global
admission, or atomic delivery after unlocking.

Compare the existing R37 route with the candidate on all 25 genuine
roots at genesis, revocation, narrower and restored contexts, witness
rotation, coordinator transfer, additional revocation and reobservation.
Compare exact evidence, reconstructed bytes and local refusal records.
Measure canonical JSON bytes for the same evidence fields and counts of
group pins and exact projection checks; not heap usage, elapsed time, or
compression of the original archive. Test forged evidence fields,
unknown roots, stale scopes, partial update, missing terminal DB,
projection rollback and total trust reset.

Design sources inspected at canonical main c3d8e46e37cd6237ce67d696988a4dae680a9ee1:
- formal/KUOS/OpenHorizon/MemoryOSExactSensorCoreV0_88.lean
  (9592794c16b6b86496468abc4c4e4d86973ad77c):
  erase_kernel_eq_of_dominated, exact_sensor_core_trans.
- formal/KUOS/OpenHorizon/MemoryOSProvenanceDAGRevocationV0_68.lean
  (192abbc494ce65d62c51928e1b906bf1e0cc0c27):
  revoked_ancestor_blocks_admission.
- formal/KUOS/WORLD/KuuOSSelfOrganizingImprovementLoopV0_78.lean
  (8473959da721138091ae9734bde580360f939fdc):
  valid_adoption_is_shadow_and_reobservation_safe.
- formal/KUOS/VerifyOS/EvidenceBoundVerificationV0_1.lean
  (cb022ee1b0d43d5a67f38f879cc7e06f60092f9c):
  verifyOS_grants_no_execution_or_final_authority.

These are design references with their own mathematical premises, not
proofs of the Python adapter or a new Lean refinement. No DecisionOS
to PlanOS bypass, WaOS modification, permission, production revocation,
native F55 semantic bridge, distributed fencing, R33 R2 integration,
old route GRAVE, source deletion, or new Lean theorem is claimed.
The finite shadow comparison must succeed before any retirement study.
The previous retained fence and exclusive raw endpoints remain trusted.
