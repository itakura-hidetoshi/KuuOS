# DO η v15 R2 正本公開後の課題

正本 b01dd1e9880d668a281948fc9b8ec6fc2e8c81ff。検証時の base から Qi v7.35 が追加され、カタログ比較で既存の全 Lean blob の一致を確認。Governance は更新後の予定マージで対象を明示してビルドした。main の一括検査とキャッシュ復元は成功したが、v15 単体の再ビルドや olean の収録を意味しない。

## v16 候補

任意重み P で各 l の tensor P (F.comp (atPoint l)) を基礎方向の擬関手にする。v15 の testLegs と v5 の weightEquivalence を使う。基礎の射に沿う図式間の強自然変換を構成し、各脚の自然性と修正、恒等・合成の整合性を証明する。次いで普遍錐を貼り合わせて v14 の InternalUniversal を示す。v15 の fibreDetection_iff は表現可能重みに限る。一般重みへの無条件な適用は不可。全重みが降下する場合と C60 を優先する。一般スタック化と最終普遍性は未証明。
