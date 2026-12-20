# Qi v7.44 R6 research review

## Scope

`QiC60BinaryEntranceDecompositionV7_44.lean` studies only the unproved local
consequences of the atomic genuine entrances formalized in v7.43.  It does not
repeat the filteredness, terminal-object, face-terminal-cone, or right-adjoint
criteria already proved in v7.42–43.

## Prior-proof search and reuse

The canonical v7.43 catalog (2,978 Lean files; 36,953 declaration previews;
parse gap zero) was searched before constructing the candidate.  The decisive
reused results are:

- v6.98 `selectedV698Cut` and `selectedV698Horizontal`, giving the actual Hom
  equivalence and horizontal composite for an arbitrary binary path cut;
- v6.89 `selectedV689Interchange` and `selectedV689WhiskerExchange`, preserving
  independent prefix/tail higher transformations;
- v6.99 `selectedV699Cut`, `selectedV699Factors`, `selectedV699Zero`, and
  `selectedV699Local`, converting invertibility into factorwise and flagwise
  zero-weight statements;
- v7.43 `selectedV743Atom`, supplying the genuine costructured-arrow atomicity
  hypothesis.

No v7.44 branch, pull request, or canonical source existed at review time.

## New statements

The candidate has 18 declarations: seven definitions and eleven theorems.
It proves:

1. every underlying factorization of an atomic costructured-arrow morphism
   lifts to a genuine factorization, so one underlying side is invertible;
2. at every arbitrary binary path cut, an atomic entrance has an invertible
   prefix block or an invertible tail block, hence one whole block has zero
   weight on every supported flag and edge;
3. the prefix-only and tail-only factors commute as actual higher morphisms;
4. for every selected flag, either that flag component is invertible or every
   other flag component is invertible, with the corresponding weight-zero
   dichotomy.

The claims retain the actual quotient morphisms, naturality data, noninvertible
comparisons, and the existing weight obstruction.  They do not identify
parallel higher arrows, add quotient relations, or infer that numerical
weight data alone realizes a genuine entrance.

## Fixed validation boundary

- Base: `a30c3d28d2362fd5b8bad0ff3e60ec19db4e8012`
- Tree: `b8b52607c00f49766284c49fbb0537a1ff3a23df`
- Parent source blob: `1636b5d72c638560f81bde6aeab3a621a60b0a63`
- Candidate blob: `69b9311a68f9baf7617134581b4c56f372a2e875`
- Candidate SHA-256: `658fb231b9deff851e81a2cccc6feb199173e6621a35ce435f04f0334b66d372`

The validation workflow requires warnings as errors, the standard three-axiom
ceiling, full type-and-body dependency closure, forbidden-dependency rejection,
eleven actual Lean MCP theorem checks, and a distinct-runner byte comparison.

R1 stopped before candidate evaluation because a historical v7.42 source was
addressed as `canonical/formal/...` while the step already ran inside the
canonical worktree.  R2 changes only that path to `formal/...`; it preserves
the R1 failure ZIP and keeps the mathematical candidate byte-identical.

R2 reached the direct Lean evaluator and exposed only elaboration defects:
the lifted factorization equality was implicit, one auxiliary middle object
had the ambient-category type, sigma identities were not stated explicitly,
and an over-eager equality rewrite left dependent casts in the flag product.
R3 makes those transports explicit without changing the four mathematical
claims or adding any quotient relation or axiom.  Both earlier failure ZIPs
are retained and checked before the R3 candidate is evaluated.

R3 then typechecked every declaration up to the final flagwise factorization;
its only direct-Lean failure was a no-progress `simp` at the componentwise
composite.  R4 replaces that automation by an explicit equality/inequality
split on the selected flag and the categorical left/right unit laws.  The
statement and all mathematical constructions are unchanged.  The R1–R3
failure ZIPs are retained and checked before the R4 candidate is evaluated.

R4 showed that flattening the two dependent component morphisms into ordinary
`if` expressions is ill-typed: the two branches have different Hom endpoints.
R5 keeps the genuine dependent middle object and first reduces product-category
composition to evaluation at the selected flag.  Only then does it unfold the
two factor morphisms under the known equality/inequality case and apply the
categorical unit law.  The R1–R4 failure ZIPs are retained and checked before
the R5 candidate is evaluated.

R5 reduced the product-category composition correctly, but its restricted
`simp only` set left the dependent `True`/`False` branches, identity wrappers,
and proof transports unsimplified.  R6 uses the ordinary dependent simplifier
only after the componentwise goal has been exposed.  This is again a proof-term
repair with no statement or construction change.  The R1–R5 failure ZIPs are
retained and checked before R6 evaluation.
