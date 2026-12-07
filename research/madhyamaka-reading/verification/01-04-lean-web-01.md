# 01.04　実Leanでの単体検査

- [公式 Lean Web](https://live.lean-lang.org/)、選択表示 Latest Mathlib with Lean v4.37.0-rc2。R1の全エディタ内容をコピーし、検査に渡した提出文と一致を確認。
- Leanファイル SHA-256 `728c151bfe9a63a21d2393e663f7fb7a0af9cd4b58651308996b2ea9780b30b4`、Git blob `6ea51dd83274e49f642dfb313fbfce5cce7971f7`。
- All Messages は情報5（下記）、エラー0、警告0。今回修復は不要だった。
- `margins_do_not_identify_pair`：使用公理なし。
- `explicit_refutation_excludes_confirmation`：使用公理なし。
- `consistency_does_not_give_coverage`：使用公理なし。
- `scoped_refutation`：使用公理なし。
- `consistent_but_unsound_refutation`：使用公理なし。
- KuuOS固定ツールチェーン、統合ビルド、独立CI、署名付き実行証明は未実施。終了コードはWeb画面では観測していない。本文への講評と、この合成模型の型検査は別の証拠。
