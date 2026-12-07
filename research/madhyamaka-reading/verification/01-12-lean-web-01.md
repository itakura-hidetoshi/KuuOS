# 01.12 Lean Web 検査

Lean Web の選択表示 `Latest Mathlib with Lean v4.37.0-rc2`。各版のエディタ全文をコピーし、入力と一致を確認。結果は Infoview 表示に限る。CLI終了コード、独立CI、KuuOS固定版の検査、実MCPは未観測。

| 版 | info / warning / error | ソース SHA-256 | Git blob |
| --- | --- | --- | --- |
| R1 | 3 / 0 / 0 | `0899db14eea19ba13d0f45323dfb7bf36dd558fc2f67f3403b1254a5f5255cba` | `3537b65de02afa946bf5d8df0a15f3c1ed024584` |
| R2 | 6 / 0 / 0 | `ae296780c60d03d86f7c4711bc998d80b0f34223d3d5f04e80e9ed6b7b3e15a6` | `f215596553463b6f89fe4410a8aabd9c4c5c3d5f` |
| R3 | 7 / 0 / 0 | `95e1ec61908b937b3ecc72dace10543975aa3da30d3c30afe49f4b9d5be00876` | `cc8798ecacf8d85edaf21f355a9e66055e2917a1` |

各版の全定理は公理依存なし。R1 は先在の一致と結果の差、先在だけの予測の不可能性、工程差。R2 は `prediction` と確認済み適合に基づく予測、未確認と否定の違い、同じ失敗と適合差を追加。R3 は `scopedFit` と `positiveCheckDoesNotTransfer` 及びその公理表示を追加した。[掲載コード](../lean/Ch01V12ContrastiveSupport.lean) は R3。R1/R2 blobは計算値。
