# T1564-04-03 | Lean Web verification 01

- Date: 2026-12-09 JST.
- Runner: https://live.lean-lang.org/, Latest Mathlib with Lean v4.37.0-rc2. No explicit imports.
- File: `lean/Ch04V03FruitIndexedCause.lean`; 3995 bytes, UTF-8 and LF.
- SHA-256: `877575db89bbbee8dfe23bd49ca8cf120a69df3f74093118b6ad99100e6ca73e`; Git blob: `43e37bc613aa28c247099ab8754d7efd88f069a3`.
- Full source copied back from the editor and compared; independent hashing confirmed both identities.
- Final Infoview at EOF `MathlibDemo.lean:126:0`: 9 information messages, 0 warnings, 0 errors. The original 7 passed; the two-candidate revision passed with 8. After adding a cutoff- and token-indexed example, all 9 were rechecked. No CLI exit status is exposed.

## Final #print axioms

- `MadhyamakaReading.Ch04V03.noActualRoleForAbsentFruit`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.noActualRoleAtAllNeedsCoverage`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.capacityCanPrecedeActualRole`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.attemptedActivationCanLackTargetEffect`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.missingTargetDoesNotExcludeOtherFruit`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.pastActualRoleNeedNotRequireCurrentFruit`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.sufficientActivationAndCapacityYieldOccurrence`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.occurrenceDoesNotSelectOneCapableCandidate`: does not depend on any axioms.
- `MadhyamakaReading.Ch04V03.earlierAbsenceDoesNotRefuteLaterOccurrence`: does not depend on any axioms.

No new axioms, `sorry`, or `admit`. The explicit conditions and countermodels are synthetic. The result does not prove the root verse, a real causal law, or a KuuOS runtime guarantee.
