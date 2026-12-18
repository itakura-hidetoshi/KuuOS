# DO η v8 R2 — extension of strong transformations

Direct authorship. Candidate only. Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Main 3e82bd32fd1e9b01e0a752de40d0219a420e0a85, tree becb063a93102a4e4e6a385dbe1d37277c1b4843. Candidate blob 2a5e6662c0556f2e81967e9372455387d2e7e6c0, SHA-256 be58ed0f2f1bc222eef102a0c472b62aae589eedb91d53206120fca374d6d8be. Lean v4.30.0-rc2, mathlib 5450b53e5ddc75d46418fabb605edbf36bd0beb6, lean-lsp-mcp 0.30.0. Canonical cache 17226615203. Materialize missing parent modules from the pinned sources.

## Prior work and scope

Read back main and the V7 continuation note from dc79db923301f8304134dcbae128cf7dfafa5098. Compare against the SHA-256 and CRC verified current catalog 17225520843 (sha256:370998fb3972fee99681bcd8db3ffef3fa3ef3da400d7dcc452dc67c2d8c167d), 2947 Lean sources, 36406 declaration previews. Searched essential surjectivity, restriction, extension of strong transformations, weighted colimits, representables, localization and C60 across the catalog, including KUOS/Architecture, Kuu/F112 and GK5. Targeted source review, no novelty claim. No new root, postulate, change to an earlier proof, or collapse of higher witnesses.

* V3 6200c3ee7e954e0ae90af0193122c1a9e600bfbe and V4 1e67d789a2259b3b587985b3020db0a810cc79a3. Keep physicalCondition, stackYoneda, localizedNerve, groupoidDescent and the variance obstruction.
* V5 96c81250a2e08d57523c373555b91ceb50fa4790. Realize a cone on the tensor with the nerve as weight. stackExtensionAtNerve and repCoYoneda are category equivalences. Use coYonedaStrong to transport the input to the actual indexing diagram. No preservation hypothesis on the target.
* V6 adaf66eeaaf0e13295133da33c964ddbfd33c14e. Use the actual modification densitySquareAt, postcomposition on representable legs and joint detection legExt.
* V7 590cc23596240f982eaac1ec70a0f4462df41213, independent receipt f858b5f13fded6e6dd69c2ee935fe5bfe2fb43b15fdf7d8751980daa9c10cf76. Reuse tensorNatural, nerveCross, extensionCompAt and full restriction on arbitrary modifications. All V3–V7 sources match the fixed main byte for byte. The previously rejected abbreviation tactic and incorrect explicit weight argument are avoided.
* V5.08 e169d3b5e548e4f39b952f415a554ad7f1d07b7d and V4.95 af825f83966d67606e2b2ccb7656c0b369abcb3a give higherLocalizedCanonicalStrongTransExtensionExists and higherLocalizedRestrictionHomFunctor_essSurj_of_extensionExists. Use these for the localization factor only. The variance reversal must still be inverted and the boundaries transported.

For the specific v5 source U = stackExtension G and any V into small Cat, construct the extension, prove coherence by testing on legs, recover its given restriction by an invertible modification at the unit legs, and combine with V6–V7. Distinguish the descending representable case, raw η for groupoid localization and inhabited charts, and physical C60 with W-adjoint data and physicalCondition. No general stackification, no universal assertion for arbitrary target bicategories, and no new claim on the two-point counterexample.

## Validation

Check 61 declarations by direct Lean and 40 theorems with actual MCP. Audit types and values, exact pins, standard axioms and forbidden transitive names. Separate sandbox and independent runner. Validation-only workflow.

R1 Sandbox 50297015258 failed with four diagnostics. Apply naturality under left composition directly in legSquare, close the remaining definitional equalities in legConeComp and recoveryPre, and replace the flagged sequencing operator in postRealization by two sequential tactics. No signature, hypothesis, or linter change. Check failed ZIP and candidate bytes again in both jobs.
