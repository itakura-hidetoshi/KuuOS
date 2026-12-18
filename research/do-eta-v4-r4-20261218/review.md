# DO η v4 — covariant unit and evaluation on stacks

Pinned canonical root e11ae44fff62043f74dd0d74571ebb9c74e590c8. Reviewed the 2940-file catalog (17204815641) and relevant sources, including the earlier Yoneda, localization and C60 declarations. The catalog search does not certify novelty.

* v1.18 twoYoneda is about the mapping categories of the earlier coherence construction. The present target is the induced bicategory of v2.9 stacks. The two Yoneda constructions have different domains.
* v2.4 generates the topology on the opposite localized site. v2.8 supplies the stack predicate. v2.9 (4e8a77e22e71f78651296ee0eb32893a213fd357) supplies the actual carrier. v3.57 (066c32d9ce5c36de437ecaa8d3a7ba74b970bd48) makes all arrows invertible under two complement hypotheses.
* Eta v1 (d4b89a2cee4af1640ca2b6112bfa67dd3f4ab4d8) obstructs arbitrary restriction for the original atlas. Use the same F112 face legs, apply Q, then generate a new topology. Eta v2 (7057280b2f30e66bdbb1c1c34ff12b95535dc403) supplies the method of unwrapping induced hom categories, now with separate atlas and hom levels. Neither step needs the Qi chain as a new dependency.
* Reuse Eta v3 (6200c3ee7e954e0ae90af0193122c1a9e600bfbe) directly for descent cancellation, exact presentation, physical zigzag kernel and flag comparison. Retain all evaluated generated derivations.
* Representable targets have discrete fibres. The proof for arbitrary targets uses their actual pseudofunctor coherence and general modifications. Inversion is confined to the groupoid construction. More generally a specified functor into the opposite localization and descent of representables suffice to construct the map.
* No unrestricted stackification, weighted bicolimit completion or free higher universal property is asserted. All declarations are provisional until kernel verification, axiom audit, strict transitive type and value checks, and independent verification.

## R2 repair and extension

R1 https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50249721333 reached Lean. Each of the three left whisker laws left two parameters in the goal. Introduce all binders before using extensionality. Preserve every declaration. Bind the old candidate archive and the source diff to both checks.

Add the comparison squares, their unit and composition laws, detection of exactly the localization kernel by isomorphism in the induced hom category, and reconstruction of the raw fibres and morphism actions from a single v3 presentation. The comparison on physical flag pairs uses the actual diagonal and two-step zigzags.

## R3 extension

R2 Sandbox passed (workflow 50250427960, artifact 17206197184). Keep this intermediate positive result separate from R1's failed attempt. Recheck both earlier sources and diffs. Extend the theorem to the pseudofunctor of represented hom categories and its comparison by strong transformations. Use v3 descent transfer, v5.34 inverses, and v5.11 local equivalence. Derive the presentation criterion and its physical form with a common stack for all contexts. Test orientation on the two-element chain. No new premise has been added to any previous theorem.

## R4 repair

R3 reached Lean and diagnostics all fell within the new nerve comparison. With f : a → b the transformation being acted on starts at the representing object of a. Unwrap that source fibre before precomposition and use the same source in the compositor computation. Give the whiskered natural isomorphism a local name before packaging it in Cat. Keep the statements, all witnesses and all 147 declarations. Recheck R1, R2 and R3 candidate bytes and generate the three diffs.
