# 01.13 — Lean Web 検査記録

2026-12-08（日本時間）。[Lean Web](https://live.lean-lang.org/) の Latest Mathlib with Lean v4.37.0-rc2 表示。各版をエディターへ投入し、コピーし直した全文との一致を確認後、Infoview の All Messages と `#print axioms` を観測。GitHub CI・独立runner・ローカルLean CLI・KuuOS固定版では未実行。終了コード・Git実行コミットは観測せず、台帳は null。

| 版 | SHA-256 | Git blob（同一本文から算出） | 実結果 |
|---|---|---|---|
| R1 | `1af718d7a1f9f7a5566edd4812ef89203526dd247239a454bbd2f5fe904e5794` | `06523c944a849a563c0b74e69e5dff78dc954a27` | info 5、警告0、エラー0。outputRequiresInputs のみ propext、他4件は公理なし |
| R2 | `93029e4a17499b3d54f253dcabe5c33571ef0468a4f10fa4254d00be99d1060b` | `31c8d03f0cf0f8b3ba80ee241acbbcd818e8705a` | info 5、警告0、エラー0。全5件公理なし |
| R3 | `5be0c691b6739babdaa072fdb6abb807a7bb8e3c93bb0b22ed26962907aced4d` | `fc7473b41964ea914828813e9e9576b442750747` | info 7、警告0、エラー0。以下の全7件公理なし |

R1を復元するには、R2の `cases power <;> cases linked <;> cases start <;>` から続く `first` の分岐までを、同じインデントの `cases power <;> cases linked <;> cases start <;> simp_all [output, ready]` 1行に戻す。R2を復元するには、R3の `/-- Rival stipulated rule; the ready predicate has not changed. -/` から、`#print axioms readyNotConstant` の直前までを除く。R1からR2は定理文を変えず、R2からR3は比較規則・二つの定理・公理表示を追加した。

R3 の公理表示：`rivalsAgreeWhenLinked`、`rivalsDisagreeWhenUnlinked`、`readyNotConstant`、`contextualChangeWithSamePowerAndStart`、`readyDoesNotSuffice`、`outputRequiresInputs`、`constancyBridgeFails` はいずれも does not depend on any axioms。合成モデルのみ。
