# DO η v9 に向けた紙上導出　点ごとの左擬 Kan 拡張と余極限保存

以下は v8 R2 候補の型を参照した研究案である。新しい主張は Lean 未検証。合成は右から左に書く。

## 1　単位を指定した普遍性

$L=\mathcal C[W^{-1}]$、$K=L^{\mathrm{op}}$、$\mathcal D=\mathrm{DO}_2$ とする。まず v5 と同じ宇宙で、$\mathcal C$ の対象・射と値圏の対象・射を $u$ に置く。チャートの添字の宇宙は別に取れる。$K$ は局所離散双圏とし、二重反対圏の移送は `indexedDiagram` を使う。表現可能対象の降下を仮定し、$Y:K\to\mathcal D$ を `stackYoneda` とする。

$G:K\to\mathbf{Cat}_u$ に対して $U_G(X)=\underline X\star G$ は `stackExtension`、$I:G\Rightarrow U_GY$ は `coYonedaStrong` である。$\underline X$ はスタック条件の証明を忘れた重みを表す。目標の関手は

$$
 \mathrm{Ps}(\mathcal D,\mathbf{Cat}_u)(U_G,V)
 \longrightarrow \mathrm{Ps}(K,\mathbf{Cat}_u)(G,VY),
 \qquad a\longmapsto (aY)I .
$$

v8 の `stackRestrictionEquivalence` の後に、$I$ との前合成を置く。$I$ は v5 の `coYonedaStrong_isEquivalence` と v5.34 の `pointwiseComparisonToCoherentEquivalence` から、v4 の `stackNerveEquivalence` と同様に随伴同値へ束ねられる。v6 の `densityPre` が後半の圏同値を与える。Lean ではこの合成の順関手が上式であることと、$V$ の後合成および修正に対する整合性を確認する。

## 2　各点で同じ単位から出る錐を確かめる

$N_X=\mathcal D(Y-,X)$ とする。v8 の `legCone` に $V=U_G$、$b=I$ を入れて

$$
 \lambda_X:N_X\Rightarrow\mathbf{Cat}_u(G-,U_GX),
 \qquad p:Yj\to X\longmapsto U_G(p) I_j
$$

を得る。点ごとの主張は、すべての $B$ で $F\mapsto F\lambda_X$ が次の圏同値を与えることである。

$$
 \mathbf{Cat}_u(U_GX,B)\simeq
 \mathrm{Ps}(K^{\mathrm{op}},\mathbf{Cat}_u)(N_X,\mathbf{Cat}_u(G-,B)).
$$

最初に $T_X=\mathrm{realize}(\lambda_X)$ と v5 の $E_X=\mathrm{stackExtensionAtNerve}(X)$ の順関手との自然同型を作る。両者は $(j,p,y)$ を $U_G(p)I_j(y)$ へ送る。v7 の `tensorNatural` に恒等成分を入れる。脚の2射と $G(j)$ の射ではそれぞれ $U_G$ の2射作用と $I_j$ の射作用を展開する。$u:i\to j$ の交差では

$$
 U_G(pYu) I_i \longrightarrow U_G(p) U_G(Yu) I_i
 \longrightarrow U_G(p) I_j G(u)
$$

の第一段が `extensionCompAt` で点ごとに恒等となる。第二段は $I$ の自然性同型の逆を使うため、`nerveCross` の向きに一致する。これで $T_X$ 自身が圏同値になる。

$T_X$ との前合成と v5 の `weightEquivalence` を合成する。`restrictPost` と `weightCounitAt` で、その順関手と $F\mapsto F\lambda_X$ の自然同型を取る。$X$ の変化には v8 の `postRealization` と `pushEvaluation`、$B$ の変化には v5 の `weightStrong` と `restrictWeight_post` を使い、単位・合成・2射の比較を確認する。独立に選んだ圏同値だけでは、単位 $I$ から来る錐の普遍性は確定しない。

## 3　密度表示を保つ擬関手を取り出す

v6 の `densityAction_isEquivalence` は恒等錐による $X\simeq N_X\star Y$ を与える。重みを $\underline X$ に替えるなら `densityCone` と `densityEquivalence` を使う。前節で $I$ を外すには、$I$ との前合成が Hom 図式の同値を誘導することを使う。したがって $U_G$ はこの密度表示を保つ。

逆に $V$ が全 $X$ の密度表示を保つとする。$G=VY$ と置き、$I$ の擬逆を v8 の `extendStrong` に入れて $a:U_{VY}\Rightarrow V$ を得る。`onNerve` と $I^{-1}I\cong 1$ により、$a_X E_X$ を $p\mapsto V(p)$ の実現と同定する。この実現が圏同値であることは前節の比較を逆に使い、v5 の `detectEquivalence` を実現との前合成関手に適用すればよい。従って各 $a_X$ が圏同値になる。

ここで必要なのは、双圏 $\mathcal D$ 上の成分同値を強自然変換の同値へ束ねる補題である。v5.34 は局所離散な始域用なので、一般の2射に関する整合性を含めた逆変換を別途用意する。これができれば、密度表示を保つ擬関手の充満部分双圏について、$Y$ への制限の局所同値は v8 の移送で、対象の本質的全射性は $I$ で得られる。

## 4　すべての小さい重み付き双余極限を保つ条件

$H_G(B)=\mathbf{Cat}_u(G-,B)$ を v5 の `homDiagram` とする。全 $B$ で $H_G(B)$ がスタックなら、`weightEquivalence` と `unwrapStackHom` により

$$
 \mathbf{Cat}_u(U_GX,B)\simeq\mathcal D(X,H_G(B)).
$$

`restrictWeight`、`restrictPost` とそれらの整合則で両変数の擬自然性を束ねる。保存の証明には、既存の錐 $M\simeq P\star D$ に対し

$$
 \mathbf{Cat}_u(U_G M,B)
 \simeq \mathcal D(M,H_G B)
 \simeq \mathrm{Ps}(P,\mathcal D(D-,H_G B))
 \simeq \mathrm{Ps}(P,\mathbf{Cat}_u(U_GD-,B))
$$

を使う。ここで $\mathrm{Ps}(P,-)$ は重みと同じ始域上の強自然変換・修正の圏である。合成が元の錐を $U_G$ で送った錐への制限に一致することを示す。

逆向きの候補もある。被覆篩 $S\subseteq K(-,j)$ を離散圏値の重みと見る。スタック条件を $Z(j)\simeq\mathrm{Ps}(S,\underline Z)$ と書ければ、米田評価と合わせて標準錐 $S\star Y\simeq Yj$ が得られる。この錐をすべて保つと、$I$ を通して $H_G(B)(j)\simeq\mathrm{Ps}(S,H_G(B))$ が従う。必要な新補題は、Lean の `IsStack` の降下データ圏と篩上の強自然変換圏の同値、および両方の制限関手の一致である。

## 5　自由余完備化を述べられる範囲

- 位相が $\bot$ なら v4 の `isStackBot` で全 $H_G(B)$ がスタックとなる。特に $L$ が亜群でチャート族が各点で非空なら `generatedTopologyBotIffNonempty` が使える。第3・4節から $\mathrm{Ps}_{\mathrm{cocont}}(\mathcal D,\mathbf{Cat}_u)\simeq\mathrm{Ps}(K,\mathbf{Cat}_u)$ という双圏同値を目指せる。逆方向には、余極限を保つ擬関手が密度表示も保つことを使う。
- 保存と存在は別に証明する。$\bot$ で小さい通常圏 $J$ を添字とする図式 $D$ と重み $P:J^{\mathrm{op}}\to\mathbf{Cat}_u$ なら、各 $k$ で `tensor (D(-)(k)) P` を作り、`tensorLeft P` で $k$ 方向に束ねる案がある。変数交換には関手圏のカリー化と交差同型の逆を使う。各点の普遍性を全体の錐へ束ねる証明が要る。一般の小双圏を添字とする存在は v5 の局所離散なテンソル構成の範囲外である。
- 元の圏の $\eta$ へ戻す場合、対象側は v5 の `extensionCriterion` による局所化可能な系に限定する。C60 では `physicalExtensionIff` を使う。$\eta$ に沿う大域の比較には v8 の `etaRestrictionEquivalence` が使える。$\mathcal C^{\mathrm{op}}$ 上の点ごとの式まで主張するには、反対圏側の局所化による錐圏の同値も確認する。
- 一般位相では表現可能対象の降下だけから全図式の保存性は出ない。篩の条件、スタック化、スタック化による余極限の構成が残る。一般の標的双圏 $\mathcal E$ には、Hom 圏のサイズ、必要な重み付き双余極限の存在、$\mathcal E(G-,B)$ の降下、および選んだ普遍錐の整合性が要る。ここで直接再利用できるテンソルと延長は $\mathbf{Cat}_u$ 値である。
