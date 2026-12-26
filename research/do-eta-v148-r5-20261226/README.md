# DO η v148 R5 — Transport and removal of identity factors in seven site paths

One Lean module importing v147. Existing Kuu and C60 sources are unchanged.

* moveTwice, moveIsoComp and moveComp control transport in the two endpoints. moveFive transports a pentagon. HEq is used only to unpack the equality casts of v145, not to equate distinct witnesses.
* unpackLeft through unpackFour identify all seven original casts. bridgeLeft and bridgeRight and bridgeZero through bridgeFour give actual invertible modifications to reductions with unit factors removed via the native unitor and the postcomposition identity isomorphism. The binary tree indexed by path4 has no such leaf to remove.
* startEq and endEq rebracket the v147 exchange paths to the original endpoints, using pullComp. modelLeft and modelRight contract to direct. alignedPentagon transports the v147 pentagon to the original hom category without an extra hypothesis.
* Scope: the seven residual comparisons reduceLeft ≅ modelLeft, reduceRight ≅ modelRight and reduceZero ... reduceFour ≅ modelZero ... modelFour remain open. Thus this is not yet unconditional coherence for the v145 representatives or a full indexed universal property.

Validation https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51899377408

Base 837fbd6c810157ff1a384e25bdd25356682f30a7 candidate 55d35e4afb73e0da31cd0a03ff5368cb12435a48 Lean blob 4c0d0fb440f6fed427a403288eca311543eb4fd4

Source SHA-256 023a252c63b2e88514fd719059996dc3bf98934ab155d12b3a118c2302d23a43 receipt 95421239a8675e82f3e3a189c4250b73457ec19c239c18b88593175b31500532

[PR #4129](https://github.com/itakura-hidetoshi/KuuOS/pull/4129) merged at 915375adb883910613298a42ca9d70117fa79135. Governance succeeded. Four merge checks passed, Lean Formal Validation was cancelled after a later push. See successor checks separately. See publication.json for separate runner identities, dependency closure, axiom comparisons and repair history.
