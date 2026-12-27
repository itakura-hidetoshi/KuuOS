# R85CZ 中枢核研究 証拠索引

[研究判断](R85CZ_DECISION.md)・[認証記録](R85CZ_RECEIPT.json)・[真正Fiveの15次認証](R85CZ_F2_RECEIPT.json)。2026-12-27 JST。研究限定。R1 6、D1 4、S1 7、M1 6、F2 1の計24新規定理とF2の2接続定義。T1は38手固定の142233葉をPython二方式で検査。個別検証でありリポジトリ全体の成功を意味しない。

## 真正Fiveの15次

[Lean本文](../integration/R85CZ_five_f1.lean)は既存のF112 FifteenCellPhysicalBridgeとFourteenCellNonabelianPasting、CXのcxOneBitとcxJointを再利用。同一の五段の木から出た二つの14次貼り合わせについて、15次の既存の商で一致しても、自由群履歴の両端に任意の共通語を加えた結果は非一致（czFifteenContext）。この特定の対について商だけの復元は不能、履歴を判別する補助1ビットが存在する（czFifteenBit）。同じ判定器で14次・15次の拡張と保守的充填の可否を復元できることと報告入力の分離が同値（czJoint1415）。各証人の同一視は追加していない。

F1は補助モジュールをプロジェクト外からコンパイルしようとして失敗。F2で既存の補助ソースを検証作業用ルートに複写。証明本文は不変。固定済み依存 8619787f25cc0b83b4b19483877c4aad0c1cf67c を使用。別Workerで推移的依存3258宣言のダイジェスト一致、禁止依存0。S1の置換観測器と15次の自由群履歴の直接対応、物理的な校正信号の取得、任意高次の真正構成は未確定。

[検証CI](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52110034682)。main変更・マージ・本番有効化なし。
