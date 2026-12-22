# DO η v41 R1 から v42 へ
2026-12-22 JST。PR #3913、main 7c55f1e91d0c89323b0b286154b6228d99659bba。Lean は formal/KUOS/Architecture/DependentOriginationEtaV41.lean。検証対象 65bb0206f142236878dd4cc91b3d13215d1d5275。独立認証 #50932927145。15宣言、9定理、推移的依存4351件。証拠は verification.json と publication.json を参照。大容量キャッシュは識別子と digest を記録し、読戻しで v41 の olean が独立ビルドと一致。

## DO η v41 — 恒等射の持ち上げによる普遍性の判定

任意の双圏で f : X ⟶ Y、r : Y ⟶ X と f ≫ r ≅ 𝟙 X があり、Y への f による前合成が同値とする。結合子、右からの合成、左右単位子で f ≫ (r ≫ f) ≅ f ≫ 𝟙 Y を構成し、前合成の充満忠実性で r ≫ f ≅ 𝟙 Y を復元する。随伴同値化後も順方向が f であることを liftForward で確認する。

K の全ての射が可逆、J は空被覆を許す任意の Grothendieck 位相。上の Y を TG とした前合成の同値は v40 reflectedFixed と fixedPrecomp が与える。従って G がスタックであること、u_G に沿って恒等射が可逆修正を伴って持ち上がること、G 自身での前合成が同値であること、任意の A で Hom(TA,G) → Hom(A,G) が同値であることが同値となる。identityObstruction は持ち上げの失敗を空被覆上の非終圏ファイバーの存在に帰着する。

C60 は不変。これはスタック化の単位の普遍性であり、一般の DO η の余連続普遍性は未証明。

## v42 の候補
T が同値に送る射 p : A ⟶ B と、全スタック G に対して前合成 Hom(B,G) → Hom(A,G) が同値になる射の一致を目指す。v39 の単位の擬自然性、v40 fixedPrecomp、v41 の持ち上げを再利用する。逆向きでは試験対象を TA と TB に絞り、Tp の逆射を TA への前合成から取り出し、TB への前合成の充満忠実性で反対側の合成を復元する。一般の DO η の余連続普遍性に向けた局所化の段階。strict空と C60 を維持する。