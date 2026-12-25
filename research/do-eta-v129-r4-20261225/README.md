# DO η v129 — C60 五行の観測・作用と履歴の復元

板倉英俊（Hidetoshi Itakura）　2026年12月25日 JST

## 何を観測するか

Qi v2.6 の WuxingRelation と v2.7 の WuxingRelationWord をそのまま使用する。各五角形 v ごとに任意の有限語 W(v) を選び、既存の五元巡回作用で局所位相 P(v) を進める。面ごとに語の長さは異なってよい。数学モデルの記号として扱う。

| 関係 | 位相変位 mod 5 | 補助標識 |
|---|---:|---:|
| 相生 generation | 1 | 0 |
| 相剋 control | 2 | 0 |
| 相侮 insult | 3 | 0 |
| 母 mother | 4 | 0 |
| 子 child | 1 | 1 |

- **終点**　programTest は同じ初期配置を基準変換して比較したとき、DO の大域表示が同型であることを各面の総変位の一致に帰着する。空語も許す。
- **途中の全位置**　rawTrace は毎手の切断スタック上の比較を変位列の一致と同値にする。各手で一致した変位だけを使って次の共通始点を更新する。相生と相剋の順序は分離できる。相生と子の一手は分離できない。
- **補助標識**　minimalTag は各手に追加する関係別の符号が相生と子を分離することを単射性の必要十分条件とする。tag は二値を既存の位相標識で表す。exactTrace、recoverProgram により全有限語を識別できる。変位だけから子を推定することはできない。入力時に標識を記録する必要がある。可変長符号の最短性や情報量の最適性は主張しない。

## 局所から大域へ

C60PhaseObservationV1 の chart と v128 の mark を使用。実際の dart が属する五角形を endpoint で選び、glueOn と glueUnique で局所切断の拡張と一意性を示す。これは五角形支持が頂点を分割する場合の構成。任意の重なりのある被覆に無条件で拡張はしない。globalPanels は globalTest を再利用する。frameCocycle、frameAction、displayFrame が局所基準の変更と表示の整合性を与える。基準を大域固定しない。

## 作用と不可逆性

- recordRun は局所状態を更新し、既存の語の末尾に各面の語を追加する。recordRecovery は同じ初期状態・履歴からの結果の一致を補助標識付き観測の一致と同値にする。recordSurjective は状態空間全体への全射性と全語が空であることを同値にする。cycleObstruction では相剋・相侮で位置が戻るが、更新後の履歴を空にはできない。これは記録を保持する状態空間での結果である。
- execute は現在の物理頂点と関係に応じた自己射を時間順に合成する。executeAppend と executeFrame が合成と基準変更を、observedAppend がスタック化の観測との整合性を与える。actionKernel と returnCriterion は既存の局所一致・局所逆の判定を使う。
- factorCriterion は全始点・全有限語で、標識なしの位置履歴の一致が観測後の合成作用の一致を含意するための必要十分条件を与える。全60頂点で相生と子の作用が局所的に一致することである。前スタック性は仮定しない。任意の観測先で記録の非可逆性が保存されるとの主張は含まない。

## 依存関係

Lean の直接 import は DependentOriginationEtaV128 のみ。strict空の基盤・C60 の既存定義に変更を加えず、新しい商も高次射も導入しない。

## 認証記録

[PR #4079](https://github.com/itakura-hidetoshi/KuuOS/pull/4079) ｜ [Lean](https://github.com/itakura-hidetoshi/KuuOS/blob/6ab49434519986b5e167f93ba3a7c26fc409f2a1/formal/KUOS/Architecture/DependentOriginationEtaV129.lean) ｜ [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51767560380) ｜ [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51769051445) ｜ [受領書](publication.json)

52宣言、35定理。推移的依存の検査は13775件。失敗記録と修復内容は受領書に併記した。
