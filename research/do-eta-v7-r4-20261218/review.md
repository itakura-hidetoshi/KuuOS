# DO η v7 R4 — lifting arbitrary modifications

Direct authorship. Candidate only. Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Main d4c41565471a09ea7bd8e590bca5cb7d911f0426, tree 37035b7fd01b8dae992eac517f6cada351a19aaf. V7 blob 590cc23596240f982eaac1ec70a0f4462df41213, SHA-256 05cd1c95a155448ba446bdc763e264a6627479658fa71387e47d503752d59c68. Same root. Lean v4.30.0-rc2 and committed manifest, mathlib 5450b53e5ddc75d46418fabb605edbf36bd0beb6, lean-lsp-mcp 0.30.0. Pinned parent cache 17220750060. Materialize the two real imports first when necessary. Do not treat cache publication as proof of this module.

## Scope and prior work

The current prior-proof catalog 17219706305 (sha256:e5635d0b13bb6ddfb6d1cc3bfbd88d93aaaa0027ac257f503107874c6412fc2c) was checked by SHA-256, size and CRC. The review covers the catalog of 2946 Lean sources and 36382 declaration previews and targeted Lean sources. Concept search included modification restriction, localized extension, weighted bicolimits, tensor generators, Yoneda, density, the Kuu/F112 physical specialization and GK5. Search is bounded by catalog extraction and targeted reading. No priority or novelty claim.

* V3 6200c3ee7e954e0ae90af0193122c1a9e600bfbe, V4 1e67d789a2259b3b587985b3020db0a810cc79a3. Reuse stackPoint, stackArrow, nerveEvaluation and groupoidDescent. The two-point chain obstruction remains. No groupoid assumption for the representable-probe theorem when representables descend.
* V5 96c81250a2e08d57523c373555b91ceb50fa4790. tensor_induction gives the two fibre generators and both orientations of the crossing. tensorLeftMap_cross and repInclusionPre carry the represented identity transport. stackExtensionAtNerve and repCoYoneda give genuine equivalences of categories in the same small universe.
* V6 adaf66eeaaf0e13295133da33c964ddbfd33c14e. legExt, stackLegsCover and etaRestrictionFaithful give detection, hence uniqueness. They do not supply a preimage. Prior independent receipt c293b55c7c674b75edc2f328142fe6ca9a2b6801d7c467298a84853b952a2a70. Continue the paper derivation at 843e6d0a909136de8d497ebbd7ca110ca10f8a7f/research/do-eta-v6-r5-20261218/next-fullness-ja.md. Use the nerve tensor directly, so only the needed generator equalities enter the proof.
* V4.94 8e83c472171ae830d6b68eec9619597a6f0f8f9f. higherLocalizedModificationExtension gives the lift through Q with the presentation formula. Transport further across reversal by lifting opposite arrows with their actual inverses. For C60 use physicalLift and physicalCondition including the existing holonomy criterion.

Given U = stackExtension G, arbitrary V and strong transformations α, β from U to V, construct a unique modification with the prescribed restriction. Prove transport and compatibility along every leg, then the three tensor squares, then descend each value and assemble by joint detection. No invertibility of the prescribed modification. This does not construct an extension of every strong transformation, prove preservation of all relevant colimits, or provide stackification for general topologies.

## Verification scope

Audit 24 top-level declarations by Lean and all 21 theorems by actual MCP in the independent job. Compare type and value dependency closures, standard axioms, exact pins and candidate source across distinct runners. V6 repair history retained, including the rejected direct Lean flag. Only this isolated branch contains the validation workflow.

R1 (50289389490) failed on notation precheck, R2 (50290212892) exposed two failing rewrites. R3 instantiated the crossing and applied the identity law directly. During R3 verification source review against EtaV5 lines 1106 and 1230 identified the implicit weight argument in leftLeg_comp. R4 uses that exact signature. No claim on R3 CI while still running. Each R4 job verifies both earlier failure archives and the pinned R3 source. All round archives to be reconciled separately. The targets are unchanged.
