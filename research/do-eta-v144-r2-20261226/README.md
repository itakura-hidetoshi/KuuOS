# DO η v144 R2 — Cover tests, lifting of coherence and strict filler fibres

Imports v143 only. Adds one Lean file. No change to Kuu, C60, the generators or the history relations.

* coverIff characterizes compatibility for fixed E by the empty-cover test, effective descent and unique arrow gluing for every T-admissible diagram and every target. siteComposition proves stability and siteComparison supplies the pseudonatural square under SmallCocomplete.
* representativeTest and extensionTest check intermediate covers at images of raw objects. The sieve and evaluator still use localization.
* liftedIso, liftedMap, liftTriangle and liftPentagon lift invertible modifications and commuting diagrams along generator restriction on each hom category. The concrete pentagon and triangle for v143.transferComp / transferUnit still need the restricted diagrams and global naturality.
* For arbitrary strict extension problems in a category, recoverFibre splits the map on individual fillers. fibreCriterion and fibreLoss give the universal test and a witness. This applies to strict simplicial extension problems. It does not determine homotopy fibres or the criterion for horns alone.

Validation https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51872764735

Base f7f32edd71bd7b0f8075f118f71c4650f6b755d6 candidate 6b36a38c60d6ba663046c4818780fc6be0cb543a Lean blob 28ff2c183cc3e3ac0f3c3c03371ac648df8f0a45

Source SHA-256 629730e4eb6b97de47f42fdab2d322e86e426a161e32199e10451aab0dd90ddb receipt d870f64cc3878019133e9327339ddfa483de5b96b0c9f7474eeb0978bdaf6167

[PR #4115](https://github.com/itakura-hidetoshi/KuuOS/pull/4115) merged at 4a5e4db914a2e8099c2494ce99b9fc0bcce42614. Governance and post-merge checks succeeded. See publication.json for separate runner identities, dependency closure, axiom comparisons and the R1 repair.
