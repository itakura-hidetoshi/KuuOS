## DO η v54　余連続擬関手の米田制限からの復元

K : Type u、Category.{u} K、E : Type w、Bicategory.{u,u} E。P は LocallyDiscrete Kᵒᵖ 上の Cat.{u,u} 値擬前層の双圏から E への擬関手とする。余連続性の範囲は既存の PresheafCocont に従う。y は v52 の diagram Kᵒᵖ であり、Lean 上の定義域は LocallyDiscrete (Kᵒᵖ)ᵒᵖ。

### 存在と復元

- restrictedHasWeights は、各重み A に対して P(A) と米田密度円錐の P による像を与える。普遍性は v52 phiEquiv による。E の余完備性を仮定しない。
- evaluationStrong は v52 evaluationSquareAt を使って対象別の米田評価を擬自然に結ぶ。mappedStrong は v48 mappedSquare を使う。評価同値の逆と合成した canonicalUnit の普遍性は、v43 atObject、v19 reverseAdjunction、v6 densityPre、v52 denseAction と P の余連続性から従う。
- 一般の神経 N を固定する。二つの普遍円錐 U と V の間の比較射を、U の比較関手による V の逆像として選ぶ。v53 の貼合計算を、各頂点を独立に指定する場合に拡張した。v50 reverseUnit と reversePair により恒等射と合成を扱い、比較関手の忠実性から擬自然変換 lifted の整合性を反映する。v49 nativeChange で前合成を比較し、v42 twoTargets と v43 assemble により uniqueLeft を得る。
- recovery は v53 extensionUnit と weightedUniversal をこの比較に入れ、任意の HasWeights の証明に対して Ext(P∘y) ≃ P を構成する。reextension は存在の証明も含め、追加仮定を PresheafCocont P のみにした。

### 適用範囲

この復元には K の亜群性も位相の指定も要らない。v52 の単位反転判定と v53 のスタックへの因子分解には引き続きそれぞれの仮定が要る。空被覆の障害は維持される。v22 を一般の位相に適用していない。任意の生成子の双余極限の存在、変換と修正の制限の局所同値、DO η の最終普遍性はこの結果から単独では導かない。

### 検証履歴

R1 の局所記法と型推論、R2 の誘導双圏と依存和の射の競合、評価の恒等射の簡約を修復した。R2 の補助擬関手は公理集合が propext のみで所定の完全一致も満たさなかった。R3 では補助擬関手を除き、二つの円錐の貼合を直接検査した。検査基準は変更していない。失敗時の ZIP と各差分を併置する。

検証基点 a0b42fd5db019ba4a7b4c7bc6b1c5c45b88d7d1f は v53 の認証済みキャッシュとカタログの対象。正式候補の基点 4dd583727af3c644a227c98e93bc53aad7c4cc1f との差は runtime と scripts の Python ファイル計3件と TwoTruthsReobservationV7.lean の追加。v53 のソースは一致し、二諦v7は依存閉包に含まれない。正式変更は新しい Lean ファイル1件だけ。

Sandbox と独立認証で指定証拠11件を照合した。全34宣言の公理は Classical.choice、Quot.sound、propext の3種に一致し、Lean MCP で17定理を検査した。推移的依存2,152件に禁止名称なし。直接実行と Lake ビルドの olean は別々の digest を記録し、正本キャッシュは Lake 版と照合する。
