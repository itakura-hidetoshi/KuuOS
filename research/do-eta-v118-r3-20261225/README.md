# DO η v118 R3 — 非亜群サイトの生成図式と証拠付き方策双圏

2026-12-25 JST · [PR #4053](https://github.com/itakura-hidetoshi/KuuOS/pull/4053) · [Lean 正本](https://github.com/itakura-hidetoshi/KuuOS/blob/9a8f1c126d14e80276f6cbad4852e2d354cbf531/formal/KUOS/Architecture/DependentOriginationEtaV118.lean) · [独立認証](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51686499594) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51687751316)

## 適用条件

K のすべての射が可逆という仮定は置かない。J は K 上の Grothendieck 位相。I はスタック包含。Arrows J は各 Cat 値前層 A に対してスタック O(A) と射 d_A : A → I O(A) を与え、すべてのスタック Z に対し d_A による前合成が Hom 圏同値となることを要求する。O の擬関手性や d の擬自然性は入力に含めない。

## 構成と再利用

1. cmp で誘導双圏の Hom を忘却して普遍射を v53 に渡す。reflectD と unitD が反射 L と単位を構成し、cocontD が余連続性を与える。generators は米田図式 y の後に L を合成した D。weightsD は v54 の restrictedHasWeights により前層重みをすべて供給する。
2. inputStrong は v55 の図式比較の始域を一般化する。genUnit と inputD により N_D(Z) → N_y(I Z) を作り、各成分の同値を cmp から得る。v54 の評価を制限して nerveInclusion で N_D ≃ I を得る。directedAdm がその降下帰結。
3. fixedD と invertedD は単位のスタック上の可逆性と反射後の可逆性を区別する。nerveCriterion は余連続な P について、P が単位を可逆化することと生成神経がスタックとなることの同値を v52 の phiTest で示す。
4. stackGen はスタック上の全 NativeCocont 擬関手を L、次いで y に沿って制限する。pullLocal は v45 の二重制限で局所同値を示す。rebuild は重み付き拡張を I に沿って制限し、inducedExtensionUnit と restrictedCocont で余連続性を証明する。recoverPull と v117 の admLift から本質的全射性を得る。stackDUniversal は逆、単位、余単位、両 swallowtail を含む。対象側は神経が J スタックとなり、必要な重みが存在する生成図式。任意の E に全余極限の存在を課していない。
5. K = LocalizedContext W で rawDirected は、許容性と重み条件を同時に満たす一つの局所化持上げの存在を表す。v58 の presentationLocal と liftComparison を再利用した rawCriterion は反射の存在に依存しない。stackToRawCriterion と stackRawCoherent は Arrows J の下で Cat 値の合成普遍性を与える。
6. policyBicategory は v112 の Port と方策を保持し、v117 の Certificate を2射とする局所的に有効化できる双圏構造。縦合成と横合成では追加観測予算を加算し、結合子と左右単位子は費用ゼロ。feeExt によって端点と予算が同じ証明は一致する。異なる予算は区別する。同費用の異なる実行経路をすべて識別する主張は含まない。

## 限界と継承

basisArrows は v116 の Basis から Arrows を作り、walkUniversal は二対象の非亜群サイトで具体化する。一般サイトで Arrows が存在するという無条件の定理は残る。v117 の weightedArrow と weightedTest が逆方向の構成を供給するため、v118 で得た D を同じサイトの Arrows の独立な存在根拠には使えない。次の課題は任意の被覆の細分に沿う局所射の層化と対象の有効降下から普遍射を直接構成すること。全 C60 入射高次図式や同費用の比較履歴を保持する拡張は別課題。

## 検証記録

66 宣言、独立 MCP 認証 25 定理、依存閉包 6644 件。公理は Classical.choice、Quot.sound、propext の範囲内。R1 と R2 の失敗を保存し、R3 で修復した。変更対象は Lean 1 ファイル。既存 C60 と strict 空の定義は変更していない。各 SHA、失敗と修復、検査結果は [publication.json](publication.json) に記録した。
