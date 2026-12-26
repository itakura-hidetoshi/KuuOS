# DO η v147 R2 — Counit exchange and coherence on a fixed bracketing

One Lean module importing v146. No change to Kuu, C60, localization or the existing history relations.

* swapCell is an invertible modification between the two orders of horizontal composition, built from pseudonaturality. exchangeLaw uses 2-cell naturality and both composition laws. swapNatural and swapComposite give a pentagon for three composable transformations.
* siteFour uses baseSquare, a counit precomposed by pullback, and a second counit followed by pullback and inverse restriction. The four restricted comparisons are constructed. restoredEdges identifies the five recovered edges with the actual whiskered swaps. sitePentagon requires no input modifications.
* unitPair uses both native triangles, the identity compositor and direct (transferComp). siteTriangle proves cancellation on the resulting two reduced unit paths. universalChange combines essential image transport with the base square and the unit and composition equivalences.
* Scope: fixed bracketing of the composable counits and unit loops. Identification with the equality-transported v145.insertLeft, insertRight and path0 through path4, including all non-strict compositors, is still open. This does not claim full indexed pseudonaturality on those representatives.

Validation https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51890199643

Base 19f304f4f2f1063d7583ee9cc327f61cd0c982d6 candidate 6bcc34f5b208e3682acd75b402009defa5aaa870 Lean blob e3471d6d3c29a0b8120819ff8ba8b7170e14a709

Source SHA-256 4f1714df064d2ccb62e713784c6c3710ce478f81e68de9914e3a0c9981c57eb5 receipt 9af338f8825b74efcb95de83cd6c2db10f9a3398cc39897d94f6b853fbe26d03

[PR #4124](https://github.com/itakura-hidetoshi/KuuOS/pull/4124) merged at 837fbd6c810157ff1a384e25bdd25356682f30a7. Governance and post-merge checks succeeded. See publication.json for separate runner identities, dependency closure, axiom comparisons and repair history.
