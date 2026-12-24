# DO η v116 — Initial chart reflection and adaptive policy refinement

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## Descent and reflection

For any monomorphism f, evaluation at the unique chart is an equivalence on the category of descent data. On overlaps the legs coincide by cancellation, so the self law controls the comparison. This is an argument about the single mono only. The comparison followed by evaluation is the actual restriction along f. Hence monoTest characterizes descent on the generated sieve.

Basis J supplies an initial object o, monic legs o → x whose generated sieves cover, and the condition that each cover is maximal or one of these generated sieves. stackTest reduces stack membership to equivalence of the leg restrictions. For this class of sites, flat b F is the constant diagram at F(o). The component of restrictUnit at x is restriction along o → x. unitSquareAt uses v3 rho_comp. compareUnit and compareTwice supply the two comparisons for v31 cancelPair. For a stack G, postUnit follows from pointwise equivalence of its unit. homUniversal proves that actual precomposition with the unit is an equivalence including modifications. universalHom uses the induced bicategory of stacks. v53 leftLift, liftUnit and leftCocont assemble the reflector and preservation of native weighted bicolimits.

walk proves the hypotheses on v115 point. walkRepair applies the construction to the precise v115 failure. It does not assert preservation of distinctions invisible at the initial object. The independent twins example is a discrete two-object fibre over true and a terminal fibre over false, constructed via v31 using a separate auxiliary topology upper. Restriction is essentially surjective but not full. twinSeparation transports this to the comparison for the single arrow family of the walking cover.

For arbitrary sites assembleSite requires objectwise universal arrows into stacks. No global pseudofunctorial coherence is assumed. Constructing those arrows on arbitrary overlapping covers, including empty covers, remains open. This does not establish the full non-groupoid generator theorem or remove chart and weight hypotheses.

## Policies

Refines is directed implication of passes for all initial state predicates and all postconditions on original v112 Port arrows. Vertical composition is implication composition. Horizontal composition uses passesGraft and passesMono. Proof irrelevance applies to these proposition-valued comparisons only. The policy arrows remain separate, and there is no quotient of policy histories or genuine higher witnesses. This is a locally thin structure. The file does not construct a general proof-relevant policy bicategory.

Both askOnce arrows are safe on every input. The false query allows responses false or true. The true query permits only false. On a shared false response the next predicate agrees. On a nonempty input the postcondition excluding true separates the two policies in the reverse direction. No commutation of observations is postulated.

## Evidence scope

Direct authorship. GitHub source search covered precomposition, comparison, cancellation, and interchange. Examined the v3–4 descent, v31–32 reflection, v44, v50, v53 lift and native weighted preservation, v107–112 plans and ports, v114–115, the v5.61–62 whiskering interfaces and pinned mathlib. Catalog identity was bound by CI. Contextual references are distinct from actual transitive dependency evidence. No exhaustive novelty claim.
