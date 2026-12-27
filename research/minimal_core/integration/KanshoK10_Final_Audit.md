# 観照 K10 検査確定　2026-12-27 JST

[研究成果・適用条件・先行16ジョブの検査記録](KanshoK10_Delay_Pressure.md)（8d4da21d1352d310ff485a41f2174aa79ee68ca5）への追記。先行記録の Five 実行中という状態を更新。検査対象を固定した9実行、18ジョブが成功。各組のWorker ID相違と、Leanの各根の公理一覧の両側一致を確認。K9以降のK10採用分39定理（7+26+6）と今回の追加17定理（9+8）で56定理。実験は別枠。失敗した旧試行・別系統R58は含めない。

|検証対象|検証SHA|実行|定理|
|---|---|---|---:|
|K10 Five r1|e41b1c143a97c6fe974f7cb6e7d6aafa20f10747|[52032702150](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52032702150)|7|
|K10 r2|fa9988d65567674fed37699bcc6e0a699f788a8c|[52033505706](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033505706)|26|
|K10 Site s2|c6eb3f8f5700e80969ac282ca0d585c901dc7a50|[52033449904](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033449904)|6|
|Trial 3|997062536530ab9ee3866e188f534edde1a6caa2|[52033457243](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52033457243)|0|
|Delay d2|615835d09149fd9f3668e3d2ac9a18fafbfdddd7|[52034636947](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034636947)|9|
|Delay replay|dca5d3e841635aeb20b05c2cc2af2cfd7ec9f47c|[52034413432](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034413432)|0|
|Factorial|83189fd02b6856deb05d5f570b1fd3108d1dcaa5|[52034870007](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52034870007)|0|
|Pressure simulation|f10955f35e787b1a7b7aecd43e8563c180044533|[52035041696](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52035041696)|0|
|Pressure p2|de016a0c76f4054936d67e56c93ec8bc3aae0ca7|[52035541797](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52035541797)|8|


Five は固定された192モジュールの構築を経て、7根の宣言依存閉包が237モジュール。各根の公理は許容3種の部分集合。有限ファイバーの符号化定理であり、実行時の最適圧縮器やファイバーの一様有限性は保証しない。strict空・C60の既存定義に変更なし。Governance・統合・本番採用なし。

## Five の検査記録

```json
{
  "title": "K10 Five r1",
  "sha": "e41b1c143a97c6fe974f7cb6e7d6aafa20f10747",
  "r": 52032702150,
  "n": 7,
  "distinct_workers": true,
  "jobs": [
    {
      "id": 160882738915,
      "name": "five (sandbox)",
      "walk": "K5CLOSURE roots=7 declarations=5905 modules=237 project=953 watched=0 GrayGrade=0",
      "declarations": [
        "'Kuu.F112.Physical.k10Admits' depends on axioms: [propext, Quot.sound]",
        "'Kuu.F112.Physical.k10Live' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Lower' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Sharp' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Bits' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Restore' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10NoUniform' depends on axioms: [propext, Classical.choice, Quot.sound]"
      ],
      "digests": []
    },
    {
      "id": 160882739194,
      "name": "five (independent)",
      "walk": "K5CLOSURE roots=7 declarations=5905 modules=237 project=953 watched=0 GrayGrade=0",
      "declarations": [
        "'Kuu.F112.Physical.k10Admits' depends on axioms: [propext, Quot.sound]",
        "'Kuu.F112.Physical.k10Live' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Lower' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Sharp' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Bits' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10Restore' depends on axioms: [propext, Classical.choice, Quot.sound]",
        "'Kuu.F112.Physical.k10NoUniform' depends on axioms: [propext, Classical.choice, Quot.sound]"
      ],
      "digests": []
    }
  ]
}
```
