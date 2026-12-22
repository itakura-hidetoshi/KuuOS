# 二諦再観測 v4　再観測・代用判定と中道的行為選択

対象は [v7.12 の _authority_record と _assess_action](https://github.com/itakura-hidetoshi/KuuOS/blob/c586b43352154ce6c0d0d7be46e9eae13f2c5a68/runtime/kuuos_runtime_middle_way_action_lifting_v7_12.py) の検査済み入力に対する判定。v3 の代用と v7.12 の単独評価を別々に扱い、代用して行為を評価する場合の合成条件を定義する。Python 実装は変更しない。

## 必要十分条件

* authorityIff は状態 valid、鮮度、認可とリースの両ダイジェストの非空性、行為種別と実効世界の被覆を要求する。明示的なワイルドカードを含む。ダイジェストの真正性までは検証しない。
* candidateIff は明示禁止なし、人手審査不要、証拠充足、有効な権限、世界利用可能、実行適合がすべて成立するときに限り実行候補になることを示す。実行候補には未要求の適格状態も含む。assessment の実行フラグは常に false。
* etaSubstitutionIff と reentryActionIff は、v3 の二対象のη評価と pairReentryIff、v2 の packetEtaIff、v1 の etaGateIff、DO η v31 の familyMap と v4 の etaEvaluation を用いる。局所化圏が亜群、各チャート族が非空で、左右それぞれに全射的再索引があるとき、両側の再観測、代用許可、代用先での実行候補の連言は元の両検査、Compatible、代用先の Ready の連言に同値。
* etaNoTransfer は同じキャリアID・観測済み運用署名を持つ A と B の例で、両側のη再観測と代用許可が成立しても A 専用の権限では B の権限再取得が必要になることを示す。行為の対象世界を指定しない場合に各自の世界を使う。これは判定層での反例であり、合成例の文字列は実際の署名・リースではない。

## 境界

直接要求時の限定調査には有効な権限と調査の許可及び適合性が必要になる。直接要求がない場合、権限状態が absent でも probe_authorized が真で他の条件を満たせば調査候補になり得る。調査候補は実行候補に含まれない。勝義側の保留も単独評価の自動拒否条件には含まれない。この場合のペア代用は禁止される。二つの境界を advisoryProbeBoundary、unstableBasisBoundary と Python の実関数で確認する。

## 監査範囲

全体カタログ 17525094354 で authority、middleway、actionlifting、nontransfer、pairreentry、executioncandidate、probeauthorized を検索し、F112・GK5、ActOS の起動段階と既存の中道意味論、DO η と二諦 v1–v3 の依存元を照合した。実行権限の新規発行や外部効果の存在を仮定しない。

Sandbox の Python 照合は世界条件7種、直接要求有無、権限12種、行為条件6種を掛け合わせた1,008例。13経路と権限、世界利用可否、実行候補、評価の実行フラグを比較した。数値閾値からの適合性計算と必要証拠の集合判定は入力として扱う。JSON解析、証拠の真正性、外部呼出しやPython全体の意味論は証明していない。独立ランナーはSandbox ZIPを照合し、Leanを独立に再ビルド・検査する。

R1 の論理積の結合律、不要なタクティク、レコード更新の構文を修正。R2 の unnecessarySeqFocus 警告を除去。定理の仮定と結論は保持し、警告をエラーにする設定で検査した。