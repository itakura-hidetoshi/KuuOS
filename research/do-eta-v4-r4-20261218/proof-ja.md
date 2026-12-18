# DO η v4　共変な単位と米田評価

板倉英俊 / Hidetoshi Itakura　KuuOS

## 1　何を表現するか

小圏 $C$ に可逆化する射の族 $W$ を指定し、$Q:C\to L=C[W^{-1}]$ を正本の局所化とする。$A$ は $L$ 上の精密化アトラスで、$x$ から $a_i$ への脚 $u_i$ を指定する。位相 $J_A$ はその反対射が $L^{op}$ 上で生成する。正本 v2.9 の $\mathcal D=\mathrm{DO}_2(W,A)$ は $J_A$ に関する Cat 値スタックの充満部分双圏である。射に強自然変換、2射に修正を使う。

ここで $H$ に対応させたデータは、高次降下と正本 v2.68 の生成2射の評価である。「縁起」という対応づけは解釈に属する。

**定理。** $L$ が亜群で、各 $x$ でチャート族が空でないとする。次の共変擬関手と圏同値がある。

$$
\eta:C\longrightarrow\mathcal D,\qquad
\mathcal D(\eta c,X)\simeq X(Qc).
$$

右辺の $X$ は任意のスタックで、その値圏には非可逆射も許す。Lean では $C$ の対象・射の宇宙を $u,v$ とし、表現に使う値圏の対象・射をともに $\max(u,v)$ の宇宙でとる。通常圏の入力は局所離散双圏とする。

## 2　降下の正確な条件

任意の圏 $L$ で

$$
J_A=\bot\quad\Longleftrightarrow\quad
\forall x\;\exists i\;\exists p:a_i\to x,\qquad p\circ u_i=1_x.
$$

実際、最小位相の被覆篩は最大篩だけである。生成篩が最大であることは、恒等射がどれかの脚の反対射を通ることと同値である。これを反対圏から戻すと上式を得る。逆にこの条件があれば最小位相が全ての宣言被覆を含む。生成位相の最小性から等号が従う。ここで必要な戻り射は各対象で一つあればよい。

最大篩は恒等射一つの被覆で検査できる。恒等チャートでの評価は忠実で、任意の成分射が重なりと可換になるので充満でもある。標準の降下関手の後に評価すると擬関手の単位比較により恒等関手と自然同型になる。v3 の `cancelDescentPostcomp` で評価を消せば降下関手が同値となる。

亜群なら脚は全て可逆なので、条件は各添字集合の非空性に等しい。さらに、**全ての** Cat 値擬関手がスタックになるには非空性が必要である。空被覆には空の降下データがある。定値空圏がスタックなら有効降下で空圏の対象を得て矛盾する。この必要性を個別の表現可能擬関手に課してはいない。

対応する宣言は `generatedTopologyBotIffRetract`、`identityChartEquivalence`、`isStackBot`、`allStacksIffNonempty` である。

## 3　なぜ共変になるか

$Y_x(t)=\mathrm{Disc}\,L(x,t)$ とおく。$t\to t'$ には後合成で作用する。表現対象を変える射 $b:y\to x$ は、前合成により $Y_x\to Y_y$ を定める。前合成と後合成は結合律で交換する。離散圏に値を取る表現同士の平行な修正は一致するので、単位・合成の比較を構成すれば整合性が従う。これが `stackYoneda` である。

全ての $Y_x$ がスタックで、関手 $d:L\to L^{op}$ が指定されれば、この段階で $YdQ$ が定義できる。$Q$ が $W$ を同型に送り、同型による前合成が随伴同値になるので $YdQ$ は $W$ を同値に送る。$d$ が反同値であることを構成の前提にはしない。任意の $d$ で元の圏を復元できるとは主張しない。

亜群では $d$ として逆射を使える。$c\xrightarrow f c'$ と $u:Qc\to t$ に対して

$$
\eta(c)(t)=\mathrm{Disc}\,L(Qc,t),\qquad
\eta(f)_t(u)=u\circ (Qf)^{-1}.
$$

$f$ の向きに $\eta(c)\to\eta(c')$ を得る。二つの反変性が打ち消し合う。全ての $f$ について $\eta(f)$ が随伴同値の順射になる。対象、射、随伴同値の計算は `etaObject`、`etaMap`、`etaEquivalence_hom` に対応する。

## 4　評価と復元

評価は強自然変換 $T:Y_x\to X$ を $T_x(1_x)$ に、修正 $m$ を $(m_x)_{1_x}$ に送る。逆関手は $z\in X(x)$ に対して

$$
\widehat z_t(u)=X(u)z,
\qquad \widehat k_t(u)=X(u)k
$$

を返す。強自然性は $X$ の合成比較、整合性は単位律と結合律から従う。評価後の復元 $\widehat{T_x(1_x)}$ と $T$ の比較を作るには、$u= u\circ1_x$ で始め、$T$ の $u$ における自然性同型を $1_x$ で評価する。逆順に復元後の評価をとると $X(1_x)z\cong z$ である。修正にも自然な二つの同型が得られるので、これは Hom 圏の同値である。

`repEquivalence` は任意の値擬関手に対してこれを示し、`unwrapStackHom` は v2 と同じ方法で誘導双圏の二段の包みを外す。結果が `stackEvaluation` と `etaEvaluation` である。特に、二つの表現の間の射は一意な局所化射から同型を除いて得られる。元の圏での射の一意性は要求しない。

## 5　文脈全体の復元

全ての $Y_x$ がスタックになる条件を `RepresentablesDescend` と書く。この節の最初の判定ではこの条件だけを使う。各 $X\in\mathcal D$ に対し

$$
N_X(x)=\mathcal D(Y_x,X),\qquad
N_X(f:x\to y)=(-)\circ Y(f)
$$

とおく。$Y(f):Y_y\to Y_x$ なので $N_X$ は $L$ 上で共変である。双圏の反対を使った `localizedIndex` と Mathlib の `Bicategory.yoneda₀` を合成してこの擬関手を作る。

評価 $N_X\to X$ は文脈に関して強自然である。射 $f$ における正方形を $T:Y_x\to X$ で見ると、左辺は $T_y(f\circ1_x)$ と同型で、右辺は $X(f)T_x(1_x)$ である。$T$ の強自然性がこの比較を与える。恒等と合成については $T$ の整合式に戻し、表現の中の二つの経路を離散性で同定する。$X$ の射や修正の一致は仮定しない。これで `nerveEvaluation` が得られる。各成分が圏同値なので、v3 の `stackOfPointwise` により $N_X$ にも降下が成立する。

$R:C\to\mathbf{Cat}$ に対し、表示可能性を

$$
\exists X\in\mathcal D,\qquad N_X Q\simeq R
$$

と定義する。ここで $\simeq$ の証拠は双方向の強自然変換、各成分の同値、合成を恒等と比較する二つの可逆修正である。各点ごとに別々の $X$ を選ぶことはできない。

**必要十分条件。** この表示可能性は正本の完全な提示（exact presentation）の存在と同値である。実際、表示があればスタック $N_X$ と順方向の比較から提示を作る。提示 $P$ があれば、その台 $X$ に対する評価を $Q$ に沿って制限し、$P$ の比較と合成する。v5.34 が逆の強自然変換と可逆修正を与える。これが `representedIffExact` である。従って v3 の結果を使うと、次の三条件がそろうことと同値になる。

1. $R$ が $W$ の各射を圏同値に送る。
2. その随伴同値を選んで評価したとき、全ての生成2閉路のホロノミーが恒等である。
3. 代表経路から作る特定の持ち上げが $J_A$ で降下する。

`representedCriterion` では持ち上げを別途量化する必要がない。随伴同値の選択の変更については v3 の `flatChoiceIndependent` と `stackLiftIndependent` が適用できる。

亜群・非空の場合には第3条件が自動的に成立する。さらに

$$
(N_X Q)(c)=\mathcal D(\eta c,X),\qquad
(N_X Q)(f)=(-)\circ\eta(f)^{-1}.
$$

$\eta(f)^{-1}$ は選んだ随伴同値の擬逆である。$\eta(f)$ 自身を前合成すると、得られるのは逆向きの $X((Qf)^{-1})$ である。この違いは `etaEvaluationPre`、`etaEquivalence_inv`、`rawNerve_map` で確認できる。`etaRepresentationIffFlat` は $W$ 上の随伴同値を与えた場合の必要十分条件である。

評価は誘導双圏内の随伴同値 $N_X\simeq X$ まで高められる。アトラスの添字も $\max(u,v)$ の宇宙で取る v5.11 の条件の下で、両端をこの随伴同値で移し、v5.11 の制限同値を適用すれば

$$
\mathcal D(X,Y)\simeq\mathrm{Ps}(C,\mathbf{Cat})(N_X Q,N_Y Q)
$$

を得る。これが `nerveHomEquivalence` である。順方向は両端の比較で移した後の制限関手である。

## 6　C60 の経路での判定

$C$ は F112 の物理入射圏、$W=\top$ とする。v3.57 の左右の補完条件には恒等射を使えるので、局所化は亜群である。辺の二つの入射面への脚に $Q$ を施し、頂点と面では恒等チャートを二つとる。これが `localizedFaceAtlas` である。v1 と同じ二面の脚を用いる。局所化してから生成する位相と、v1 の局所化前の位相は区別する。

任意の局所化射 $k:Qc\to Qd$ が前合成により誘導する射を $\bar\eta(k):\eta c\to\eta d$ と書く。前合成には $k^{-1}$ を使う。恒等射で評価し、得られた射を逆にすると $k$ に戻る。`etaHom` と `etaHom_lift` により

$$
\mathcal D(\eta c,\eta d)\simeq\mathrm{Disc}\,L(Qc,Qd),
\qquad
\bar\eta(k)\cong\bar\eta(l)\quad\Longleftrightarrow\quad k=l.
$$

物理ジグザグ $p$ の局所化像を $[p]$ とする。$\eta[p]=\bar\eta([p])$ によって、$[p]=[q]$ は **DO₂ 内に可逆修正 $\eta[p]\cong\eta[q]$ が存在すること** と同値になる。例えば、各旗の二段経路と対角経路は元の記号列では異なり、この意味で像は同型である。これは `physicalFlagImage` である。

$R$ と全入射における随伴同値の族 $D$ を固定する。`physicalRepresentationIff` の結論を展開すると

$$
\begin{aligned}
 &\exists X\in\mathcal D,\quad N_X Q\simeq R\\
 &\quad\Longleftrightarrow\quad
 \forall p,q\text{ 同端点},\quad
 \eta[p]\cong\eta[q]\ \Longrightarrow\ \mathrm{uniquePhysicalComparison}(R,D,p,q).
\end{aligned}
$$

右辺が要求する一意性は、**生成導出を評価して得られる比較同型の一意性** である。導出自身の一意性や全ての自然同型の一意性を要求しない。旗の例だけを検査すれば十分という主張も置いていない。v3 の `physicalWord_surjective` と `physicalKernelCriterion` が全ジグザグに及ぶ根拠である。

## 7　一般化の限界

$C$ が二点鎖 $0<1$、$W=\varnothing$ で恒等チャートだけを使うと、全ての表現がスタックになる。しかし、対象で $Y_{Qc}$ と同値な共変擬関手があれば、$0\to1$ の像と両端の同値から $Y_{Q0}\to Y_{Q1}$ が得られ、米田評価により $Q1\to Q0$ が必要になる。恒等関手を局所化に沿って延長すると $1\to0$ を得て矛盾する。これが `twoPointObstruction` である。この反例は指定した対象式についてのもので、任意の別構成の共変擬関手を排除しない。

今回の主張はスタックによる表示、変換と修正の復元、およびその存在条件である。全ての小さい重み付き双余極限を保つ擬関手を $\eta$ に沿って制限する自由余完備化の普遍性には、重み付き延長とその比較の別の証明が要る。一般のサイトで表現が降下しないときのスタック化の存在もこの Lean ファイルには含めない。
