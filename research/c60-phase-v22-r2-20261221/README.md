# C60五行観測 v22　演算法則から見えない障害の分類

基底は v21 の C60 観測環。大域切断 a,b に対し P(a,b) = ab + ω(a,b) とする。不可視性は指定した法則の誤差が零という意味であり、ω 自体が零であるとは限らない。

## 局所性と二つの分類

OpenLocal は任意の開集合で一致する入力組がそこで同じ出力を持つ条件。pointCriterion は離散基底上でこれが各点での入力値への依存と同値であることを証明する。任意の被覆一つでの互換性からこの仮定を推論しない。

1. v21 の DistLaw は第二引数の加法性。oneSide はこの条件と点ごとの局所性から ω(a,b)=ω(a,1)b を導く。oneSidedClass は P(a,b)=t(a)b という一意表示と t(t(a)b)=t(a)t(b) の関係を示す。fiberClass は各点 p の関数 fₚ による完全な必要十分条件を与える。P(a,b)(p)=fₚ(a(p))b(p) であり、fₚ(fₚ(x)y)=fₚ(x)fₚ(y)。fₚ(x) は定数切断 x と 1 の積を p で読めば一意に復元できる。
2. FirstDist は第一引数の加法性。diagonal と fullClass により局所性と左右分配律を満たす障害は、ちょうど ω(a,b)=kab。k は大域切断 ω(1,1) であり、全点で共通のスカラーとは限らない。scaledLaws と forcedAssoc により結合律は自動的に成立する。証明の核は加法写像 ZMod 5 → ZMod 5 が 1 の像で決まること。

## 検出と限界

unitTest は局所性と左右分配律の下で P(1,1)=1 と ω=0 の同値を示す。scaledRestriction は係数表示が制限と可換であることを示す。chartClass と probeClass は v20 の観測判定を係数 k に適用し、任意のゲージの12五角形と DO 物理プローブで候補係数の正しさを判定する。

nonlocalExample は固定点 p で P(a,b)=a(p)b とする。結合律、左右分配律、P(1,1)=1 を満たしながら局所性を破る。generalClass は局所性を外した場合の双加法的な結合積と障害の一意対応。任意の非局所結合代数の同型類の列挙は主張しない。

## 検証の境界

独立の有限検算は python3 enumerate_fibers.py で再現できる。5^5 個の関数のうち片側の条件を満たす29個と両側の条件を満たす5個を fibers.json に収録した。この件数は Python による全探索で、Lean は分類の必要十分条件を証明する。

R1 では Lean コンパイルが成功し、primeAdd の依存公理が propext と Quot.sound のみで完全一致監査が停止した。R2 は自然数代表元を存在証明から選んで同じ命題を証明し、各点での一意復元を追加した。R1 の証明は古典選択を必要としない。監査条件は変更していない。

[検証実行](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50791021871) ・ [候補正本](https://github.com/itakura-hidetoshi/KuuOS/blob/ab4a0299b6508ee4f2320b20d2726555c6c9f08d/formal/KUOS/Architecture/C60PhaseObservationV22.lean)

基底 c1efe4c6bec36d2af3d9557d8d14fad9f8d3241c、候補blob 59ff4e923fcb9c62422dde51257c798384f69054。R1 の定理文19件を維持し2件追加。python3 check.py で検証ZIPと独立認証受領書を照合できる。正本公開は統合後の別実行で確認する。
