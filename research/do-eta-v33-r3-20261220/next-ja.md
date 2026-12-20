# DO η v33 R3 継承

PR #3875 の統合時 SHA は 49d97ea75eb680de851c9b5fa9a993989c72c882。証明内容は proof-ja.md、認証は independent-receipt.json、公開証拠は publication.json を参照。v32 と同じ亜群・任意位相・Cat 値の範囲で、スタック上の制限単位の随伴同値、余単位、左右の可逆三角修正まで得た。rightApp の R1 から R2 の差は inclusion の名前空間指定。R2 と R3 で4定理文は一致する。

## v34 の設計

v26 の datum は Whitehead 双同値に依存する。スタック化を双同値とは仮定せず、一般の IncoherentBiadjunctionDatum の型から検査する。v33 の leftModification と rightModification を固定し、両脚の成分だけでなく自然性同型も標準の水平合成と照合する。v26 の forwardPoint、reversePoint と同じく修正の成分で両方向の swallowtail を比較する。比較対象は単位・余単位の自然性から独立に構成し、三角修正の貼り合わせを比較対象の定義に使わない。

両方向の整合性、冪等擬モナドの全構造、新しい η の余連続普遍性は未証明。形式上の主張と空・縁起の解釈を区別する。