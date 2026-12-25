# DO η v126　小サイトのスタック化と有向7射

板倉英俊　2026年12月25日 JST

## スタック化と包含の双随伴

小サイト $(K,J)$ 上の Cat 値擬関手の双圏で、$L$ を v118.reflectD に v125.constructed を与えた擬関手、$I$ をスタックの充満包含とする。対象の像は v125 の二段構成である。亜群性を仮定しない。adjointHom は $LA\to Z$ と $A\to IZ$ の Hom 圏同値を与える。

単位は unitD、余単位は stackRound の逆。右三角は stackRound の可逆修正を包含で移す。左三角では $L\eta_A$ と $\eta_{ILA}$ の比較が必要になる。両者を包含し $\eta_A$ と前合成した後の比較は単位の擬自然性そのものである。swapAt はこの同型を充満忠実性で戻す。swapNatural は v45.mixedAt の自然性から共通の外側の同型を消去し、忠実性で修正の自然性を得る。leftModification はその逆を余単位の下で合成して得られる。v33 の亜群向け対角計算を必要としない。

生成子と raw 提示については v118 の Whitehead データを具体化した。generatorLegs と rawLegs が、単位・余単位および左右三角修正と v26 の整合データとの一致を示す。これら二つの双圏同値に備わる swallowtail 条件と、反射 $L\dashv I$ に対して今回明示した可逆三角修正とは区別する。

## 重み付き双余極限

allWeightsIff は図式 $D$ を固定する。全ての指定宇宙の Cat 値重みについて双余極限が存在することと、神経に対する単位を備えた余連続な擬関手が存在し、単位から得る各 Hom 比較が圏同値となることが同値。順方向は v53 の extension、逆方向は各重みで単位を評価する。

reflectionPreserves が反射の余連続性を、generatorWeights が反射した米田生成子の全重みと許容性を与える。weightedImage、transportWeights は余連続な後合成に関する存在の移送。extendsToStacks は許容性と全重みを仮定する。任意の標的での無条件な存在は主張しない。

局所同値な擬関手に沿う保存について、像上のテストは v49.localTestIff で自動的に移る。preserveIffOutside では像に文字通り含まれない対象での残りの Hom 比較を必要十分条件とした。reflectWeights は保存先の普遍性から元の普遍性を反映する。

## 履歴

observedKernel は二段の単位による射の一致を、恒等脚での等化篩が切片サイトを被覆する条件に帰着する。第二段は充満忠実なのでこの判定には第一段の核のみが残る。orderVisible は二つの自己射の合成順を判定する。historyKernel は修正の一致を全対象・全局所対象での同じ条件に還元する。空被覆を除外しない。prestackDetects は入力が前スタックなら成分射の可逆性を反映する。一般の修正については irreversible が標的の単位との合成による判定を与える。

## 交換証拠

Redex は一箇所の交換と、上下左右の一方だけにこの交換を挿入する規則からなる。Serial はそれを逐次適用した列の存在を表す。六射の同時合成を一方ずつに分ける serialize と、各一歩から六射を組み立てる serialRealized により

$$
\mathrm{Nonempty}(\mathrm{Six}(s,t))\iff
\mathrm{Serial}(\mathrm{forks}(t)\mathbin{\dot-}\mathrm{forks}(s),s,t).
$$

差は自然数の切り捨て減算。stepCriterion は最後の一歩を除くと目標の forks が真に減ることを使う。差の数値だけを十分条件とはしない。探索を実行する決定手続は含めていない。

Seven は同じ境界を持つ六射の間の証拠型。結合の右寄せ、縦・文脈の各合成から逐次合成へ向けた交換、および合成規則を持つ。rankSix は逐次合成で $2a+b+3$、縦と文脈では $a+b+1$ を用いる。異なる端点を結ぶ七射で順位が真に減る。生成方向は今回の選択であり、逆方向の不存在はこの規則内での定理である。C60 の真正 Five との同一視や新たな商は導入しない。

## 統合後の確認

統合コミット 0591c007a54a6077b929f62b89f17c415135df48 の自動 CI は4件成功。[Lean 検査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51748763999)はコンパイルと公開ルート確認の成功後、キャッシュ保存中にキャンセルされた。後続の c1771770b88179f09bc9c416fb62d6860d4d407d では Qi v7.110 のファイルのみが追加され、v126 が認証済みソースと全文一致することを確認した。同コミットでは [Lean 検査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51749326505)を含む5件が全て成功した。手動の重複実行は行っていない。


## 認証記録

[PR #4071](https://github.com/itakura-hidetoshi/KuuOS/pull/4071) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/0591c007a54a6077b929f62b89f17c415135df48/formal/KUOS/Architecture/DependentOriginationEtaV126.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51746705773) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51748030891) ｜ [受領書](publication.json)

72宣言、40定理。推移的依存の検査は11912件。失敗記録と修復内容は受領書に併記した。
