# v10 設計

1. compareRealization の自然同型で錐比較の同値性を実現による前合成と restrictFunctor の合成へ移す。weightEquivalence の右消去から各前合成の同値性を得る。v5 detectEquivalence の対象上の条件は定義的等式で満たし、構成された同値の順関手が実際の realize T であることを利用する。
2. 指定した γ : Y*U_G ⇒ Y*V を用い、各 X で v8 onNerve が結ぶ実現と神経評価後の extendStrong の成分を比較する。神経評価同値を左消去して成分同値性と誘導錐の普遍性の必要十分条件を得る。
3. C60 では physicalLanRealization を再利用する。全成分から双圏同値への昇格、任意の余極限保存、一般位相、元の η への輸送は別課題。
