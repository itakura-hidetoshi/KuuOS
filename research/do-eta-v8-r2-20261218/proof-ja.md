# DO η v8　強自然変換の延長と制限関手の圏同値

板倉英俊 / Hidetoshi Itakura · Apache-2.0 · 2026年12月18日 JST

## 主張

$L=\mathcal C[W^{-1}]$、$K=L^{\mathrm{op}}$、$\mathcal D=\mathrm{DO}_2$ とする。対象と射、値の小圏に v5 と同じ共通の宇宙を用い、チャート族の添字は別の宇宙を許す。二重反対圏の移送は以下の数式で省いた。合成は右から左に読む。

表現可能対象が降下すると仮定する。$Y:K\to \mathcal D$ は stackYoneda、$G:K\to\mathbf{Cat}$ は係数図式、$U(X)=\underline X\star G$ は stackExtension とする。$V:\mathcal D\to\mathbf{Cat}$ は任意とする。このとき

$$
Y^*:\mathrm{Ps}(\mathcal D,\mathbf{Cat})(U,V)
\simeq
\mathrm{Ps}(K,\mathbf{Cat})(UY,VY).
$$

さらに局所化のすべての射が可逆で各対象のチャート族が非空なら

$$
\eta^*:\mathrm{Ps}(\mathcal D,\mathbf{Cat})(U,V)
\simeq
\mathrm{Ps}(\mathcal C,\mathbf{Cat})(U\eta,V\eta).
$$

左辺・右辺はいずれも強自然変換を対象、修正を射とする圏である。順方向は実際に指定した制限関手である。v6・v7 で修正の制限の全単射は得られている。v8 の新しい課題は、右辺の任意の対象を左辺から可逆修正を介して復元することである。

## 延長の構成

1. **神経上で錐を作る。** 入力を $\gamma:UY\Rightarrow VY$、v5 の余米田変換を $I:G\Rightarrow UY$ とし、$b=\gamma I$ と置く。$N_X(j)=\mathcal D(Yj,X)$ の脚 $p:Yj\to X$ に関手 $V(p)b_j$ を、脚の2射 $\tau$ に $V(\tau)b_j$ を対応させる。添字射 $u:i\to j$ に沿う比較は
   $$
   V(pYu)b_i \longrightarrow V(p)V(Yu)b_i
    \longrightarrow V(p)b_jG(u).
   $$
   最初の矢印は $V$ の合成比較、次は $b$ の強自然性の逆である。legSquare と legConeUnit、legConeComp で自然性、単位、合成を確認し、legCone に束ねる。

2. **各スタックで実現する。** 錐から v5 の realize を使って $T_X:N_X\star G\to VX$ を得る。$E_X:N_X\star G\simeq UX$ を stackExtensionAtNerve とすると、extendedValue は $F_X=T_X E_X^{-1}$ である。同値の単位により $F_XE_X\cong T_X$ を得る。脚 $p$ に沿って評価し、$I_j$ との前合成が充満忠実であることを使うと、脚全体で
   $$
   c_p:F_XU(p)\cong V(p)\gamma_j
   $$
   が得られる。ここまでを onNerve、onLeg と onLeg_app に分けた。

3. **射に沿う比較を作る。** $f:X\to Z$ に対する脚の後合成から $P_f:N_X\star G\to N_Z\star G$ を作る。v6 の densitySquareAt と v5 のテンソル作用が $U(f)E_X\cong E_ZP_f$ を与える。$T_ZP_f\cong V(f)T_X$ は左・右・交差の各生成射で示す。交差の場合は $V$ の合成比較に加え、三つの射の結合子が現れる。これを crossPost で処理する。この二つの同型と onNerve をつなぎ、$E_X$ に沿って戻すと、onArrow が与える同型
   $$
   \theta_f:F_Z U(f)\cong V(f)F_X
   $$
   を得る。

4. **大域の強自然性を示す。** onLeg_cell、onArrow_leg、onLeg_pre は、脚の2射・後合成・前合成それぞれの整合性である。globalStrong では任意の脚で検査した後、v6 の legExt と stackLegsCover により2射自然性・単位律・合成律を示す。これで extendStrong が得られる。脚を選べるという事実だけで大域の整合性を仮定していない。

5. **入力を復元する。** 恒等脚に $c$ を適用し、$U,V$ の単位比較を使って $F_{Yj}\cong\gamma_j$ を得る。一般の脚の後合成と、プローブの変更による前合成をそれぞれ recoveryPost と recoveryPre で比較し、可逆修正 $FY\cong\gamma$ を構成する。これが extendStrongRecovery と stackRestrictionEssSurj の内容である。

6. **元の圏に戻す。** $Q$ に沿う本質的全射性には v5.08 の higherLocalizedCanonicalStrongTransExtensionExists と v4.95 の higherLocalizedRestrictionHomFunctor_essSurj_of_extensionExists を使う。反転関手は逆の逆を取る操作で元に戻る。probeEssSurjCompIff で合成の境界に生じる擬関手の型を移送する。これにより etaRestrictionEssSurj を得る。局所化のすべての射が元の圏の単一の射から来るという仮定は置かない。

## C60 と成立範囲

物理系 $S$、標識上の随伴同値データ $D$、$k:\mathrm{physicalCondition}(S,D)$ に対し、v5 の physicalExtension を使う。局所化の核に入る物理ジグザグ間の比較同型が生成2射の評価として一意に得られるという条件を維持する。physicalRestrictionEquivalence_functor は得られた同値の順方向が physicalEta に沿う制限であることを示す。

この圏同値は指定した重み付き延長から任意の同じ宇宙の Cat 値擬関手への強自然変換を分類する。すべての双圏を値域とする自由余完備化、一般位相でのスタック化、任意の圏での共変化は別の課題である。v4 の二点鎖反例は保持される。「縁起」との対応は数学的命題への解釈である。
