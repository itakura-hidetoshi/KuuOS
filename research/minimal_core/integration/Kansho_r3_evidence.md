# 観照 K1 — セントラルコア研究記録

観照を、既存の局所的な読み取りを再検討し、結果が一意に定まる範囲と反例を記録する操作として試作した。哲学上の観照との一致は主張しない。

## 接続

- 入力 X に根、局所基準、真正Five、障害、権限等を格納したまま、watch は別のリストに Note を積む。frame は任意有限回の後の入力とリストを完全に記述する。読み取りは純関数。実装外の副作用や観察による物理的攪乱は対象外。
- main d5f3247db033bf91ea99921e5fd6f8dbb1d97234 の formal/KUOS/Architecture/TwoTruthsReobservationV3,V5 から Subject〜classify、heldBasis〜retryOnce を名前空間内に抜粋。retryPair が真でも obstructed なら提案しない。mixed は反例。再試行済みフラグの永続化、検証結果の真正性は呼出側の責務。両端を Note に保存する。支配的な理由で他方を消さない。
- Settled は観測に対応する入力が存在し、その全てが同じ値を与えること。R85CT.Actions.Common / mustHold から強制保留。R85CT.descends と WCore（DO V4_49 の既存抜粋）で、与えられた関係が観測の一致をちょうど表す場合だけ既存の因子分解と比較。X に新たな商を導入しない。R85CV.patchIff による局所報告の貼り合わせは被覆と局所正当性が条件。R85CU.hitIff による追加観測の必要十分条件は全競合対の分離。一般のスタック上の η の直接適用、C60 の全入射での貼り合わせは未検証。
- R85CV.revoked で旧版の提案をゲートから除外。R85CV.abstain と secondOrder で反転型自己介入の限界を確認。この処理には実行経路がない。自己予測一般の不可能性は主張しない。
- refineAt は同じ X の上で観測を細かくすると既確定値を保つことを示す。環境や母集団の変化時にこの定理で古い値を流用しない。

## 別実装の有限比較

各端点について基準4種、世界状態3種、担体2種、署名2種。順序付き対、検証、消費フラグの直積。ID は分岐に使わない。文字列のクラスを短縮表記した JS による全列挙。運用データの発生頻度や効果量ではない。

```js
console.log((()=>{
const rows=['stable','held','obstructed','unknown'].flatMap(b=>['observed','held','unknown'].flatMap(w=>[0,1].flatMap(c=>[0,1].map(s=>({b,w,c,s})))))
let counts={},pairs=0
for(const x of rows)for(const y of rows)for(const v of [false,true])for(const spent of [false,true]){
const stable=x.b==='stable'&&y.b==='stable',ob=[x.b,y.b].includes('obstructed')
const r=stable?(x.c!==y.c?'distinct':(x.w!=='observed'||y.w!=='observed'?'unresolved':x.s===y.s?'sameOperation':'differentWorlds')):ob?'obstructed':'held'
const old=v&&!spent&&([x.b,y.b].includes('held')||r==='unresolved'&&[x.w,y.w].includes('held'))
const proposed=old&&(r==='held'||r==='unresolved')
const a=counts[r]??={cases:0,old:0,proposed:0}
a.cases++;a.old+=Number(old);a.proposed+=Number(proposed);pairs++
if(proposed&&(!v||spent||ob||r==='distinct'))throw Error(r)
}
return {pairs,counts}
})())
```

```json
{
  "pairs": 9216,
  "counts": {
    "sameOperation": {
      "cases": 16,
      "old": 0,
      "proposed": 0
    },
    "differentWorlds": {
      "cases": 16,
      "old": 0,
      "proposed": 0
    },
    "distinct": {
      "cases": 288,
      "old": 0,
      "proposed": 0
    },
    "unresolved": {
      "cases": 256,
      "old": 40,
      "proposed": 40
    },
    "held": {
      "cases": 4608,
      "old": 720,
      "proposed": 720
    },
    "obstructed": {
      "cases": 4032,
      "old": 288,
      "proposed": 0
    }
  }
}
```

## 有限履歴

review は同じ観測に対応する列を受け取り、再観測提案の一致を検査する。missingIff と knownIff と reviewSafe は Exact（列の要素であることと観測値が一致することの同値）を仮定。conflictWitness は列の中に反対の値を持つ二入力を返すことを保証し、列挙完全性を必要としない。異なる理由でも提案値は同じ場合があるため Note を破棄しない。次は実際の局所履歴から Exact を構成し、根・版変更時の無効化を検証する。

## 検証履歴

- 事前条件 f42c7e7f410373a4e1944e480f736e909352ff7e
- r1 300a11d600b775570849f326cd11babcbf05d1c5 run 51959441382 成功
- r2 373eb9fd2cdca212d10c5456efb5def53df8a8e2 run 51959591389 失敗。missingIff の空列で逆書き換え失敗。r3 は空列所属から直接矛盾を導出。命題変更なし。
- r3 9766d05275c3b121e6f9b08d480a97afac791bd8 blob 4dcc29b73ffa856d4b6e487cad075b4d7d1567c2 [run 51959758828](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51959758828) Sandbox 160650098423 と independent 160650098137 成功。共通コードの別ジョブ再現。Lean 4.30.0-rc2、Std 及び研究系列の依存を再構築。support の GrayGrade 文字列検査。21定理（先頭2件は抜粋）。公理集合は propext、Classical.choice、Quot.sound の範囲内。
- 両ジョブ inputs SHA256 10ade7e61e6d6457f249e78581079fdd5a3867b3f9f05f919c01b51ab972368a
- 両ジョブ audit SHA256 5127dedeeedecd86a626ad0dc0594290829bd0aed62f686df53ec83b36005824
- 同じ検証SHAの旧R58 run 51959756784 は failure（ジョブなし）。本研究の成功に含めない。研究ブランチのみ。Governance、main統合、本番変更なし。

```
'Kansho.retryIff' depends on axioms: [propext]
'Kansho.retryOnce' depends on axioms: [propext]
'Kansho.proposalIff' depends on axioms: [propext]
'Kansho.spentStops' depends on axioms: [propext]
'Kansho.blockedStops' depends on axioms: [propext]
'Kansho.mixed' depends on axioms: [propext]
'Kansho.frame' depends on axioms: [propext]
'Kansho.unique' does not depend on any axioms
'Kansho.refineAt' does not depend on any axioms
'Kansho.obstructionIff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Kansho.forcedSilence' does not depend on any axioms
'Kansho.settledIff' depends on axioms: [propext, Classical.choice, Quot.sound]
'Kansho.descent' depends on axioms: [propext, Classical.choice, Quot.sound]
'Kansho.sensors' depends on axioms: [propext, Classical.choice, Quot.sound]
'Kansho.stale' depends on axioms: [propext]
'Kansho.selfLimit' depends on axioms: [propext]
'Kansho.patch' depends on axioms: [propext, Classical.choice, Quot.sound]
'Kansho.missingIff' depends on axioms: [propext]
'Kansho.knownIff' depends on axioms: [propext, Quot.sound]
'Kansho.conflictWitness' depends on axioms: [propext]
'Kansho.reviewSafe' depends on axioms: [propext, Quot.sound]
```
