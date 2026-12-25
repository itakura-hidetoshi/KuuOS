# DO η v142 R2

The new module imports v141 and leaves the existing C60 and Kuu modules unchanged.

* For Cat-valued raw data with pointwise W-adjoint equivalences, directTest characterizes existence up to equivalence of a cocontinuous extension along rawEta by trivial generated holonomy, the raw empty-cover test and intermediate descent for all lifts. compareLifts proves equivalence of any two presentations. After existence is settled, boundaryTest permits testing a single lift. No groupoid hypothesis is used.
* etaRestriction and rawRestrictionEq identify the underlying restrictions. etaRecovery and imageIff compare the explicit cocontinuous extension with the original diagram. SmallCocomplete ranges over small category indices and Cat weights at the specified universe levels.
* refinementSquare gives a pseudonatural equivalence for a refinement of topologies on a fixed category. It does not assert coherence over all changes of base category.
* irreversibleIff and diagonalIff reflect invertibility and existence of diagonal fillers for modifications under generator restriction. reflectionObstruction tests the separate stackification step by postcomposition with its unit. Arbitrary higher dimensions are outside this statement.

## Evidence

[Lean source](https://github.com/itakura-hidetoshi/KuuOS/blob/07ed6e3cc2a95fc39863f58d4464535bb15ad762/formal/KUOS/Architecture/DependentOriginationEtaV142.lean) · [PR #4108](https://github.com/itakura-hidetoshi/KuuOS/pull/4108) · [Sandbox and independent certification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51861347290) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51862400533)

Source SHA-256 `e969c16cc6ccb60bf1001fce736404984d6414d8465a308804d37a6edc5b89ae`

Receipt digest `34e1570684cb72276f4fedc389fce217c55590ea0bb5c07304676568ffb7280f`

The receipt records the pre-publication state. The merged source matches its candidate blob. See publication.json for integration, repairs and automatic checks.
