## 二諦 DO v8　有限個の対象と行為に対する共有再観測

同じ対象番号は同じ観測結果を参照する。権限・依頼・降下判定は行為ごとに保持。v6 のうち代用を伴う行為を同期的に評価する有限モデルである。

- sharedReadIff、readRealized、readRound、oneSharedRound は、一件以上の有資格な再試行要求と共有再観測の同値を示し、全行為を通じて再観測が生じるのは第2遷移の直後だけと証明する。noReadPreserves は再観測なしで全入力を保存。requesterSnapshot と localAgreement は要求元の行為について、対象識別子の検査で文脈判定が変わらなければ v7 の単独評価と一致することを示す。
- batchTermination は任意の有限件数で全行為が6段階以内に停止し、終端から動かないことを示す。同期段階数の上限であり、計算量や実時間の上限ではない。
- batchSafety と noGrantTransfer は、任意の時点の実行資格に当該行為の初期権限・更新後の権限、文脈と識別子の保持、降下と代用許可を要求。revokedVeto は取消し時の資格を否定。mixedWitness は同じ観測を使う3行為が資格あり・再確認で拒否・初期段階で拒否に分かれる例。
- sharedEtaIff と batchEtaIff は局所化が亜群、各チャート族非空という前提で v7 etaRefreshIff と v5 reentryExecutionIff を再利用。後者では両側の全射細分後の検査で降下・比較・資格を具体化し、元の二つの packetGate・Compatible・Ready・直接依頼等に帰着。
- カタログ3,054ファイルを検索。既存の PlanOS 向け選択権限フラグとは型・対象が異なる。v1〜v5、v7、DO η v4・v31 の推移的依存を検査。外部 I/O、権限発行の真正性、非同期割込み、Python 全体の意味論は対象外。
- 既存の実行系照合3,348件と制御条件128通りに加え、3行為の調査許可・更新後の鮮度の全64通りで Python の再観測回数と各行為の資格を照合。拒否理由の分類には初期の調査許可も使用。R1 の未使用 tactic を R2 で削除し、定理文は維持。

直接 Lean 27宣言、別ランナー Lean MCP 17定理、公理の和集合 propext、Classical.choice、Quot.sound。依存閉包5,355件。