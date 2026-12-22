## 二諦 DO v7　代用を伴う一組の状態遷移

v6 の一回の評価を、初期資格、初回読取、必要時の再観測、文脈と降下の検査、両対象の比較、最新権限の再確認という最大6段階でモデル化した。終端は理由別に保持する。処理順は論理的な検査順序であり、Python の各命令の順序を表すものではない。

- decreases、fuelBound、terminates、absorbing が全状態から6段階以内の停止と終端の不変性を示す。atMostOneRefresh は任意の二時点に対して再観測への二度の到達を排除する。再観測なしでは初期対象を保持する。refutationNoRefresh は反証時にこの分岐を導く。
- acceptedIff、anyPrefixSafe、eligibilityIff、safety、staleVeto が任意の時点で資格を得るための制約を与える。初期の限定調査資格または実行資格、読取検証、文脈保持、降下、代用許可、更新後の対象世界での権限と適合性を分離。権限の失効や降下失敗時は実行資格に到達しない。評価の外部効果フラグは常に偽。
- etaRefreshIff と etaSafetyIff は v5 etaRetry と reentryExecutionIff を適用。局所化が亜群、各チャート族非空、両側が全射細分という既存条件を維持し、η 表示での資格到達と元の二つの packetGate・Compatible・Ready・直接依頼等の同値を得る。v1〜v5、DO η v4・v31 を再利用。
- 入出力と読取権限検査、文脈やダイジェストの照合結果は入力。Python 全体、複数依頼の相互作用、外部 I/O の応答時間、発行元の真正性は主張の範囲外。成功・降下失敗・新鮮性喪失の具体例を含む。

現行 formal/ と lean/ に一致する全体カタログ3,052ファイルを検索し、v5の型と仮定を照合。検証は実行系の3,348件と独立の制御条件128通り。Leanファイル1件のみ追加。

R1 の終端・列連結・再試行分岐の証明を、定理文を維持してR2で修復。直接Lean監査29宣言、別ランナーのLean MCP検査17定理、依存閉包5,195件。公理の和集合は propext、Classical.choice、Quot.sound。