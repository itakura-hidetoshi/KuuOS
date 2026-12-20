# DO η v32 R3 継承

PR #3873 統合時の正本は 710b940096c8aec9af7a1c4c793400796cecc598。対象は亜群 K 上の任意位相 J と Cat 値擬関手。証明内容は proof-ja.md、認証は independent-receipt.json、公開証拠は publication.json を参照。

## v33 の候補

スタック T で fixed の与える同値を v22 の liftEquivalence でスタック双圏へ移す。包含から reflector への合成に対して unitInto を制限し、各点同値を持つ擬自然変換を作る。v11 の promote は Cat 値なので、この制限の値域へそのまま適用できるとは限らない。v24–27 の同値の共役と逆変換の条件、利用可能な mathlib の点ごとの同値昇格を型から比較する。

余単位と右三角を選び、もう一方の三角を universalArrow の充満忠実性で持ち上げる。両方向の swallowtail、冪等擬モナド、空被覆を許す新しい η の普遍性は別途証明が必要。形式的成果と縁起への解釈を区別する。