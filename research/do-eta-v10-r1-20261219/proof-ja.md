# DO η v10 R1 — 密度表示と錐の普遍性

## 比較関手から実現へ

重み X、図式 G、小圏 B、錐 T : X ⇒ Cat(G−, B) を固定し、R = realize T とする。任意の小圏 Z に対して、R による前合成の後に v5 の restrictFunctor を施す合成は T の後合成関手に自然同型である（v9 compareRealization）。後合成が同値なら v5 weightEquivalence を右消去し、前合成の同値性を得る（precompDetected）。

v5 detectEquivalence にこの前合成同値を渡す。対象上の作用は定義的に F ↦ R ⋙ F で、検出した同値の順関手は R そのものである。これが realizationOfComparison であり、v9 comparisonOfRealization と合わせて realization_iff を得る。

## 延長の成分と密度錐

表現可能対象の降下を仮定し、小さい Cat 値の V と比較 γ : Y*U_G ⇒ Y*V を固定する。γ 自身の可逆性は仮定しない。I を v9 の単位とする。各 X で I ≫ γ が誘導する錐の実現は、v8 onNerve により神経評価同値の後に extendStrong(γ) の X 成分を合成した関手と自然同型になる。realization_iff を使い、神経評価同値を左消去すると densityAt_iff を得る。

判定の対象はこの比較に沿う特定の錐である。任意の重み付き双余極限を V が保存することはまだ示していない。

## C60

physicalDensity は v9 physicalLanRealization と realization_iff を合成する。物理的な印付き射上の随伴同値データ D と physicalCondition S D を明示的に要する。v3 physicalLift の再利用を依存閉包で確認した。

## 次段階

一般双圏を添字とする強自然変換の成分同値を随伴同値へ昇格させる。続いて生成対象での比較と延長の本質像を調べる。一般位相でのスタック化、元の η への輸送は別課題。
