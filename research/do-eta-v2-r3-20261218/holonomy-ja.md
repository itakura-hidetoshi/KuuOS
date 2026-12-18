# 生成ホロノミーによる局所化とスタック降下の必要十分条件

**証明の状態**　紙上の証明。v2.56、v2.58、v2.68、v5.18、v5.34 の既存 Lean 定義と定理を用いる。以下の必要性、選択独立性、スタック条件との統合は DO η v2 R3 の Lean 検証対象に含めていない。

## 1　定理

$\mathcal C$ を圏、$W$ を指定した射の族、$L=\mathcal C[W^{-1}]$ を正本で用いる通常の局所化、$Q:\mathcal C\to L$ を標準関手とする。反対圏を二度取る標準同値を記号から省く。$R:\mathcal C\to\mathbf{Cat}$ は、源の圏を局所離散双圏と見た擬関手とする。必要な宇宙と選択は正本の設定に合わせる。

まず全ての $w\in W$ で $Rw$ が圏同値だとする。各 $Rw$ を左随伴とする随伴同値のデータ $D$ を任意に一組選ぶ。$E=E_D$ を正本 v2.57 の自由経路評価とする。$E$ は正向きの辺を $Rf$、形式逆辺を指定した右随伴に送る。次の三条件は同値である。

1. ある擬関手 $S:L\to\mathbf{Cat}$ と成分ごとに圏同値な強自然変換 $e:SQ\Rightarrow R$ がある。
2. 任意の経路 $p$ と任意の生成 2 閉路 $\gamma:p\Rightarrow p$ について $E(\gamma)=1_{E(p)}$ である。
3. 同じ端点 $p,q$ を持つ任意の生成 2 射 $\gamma,\delta:p\Rightarrow q$ について $E(\gamma)=E(\delta)$ である。

ここで「閉路」は同じ **経路を始点・終点とする関係式の導出** を指す。元の圏の閉じた 1 次元の道の作用まで恒等にする主張は含まない。条件 1 は `HasHigherLocalizationFactorization`、条件 2 は `GeneratedHolonomyTrivial`、条件 3 は `GeneratedEvaluationPathIndependent` に対応する。

条件 2 が成立したとき、第 4 節の構成で得る代表経路による擬関手を $P_D$ とする。アトラス $A$ の生成位相を $J$ とすれば次も成立する。

$$
\boxed{\quad
\mathrm{ExactLiftabilityCriterion}_{W,A}(R)
\iff
\left\{\begin{array}{l}
R(W)\text{ consists of equivalences},\\
\mathrm{GeneratedHolonomyTrivial}(W,R,D),\\
P_D\text{ is a stack for }J.
\end{array}\right.
\quad}
$$

右辺は上から順に判定する。最初の条件によって $D$ が選べ、二番目によって $P_D$ が構成できる。任意の一組で判定してよい。この表現では未知の持ち上げを右辺で量化しない。ただし全ての生成 2 閉路と全ての被覆にわたる数学的条件であり、有限時間の決定手続きまでは意味しない。

## 2　正本の関係と記法

この文書では関手の合成も自然変換の垂直合成も右から左に書く。$p:X\to Y$ の局所化での像を $[p]$ とする。正本 v2.68 は、恒等辺の消去、合成辺の分解、二方向の逆辺の消去という四種類の生成関係に対し、具体的な 2 射を保持する。その両側に経路を付け、恒等・逆・縦合成を加えたものが生成 2 射である。$[p]=[q]$ なら $p\Rightarrow q$ の生成 2 射が少なくとも一つ存在する。

擬関手 $S$ の構造同型を、この文書では $j_X:1\Rightarrow S(1_X)$ と $c_{b,a}:S(b)S(a)\Rightarrow S(ba)$ と書く。Lean の `mapId` と `mapComp` の逆向きである。$R$ 側は $j^R,c^R$ と記す。従って、上の四つの生成 2 射の評価は順に $(j^R)^{-1}$、$(c^R)^{-1}$、指定された随伴の単位の逆、余単位である。経路を付けるときは関手合成による左右の whiskering を用いる。正本に現れる経路評価の `map_comp` の等式による型輸送は以下では暗黙に行う。

## 3　必要性　持ち上げから閉路の自明性を導く

条件 1 の $S,e$ を固定する。各経路 $p:X\to Y$ に同型

$$
\theta_p:E(p)e_X\Longrightarrow e_Y S([p])
$$

を定め、生成 2 射 $\gamma:p\Rightarrow q$ に対して

$$
\theta_p=\theta_q\,(E(\gamma)e_X)\tag{1}
$$

を示す。$[p]=[q]$ による終域の同一視だけを用いる。

**空経路・正向きの辺・連結。** 空経路では $\theta_{\varnothing_X}=e_X j_X$、正向きの辺では $\theta_f$ を $e$ の自然性同型の逆とする。連結には

$$
\theta_{rp}=(e_Z c_{[r],[p]})(\theta_r S([p]))(E(r)\theta_p)
\quad (p:X\to Y,\ r:Y\to Z)\tag{2}
$$

を使う。一文字ずつ定めた後、任意の切れ目で式 (2) が成立することは長さに関する帰納法で従う。空部分は $S$ の左右の単位則、切れ目を一つ動かす場合は $c_{d,ba}(S(d)c_{b,a})=c_{db,a}(c_{d,b}S(a))$ と自然変換の交換則である。従って括弧の置き方に依存しない。恒等辺と合成辺の関係で (1) はそれぞれ

$$
\theta_{1_X}=(e_X j_X)((j^R_X)^{-1}e_X),\qquad
\theta_{g\circ f}=\theta_{(g,f)}((c^R_{g,f})^{-1}e_X)
$$

となる。これは $e$ の単位・合成の公理である。右辺の $(g,f)$ は長さ 2 の経路を表す。

**逆辺。** $w:X\to Y$、$a=Qw$ と置く。$A=Rw$、$A^*$ を $D$ の指定する右随伴、$B=S(a)$、$B^*=S(a^{-1})$ と書く。$A\dashv A^*$ の単位・余単位を $u_A,v_A$ とする。$B\dashv B^*$ では

$$
u_B=c_{a^{-1},a}^{-1}j_X,\qquad v_B=j_Y^{-1}c_{a,a^{-1}}
$$

とする。$a^{-1}a=1$ と $aa^{-1}=1$ の型輸送を行っている。三角形等式は $S$ の合成則を $(a,a^{-1},a)$、$(a^{-1},a,a^{-1})$ に適用し、左右の単位則で両端を消して得られる。

$t=\theta_w:Ae_X\Rightarrow e_YB$ とし、次の可逆な合成を取る。

$$
m:e_XB^*\xRightarrow{u_A e_XB^*}
A^*Ae_XB^*\xRightarrow{A^*tB^*}
A^*e_YBB^*\xRightarrow{A^*e_Yv_B}A^*e_Y.
$$

形式逆辺の比較を $s=\theta_{w^{-1}}=m^{-1}$ と定める。鍵となる等式は

$$
(sB)(A^*t)(u_A e_X)=e_Xu_B,\qquad
(e_Yv_B)(tB^*)(As)=v_Ae_Y.\tag{3}
$$

第一式は $(mB)(e_Xu_B)$ に定義を代入して確かめる。$u_A$ と $t$ の自然性で $u_B$ を移すと、$(v_B B)(B u_B)=1_B$ で消え、$(A^*t)(u_Ae_X)$ が残る。第二式では $(v_A e_Y)(A m)$ を展開する。$v_A$ の自然性で $v_B$ と $t$ を移すと、$(v_A A)(A u_A)=1_A$ で消え、$(e_Yv_B)(tB^*)$ が残る。それぞれ $s=m^{-1}$ を使えば (3) を得る。

式 (2) と (3) から

$$
\theta_{(w^{-1},w)}=(e_Xj_X)(u_A^{-1}e_X),\qquad
\theta_{(w,w^{-1})}=(e_Yj_Y)(v_Ae_Y)
$$

が従う。これは正本の `Winv₁` と `Winv₂` に対する式 (1) である。単位・余単位を別々の任意の同型として選ぶと、この計算には三角形等式が足りなくなる。

**生成子から全ての 2 射へ。** 式 (1) の成立する導出の後に経路 $r$ を付けると、式 (2) で $[p]=[q]$ を用い、$E(r)$ を (1) に作用させればよい。前に経路 $k$ を付けた場合には、$E(\gamma)$ と $\theta_k$ の自然性正方形により
$(E(\gamma)e_XS([k]))(E(p)\theta_k)=(E(q)\theta_k)(E(\gamma)E(k)e_{\mathrm{src}(k)})$
を使う。従って両側の付加で (1) は保存される。恒等・逆・縦合成については同型の恒等・逆・合成を用いる帰納法で閉じる。

閉路では (1) の $\theta_p$ を消去すると $E(\gamma)e_X=1$ を得る。$e_X$ は圏同値なので、これによる前合成は自然変換に忠実である。よって $E(\gamma)=1$ となる。これで条件 1 から条件 2 が、選択した任意の $D$ について得られた。

## 4　十分性　経路からの復元

条件 2 と 3 は v2.68 の `generatedHolonomyTrivial_iff_evaluationPathIndependent` で証明されている。実際、同じ端点を持つ二つの導出の差は閉路であり、逆に閉路は恒等導出と比較できる。条件 2 から条件 1 への含意は `hasHigherLocalizationFactorization_of_generatedHolonomyTrivial` で証明されている。ここでは次のスタック条件のために構成も明記する。

$[p]=[q]$ なら、条件 3 によって $p$ から $q$ への導出が誘導する自然同型は一意に定まる。これを $d_{p,q}:E(p)\to E(q)$ と書く。恒等・縦合成・左右の経路付加から

$$
d_{p,p}=1,\qquad d_{q,r}d_{p,q}=d_{p,r},\qquad
d_{kp,kq}=E(k)d_{p,q},\qquad d_{pk,qk}=d_{p,q}E(k)
$$

を得る。ここでの一意性は、生成導出の評価の範囲に関するものである。

$L$ の各射 $a$ の代表経路 $r_a$ を選ぶ。$P_D(X)=R(X)$、$P_D(a)=E(r_a)$ として

$$
j^{P_D}_X=d_{\varnothing_X,r_{1_X}},\qquad
c^{P_D}_{b,a}=d_{r_b r_a,r_{ba}}
$$

を取る。三つの射の結合則の両辺はともに $d_{r_c r_b r_a,r_{cba}}$ であり、単位則の両辺は $d_{r_a,r_a}$ に帰着する。$P_D Q\Rightarrow R$ は対象ごとの恒等関手を成分とし、正向き辺 $f$ では $d_{r_{Qf},f}$ を比較に使う。恒等辺と合成辺の生成関係により二つの公理が成立する。従ってこれは所望の持ち上げである。

ここから選択独立性も従う。ある随伴同値の選択で全閉路が自明なら、持ち上げが構成され、第 3 節により他の全ての随伴同値の選択で閉路も自明となる。個々の自然同型や代表経路そのものを等置する必要はない。

## 5　スタック条件の移送

持ち上げ $S,e$ が既にあるとき、第 3 節の比較 $\theta_{r_a}:P_D(a)e_X\to e_Y S(a)$ を用いる。対象ごとには $e_X$ を取り、$S\Rightarrow P_D$ の自然性同型にはこの比較の逆を取る。式 (1) を代表の変更 $r_b r_a\Rightarrow r_{ba}$ に使い、続けて式 (2) を適用すると

$$
\theta_{r_{ba}}(c^{P_D}_{b,a} e_X)=
(e_Z c_{b,a})(\theta_{r_b}S(a))(P_D(b)\theta_{r_a})
$$

を得る。同様に $\theta_{r_{1_X}}(j^{P_D}_X e_X)=e_Xj_X$ である。従ってこれは成分ごとに同値な強自然変換である。この段階で $P_D$ がスタックだとは仮定していない。

以下、成分ごとに同値な強自然変換 $h:S\Rightarrow P$ でスタック条件が移ることを確かめる。任意の被覆篩について、各局所対象 $z_i$ を $h_i z_i$ に送る。共通細分 $Y$ 上での制限と $h$ の交換同型を $\rho_i:h_Y(z_i|_Y)\to (h_i z_i)|_Y$ とすると、貼合比較 $d_{ij}$ は $\rho_j h_Y(d_{ij})\rho_i^{-1}$ に送る。三重の比較の途中では $\rho_j^{-1}\rho_j$ が消え、さらに細分したときの一致は $h$ の合成公理で従う。局所射の互換性も同じ計算で保たれる。

この降下データ間の関手は充満忠実である。実際、各局所射の原像は各 $h_i$ の充満忠実性で一意に決まり、その互換性は各 $h_Y$ の忠実性で反映される。本質的全射を示すには、与えられた各局所対象を同型を除いて $h_i$ で持ち上げ、その同型と $\rho_i$ によって全ての比較を共役し、各 $h_Y$ の充満忠実性で比較と逆を戻す。単位・合成・細分の等式は忠実性で反映される。この議論は全ての共通細分を用いるので、サイト上で特定の引き戻しの存在を要求しない。

大域から降下データへの比較関手と $h$ が作る正方形は $\rho$ によって可逆に可換である。縦の二関手が同値だから、上の比較が同値であることと下の比較が同値であることは同値である。全被覆について適用すればスタック性の同値を得る。

よって、スタックである持ち上げが一つでもあれば $P_D$ はスタックである。逆に $P_D$ がスタックなら第 4 節の持ち上げ自体が証人となる。$W$ 上の同値性は持ち上げの存在からも必要である。実際 $Qw$ は同型、$S(Qw)$ は同値であり、$e$ の自然性同型と $e_X,e_Y$ の同値性を使って $Rw$ も同値になる。第 1 節の必要十分条件が従った。

## 6　DO η との関係

$W$ の可逆化、生成 2 閉路の自明性、代表経路によるスタック条件を順に満たす生の系を集め、射と 2 射を全て残した双圏を $\mathcal E$ とする。上の証明で、これは v5.18 の正確な持ち上げ条件を満たすものと一致する。DO η v2 の `stackRestrictionEquivalence` と合わせると、正本の宇宙をそろえた Cat 値の場合、スタックからの制限は

$$
Q^*:\mathrm{DO}_2(W,A)\simeq_{\mathrm{bi}}\mathcal E
$$

を与える。対象についての十分性は第 4、5 節、必要性は第 3、5 節である。局所同値は R3 の Hom 圏同値であり、制限によって恒等・合成とその整合性が保たれる。成分ごとの同値から擬自然同値への移行には v5.34 の `pointwiseComparisonToCoherentEquivalence` が使える。双同値の判定は Johnson–Yau の [2-Dimensional Categories](https://people.math.rochester.edu/faculty/doug/otherpapers/johnson-yau20.pdf) 定理 7.4.1 による。

v4.01 の反例では $W$ 上の可逆化が成立しても持ち上げは存在しない。従ってこの例で全生成閉路の自明性は成立しない。一方、論証中に補正を許可したり、異なる閉路の作用を商でつぶしたりする操作は一度も用いていない。持ち上げ不能の証明と、特定の補正を行う権限は別の問題である。

**射の向きに関する限界**　$Q$ の終域は局所化された文脈の圏である。$Q^*$ はスタックを生の系に制限する。これだけから、文脈からスタック双圏への任意の提案単位 $\eta$ が全ての標的に対し無制限な普遍性を持つとは結論できない。C60 への適用は別紙の `physicalStackCriterion` を参照されたい。そこでは生成閉路の自明性を C60 の連結性から推定することもしていない。

## 正本の参照点

基準コミット [1c4878ff](https://github.com/itakura-hidetoshi/KuuOS/tree/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS) に固定する。

- [v2.56 随伴同値の選択](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationPointwiseWAdjointEquivalenceV2_56.lean)
- [v2.58 逆辺の二方向の消去](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationQuotientRelationIsoExistenceV2_58.lean)
- [v2.68 生成 2 射と経路独立性](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationGeneratedLocalizationHolonomyV2_68.lean)
- [v2.68 局所化への十分性](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationGeneratedFactorizationV2_68.lean)
- [v4.01 有限反例](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationAdmissibleNonfactorizationV4_01.lean)
- [v5.18 正確な持ち上げ条件](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationExactLiftabilityCriterionV5_18.lean)
- [v5.34 点ごとの同値から両側の比較へ](https://github.com/itakura-hidetoshi/KuuOS/blob/1c4878ffce6d263c6225729b0e277cad58188c80/formal/KUOS/DependentOriginationPointwiseComparisonCoherentEquivalenceV5_34.lean)
