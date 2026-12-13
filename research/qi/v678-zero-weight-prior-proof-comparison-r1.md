# Qi v6.78 — current-source mathematical comparison

## Scope and observed evidence

This review fixes canonical main at `dac30d758687068bb4b3816d3847077323d26aa1`, tree `57741fbcd5075cad151a5a8b3700e6e0305bccf0`. It concerns the proposed residual classification of arbitrary arrows in `SelectedV675Space f g` using `selectedV677Weight`. No Lean candidate was generated or evaluated in this review.

The eight previously executed broad searches returned 162 distinct lexical declarations in 56 files. All 56 files were retrieved at that exact main through GitHub MCP, and their complete local bytes were checked against every hit's Git blob. Selected statement/body blocks, relevant local definitions, imports and named proof uses were read. The attached JSON binds each declaration to its exact blob, signature digest, line range and source-block SHA-256, with an individual statement summary and mathematical comparison.

There are 14 prerequisite comparisons, 120 distinct comparisons, 11 retained obstruction comparisons and 17 unrelated comparisons. Twelve hits have selected current-kernel observations in the independently reconstructed packet; the remaining 150 are source-level comparisons. This review does not claim a fresh kernel observation of all 162 hits or the transitive closure of their proof dependencies.

All eight hit inventories are accounted for. Zero-hit searches remain NO_DATA rather than evidence of novelty. The v0.1/v0.2 curated/legacy comparisons are separate inputs to the final admission route and are not replaced by this v0.3 review.

## Direct consequence to reuse

The same-root v6.77 declarations `selectedV677WeightId` and `selectedV677WeightComp` already give the following reasoning: if `u ≫ v = 𝟙 X`, then `W(u) + W(v) = 0`, and Nat nonnegativity gives `W(u) = W(v) = 0`. Thus positive weight excludes a one-sided inverse and hence excludes an isomorphism. This is a direct corollary of established infrastructure and is recorded separately as `REUSE_EXISTING_DIRECT_DERIVATION`, not as the new residual mathematical result.

The stronger goal is still unproved:

\[
W(u)=0\Longrightarrow\exists h:X=Y,\quad u=\operatorname{eqToHom}(h).
\]

The corresponding `IsIso(u) ↔ W(u)=0` needs both the direct forward argument and the residual converse. No source-level duplicate of the strong goal was found among the reviewed hits. That is a bounded comparison result, not a novelty certificate.

## Why the closest existing statements do not settle the residual

### Actual inverses in a different presentation

`nativeC60AZStrictStep_inv_left` and `nativeC60AZStrictStep_inv_right`, in `PolygonNativeC60FiniteStrictKuu.lean`, explicitly call the `inverseLeft` and `inverseRight` constructors of `nativeC60AZStrictRelations`. Their proofs are valid for that presentation. `SelectedV675Rel` has no such inverse law. Importing those inverse equations into the current quotient would enlarge the relation and change the research problem.

The C60 F75/F77 charge-equivalence statements use a different category and signed `Int × Int` charge. Existing unit/counit isomorphisms and negative charge cancellation cannot supply the present Nat observer's converse. Likewise, the GK5V/GK5W whole NatIso coherence statements start with genuine indexed category equivalences; they do not make native five-cell associators or unitors invertible.

### Zero polynomial in a different grammar

`NativeF55P92AssocComparison.gk5bhPoly_zero_of_weight_zero` is a real prior zero-weight classification result, but its conclusion is that a depth polynomial vanishes. Its P92 inverse-depth weight assigns zero to `assocNaturality` and doubles under `symm`. The current `selectedV676Weight` assigns weight one to primitive `symm`, `reverse`, associator/unit/coherence constructors. The P92 theorem therefore supplies a useful structural-induction precedent but does not identify a zero-weight current quotient arrow with an identity transport.

The GK5BF/BG/BH/BI scalar-blindness counterexamples remain relevant: agreement of scalar observations can coexist with different proof classes and absence of a comparison. They block a general faithfulness inference. The proposed residual is specifically the zero fiber of this current grammar, not such a general inference.

### Lower witness existence is not higher invertibility

The v6.55W–v6.72 path, root, holonomy and transport results construct `NativeV621Five` witnesses, or compare four-cell classes using existence of such witnesses. They do not equate parallel higher five-cell paths. The v6.76 theorem `selectedV676RetainsLoop` explicitly preserves this distinction: `step (trans w (symm w))` is not the reflexive step because its weight is `W(w)+1`.

Even for a zero-weight `w`, its syntactic `symm w` is a fresh primitive of weight one. If a zero-weight arrow is eventually proved invertible, its inverse must be supplied by the proved identity transport; syntactic reversal must not be substituted.

## Residual proof obligations

The actual source permits the following investigation without changing the grammar or the quotient:

1. Analyze `NativeV621Five` by dependent structural induction, generalizing all changing route and comparison indices. For each zero-weight term, simultaneously obtain equality of its raw four-cell endpoints and the equality of its projected step to the corresponding identity transport.
2. The reflexive case uses the already established `selectedV675Refl`. For `trans` and `vcomp`, split zero of a sum into zero of both Nat components. Every other primitive constructor has weight one and cannot occur under the zero-weight hypothesis.
3. The `pre` and `post` cases use the existing genuine context functors and their generator equations. Object equality must be transported through the functor's object map, and the arrow equality must remain in the corresponding dependent Hom type.
4. The `vcomp` case uses the existing left/right context maps and `selectedV675SplitLR`, or the genuine v6.76 bifunctor and `selectedV676BifunctorStep`. It must prove the relevant object transports and identity law; equal weights alone are insufficient.
5. Extend the generator result to every quotient morphism using `selectedV676Induction`. Its identity and composition cases require the current v6.77 identity/additivity equations and composition of the endpoint equality transports.
6. Only after this classification is proved may the inverse of `eqToHom h` and the two inverse equations provide the converse to `IsIso → W=0`.

These are proof obligations and a source-supported strategy. They have not been elaborated by Lean here. Dependent equalities through `SelectedV674Obj`, path-category wrappers and the quotient category may require careful transport lemmas; no new assumptions or replacement relations are authorized to avoid them.

## Additional exact sources inspected

Beyond the 56 search-hit files, the source review inspected the following supporting files at the same main:

| Path | Git blob |
|---|---|
| `formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean` | `642ae38d31732e1a7afa8d32c1b245f724d71c17` |
| `formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean` | `c2c9082b26e4c03fecc1acb1f362b5d81fa14d5f` |
| `formal/Kuu/Strict.lean` | `3de6a7b3e95bc657e9b46275b97df77c0f12c59d` |
| `formal/Kuu/Presentation.lean` | `b3d8ac68e70b3bc5086eefaca29f24316189095c` |

`Kuu.Space` is exactly the category quotient of paths by the declared relation; `Kuu.Replaceable` is the equivalence/composition closure of that relation. Its code provides no blanket quotient by an observer's kernel.

The review grants no research admission, proof authority, execution authority, novelty certificate or merge authority. The exact reviewed target and actual provider context must still pass the current-scope gate and unchanged downstream gates before candidate generation.
