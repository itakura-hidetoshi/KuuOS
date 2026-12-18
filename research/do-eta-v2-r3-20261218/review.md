# DO η v2 — higher restriction on Hom categories

Direct research candidate. Base 1c4878ffce6d263c6225729b0e277cad58188c80. Whole formal catalog 17197740163, digest 99188e1f2283fef3e54b3d9b2511f994ff8ff99dd4dbc7fb2bd73063e3ea3f4f. Cross-family lexical review of 2937 files for precomposition, StrongTrans, equivalence, mapping and actual lift, followed by targeted source inspection via GitHub MCP. The lexical review is not a novelty certificate. Pinned Mathlib 5450b53e5ddc75d46418fabb605edbf36bd0beb6.

| Prior source | Blob | Interface and scope |
| --- | --- | --- |
| DO η v1 | d4b89a2cee4af1640ca2b6112bfa67dd3f4ab4d8 | relativeRepresentation and physicalNoGo concern ordinary diagrams. Parent independent run 50226671238. Keep its R1 and R2 history. Use the pinned Lake parent build for independent MCP to avoid the R2 parent rematerialization discrepancy. |
| v5.61 | 2f5fc2cda780527ba59a57acf1172a3d2bbce61a | strongTrans and modification restrict along K. Construct inverse images of their data and prove coherence. |
| C60 v7.17 | 0a7969115e39f615ea5c17b8e59a8c9644a46233 | selectedV717Surjective, selectedV717LocalEquivalence supply the hypotheses after checking injectivity on vertices. Keep noninvertible modifications. |
| DO₂ v2.9, v4.92, v5.11 | 4e8a77e22e71f78651296ee0eb32893a213fd357, d94080e31ccc69ce14ab8cc931afda9d44adb127, f0f9cb39a89959d988d3cfd2802284903cb7ee06 | The induced stack Hom category needs unwrapping. Apply the canonical exactUniversalAmbientRestrictionHomEquivalence, without any assumption that the localization Q satisfies C60's hypotheses. |
| v5.101 and v5.27 | f4909ca283f23f6b25c515f6cd119ce43ba202a1, 26be7da863871252a1dfffa957f4771cbe5ce635 | Compose the actual-lift and classification hom equivalences. Forget an external label only under equality. Restrict the chosen stack rather than identifying it with the raw input. |
| v4.01 and v5.18 | 19c8d25aa4f95e05d208a29de58c56be450b2a43, 2df3d34ce3fb9c1457461107d87c506270ab91a9 | Weak W-admissibility does not imply factorization. Exact liftability still includes stack descent. |

F112 GK4BL and GK4BM use ordinary transformations. No transfer of a different witness type. The generic result fixes two pseudofunctors out of the target of K. It does not claim existence of an extension of every pseudofunctor out of the source, hyperdescent, or a strict three-category. All current observations are source-level until pinned jobs finish.

## R2

R1 run 50234585718 halted before candidate evaluation. The first delta expectation omitted Qi v7.23. MCP compare and the catalog show exactly two added blobs (Eta v1, Qi v7.23). Bind the full delta digest and both blob IDs. v7.23 is outside the import closure. The second candidate includes physicalStackCriterion, a joint iff for recovery of prescribed raw modifications on C60 vertices. It uses both the C60 path comparison and stack restriction, with the same hypotheses.

## R3

R2 run 50235259816 reached pinned Lean. The typeclass resolver did not infer Quiver / Category on the raw StrongTrans type. Use (F ⟶ G) under the existing scoped mathlib instance, with the image explicitly named by higherRestriction. These are definitionally the same terms; no change to hypotheses. Retain the two earlier artifacts with SHA and CRC checks and compare sources.
