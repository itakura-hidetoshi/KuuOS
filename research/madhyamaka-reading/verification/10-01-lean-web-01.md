# 10.01-lean-web-01

対象: [合成Lean](../lean/Ch10V01RolesDependenceSpeech.lean)。2026-12-13 JST、Lean Web v4.37.0-rc2、MathlibDemo 環境。

- Lean Web MathlibDemo.lean EOF 86:0; All Messages 10 info, 0 warning, 0 error
- エディタから完全コピーして検査入力と照合。UTF-8 3499 bytes、LF 85、末尾LFあり。
- 最終Git blob: `75a93e09857da500fb274864b6a5d57c825592b9`
- SHA-256: `3a55eaa8bd47d0b5b19bab12195765fd1150d74d3bcc32421305c0c6c0679c55`
- 初回は証明項の括弧と存在量化の型に起因する診断があった。修正後の全ソースを再検査し、最終版のみ記録。

`#print axioms` は全10件で依存公理なし。

- L76: `Ch10V01.distinct_roles_may_share_bearer`
- L77: `Ch10V01.role_separation_requires_local_contract`
- L78: `Ch10V01.distinct_with_bridge`
- L79: `Ch10V01.necessity_excludes_separability`
- L80: `Ch10V01.distinct_ids_can_be_inseparable`
- L81: `Ch10V01.a_local_feature_does_not_remove_dependence`
- L82: `Ch10V01.alternative_support_can_replace_particular_support`
- L83: `Ch10V01.discussion_without_intrinsic_endorsement`
- L84: `Ch10V01.conventional_acceptance_without_intrinsic_endorsement`
- L85: `Ch10V01.nonacceptance_does_not_refute_occurrence`

CLIの終了コード、独立CI、空OS統合試験は実施していない。哲学的命題や燃焼の一般法則の証明ではない。
