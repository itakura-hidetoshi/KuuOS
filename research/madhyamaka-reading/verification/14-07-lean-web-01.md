# 14.07 Lean Web 単体検査

2026-12-15 14時台 JST。対象は [Ch14V7Dichotomy.lean](../lean/Ch14V7Dichotomy.lean)、Latest Mathlib with Lean v4.37.0-rc2、MathlibDemo.lean、CLI終了コードなし。初稿の2定理は検査を通過した。講評を受け、二候補を型で尽くす定義から、対象の型を任意とし網羅性・排他性を明示仮定する構成へ更新した。後半の二つの含意と反例も分離して再検査。

最終版 All Messages：情報3、警告0、エラー0。3件の `#print axioms` すべて公理非依存。エディタの取得全文は投入した最終版と完全一致。1,180 bytes、Git blob `265809e030840d4de0339253e73868c4f3e9b3b7`、SHA-256 `3d2d6475d36fab8f0bc9331d6e91511f9ecb155b77ff786ba3d41be76936c0c1`。

この合成モデルの検査は、原典の哲学的主張や、現実の分類の成立を証明しない。
