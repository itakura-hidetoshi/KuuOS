# 05.07 Lean Web検査記録

- 2026-12-10 JST。[対象](../lean/Ch05V07TransferAndNecessity.lean)はUTF-8・最終LF込み115行・4,405 bytes。
- SHA-256: `83e58f5f2cf82d827d0d49587a65cbae6df6c9dca285006f4e6134b809a236ba`。Git blob: `05b60cec2a221032f7276d644e6a1d3cf79c1a0a`。
- Lean Web（Latest Mathlib, Lean v4.37.0-rc2）。最終エディタから全文を取り直して照合し、文末116:0、All Messages情報17件、警告・エラー0件と17件の公理出力を確認。シェルでは同内容のハッシュと長さを別途照合した。CLI終了コードは未取得。Lake、独立CI、本番接続は未実行。
- 初稿の共通前提の反例に標準公理依存が出たため、異なるコンストラクタの等式を使う直接構成へ書き換えた。講評を受け、成立様式を添字で揃える検査、依存からの直接の反駁、代替経路の必要条件、二段の拒否を検査対象に含めた。

- `commonRule`：公理依存なし。
- `spaceOnlyCounterexample`：公理依存なし。
- `denyThrough`：公理依存なし。
- `denyTwoSteps`：公理依存なし。
- `aloneSufficientIsNotNecessary`：公理依存なし。
- `differentLevelCounterexample`：公理依存なし。
- `literalComplementCannotBothBeDenied`：公理依存なし。
- `twoRejectedNoThirdWitness`：公理依存なし。
- `twoRejectedCanLeaveConventionalStatus`：公理依存なし。
- `noDataNotRefuted`：公理依存なし。
- `observedEqualityNotRequiredForCommonRule`：公理依存なし。
- `sameModeRequired`：公理依存なし。
- `alternateModeCannotCompleteChain`：公理依存なし。
- `independentTargetWithActualDependence`：公理依存なし。
- `alternativeRootCounterexample`：公理依存なし。
- `denyAllAlternatives`：公理依存なし。
- `bothDownstreamFail`：公理依存なし。
