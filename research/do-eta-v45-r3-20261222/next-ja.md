# DO η v45 R3 から v46 へ

## DO η v45 — スタック化による前合成の局所同値

基礎圏 K のすべての射が可逆で、J は空被覆を許す任意の Grothendieck 位相とする。L = a_J、I = i と書く。スタック双圏から任意の双圏 E への擬関手 R, S について、前合成 F = L* は Hom(R,S) と Hom(R ∘ L,S ∘ L) の圏同値を与える。

### 証明

1. v6 の probeRestriction が v5.61 の強自然変換と修正への前合成を関手にまとめている。twice はこれを二回合成する。
2. 一般に u₀ : id ⇒ I ∘ L を取り、強自然変換 t : P ⇒ Q の自然性同型 t(u₀ A) を mixedAt の成分とする。u₀ の自然性2射に対する t の自然性と、二通りの合成に対する整合性から修正条件を導く。mixed は修正に関する自然性を与える。
3. P と Q が u₀ の各成分を同値に送るなら、v44 の throughEquivalence と v6 の densityPre・densityPost により mixed の左右で用いる合成関手は圏同値。従って twice も圏同値となる。
4. F に続く I* を G、さらに続く L* を H とする。v33 の stackEquivalence を使うと F ⋙ G が圏同値。v42 の unitInverted と v44 の liftedArrow を使うと G ⋙ H も圏同値。H の定義域は二回制限した擬関手の間の Hom 圏であり、F と H の同一視を要しない。
5. middle では G ⋙ H の忠実性と F ⋙ G の本質的全射性を利用する。H の忠実性を示す際には両端を F ⋙ G の像まで同型で移送して充満性を使う。この結果 G が圏同値となり、右消去で F も圏同値となる。
6. homEquivalence は asEquivalence により逆関手と unitIso・counitIso を備える。forward は順関手と probeRestriction の定義的一致。modifications は充満忠実性、transformations は本質的全射性、localization は v44 の対象判定との連言。

### 範囲

既存 C60 は不変。スタック化の単位と DO の η は別の射である。許容擬関手の充満部分双圏への大域的な双圏同値の組立て、亜群条件の除去、一般の DO η の余連続普遍性は今回の主張に含めない。

v46 では単位を反転する擬関手の充満部分双圏を構成し、スタック化による前合成をその双圏への擬関手として持ち上げる。v45 の局所同値を誘導双圏の Hom に輸送し、v44 の対象判定と v22〜25 の Whitehead 構成を照合する。これは次の証明計画であり、未検証。
