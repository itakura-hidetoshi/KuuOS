# #446 実検証（2027-01-02 JST）
- Official Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc, archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified.
- `lean -DwarningAsError=true Pass2Dedication03.lean`: initial reserved keyword partial rejected; renamed partialMissing, added explicit directed-cycle and branching history counterexamples; final exit 0. 32 theorems; no sorry/admit/new axiom.
- Source commit ee2816cabf049bf71911312ffc23d5657ce5f784; blob e76ee87520ee536aef33949dcc1fd0f9f8f2f582; SHA256 9d8c3059053fcd254a3a7b5d5bb2812587434e10d46d734c18a29a20916d6ae4. Exact text readback matched.
- Axioms: 19 none; 4 propext (adjacentSharedNotTrans, sameLaterDifferentSource, proposeSound, proposeNone); 9 propext+Quot.sound (validIff, rejectMoved, rejectScope, rejectBasis, proposalValid, freshTargetAfterChange, sameTargetNewBasis, sameStampNotEnough, sameNumberDifferentScope). Lean core, no repository-wide CI or runtime deployment.
- PhaseBank reviewed at exact main 9e5192de06324a5e8b7f619e4e8f7adb4c4a795d; unchanged blob7d07676234149605b909a6c66492c538c2c8ede6. Prior candidate blob8beeb9bc84b29a197f89949c365414e07405ccb4 read, not changed.
- `python pass2-dedication-03-target-hint.py phase_axes_446.py`: validates pinned source hash, imports actual PhaseBank and calls compare on supplied two-by-two synthetic rows. Candidate commit 8ddf42308f0422b23ad312111e992e2b76e310bf; blob2eae64ba2bfbb8fa0637001a93774c474651c575; SHA256 24b0249140132cfa903c4cf5de2bf38cf0b8698712104fecaf47f4777588478a; exact readback.
```
{"accepted_identical_content": 15, "disjoint": 50, "first_retained": 120, "new_valid": 225, "other_old_remains": 55, "rejected_changed_content": 210, "rejected_new_revision": 225, "rejected_new_scope": 225}
fixed_slot_budget [0, 8, 12, 14, 15]
same target/new content, wrong stamped target, no raw, invalid scope/shape and nonmissing controls passed
EXIT=0
```
Each count is a finite scenario count, not a frequency estimate. Old-first retained 120/225, other old missing position still exists 55/225, disjoint 50/225. New target accepted 225/225 *given exact current synthetic raw*, not improvement under equal information/cost, no real-world observation executed. Same-content same-revision accepted 15; revision change always rejects even identical values. New-scope inputs tested with reversed positional identity map, no identity inferred from raw same index. A correct scope label and revision must be independently established; digest does not authenticate source observation. Candidate snapshot constructed from actual local compare and supplied raw in these tests, not an anti-forgery API. Main, strict空, C60 and runtime unchanged.
