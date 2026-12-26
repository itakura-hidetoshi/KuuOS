# DO η v148 Transfer R7 — Endpoint transport for site units and compositors

One additive Lean module importing v147. 25 declarations, 18 theorems. Standalone from the parallel seven-path work.

* Transport preserves composition, inverses and identities and reflects equality of modifications. movePre, movePost and moveSwap transport both horizontal legs and the exchange cell.
* sourceComp, targetComp, targetUnit identify the actual endpoints. unitComparison and compComparison give equivalences between comparison types in the two frames. unitRoundTrip and compRoundTrip recover the original paths.
* No inhabitant of either comparison type is inferred from its equivalence. Direct HEq for transferUnit / transferComp timed out and is excluded. Seven comparisons and full indexed pseudonaturality remain open.

[Sandbox and independent runner](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51899915090) · 18/18 axiom checks · 11237 transitive dependencies.
Base 837fbd6c810157ff1a384e25bdd25356682f30a7 validation 7a5a4ad6465b6766c6e76969e826db0e60b59b4c blob 0ccca86401f67417ff8dcdd0ed807e2f96888522
Receipt 32dbc6c341b142e8325dfda1181bf2fc315c3fead193b8d62597615f16aa8bd8

Merged in [#4127](https://github.com/itakura-hidetoshi/KuuOS/pull/4127) at 001e47d850dee09282548ce07f2d18635369aa0a.

The receipt records pre-publication state. The merged source matches its candidate blob. See publication.json for job identifiers and the repair history.

Next, construct the unitComparison and compComparison inputs using the native unit and the twice postcomposed base square. Then compare the seven reduced paths with the normalized v147 legs, retaining the non-strict compositors.
