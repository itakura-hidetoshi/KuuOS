# 第二巡 帰敬偈01 — 実Lean・実Python隔離検査

2027-01-02 19:00 JST 第444回。

## Lean
- Lean 4.30.0-rc2、commit 3dc1a088b6d2d8eafe25a7cd7ec7b58d731bd7cc、公式アーカイブ SHA256 5b51625f154f0a13b37bd892f1d95f79e9fd5b9f0d095b4126215ee2bc8dbe86 照合成功。
- source 673021d712f6c13fb5e0d17e928c4614682a0ef7、blob 34ba6f3efd3284660bc1eff9dc0c11bc75961b38、SHA256 4453f1e14514a722806f745854aac16426b2f7f7e0900aed4d3e766693f0ccd8。GitHub再取得一致。
- `lean -DwarningAsError=true Pass2Dedication01.lean` exit 0、36定理、公理なし23、propext10、Classical.choice2、propext+Quot.sound1。sorryAx・新規公理なし。共通手段からの非構成的選択には Classical.choice を明示。

```text
"4.30.0-rc2"
'Madhyamaka.Pass2Dedication01.typed_correct' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.choose_injective' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.different_reason_different_action' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.one_action_not_both' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.generic_no_decoder' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.guessed_reason_correct_iff' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.generic_at_most_one' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.generic_hold_zero' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.typed_all_six' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.no_observed_policy_of_disjoint_fiber' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.full_reason_policy_exists' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.refinement_transfers_policy' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.retrieval_suffices' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.same_legacy_key' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.different_reason_key' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.before_after_different' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.different_next_action' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.legacy_key_not_injective' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.legacy_dedup_not_reason_dedup' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.reason_key_still_stale' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.version_key_differs' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.version_key_injective' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.no_hint_holds' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.own_hint_correct' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.wrong_context_holds' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.wrong_basis_holds' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.old_hint_after_change_holds' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.wrong_reason_same_stamp_not_certified' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.no_execution_authority' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.matching_hint_not_authority' depends on axioms: [propext]
'Madhyamaka.Pass2Dedication01.hold_not_denial_of_proposition' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.policy_implies_common' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.common_implies_policy' depends on axioms: [Classical.choice]
'Madhyamaka.Pass2Dedication01.policy_iff_common' depends on axioms: [Classical.choice]
'Madhyamaka.Pass2Dedication01.generic_can_be_adequate_with_shared_action' does not depend on any axioms
'Madhyamaka.Pass2Dedication01.pairwise_choices_not_global' depends on axioms: [propext, Quot.sound]
EXIT=0
34ba6f3efd3284660bc1eff9dc0c11bc75961b38
4453f1e14514a722806f745854aac16426b2f7f7e0900aed4d3e766693f0ccd8  Pass2Dedication01.lean
```

## Python 隔離照合
現行正本 commit 850bcf01544eed66829d382bfbf37ca1b71603f3. 取得した原ファイルの Git blob を実際に照合してコピー。PhaseBank.compare と v0.21 の純粋関数を用いた。shadow.observe の必要な packet フィールドは再現し、元の shadow runner/v0.22 全体を実行したとはしない。native v0.22 は build/apply を v0.21 から直接 import している。実行権限・状態ストア・実データの変更なし。候補の単純な辞書は事前指定した合成ケース用。真の障害解消ではなく第一の問の選択を評価する。初期盤面・mission fixture は元の scenarios._fixture を利用。

| exact source | git blob |
|---|---|
| research/minimal_core/kansho_release/phase_axes.py | 7d07676234149605b909a6c66492c538c2c8ede6 |
| research/minimal_core/kansho_release/shadow.py (読解のみ) | 9ca5f66fb62b116c4ce8a769f84a00fbb91634db |
| runtime/kuuos_autonomous_mission_cycle_kernel_v0_22.py (読解のみ) | 133eff5425144daa5b0183675db50afe2ebbd7ed |
| runtime/kuuos_observation_belief_state_kernel_v0_21.py | bd28f7f98ef0bafc767603b96ce2a893a09268bc |
| runtime/kuuos_observation_belief_state_scenarios_v0_21.py | 6be3e8dab11b635b14bf0a157798ac786541721f |
| runtime/kuuos_mission_contract_types_v0_20.py | 08546c89faf223abc0d21f0504c02ab2fc481a47 |
| runtime/kuuos_mission_state_v0_20.py | 36eef4bbdd71a2d29e90cfc75f1a9bf914e962a5 |
| runtime/kuuos_observation_belief_state_store_v0_21.py (importのみ) | 584669031ad9712bedf0b654f7520f05087f0f74 |

[probe](pass2-dedication-01-probe.py) commit 7e72ce9a5e9c8071d6008e0997910d3e974b5fdd、blob eb6b5bc96cefc20b9d026d12a01624f02a98f970、SHA256 042b7cd5647acfdabe12da1c3a722adb34f3e4d60a8ec54b793dcd1ba3cc60ca。再取得一致。
再現手順：上記固定版のファイルを隔離作業ディレクトリへ取得し同じ相対配置のまま、当該 probe をそこに置き `PYTHONDONTWRITEBYTECODE=1 python pass2_dedication01_probe.py`。結果 exit 0。6ケースの実要求 digest が同じで state digest は6種類、同じ claim/status の連続観測で最初の要求が更新されない。真の再観測／予算権限は合成例で明示的に供給している。比較対象は request-only であり、state/raw を利用できる実装一般との優劣を意味しない。

```text
{
  "cases": [
    {
      "axes": [],
      "chosen": "read_row",
      "label": "row",
      "needed": "read_row",
      "reason": "observe missing row",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "f1f423877aa9099dd69adce160480b1be99d5a486f8845e9e5d8c5ecc0ee4614",
      "status": "NO_DATA"
    },
    {
      "axes": [],
      "chosen": "read_phase",
      "label": "phase",
      "needed": "read_phase",
      "reason": "observe missing phase",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "e7811aa20ad00c0a1f7af1bffa1640eec377bb11a6d1a0a8a2404dcb90f8ae3b",
      "status": "NO_DATA"
    },
    {
      "axes": [],
      "chosen": "align_window",
      "label": "length",
      "needed": "align_window",
      "reason": "align window lengths",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "de33fe2b658ae99e13030ff3490e5b569769cef57c23029722f8f661eeefa2b0",
      "status": "HOLD"
    },
    {
      "axes": [],
      "chosen": "ask_budget",
      "label": "budget",
      "needed": "ask_budget",
      "reason": "resume with additional budget",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "6a89239c3b3e5b6c6f9519e411826ebf54f91eed08163b862a2d5fdeb3e92e0f",
      "status": "HOLD"
    },
    {
      "axes": [],
      "chosen": "new_context",
      "label": "context",
      "needed": "new_context",
      "reason": "seek a different context",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "bc6c98e7f85c3d1ae89d250cdb3246929cac037016f9e8a3f4ac8baa606692d9",
      "status": "HOLD"
    },
    {
      "axes": [
        1,
        2,
        3,
        4
      ],
      "chosen": "new_test_family",
      "label": "family",
      "needed": "new_test_family",
      "reason": "seek a different test family",
      "request_digest": "37415ac06a7c6605b0b3c9d7c0215c1a9134ce2e20f83db578758b10f99a52d3",
      "state_digest": "ea2f95cc79c7a6648454ec0676c59e7fd92d1d3a44dcdfc3a7576d08e4402444",
      "status": "HOLD"
    }
  ],
  "exact_replay_preserved": true,
  "followups": [
    {
      "added_axes": 1,
      "label": "row",
      "total_evaluated": 1
    },
    {
      "added_axes": 1,
      "label": "phase",
      "total_evaluated": 1
    },
    {
      "added_axes": 1,
      "label": "length",
      "total_evaluated": 1
    },
    {
      "added_axes": 1,
      "label": "budget",
      "total_evaluated": 1
    },
    {
      "added_axes": 1,
      "label": "context",
      "total_evaluated": 1
    },
    {
      "added_axes": 5,
      "label": "family",
      "total_evaluated": 5
    }
  ],
  "generic_fixed_query_type": {
    "align_window": 1,
    "ask_budget": 1,
    "new_context": 1,
    "new_test_family": 1,
    "read_phase": 1,
    "read_row": 1
  },
  "positive_control": "observed_positive/no_request",
  "raw_recompute_correct": 6,
  "request_grants_execution": false,
  "sequential_observation_count": 2,
  "sequential_old_request_unchanged": true,
  "typed_correct": 6,
  "unique_request_digests": 1,
  "unique_state_digests": 6,
  "wrong_permuted_correct": 0
}
EXIT=0
eb6b5bc96cefc20b9d026d12a01624f02a98f970
042b7cd5647acfdabe12da1c3a722adb34f3e4d60a8ec54b793dcd1ba3cc60ca  pass2_dedication01_probe.py
```
