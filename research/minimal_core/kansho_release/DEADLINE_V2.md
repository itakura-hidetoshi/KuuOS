# 観照　合流前の観測軸生成と局所保存

2027-01-01 JST。中枢核の隔離観測経路。実行権限、本番設定、strict空、C60 の定義に変更なし。

## 利用条件

[Deadline.prepare](deadline.py) に、文脈ごとに一意なキー、同じ次操作の候補列、読取専用の再観測関数を渡す。候補ごとに既存の観測値、合流後に得る状態、保存したい判断、現在読める語集合を与える。判断や行番号を観測軸に入れない。判断は保護対象の対の選別と復号表に使う。同じ観測値と同じ次状態を持ちながら判断が違う対だけが対象となる。

既存の LanguageSession が中枢核の unknown 要求を一回だけ再観測する。確認できた対について語の射影と入れ子の個数閾値を生成し、旧言語を保持する。protect に同一モデルの既存軸を渡すと、現在の候補でその軸が区別できる全対を残し、識別対数を最大化した後にビット数を最小化する。探索は生成済みの最大24軸から4軸以内。候補生成自体は貪欲法で、可能な全言語での最小性は主張しない。

更新前に plan.capture(view, words) を呼ぶ。戻り値が None なら当該観測値での保存を保留する。別の観測値の計画は使える。成功した場合は返された scope, view, bits を保持し、同じ計画の plan.recover(Record(scope, view, successor, bits)) で復元する。ビット費用は追加の真偽値のみ。識別子、既存観測、辞書、候補別復号表、語集合や探索メモリを含まない。候補が網羅的で、観測・遷移が予測通りであることが前提。未登録状態で既存の符号と衝突する場合の検知は保証しない。

## 数学

[KanshoDeadlineV2](../../../formal/KUOS/Architecture/KanshoDeadlineV2.lean) は先行9定理を全て使用する。deadlineIff は対象対の分離と判断の一意性を同値にする。generateCut と cutComplete は読める自然数に差があれば小さい方の次の値で切れることを示す。synthesisBound は任意の非空残余に正利得がある場合に包摂の停止上界を与える。実装は利得なし、予算不足、欠測で未解決を残す。hiddenNoGo は全入力が等しい場合だけに適用する。safeWindow は分離仮定付き。retryTransport は既存の局所化・被覆の条件下で二諦の再観測制限を移送する。Python 全体の形式検証や一般の縁起の無条件化は含まない。

## 比較

C60 既存6状態×2入力は追加1ビットで12件を復元。語集合には要素の有無を判別できる情報を事前に与え、軸の選択を自動化した。次に既存の C60 派生シミュレータから語を取り、各対が同じ状態へ進むよう制御した。実環境の自然な合流頻度は測っていない。各環境の seed 220 を固定軸の学習に使用。221–225 の各先頭16対で比較した。三環境で各80対。固定の上限は順に2、3、3ビット。直前転用は新しい対を見る前の前回の貪欲軸、他の適応方式は当該対で更新前の再観測を許す。

| 環境 | 固定 | 直前転用 | 等予算貪欲 | 旧識別保護 | 4ビット貪欲 |
|---|---:|---:|---:|---:|---:|
| grid |49|44|58|51|66|
| tree |37|34|41|41|41|
| irregular |33|29|72|71|77|
| 計 |119|107|171|163|184|

等予算貪欲は57対を新たに識別し5対を失った。保護ありは44対増加、喪失0。保護ありで残る77対は欠測6、同じ語集合49、異なる語集合22。後者は予算・選択条件下の未解決。全15ブロックに保留が残った。識別できた163対の両側326件では更新後の復元を確認。直前転用は8増20減で、未知環境への改善は認めない。

[Lean検証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/53114564202) ・ [中枢核試験](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/53114954244) ・ [全行](deadline_v2.json)

```bash
python3 -m unittest research.minimal_core.kansho_release.{test_blind,test_blind_session,test_language,test_deadline}
python3 -m research.minimal_core.kansho_release.deadline_trial | cmp - research/minimal_core/kansho_release/deadline_v2.json
```
