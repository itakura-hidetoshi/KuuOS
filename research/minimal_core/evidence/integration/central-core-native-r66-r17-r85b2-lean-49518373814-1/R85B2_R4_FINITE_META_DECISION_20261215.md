# R85B2 — Reuse and finite metareasoning
2026-12-15 JST. Hidetoshi Itakura / 板倉英俊. Apache-2.0.

Order agreed for Central Core Native
1. R85A literature and theory design retained.
2. R85B1 frozen historical baseline passed, run 49514206311, receipt af2cba448fdcab235f1e136cc5c8756d6a23cc81. 27648 histories and 746496 events. R83 41.998 s and R84 125.516 s runtime CPU on this runner. Native whole-cycle cost remains unknown.
3. R85B2 directly authored Lean exploration. Verify against the pinned toolchain with separate runner and axiom audit. No provider, Lean MCP, performance or public-root certification claimed.
4. Check Active Inference correspondence conditions, including a finite counterexample when epistemic bonuses change ordering. Require a normalized generative law and preferences, common scale and no double charge.
5. Only then select a candidate from measured costs. Fraction round-trips remain a hypothesis.
6. Pre-register previously unused conditions, matched baselines and acceptance thresholds before testing and independent verification. Historical replay is not held out.

## Source review and boundaries
Canonical main e6030110e0e0df48a6e774256c605d713c5c85d9. GitHub MCP nontruncated formal tree (2932 entries), concept filename pass and selected sources only. KUOS/DecisionOS/WorldConditionedSelectionJustificationV0_7.lean (1e8bf01194bc728631c7c26c5f10dd59054382fd) decision_selection_is_not_plan_synthesis_or_execution projects validity fields including executionPermission=false. RelationalDeliberationKernelV0_1.lean (9891ab2aa20c8d2ea4df08abe3bf12d99aad6726) decisionActivation_does_not_execute uses receipt.nonExecutionRequired. Neither supplies a budget recursion. WORLD quantum free energy uses another domain. No exhaustive declaration recall or novelty claim. No public wiring changes. Existing failures including R58 remain distinct.

## Model
A typed schedule folds over an explicit state. Its key must cover all pure inputs. Saved results carry a correctness proof for their original version and key. A mismatch recomputes. Every finite ordered schedule preserves its from-scratch output, including a topologically ordered DAG encoded this way. No claim about checking a graph, Python's implementation, side effects, partial evidence, or cyclic dependencies.
At remaining budget n each return is in integer units of 2^(-n). HOLD is always eligible. Each eligible action takes one budget unit, charges a nonnegative integer cost and branches into two equiprobable observations. Equal successors allow deterministic computation. State may encode beliefs, context, cache and obligations. A feasible return witnesses a finite adaptive choice tree. Optimality is over that set alone. No general probability kernel or EFE theorem is asserted. Verification and authorization are external constraints.

## R4 repair
Rebind main after Qi PR 3770. Preserve R3 proof bytes, R2 toolchain fix and all failures. R3 run 49517869454 passed both Lean jobs and ZIP comparison but failed the final main equality gate. New main f1ea995e46aa0f928f220a919fcd8bfde8e4c4eb changes only the unrelated Qi v6.89 module. Std-only proof and pinned toolchain unchanged.
Evidence parent ef869c7348784502e7169d4e1fac38d56efb3885. Prior failure retained. No scope expansion.
