# 15.05 Lean Web 検査

2026-12-15 JST。Lean Web Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean。

- 初稿：896 UTF-8 B、SHA-256 c951405092a9232cd90bb0f2e014e29ac40b1b1eb29ac1cf3ce49745c066a742、blob cbcd5916fade96d05999dd6e8ff178aa26bc2cf5。4 info、0 error、0 warning、全4定理公理なし。
- 講評後：[最終入力](../lean/Ch15V5Loss.lean)、全選択コピーで一致、1,703 UTF-8 B、最終LFあり。SHA-256 e997f9a6eb8b49e06ee8985d82f75cbf73f9bb107ef1c553c34630aad5e91074、blob d8a263c96b7fdf4e9a1c575cafb4f8bd006ecfa7。
- All Messages 6 info、0 error、0 warning。依存公理は次の全定理で空。
- `MMK15V5.lossRequiresPrior`
- `MMK15V5.noLossWithoutPrior`
- `MMK15V5.currentNegationDoesNotShowLoss`
- `MMK15V5.currentNegationCanAccompanyLoss`
- `MMK15V5.endpointsDoNotCertifyLoss`
- `MMK15V5.linkedLossRequiresWitness`

CLI終了コード、講評側再実行、別runner認証なし。合成模型の検査に限る。
