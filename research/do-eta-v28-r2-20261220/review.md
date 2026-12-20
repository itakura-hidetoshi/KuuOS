# DO η v28 — The original higher admissible systems

Candidate directly authored by Codex for Hidetoshi Itakura. Scope is a single additive leaf in the existing strict Kuu proof family. Verification is pending at proposal time.

## Prior-proof and type review

Examined all 2,987 sources and 37,196 declaration previews of catalog 17350214482 at 2d2899283862b2158a970e386b0f41cb78236c8b. The searches covered exact versus weak admissibility, factorization, generated holonomy, physical zigzags, obstructions, induced bicategories and transport. Checked source definitions and theorem directions, including v2.10, v2.56, v2.68, v4.01, both v4.50 interfaces, v5.18, DO η v3–5 and v20, v22–27, and mathlib's induced bicategory. Lexical coverage does not establish priority or absence of equivalent formulations.

The v4.50 predicate IsHigherDependentOriginationAdmissible is already defined by an actual DO₂ realization. Use the two equivalences through the same stack-factorization interface. DO η v4 exactOnGroupoid then removes the stack test under groupoidal localization and nonempty charts. Compare this with v22 essentialImage and v4 representedIffExact. Retain the v20 universe of internal weights and diagrams. Do not infer exact admissibility from the marked-arrow test alone.

The remaining operation is dependent transport of the v23 Whitehead data. Only extensionally equivalent Prop predicates are transported. Forgetting membership must preserve the whole restriction pseudofunctor. Reapply the v24 inverse, v25 native transformations, v26 coherent structure and v27 global equivalences on that target. Keep all actual 1-cells, noninvertible 2-cells and generated loop witnesses. In the negative direction exhibit a failed marked-arrow test or a nontrivial generated holonomy, and retain the finite octahedral counterexample. In C60 check uniqueness of the evaluated comparison via localization and via the physical image under η.

Cat-valued only, with equal context and hom universe parameters in the application and an independent chart-index universe. No general site stackification, no arbitrary-codomain universality and no new quotient. Keep warnings fatal, direct all-declaration audit, real Lean MCP theorem audit, exact independent evidence and transitive dependency inspection.


## R1 → R2

R1 attempted a type that does not elaborate. The v4.50 named IsHigherDependentOriginationAdmissible requires the chart index universe to agree with the value object universe in this application. R2 uses w = u for that interface only. For independent w, use the existing v4.50 HasExactHigherDependentOriginationPresentation, prove presentationUniversal in that full scope and connect both predicates in their common scope. Keep the common withMembership transport and the C60 and obstruction statements. The 15 original explicit statement texts must be distinguished from their corrected section binders.
