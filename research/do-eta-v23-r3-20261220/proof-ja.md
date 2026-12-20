# DO η v23 R3 — η制限のWhitehead型双圏同値証明書

局所化の射がすべて可逆で、各対象のチャート族が非空とする。v22で構成した制限擬関手

η* : Ps_cocont(DO₂, Cat) → Fact_W(C, Cat)

について、既証明v4.89の WhiteheadBiequivalenceData を再利用し、次の三項目を同じ形式証明書として構成した。

1. 大域的な前向き擬関手 etaRestriction。
2. 任意の二対象間の射圏の圏同値。前向き関手は etaRestriction の mapFunctor と定義上同じである。
3. 任意の局所化分解可能な対象が、etaRestriction の像と双圏的に同値になること。

criterionOfWhitehead は既存証明書から v22の LocalAndEssential を復元する。whiteheadOfCriterion は任意の LocalAndEssential 擬関手から WhiteheadBiequivalenceData を構成する。両者を etaCriterion に適用して etaWhiteheadBiequivalence を得た。C60では physicalWhiteheadBiequivalence として特殊化した。

これはWhitehead型の双圏同値判定証明書である。明示的な逆擬関手、StrongTransの単位・余単位、三角modificationはまだ構成していない。一般位相でのスタック化、任意値域双圏、最終普遍性も未証明である。
