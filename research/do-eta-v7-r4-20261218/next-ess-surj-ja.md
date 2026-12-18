# DO η v8 に向けた紙上証明　強自然変換の延長

以下は Lean 未検証の導出である。v6・v7 の充満忠実性と、ここで別途証明する本質的全射性を分ける。

## 主張と条件

$L=\mathcal C[W^{-1}]$、$K=L^{\mathrm{op}}$、$\mathcal D=\mathrm{DO}_2$ とし、v5 の小さい宇宙と `RepresentablesDescend` を仮定する。$Y:K\to\mathcal D$ は `stackYoneda`、$U(X)=\underline X\star G$ は `stackExtension` である。添字の二重反対圏の移送は `indexedDiagram` を使い、以下ではこれも $G$ と書く。$V:\mathcal D\to\mathbf{Cat}$ は任意とする。合成は右から左に読む。

制限 $R_Y:\mathrm{Ps}(\mathcal D,\mathbf{Cat})(U,V)\to\mathrm{Ps}(K,\mathbf{Cat})(UY,VY)$ が本質的全射であることを示す。具体的には強自然変換 $\gamma:UY\Rightarrow VY$ から $F:U\Rightarrow V$ と可逆修正 $FY\cong\gamma$ を作る。これを v6 の忠実性、v7 の充満性と合わせると、指定した制限関手の圏同値が得られる。

## 1　神経に沿う延長

$I:G\Rightarrow UY$ を v5 の `coYonedaStrong` とし、$b^U=I$、$b^V=\gamma I$ と置く。$P=U,V$ に対し、$u:i\to j$、$p:Yj\to X$ について

$$
 d^P_u:P(Yu)b^P_i\xrightarrow{\sim}b^P_j G(u),\qquad
 \mu^P_{p,q}:P(pq)\xrightarrow{\sim}P(p)P(q)
$$

と書く。$d^P_u$ は強自然性の **逆向き** で、$d^U_u$ が `repInclusionPre` の順方向である。$N_X(i)=\mathcal D(Yi,X)$ を `localizedNerve` とする。

$$
 \lambda^P_X:N_X\Rightarrow\mathbf{Cat}(G-,PX),\qquad
 p\longmapsto P(p)b^P_j,\quad
 \tau\longmapsto P(\tau)b^P_j .
$$

添字に沿う比較は

$$
 \chi^P_{p,u}=(P(p)d^P_u)\circ(\mu^P_{p,Yu}b^P_i):
 P(pYu)b^P_i\longrightarrow P(p)b^P_jG(u).
$$

$\tau$ についての自然性は $\mu$ の自然性と交換則による。単位と合成の条件は $d$ の単位・合成則を代入し、$P$ の単位則と結合則で得る。このとき $Y$ の単位・合成比較は $N_X$ の前合成と $PY$ の両側に現れる。Lean では `localizedIndex` の比較と `stackArrowComp` の引数順、および `indexedDiagram_mapId`、`indexedDiagram_mapComp` の移送を明示する。

$T_X=\mathrm{realize}(\lambda^V_X)$ とし、$E_X:N_X\star G\simeq UX$ は既存の `stackExtensionAtNerve` を使う。$E_X(j,p,y)=U(p)I_j(y)$ で、左の射、右の射、交差に対する作用はそれぞれ $U(\tau)I_j$、$U(p)I_j(k)$、$\chi^U_{p,u}$ である。交差には v7 の `nerveCross` と `extensionCompAt` を使う。$U$ 側の錐を改めて束ねる必要はない。

$F_X=T_X E_X^{-1}$ と置く。$F_X E_X\cong T_X$ は同値の単位の逆を $T_X$ で送ったものなので、次の比較が得られる。

$$
 c_p:F_X U(p)I_j\xrightarrow{\sim} V(p)b^V_j,\qquad
 (c_p G(u))\circ F_X\chi^U_{p,u}=\chi^V_{p,u}\circ c_{pYu}.
$$

後式は交差に対する自然性である。$c_p$ は脚の任意の2射についても自然である。

## 2　大域の強自然性

$f:X\to Z$ に対し $\theta_f:F_Z U(f)\Rightarrow V(f)F_X$ を次の条件で定める。

$$
 \theta_f U(p)I_j=
 (V(f)c_p)^{-1}\circ(\mu^V_{f,p}b^V_j)\circ c_{fp}
 \circ F_Z(\mu^U_{f,p}I_j)^{-1}.
$$

右辺は $N_X\star G$ 上の自然同型を与える。左右の生成射には $c$ と $\mu$ の自然性を使う。交差については結合子 $a:f(pYu)\to(fp)Yu$ を入れると

$$
 (P(f)\chi^P_{p,u})\circ(\mu^P_{f,pYu} b^P_i)
 =
 (\mu^P_{f,p} b^P_j G(u))\circ\chi^P_{fp,u}\circ(P(a)b^P_i).
$$

これは $\chi$ を展開した $P$ の結合則と交換則である。この式を $U,V$ それぞれに使うと、$c_{fp}$ の交差条件および $a$ に関する $c$ の自然性で所要の正方形が閉じる。v7 の `tensorNatural` と点ごとの可逆性で束ね、$E_X$ との前合成の充満忠実性で一意に $\theta_f$ を得る。

$\theta$ の2射自然性、単位、合成も $E_X$ との前合成後に判定できる。2射 $s:f\Rightarrow g$ では $s p$ に関する $c$ の自然性を使う。単位では $1_Xp\cong p$ に関する自然性と両擬関手の単位則を使う。合成では中間の $c_{fp}$ と逆が消え、$g(fp)\cong(gf)p$ に関する自然性と両擬関手の結合則が残る。これで $F$ が得られる。

## 3　制限が入力を復元すること

$e^P_i:P(1_{Yi})\to 1_{P(Yi)}$ を単位比較とし、

$$
 k_i=(e^V_i b^V_i)\circ c_{1_{Yi}}\circ F_{Yi}(e^U_i I_i)^{-1}
 :F_{Yi}I_i\xrightarrow{\sim}\gamma_i I_i
$$

とする。$\theta_{Yu}$ の式に $p=1_{Yi}$ を入れ、$c$ の交差条件に $p=1_{Yj}$ を入れる。$Yu\,1_{Yi}\cong Yu\cong 1_{Yj}\,Yu$ に関する $c$ の自然性と単位則から

$$
 (k_j G(u))\circ F_{Yj}d^U_u
 =d^V_u\circ(V(Yu)k_i)\circ(\theta_{Yu} I_i)
$$

が得られる。各 $I_i$ は `repCoYoneda` により圏同値なので、$k_i$ を一意に $r_i:F_{Yi}\cong\gamma_i$ に持ち上げられる。式に $d^V_u=(\gamma_j d^U_u)\circ(\gamma_u I_i)^{-1}$ を代入し、$d^U_u$ に関する $r_j$ の自然性を用いる。$I_i$ との前合成の忠実性から修正条件

$$
 (V(Yu)r_i)\circ\theta_{Yu}=\gamma_u\circ (r_j U(Yu))
$$

が従う。ここまでで $R_Y$ の本質的全射性が示される。

## 4　元の圏への移送は別の補題

$L$ が亜群で各チャート族が非空なら `groupoidDescent` が使える。$d:(L^{\mathrm{op}})^{\mathrm{op}}\to K$ を `undoDoubleOpposite ⋙ reverseFunctor hi` とする。$UY,VY$ を $d$ に沿って引き戻した二つの局所化上の系に、v5.08 の `higherLocalizedCanonicalStrongTransExtensionExists` と v4.95 の `higherLocalizedRestrictionHomFunctor_essSurj_of_extensionExists` を適用する。これで $Q$ に沿う制限の本質的全射性が得られる。

$d$ の逆は $x\mapsto\mathrm{op}(\mathrm{op}(x.\mathrm{unop}))$、$u\mapsto\mathrm{op}(\mathrm{op}((u.\mathrm{unop})^{-1}))$ で与えられる。逆の逆と合成比較を用い、$d$ に沿う制限の本質的全射性と制限関手の合成を Lean で照合する。v5 の `pseudoAssocEq`、`ordinaryCompEq` と `unrestrictEta` の型移送を参照する。$Q$ の射上の全射性は要求しない。以上で $R_Y$、$d$ に沿う制限、局所化への表示関手に沿う制限の合成が $R_\eta$ と同型になり、本質的全射性が移る。

以上の追加部分は未形式化である。一般の自由余完備化、余極限を保存する擬関手全体の分類、一般位相でのスタック化はこの主張に含まれない。
