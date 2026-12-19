# DO η v16 R4 正本公開後の課題

正本 3645a7b981a8c0f62929d472384b642ccd350a0c。検証時の base から Qi v7.36 が追加され、カタログ比較で既存の全 Lean blob の一致を確認。Governance は更新後の予定マージで対象を明示してビルドした。main の一括検査とキャッシュ復元は成功したが、v16 単体の再ビルドや olean の収録を意味しない。

## v17 候補

任意の小さい重みと図式について v16 の assembledCone から v14 の internalComparison を作り、その充満忠実性と本質的全射性を証明する。まず任意の標的 Y に向かう錐 a の各点で v15 の pointComparison F Y a i を使う。基礎の射に沿う自然同型を v7 の tensorNatural、v16 の baseCross と a の修正条件から得る。恒等・合成を各生成対象で確認し、強自然変換 vertex F P ⟶ Y を構成する。次いで錐の修正を各点で持ち上げ、逆比較との単位と余単位を構成する。v15 の fibreDetection_iff は表現可能重み専用であり、一般重みの根拠にしない。v14 の InternalUniversal と physicalDiagram に接続する。一般位相でのスタック化と最終普遍性は別課題。
