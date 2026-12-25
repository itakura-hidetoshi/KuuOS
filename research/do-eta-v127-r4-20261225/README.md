# DO η v127　非亜群サイトでの双随伴整合性と高次交換の反例

板倉英俊　2026年12月25日 JST

## スタック化の整合性

$K$ は小圏、$J$ はその Grothendieck 位相、値域は同一宇宙の Cat とする。反射の対象と普遍射を v118.Arrows にまとめて証明し、最後に v125.constructed を代入した。$L$ は v118.reflectD、$I$ は v32.inclusion、単位は v118.unitD、余単位は v126.counitFor。v126 の左右三角修正をそのまま使う。

- forwardCell と reverseCell は単位・余単位の擬自然性から独立に作る。forwardPaste と reversePaste は左右三角修正の合成である。arbitrarySwallowtails はこの二対の可逆修正の一致を主張する。生成子側の双圏同値から反射側の整合性を仮定する手順は用いていない。
- v34 の亜群向け対角計算の代わりに swapImage と swapInverse を用いた。逆向きは単位との前合成の忠実性で帰着し、単位の合成・恒等・2射自然性および収縮の自然性を使う。
- $T=IL$ の倍化は $\eta T$、積はその擬逆。v36.selfSquare と v37.unitSquare を再利用し、v35〜38 の構成を一般化した。arbitraryMonad は v39.IdempotentPseudomonad のデータを与え、五角形の短経路と長経路、外・中・内の単位整合式を大域修正として比較する。冪等性は同値であり、対象の等号ではない。

## 一般の重み付き双余極限

小圏 $I_0$ を添字とする図式 $D:I_0^{op}\to\mathrm{Stack}(K,J)$ と重み $P:I_0\to\mathrm{Cat}$ に対し、包含後の図式の v16.vertex を二段スタック化したものを頂点とする。v17.assembledCone と単位から得た余錐を、包含の各 Hom 圏同値でスタック内部に戻す。stackRecovery は戻した余錐を再び包含した際の比較同型である。

stackUniversal は v18.actionComposition、v49.stackUniversalIff、v125 の普遍射を用いる。allStackWeights によって各図式に v53.HasWeights を与え、stackNerveLeft は対応する余連続拡張を与える。ここでの添字は小圏の局所離散双圏である。任意の大きさの添字双圏や外部標的の全重みを量化しない。

## 非可逆性の分類

入力 $F$ の前スタック性を仮定しない。各ファイバーの射 $m:A\to B$ の像が可逆となる必要十分条件を localReturn とした。ある被覆篩の全ての脚で、引き戻した $m$ に対し元のファイバーで逆向き射 $r$ が存在し、左右の合成が各恒等射に局所一致することを要求する。局所一致は v126.localAgreement で判定し、脚上で直ちに等号となることは要求しない。

必要性には v125.localLift を逆射に適用する。十分性には第一段の Hom の分離性と射の降下を用いる。第二段は充満忠実である。もともと可逆な射は関手性で可逆のまま、非可逆な射は localReturn が成立するときに限り可逆になる。空篩が被覆なら条件は空虚に成り立つ。

## 有向6射の探索

cuts は順次合成の分解を取り出し、moves は交換一回の全ての適用箇所を列挙する。movesSound と movesComplete は v126.Redex との両方向の対応を示す。frontier は自然数による再帰で、指定回数ちょうどの全到達先を列挙する。入力の木は有限で、必要な回数は forks の差の自然数減算で固定される。列挙は構造再帰で停止する。最終的な Bool 判定 searchSix は該当する Five 型の DecidableEq を引数とする。任意の基礎データで等価性判定器を自動生成する主張は含まない。

## 有向7射の非合流と有向8射

順次合成を $;$、縦合成を $V$ と書く。$k,r$ を6射の単位とする。始点 $V((k;k);k,r;r)$ から次の二方向を取れる。

1. 交換を先に使うと $V(k;k,r);V(k,r)$ となる。順位は12で、quiet によりここから到達できるのは同じ端点だけである。
2. 左の結合順を先に変えると $V(k;(k;k),r;r)$ となる。順位は10で、v126.sevenOrder により順位12の端点には到達できない。

したがって、現行の生成規則は局所合流しない。これは二つの基本操作の重なりによる反例である。単位の合成木を消去する商を導入していない。

独立した二箇所の変更には separateJoin が共通到達点を与える。Eight は平行な7射の間で結合順を右寄せし、独立した二通りの逐次実行を同時実行へ比較する。pathJoin はこの二つの8射と逆向きの障害を与える。端点が異なる非合流例をこの8射で同一視することはできない。


## 認証記録

[PR #4075](https://github.com/itakura-hidetoshi/KuuOS/pull/4075) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/96ac0d51df5681d557b36e886f402af63b0a03bf/formal/KUOS/Architecture/DependentOriginationEtaV127.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51753475568) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51755967683) ｜ [受領書](publication.json)

154宣言、64定理。推移的依存の検査は11238件。失敗記録と修復内容は受領書に併記した。
