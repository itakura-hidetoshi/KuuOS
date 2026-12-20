# DO η v27 — Global adjoint equivalences of the two composites

Direct Lean authorship by Codex for Hidetoshi Itakura. The proposed leaf remains experimental until independently verified. No public root, validator, canonical workflow, or foundational definition is changed.

## Scope and reuse

Reviewed the full 2,986-source, 37,163-declaration-preview index 17350172328 of 59b648b6b9adbc61f57883ce868a48351aac3477. Searched for mates, pseudonatural and strong inverses, promotion, adjoint equivalences and modifications. Examined exact source types in DO η v11, v22–26, the v5.102–111 series and the v5.114 modification construction, and the pinned mathlib bicategory adjunction, mates, strong transformations, modifications and functor bicategory. Lexical misses imply no novelty claim.

* The v11 promotion requires a Cat target and functor equivalence at each component. The current two functor bicategories have general bicategories as targets, with six separate universe parameters in the general lemma.
* Use v5.102 on the v24 sourceCover and cover and v5.103 to identify the inverse naturality mate even after framed recovery. The v5.104–110 concrete constructions have other domain and codomain types. Reuse their generic v5.108 rightMate_naturality_of_leftSquare, which derives from v5.106–107, for arbitrary 2-cells and for both non-strict comparison equations. Use the actual mathlib mateEquiv, its identity and composition lemmas, and both native hom equivalences.
* Ordinary adjunctions alone do not ensure an invertible right mate. Here invertibility of the component units and counits is part of the given equivalences. Show invertibility of the mate by its expanded formula, use its inverse for the reverse strong transformation, then check that the original component units and counits define modifications. Prove the triangle in the functor bicategory by component extensionality. The normalized pointwise zigzags of v5.111 and the automatic transport in v5.114 alone do not supply these two modification laws.
* The two global equivalences must have the original v26 unit and counit as forward legs. Retain both chosen component inverses, noninvertible 2-cells, higher witnesses and obstructions. Specialize to η and physical C60 under the existing groupoid, nonempty chart and Cat-valued hypotheses. There is no additional quotient or claim about arbitrary-target cocontinuous universality or general stackification.

Require strict Kuu, the same root, pinned Lean/mathlib/Lean MCP, all declaration axiom sets, closure checks, real theorem verification, independent runners and exact evidence comparison.
