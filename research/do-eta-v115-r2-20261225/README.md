# DO η v115 — Descent on intermediate covering sieves

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

For a covering sieve S on x distinct from both extremes, write J for the comparison from F(x) to descent data indexed by the arrows of S. The object condition asks that every datum be isomorphic to J(a) for some a. The morphism condition asks for a unique global lift of every compatible morphism J(a) → J(b). The latter concerns fixed endpoints. It gives no canonical choice of a global object. The proof uses the actual comparison functor, including compatibility over overlaps.

Combining splitIntermediate with v114 descentIff retains the terminal-fibre test at every empty cover (v30). The v31 live reflection satisfies that test automatically. splitReflection gives the remaining necessary and sufficient conditions for a single input. Quantifying over every input gives splitSite, precisely the hypothesis for v114 siteReflector, siteUniversalArrow and siteCocont via v32 and v53. A single successful input gives no such site-wide result.

## The walking arrow

Take false → true, with a sieve covering iff it contains every arrow out of false. The only proper nonempty cover is the sieve at true consisting of the arrow from false. Neither object has an empty cover. Use the reflected discrete representables Hom(-, b) from v52. For b = true there is a unique object at either point and descent holds. For b = false the local identity gives localWitness while a global object would yield true ≤ false. All Hom tests still pass. At true the test for this latter system is vacuous since there are no global endpoints. The counterexample isolates object effectivity. It does not supply a separate failure of fullness.

## Limits and next steps

v31 universal gives a Hom equivalence into any stack even here. liftCells extracts a unique modification over each modification between restrictions of extensions. This can transport existing policy comparisons once realized as strong transformations with stack target. It supplies neither nonidentity policy cells nor their horizontal coherence. A candidate replacement on this site is the constant diagram at F(false). Prove its unit, Hom equivalence and coherence before applying leftCocont. siteFailure rules out the existing live construction as a general reflector. It leaves existence of another stackification open.

The v52–55 and v58 extension arguments require their exact localization, weighted colimit and generator hypotheses. v84 marks, v107–113 recovery, directed actions, word order and localization, and v114 etaOrder remain scoped to their original assumptions. No extension of the groupoid proof to arbitrary sites is inferred. No new identification of C60 witnesses or global choice of local frames is introduced.

## Evidence scope

Direct authorship. Used repository-wide GitHub searches for IsStackFor, toDescentData and intermediateDescent, examined earlier declared-cover results, v3–4, v29–32, v52–55, v58, v84 and v107–114 and pinned mathlib descent interfaces. Catalog identity checked by the workflow. No exhaustive novelty claim. The receipt records the actual kernel dependency closure separately from contextual references.
