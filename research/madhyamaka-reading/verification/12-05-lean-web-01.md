# 12.05 Lean Web 単体検査

- 2026-12-14 JST、Lean v4.37.0-rc2。KuuOS固定ツールチェーン・CIとは別の検査。
- [入力](../lean/Ch12V5RecipientTrace.lean) 1068 UTF-8 bytes、35 LF。エディタから全選択で再取得し入力と一致。
- Git blob `6ae7990b0fc4fae221ee940451ce259bbe99eb54`、SHA-256 `b6107070f6bf5b6ce992617a4b91ccf4f63f600c81b70a44cce14662aa7e0d5b`。
- `MathlibDemo.lean:36:0`、全診断：情報4、警告・エラー0。CLI終了コードは取得していない。
- `#print axioms`：sameView、differentExperience、noUniversalDecoder、priorIDWithExperience は全て公理なし。sorryなし。
- 復元関数の入力は priorID と deliveryRecord に限定。受け手の形而上学的成立や、実世界の依存・因果を判定するものではない。
