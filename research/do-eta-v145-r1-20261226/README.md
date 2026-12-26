# DO η v145 R1 — Global modifications and concrete transfer paths

Adds a single Lean module importing v144. No changes to Kuu, C60 or existing history relations.

* globalCriterion proves that a prescribed family of isomorphisms on restricted components is realized by a unique invertible modification iff the forward naturality square of the component lifts commutes after restriction. Local faithfulness reflects the square, and cancellation proves inverse naturality.
* contract uses the actual v143.transferComp with pre- and postcomposition of strong transformations. The five binary reductions are aligned using associativity of the underlying changes and pseudofunctor composition. The two unit insertions use v143.transferUnit and are compared with direct contraction.
* transferPentagon and transferTriangle prove global equations for edges induced by compatible frames to a common path. Neither equation is assumed. Frames consist of objectwise restricted isomorphisms satisfying SquareTest. Construction of canonical frames from the biadjunction and identification of the edges with independently specified whiskered associativity and unit constraints remain open.

Validation https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51875911973

Base 4a5e4db914a2e8099c2494ce99b9fc0bcce42614 candidate 8aff83228c244fe3920874befbc8fc724052dd43 Lean blob 068379a44b393f30817f3eac578c9ed15a90af24

Source SHA-256 b84817df916900164af925a54cec5e3cb63e3325ab390c6bf2a45b420baf9783 receipt d0549239c0d8d90b5296b1b9f5787edefa9268062d8ca1840ae0acb072a5af1a

[PR #4117](https://github.com/itakura-hidetoshi/KuuOS/pull/4117) merged at 4d88b75f6a37d1e24e87be1fd51b4062d5e70545. Governance and post-merge checks succeeded. See publication.json for separate runner identities, dependency closure, axiom comparisons and source digest.
