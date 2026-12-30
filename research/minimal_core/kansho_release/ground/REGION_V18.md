# 観照 V18　実更新と開ゲートの不変領域

研究PR #4316 限定。V17 の [証明本文](LIVE_V17.md) と同じ記号を使う。
[Region18.lean](Region18.lean) は Build17 を import する。研究用の実数判定に関する結果であり、有限精度実装には別の検討が要る。

## 実更新への接続

カウンタが0で $b>0,\ a\le c,\ 8b\le7(a+c)$ の状態を ready とする。
このとき $1/2\le p<3/4,\ r\ge8/15$。二値エントロピーを $H$ とする。
$2^{19}<3^{12}$ と $3^{29}<2^{46}$ により
$3/16<d=1-H(1/4)<11/58$。
$H(1/2)=1$ と $H(3/4)>3/4$ を結ぶ弦から $p+H(p)\ge3/2$。
したがって判定値 $p+H(p)-1+rd$ は $3/5$ を超える。

入力1では $a'=22a+2b+3c,\ b'=a+44b+3c,\ c'=a+2b+66c$。
$a'\le c'$、また $7(a'+c')-8b'=153(a+3c)-324b\ge0$。
従って任意の $n$ について $1^n0$ の各入力直前にゲートが開く。最後の0の後に同じ条件が成り立つと仮定していない。

初期状態も、カウンタ0かつ $b>0$ で射影が $D_0$ に入る状態も ready である。
$n=2,\ldots,7$ では全長方形の線形不等式から射影が $D$ に戻る。
実更新の等式、分母の正値、カウンタ、射影像を actualBlock で結ぶ。
realTest は11ビットの終端判定語の最後の入力直前までを扱う。

## 終端での符号

$\log u\le u-1$ と $\log 2\ge1/2$ により $H(p)\ge1-2(2p-1)^2$。
上界には $H(p)\le1$ を使う。下の基準点で $p+11r/58<3/5$、
上の基準点で $p-2(2p-1)^2+3r/16>3/5$。
これで終端の符号を大規模な対数展開なしに決められる。

## 順序保存を微分なしに示す方法（通常数学、Lean未接続）

$W=LK_2K_2K_3$ の第1列を $X$、第3列を $Y$ とする。
$p$ を終点で固定し、正の方向ベクトル $v$ の総量を $m$、確率を $q$、左右重みの比を $r$ とする。
次は $v$ に関して線形な汎関数であり、差ベクトルにも線形に延長する。

$$L_p(v)/m=(q-3/5+rd)\log2-q\log(2p)-(1-q)\log(2(1-p)).$$

任意の正の重み $u$ で $G(u)\le L_p(u)$。これはエントロピーの接線上界であり、
$q=p$ なら等号になる。よって $p=p(u')$ と取れば
$G(u')-G(u)\ge L_p(u'-u)$。長方形の4頂点で正の分母を払い $0.481<p<0.487$ を得る。

* $X$ では $q<0.481$、$q-3/5+11r/58<-0.033$。
  $\log z\ge1-1/z$ から、差し引く対数和は
  $1-q/(2p)-(1-q)/(2(1-p))=(1-2p)(p-q)/(2p(1-p))>0$ 以上である。従って $L_p(X)<0$。
* $10X+3Y$ では $0.483<q<1/2$、$q-3/5+3r/16>0.0049$。
  差し引く対数和は $\log z\le z-1$ から $(1-2q)(1-2p)<0.034\cdot0.038$ 以下。
  よって $L_p(10X+3Y)/m>0.0049/2-0.034\cdot0.038>0.001$。

$\Delta y>0,\Delta y-0.3\Delta x>0$ なら
$W(\Delta x,0,\Delta y)^T=(10\Delta y/3-\Delta x)(-X)+(\Delta y/3)(10X+3Y)$。
両係数とも正で、同次の判定関数が狭義に増加する。規格化後の値の単調性は主張しない。
以上の有理数比較は次の Python コードで再現できる。

~~~python
from fractions import Fraction as F
from itertools import product

def terminal(v):
    for t in '11101101100':
        a,b,c = v
        v = [a,2*b,3*c] if t == '1' else [3*a,2*b,c]
        v = [21*i+sum(v) for i in v]
    a,b,c = v
    return F(a+2*b+3*c,4*sum(v)), F(a+c,sum(v))

for x,y in product([42,85],[99,310]):
    p,r = terminal((x,100,y))
    assert F(481,1000)<p<F(487,1000)
q,r = terminal((1,0,0))
assert q<F(481,1000) and q-F(3,5)+r*F(11,58)<-F(33,1000)
q,r = terminal((10,0,3))
assert F(483,1000)<q<F(1,2) and q-F(3,5)+r*F(3,16)>F(49,10000)
assert F(49,20000)-F(34,1000)*F(38,1000)>F(1,1000)
p,r = terminal((65,100,145))
assert p+r*F(11,58)-F(3,5)<-F(2,1000)
p,r = terminal((65,100,280))
assert p+r*F(3,16)-2*(2*p-1)**2-F(3,5)>F(1,1000)
assert 2**19<3**12 and 3**29<2**46
print("Exact comparisons OK")
~~~

## 形式化の境界

傾き変換の差の式と縮小条件は一般補題。個々の行列の頂点比較を全域の帯域・距離・傾き評価へ接続し、単射・像分離、被覆列、2履歴、実ゲートと同次判定の同値、零点の非共線性をまとめて Build17.Data を構成する作業が残る。
memory は Data を仮定し、任意の有限コード表に対し、どのコードにもある質問で応答が食い違う到達状態を与える。質問はコードごとに異なってよい。
live [] と無限性の無条件 Lean 証明は未完了。

## 検証記録

- 親 dcf70bee9abd132a23e21920eb9ad6268930533d。V17 Governance [成功](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52753954237)。
- [R4 検証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52758999585) d111f83795491abcc200032fa30960bcc3eef7ad。検証枝の .github/workflows/kansho-region18.yml を参照。V17 と同じ固定環境で Build17 の後に Region18 を直接 Lean で検証。
- primary 163294632792、independent 163294633596。両者とも39定理、propext・Classical.choice・Quot.sound、推移依存17,520件、禁止対象0件。Region18.lean SHA-256 7b68e474497b42395271d829f2a85aa6af439af6e5d5acc2b4346917b89c82e0。
- R1 は17定理成功。R2 の弦の符号をR3で修正。R2・R3 の分母消去をR4で修正。R4では186行の予備の ring が不要という警告あり。検証したソースを保持した。Lean MCP 全件検査と研究PRのGovernanceはこの個別検証に含まない。
