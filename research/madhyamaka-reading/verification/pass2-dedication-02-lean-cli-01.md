# #445 実検証（2027-01-02 JST）
- Lean 4.30.0-rc2, commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc; archive SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 verified.
- `lean -DwarningAsError=true Pass2Dedication02.lean`: exit 0. Initial attempts failed (heartbeat, projection reduction, concrete decidability, unused premise); final proof uses explicit linear combination and scope reduction. No sorry/admit/new axioms.
- Source commit 262359df64f1487a03b41ed2fa065605075e3db3; blob f9c6dd23f13ed0fc824710f69abf0fdec02caea4; SHA256 37e4651bba7817f7acf066d6b794f27f8a899f3cba101ce5f260f65e33905330. Exact text readback matched.
- Axioms for 16 theorems: none 2 (collision11, collision22); propext + Quot.sound 11 (mul5, linearResidues, modDiff, modBack, residues, reverseResidue, shortUnique, qNonneg, qBound, qTotal, qWeight); propext + Classical.choice + Quot.sound 3 (unitCases, unitsUnique, longerUnique). No other dependencies reported. Lean core only; not repository-wide CI.
- Fixed PhaseBank source main db2701165a7e8b21bd73aa39959a527407bf89ce blob 7d07676234149605b909a6c66492c538c2c8ede6.
- `python pass2-dedication-02-probe.py phase_axes_445.py`: exit 0. Probe commit f512e9727688c29c6bb0209107592d22fd2faf9f blob 29840a71af77b8a4723eff1ec890bd0317ca7b00 SHA256 0629026aa6af8786fc9510db836761f35cdd92d875422bf0052a1b38288ba18d. Exact source readback matched.
```
boundary 11 HOLD [(0, 1), (0, 1)]
boundary 22 HOLD [(4, 4), (1, 0)]
boundary 33 HOLD [(4, 4), (1, 1)]
boundary 2 HOLD [(1, 1), (1, 1)]
{"K0": 137027, "K1": 253825, "K2": 45045, "actual_read_samples": 1856, "histograms": 435897, "old_duplicate_keys": 245102}
EXIT=0
```
All histogram candidates length 0–32 checked by integer formula independent of actual _read sampling; deterministic 1,856 exact _read samples and 4 exact compare boundary cases. Old duplicate_keys counts extra elements after first occurrence, not all pairs. Ordered PhaseBank separates all four pairs with raw access; comparison not same cost. Formula and candidate use two additional mod5 aggregate measurements. Only first one is Lean-proven here through N=21. Second-moment theorem is ordinary mathematics + finite exhaustive test, no Lean assertion.

## #444 follow-up: explicit candidate
User authorized addition to GitHub. Separate append-only [candidate](pass2-dedication-01-reason-hint.py), commit 494b5b40a510867a6c5d99b9e221e20932423e63, blob 8beeb9bc84b29a197f89949c365414e07405ccb4, SHA256 87a4387016c6dc15153cc7ede3a1ab732483ee8ffb241263cefb3bf43173f9bc. Exact source readback matched. Run with the same pinned PhaseBank:
```
matched 6, wrong reason 30 rejected, stale 72 held, positive/unknown excluded, authority false
EXIT=0
```
Current actual Reading needed for independent comparison; matching stamps alone do not authenticate. Not an active runtime integration, no main change. No observation, memory, provenance, or authority overwritten.
