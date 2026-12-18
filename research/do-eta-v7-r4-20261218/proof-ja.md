# DO η v7　重み付き延長から出る修正の一意な持ち上げ

板倉英俊 / Hidetoshi Itakura · Apache-2.0 · 2026-12-18 JST

## 定理の範囲

$L=\mathcal C[W^{-1}]$、$K=L^{\mathrm{op}}$、$\mathcal D=\mathrm{DO}_2$ とする。v5 と同じく、元の圏と値の小圏の対象・射は共通の宇宙に取る。チャートの添字の宇宙は別に取れる。式の合成順は右から左とする。Lean での二重反対圏の変換を省略して記す。

各表現可能対象が降下するなら、$Y:K\to\mathcal D$ を表現可能スタックの図式、$G:K\to\mathbf{Cat}$ を任意の係数図式とする。$U(X)=\underline X\star G$ を v5 の重み付き延長とし、$V:\mathcal D\to\mathbf{Cat}$ は任意とする。二つの強自然変換 $\alpha,\beta:U\Rightarrow V$ を固定する。このとき制限は全単射

$$
\mathrm{Mod}(\alpha,\beta) \longrightarrow
\mathrm{Mod}(\alpha Y,\beta Y)
$$

を与える。存在と一意性が stackModificationUnique、充満性が stackRestrictionFull、忠実性が v6 の stackRestrictionFaithful である。修正 $m$ の可逆性は一切仮定しない。

さらに $L$ のすべての射が可逆で各対象のチャート族が非空なら、$Y$ を元の圏から出る共変な $\eta$ に替えた同じ結果が etaModificationUnique と etaRestrictionFull である。C60 の対象では、$W$ 上の随伴同値データと physicalCondition から作られる physicalExtension に対し、physicalModificationUnique と physicalRestrictionFull を適用できる。ここでの physicalCondition は、局所化で一致する二つの物理ジグザグに対し、生成2射の評価として得られる比較同型が一意に存在するという v3 の条件である。生成2射自体の一意性は要求しない。v5 の physicalExtensionIff がこの条件と延長可能性を結び付ける。

## 証明

1. 各脚 $p:Yj\to X$ において $\alpha_p:\alpha_XU(p)\cong V(p)\alpha_{Yj}$ と書く。制限後の修正 $m$ が指定する値は
   $$
   a_p=\beta_p^{-1}\circ(V(p)m_j)\circ\alpha_p.
   $$
   legValue_cell は任意の2射 $p\Rightarrow q$ に関する自然性を示す。transportedPre は、2本の脚の合成に沿って修正条件を移送する。これを $Yu$ と $p$ に適用すると、$a_{pYu}$ と $a_p U(Yu)$ が $U$ の合成比較で一致する。ここでも逆にするのは構造同型だけである。

2. $N_X(j)=\mathcal D(Yj,X)$ とし、$E_X:N_X\star G\simeq UX$ を stackExtensionAtNerve、$i_j:Gj\simeq U(Yj)$ を repCoYoneda とする。テンソル点 $(j,p,y)$ には $a_p(i_j y)$ を対応させる。左の生成射の自然性には legValue_cell、右には $a_p$ 自身の自然性を使う。添字を変える交差射は nerveCross により、余米田比較を $U(p)$ で送ったものに一致する。ここでは表現可能対象の恒等射の輸送を残す必要がある。extensionCompAt と extensionLegPre で比較を整理すると、交差射の自然性も $a_p$ の自然性に帰着する。逆交差では交差射の同型だけを消去する。tensorNatural が生成射からすべての射への帰納を与える。

3. 以上で $\alpha_X E_X\Rightarrow\beta_X E_X$ が得られる。$E_X$ との前合成が充満忠実なので $t_X:\alpha_X\Rightarrow\beta_X$ に戻せる。$t_X U(p)=a_p$ は $i_j$ との前合成後に成立し、その忠実性により脚全体で成立する。これが liftOneValue である。

4. $f:X\to Z$ の修正条件を、すべての脚 $p:Yj\to X$ で検査する。$p$ と $fp$ 上で得た条件を cancelLeg に入れ、v6 の legExt と stackLegsCover を適用する。恒等脚の条件 legUnit から入力 $m$ が正確に戻る。一意性は v6 の忠実性による。assembleModification はこの部分を一般の双圏に対して証明する。

5. 元の圏へ戻る場合は、v4.94 の higherLocalizedModificationExtension と表示上の成分公式で $Q$ に沿う修正を持ち上げる。反対圏の射は逆射を使って反転関手の像に持ち上がる。reversalLift と reversalRestrictionFull では $Q$ の射上の全射性を要求しない。

## 境界

固定した $U,V$ に対する制限関手の充満忠実性を得た。任意の強自然変換 $UY\Rightarrow VY$ の延長は、本質的全射性という別の条件であり、次の紙上の導出に分けた。一般の自由余完備化、一般の位相でのスタック化、一般の圏で同じ表現可能対象を保った共変化を主張しない。「縁起」との対応は解釈である。
