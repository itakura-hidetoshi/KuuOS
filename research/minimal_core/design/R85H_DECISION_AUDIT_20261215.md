# R85H post-run analysis — NO_CHANGE
2026-12-15 JST. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Run 49526907817, tested 138edd721f5291c107427f7341f3d45d7aa7010d, receipt 0f37299e31846c71a4941eb9d23b684408625b1c. Both runners and the 70-member final ZIP check passed. A reproducible rejection of the primary rule. No adoption.

## Archived outcomes
Each cell counts successful preservation observations among the first three of six targets in each of eight scenarios (24 slots). No-spend baseline 8. Full inner R84 reuse remained 944 in every configuration.

| Rule / cap | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|
| Fixed grouped |8|8|8|6|8|
| Balanced fixed |8|6|6|8|10|
| Information gain |8|6|6|8|6|
| Information gain with stopping |8|8|8|6|6|
| Value stopping |8|8|6|8|6|

At cap five the primary value policy used 22/40 probes and stopped early in all eight. The order changed in eight scenarios, 32 of 48 choices differed and 22 of 48 cycle receipt hashes changed. Fewer early hits than no spend even at zero probe price. Brier error went from 0.25 to 1159/3840. The independent planning model predicted net value 1.67654 versus 1.59375 without spending. The model expectation is conditional. The historical realized mean net was about 0.682 versus 1.00.

| Historical index | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| No spend |1|1|2|1|1|0|1|1|
| Value stopping 5 |0|1|2|0|1|1|1|0|
| Balanced fixed 5 |2|1|2|2|1|1|1|0|

Balanced fixed at five is exploratory, selected after observing these results. It received 40 probes. No promotion from these eight reused cases. Compare at matched spend on fresh conditions before reconsidering it.

## Cost and transfer
Allowance for eight cases 14.691520 ms. Primary setup plus observation CPU was 57.315091 ms and 59.904495 ms. Setup alone was 53.125100 and 54.830746 ms. All individual post-setup batches fit. Precomputing a table may reduce repeated planning, but eliminating its cost alone cannot repair the observed decision loss.

Across 512 synthetic worlds per law and three slots per world, no-spend achieved 816 hits. Value stopping 5 achieved 911 under matched signals, 788 under uninformative signals and 695 under reversed signals. The same underlying target draws were paired across laws. These are synthetic stress tests, not additional historical replications.

A separate local Python check enumerated eight latent states for 195 terminal belief configurations and integrated the ten stopping policies (five caps each) by explicit outcome strings. All exact rational expected values agreed. This checks model arithmetic, not empirical calibration. Run from the repository root with python3 -B -m research.minimal_core.integration.r85h_latent_check.
