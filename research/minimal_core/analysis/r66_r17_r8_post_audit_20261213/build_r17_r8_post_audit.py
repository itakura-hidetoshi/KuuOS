"""Append-only report from fixed R8 saved bytes; no Native execution."""
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent
EVIDENCE = BASE / "r17-r8-result"
DEST = BASE / "candidate/research/minimal_core/analysis"
NAME = "r66_r17_r8_native_cost_post_audit_20261213"
PACKET = "r66_r17_r8_post_audit_20261213"
REPO = "https://github.com/itakura-hidetoshi/KuuOS"
CANDIDATE = "16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1"
SAVED = "4ab017693add2117133e29dbfe50fa5fa1cf2d38"
PREFIX = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r8-inner-cost-observation-49010524025-1"


def read(path):
    return json.loads(path.read_bytes())


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def binding(path):
    data = path.read_bytes()
    return dict(path=str(path.relative_to(BASE)), bytes=len(data),
                sha256=hashlib.sha256(data).hexdigest(),
                git_blob=hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest())


def put(path, data):
    with path.open("xb") as stream:
        stream.write(data)


def main():
    audit = read(BASE / "r17_r8_artifact_byte_audit.json")
    scope = read(BASE / "r17_r8_diagnostic_scope_crosscheck.json")
    receipt = read(BASE / "r17_r8_receipt.json")
    result = read(EVIDENCE / "r66-r17-result.json")
    cost = read(EVIDENCE / "r66-r17-r8-cost-audit.json")
    child = read(EVIDENCE / "r66-r17-child-live-plan.json")
    parse = read(EVIDENCE / "r66-r17-r5-parse-choice-admission.json")
    post = read(EVIDENCE / "r66-r17-r8-post-cycle-cpu.json")
    native_findings = read(BASE / "r17_r8_native_inner_findings.json")
    wrapper_findings = read(BASE / "r17_r8_wrapper_research_findings.json")
    terminal = read(BASE / "r17_r8_terminal_mcp_observation.json")
    current = read(BASE / "r17_r8_post_audit_current_refs.json")
    crash = read(BASE / "r17_r8_crash_prefix_review.json")
    need(audit["status"] == audit["CRC"] == "PASS"
         and audit["sha256_matches"] == audit["git_blob_matches"]
         == audit["extracted_byte_matches"] == audit["artifact_files"] == 1406
         and audit["git_files_including_receipt"] == 1407
         and audit["pins"]["evidence_commit"] == SAVED
         and audit["pins"]["tested_head"] == CANDIDATE, "R8 byte audit scope")
    need(receipt["status"] == result["status"] == "R66_R17_R8_CANDIDATE_NATIVE_FAILURE"
         and result["obstructions"] == ["candidate_not_complete_under_original_limits"]
         and cost["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED"
         and cost["pairs"] == native_findings["validated_pairs"] == 8
         and scope["status"] == "PASS", "R8 result scope")
    need(terminal["run"]["status"] == terminal["job"]["status"] == "completed"
         and terminal["run"]["conclusion"] == terminal["job"]["conclusion"] == "failure"
         and terminal["run"]["head_sha"] == CANDIDATE, "terminal MCP binding")
    need(current["main_ref"]["object"]["sha"] == receipt["observed_main"]
         and current["protected_pr"]["state"] == "open"
         and current["protected_pr"]["draft"] is True, "canonical and protected refs")
    need(post["measurement"]["command_returncode"] == 1
         and post["measurement"]["measured_post_cycle_waited_CPU_ns"] == 1028325000
         and post["measurement"]["wait4_CHILDREN_consistent"] is True
         and post["measurement"]["wait4_CHILDREN_added_together"] is False,
         "failed finish CPU scope")
    rows = []
    for trial, mode in (("control", "normal"), ("candidate", "normal"),
                        ("candidate", "optimized"), ("control", "optimized")):
        c = result["cycle_records"][trial][mode]
        need(c["status"] == "CENSORED_CPU_BUDGET" and c["refusal"] == "CPU_BUDGET"
             and c["completed_workload_cpu"] is False and c["censored_workload_cpu"] is True
             and c["drained"] is True and c["inner_exit_code"] == -9
             and c["cpu_limit_usec"] == 180000000 and c["wall_limit_ns"] == 240000000000,
             "original cycle limit retained")
        rows.append(dict(trial=trial, mode=mode, observed_cpu_usec=c["total_cpu_usec"],
                         elapsed_ns=c["elapsed_ns"], status=c["status"],
                         completed_workload_cpu=False, original_native_oracle_completed=False,
                         cpu_limit_usec=c["cpu_limit_usec"], wall_limit_ns=c["wall_limit_ns"],
                         kill_issued=c["kill_issued"], drained=c["drained"],
                         inner_exit_code=c["inner_exit_code"], cycle_sha256=c["cycle_sha256"]))
    for flag in ("candidate_certified", "candidate_original_native_oracle_completed",
                 "control_original_native_oracle_completed", "full_original_native_oracle_completed",
                 "full_adoption_gate_satisfied", "performance_certified", "current_main_certified",
                 "independent_runner_certified", "execution_permission", "authority"):
        need(result[flag] is False, "no promotion:" + flag)
    support = [
        "audit_native_artifact_bytes.py", "r17_r8_byte_audit_spec.json",
        "r17_r8_artifact_byte_audit.json", "r17_r8_mcp_raw_bundle.json",
        "r17_r8_mcp_fixed_bindings.json", "r17_r8_fixed_candidate_observations.json",
        "r17_r8_terminal_mcp_observation.json", "r17_r8_post_audit_current_refs.json",
        "r17_r8_completed_job.log", "audit_r17_r8_post_cycle_saved.py",
        "r17_r8_diagnostic_scope_crosscheck.json", "review_r17_r8_crash_prefix.py",
        "r17_r8_crash_prefix_review.json", "native_integration/analyze_r17_r8_inner_costs.py",
        "r17_r8_native_inner_post_audit.json", "r17_r8_native_inner_findings.json",
        "selforg_review/analyze_r17_r8_wrapper_aux_costs.py",
        "r17_r8_wrapper_aux_post_audit.json", "r17_r8_wrapper_research_findings.json",
        "r17_r8_saved_report_auditor_invalidation.json",
        "r17_r8_saved_report_reader_superseded_84b9fb6d.py",
        "r17_r8_saved_report_auditor_preparation.json", "build_r17_r8_post_audit.py",
    ]
    manifest = [dict(source=binding(BASE / name),
                     saved_path="research/minimal_core/analysis/" + PACKET + "/" + Path(name).name)
                for name in support]
    report = dict(
        schema="r66-r17-r8-native-cost-post-audit-v1",
        written_at_UTC=datetime.now(timezone.utc).isoformat(), user_facing_date_JST="2026-12-13",
        status="SANDBOX_FAILURE_SAVED_COST_PREFIXES_VALIDATED",
        repository="itakura-hidetoshi/KuuOS", research_branch="research/minimal-core-v9-r17-native-cycle-20261208",
        pins=audit["pins"], source_root=receipt["fixed_execution_root"],
        source_tree=receipt["fixed_execution_tree"], observed_main=receipt["observed_main_at_publication"],
        observed_main_tree=receipt["observed_main_tree"], fixed_root_differs_from_main=True,
        run_id=49010524025, job_id=150748302890, runner=receipt["runner"], boot=receipt["boot"],
        terminal_run_status=terminal["run"]["status"], terminal_run_conclusion=terminal["run"]["conclusion"],
        run_last_updated_UTC=terminal["run"]["updated_at"],
        run_last_updated_JST="2026-12-13T03:53:42+09:00",
        byte_audit_input_CI_status_was_preterminal=audit["CI_status"],
        byte_audit_input_CI_conclusion_was_preterminal=audit["CI_conclusion"],
        terminal_CI_observation_is_separate=True,
        evidence_commit=SAVED, evidence_commit_is_not_formal_integration=True,
        byte_audit={k: v for k, v in audit.items() if k not in ("members", "pins")},
        cycles=rows, saved_result=result,
        measurement_boundary=dict(
            cycle="R65 outer whole-cycle cgroup CPU, including in-cycle workers, observers, checkpoints and outer monitor",
            post_cycle_audit_added_to_cycle_limit=False, training_heldout_and_publication_in_cycle=False,
            post_cycle_CPU_ns=1028325000, post_cycle_CPU_kind="waited failed finish plus measured launcher SELF",
            full_original_Native_oracle_CPU_ns=None,
            full_original_Native_oracle_CPU_status="NO_DATA_NOT_EXECUTED_AFTER_CANDIDATE_CENSOR",
            R16_R2_external_observer_launcher_upper_bound_is_identical_measurement=False,
            CI_step_wall_time_is_CPU=False, observer_total_overhead_ns=None,
            observer_total_overhead_status="NO_DATA_NOT_SEPARATELY_MEASURED",
            full_CI_pipeline_CPU_ns=None),
        post_cycle_measurement=post,
        original_native=dict(candidate_two_mode_oracle_completed=False, control_two_mode_oracle_completed=False,
            full_oracle_executed_by_post_audit=False, original_resource_limits_retained=True,
            original_crash_prefix_crosscheck=crash,
            crash_prefix_is_not_full_oracle=True,
            HOLD_r57_message_domain="Consistent with intentional old-service death after actual read and before completion; not classified as a new root failure.",
            failure="All four outer cycles reached the original CPU cap; finish rejected incomplete candidate before the full original oracle."),
        self_organization=dict(canonical_evaluator="runtime/kuuos_self_organization_cycle_v0_78.py",
            canonical_evaluator_blob="143209ae860586c251a05681093d23886ae9a005",
            current_runner_train_freeze_and_heldout=True, child_selected=child["selected"],
            child_config=child["selected_config"], child_finite_candidates=child["configuration_matrix"],
            child_NO_CHANGE_permitted=child["no_change_permitted"],
            child_input_disjoint=child["input_disjoint"], child_workload=child["workload"],
            budget=child["budget"], resource_contract=child["resource_contract"],
            parse_selected=parse["selected"], parse_enabled=parse["parse_enabled_for_future_trial"],
            parse_actual_heldout=wrapper_findings["parse_choice"],
            selection_is_not_adoption=True, active_now=False, future_only=True),
        cost_observations=dict(parent_child_pairs=cost["pairs"], parent_records=cost["parent_records"],
            child_records=cost["child_records"], native=native_findings, wrapper=wrapper_findings,
            Native_thread_and_Wrapper_process_CPU_added=False,
            Shared_and_auxiliary_CPU_added=False, seal_contexts_added_twice=False,
            whole_wrapper_outside_shared_attribution="NO_DATA",
            exact_new_seal_input_sequence="NO_DATA_NOT_CAPTURED_BY_R8",
            exact_new_seal_repetition="NO_DATA_NOT_CAPTURED_BY_R8",
            prospective_seal_cache_gain="NO_DATA_NOT_EVALUATED",
            old_and_fresh_prefixes_are_complete_cycles=False),
        preserved_obstructions=dict(current=result["obstructions"],
            earlier_R7_control_optimized_censor_and_135_failure_not_retracted=True,
            R15_current_parse_NO_CHANGE_not_overridden=True,
            local_reader_correction=read(BASE / "r17_r8_saved_report_auditor_invalidation.json"),
            local_combined_harness_optimized_assert_correction_already_in_candidate=True),
        next_research=dict(status="SOURCE_REVIEW_IN_PROGRESS_NOT_IMPLEMENTED_OR_CERTIFIED",
            objective="Extend existing canonical self-organization to pure Native seal serialization where exact conditions hold.",
            source_reuse="Review existing R66 R9/R8 Shared and fixed R65 R6 fast_key before introducing a new cache implementation.",
            trace_requirement="Use exact R23-derived constructor or separately bound saved replay inputs; label constructed repetition and do not call it live chronology.",
            candidate_requirements=["NO_CHANGE plus finite common byte and entry allocations",
                "Native child owner PID/thread; no inherited or transferred cache results",
                "Exact immutable key bytes, before/after input stability, original codec/source contract",
                "Periodic original full recomputation; exception and unsupported input fallback",
                "Same-runner both-mode frozen selection and unused input reevaluation",
                "Completed original full-cycle comparisons, semantic equality, 180 CPU/240 wall limits and 135 CPU goal"],
            replay_rows_authentication_Gate_SQLite_locks_file_reads_operations_not_cached=True,
            total_cache_budget_bytes=67108864, total_cache_budget_entries=512,
            local_speedup_alone_admits_candidate=False, Sandbox_success_before_independent=True),
        supporting_files=manifest,
        independent_certification_started=False, independent_runner_certified=False,
        full_adoption_gate_satisfied=False, performance_certified=False, current_main_certified=False,
        native_qualification_certified=False, authority=False, execution_permission=False,
        production_activation=False, protected_PR_1558=dict(state="open", draft=True, changed_by_this_work=False),
        benchmark_or_native_reexecution_performed_by_this_post_audit=False)
    DEST.mkdir(parents=True, exist_ok=True)
    put(DEST / (NAME + ".json"), (json.dumps(report, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode())

    row_by = {r["coordinate"]: r for r in native_findings["rows"]}
    a, b = row_by["candidate-normal-old"], row_by["candidate-optimized-old"]
    nf, of = row_by["candidate-normal-fresh"], row_by["candidate-optimized-fresh"]
    ws = wrapper_findings["rows"]
    lines = ["# R66 R17 R8 Native CPU Post Audit — 2026-12-13", "",
        "## 結果", "",
        "**SANDBOX FAILURE。保存された費用観測の監査はPASS。** 候補・対照の通常実行と最適化実行は全4条件で180 CPU秒に到達し、未完了のまま打ち切られた。監査処理はこの未完了を拒否した。採用・別runner独立認証・現行mainでの実行資格は成立していない。", "",
        f"[Sandbox run]({REPO}/actions/runs/49010524025) · [保存証拠]({REPO}/tree/{SAVED}/{PREFIX}) · [候補commit]({REPO}/commit/{CANDIDATE})", "",
        "最終CI更新：2026-12-13 03:53:42 JST。1406ファイルのSHA-256・Git blob・容量・展開後実バイト照合とZIP CRCは全件PASS。receiptを含むGit側は1407ファイル。", "",
        "実バイト監査の入力は証拠保存後・CI終端反映前に取得した。監査ファイルのCI in_progress/nullを上書きせず、別のGitHub MCP再観測にcompleted/failureを保存した。", "",
        "## 固定値", "", "| 項目 | 固定値 |", "| --- | --- |",
        f"| candidate | `{CANDIDATE}` |", f"| candidate tree | `{audit['pins']['tested_tree']}` |",
        f"| evidence commit | `{SAVED}` |", f"| evidence subtree | `{audit['pins']['evidence_subtree']}` |",
        f"| Native root | `{receipt['fixed_execution_root']}` |",
        f"| observed main | `{receipt['observed_main']}` |",
        f"| Runner | `{receipt['runner']}` |", "| Run / Job | 49010524025 / 150748302890 |",
        "| Artifact | 16632962847 / 7,042,103 bytes |",
        f"| Artifact SHA-256 | `{audit['pins']['zip_sha256']}` |",
        f"| Receipt blob | `{audit['pins']['receipt_git_blob']}` |", "",
        "固定Native rootとmainは異なる。ソース互換性・観測成功・現在資格は別の条件である。mainは今回の再観測でも維持され、保護PR #1558はOpen・Draft。", "",
        "## 周期全体の資源結果", "", "| 条件 | 打切り時CPU秒 | 経過秒 | 結果 |", "| --- | ---: | ---: | --- |"]
    for r in rows:
        lines.append(f"| {r['trial']} / {r['mode']} | {r['observed_cpu_usec']/1e6:.6f} | {r['elapsed_ns']/1e9:.9f} | CPU_BUDGET |")
    lines += ["", "全条件でkillとdrainを記録した。これらは打切りまでの費用であり、完成した同一処理量の比較ではない。候補の通常・最適化がともに完了していないため、元のNative検証一式は実行されていない。135 CPU秒の追加目標も未達であり、上限の緩和はしていない。", "",
        "## Native内部の費用", "",
        "8組の親子PID・thread・boot・source・plan・元のNative文脈との結合を確認した。親226記録、child236記録。Nativeの7対象とsealの4文脈は、保存prefix内で区間の入れ子を除いて集計した。", "",
        "| 候補childの観測prefix | seal呼出数 | seal自己CPU秒 | 7対象自己CPU中の割合 |", "| --- | ---: | ---: | ---: |"]
    for label,r in [("旧Service・通常",a),("旧Service・最適化",b),("新Service・通常",nf),("新Service・最適化",of)]:
        lines.append(f"| {label} | {r['targets']['seal']['calls']:,} | {r['targets']['seal']['self_CPU_ns']/1e9:.9f} | {r['seal_self_CPU_percent_of_seven_target_self']:.2f}% |")
    lines += ["", "約54%という割合の分母は観測した7対象の自己CPU合計であり、Nativeプロセス全体や周期全体ではない。旧Serviceは意図的異常終了、新Serviceは資源打切り前のprefixである。seal内の4文脈はseal合計の内訳であり、再加算しない。", "",
        "sealは型検査後の固定JSON設定による直列化である。入力はmutableなdict/listを含み得る。R8は入力値も重複数も記録していないため、呼出数からcache hit数や削減可能CPUを推定しない。各呼出のguard・観測器bookkeeping全費用も独立には計測していない。", "",
        "## Wrapper側と自己組織化の選択", "",
        "R15 parse候補は通常heldoutの2順序で5%改善を満たさず、ROLLED_BACK / NO_CHANGEとなった。parse memo CPUは0ではなくNO_DATA（無効化されたmemoのCPUがNone）。直接JSON解析とmutable copyの費用は未帰属である。", "",
        "| 通常heldout | 候補CPU ns | 元処理CPU ns | 5%条件 |", "| --- | ---: | ---: | --- |",
        "| 観測順 | 18,595,533 | 19,511,397 | 不成立 |",
        "| 逆順 | 19,479,046 | 19,760,066 | 不成立 |", "",
        "R15 heldoutはイベントの分割であり、input_disjointはfalse。Native Archive候補のkeyに基づく分離（14 train / 11 heldout）とは区別する。Native候補は4 MiB・32 entries・16 hitごとの元処理再確認が選ばれた。ただし評価は正確なR23原本と明示的な反復スケジュールを使っており、実Native時系列そのものではない。", "",
        "| 旧Service候補Wrapper | 通常CPU秒 | 最適化CPU秒 |", "| --- | ---: | ---: |",
        f"| restore memo | {ws['candidate-normal-old']['restore_inclusive_cpu_ns']/1e9:.9f} | {ws['candidate-optimized-old']['restore_inclusive_cpu_ns']/1e9:.9f} |",
        f"| Shared inclusive | {ws['candidate-normal-old']['Shared_inclusive_CPU_ns']/1e9:.9f} | {ws['candidate-optimized-old']['Shared_inclusive_CPU_ns']/1e9:.9f} |",
        f"| process since install | {ws['candidate-normal-old']['process_cpu_since_install_ns']/1e9:.9f} | {ws['candidate-optimized-old']['process_cpu_since_install_ns']/1e9:.9f} |", "",
        "復元memoは各660回、654 hit、6 miss。Sharedとauxは観測区間が重なり得るため加算しない。Wrapperはprocess CPU、Nativeはowner-thread CPUであり、同一時計の排他的測定とは扱わない。processからSharedを引いた差もJSON費用と認定しない。", "",
        "R7とR8ではrunnerもparseの採否も異なる。周期差を観測器の因果的な退行またはNativeの高速化として認証しない。共通予算は64 MiB / 512 entriesを維持する。", "",
        "## 周期後検証CPU", "",
        "waited finish側1.027946 CPU秒と計測中launcher SELF 0.000379 CPU秒を計上し、合計1.028325 CPU秒、経過1.040159437秒を観測した。wait4とRUSAGE_CHILDRENは同じ範囲として照合し、二重計上しない。元のexit 1を保持した。", "",
        "これは費用prefix監査と候補未完了の検出までの費用であり、未実行の元のNative検証一式の費用ではない。元の周期180 CPU秒に付け替えず、CI全体CPUとも呼ばない。訓練・heldout・起動前source検査・記録write・台帳公開等は別範囲。", "",
        "## 保持した障害", "",
        "- 全4条件のCPU_BUDGETと候補未完了。R7以前の失敗・135秒未達も撤回しない。",
        "- R15の当該runnerでのNO_CHANGE。不採用を強制解除しない。",
        "- 保存報告reader準備版が旧R6のcost filenameを参照していた。実R8読取前に固定R8 OUTPUTへ修正し、旧source実バイト・無効化理由・修正sourceを併せて保存した。CI候補や測定結果の書換えはない。",
        "- ローカルcombined harnessのassertが-Oで省略される問題は候補作成時に既に無効化・修正済み。旧・修正版を保持する。", "",
        "ログ内のHOLD:r57_message_domainは、実読取後・完了前の旧Service異常終了試験と整合する。実checkpoint10834 bytes/9行、intentのみ、completionと成功返信なし、Service -9、旧worker WORKER_NONZEROを4条件で限定照合した。この照合をNative検証一式の成功に昇格させない。", "",
        "## 次の候補に必要な条件", "",
        "高費用の純粋seal部分を、既存のR66 R9/R8 Sharedと固定R65 R6 fast_keyを参照して検討する。replay_rows・authenticate・現在資格判定そのものは再利用しない。正確なR23からの実constructor呼出や保存replay入力を使い、反復スケジュールと実時系列を区別する。", "",
        "Native child自身のPID/thread、厳密key bytes、入力の前後一致、固定source/codec/JSON設定、定期完全再計算、非対応・例外時の元処理へのfallbackを保持する。Wrapperとchildの有限配分候補は共通64 MiB/512 entries内で評価し、NO_CHANGEを残す。未使用入力で再評価した後、同一runnerの通常・最適化の完成周期で比較する。180 CPU/240経過秒と135 CPU秒目標、元のNative意味検証が成立して初めて採用へ進む。", "",
        "次候補はこの監査保存時点ではsource review中であり、未実装・未認証。R8の失敗監査を成功認証として引き継がない。", "",
        f"[詳細JSON]({NAME}.json)と[{PACKET}]({PACKET}/)に、読取器・全バイト監査・MCP固定応答・実ログ・限定照合・無効化した準備版を保存する。", "",
        "Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.", ""]
    put(DEST / (NAME + ".md"), "\n".join(lines).encode())
    folder = DEST / PACKET
    folder.mkdir()
    for entry, name in zip(manifest, support):
        put(folder / Path(name).name, (BASE / name).read_bytes())
    paths = [str(p.relative_to(BASE / "candidate")) for p in [DEST/(NAME+".json"), DEST/(NAME+".md")]
             + sorted(folder.iterdir())]
    put(BASE / "r17_r8_post_audit_files.json", (json.dumps(paths, indent=2)+"\n").encode())
    print(json.dumps(dict(files=len(paths), bytes=sum((BASE/"candidate"/p).stat().st_size for p in paths),
                         report=binding(DEST/(NAME+".json")), markdown=binding(DEST/(NAME+".md")))))


if __name__ == "__main__":
    main()
