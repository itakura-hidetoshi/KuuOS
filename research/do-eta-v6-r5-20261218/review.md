# DO eta v6 — density and detection of modifications

Direct authorship. The reviewed root is 8bb20edda75eb605c8dc6a62eed4ece97b34a5a0.
The whole-library lexical catalog (artifact 17213879779, 2944 Lean sources, 36343 named previews) includes upstream V5 blob 96c81250a2e08d57523c373555b91ceb50fa4790. The V5 independent receipt has digest cb6feb1f5af8c45a38c04c5f9b828cc313856d7fad9f7f80230e9baeffa2eb9b. The verified v5 PR target was also built against its later integration base.

Search covered names across all catalogued families including Architecture, Kuu/F112 and GK5 for density, joint essential surjectivity, modification descent, faithfulness, stack evaluation, nerve and weighted extension. This review is scope-bound, with no novelty claim.

* EtaV2 7057280b2f30e66bdbb1c1c34ff12b95535dc403 supplies higherRestriction. Its modificationDescent uses a bijection of objects. V4_93 (9af01fce60ef01b0d5276621a8518d72ee8e0f60) also uses coverage in the localized domain. Neither is a bijection onto all stacks.
* EtaV4 1e67d789a2259b3b587985b3020db0a810cc79a3 supplies localizedIndex, nerveEvaluation, stackNerveEquivalence and repEvaluation_interchange. Compare the actual postcomposition action on representable tests with the underlying stack morphism, via evaluation. Cancel the equivalence and precompose by the chosen inverse to specify the density cone. Transport alone does not identify this particular functor.
* EtaV5 supplies the entire weighted extension, its tensor points, the fibre functor, the co-Yoneda inclusion and the C60 lift. Use the stack evaluation counit at each tensor point to get joint coverage of legs. Faithfulness and reflection of isomorphisms apply to arbitrary modifications into any second Cat-valued pseudofunctor, with no assumption on the latter.
* The groupoid and nonempty atlas assumptions enter the raw eta specialization. C60 retains the physical kernel hypothesis. The v4 orientation obstruction is unchanged.

The extension restriction functor still requires fullness and essential surjectivity for a local equivalence. General preservation of weighted bicolimits and arbitrary stackification are outside this candidate. Failures and repairs are preserved on distinct validation branches. No runtime or root edits.

## R2
R1 is a separate validation of the direct import of EtaV2 at c9baab4a2a76bde8d6809e41b5281569db8cb9dd. R2 minimizes the import footprint. EtaV2 also imports a long independent C60 path development. Use the v5.61 strong transformation and modification operations already imported by EtaV5 and check the functor body byte-for-byte against EtaV2.higherRestriction, up to the local name. The exact V2 source blob is checked by both jobs. Additionally tensorPointLift now uses the leg of the specified density cone, via densityCounitAt. No assumption or gate is removed.

## R3
R2 materialized the imports successfully but the direct Lean command stopped at an unsupported command-line setting before checking the candidate. Retain the entire R2 Lean source. Follow the verified v5 direct invocation with warningAsError, explicitly reject placeholders in the source, and retain the transitive sorryAx and native_decide audit. The pinned Lake parent build is unchanged.

## R4
R3 reached Lean. The only elaboration error is in densitySquareAt. Right whiskering by the target arrow maps an identity through its fibre functor. Keep that mapped identity explicit in change and simplify by Functor.map_id. No change to the statement or hypotheses. R2/R3 originals and artifact hashes are bound in both jobs.

## R5
R4 exposed the mapped identity correctly but the general simplifier lemma did not fire. Use the instantiated fibre functor map_id at the exact evaluated object and compose the equality after the v4 interchange. No linter suppression, weaker assumption or change in conclusion.
