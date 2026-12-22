# 二諦の再観測と DO η の評価

対象は [v7.11 の _descent_check](https://github.com/itakura-hidetoshi/KuuOS/blob/66f3f1b5fb7a7877f45240e1105483e6f8857197/runtime/kuuos_runtime_two_truths_noncollapse_v7_11.py) が再評価する一つの安定申告端点。計画、権限、同じスキーマ、比較証明の識別子、射影IDの一意性、少なくとも二つの射影、各ダイジェストの形式、両時点の行対応は既に検査済みとする。上流は v7.10 の _diagnose_subject と _normalized_carrier_id を用いる。

## 対応

射影IDで整列後の各行を Fin (n+2) の元とし、observed の正規化値を some d、それ以外を none とする。局所表現そのものの一致を要求しない。Python の判定を次の三条件に分ける。

* 以前の observed は再観測でも同じ正規化値を持つ。
* 今回の全行が observed であり、正規化値は互いに等しい。任意の一行から得た値が申告された値と一致する。
* 同じ観測量・スキーマでその値から復元した識別子が申告識別子と一致する。

gateIff と anchorIff はこの判定と実行可能な gate の真偽の同値を与える。uniqueGluing はこのときの正規化値の一意性を与える。noPromotion は欠測、今回の不一致、過去との矛盾から真を排除する。検査失敗を二対象の相違の証明には用いない。refinementIff は全射的再索引による保存と反映を示す。欠落を許す一般の索引変更には拡張しない。

## 既証明の再利用

DO η v4 の etaEvaluation と etaEvaluation_obj、v31 の familyMap により、亜群局所化かつ各チャート族非空のもとで、η(c) からスタック X への射の族をファイバーに移す。etaReadout は移した族の各項が恒等射での評価に等しいことを述べる。etaGateIff はその評価を任意の読出し関数で Option String に写すとき、全射で引き戻した族と元の族で再観測判定が同値であることを示す。履歴は同じ全射で引き戻す。射自体の同一視は行わない。

カタログ 17517138137 の formal と lean の部分木を対象に reobserv、twotruth、descent、familyMap、diagonalEquivalence、projectionchoice、compatiblefamily を検索した。F112・GK5 の幾何学的な降下や合同式に固有の証拠を、正規化済み文字列の比較に仮定していない。v31 の Live は証明で添字づけられた族であり、多射影の添字集合とは区別する。

## 実行照合の範囲

Differential.lean は同一の2射影、各行の前後3状態、復元IDの一致・不一致の計162例。Pythonの実関数で期待値を生成し Lean の #guard と照合する。rebuild は各例で申告値に対するPythonの計算結果を定数として渡す。文字列の復元関数の単射性は仮定しない。

Python言語の意味論、JSON入力検証、ハッシュ計算、入出力、待機時間、全ペアの代用許可、任意の入力からηの射と読出しを構成することは、この定理の範囲外。

162例の実行はSandboxで実施。別ランナーはそのZIPを照合し、Leanの再ビルド、推移依存と公理の再計算、7定理のLean MCP検証を実施した。

## 検証履歴

R1・R2 はキャッシュ生成元と検査対象の HEAD の違いで停止。R3 は両者を区別し、Lean で Option の矛盾消去と局所記法の展開エラーを観測。R4 は cases を用い、η の射とファイバーを明記した。

各宣言で許可公理の部分集合を、全体で三公理の集合との一致を検査。実行関数 gate は公理に依存しない。推移的な定数依存を型と値から列挙し、Gray、GradedThreeCell、F51、F77、PhaseRecon、sorryAx、native_decide を検査した。
