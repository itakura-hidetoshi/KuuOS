# Qi v7.44 R2 research review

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
- Candidate blob: `9ee4035d8622ef140b1dad3b67cc4ffc4ee8d2b7`
- Candidate SHA-256: `783ead73e66e082029573b8656040c1c5644dae710a50eb4188ded006af9ca5b`

The validation workflow requires warnings as errors, the standard three-axiom
ceiling, full type-and-body dependency closure, forbidden-dependency rejection,
eleven actual Lean MCP theorem checks, and a distinct-runner byte comparison.

R1 stopped before candidate evaluation because a historical v7.42 source was
addressed as `canonical/formal/...` while the step already ran inside the
canonical worktree.  R2 changes only that path to `formal/...`; it preserves
the R1 failure ZIP and keeps the mathematical candidate byte-identical.
