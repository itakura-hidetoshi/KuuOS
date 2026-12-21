# DO η v35　スタック反射の冪等性と乗法

K のすべての射が同型で、J は任意の Grothendieck 位相とする。空被覆を排除しない。v32 の反射を L、包含を I、単位を u とし、T = IL とおく。

## 大域的な同値

expansion は u を T で前合成して得る T ⇒ T² である。T と恒等擬関手との合成の比較射を v5.61 の自然性の等式で明示的に処理した。各 A について T A はスタックなので、v32 の iterate が u(T A) を同値にする。これを v27 の mateEquivalence に渡し、自己擬関手の双圏内の随伴同値 doubling を得る。その逆向きの強自然変換が multiply である。

multiplyApp は μ_A が v33 の余単位 ε を L A で評価し包含で忘却した射と定義的に一致することを示す。これは成分についての主張である。unitComponent と counitComponent により、選んだ大域同値の単位・余単位の成分を以下の比較同型に照合した。

## 比較同型

- outerUnit は u(T A) の後に μ_A を適用する合成を T A の恒等射へ移す。
- innerUnit は v33 の diagonalExchange で T(u_A) を u(T A) と比較し、outerUnit に帰着する。
- inverseLaw は μ_A の後に u(T A) を適用する合成を T² A の恒等射へ移す。
- associativity は ε の自然性を ε_(L A) で評価し、μ_A ∘ T(μ_A) ≅ μ_A ∘ μ_(T A) を与える。

compatibleTriangles は v34 の二つの swallowtail 等式を再利用する。スタック化全体の双同値を仮定しない。結合律の比較同型を大域的な可逆修正にする自然性、擬モナドの全整合性、一般の η の余連続普遍性は今回の主張に含めない。
