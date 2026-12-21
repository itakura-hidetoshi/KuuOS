# C60 五行観測 v17 — 正規化に対する単位法則の障害

板倉英俊 / Hidetoshi Itakura. Apache-2.0.

## 結論

v9 の InternalRing に対し、v16 の NormalLaws は一般には従わない。v16 normalOfActs の十分条件は維持される。既存の大域観測環・降下環を変更していない。

## 構成と証明

S は物理サイト全体の観測環。v15 の copied、copyCoord、可視成分 front、補助成分 decode、同型判定 isoTest を使う。各 k ∈ S に対し、各点の乗法を

(x,u) ⋆ (y,v) = ((x+ku)(y+kv)−kuv, uv)

とし、単位を (1−k,1) とする。式の由来は (x,u) ↦ (x+ku,u) という座標変換。Lean では可視成分の等式を直接計算し、元の加法に関する四法則を lawsC から得た。射影対では auxCoord により u=v=0 なので、積の表示射は v15 と共通である。局所トーサー上の絶対原点や新しい商を仮定しない。

samePair、sameSum、sameProd は v16 の選択した持ち上げと二演算の一致を与える。normalIffUnit では repairedLaws の七法則を再利用し、単位法則だけを残す。readUnitProd によれば正規化後の左単位との積の可視成分は (1−k)x。定数 1 を入力して全切断の等式 (1−k)·1=1 を得ると k=0。逆も成立する。従って normalIffZero により NormalLaws (twistRing k) ↔ k=0。k=1 は物理的 dart への評価と ZMod 5 での 1≠0 により反例となる。noAction は非零パラメータで Acts も否定する。

この分類は twistRing 族に限定される。他の族での障害が単位だけに限られることや、単位の変更を許した全ての修復の不可能性は主張しない。v15 の exampleRing は Acts が成立せず NormalLaws が成立する別の例である。

## 来歴

基底 8ca177d7ec13bf5b3135de9e8e5515499adcb9d8、カタログ 17416438255 の 3019 ファイルを名称検索し、v15、v16 の正本を照合した。名称検索は新規性を保証しない。
R1、R2 は runner 停止信号と exit 143 で中断、ZIPなし。ジョブ診断は verification.json、候補は interrupted/ に収録。R3 は R2 と同じ候補で、部分検査の最後の区間で timeout 124。R4 は比較とスカラー計算を補題に分けた。部分検査は診断にのみ使い、全ファイルを Sandbox と別 runner で検証した。check.py は ZIP のサイズ・SHA-256・CRC、候補 blob、独立受領書、比較対象11件、宣言公理と依存閉包を照合する。

統合先 2df130f6eac18fffd3e9df2433f29361150c4ad3 への差分は C60PolarDoubleCover.lean と C60PolarSemidirect.lean の追加のみ。認証対象と統合版はそれぞれの CI で確認する。
