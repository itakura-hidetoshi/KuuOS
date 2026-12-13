# R15: Active Inference 文献と有限実験選択の接続

作成日: 2026-12-13（日本時間）

## 位置付け

本ノートは、既存研究を R15 の署名 journal lifecycle 実験へ取り込むための設計記録である。文献の内容、有限確率モデル内で照合する恒等式、実装上の仮定、実測による検査を分ける。新しい数学的定理、既存 Lean 定理の変更、Native 性能の認証は主張しない。本稿作成時点の R15 は CI 実行前であり、行為の選択、費用改善、予測適合、実験完了の実績は未確認である。

参照する正本の観測 main は `dac30d758687068bb4b3816d3847077323d26aa1`、R15 の研究 parent は `3d52afd36111d6b63347ac3db977047ce5528473`。実験用の固定 source root は `78697db8eae1471c7291e5d3c8d204175c529a73`、tree は `f2d111b66287503712e4722eb736583a3f1213d7` とする。現在の main の認証と固定 source root の実験は区別する。

## 1. R14 の proxy と、残す観測

R14 は既存の `select_policy_by_expected_free_energy` をそのまま呼び、次の研究観測について advisory を得た。この関数は有限の方策と固定係数を使う。R14 が渡した値は研究設計上の proxy であり、CPU に関する較正済み posterior、実測時間、確率としては扱わない。既存 kernel の `epistemic_value` という名前だけから、後述の相互情報量を計算済みとはしない。

R14 の保存済み監査では、training の24組の paired trial で compact の replay 区間が短かった。4座標の replay 中央値は約3.41–4.41%短く、同じ座標の total-pilot 中央値は約0.56–2.38%長かった。範囲の異なる両方の測定を保持する。固定した5%採用条件に対する歴史的な判定は `NO_CHANGE` のまま残す。heldout の compact arm はその判定で実行されておらず、その CPU は `null` である。

R15 の問いは、有限の lifetime と report 回数を変えた観測によって、固定費、再生回数への依存、report 回数への依存を区別できるか、である。部分的な改善は次の観測を設計する証拠として保持する。過去の採用判定を書き換えたり、5%未達を研究対象の消去条件にしたりしない。

正本上の根拠:

- [既存 Active Inference kernel](https://github.com/itakura-hidetoshi/KuuOS/blob/dac30d758687068bb4b3816d3847077323d26aa1/runtime/kuuos_runtime_daemon_active_inference_kernel_v0_1.py)
- [R14 完了後の監査記録](https://github.com/itakura-hidetoshi/KuuOS/blob/3d52afd36111d6b63347ac3db977047ce5528473/research/minimal_core/analysis/r66_r17_r14_completed_observation_post_audit_20261213.json)
- [R14 固定した selector](https://github.com/itakura-hidetoshi/KuuOS/blob/3d52afd36111d6b63347ac3db977047ce5528473/research/minimal_core/integration/r66_r17_r14_observer_selection.py)

## 2. joint、予測、Bayes 更新、EIG の有限式

以下は R15 モデルの記号で記した標準的な有限確率の計算である。行為を `a`、既存の観測を `D`、有限状態を `θ`、次の観測 bin を `y` とする。状態分布 `q(θ | D)` と、各状態に対して正規化した尤度 `L_a(y | θ)` を入力にする。

\[
q_a(\theta,y\mid D)=q(\theta\mid D)L_a(y\mid\theta),\qquad
q_a(y\mid D)=\sum_\theta q_a(\theta,y\mid D).
\]

予測質量が正の観測について、同じ joint から更新する。

\[
q_a(\theta\mid D,y)=
\frac{q(\theta\mid D)L_a(y\mid\theta)}{q_a(y\mid D)}.
\]

期待情報利得は、まだ観測していない `y` について平均した posterior の変化である。

\[
\begin{aligned}
\operatorname{EIG}(a)
&=\sum_y q_a(y\mid D)
D_{\rm KL}\!\left(q_a(\theta\mid D,y)\,\|\,q(\theta\mid D)\right)\\
&=\sum_{\theta,y}q_a(\theta,y\mid D)
\log\frac{L_a(y\mid\theta)}{q_a(y\mid D)}\\
&=H[q(\theta\mid D)]-
\sum_yq_a(y\mid D)H[q_a(\theta\mid D,y)].
\end{aligned}
\]

自然対数を使い、単位は nat とする。零質量の項は零として扱い、観測の予測質量が零なら更新を拒否する。有限状態と有限 bin は列挙し、サンプリングで積分を近似する処理は置かない。実装は浮動小数点計算であり、等式の数値照合には許容差を使う。これは有限モデル内の照合であり、現実の CPU 分布を厳密に表したという意味ではない。

BALD は同じ量を、予測 entropy から状態を指定しても残る entropy を引く形で表す [4]。このため、観測ノイズが大きいことだけを情報価値と数えない。また、EIG は観測前の期待値である。ある実測後に entropy が増えることはあり、その実現値を零へ切り上げない。

## 3. risk + ambiguity と CE − MI を同時に足さない

同じ有限 joint を使い、予測が正の outcome に正の質量を持つ正規化された選好分布 `C(y)` を定める。

\[
\begin{aligned}
\operatorname{risk}(a)&=D_{\rm KL}(q_a(y\mid D)\|C(y)),\\
\operatorname{ambiguity}(a)&=\sum_\theta q(\theta\mid D)H[L_a(y\mid\theta)],\\
\operatorname{CE}(a)&=-\sum_yq_a(y\mid D)\log C(y).
\end{aligned}
\]

これらの定義から、同じ量を次の二通りで照合できる。

\[
\operatorname{risk}+\operatorname{ambiguity}
=\operatorname{CE}-I(\theta;y\mid a,D).
\]

従って `risk + ambiguity` を計算済みの量から、同じ information gain をさらに引くと二重計上になる。R15 は両形式を別々に計算して一致を調べ、片方を目的として用いる。既存 R14 kernel の各項は手作業の proxy であり、この確率的な定義と混同しない。

R15 の outcome 選好は12 bins に対して一様で、ここでの CE は `log(12)` となる。一様選好は分解の照合用であり、CPU が改善するという観測をあらかじめ優遇するものではない。次節の行為費用は別の明示的な項として扱う。

Friston らは、予測される状態・outcome・方策・選好を持つ生成モデルとして Active Inference を構成する [1,2]。一般の EFE の導出では、どの joint と posterior を使うかを確認する必要がある。Millidge らの式(3)と関連する付録では、真の posterior と近似 posterior の一致を用いる近似を明記し、VFE の単純な未来への延長から EFE が一意に決まるとはしない [3]。上の有限 joint の恒等式を、一般の近似推論や実装全体の正しさへ広げない。

## 4. R15 の有限行為と測定境界

比較する2 arms は、retained R10 observer と compact R14 observer である。serializer は両方 `NO_CHANGE` とし、元の署名 journal の全行、元の replay、認証、遷移、結果照合を実行する。最初の anchor と、計画の固定後に行う prospective 観測では別の whole journals を使う。同一 journal の再生回数を増やす操作は、前回の出力や合格記録を使って実行を省略する操作ではない。

| 設計 | 行為 ID | 全 journal replay 回数 | report を作る replay 完了位置 | report 数 | 観測の目的 |
|---|---|---:|---|---:|---|
| A | `ANCHOR` | 64 | 0, 64 | 2 | 現在の基準と変動を測る |
| B | `LONG_LIFETIME` | 256 | 0, 256 | 2 | lifetime を延ばしたときの依存を測る |
| C | `MORE_REPORTS` | 64 | 0, 16, 32, 48, 64 | 5 | report 回数への依存を測る |
| 停止 | `STOP` | 新規測定なし | なし | 0 | 有効な追加観測を選ばない判断を記録する |

各設計は同じ4 chunk 境界を持つ。2 arms の順序を6 rounds で AB/BA に釣り合わせる。normal／optimized と observed／reversed の組合せを4 cohorts とする。reversed は journal の集合を処理する順序であり、署名 journal 内部の行を逆順にする操作ではない。

phase CPU は `process_time_ns()` の重ならない区間で、`constructor`、`install`、`replay`、`report_build`、`output_checks`、`uninstall`、`report_validation` に分ける。保存した全 prefix report の検証は uninstall 後に順番どおり行う。phase の和と非負の未帰属区間を total に照合し、負の差を零へ補正しない。

この total の範囲は constructor の直前から、出力・alias 照合、uninstall、全 prefix 検証までである。R14 の `total_pilot` と測定範囲が同一とはしない。materialization などを含む外側の stage CPU は包含区間として別に保存し、内側の trial CPU と合算しない。checkpoint の encoding、fsync、IPC を独立に測っていない場合は `NO_DATA_NOT_MEASURED` のまま残す。

実装上の所在は `research/minimal_core/integration/r66_r17_r15_lifecycle_measurement.py` と `r66_r17_r15_active_experiment.py`。実行に使う source blob、入力 artifact、runner、boot、時刻、plan digest の結合は呼出し側の protocol が検査する。

## 5. 245状態、尤度、prior は明示したモデル仮定

各 cohort の状態を `θ=(θ0, θN, θR)` とし、以下の直積で245状態を作る。4 cohorts にはそれぞれ状態分布を持たせる。

| 係数 | grid |
|---|---|
| anchor の切片 `θ0` | −0.25, −0.125, −0.05, 0, 0.05, 0.125, 0.25 |
| 追加64 replays 当たり `θN` | −0.15, −0.075, −0.03, 0, 0.03, 0.075, 0.15 |
| 追加1 report 当たり `θR` | −0.05, −0.02, 0, 0.02, 0.05 |

行為の特徴量は `(1,(N−64)/64,R−2)`、状態が予測する平均はその内積とする。対象量は compact と baseline の total CPU 差を、その cohort の最初の R15 anchor の baseline 中央値で割った無次元量である。prospective 更新でも、この最初の分母を保持する。

\[
z_c=\frac{\operatorname{median}_{r=1\ldots6}
(T_{\rm compact,c,r}-T_{\rm baseline,c,r})}{B_{\rm anchor,c}},\qquad
\mu_a(\theta)=\theta_0+\frac{N_a-64}{64}\theta_N+(R_a-2)\theta_R.
\]

主 prior は245状態で一様とする。各 cohort は6つの paired CPU 差の中央値を1つの観測として入力し、6個の独立な likelihood として掛け合わせない。主モデルのノイズ幅は次とする。

\[
\sigma_c=\max\left(0.02,
2\frac{\operatorname{sampleSD}(T_{\rm compact,c,r}-T_{\rm baseline,c,r})}
{B_{\rm anchor,c}}\right).
\]

`sqrt(6)` で幅を縮める処理はしない。この floor と倍率は、標準誤差や較正された信頼区間の推定値ではなく、研究用の尤度幅の設計である。

観測の区切りは `−0.5, −0.25, −0.1, −0.05, −0.02, 0, 0.02, 0.05, 0.1, 0.25, 0.5` とし、両側 tail を含む12 bins とする。`Normal(μ_a(θ),σ_c)` の CDF 差を正規化して各 bin の尤度を作る。CDF の tail は数値的な打消しを避ける形で計算する。

線形性、有限 grid の範囲、一様 prior、Gaussian の形、noise floor、4 cohorts の条件付き独立性は仮定である。同じ runner、入力 family、処理順序に由来する相関はあり得る。4 cohort の EIG の和が現実の独立情報量だと実証済みとはしない。MacKay が指摘する仮説空間への依存 [5] は、ここでは grid 外の挙動や非線形の費用があり得る、という具体的な制限になる。

有限分布の正規化、Bayes 更新、KL・MI・entropy 差の一致を確認することと、実際の CPU 分布の較正は別の検査である。モデルの数値計算が合っていても、現実への予測が外れることはある。

## 6. EIG と観測費用で次の行為を選ぶ

主選択は、4 cohorts の情報利得の和から、anchor に対する予測費用を引く。

\[
J(a)=\sum_{c=1}^{4}\operatorname{EIG}_c(a)
-0.1\frac{\widehat C_{\rm CPU}(a)}{C_{\rm anchor}}.
\]

予測追加費用が90 CPU 秒以内の行為だけを選択候補にする。`STOP` は情報利得・費用・効用を零とし、正の効用を持つ適格行為がなければ選ぶ。費用係数0.1は相対 CPU 費用を nat の尺度へ換算する明示的な選好であり、データから導かれた物理定数ではない。

90 CPU 秒はここでは **予測に基づく追加観測予算** である。runtime の CPU 制限を実装したこととは区別する。予測費用と実測費用、差、相対誤差、実測が予測予算を超えたかを別々に残す。元の Native 契約である180 CPU 秒・240 wall 秒・135 CPU 秒 target は変更しない。

感度確認は2 prior（一様／replay と report の slope を零に限定した7状態）、noise 倍率1・2・4、費用係数0・0.05・0.1・0.25の24通りで行う。主選択と異なる結果も保存し、都合のよい組合せで主選択を差し替えない。これは有限なモデル設定への依存を調べる処理であり、連続範囲の頑健性証明でも、observer の採用でもない。

anchor 後の入力・モデル・予測・選択を plan として固定し、その後に prospective の whole journals を materialize する。`STOP` の場合も実行しなかったことを記録する。記録の来歴と実測の等価性を確かめる作業は、情報価値による選好とは別の条件である。

## 7. prospective の予測確認と更新

prospective の結果を見てから、元の予測を作り直さない。凍結した予測分布で実際に入った bin の質量と surprise を確認した後、Bayes 更新を行う。分母とノイズ幅も anchor の値を保持する。予測質量が0.01未満なら model mismatch として残す。

0.01 はモデル内の警告基準であり、実環境で較正された検定の有意水準ではない。予測が外れたときは、観測を消したり、noise を事後的に調整して元の選択を正しかったことにしたりしない。実現した entropy 差が負なら負のまま記録する。posterior の KL、期待していた EIG、実現 entropy 差は別の量として保持する。

モデル誤指定と、能動的に選んだ観測の偏りが組み合わさると、対象分布への一般化が悪くなる例がある [6]。したがって、R15 の次に研究を継続するときも、代表的条件、別 runner、異なる lifetime への予測確認を別に設計する。今回の prospective が一度合っただけで全体の較正を認めない。

`R15_ACTIVE_EXPERIMENT_COMPLETE` は指定した研究 protocol の完了を表す。`cost_outcome` は `SCOPED_TOTAL_GAIN_OBSERVED`、`PARTIAL_REPLAY_GAIN_RETAINED`、`MIXED_SCOPED_COSTS`、`NO_OBSERVATION_SELECTED` で、実測した費用の範囲または追加観測を選ばなかったことを記録する。model mismatch はこれとは独立したフィールドに残す。CI 前の本ノートは、いずれの outcome が得られたとも述べない。局所的な gain や EIG による行為選択から、Native 採用を導かない。

## 8. NO_DATA として残す範囲

- R15 の実 CI の結果、全 phase CPU、選択された行為、prospective の予測適合。
- 実際の Native lifetime と report 発生頻度、checkpoint encoding・fsync・IPC の個別費用。
- 元の Native 全 workload の完了費用、180 CPU 秒内の完了、135 CPU 秒の余裕。
- 独立 runner での再現性、有限モデルの実環境での較正、一般的な因果機構。

R12 の CPU 打切り記録は未完了のまま保持し、完成費用180秒という点観測へ置き換えない。R14 の replay 区間の改善と total-pilot の悪化、`NO_CHANGE`、未実行の heldout compact を全て保持する。新しい Native cycle、性能認証、権限、production activation は本研究 protocol から付与しない。

## 一次文献と取得した版

以下の説明は各原著について短い要約に限定し、原文は引用していない。R15 の数値・grid・費用・予算は本研究の設計であり、これらの論文から保証された値ではない。

1. **Friston, K., Rigoli, F., Ognibene, D., Mathys, C., Fitzgerald, T., & Pezzulo, G. (2015). Active inference and epistemic value. _Cognitive Neuroscience_, 6(4), 187–214.**
   [DOI: 10.1080/17588928.2015.1020053](https://doi.org/10.1080/17588928.2015.1020053) · [著者公開 PDF](https://www.fil.ion.ucl.ac.uk/~karl/Active%20inference%20and%20epistemic%20value.pdf)
   要点: 指定した生成モデルと選好のもとで、方策の価値を extrinsic と epistemic の成分に整理し、探索を扱う。取得 PDF は commentaries を含む38頁の束であり、本ノートの参照対象は当該原著である。

2. **Friston, K., FitzGerald, T., Rigoli, F., Schwartenbeck, P., & Pezzulo, G. (2017). Active Inference: A Process Theory. _Neural Computation_, 29(1), 1–49.**
   [DOI: 10.1162/NECO_a_00912](https://doi.org/10.1162/NECO_a_00912) · [著者公開 PDF](https://www.fil.ion.ucl.ac.uk/~karl/Active%20Inference%20A%20Process%20Theory.pdf) · [著者機関の書誌](https://discovery.ucl.ac.uk/id/eprint/1530701/)
   要点: 離散的な生成モデル、状態・方策に関する信念更新、学習を process theory として記述する。R15 はその全過程や神経モデルを実装したものとは位置付けない。巻号年は2017年、オンライン公開は2016年である。

3. **Millidge, B., Tschantz, A., & Buckley, C. L. (2021). Whence the Expected Free Energy? _Neural Computation_, 33(2), 447–482.**
   [DOI: 10.1162/neco_a_01354](https://doi.org/10.1162/neco_a_01354) · [取得した著者 preprint: arXiv:2004.08128v5](https://arxiv.org/abs/2004.08128v5) · [PDF](https://arxiv.org/pdf/2004.08128v5)
   要点: EFE と未来の VFE を区別し、epistemic 項の成立条件を検討する。本ノートの式・近似条件の確認は2020-09-28提出の v5（PDF 表紙日付2020-09-30）に基づく。2021年の掲載版との全文一致は確認していない。

4. **Houlsby, N., Huszár, F., Ghahramani, Z., & Lengyel, M. (2011). Bayesian Active Learning for Classification and Preference Learning. arXiv:1112.5745.**
   [DOI: 10.48550/arXiv.1112.5745](https://doi.org/10.48550/arXiv.1112.5745) · [著者公開 PDF](https://mlg.eng.cam.ac.uk/pub/pdf/HouHusGha11a.pdf)
   要点: 情報利得を予測 entropy の差で表す BALD を提示する。§2の有限確率上の関係を参照し、GP 分類の専用近似を CPU モデルへそのまま適用しない。取得した著者 PDF の表紙日付は2011-12-30。

5. **MacKay, D. J. C. (1992). Information-Based Objective Functions for Active Data Selection. _Neural Computation_, 4(4), 590–604.**
   [DOI: 10.1162/neco.1992.4.4.590](https://doi.org/10.1162/neco.1992.4.4.590) · [CaltechAUTHORS 公開記録](https://authors.library.caltech.edu/records/efefp-2j353)
   要点: 情報を得たい対象に応じた選択基準と、仮説空間が正しいことへの依存を述べる。今回直接取得できた機関公開記録の abstract と書誌を根拠とし、取得できなかった同掲載 PDF の本文読解は主張しない。

6. **Sloman, S. J., Oppenheimer, D. M., Broomell, S. B., & Shalizi, C. R. (2022). Characterizing the robustness of Bayesian adaptive experimental designs to active learning bias. arXiv:2205.13698v2.**
   [DOI: 10.48550/arXiv.2205.13698](https://doi.org/10.48550/arXiv.2205.13698) · [取得した v2](https://arxiv.org/abs/2205.13698v2) · [PDF](https://arxiv.org/pdf/2205.13698v2)
   要点: 検討した回帰・選好学習のモデルで、誤指定と能動採取による偏りの関係を示す。全ての実験設計に対する一般保証として扱わない。v2提出日は2022-11-28、PDF 表紙日付は2022-11-30。

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.

## 公開直前の main 再観測

公開直前に main は `4ba78915642c981052e4d092a2bbe0eb5f08cad0`（tree `1e1b27a4f8c9247da373980b7b47c6919230492b`）へ進んだ。GitHub MCP の比較では、Qi v6.78 の Lean ファイル1本の追加に限定され、AGENTS と本実験の Python・固定入力・歴史証拠には変更がない。固定実行 root と R14 の歴史的 main は保持し、workflow の現行 main 照合値を更新した。比較の実記録は `r66_r17_r15_prepublication_main_compatibility_20261213.json` に保存する。これは新 main 全体の再認証ではない。
