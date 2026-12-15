# KuuOS: independent foundation and retained public mathematics

The user's 2026-10-17 correction supersedes the blanket exclusion of old public roots in the 2026-10-16 migration design. Removing Gray as the basis of Kuu does NOT retire any other previously proved theorem.

- There is **one canonical public formal entry**, `formal/KuuOSFormal.lean`. `formal/Kuu/` is part of that same theorem library. `formal/KuuOSStrict.lean` remains an INTERNAL import aggregate for source/CI compatibility, not another theorem authority or public Lake root. Check real transitive dependencies, never require GrayGrade, GradedThreeCell, Gray/F51/F77 evaluation or phase-reconstruction to define Kuu.
- **Mathlib is welcome and encouraged** throughout existing and new Lean4 proofs, including `import Mathlib` and targeted `import Mathlib.CategoryTheory.Quotient` (and other named submodules). Favor focused imports for incremental build speed when convenient, but never prohibit the umbrella import or interpret it as a Gray dependency. Reuse mathlib category theory, bicategories, (∞-)category/simplicial tools, localization, homotopy, algebra and topology whenever mathematically appropriate.
- `formal/KuuOSFormal.lean` is the PUBLIC aggregate: all existing proven modules plus the new Kuu modules. `lakefile.toml` retains the 107 previous public roots, without publishing KuuOSStrict or Kuu as additional standalone roots. `lake build` and `lake build KuuOSFormal` are the same canonical build. Targeted compilation of an internal module is merely a build optimization.
- `formal/KUOS/` and the retained public roots are live source and established mathematics, with their original stated assumptions. The KUOS namespace is NOT a Gray-dependency test. Check actual dependencies when changing the core.
- `legacy/v5.291` is an immutable reproducibility copy, not a demotion of the matching live proofs. Do not require the user to re-prove or revalidate existing results because of our build-wiring mistakes.
- Use `python3 scripts/check_public_proof_roots.py` and existing regressions to check OUR wiring changes. They do not reset proof acceptance. A focused dependency scan is an engineering check inside the same unified theorem library, never a distinct mathematical authority.
- All ordinary retained consumers use the current repository package. Explicit `--legacy` remains only for intentionally reproducing a recorded snapshot. Preserve unrelated runtime permissions and evidence bindings.
- Do not infer old/new source-type equality from a restored import, and do not equate all raw proof histories. Scope every actual mathematical claim to its statement.
- Preserve Lean v4.30.0-rc2, the committed mathlib manifest, original theorem bodies and names, copyright and licenses. No sorry/admit/new axioms in new proofs. PR #1558 stays validation-only; #2339 remains separate.

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## Essential mathematical research and verification (2026-12-15)

The repository owner's 2026-12-15 instruction supersedes the cumulative
procedural requirements of the earlier research-approval sections. Retain
mathematical soundness and evidence boundaries, not redundant approvals.

### Prior-proof recall and candidate generation

- Reobserve canonical main with GitHub MCP; use the current whole-library
  catalog, applicable historical kernel/repair memory, and exact Lean sources
  across relevant families. Start with research concepts, include negative
  results, compare relevant types, hypotheses, conclusions and proof references,
  and reuse existing proofs. Record the necessary typed bridge or residual
  obligation, with unresolved comparisons and search limits. A lexical hit or
  miss is not a proof or a novelty certificate.
- One scope-bound research review is sufficient; do not require separate
  sequential approval receipts for every historical recall version, or
  disposition of irrelevant lexical matches. In an MCP-only session, record
  exact source/blob/signature comparisons; do not claim a local scanner ran.
  An incomplete recall limits novelty claims; it need not prevent clearly
  labeled exploratory candidates or the checking of an existing candidate.
- Candidates may be constructed directly by the assistant, researcher or
  CodeAI. A live external provider call, provider admission receipt, or
  separate CodeAI research approval is NOT a condition for accepting a
  directly authored, independently verified mathematical candidate. Record
  the actual origin; never report a provider call or gate success that did
  not occur. Where CodeAI provider synthesis is actually used, use the
  applicable research-specific runtime entry and its real request-bound
  checks. Do not bypass those checks by pretending to use another origin.
- Existing recall implementations and certified packets remain available and
  unchanged; use the applicable combined mechanism when available rather
  than rerunning each historical version as a separate policy obligation.
  See docs/KUUOS_CODEAI_PRIOR_PROOF_LIBRARY_INDEX_v0_3.md and
  docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md for the implementation history.

### Evidence required for integration

- For new or changed mathematical proofs: retain strict Kuu, same-root,
  append-only evidence and the fixed toolchain/dependency pins. No weakening
  assumptions, new axioms, sorry, admit, native_decide, overwriting accepted
  proofs, or collapsing genuine proof-relevant evidence or established
  obstructions. Keep the original scope of any conditional theorem.
- Check the exact candidate in the actual pinned Lean environment
  (errors and warnings treated as failures), audit its declarations and
  axiom sets, and retain the source, outcome and failure evidence. Use real
  Lean MCP for the kernel/type observations claimed to have been made.
  Obtain independent verification on a distinct runner for new or changed
  mathematical results, binding the exact candidate, pins, relevant source
  and dependency scope and the required proof/axiom evidence. Do not repeat
  an already valid independent certification just because an unrelated
  document or administrative record changes. Re-evaluate evidence when
  its mathematical or verification scope changes. Explain non-semantic
  diagnostic differences; never hide a failed comparison or alter old evidence.
- Run the applicable PR Governance checks selected by the actual changed
  paths and impact, respecting required checks and fail-closed selection.
  Governance is one integration check, not an additional mathematical
  authority. A documentation-only change does not itself require a new
  mathematical Sandbox or distinct-runner proof certification. Changes to
  validators, workflows, pins, roots or runtime execute their applicable
  checks; do not use documentation classification to evade them.
- Merge only with user authorization, exact reviewed source and all
  applicable verification and Governance requirements satisfied. Use a
  merge commit, not squash or rebase. Check the current base and actual PR
  test-merge scope; do not transfer checks from a different tree without
  evidence of applicability. Verify publication and distinguish candidate,
  independent certification, merge and canonical publication. Repository
  certification grants no unrelated runtime, institutional, deployment or
  medical authority. See GOVERNANCE.md.

## User-authorized development and observation scope

GitHub MCP writes are permitted for user-directed research, development,
repairs and evidence publication, including research branches, candidate
commits, Sandbox and independent CI, PRs and authorized merges under the
requirements above. A continuation instruction (including 「進めて」 or
「続けて」) authorizes ordinary writes within the established scope.
Read-only audits and current explicit read-only requests remain read-only;
a previous observation-only handoff is not a development-wide restriction.

Preserve protected PR #1558, fixed pins, immutable historical evidence,
unrelated repository content and actual connector permission boundaries.
No force push, evidence overwrite, falsified certification or bypass of
applicable checks. Write permission alone grants neither proof nor merge
authority.
