# 二諦再観測 v2　観測行からηの射を構成する

対象は [v7.11 の _descent_check](https://github.com/itakura-hidetoshi/KuuOS/blob/0d1bf9804defc5e040352b075b3c296543e8edd1/runtime/kuuos_runtime_two_truths_noncollapse_v7_11.py) で被覆と形式を検査し、射影IDで整列した一端点の前後の行族。各行は v7.10 の projection_id、projection_schema_digest、comparison_certificate_digest、invariant_state、local_invariant_digest、normalized_observable_digest の六つの文字列を保持する。行数はちょうど n+2 で n は任意の自然数とする。

## 数学的な構成

局所化圏の各射が同型であり、各対象のチャート族が非空であると仮定する。共通スキーマを固定し、離散圏 Discrete (ULift Row) を値とする定値擬関手を構成する。v4 の repCellExt、repCatIso と isStackOfGroupoid を用いてスタック X にする。任意の元の文脈 c について、v4 の etaEvaluation の逆関手で各行を η(c) から X への射に移す。

* decodeEncode は評価して六項目すべてが元に戻ることを示す。encodeDecode は逆方向の自然同型の成分である。
* arrowIsoIff はこのモデル内の符号化された射が同型である条件を行の完全一致として特徴づける。正規化値が同じでも行は異なりうる。既存の高次射には同一視を追加しない。
* v31 の familyMap で射の族を引き戻し、transportRow は指定された行を復元する。任意の索引写像で行ごとの復元が成り立つ。
* packetEtaIff は v1 の etaGateIff を再利用し、前後両方を具体的な射に移して読み戻した判定と元の packetGate の同値を、全射的な再索引について示す。missingBlocks は再観測側に observed 以外が一つでもあれば通過しないことを示す。

## 検証の適用範囲

Sandbox で Python の実関数を使い、2射影の各行に保留・欠測・利用不可・観測値2種を与え、前後と復元ID一致の有無を組み合わせる。5⁴ × 2 = 1250件の期待値を Lean の実行可能な packetGate で検査する。別ランナーでは Sandbox ZIP、Lean のビルド、依存閉包、公理、定理を検査する。ηの射の構成は数学上の非計算的な構成であり、Python 内で圏論的な対象を実行するものではない。

未証明の範囲は JSON デコード・被覆の検査と整列、ハッシュ計算、複数端点の代用許可、I/O、異なるスキーマ間の非自明な移送。再構成関数の単射性は仮定しない。

## 再利用と監査

正本 0d1bf9804defc5e040352b075b3c296543e8edd1 の全体カタログ 17519969176 で reobserv、etaEvaluation、repExtension、discreteStack、readout、repCatIso、identityChart、packetArrow、packetGate 等を検索。GK5・F112 にある固有の読出し構造を前提に追加せず、DO η v4、v31、二諦再観測 v1 の型と仮定を照合した。v1の局所記法と型推論の修復履歴を踏まえ、型を明示した。検索結果は新規性の認証を意味しない。