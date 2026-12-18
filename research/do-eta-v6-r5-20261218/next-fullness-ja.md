# 次の補題　テンソル延長から出る修正の充満性

紙上の導出。以下は v6 の機械検証範囲に含めない。

## 使う対象と射

局所化の反対圏を $K$ と書き、$Y:K\to\mathcal D$ を v4 の表現可能スタックの図式とする。各表現可能対象が降下し、v5 の小さい宇宙の条件を満たす場合に限る。$G:K\to\mathbf{Cat}$ と任意の $V:\mathcal D\to\mathbf{Cat}$ を固定する。$U(X)=\underline X\star G$ とし、$i:G\Rightarrow UY$ は v5 の余米田変換とする。以下は通常の右から左の合成記法を使う。

$\alpha,\beta:U\Rightarrow V$ は強自然変換で、$m:\alpha Y\Rightarrow\beta Y$ は任意の修正とする。調べる関手は
$$
  \operatorname{Ps}(\mathcal D,\mathbf{Cat})(U,V)
   \longrightarrow\operatorname{Ps}(K,\mathbf{Cat})(UY,VY).
$$

## 神経を重みにした制限の充満忠実性

$N_X(k)=\mathcal D(Yk,X)$ とする。$B$ への関手 $F:UX\to B$ に
$$
  R_X(F)_k(p)=F\,U(p)\,i_k \qquad(p:Yk\to X)
$$
を対応させる。$p$ の間の2射には $U$ の2射作用を使う。$u:j\to k$ に対する比較は、$U(pY(u))$ の合成比較と $i$ の自然性の合成である。

ここで示したい鍵は、$R_X$ が v5 の重み $\underline X$ の制限関手を $e_X:N_X\to\underline X$ で前合成した関手と自然同型になることである。$p$ と $y\in Gk$ で評価すると両者は
$$
 F(k,p_k(1_k),y)
$$
となる。$p$ の間の修正はテンソルの左の射、$y$ の射は右の射、$F$ の間の自然変換はこの三つ組での評価で一致する。添字 $u$ に対しては、$p$ の自然性同型を恒等で評価して左の射に移し、次いでテンソルの交差射を取る。これは v5 の tensorLeftMap_cross の式であり、恒等射と合成の輸送は v4 の repEvaluationPre と v5 の repInclusionPre の向きを合わせる。特に $i$ の自然性同型は交差射と逆向きで、$U(Yu)i_j\Rightarrow i_kG(u)$ にはその逆を使う。この比較の修正条件が形式化の最初の課題となる。

具体的に $u^{op}:k\to j$ を添字射とし、$r$ を v4 の repArrowTransport の順方向とする。$a=p_k(1_k)$ とおく。上の成分を $F$ で送る前に、前者の比較は、左右の合成子の恒等成分を除くと
$$
 \operatorname{left}(p_j(r),y)
 \mathbin{\gg} \operatorname{left}(p[u^{op}]_{1_k},y)
 \mathbin{\gg} \operatorname{cross}(u^{op},a,y)
$$
となる。ここで $p[u^{op}]$ は $p_j(Yk)(u^{op})\Rightarrow\underline X(u^{op})p_k$ の向きに取る。この式では $\gg$ で左から順に合成する。最初の二項を leftLeg_comp でまとめると、v4 の repEvaluationPre の定義により $\operatorname{left}(e_X[u^{op}]_p,y)$ を得る。これは後者の比較の交差射直前の項である。したがって自然性の検証を、各三つ組でのこの一本の式と $F$ の合成保存に帰着できる。

この比較が得られれば v5 の weightEquivalence と $e_X$ による前合成同値から $R_X$ は圏同値になる。これには一般の重み付き双余極限の保存定理を先に示す必要がない。

## 修正を作る

$\alpha$ の自然性を $\alpha[p]:\alpha_XU(p)\Rightarrow V(p)\alpha_{Yk}$ と書く。次を $R_X(\alpha_X)$ から $R_X(\beta_X)$ への成分とする。
$$
 \theta_{X,p}=(\beta[p]^{-1}i_k)\circ
     (V(p)m_k i_k)\circ(\alpha[p]i_k).
$$
$p$ の間の2射については $\alpha,\beta$ の2射自然性、$pY(u)$ については両変換の合成公理と $m$ の修正条件が、これらが修正をなすことを与える。従って $R_X$ の充満忠実性で一意な $n_X:\alpha_X\Rightarrow\beta_X$ が定まる。

$f:X\to Z$ に対する修正条件を $U(p)i_k$ で検査する。両辺に合成比較を入れると、一方は $\theta_{Z,fp}$ を使う式、他方は $V(f)\theta_{X,p}$ を使う式となる。$\alpha$ と $\beta$ の合成公理で両辺とも $V(fp)m_k i_k$ の同じ移送に一致する。$R_X$ の忠実性により修正条件が従う。$X=Yk,p=1_{Yk}$ では単位公理で $n_{Yk}i_k=m_k i_k$ になる。$i_k$ は圏同値なので $n_{Yk}=m_k$。この構成は $m$ の逆を使わない。一意性は v6 の忠実性でも得られる。

以上の形式化後にも、強自然変換そのものの本質的全射性、および $Y$ から $\eta$ に移すときの局所化と反転の扱いを区別して証明する。
