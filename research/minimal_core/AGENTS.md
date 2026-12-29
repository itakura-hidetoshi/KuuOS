# 観照 K14 の研究経路

この指定は観照 K14 とその後続研究に限る。

- 「進めて」「続けて」を含む通常の研究は、[中枢核の研究ブランチ](https://github.com/itakura-hidetoshi/KuuOS/tree/research/minimal-core-v9-r17-native-cycle-20261208/research/minimal_core/integration)（`research/minimal-core-v9-r17-native-cycle-20261208`）を主経路とする。毎回その最新 HEAD を確認し、[K14 の結果](integration/KanshoK14_Results.md) と後続の研究記録から再開する。候補、比較実験、反例、検証記録はこの系列に追記する。
- [main の公開成果](https://github.com/itakura-hidetoshi/KuuOS/tree/main/research/minimal_core/kansho_release) も再利用する。特に #4190 から #4205 にかけての観照の追加成果は研究側と収録範囲が異なる。必要な実装・証明と推移的依存を照合し、移送時には出典 SHA と検証範囲を記録する。
- KuuOS の正式公開先は引き続き `main`。正式統合時は対象差分だけを現行の正本に移し、適用される検証と Governance を通す。研究側への記録だけで本番実行資格は変わらない。
