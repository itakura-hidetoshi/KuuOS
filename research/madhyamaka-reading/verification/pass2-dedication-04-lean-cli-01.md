# #447 第二巡実検査
Lean v4.30.0-rc2 (commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc)。公式配布アーカイブ SHA-256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source commit 248ec90ecfd88732e8866db76bb326a1715bb7d3; blob 50357243f37a331791979d6f6e85bfbc6e6a97a7; SHA-256 566428c578996bead23421e7d314cb03f2a3046fdc2e7bb73490128103eefd9a.
- `lean -DwarningAsError=true Pass2Dedication04.lean` exit 0, 18 theorems, none 3 / propext 5 / propext+Quot.sound 10. No new axioms, sorry, native_decide. Lean core only: general list/impulse identities and no-classifier theorem, not imported full KuuOS nor Lean proof of geometry or optimal adaptive algorithm.
```
'Madhyamaka.Pass2Dedication04.total_append' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.total_zero_of_all' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication04.missing_one_unique' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.missing_one_flat' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.missing_two_distinct' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.balanced_not_flat' does not depend on any axioms
'Madhyamaka.Pass2Dedication04.impulse_self' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication04.impulse_comp' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.route_telescopes' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.impulse_left' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication04.impulse_right' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication04.impulse_elsewhere' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication04.closed_route_invisible' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.route_hidden' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.route_nonflat' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.no_flat_classifier' depends on axioms: [propext, Quot.sound]
'Madhyamaka.Pass2Dedication04.different_related' does not depend on any axioms
'Madhyamaka.Pass2Dedication04.same_read_not_identity' does not depend on any axioms
```
- Python candidate commit e0fbf8d5495623b44c2d3d61ea5b8a4a0ae5fdf6; blob f61e5584a719cdae6c3b07ab77442ffacba4becc; SHA-256 491e9f858474fe0a2cec2a05d0451ff42efdcac2f83f8073d835a502e477fb34.
- `python pass2-dedication-04-face-monitor.py` exit 0.
```
faces 32 edges 90 constant field {-5: 6, 5: 6, -2: 5, 2: 5, 0: 10}
hidden pairs 496 pair checks 2480 distances {1: 90, 2: 150, 3: 150, 4: 90, 5: 16}
31 zero readings 32 unverified total HOLD 32 tree edges 31 independent chord parameters 59 nonzero cycle support 8
scope: exact signed face list reconstruction; integer scalar cochains; not full F55, phase, raw edge identity or authority
```
Source comparison pin 9e5192de06324a5e8b7f619e4e8f7adb4c4a795d; F159 blob 923c620ccac7eefea1301799a05f0d541f343378; F157 blob 5a728b999d7bf74d517664df913afd57ad5d5db4; V3_86 blob 571f2a865d5c99e81ca28e418319a98b7e6df15b; F110 blob e984db0636459dae5e18c1d03bebf97e4ee69796. All source lists checked at pinned commit. Python reconstruction is explicit, not an extraction of Lean values, and tests are not independent CI. No runtime or main changes.