# 07.06 実行記録 — Lean Web 01

- 環境: Lean Web (https://live.lean-lang.org/), Latest Mathlib with Lean v4.37.0-rc2。今回の研究用の独立した合成模型で、正本の固定ツールチェーンによる検査ではない。
- 入力: [Ch07V06ScopedRoles.lean](../lean/Ch07V06ScopedRoles.lean)。エディターから全選択・コピーした文字列と投入文字列が完全一致。3918 bytes、107 LF、EOF 108:0。
- Git blob: cc77062e9776df2ff068e858a03ece7763718fbc
- SHA-256: ab1d2844151255e8063f8790635133f91f240a114949a02e06aafb9202a8a827
- 初回: `partial` を識別子に使い、予約語との衝突で 15 error、6 info。後続の公理表示に `sorryAx` が現れたので不合格。識別子を `basicOnly` に変更した。仮定・定理文の意味は変えていない。
- 改名後の再実行は情報8件のみ。その後、講評を受け説明順位・共同承認・後日の証拠登録の三定理を追加。最終実行は EOF 108:0、All Messages に情報11件のみ。エラー・警告なし。次の各定理を `#print axioms` で検査し、すべて公理依存なし。

- `Ch07V06ScopedRoles.basicActionWithoutNamedOrigin`
- `Ch07V06ScopedRoles.noExchangeOfBasicForDerivative`
- `Ch07V06ScopedRoles.ownRoleNotOriginPermit`
- `Ch07V06ScopedRoles.otherPurposeNotOrigin`
- `Ch07V06ScopedRoles.jointKeepsOrigins`
- `Ch07V06ScopedRoles.jointBothScoped`
- `Ch07V06ScopedRoles.jointDoesNotSupplyEarlierGuard`
- `Ch07V06ScopedRoles.sameObservedPairDifferentOrigins`
- `Ch07V06ScopedRoles.noMutualStrictRank`
- `Ch07V06ScopedRoles.jointWithoutDirectedOrigin`
- `Ch07V06ScopedRoles.laterEvidencePreservesOrigin`

ブラウザ検査のためプロセス終了コードは観測していない。直接 Lean、独立 CI、空OS本番への導入は行っていない。モデルが検査するのは定めた役割と記録の範囲であり、偈の哲学的主張ではない。
