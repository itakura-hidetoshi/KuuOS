# 第二巡 第444回｜帰敬偈01：判断保留そのものの縁起
2027-01-02 19:00 JST。第一巡を終え、空OS自身の設計を問い直す第二巡を開始。対象は冒頭帰敬偈と青目釈の「取是空相而起貪著」。今回は保留理由の情報伝達という一つの系統に絞る。

## 原典
- [CBETA固定 T1564](https://github.com/cbeta-org/xml-p5/blob/1f673e067a67d5fb6e43c7295a76566258dfe65f/T/T30/T30n1564.xml#L143-L166) 1b14–17 L143–146：八不、因縁、善滅諸戲論、帰敬。青目釈1b18–1c07 L147–166：論を作る理由として無因・邪因・断常等の見を批判し、十二因縁と大乗の因縁相を説明。畢竟空を聞き、業報や世諦・第一義諦を疑い、空そのものの相を取って貪著するという問題を指摘する。
- [GRETIL単独根本版](https://gretil.sub.uni-goettingen.de/gretil/corpustei/transformations/html/sa_nAgArjuna-mUlamadhyamakakArikA.htm) は本文L39から1.1で始まり、冒頭帰敬偈は収録されない。この電子版の省略から偈の真贋は決めない。[DSBC 根本版](https://www.dsbcproject.org/public/canon-text/content/931/3060) L99–106 は帰敬偈 maṅgalam を掲載。梵文は不滅・不生、不斷・不常の順（漢訳は不生・不滅、不常・不斷）。縁起 pratītyasamutpāda、戯論寂滅 prapañcopaśama、吉祥 śiva の句を確認。DSBC の表記 ya と他版の yaḥ を無断で同一の逐語版にしない。
- [月称 Prasannapadā](https://gretil.sub.uni-goettingen.de/gretil/corpustei/transformations/html/sa_candrakIrti-prasannapada.htm) PP2 L78–91：八不で修飾された縁起が論の所説内容、戯論の寂滅を特徴とする涅槃が目的とされる。八不を八つの禁止命令に置換しない。27.30の結びが冒頭へ戻ることと照合する。

仮読：空を理由とする保留を無条件に正しい判断として固定するなら、保留が生じた条件そのものが見えなくなる。この問題は空への貪著という青目の警告から得た工学的な問いで、戯論を情報冗長性、保留の件数、探索コストなどに還元するものではない。

## 正本から見つけた具体的境界
固定 main 850bcf01544eed66829d382bfbf37ca1b71603f3（第一巡の研究ブランチと区別）。本体の変更は行わない。

1. [phase_axes.py L12–17, L36–71](https://github.com/itakura-hidetoshi/KuuOS/blob/850bcf01544eed66829d382bfbf37ca1b71603f3/research/minimal_core/kansho_release/phase_axes.py#L36-L71) の Reading.request は「欠測行、欠測位相、窓長不一致、追加予算、別文脈、別試験族」という六つの具体的理由を返す。実際の周辺物理回転を保証するモジュールではなく、Fin 5 の位相列の合成検査である。L73–89 の observe は理由を含む記録から tag を計算し、SEPARATED のときだけ hit を作る。Reading 自体は呼出し側に返る。
2. [shadow.py L32–53](https://github.com/itakura-hidetoshi/KuuOS/blob/850bcf01544eed66829d382bfbf37ca1b71603f3/research/minimal_core/kansho_release/shadow.py#L32-L53) は別の局所エピソードを initial から生成。hit がなければ unknown、readable と tag は raw artifact digest に反映する。理由文字列は state/要求本文に直接露出しない。[native v0.22](https://github.com/itakura-hidetoshi/KuuOS/blob/850bcf01544eed66829d382bfbf37ca1b71603f3/runtime/kuuos_autonomous_mission_cycle_kernel_v0_22.py#L17-L18) の build/apply は v0.21 からの import。
3. [v0.21 kernel L403–437](https://github.com/itakura-hidetoshi/KuuOS/blob/850bcf01544eed66829d382bfbf37ca1b71603f3/runtime/kuuos_observation_belief_state_kernel_v0_21.py#L403-L437)：unknown、contradicted、stale には汎用の disambiguating_evidence を要求し、claim_id と trigger_status の組が既存なら追加しない。request_grants_execution は常に false。L516–544 では observation history を追記する。欠測を否定へ昇格しないこと、履歴・権限分離は保持すべき長所。
4. 問い：その上で汎用要求だけを受け取る次の観測選択器が、保留の原因を区別できるか。digest は元の理由に依存するが、digest の存在を理由の意味の復元と同一視しない。raw の Reading と state 全体を使う側には別の情報が残るので、全面的な欠落や本番全体の不具合とは断定しない。

## 独立講評と通常数学
別経路講評により最強の反例を確認した：raw を再読できる選択器は理由を再構成でき、型付き理由の陳腐化は逆に誤誘導を生む。共通手段、複数の同時理由、新規理由、誤分類、証拠取得可能範囲を残す。六ラベル分類は使い捨ての絶対的規則ではない。講評者は実原典・固定SHA・Lean・Pythonを独立実行していない。こちらの直接取得と検証は別掲。

任意の理由空間 R、射影 q:R→O、適切な手段述語 P:R→A→Prop。q(r)=q(s) で適切な手段集合が互いに素なら、O だけから全理由に適切な一手を割り当てる規則は存在しない。逆向きも重要である。各ファイバーに全理由に共通の適切な手段が存在すれば（全 O 上では像外の値も与える）、Classical.choice により規則を構成できる。二理由ずつ共通手段があっても全体に共通するとは限らない Fin 3 反例を追加。したがって、理由を常に細分類する必要はなく、その観測手段を選ぶ目的に必要な区別だけを保持できる。raw や再観測で理由を復元できる場合の規則構成も証明した。

## Lean候補（既存本体への未統合）
- 上記一般定理、六理由の一対一の選択模型では汎用要求のみの固定一手は高々一件、型が一致すれば六件。型付き理由を取り違える反例。
- 旧要求キーが一致し reason が変更される衝突、理由キーだけでは同じ理由の新しい根拠を識別できない。合成的に claim/trigger/reason/context/basis を全て保持するキーは模型内で単射。ただし実際の保留理由・証拠の真正性を保証しない。
- 理由候補に context と basis の照合がない場合は使わない、不一致や欠測は HOLD。スタンプが一致しても誤った理由なら誤選択ができる反例。候補は問いの提案であり、実行権限を発行しない。証拠の認証、許可、費用、観測方法の妥当性、複数理由の判断を別途検査する必要がある。

## 実Python隔離比較（LLMなし）
正本の PhaseBank.compare と v0.21 純粋 kernel を、元 fixture の合成 mission 上で実行した。shadow の packet adapter を該当箇所から再現し、全 shadow runner を動かしたとはしない。6ケース事前設定、各政策への入力は一種類の次の問いの選択機会。観測の一回当たりの費用や手数が同じとは仮定しない。

| ケース | 実Reading | 適切な次の問（事前指定） |
|---|---|---|
| 欠測行 | NO_DATA | 行を再取得 |
| 欠測位相 | NO_DATA | 位相を再取得 |
| 窓長違い | HOLD | 比較窓の照合 |
| 検査予算0 | HOLD | 追加予算の相談 |
| 同一列 | HOLD | 別文脈観測 |
| 同じ多重集合の順序差 | HOLD | 順序も見る試験族 |

6件すべて state の kernel claim は unknown。**実際に生成された汎用要求は6件とも同じ digest、状態 digest は6種類**。同一要求を入力する固定の一手選択で最適1/6（各ケース一つずつ正答を指定したため）。理由付き候補6/6、理由の循環置換0/6、raw から実 PhaseBank を再計算する群も6/6。したがって理由アクセスの利点であって、観測アルゴリズム全体の優越性の実測ではない。観測に新しい真の情報と必要な合成許可を明示供給した追試では、5例が新規軸1本、試験族変更は新規軸5本を要した。別文脈の成功は元の同一列を不等としたことではない。実権限付与なし。陽性対照は observed_positive・要求なし。

さらに隔離 kernel の同一 claim への逐次投入で、まず欠測行理由、次に追加予算理由（時刻・観測digest異なる）を設定した。履歴は2件となり、status unknown が同じなので元の汎用要求はそのまま。再投入の厳密リプレイで状態不変。元shadowはエピソードを初期状態に戻すため、この逐次性は別に実行したkernel検査であり、shadowで累積が起きると主張しない。

## 設計変更候補と境界
安全な次の設計案は、現在の汎用要求を変更・上書きせず、型付き根拠・適用範囲・観測バージョンを参照する追加の読取専用ヒントを別記録として保持すること。最新の根拠への照合、未知理由や競合理由は元証拠の再観測、真正性不明は HOLD。共通手段がある理由群は必要に応じ圧縮できる。actual runtime integration や strict空・C60変更は行わない。比較実験で汎用群にも raw を提供すること、順序や digest の手掛かりを排除すること、未知・複数・陳腐化している理由、観測費用や実際の障害解消を独立評価することが次の必要課題。

結び：**保留するという判断自体にも成立条件がある。** その条件を保存することに加え、分類と選択の手段自身も有限の仮説として観照する。空による非固定という規律を、観照自身に適用する最初の具体例である。全27品の数学的意味の証明、悟りの実装、LLMの重み変更、全体降下の無条件化や実運用の改善証明ではない。

[Lean](../lean/Pass2Dedication01.lean)：36定理、exit0。[合成比較コード](../verification/pass2-dedication-01-probe.py)・[実検査証拠](../verification/pass2-dedication-01-lean-cli-01.md)。次は青目釈1c12以下の「なぜ八事だけで破るか」へ進み、分類の網羅性・表現範囲自身の条件を調べる。
