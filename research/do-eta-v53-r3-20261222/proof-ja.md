## DO η v53　重み付き双余極限による余連続拡張と米田復元

L : Type u、Category.{u} L、E : Type w、Bicategory.{u,u} E とする。F は LocallyDiscrete Lᵒᵖ から E への擬関手。HasWeights F は各 Cat.{u,u} 値重み A に対して、v49 NativeUniversal を満たす頂点と円錐の存在だけを要求する。E の全図式に対する余完備性、頂点の擬関手性、米田上の復元はいずれも入力に含めない。

### 構成

v48 targetProbes と v6 probeRestriction により N(Y)(x) = Hom(F(op x),Y) を擬関手にする。各重みの双余極限 O(A) と普遍円錐 d_A を選ぶ。比較関手は f を d_A ≫ N(f) に送る。これが全 A,Y で圏同値であることから、p : A → B に沿う射を p ≫ d_B の逆像として構成する。任意の2射もこの逆関手で移す。

v24 の比較正方形による整合性反映を、d_A 自体が同値とは限らない場合に拡張した。射の恒等・合成比較を完全忠実性で持ち上げ、交換則と結合子による貼合を検査して leftLift と liftUnit を構成する。

### 余連続性と復元

leftPreserves は v49 localSquare と v50 moveSquare を用い、比較関手の同値性を図式の各頂点と余極限の頂点で利用する。前層上では extensionPreserves が v48 PresheafCocont を与える。

米田上では v52 repEvaluation と v42 twoTargets により各成分を同値と判定する。v52 の恒等・合成・混合の評価式を使い recoverStrong を組み立て、v43 assemble によって yonedaRecovery を得る。これは F から米田と拡張の合成への双圏内の同値である。

### サイトへの制限

L = Kᵒᵖ と置く。diagram の添字は (Kᵒᵖ)ᵒᵖ であり、K の x は op (op x) で評価する。K が亜群なら、任意の J について admissibleIff が生成子の Hom 前層のスタック性と拡張の単位反転との同値を与える。v30 と v52 の空被覆判定を使うため、空篩が被覆する x で Hom(F(op (op x)),Y) が全 Y に対して終圏と同値である条件は残る。v51 cocontFactorIff により stackExtensionExists が余連続なスタック上の因子の存在を与える。

既存の C60 構造は変更しない。v22 のチャート族非空性を仮定しない。全変換と修正を含む制限の双圏同値、DO η の最終普遍性は本段階では未証明。

### 修復履歴

R1 では拡張の合成比較における交換則の適用が不足した。R2 で slide を導入し、比較正方形を実際の比較関手の射写像で記述した。余連続性と擬自然な米田復元も加えた。R3 では合成比較の逆射の消去、後合成の同値インスタンス、米田評価での単位・合成の式と三重合成の書換えを修正した。R2 から R3 で結論の弱化はない。

検証基点は 1642d4ec1c311cd02d8fd0b3d6a21791569c5977、正式基点は 56a147967cae3ff2b00cc7c93dd0a2fba0244ead。差分は TwoTruthsReobservationV5.lean の追加1件で、検証した50宣言の推移的依存閉包に含まれない。親 v52 の blob は一致。直接 Lean と Lake のビルドハッシュを区別し、正本キャッシュは Lake の出力と照合する。
