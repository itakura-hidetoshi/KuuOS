# R15: 文献に基づく実験選択と総 CPU の局所改善

2026-12-13 JST。R15 Sandbox は全工程 SUCCESS。完了時刻は **12:22:18 JST**。

## 結果

Active Inference の epistemic value を、次に行う観測を選ぶ有限ベイズ実験設計として取り込んだ。今回の主モデルは、報告を2回に保ち replay を64回から256回へ増やす `LONG_LIFETIME` を選んだ。計画を固定した後、別の署名付き whole journals で実行した。

比較した処理は既存の retained R10 observer と compact R14 observer である。Active Inference の役割は実験の選択と観測後のモデル更新であり、短縮した処理自体は R14 の compact observer である。

6 round の中央値。総 CPU は constructor、install、replay、report生成、出力照合、uninstall、全 prefix 検証を含む。journal内部の行順序は変えていない。

| 条件 | 基準の総 CPU 秒 | compact の総 CPU 秒 | 総 CPU 短縮 | replay 区間短縮 |
|---|---:|---:|---:|---:|
| 通常・元順 | 1.760338 | 1.702856 | 3.2654% | 5.1612% |
| 通常・journal順序逆転 | 1.762779 | 1.709323 | 3.0325% | 4.8660% |
| 最適化・元順 | 1.765576 | 1.706129 | 3.3670% | 5.2658% |
| 最適化・journal順序逆転 | 1.772540 | 1.721379 | 2.8863% | 4.6432% |

4条件すべてで総 CPU が短縮し、対応する試行差も24組すべて負だった。これは今回の有限測定の事実であり、統計的有意性や全環境への一般化を主張するものではない。保存結果は `SCOPED_TOTAL_GAIN_OBSERVED`。

## 文献を実装へ反映した点

- Friston らの epistemic value に従い、観測によって未知の条件がどれだけ分かるかを選択対象にした。
- Houlsby らの情報利得の式を参考に、期待 KL、相互情報量、期待 entropy 減少を同じ有限 joint から計算して照合した。単にノイズが大きい観測を高く評価する処理にはしていない。
- EFE の `risk + ambiguity` と `cross entropy − MI` の一致を照合し、同じ情報利得の二重控除を避けた。一般の近似 EFE と有限モデルの恒等式の区別は Millidge らの論点を踏まえる。
- MacKay と Sloman らの指摘を踏まえ、仮説空間、prior、ノイズモデルへの依存を明記し、計画の固定後に予測分布と実測を照合した。予測の外れは記録し、観測を消さない。

一次文献6本、式、モデルの全仮定は [文献と設計ノート](r66_r17_r15_active_inference_literature_20261213.md) に収録している。全 Active Inference process theory や新しい Lean 定理を実装・証明したとは位置付けない。

## 選択した条件と費用

各 cohort は245状態・12 outcome bins の有限モデルを持つ。6個の paired差の中央値を1観測として扱い、6個の独立証拠として掛け合わせない。主 prior は一様、主ノイズ幅は `max(0.02, 2 × sampleSD / anchor baseline)`、主費用係数は0.1。これらは明示した設計仮定であり、文献や測定が保証した定数ではない。

主目的は `sum(EIG) − 0.1 × predicted_CPU / anchor_CPU`。予測追加費用90 CPU秒以下の行為を対象にし、`STOP` の効用は0とする。

| 行為 | replay回数 | report回数 | 期待情報利得合計（nat） | 予測 CPU 秒 | 主効用 |
|---|---:|---:|---:|---:|---:|
| 基準条件で再観測 | 64 | 2 | 1.155502 | 22.749625 | 1.055502 |
| 長い処理を測る（選択） | 256 | 2 | 5.766240 | 82.705376 | 5.402694 |
| 報告回数を増やす | 64 | 5 | 3.802301 | 23.727570 | 3.698002 |
| 追加観測なし | 0 | 0 | 0.000000 | 0.000000 | 0.000000 |

選ばれた追加実験の費用は、両 arm ×6 rounds ×4条件の合計で、予測 **82.705376 CPU秒**、実測 **83.338576 CPU秒**、差 **+0.765609%**。これは trial の合計であり、外側の setup、モデル計算、再監査、checkpoint I/O を含めた Native 全周期の費用ではない。計画作成工程は別に **1.645352 CPU秒**を記録し、包含関係にある stage と trial を加算していない。

4条件の観測 bin の凍結予測質量は約0.146–0.164で、定めた0.01未満の警告条件には入らなかった。一度の予測確認は、実環境での較正成立の証明ではない。

## 改善が現れた条件と、残る差

短い anchor 条件では、replay は4条件すべて短くても、総 CPU 中央値は約1.19–2.33%長かった。長い条件では、compact の replay が約79.5–90.0 ms短く、constructor は約9.6–9.8 ms、全 report 検証は約19.3–19.5 ms多かった。区間別中央値の差は総時間の中央値差と厳密に加算できないが、長い処理で準備・検証費用の増分を上回る節約が現れた、という解釈と整合する。

次の改良対象は、固定ソースを繰り返し構成・検証する費用である。現在の source照合、元の guard、署名処理、報告の意味を維持した設計を評価し、元の Native 全周期の検証へ進める。

限界も同じ記録に保持した。

- 感度24条件は合意しなかった。一様 prior の12条件は全て LONG_LIFETIME、slopeを零に限定した prior の12条件は全て ANCHOR。モデル選択への依存がある。
- 公開前のローカル機構検査では normal/reversed の総 CPU 中央値が約0.3031%増加した。他3条件は減少したが、全環境での一様な改善は未確認である。ローカルの比較値と原記録digestも監査JSONへ保存した。
- anchor と prospective の whole journals は別だが、atomic acceptance 入力は7件重なる。未知入力全体の独立性は主張しない。
- 元の R14 の3.4–4.4%の replay 改善、歴史的5%判定の NO_CHANGE、未実行だった compact heldout を書き換えていない。
- Native 全周期の180 CPU秒以内の完了、135 CPU秒の余裕、実checkpoint I/O、別runner独立認証、production採用は未確認。従来の資源条件は維持する。

## 証拠と監査

96試行・192 prefix報告を元の validator で再監査した。元の呼出回数、CPU区間、保存identity、ソース、計画固定後の測定順序を確認し、raw試行から費用・plan・posterior updateを再導出した。保存Artifactは144,730 bytes、20 members。CRC、SHA-256、受領書、21 Git blobsを照合した。別担当による保存記録監査は、別runner独立CI認証とは区別する。

- [Sandbox run](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/49060928676)
- [候補コミット](https://github.com/itakura-hidetoshi/KuuOS/commit/84535fa3ac774902a800c7602d61fd689d007070)
- [CI証拠の保存コミット](https://github.com/itakura-hidetoshi/KuuOS/commit/baccbe0df644809674918666b55334d91f244793)
- [完了後の監査JSON](r66_r17_r15_completed_active_experiment_post_audit_20261213.json)

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
