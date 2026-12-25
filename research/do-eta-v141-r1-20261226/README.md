# DO η on arbitrary directed sites

This returns to the v127 universal property. For arbitrary sites J and T in the same universe, restriction of cocontinuous pseudofunctors from stacks on J to stacks on T lands in the bicategory of admissible diagrams alone. The source and target sites may differ. No groupoid hypothesis or supplied weighted colimits are required in this case.

* Local equivalence and unique lifting of modifications hold for any target bicategory of the stated size. Essential surjectivity uses the construction of weights on admissible objects. The extension and recovery use v118 and v125, with weights supplied by v127 for stack targets and v66 for Cat.
* The Whitehead comparison provides a reverse pseudofunctor, unit, counit and both swallowtail identities. Recovery is by equivalence.
* For Cat-valued systems before localization, the remaining hypothesis is existence of an admissible higher localization factorization. This result does not construct such a factorization for arbitrary raw data.

No application modules or changes to C60 are included.

## Evidence

[Lean source](https://github.com/itakura-hidetoshi/KuuOS/blob/df75fd88525dac3531986f3d57f2246ec69387cc/formal/KUOS/Architecture/DependentOriginationEtaV141.lean) · [PR #4106](https://github.com/itakura-hidetoshi/KuuOS/pull/4106) · [Sandbox and independent certification](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51857666659) · [Governance](https://github.com/itakura-hidetoshi/KuuOS/actions/runs/51858698480)

Source SHA-256 `1a91d934c06ad495965340ce29cd0d4756d532cd78c371940567acbba0b09c5c`

Receipt digest `9bebd37f5c62e098099fc9837cf7076615f712237961930e4512df04d2fae2f4`

The receipt records the pre-publication state. The merged source matches its candidate blob. See publication.json for integration, repairs and automatic checks.
