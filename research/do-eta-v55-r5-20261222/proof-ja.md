## DO η v55　米田制限による Hom 圏同値

K : Type u、Category.{u} K、E : Type w、Bicategory.{u,u} E。y = diagram Kᵒᵖ。P,Q は LocallyDiscrete Kᵒᵖ 上の Cat.{u,u} 値擬前層の双圏から E への擬関手とする。P に既定の PresheafCocont を仮定し、Q には余連続性を課さない。

### 構成と証明

1. 一般の図式 K と擬関手 P に対して、detect は射 f : P(X) → Y を、各脚 s における P(s) ≫ f に送る。これが各 X,Y で圏同値なら制限は Hom 圏同値になる。v6 probeRestriction の実際の作用を使う。
2. 修正 m の持ち上げは、制限前の二つの変換の自然性同型で m の各成分を挟んだ legValue によって強制される。v7 の transportedPre、legUnit、cancelLeg の計算を一般の標的双圏に移し、legMap と localLift で各成分を復元し、legExt によって全射上での自然性と一意性を証明する。m の可逆性は使わない。
3. 与えられた変換 γ に対し、脚 s に γ の成分と Q(s) の合成を割り当てる。v49 nativeLegs、v50 bend、v53 nerve、v54 の貼合補題を使い、比較の始域を恒等擬関手から一般の擬関手 H に広げる。各対象での逆像を比較同型で結び、忠実性により2射・恒等・合成の整合性を反映する。
4. v8 の恒等脚による復元を一般化する。linkPre と linkPost の両方で recoveryAt を評価し、recoverGlobal を擬自然変換間の可逆な修正として得る。v52 phiEquiv と米田評価同値により detect の条件を満たし、homEquivalence_functor で順方向が米田制限であることを照合する。

### 範囲

v9 と v22 の従来のスタック上の結果には固有の降下条件と標的の制約がある。これらを前提なしに適用していない。v55 自体は前層上の主張で、亜群性や位相を要求しない。空被覆を含むスタック化の条件は v52〜53 に残る。C60 の定義・既存構造は変更しない。DO η の最終普遍性は別段階。

### 認証

検証基点 e765aeeae6e7fe53ade23c642c58a72d2eef73ba。正式基点 a4901d594aaff5385ee19e9b282fab16ebe86960 との差は TwoTruthsReobservationV8.lean の追加のみ。v54 は一致し、二諦v8は推移的依存閉包に含まれない。

R1 は成分の型推論と書換え、R2 は逆同型の合成順と左右の単位子、R3 は局所定義の展開と交換則、R4 は未使用の簡約指定を修復。失敗 ZIP と修復差分を保存した。R5 の Sandbox と別 runner の独立認証で指定証拠11件が一致。全47宣言の公理は Classical.choice、Quot.sound、propext と完全一致し、Lean MCP で25定理を検査した。推移的依存2,016件に禁止名称なし。直接実行と Lake 版の olean は別の digest として記録し、公開キャッシュを Lake 版と照合する。
