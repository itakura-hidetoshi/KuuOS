# KuuOS Central Core Native — formal name and compatibility v1

**Formal series name:** KuuOS Central Core Native (空OS中枢核)

**Naming decision:** 11 December 2026 JST. This document establishes nomenclature for the native integration series when adopted on canonical main. It is not a runtime release, a new theorem root, or an authorization grant.

## 1. Design position

Minimal Core denotes the foundational minimal construction principles, invariant boundaries and historical development lineage. Central Core Native denotes the native integration core developed from those foundations. It coordinates conditions and evidence across observation, memory, belief, decision, verification, planning, separately authorized action, reflection, learning, time, resource accounting, persistence and recovery. The individual components retain their own interfaces, conditions, scopes and authority boundaries. Centrality is coordination, not concentration of unrestricted authority.

This designation describes the architectural role and research direction. It does not assert that every component, production gate, external trust domain or general refinement obligation is implemented or certified.

## 2. Identity and compatibility

| Item | Treatment |
| --- | --- |
| Public integration-series name | KuuOS Central Core Native |
| Foundational design and historical lineage | Minimal Core; historical Minimal Core Native names retained |
| Current integrated runtime version | v0.22 R36, originally integrated by [PR #3742](https://github.com/itakura-hidetoshi/KuuOS/pull/3742) |
| Existing file/module names, serialized schemas, versions, receipt keys, evidence paths, CI IDs and hashes | Unchanged; retain original meaning and byte identity |
| Subsequent research R37–R47 | Independent scoped research certification, not canonical runtime adoption |
| Future research and integration | Central Core Native display name; breaking identifier changes require separate versioned compatibility and Governance review |

Use the new name for new documentation and CI display names. Do not retrospectively relabel a receipt, regenerate historical hashes or reinterpret an old schema. The historical [v0.1 design](KUUOS_MINIMAL_CORE_v0_1.md) and [v0.22 R36 integration candidate manifest](KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json) remain source records. No runtime source, schema, proof, CI definition or historical record is changed by this naming revision.

## 3. Fixed source and evidence boundaries

- Pre-naming canonical source: [8767795919da8028c6bd09174c49ed12996598fa](https://github.com/itakura-hidetoshi/KuuOS/commit/8767795919da8028c6bd09174c49ed12996598fa), tree `33caeb8175875f3052b79808486bfd68103540e4`.
- R36 canonical integration: [3e0bc24ba290fc0d199380ba114ad2d24d9914d9](https://github.com/itakura-hidetoshi/KuuOS/commit/3e0bc24ba290fc0d199380ba114ad2d24d9914d9). Its candidate manifest blob remains `b7a58912858de5defc2ea70c95abb360ed9d39d0`.
- Research naming proposal: [82035d2941a8c0667c44365b3595cfd0e2763130](https://github.com/itakura-hidetoshi/KuuOS/blob/82035d2941a8c0667c44365b3595cfd0e2763130/research/minimal_core/central_core_native_naming_transition_20261211.md).
- Research frontier observed: [R47 R3 independent CI 48745949476](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/48745949476), tested head `82035d2941a8c0667c44365b3595cfd0e2763130`, evidence commit [483143e692eb8f7c883bd0c5807301552cfbd465](https://github.com/itakura-hidetoshi/KuuOS/commit/483143e692eb8f7c883bd0c5807301552cfbd465), receipt blob `cb6836b8a70f197389fff8570dd5db29eb4f69fa`. The receipt's historical field `formal_rename_completed=false` describes the state at certification and is not rewritten by this naming decision.
- R47 R3 records six independent diagnostic assessments, eight windows, sixteen retained refusals and twenty-two additional refusals. The fixture observations are not actual Native worker qualification. The retained limitation is that expiry of a short diagnostic window is not global irrevocable window revocation.

These references record previously observed source and CI results. This naming revision does not repeat their full runtime/Lean or artifact-byte certification and does not integrate the research branch.

## 4. Authority and adoption boundary

The current integrated R36 manifest retains `current_native_execution_eligibility=HOLD`, `native_promotion=HOLD`, `production_resource_policy=HOLD`, `authority=false`, `execution_permission=false`, and `production_activation=false`. Neither the name nor a research condition match changes these values. Preserve `Preference ⇏ Descent ⇏ Authority`.

Further code adoption remains subject to exact source and evidence scope, Sandbox, independent certification, Governance and merge-tree correspondence. The protected Lean 4.31 PR #1558 is unaffected.

Research, authorship and design: Hidetoshi Itakura (板倉英俊). Licensing follows the repository notices and [LICENSE](../LICENSE).
