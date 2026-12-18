# DO η v7　修復と再検証の記録

すべて同じ main d4c41565471a09ea7bd8e590bca5cb7d911f0426、Lean v4.30.0-rc2、mathlib 5450b53e5d 上で実行。過去のブランチと失敗記録を残した。失敗時に Lean のエラー回復が出力した公理一覧は認証対象から除外する。

| 版 | GitHub Actions | 観測と対処 |
| --- | --- | --- |
| R1 | [50289389490](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50289389490) | Sandbox失敗。宇宙指定を含む局所記法の事前検査で停止。四つの略記を展開し、神経上の変換の引数を明記した。 |
| R2 | [50290212892](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50290212892) | Sandbox失敗。nerveCross と extensionLegPre で書き換えの照合に失敗。前者は合同と結合則、後者は対象の成分に対する右単位則を直接使った。 |
| R3 | [50291062066](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50291062066) | Sandbox失敗。leftLeg_comp の重み X は暗黙引数。v5 の宣言と既存の適用箇所から引数を確認し、R4 で明示した。 |
| R4 | [50291150838](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50291150838) | R3との差分は1行。親モジュールを対象指定でビルドし、24宣言の直接検証、公理監査、推移的依存監査に成功。別runnerでの実Lean MCP 21定理と指定11件の一致を確認。 |

R4 は R3 実行中に着手したため、検証中に R1・R2 の ZIP と R3 の固定 SHA のソースを照合し、別途 R3 完了後にその ZIP も照合した。evidence.json に実測した各 ZIP のダイジェスト、サイズ、CRC 検査結果、全メンバーの SHA-256 を保持する。各失敗時の Lean 診断と最終候補までの差分を併置した。公理や降下条件の変更はない。

キャッシュ復元直後の import エラーは親モジュールの .olean が無いことによる。親のビルド成功と import の再検査を経てから候補に進んだ。正本への統合と公開は別途確認する。

## 独立認証

- 検証対象 bc5e56da5e7f04f6ac2b21a5063b3c464b625879。候補blob 590cc23596240f982eaac1ec70a0f4462df41213。
- Sandbox runner 1000452078、独立runner 1000452079。
- 推移的依存7,433件。禁止名称0件。標準公理集合は Classical.choice、Quot.sound、propext の範囲内。
- 受領書の再計算値 f858b5f13fded6e6dd69c2ee935fe5bfe2fb43b15fdf7d8751980daa9c10cf76。
- 実際に依存する既証明には、v3 の physicalKernelCriterion、uniquePhysicalComparison、physicalLift、v4 の nerveEvaluation、physicalIso、physicalNonempty、v5 の tensor_induction、repCoYoneda、stackExtensionAtNerve、v6 の legExt と etaRestrictionFaithful、v4.94 の higherLocalizedModificationExtension が含まれる。
