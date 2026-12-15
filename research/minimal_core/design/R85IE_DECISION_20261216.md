# R85I-E paired analysis • NO_CHANGE
2026-12-16 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Protocol 25eebff0a49ef2773f347a058e2b233214c1c7a1, tested cd11ba6556889e78e61027f99ad60e8a58e88b2a, run 49618237113, final receipt 261f429e33808260676c657ecebe6278c44e186e. Canonical reference 3d9bf7f580027a0ada149907b4fde6b597dd673f. Derived from qualification.json. Independent runner agreement covers logical transcripts. The separate block recomputation of priced bounds is an analyst check, not Lean.

## Primary
8,192 episodes / 24,576 selections. Hits 13,154 → 13,201. Price debit 72.81222 hits, net change −25.81222. No simultaneous lower bound clears zero. No primary or guarded full-cycle CPU overrun observed in either arm. CPU opportunity cost still defeats primary in both. No activation.

| Stratum | No query hits | Paid hits | Paid units | Mean priced difference | Approx lower |
|---|---:|---:|---:|---:|---:|
| cheap | 1680 | 1690 | 470 | 0.004055 | -0.027937 |
| costly | 1657 | 1657 | 192 | -0.009332 | -0.009332 |
| minus | 1609 | 1625 | 472 | 0.004155 | -0.014960 |
| mixed | 1602 | 1609 | 357 | -0.001840 | -0.014911 |
| null | 1627 | 1632 | 417 | -0.005251 | -0.026466 |
| plus | 1638 | 1651 | 372 | 0.003655 | -0.013773 |
| sparse | 1655 | 1659 | 320 | -0.003870 | -0.019092 |
| switch | 1686 | 1678 | 369 | -0.016780 | -0.033582 |

## Limits and obstruction
Equal-count retrospective BMA 13,197 hits vs paid 13,201 at 2,969 units each. External calibration 13,203 hits and 13,169.754 priced net includes 1,536 free pairs. Comparisons exploratory. External versus paid also differs in remaining capacity. Selected-target losses need not represent the same target population.
Unassisted D and future both spent zero. Under the chosen future rule, one fresh agreement or disagreement from uniform gives at most 19/1536 gross one-probe lift by the D calibration fixture and sign symmetry. Even the cheapest price 182796/14691520 exceeds that amount. Both post-pair options are zero, so the multiplier on remaining episodes cannot initiate exploration. Without probes the Y channel is law-independent, retaining uniform weights. This is a horizon limitation of this surrogate, not impossibility of learning.
Future research must use fresh prospective data for multi-pair value, declining horizon, change detection and the cost of calibration. Do not promote from this holdout or attach the rejected policy to Native production.
