# 01.05　Lean単体検査と改訂履歴

- [公式 Lean Web](https://live.lean-lang.org/) の選択表示 Latest Mathlib with Lean v4.37.0-rc2。両版でエディタ全選択・コピーが提出と一致。
- R1：時点付きの三履歴模型。SHA-256 `33b229d8d48cee3146b202bdc5f041def3a7c558fc1243fedea5fa9a614666e1`、Git blob識別値 `e05291761b24907a4f7fa6cfb2c084862951a9c5`（ハッシュ計算値）。情報5、エラー0、警告0。R1の入力は現行ソースから「Separate two-input mechanism」で始まる段落およびその `#print axioms` を、もとの5行の出力指示の前まで一括で除くと復元できる。
- R2：講評後に二入力モデルを加えた。元の5命題と証明は無変更。SHA-256 `9fcafdcdab1039ca9e0d0debf4a4ef4a4457de3c0ac7833f50dcca2902b7248d`、Git blob `59a1f3e7840948c2bdb74fe39f6b3f9f1c664427`。情報6、エラー0、警告0。
- `candidate_is_not_yet_named` — 両版で `[propext, Classical.choice]`。
- `same_prefix_different_outcomes` — 両版で `[propext, Classical.choice]`。
- `absence_of_current_name_does_not_exclude_attribution` — 両版で `[propext, Classical.choice]`。
- `observation_does_not_fix_the_name` — 両版で `[propext, Classical.choice]`。
- `name_requires_link_in_model` — 両版で `[propext, Classical.choice]`。
- `effective_but_not_independently_sufficient` — R2で使用公理なし。
- Webの終了コード、KuuOS固定版・統合ビルド、独立CI、署名は未観測・未実施。哲学上の読解は別の層。
