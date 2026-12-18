# 文脈から DO₂ への共変な単位と、その普遍性

**紙上の定理。** 本稿の $\eta$、重み付き双余極限、双圏同値の組み立ては今回の Lean ファイルの外にある。Lean で照合するのは v3 の局所化・降下の判定と C60 への特殊化である。局所化に沿う制限には正本 v2 の Hom 圏同値を使う。

## 1　C60 を含む定理

$\mathcal C$ を小圏、$Q:\mathcal C\to L=\mathcal C[W^{-1}]$ を正本の局所化とする。宇宙 $\mathbb U$ を固定し、$\mathcal C,L,K$、アトラスの各添字集合と各値圏を $\mathbb U$ 小とする。$\mathbf{Cat}$ は $\mathbb U$ 小圏の双圏であり、大きな擬関手双圏は外側の宇宙で扱う。保存を要求する重みは全ての $\mathbb U$ 小の Cat 値重みで、特に $X:K^{op}\to\mathbf{Cat}$ 自身を含む。$A$ は $L$ の精密化アトラスとする。二条件を置く。

1. $L$ は亜群である。
2. 各 $x$ で $A.\mathrm{Index}(x)$ は空でない。

正本の $\mathcal D=\mathrm{DO}_2(W,A)$ はサイト $K=L^{op}$ 上の Cat 値スタックの双圏とする。次の式は共変な単位を与える。$\mathrm{Disc}$ は集合を離散圏にする操作である。

$$
\boxed{
 \eta(c)(t)=\mathrm{Disc}\,L(Qc,t),\qquad
 \eta(f)_t(u)=u\circ (Qf)^{-1}.
}
$$

$t\to t'$ に沿う作用は左からの合成である。$f:c\to c'$ について $u:Qc\to t$ を $Qc'\to t$ に送るために逆射が必要になる。左右の合成は交換し、逆射の合成則が共変性を与える。$W$ の全ての射は同値に送られる。

$\mathcal E$ を次の条件を満たす生の擬関手 $R:\mathcal C\to\mathbf{Cat}$ の充満部分双圏とする。

- $R(w)$ は全ての $w\in W$ で圏同値である。
- 各 $R(w)$ を左随伴として固定した随伴同値の族 $D$ を一組選んだとき、任意の自由経路を基点とする生成 2 閉路の評価が恒等である。

このとき、全ての小さな Cat 重み付き双余極限を保つ擬関手、強自然変換、全ての修正を用いて

$$
\boxed{
\eta^*:\mathrm{Cocont}(\mathcal D,\mathbf{Cat})
  \simeq_{\rm bi} \mathcal E,\qquad U\mapsto U\eta .
}
$$

この式は対象の存在に加え、固定した二つの延長の間で強自然変換と修正の圏が同値になることを含む。復元の一意性は双圏の同値の意味である。

### 証明 1　位相と単位

亜群で空でない篩は同型射を一つ含み、その逆を前合成すると恒等を含む。従って最大篩である。条件2から全ての生成被覆が最大篩を生成し、最大篩だけの位相はすでに Grothendieck 位相なので、$J_A$ はその位相に一致する。最大篩での降下は任意の擬関手で有効である。実際、恒等射での成分を取り出す関手が逆を与え、他の成分との比較は恒等射との重なりから得る。比較の自然性と合成は降下の整合条件である。従って

$$
\mathcal D\simeq_{\rm bi}\mathcal P=\mathrm{Ps}(K^{op},\mathbf{Cat}).
$$

$y:K\to\mathcal P$ を双圏の米田埋め込み、$d:L\to K$ を対象を保ち射を逆にする同型とする。先の式は $ydQ$ である。米田の評価は
$$
\mathcal D(\eta c,X)\simeq X(Qc)
$$
を与える。左辺の $c$ に関する作用は反変である。右辺で対応する作用は $X((Qf)^{-1})$ になる。共変な元の作用の復元には、亜群で逆をもう一度取る。

### 証明 2　双余極限を保つ延長

重み $X:K^{op}\to\mathbf{Cat}$ と図式 $G:K\to\mathbf{Cat}$ について、$X\star G$ を次の Hom 圏の擬自然同値で特徴づける。

$$
\mathbf{Cat}(X\star G,B)\simeq
\mathcal P(X,\mathbf{Cat}(G-,B)).
$$

この重み付き双余極限は小さなデータについて Cat に存在する。具体的には各 $X(k)\times G(k)$ の対象・射から始める。$u:k\to l$ ごとに $(k,X(u)x,p)$ と $(l,x,G(u)p)$ の間に可逆射を入れ、各積圏の関手則、両変数への自然性、恒等と二射合成の整合式を課す。合成の式では $X,G$ の合成比較を両端に入れる。すなわち $u:k\to l,v:l\to m$ について $X(vu)x\to X(u)X(v)x$ で始め、$u,v$ の可逆射を順に使い、$G(v)G(u)p\to G(vu)p$ で終わる合成を $vu$ の可逆射と等置する。恒等の式は同じ両端の単位比較である。この生成圏から $B$ への関手は、カリー化により右辺の強自然変換とまさに同じデータとなり、自然変換は修正と一致する。

$\widehat G(X)=X\star G$ とおく。上の普遍性は両変数の強自然変換・修正にも作用する。比較の合成則は各生成元での合成則による。固定した $G$ についてこの式は $\widehat G$ と $B\mapsto\mathbf{Cat}(G-,B)$ の双随伴を与える。従って $\widehat G$ は小さな重み付き双余極限を保つ。実際、重み付き双余極限から $B$ への Hom にこの式を用い、双余極限の定義で重みの Hom に移し、各成分で上の式を逆に用いれば、像の図式の双余極限の普遍性を得る。

米田の補題を上の式に用いれば $(yk)\star G\simeq Gk$ である。逆方向には $X\simeq X\star y$ を使う。これを証明するには任意の $Z\in\mathcal P$ に対し
$$
\mathcal P(X,Z)\simeq\mathcal P(X,\mathcal P(y-,Z))
$$
を米田の評価から取ればよい。右辺は求める双余極限の定義そのものである。従って双余極限を保つ $U$ には標準比較
$$
X\star(Uy)\longrightarrow U(X)
$$
があり、全ての $X$ で同値となる。

これらの比較は擬自然である。$X$ の変換には重みの前合成、$U$ の変換には普遍錐への変換の各成分を使う。具体的には $x\in X(k)$ が与える米田射 $\widehat x:yk\to X$ の像 $U(\widehat x)$ が比較の錐である。$U\Rightarrow V$ の自然性正方形を各 $\widehat x$ 上で取れば錐の間の可逆な比較となり、$\widehat x$ 間の射では 2 射自然性が整合性を与える。恒等・合成と修正に関する等式は錐への制限の充満忠実性から従う。従って二つの比較で制限 $y^*$ と延長 $G\mapsto\widehat G$ が互いに擬逆となる。

### 証明 3　生成ホロノミーとの接続

$d$ は同型なので $d^*$ は双同値である。$Q^*$ は v2 の `stackRestrictionEquivalence` によって各 Hom 圏の同値を与える。v3 の `exactPresentationCriterion` と証明1から対象の本質像は $\mathcal E$ に一致する。実際の強自然比較が各成分で同値なら、正本 v5.34 で逆の比較と可逆修正が得られる。これで $Q^*d^*y^*=\eta^*$ の主張が従う。

構成を明記すると、$R$ の代表経路による持ち上げを $P_D$ として
$$
U_R(X)=X\star(P_D d^{-1}),\qquad U_R(\eta c)\simeq P_D(Qc)\simeq R(c).
$$
逆に、こうした延長があれば $U_R y d$ 自体が局所化後の持ち上げとなるので v3 の必要性が働く。随伴同値を替えても判定は変わらない。

## 2　C60 の検証済み部分との接続

F112 の $\mathcal C$ を物理入射圏、$W$ を全ての入射射とする。全ての局所化射は元の射と形式逆射を合成した語で表せるので $L$ は亜群である。v1 の面アトラスを局所化後に送る。すなわち各対象には二つのチャートを残し、辺では二つの隣接面への射の $Q$ 像を、それ以外では恒等を使う。$Q$ はこの構成で対象上全単射なので、この指定は全対象で定まる。両仮定が満たされた。

このとき $\mathcal E$ の第2条件は `physicalKernelCriterion` によって、同じ局所化像をもつ全ての物理ジグザグ対で生成導出の評価が一意となる条件に置き換えられる。各旗の二段経路と対角経路はその具体例である。ここで使う位相は局所化した後のアトラスから生成したものなので、局所化前の位相についての v1 の不可能性定理と両立する。

## 3　一般の位相に戻す条件付き定理

$L$ が亜群という制限を緩め、反同値 $d:L\simeq K=L^{op}$ とその擬逆を指定する。また $\mathcal D$ が $\mathcal P$ の充満部分双圏で、包含 $i$ に左双随伴 $a$ があると仮定する。$a$ はスタック化、$\lambda_X:X\to iaX$ は単位である。この双反射の存在を v3 の結論に含めない。反同値も任意の圏で存在するとは限らない。

$$
\eta=a y d Q:\mathcal C\to\mathcal D
$$

とおく。左辺には小さな Cat 重み付き双余極限を保ち、かつ $Uay d:L\to\mathbf{Cat}$ が $J$ スタックとなる $U:\mathcal D\to\mathbf{Cat}$ をとる。右辺では v3 の三条件を満たす $R$ に、さらに次を課す。

$$
\forall X\in\mathcal P,\quad
\widehat G(\lambda_X)\ \text{が圏同値},\qquad
G=P_D d^{-1},\quad \widehat G(X)=X\star G .
$$

このとき $\eta^*$ は指定した両側の充満部分双圏の双同値である。追加条件は、対象が降下を満たすという検査とは別に、延長がスタック化を通れるかを検査する。

**証明。** まず $\mathcal P$ の小さな重み付き双余極限は点ごとに取れる。重み $V:I^{op}\to\mathbf{Cat}$、図式 $T:I\to\mathcal P$ について、各 $k$ で $M(k)=V\star(T(-)(k))$ とする。$I$ が小双圏の場合も、証明2の生成圏には各 2 射 $u\Rightarrow v$ の両側の作用と可逆射の自然性を課せば同じ普遍性が成立する。$K^{op}$ の射には $T$ の作用で普遍錐を送り、$M$ の作用を得る。単位・合成の比較とその整合性は普遍錐への制限が充満忠実であることから従う。各 $M(k)\to Z(k)$ を錐に戻すと、$K^{op}$ の射に対する強自然性同型は錐同士の可逆修正となる。これを $I$ の各対象で読み替えると、$V\Rightarrow\mathcal P(T-,Z)$ の各成分が $K^{op}$ 上の強自然変換となる条件に一致する。二変数の自然性の交換は錐の修正条件であり、2 射も成分ごとに対応する。よって $\mathcal P(M,Z)\simeq\mathrm{Ps}(I^{op},\mathbf{Cat})(V,\mathcal P(T-,Z))$ が得られる。

次に、$\mathcal D$ の双余極限は包含後に $\mathcal P$ で取り $a$ を適用すれば得られる。これは任意のスタックへの Hom に双随伴の同値を適用すれば分かる。

$U\mapsto Ua$ は双余極限を保つ擬関手から、全ての $\lambda_X$ を同値に送る双余極限保存擬関手 $B:\mathcal P\to\mathbf{Cat}$ への双同値である。実際、$a\lambda_X$ は余単位が同値であることと三角形則から同値である。逆方向は $B\mapsto Bi$ で与えられる。重み $V$ と図式 $T$ について
$$
Bi(V\star_{\mathcal D}T)
 \simeq Bia(V\star_{\mathcal P}iT)
 \simeq B(V\star_{\mathcal P}iT)
 \simeq V\star_{\mathbf{Cat}}BiT
$$
なので $Bi$ は必要な双余極限を保つ。比較 $Uai\simeq U$ と $B\simeq Bia$ は余単位と $B\lambda$ で、自然性は双随伴から従う。

次に証明2を適用し、$d$ に沿い制限する。$Uay d$ に課したスタック条件の下で v2 の Hom 圏同値と v3 の本質像の判定が適用できる。どの局所化後の持ち上げを使っても、v5.08 と v5.34 の比較により持ち上げは擬自然同値になる。従って上の追加条件は $P_D$ を用いて検査できる。逆は $U_R=\widehat G i$ で、$U_R\eta\simeq R$ を得る。各段階が充満部分双圏上の双同値であるから主張が従う。第1節では $a=i=1$ とできるので追加条件は自動的である。□

## 4　必要な境界

- 指定した反同値がない場合、米田から直接得る向きは $\mathcal C^{op}\xrightarrow{Q^{op}}L^{op}\xrightarrow{y}\mathcal P$ である。これだけで $\mathcal C\to\mathcal D$ の向きの普遍単位を主張することはできない。
- 例えば一対象一射の圏に空被覆を課すと、降下圏は終圏であり、スタックの値も終圏と同値になる。スタックの双圏は終双圏と双同値である。他方、そこから Cat へ空の双余極限を保つ擬関手は唯一の対象を空圏と同値な圏へ送る必要がある。空圏は終圏と同値にならない。従ってこの例で、単に右辺にスタック条件だけを課す形の普遍性は成り立たない。
- $H$ は正本の生成 2 射とその評価の整合性に具体化した。任意の高次構造を自由に代入する定理までは導いていない。

## 参考資料

- N. Johnson and D. Yau, [2-Dimensional Categories](https://people.math.rochester.edu/faculty/doug/otherpapers/johnson-yau20.pdf), 7.4.1、8.3.12、8.3.16。対象の本質的全射と局所同値による判定、双圏の米田の補題。
- A. S. Corner, [Day convolution for monoidal bicategories](https://etheses.whiterose.ac.uk/id/eprint/16767/1/Alexander_Corner_PhD_Thesis.pdf), §3.2、特に Proposition 3.2.4。重み付き延長と双随伴。第1節では制限との両方向の比較も記した。
- [KuuOS の局所化と高次の比較](https://github.com/itakura-hidetoshi/KuuOS/blob/b150a2d2e9ec61662032dc485940e4d4253bd5f5/formal/KUOS/Architecture/DependentOriginationEtaV2.lean) と [C60 の元の面アトラス](https://github.com/itakura-hidetoshi/KuuOS/blob/b150a2d2e9ec61662032dc485940e4d4253bd5f5/formal/KUOS/Architecture/DependentOriginationEtaV1.lean)。今回の Lean による必要十分条件については同じフォルダの [証明の解説](proof-ja.md) を参照。
