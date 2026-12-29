# K14 / R65 連続運転記録 2026-12-27 JST

[PR #4190](https://github.com/itakura-hidetoshi/KuuOS/pull/4190) の公開SHAは `6f0fdab985ee64cdb79d7e1828deba78be586652`。候補、テストマージ、公開時のtreeは `3613d3341d0f02f83ffc1a08e93a86e0870fcd3c`。統合前の観測経路3件、Governance 168件が成功。公開後の[監査](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52080591612)は別実行。数値・ジョブIDは [receipt.json](receipt.json) 参照。

### 現行main上の観測専用運転

[検証候補](https://github.com/itakura-hidetoshi/KuuOS/commit/89e229c520218f211ed5575e9a9a0cdedd446cb5) ・ [Sandboxと独立検証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52078474439) ・ [今回のGovernance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52078482513)

各runnerで3シード×2条件×4,096周期。5段階の122,880イベント。現在の185ソースのGit blobとSHA-256を照合。別bootで6件の結果ファイルがcmp一致。実行時間・boot・台帳sealは別途保存。8観測で信念エピソードを更新。学習状態と台帳は全周期継続。SQLiteのcommit前後にSIGKILLを注入し、513件と1,536件の確定地点から再開。各runner12回。古い要求、取消し、予算不足、台帳コピーの改変も拒否。

|学習間隔|通常|二期間固定|可変選択|
|---|---:|---:|---:|
|毎回|9672|9720|9698|
|16回に1回|7618|7670|7735|

分母は各11,240対。同一入力を学習間隔だけ変えて再利用。毎回学習のseed 3211では通常3,287に対し可変3,286。総改善を無条件に一般化しない。直前64周期の利得・損失・未解決数とR40の実測余力から次の選択割合を決定。閾値は設計値。両記憶を更新しているため費用最適性や節電の主張なし。電力量はNO_DATA。CPU総計は各4,096周期22.25〜28.56秒、経過時間22.88〜28.63秒。R65の旧サービス全体とは測定範囲が異なる。

### 独立した旧R65全サービス再現の障害

[既定版](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52077349389)、[Python 3.12.10](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52078070183)、[3.14.3](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/52078884969) の順に2ジョブ中1件、1件、0件成功。失敗4件はCPU_BUDGET。180秒の上限を保持。3.12.10の成功側は通常155.54秒、最適化151.35秒。失敗側180.034683秒は監視停止時の値で、完了に必要な時間は未確定。独立認証は成立せず、旧サービスの昇格・本番配信は保留。今回の統合候補は新規の非作用研究経路、検証workflow、説明文書の3件に限定。

R36およびR64–65の実行資格はHOLD。既存のstrict空、C60、Lean証明と認証判定は変更していない。今回の検証は既存カーネルを共有する別runnerでの観測から計画まで。実作用、ホスト喪失時の復旧、実サービス全依存の認証を含まない。本番有効化なし。
