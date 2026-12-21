# C60の極交換と五行の半直積

板倉英俊 / Hidetoshi Itakura · Apache-2.0

切頂前の二十面体で N と S を交換し、U_i と L_{−i} を交換する。この対合は C60 の各局所 Slot を p ↦ −p に移す。両端を区別した Dart の対合、五角形の周辺辺と横断辺の対応、元の三角形境界の辺所属の同値を検査した。

役割座標を N で −p、S で 3−p、U_i で p+3−i、L_i で p−i と選ぶ。physicalExchange により実際の Dart の移動は役割座標上で Y(x)=3−x に対応する。陰陽はこの対合の解釈である。S(x)=x+1 を相生、S² を相剋として YSY=S⁻¹。D5 は (a,b)(c,d)=(a+(−1)^b c,b xor d) と定義した外部半直積。作用 x ↦ a+Y^b(x) は忠実で、全10元に S^i または S^i Y の標準形がある。五行の一歩がC60グラフ全体の自己同型になるとの主張は含まない。

## 来歴と検査

直接執筆。全体カタログ 17405649842 の宣言名と GitHub 検索を照合。旧 Gray 系の PolarFlip は複素共役と射影を扱い、F112 の strict isotropy 半直積は自由群による別の分裂。今回は QiWuxingNativeC60GaugeV3_4 から実入射と generationPhase, controlPhase を再利用した。検索は新規性の証明ではない。

- 基底 9502bd28002d556c9124ef55bbdddc0c7e16a4b1
- [検証実行](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/50743044652) c3371bd9752b8494b089c871b97478b08f392254
- 検証対象 blob 652ae7b7dc2969bcf5e82886de695acca3cd94ec
- 正式候補 0da04faf8235058a9bcede42cb0f717b9e189b88
- Lean 4.30.0-rc2。別起動の2 runnerで22定理を検査。exchanges と poleTwice は propext, Quot.sound、残る20件はこれらと Classical.choice。両者の olean の SHA-256 は 0b9887b2fd0f9cda0fe9b7f30d30d9ba23e07bc4379f5df7827586692f6208b0。
- Sandbox ZIP 17413141542 sha256 6a5567119b668a7ad4a4a9132776db2c7cde215d4e8b03cffdf416bd5aeba55d
- 独立 ZIP 17412534994 sha256 3b29a2e0298c941c704aa2172e5e32021e4a8269eb37960188457ba5b1c3170a

各ZIPの runner, revisions, lean.log, version, lake-manifest.json とソースを保存。直接 Lean 検査。全ルートの再ビルドや Lean MCP 実行を意味しない。
