"""Bounded mechanism check, not a Native workload or performance benchmark."""
from pathlib import Path

def need(ok, reason):
    if not ok:
        raise ValueError(reason)
import hashlib
import importlib.util
import json
import os
import pickle
import sys
import tempfile
import threading
BASE = Path(__file__).resolve().parents[1]
SOURCES = BASE / 'candidate/research/minimal_core/integration'
ROOT = BASE / 'selforg_review'
FIXTURE = BASE / 'r23_inputs/artifact'

def load(name):
    path = SOURCES / name
    spec = importlib.util.spec_from_file_location('combined_' + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

def identity(path):
    data = path.read_bytes()
    return dict(path=str(path), bytes=len(data), sha256=hashlib.sha256(data).hexdigest(), blob=hashlib.sha1(b'blob ' + str(len(data)).encode() + b'\x00' + data).hexdigest())
aux_module = load('r66_r17_r8_wrapper_aux_cost_observer.py')
shared_module = load('r66_r17_r6_wrapper_cost_observer.py')
checkpoint_module = load('r66_r17_r8_parent_cost_checkpoints.py')
r15 = load('r66_r15_parse_slot_rebalance.py')
r10 = load('r66_r10_exact_memory_restoration.py')
memory = r10.memory_at(ROOT)
inputs = {name: (FIXTURE / name).read_bytes() for name in aux_module.INPUTS}
need(all((hashlib.sha256(data).hexdigest() == aux_module.INPUTS[name] for name, data in inputs.items())), 'combined_mechanism_check')
original_restore = memory.restore
original_loads, original_dumps = (json.loads, json.dumps)
capsule, distillation = memory.distill(inputs['memory-image.json'], json.loads(inputs['root-inventory.json']))
restore_args = (capsule, memory.h(capsule), aux_module.INPUTS['memory-image.json'])
expected = pickle.dumps(original_restore(*restore_args), protocol=5)
image = original_loads(inputs['memory-image.json'])
probe_value = image['objects'][sorted(image['objects'])[0]]
probe_expected = memory.mi.seal(probe_value)
summaries = []
for enabled in (True, False):
    r8 = load('r66_r8_overlap_aware_self_organization.py')
    r9 = load('r66_r9_selected_overlap_native.py')
    r6 = shared_module._load(ROOT / 'r6_observer_original_root/research/minimal_core/integration/r65_bounded_whole_cycle_native_r6.py', shared_module.R6_BLOB, 'combined_exact_R6')
    r8.CAP, r8.ENTRIES = (44 * 1024 * 1024, 448)
    parse_site = 'research/minimal_core/r23/memory_image.py'
    parse_sites = {str(ROOT / parse_site): parse_site}
    parse_memo = r15.PureJsonParseMemo(original_loads, sites=(parse_site,), max_entries=16, min_input_bytes=4096) if enabled else None
    callback_armed = False
    forced_shared_calls = 0
    clock = [0]

    def parse_dispatch(value, *args, **kwargs):
        global callback_armed, forced_shared_calls
        if not args and (not kwargs):
            frame = sys._getframe(1)
            try:
                site = parse_sites.get(frame.f_code.co_filename)
            finally:
                del frame
            result = parse_memo.parse(site, value) if site is not None else original_loads(value)
        else:
            result = original_loads(value, *args, **kwargs)
        if callback_armed:
            callback_armed = False
            clock[0] += checkpoint_module.POLICY['interval_ns']
            for _ in range(1024):
                need(memory.mi.seal(probe_value) == probe_expected, 'combined_mechanism_check')
                forced_shared_calls += 1
        return result
    if enabled:
        parse_memo.bind_dispatch(parse_dispatch)
    aux = aux_module.WrapperAuxCostObserver(r15, r10, parse_memo=parse_memo, parse_enabled=enabled).install()
    with tempfile.TemporaryDirectory() as temporary:
        context = dict(pid=os.getpid(), thread_id=threading.get_ident(), kind='old', mode='optimized' if sys.flags.optimize else 'normal', trial='candidate', mechanism_fixture_only=True)
        checkpoints = checkpoint_module.ParentCostCheckpoints(temporary, context, clock_ns=lambda: clock[0])
        checkpoints.bind_aux(aux)
        if enabled:
            json.loads = parse_dispatch
        selftest = r8.selftest(r6)
        need(selftest['cross_site_exact'] and selftest['typed_mutation_recomputed'] and selftest['invalid_refusal_unchanged'], 'combined_mechanism_check')
        shared = shared_module.SharedCostObserver(r8, r6, progress_callback=checkpoints.progress, progress_every=1024).install()
        checkpoints.bind(shared)
        r8.json = r9.JsonView(original_dumps)
        shared_memo = r8.Shared(r6, r9.R8_PLAN['minimum_key_bytes'])
        shared_dispatch = shared_module._dispatch(shared, r9, {str(ROOT / site): site for site in shared_module.SITES})
        json.dumps = shared_dispatch
        restore_memo = r10.RestoreMemo(memory)
        memory.restore = restore_memo
        try:
            callback_armed = enabled
            for _ in range(3):
                need(pickle.dumps(restore_memo(*restore_args), protocol=5) == expected, 'combined_mechanism_check')
            for _ in range(3):
                need(memory.mi.canonical(inputs['memory-image.json'], 'json') == image, 'combined_mechanism_check')
            if not enabled:
                clock[0] += checkpoint_module.POLICY['interval_ns']
                for _ in range(1024):
                    need(memory.mi.seal(probe_value) == probe_expected, 'combined_mechanism_check')
            need(restore_memo.active(), 'combined_mechanism_check')
            need(not enabled or parse_memo.active(), 'combined_mechanism_check')
            need(memory.restore is restore_memo, 'combined_mechanism_check')
            need(restore_memo.original is original_restore, 'combined_mechanism_check')
            need(restore_memo.report()['hits'] == 2, 'combined_mechanism_check')
            memory.restore = restore_memo.original
            restore_memo.cache.clear()
            json.dumps = original_dumps
            shared_memo.cache.clear()
            checkpoints.finish(False)
            shared_final, aux_final = (shared.report(), aux.report())
            rows = [original_loads(line) for line in checkpoints.path.read_bytes().splitlines()]
            checkpoint_module.validate_rows(rows, context)
            previous_shared = previous_aux = None
            for row in rows:
                shared_module.validate_report(row['wrapper_cost'], os.getpid(), expected_thread=threading.get_ident(), previous=previous_shared, expected_observer_blob=shared.observer_blob)
                aux_module.validate_report(row['wrapper_aux_cost'], os.getpid(), expected_thread=threading.get_ident(), previous=previous_aux, expected_observer_blob=aux.observer_blob)
                previous_shared, previous_aux = (row['wrapper_cost'], row['wrapper_aux_cost'])
            shared_module.validate_report(shared_final, os.getpid(), previous=previous_shared)
            aux_module.validate_report(aux_final, os.getpid(), previous=previous_aux)
            need(len(rows) == 3 and rows[-1]['terminal'], 'combined_mechanism_check')
            need(rows[-1]['wrapper_aux_cost']['pending_calls'] == aux_final['pending_calls'] == 0, 'combined_mechanism_check')
            if enabled:
                need(rows[1]['wrapper_aux_cost']['pending_calls'] == 1, 'combined_mechanism_check')
                need(rows[1]['wrapper_aux_cost']['metrics']['restore_memo']['pending'] == 1, 'combined_mechanism_check')
                need(forced_shared_calls == 1024, 'combined_mechanism_check')
                need(aux_final['metrics']['parse_memo']['calls'] == 3, 'combined_mechanism_check')
            else:
                need(all((row['wrapper_aux_cost']['pending_calls'] == 0 for row in rows)), 'combined_mechanism_check')
                need(aux_final['metrics']['parse_memo']['inclusive_cpu_ns'] is None, 'combined_mechanism_check')
            summaries.append(dict(parse_enabled=enabled, records=len(rows), intermediate_pending_calls=rows[1]['wrapper_aux_cost']['pending_calls'], terminal_pending_calls=aux_final['pending_calls'], all_source_and_runtime_guards_passed=True, real_original_Shared_progress_calls=shared_final['progress_calls'], progress_every=shared_final['progress_every'], parse_calls=aux_final['metrics']['parse_memo']['calls'], restore_calls=aux_final['metrics']['restore_memo']['calls'], original_parse_and_restore_active_before_cleanup=True, original_output_bytes_equal=True, Shared_final_entries=shared_final['original_shared_stats']['entries'], restore_final_entries=aux_final['original_restore_scalars']['entries'], actual_Native_trace=False, cost_or_speedup_claimed=False))
        finally:
            memory.restore = original_restore
            json.dumps, json.loads = (original_dumps, original_loads)
            shared.close()
            aux.close()
            checkpoints.close()
            if parse_memo is not None:
                parse_memo.clear()
        need(json.loads is original_loads and json.dumps is original_dumps, 'combined_mechanism_check')
        need(r10.RestoreMemo is aux.restore_class and r8.Shared is shared.original_class, 'combined_mechanism_check')
        need(not enabled or 'parse' not in vars(parse_memo), 'combined_mechanism_check')
source_names = ('r66_r17_r8_native_child_restoration.py', 'r66_r17_r8_parent_cost_checkpoints.py', 'r66_r17_r8_cost_audit.py', 'r66_r17_r8_wrapper_aux_cost_observer.py', 'r66_r17_r6_wrapper_cost_observer.py', 'r66_r15_parse_slot_rebalance.py', 'r66_r10_exact_memory_restoration.py', 'r66_r9_selected_overlap_native.py', 'r66_r8_overlap_aware_self_organization.py')
report = dict(schema='r66-r17-r8-combined-Wrapper-mechanism-check-v1', status='PASS', summaries=summaries, source_files=[identity(SOURCES / name) for name in source_names], inputs={name: dict(bytes=len(data), sha256=hashlib.sha256(data).hexdigest()) for name, data in inputs.items()}, capsule=dict(bytes=len(capsule), sha256=memory.h(capsule), construction='original fixed distill()'), forced_schedule='mechanism-only callback from parser dispatcher once during original R10 restore; real Shared 1024-call progress; checkpoint clock advanced deterministically', original_functions_modified=False, observed_Native_workload=False, original_native_oracle_executed=False, performance_certified=False, global_JSON_restored=True, no_additional_result_cache=True, workflow_static_scope='worker installation order and cleanup, separate auxiliary field, current parse choice and terminal pending gate inspected; pending post-cycle timer excluded')
print(json.dumps(report, sort_keys=True, separators=(',', ':')))
