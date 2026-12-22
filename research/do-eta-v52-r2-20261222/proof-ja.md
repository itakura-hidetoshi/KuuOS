## DO η v52　生成子上のスタック判定

基礎圏 K は亜群、J は空篩による被覆も許す任意の Grothendieck 位相。K : Type u、Category.{u} K、Cat.{u,u}、E : Type w、Bicategory.{u,u} E とし、保存範囲は v48 PresheafCocont に従う。

### 比較写像

v4 の離散表現と v19 の密度の証明を直接の添字 L に移し、L = Kᵒᵖ とする。diagram の添字は (Kᵒᵖ)ᵒᵖ で、op (op x) の像は rep (op x)。各 t での値は離散圏 K(t,x) に対応する。v6 の densityPre・densityPost と v11 の promote によって universalTest を得る。v14 の内部比較と v48 の像円錐を使えば、余連続な P に対して φ_A は Hom(PA,Y) から Hom(A,N_Y) への圏同値になる。N_Y(x) は Hom(P(yx),Y)。

任意の r : A → B について、評価の修正を逆同値に移す universalSquare、v48 imageTransport による mappedConeSquare、targetComposition と結合子による phiSquare の順に構成した。従って P(r) による前合成と r による前合成は、φ を介して同値性を反映し合う。

### 単位反転と空被覆

r をスタック化単位に取る。v42 precompOfInverse と twoTargets、v41 stackIffUniversal により、全単位の反転と全 N_Y のスタック性が同値になる。v40 fixedIffEmpty より、空篩が被覆する x では全 Y について Hom(P(yx),Y) ≃ Discrete Unit が必要十分。これは生成子像の双圏的始対象性を表す。generatorObstruction は条件が破れる x,Y の存在を明示する。generatorFactorIff はこのスタック条件と余連続性の組を v51 cocontFactorIff に接続する。

既存 C60 構造は変更しない。v22 etaCriterion の局所化の亜群条件と各チャート族の非空性は一般の J から推論しない。スタック化の単位と DO η を区別する。任意の許容生成子データの余連続拡張、DO η による最終的な普遍性、一般の基礎圏への拡張はここでは主張しない。

### 検証履歴

R1 は v51 cocontFactorIff の明示引数 E が欠けていた。repPost の公理依存は propext のみで、指定の三種一致の対象としては不足していた。R2 は E を補い、repPost を rep にインライン化した。定理文は維持した。独立検証の直接コンパイル出力は Sandbox の同じ出力と一致する。Lake のビルド出力は直接コンパイルとは異なるため、別々にハッシュを記録し、正本キャッシュは Lake の出力を基準に比較する。
