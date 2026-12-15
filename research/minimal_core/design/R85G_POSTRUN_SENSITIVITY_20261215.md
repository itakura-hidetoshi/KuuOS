# R85G — Post-run sensitivity and decision boundary
2026-12-15 JST. Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Run 49525397963, tested 0dcb6c8adb3e61227a0305739f422243e02dd938, evidence 11d1e2f272667be32afd3d1817574000d958e823, final 5ff2d78285db945b21a1ada14fd812e86bc1d430. R85G_TRIAL_PASS, BOUNDED_REINVESTMENT_SUPPORTED. Preserve the preregistered verdict. This additional analysis is exploratory and confers no adoption authority.

Recomputed from sandbox-candidate.chain.json and sandbox-explore.chain.json in research/minimal_core/evidence/integration/central-core-native-r66-r17-r85g-resource-feedback-49525397963-1. For each scenario take its seed odds u per axis before the first target. Score p=(1+3u)/(4+4u) against the six binary preservation labels. No missing labels. Baseline Brier 1/4 in each scenario. Additional-evidence scores by original zero-based index:

| Index | Brier | Direction |
|---|---:|---|
| 16 | 1/4 | unchanged |
| 17 | 83/300 | worse |
| 18 | 29/100 | worse |
| 19 | 1/4 | unchanged |
| 20 | 43/300 | better |
| 21 | 67/300 | better |
| 22 | 1/4 | unchanged |
| 23 | 67/300 | better |

Total Brier fell from 1/4 to 143/600, a relative reduction of 7/150. Removing scenario 20 as a sensitivity check only gives 10.58/42 = 529/2100, above 1/4. The observed average advantage is fragile. Three scenarios improved, two worsened and three were unchanged. Both runners repeat the same eight scenarios.

The extra evidence changed seed beliefs in five scenarios. The observed seed odds were either 1 or 1/9. None of the eight order sequences changed. All 48 matched R84 journal hashes, charge indices and v0.78 cycle receipt digests were equal in the two saved Sandbox traces. Early hits stayed at 8 of 24, inner reuse at 944 and planning proxy at 83248. No improvement in realized downstream selection is demonstrated.

Both machines retained process CPU savings versus the original. The savings cannot be attributed to additional observations. Median extra-batch costs were 0.822 and 0.642 ms within the 1.83644 ms allowance. The count ceiling saturated at six, so this trial does not establish a benefit from information-based probe ordering. Candidate work-prediction WAPE was 33.10% and 45.82%. No calibration beyond this bounded workload. Before promotion, test genuinely new scenarios and partial budgets, with matched fixed-order and no-spend controls, scoring action changes and realized decision quality separately. Preserve NO_CHANGE for deployment.
