# DO η v120 R3 — 引戻しと層化の比較、切片上の前スタック、被覆の細分、履歴の縮約

2026-12-25 JST · [PR #4057](https://github.com/itakura-hidetoshi/KuuOS/pull/4057) · [Lean 正本](https://github.com/itakura-hidetoshi/KuuOS/blob/f0c62488b7d0eccffb25494ab7a49d2b75632d6a/formal/KUOS/Architecture/DependentOriginationEtaV120.lean) · [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51695613277) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51696960580) · [認証記録](publication.json)

Lean 81 宣言、別 runner での独立 MCP 認証 30 定理、依存閉包 11201 件。公理は Classical.choice、Quot.sound、propext の範囲内。R1 と R2 の失敗・修復は認証記録に保存。検証基点 5328c61195c75f9267b9cd4df068f4b568f46e48 の後、Qi #4056 のファイル一件が追加されたため正式親は 692963ae47c4b1e8843d7ebea28ed10e4c6849f7。既存の strict 空と C60 は変更していない。

## Lean 検査済みの範囲

### 任意の小サイト

* sliceCover と pulledLocal は切片間の前合成で層化単位が局所全単射であり続けることを証明する。pulledSheaf は制限された層が層であることを与える。baseIso は両方の普遍性から逆を伴う自然同型を作る。homBase はこれを各 Hom に適用する。homBaseUnit と homBaseUnique は元の射との整合性と比較の一意性を保証する。
* S を固定すると sliceSystem J F S は Over S の上の Cat 値擬関手となる。各 U→S で対象は F(S) のラベル、射は v119 の層化された Hom の U→S での切断。制限は対象ラベルを保持する。sliceHom と slicePrestack はこの擬関手の射の降下を証明する。S 自体を変えたときの対象の引戻しと擬関手の整合律は別の主張である。
* Chart は被覆篩とそこに属するすべての射を添字とする mathlib の DescentData を保持する。これは遷移同型・再引戻し・三重交叉を持つカルテジアン切断の提示である。pullChart は任意の射への引戻し、finer は細分への制限、finerIso は大域対象からの制限との整合を与える。imageChart は任意の擬自然変換で提示を送る。
* F がスタックなら realize と realizes は大域化とその比較を選ぶ。restrictedRealization は引戻しとの比較同型を構成する。commonComparison は任意の共通被覆細分での Hom の全単射。compareUnique は特に篩の交わりで比較射を一意に復元する。glueIso は局所同型から大域同型を得る。局所比較を指定しない場合の大域同型の一意性は主張しない。
* F が前スタックで、各降下データについて細分制限が充満忠実、かつその細分である大域対象からの提示との同型があるなら、recoverOnRefinement と effectiveOnRefinement で F がスタックとなる。任意の F について後者の大域対象が既に存在するとは仮定できない。

### 直接の反射が得られるサイト

Root J は始対象 o、各対象 X への唯一の射 l_X、その単射性、生成篩が被覆であること、すべての被覆篩が l_X を含むことを要求する。rootTopology と generatedRoot でこの位相を構成できる。v116 の exhaust 条件を使わない。非可逆な射を認め、途中の被覆篩の個数・形に制限を設けない。

transitionAt は定値図式の任意の重なり上の遷移が o で計算した遷移に等しいことを示す。transitionComp と fromRoot が全データを一つの対象から復元する。constantEffective と constantStack で有効降下を得る。rootArrows は F を F(o) で定値化し単位の各成分に F(l_X) を用いる。homUniversal が普遍的 Hom 圏同値を証明する。rootUniversal と localizedUniversal は v118 の stackDUniversal と stackToRawCriterion を再利用する。局所化後のサイトに対しても Root が必要。空篩が被覆となるサイトはこの条件に含まれない。

### 証拠付き比較履歴

Move は v119 の Contraction を前後の履歴内でも実行できる。Reduction はこれらの列で、reductionCategory は平行な二方策ごとの履歴を対象、縮約列を射とする。beforeFunctor と afterFunctor は前後に固定した履歴を置く操作が恒等と合成を保つことを示す。distinguish は空列と反射証拠を一度用いた列を区別する。noExpansion は縮約の逆向きの不在を保存する。ここでの3射は局所的な構成で、全3圏の交換律や真正 Five の高次構造全体は含めない。

## 一般構成に向けた残りの証明（以下は Lean 未認証）

[前段階の数学的構成](https://github.com/itakura-hidetoshi/KuuOS/blob/89d440fcf29267a6ed514b0839ab381b5482b9c2/research/do-eta-v119-r2-20261225/README.md) のうち、次に必要な二つの比較を明示する。

1. S の変化。f:T→S に対しラベル A を f*A に送り、射を homBase の成分で送る。恒等と合成の保存は v119 の単位上で比較する。合成に対しては二つの代表を同じ被覆で取る。元の F の比較同型の自然性からそこで等しく、Hom 層の分離性で等しい。f,g の合成に関する二つの比較は F の合成制約で端点を輸送してから単位に前合成する。元の擬関手の結合律により一致するので、局所全単射性から一致する。これを Lean の比較修正として組み立てる必要がある。
2. 細分制限の充満忠実性。被覆 T⊆R と R 上の二つの切断 a,b を取る。T 上の整合射 m から、各 f∈R に対し f*T 上の族を作る。g∈f*T の成分は g*a_f ≅ a_fg → b_fg ≅ g*b_f。遷移の合成律と m の整合性によりこれは整合族であり、前スタックの Hom 降下で一意な m_f を得る。m_f の再引戻しと m_fh は (fh)*T 上で一致し、分離性によって一致する。f∈T では恒等射を使えば指定の m に戻る。二つの延長は f*T 上で等しいので一意。この議論が示すのは射の延長である。対象の有効降下にはさらに、提示を対象とする新しい擬関手を構成し、被覆の合成と共通細分で対象を貼る必要がある。

任意の位相での Arrows の構成と無条件の DO η は未完。新しい擬関手の構成で既存の F.IsStack を使うと循環するため、realize は既存のスタック値の目標に対してのみ使う。