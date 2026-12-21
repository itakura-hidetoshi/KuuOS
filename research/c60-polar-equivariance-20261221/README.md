# 極交換・五行・複素反線形輸送の同変性

基準コミット 724d5fdd6dfe77ed1ffbfea631c9cef524393671 の既証明カタログ3017ファイルを対象に、極交換、極の実構造、共役スカラー、二面体作用などを宣言検索した。新規性や他の形式化の不存在は主張しない。C60PoleExchange の D5、actionLaw、faithful、physicalExchange、generators、dihedral と、C60StrictPolarReal の共役、加法、反線形性、対合性、射影交換を再利用した。直接の import は後者だけ。imports.json に推移的なリポジトリ内55モジュールの blob を記録した。Gray 系列の再導入はない。

固定チャート c で状態 (極 p, 五行 x, 複素振幅 z) に D5 の g=(a,b) を作用させる。五行は既存の act g、極は b が真のとき交換する。振幅の輸送は回転で恒等、反転で固定基準 κ(c,北)。符号の選択はモデルの一部で一意性を主張しない。S は役割座標の相生であり C60 全グラフの自己同型を主張しない。Y は実際の両極五角形の Dart 反転と整合する。

移動元ごとに κ(c,p) を使う素朴な輸送では往復が −id になり、1 で対合性が破れる。movingSquare と movingObstruction がこの障害を残す。局所射影 P は従来どおり移動する極を使う。true が陽、false が陰。任意の g、ラベル t について P_(b xor t) ∘ lift(g) = lift(g) ∘ P_t が成立する。回転はラベルを保ち、反転はラベルを交換する。複素振幅だけの作用は忠実でなく、状態全体の忠実性は五行座標から従う。

## 検証記録

- R1 374974484e94939c692f3fda4a8200056ce28b56 / 50750467955。共役の対合性を使う等式の方向とクラス定義の属性で失敗。失敗ログの sorryAx はエラー回復の出力であり認証外。
- R2 4752e2691be2396789175052f4a3a20633efb30d / 50750876769。対合性に .symm、polarAction に @[reducible] を追加。定理文に差分なし。
- R2 両 runner の boot ID は異なり、Lean 4.30.0-rc2 で15件すべての公理集合が propext, Classical.choice, Quot.sound に一致。両 .olean SHA-256 c539bfa8f7e2b9ebd797aeaf2762fb3b1568f69d874264bd431a255844dcf694
- 統合基準 64053728bb75d720e31a4c262bc2ede6d0f26e5b への差分は依存外の C60PhaseObservationV16.lean の追加のみ。正式候補 f1901c23acd4d35f5fff85aa06270a6b53b98735、ソース blob 089c875c4823b26c56150b7f230c994d6f155c2c は R2 と一致。
- 各 ZIP のバイト数、SHA-256、CRC と該当版のソースを確認。

- 17415972590.zip polar-equivariance-r1-independent sha256:43f7ae48009119485e83125aab83a21f8c5c77c58d968bd0a47c54e9c2a05e84
- 17415777836.zip polar-equivariance-r1-sandbox sha256:60cfc4db41abc094b9edcb30821b72b021aff18ce7b1d9707ce584ff5391cf3d
- 17416915358.zip polar-equivariance-r2-independent sha256:2cc6d76177efb6f45cf1df792a684a89a0f5c39fe93ef1e1bbc9d018c8f6f4ef
- 17415224521.zip polar-equivariance-r2-sandbox sha256:8875a59e87981b239e8587c48d97b8aab28d260e226522fffafb96e9ddebb80a
