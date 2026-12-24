# DO η v117 — Overlap descent, generator nerves and adaptive policy certificates

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## What holds on an arbitrary site

Fix J on K and a transformation p from A to B, where B is a stack. For every covering family f, including an empty covering family, glueInto sends A descent data to objects of B at the base. It applies v3 descMap and then the chosen inverse of the descent equivalence of B. glueComparison and glueRecovery give the comparison with local data and recovery on global inputs. glueLift gives a unique arrow to the glued object above each compatible map. overlap records the two restriction isomorphisms and triple preserves the cocycle on arbitrary common refinements. This does not require chosen intersections. No strict equality of choices of glued objects is claimed.

The groupoid-free admUniversal has the following source and target.

* Source objects are pseudofunctors P from Cat-valued presheaves to E satisfying PresheafCocont and stack descent of every generator nerve x ↦ Hom(P(yx),Y).
* Target objects are generators F with admissible F J and HasWeights F. The latter is actual availability of the required weighted bicolimits.
* Restriction along the representable diagram is locally an equivalence and essentially surjective. The reverse pseudofunctor, unit, counit and both swallowtail identities are included. v50 change of legs and v3 stackOfPointwise transport stack descent via v53 yonedaRecovery. This replaces the groupoid-only step in v56. The actual v55 Recovery Hom equivalence and v54 reextension are reused.

For each such generator, stackNerveOf lands in stacks. restrictedComparison is the universal Hom test after forgetting the induced Hom wrapper. fromStacks is left adjoint in this universal-arrow sense, preserves native weighted bicolimits, and agrees in object value with the ordinary weighted extension at each stack. This is an extension from stacks. The source of admUniversal is still a subbicategory on the presheaf side.

## Conditional reflection and history

Given a stack-valued diagram D, HasWeights D, and a strong r from its nerve to stack inclusion whose components are pointwise equivalences, weightedArrow is the leg of the chosen weighted bicolimit followed by r. weightedSquare proves naturality on all modifications. weightedTest proves the universal property. completedCocont and bothRepairs give native preservation and simultaneous empty and nontrivial descent. Constructing D, its weights and r for every site is open. In particular gluing into given stack targets does not by itself build the required universal target. Full equivalence with all cocontinuous pseudofunctors on stacks and the raw W-localization formulation is not claimed.

For the lift using an object assignment O, a unit d and universal comparison k, directedIff and historyIso test existence of comparisons and isomorphisms of reflected histories by postcomposing with the target unit. mergeIff tests equality of modifications and becomesInvertible detects invertibility after reflection. Thus loss requires a negative test before reflection and a positive test after the unit. These are statements about parallel arrows in the indicated bicategory and their 2-cells, not arbitrary untyped observations.

## Adaptive policies

paid counts one question per visited ask along a branch. Each enabled response with a reachable successor must meet the continuation test. A certificate p → q carries a natural number d and guarantees that success for p starting at n+d implies success for q starting at n for all cost-downward postconditions. Ignoring cost recovers v116 Refines. Distinct allowances give distinct cells, even on the same endpoints. The soundness proof at a fixed bound is proposition-valued. No identification of underlying policies or independent C60 witnesses is introduced.

Vertical composition and horizontal substitution add allowances. paidGraft, paidDown and paidShift justify the horizontal law. Each Hom is a category and pasteFunctor realizes composition with interchange. paidForward has no reverse. oneExtra costs one question and sharpExtra excludes zero, even for a query which leaves the state unchanged. Full associator and unitor packaging as a Lean Bicategory instance and witness distinctions at equal cost remain open.

## Research and audit scope

Direct authorship. Reused the v50 leg-change calculation specialized to a direct diagram and adapted the v56 restriction proof to the new source predicate. Repository searches covered descMap, HasWeights, Stackification and graftAssoc. Reviewed the v3, v31, v44–58, v112 and v114–116 interfaces and pinned descent API. The workflow binds the current catalog and audits the actual declaration closure. No exhaustive novelty claim. No claim of unconditional generator existence, irreversibility preservation, or removal of chart or localization hypotheses.
