# DO η v146 R5 — Restriction of invertible modifications and site triangulators

One new Lean module importing v145. No change to the Kuu and C60 foundations.

* autoSquare uses the naturality of a modification after postcomposition by restriction. It cancels the two compositor isomorphisms. observedEquiv proves two-sided recovery for global invertible modifications, with no extra componentwise SquareTest assumption.
* edgeCriterion detects equality with a prescribed comparison by restriction. The two native unit/counit triangulators are whiskered along the actual route and the pull/extension composite. Their frames include the recovery equation. horizontal acts on v145.contract by pre- and postcomposition and right and left whiskering.
* unitCoherence and compositionCoherence need two and four restricted comparisons respectively. No separate frame on the reference path or square hypotheses are required. Construction of these particular comparisons from the transported triangulators and unconditional coherence for transferComp and transferUnit remain open.
* siteUniversal packages the local and essential criteria, the site comparison and recovery of invertible modifications.

Validation https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51885014659

Base 4d88b75f6a37d1e24e87be1fd51b4062d5e70545 candidate e90dd5132efaa73d55d50482c8720fb33ebd90e8 Lean blob 1a5780588e356d42857dd26cdddf9de4a4c029d9

Source SHA-256 56d5f2ae53e6592b0ee4ea698f09b2b1d757b03356688b029dfa0dbe9fe4552a receipt 3972c1299d56f5f731a9ba4e595e18e28d3533f8e0e843bfd46163b8b606fbc4

[PR #4121](https://github.com/itakura-hidetoshi/KuuOS/pull/4121) merged at 56bc3acd9dcd29d970f82c2ca2d10f64b933f5e9. Governance and post-merge checks succeeded. See publication.json for separate runner identities, dependency closure, axiom comparisons and repair history.
