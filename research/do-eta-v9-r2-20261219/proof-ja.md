# DO η v9 R2 — 左擬 Kan 拡張

板倉英俊 / Hidetoshi Itakura

## 範囲

局所化の反対圏を添字圏とし、表現可能対象の降下を h として指定する。値域は同じ宇宙の小さい Cat。大域・点ごとの普遍性は強自然変換と修正の圏における同値である。語「縁起」との対応は解釈に属する。

## 大域

v5 の余米田比較を v5.34 の点ごとの比較からの整合化と随伴同値化で束ねて単位 I を得る。v8 の制限同値に、I による前合成同値を続ける。globalLan_functor は順関手が a ↦ (aY) I であることを定義的等式で確認する。制限の始域での源は stackExtension G に固定する。

## 点ごと

同じ I を v8 の legCone に入れる。lanRealization ではテンソルの各生成対象で恒等射を取り、両変数内の射と交差射で自然性を検査する。交差射には extensionCompAt と nerveCross を用いる。v5 の神経評価が同値なので実現も同値となる。compareRealization は、実現による前合成に重みの制限を続けた関手と錐の後合成関手を自然同型で結ぶ。これにより後合成が圏同値となる。pointwiseLan_obj と pointwiseLan_map により対象・射の式が確定する。

## C60

v3 の physicalLift を、指定した W 上の随伴同値 D と physicalCondition S D のもとで使用する。降下は physicalIso と physicalNonempty から得る。物理的条件の無条件成立や一般位相のスタック化、任意の双圏への自由余完備化は主張しない。
