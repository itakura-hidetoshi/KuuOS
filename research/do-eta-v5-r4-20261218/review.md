# DO eta v5 — small Cat-weighted bicolimits and C60

The exact baseline is 8e8087401022f88094334acf96b644c1d3e9dbb2. Catalog 17209491262 and the v4 source blob 1e67d789a2259b3b587985b3020db0a810cc79a3 identify the parent. We reuse v4 representable evaluation, its C60 stack unit, and the v3 physical kernel lift. The new obligation is construction of a small category of balanced triples and a universal cone, with the entire Hom category of strong transformations and modifications recovered. We test the change of target on functors and 2-cells. For a representable weight, precomposition is an equivalence by v4, then two test categories give the actual co-Yoneda equivalence. C60 uses the same marked localization and physical witness at every site.

The index is an ordinary small category. The target of the construction is small Cat. This does not assert that arbitrary weighted colimits are already stacks, that any raw system descends, or that an arbitrary target bicategory is cocomplete. Source, workflow and failed attempts are retained independently. Sandbox and independent validation share a pinned parent, with a separate Lake check, theorem-level Lean MCP, axiom sets and transitive dependency auditing.


## Revision 2

R1 failed during Lean elaboration. Bind the recursive evaluation parameter explicitly, select the correct associativity rewrite in the reversed comparison, use reducible category data and name both inverse isomorphisms without conflicting notation. Keep the assumptions and the critical recovery results. Also test the bundled target transformation, both variable actions and their mixed square, and extend the construction across the stack carrier. Both jobs recheck the archived R1 candidate and produce a source diff.


## Revision 3

R2 produced a single elaboration failure in tensorLeftId. Supply the actual morphism to the category unit law and compose the equalities directly. Retain all earlier targets. Prove the co-Yoneda comparison over the whole index, restriction along eta, the exact essential image on objects and the obstruction and C60 criteria. The two previous candidates, archives and diffs remain pinned.


## Revision 4

R3 reached the full weighted Hom equivalence and both variable actions. Its new comparison proofs require explicit composition of identity legs, transport of a discrete equality before the crossings and extensionality with fixed functors. Give a data extensionality lemma for pseudofunctor constraints. Use the actual v5.61 strong precomposition from the same root (blob 2f5fc2cda780527ba59a57acf1172a3d2bbce61a), with pinned source and module inputs on both runners. All earlier artifacts stay in the replay set.
