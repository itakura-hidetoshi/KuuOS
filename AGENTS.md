# KuuOS — agent research and development rules

Owner: Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Current policy: 2026-12-15. This replaces cumulative procedural obligations;
historical sources, proofs, failures and receipts retain their original status.

## 1. Fixed mathematical foundation

- One canonical public formal entry: `formal/KuuOSFormal.lean`, including
  `formal/Kuu/`, live `formal/KUOS/` and all 107 retained public Lake roots.
  `formal/KuuOSStrict.lean` is an internal import aggregate, not a new authority
  or standalone public root. `lake build` and `lake build KuuOSFormal` are the
  same canonical build; targeted module builds have only their actual scope.
- Kuu is independent of GrayGrade, GradedThreeCell, Gray/F51/F77 evaluation and
  phase reconstruction. Check actual transitive dependencies, not namespaces.
  Removing Gray as a foundation does not retire previously proved mathematics.
  Mathlib is encouraged, including umbrella imports and category-theoretic tools.
- Preserve strict Kuu, same-root, Lean v4.30.0-rc2, the committed mathlib manifest,
  original theorem names, statements and accepted proof history. No weakened
  assumptions, new axioms, sorry, admit, native_decide, or invented identifications
  of genuine higher witnesses. Preserve noninvertibility and filling obstructions.
  Any necessary proof repair must be explicit, versioned and reverified.
- `legacy/v5.291` is immutable reproducibility history, not a demotion of live
  theorems. Use the current package normally; `--legacy` only for explicit replay.
  Check wiring changes with `python3 scripts/check_public_proof_roots.py` and
  applicable regressions; wiring mistakes do not invalidate prior proofs.
- Protect PR #1558 (validation-only); keep #2339 separate. Preserve copyright,
  unrelated permissions and immutable evidence.

## 2. Research: recall, reuse, explore

- Before new mathematical candidates, reobserve canonical main with GitHub MCP.
  Search the current whole-library catalog and relevant Lean sources by concept
  across KUOS/Architecture, Kuu/F112, GK5 and other applicable families. Recall
  current-scope kernel observations and repair history, including obstructions.
  Compare relevant types, assumptions, conclusions and proof references; reuse
  established proofs. Record remaining obligations, typed bridges and search
  limits. A search hit or miss does not certify novelty.
- Perform one relevant, scope-bound review, not sequential approvals for every
  historical recall version or review of irrelevant lexical matches. MCP-only
  review must identify actual source/blob/signature evidence, not pretend to
  have executed local scanners. Incomplete recall limits novelty claims; it
  does not forbid labeled exploration or verification of existing candidates.
- Direct authorship and CodeAI are both valid candidate sources. Directly
  authored candidates do not require live provider use, provider admission or
  a separate CodeAI research-approval receipt. When actually using CodeAI
  provider synthesis, use its applicable research-specific runtime and real
  request-bound checks. Record the true origin; no fabricated provider success.
- Keep existing recall implementations and certified memory packets unchanged.
  Use combined current-scope recall where available; implementation references:
  `docs/KUUOS_CODEAI_PRIOR_PROOF_LIBRARY_INDEX_v0_3.md` and
  `docs/CodeAI/PRIOR_PROOF_KERNEL_MEMORY_v0_5.md`.

## 3. Verify once per applicable evidence scope

| Change | Required evidence before integration |
| --- | --- |
| New theorem or changed proof | Actual pinned Lean Sandbox, declaration/axiom audit, distinct-runner independent verification |
| Reuse of certified proof | Exact source, pins, relevant dependency and verification scope match; no redundant proof rerun |
| Runtime, validator, workflow, pin or root change | Actual impacted checks, including independent verification when the qualification or proof scope requires it |
| Documentation-only change | Applicable PR Governance checks; no new mathematical Sandbox or independent proof run solely for documentation |

- Treat errors and warnings as failures for new/changed Lean proofs. Use real
  Lean MCP for claimed kernel/type observations. Bind evidence to exact source,
  pins, relevant dependencies and actual execution; audit the allowed axiom set.
  Preserve successful and failed evidence append-only. Explain diagnostic-only
  differences without hiding failures or changing historical receipts.
- Revalidate only when the evidence scope changes or applicability is unknown.
  Unrelated commits alone do not invalidate exact scope-bound evidence.
  A changed PR test-merge tree still needs applicable integration checks;
  never attribute old CI to a new SHA without proven applicability.
- Run the repository's required impact-selected PR Governance checks.
  No skipping required checks, misclassifying changes, or weakening validators
  to obtain GREEN. Governance checks integration, not mathematical authority.
  Distinguish exploratory, checked, independently certified, merged and
  canonically published states. HOLD/NO_DATA is not failure or success.

## 4. Integrate and act within authorization

- User-directed research/development (including 「進めて」「続けて」) permits
  GitHub MCP writes in its established scope: isolated branches, candidate
  commits, Sandbox, independent CI, evidence, PRs and authorized merges.
  Explicit read-only audits remain read-only; a historical read-only handoff
  does not restrict later authorized development.
- Merge only after applicable verification and Governance pass, with reviewed
  exact HEAD and current base/test-merge scope. Use merge commits, never squash
  or rebase. Verify canonical publication when applicable. Do not repeat an
  unrelated research approval or fabricate a historical gate success.
- No force push, overwrite of immutable evidence, or bypass of authorization
  or actual connector permissions. Proof, research preference, integration
  permission and runtime/medical/institutional/deployment authority are
  distinct. See `GOVERNANCE.md`.
