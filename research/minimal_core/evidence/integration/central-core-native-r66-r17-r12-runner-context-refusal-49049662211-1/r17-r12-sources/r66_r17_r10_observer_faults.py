"""Source-bound targeted verification of the R10 observer's failure accounting."""
import importlib.util
import json
import os
from pathlib import Path
import sys
import threading

root = Path(sys.argv[1]).resolve()
sys.path[:0] = [str(root/'research/minimal_core/r3'), str(root/'research/minimal_core/r22')]
import typed_handoff_adapter as typed
import lifecycle_common as core

path = Path(__file__).resolve().with_name('r66_r17_r10_native_cost_observer.py')
spec = importlib.util.spec_from_file_location('r10_abnormal_observer', path)
observer = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = observer
spec.loader.exec_module(observer)

def need(value, why):
    if not value:
        raise AssertionError(why)

base = {'old_head':'old','successor_head':'new'}
policy = 'a'*64
keys = {'operator':b'o'*32, 'executor':b'e'*32}
receipt = {'policy':policy, 'parent':core.h(typed.seal(base)), 'op':'FADE',
           'role':'operator', 'data':{}, 'at':1, 'expires':10}
raw = typed.seal(receipt)
ref = core.h(raw)
row = (1,ref,raw,core.tag(keys['operator'],raw),2,
       core.tag(keys['executor'],typed.seal([policy,1,ref,2])))
value = [policy,1,ref,2]
expected = core.replay_rows(base,{},policy,keys,[row])
identity = {'pid':os.getpid(),'thread_id':threading.get_ident()}
results = {}

def replay():
    return core.replay_rows(base,{},policy,keys,[row])

def empty_stack(instance):
    need(instance._stack == [] and all(depth == 0 for depth in instance._depths.values()), 'stack_unwound')

instance = observer.NativeCostObserver(root,serializer_choice='SCOPED_FLAT_CHECKED').install()
try:
    sentinel = ValueError('classification sentinel')
    def failing_classification(*args, **kwargs):
        raise sentinel
    instance._serializer_helper.is_target = failing_classification
    need(replay() == expected, 'classification_original_fallback')
    empty_stack(instance)
    report = instance.report()
    need('serializer_classification_failure' in report['obstructions'], 'classification_obstruction')
    need(report['original_functions_always_called'] is True, 'classification_original_claim')
    seal = report['targets']['seal']['counters']
    need(seal['calls'] == seal['original_calls'] == seal['completed_calls'], 'classification_counts')
    results['classification_failure'] = {'calls':seal['calls'],'original_calls':seal['original_calls'],
        'active_depth':report['active_depth'],'obstruction':True,'original_output_preserved':True}
finally:
    del instance._serializer_helper.is_target
    instance.uninstall()

instance = observer.NativeCostObserver(root,serializer_choice='SCOPED_FLAT_CHECKED').install()
try:
    sentinel = ValueError('checked encoder sentinel')
    def failing_encoding(*args, **kwargs):
        raise sentinel
    instance._serializer_helper.try_encode = failing_encoding
    try:
        replay()
    except ValueError as error:
        need(error is sentinel, 'checked_exception_identity')
    else:
        raise AssertionError('checked_exception_missing')
    empty_stack(instance)
    report = instance.report()
    stats = report['serializer']
    need(stats['target_calls'] == stats['checked_exception_calls'] == stats['exceptions'] == 1,
         'checked_exception_counts')
    need(stats['original_calls'] == stats['fast_calls'] == 0, 'no_invented_serializer_calls')
    need('serializer_checked_exception' in report['obstructions'], 'checked_obstruction')
    need(report['original_functions_always_called'] is False, 'checked_original_claim')
    seal = report['targets']['seal']['counters']
    need(seal['calls'] == seal['original_calls'] + 1 and seal['exception_calls'] == 1,
         'actual_original_call_count')
    results['checked_exception'] = {'target_calls':stats['target_calls'],
        'checked_exception_calls':stats['checked_exception_calls'], 'original_calls':stats['original_calls'],
        'original_functions_always_called':report['original_functions_always_called'],
        'active_depth':report['active_depth'],'same_exception_object':True}
finally:
    del instance._serializer_helper.try_encode
    instance.uninstall()

cached = observer.acceptance_module()
cached.eligible = lambda value: False
def poisoned_factory(*args, **kwargs):
    raise ValueError('poisoned cached factory must not execute')
cached.AcceptanceSerialization = poisoned_factory
instance = observer.NativeCostObserver(root,serializer_choice='SCOPED_FLAT_CHECKED').install()
try:
    fresh = sys.modules['r66_r17_r10_bound_acceptance']
    need(fresh is not cached and fresh.eligible(value), 'fresh_exports')
    need(replay() == expected, 'fresh_actual_output')
    report = instance.report()
    need(report['serializer']['fast_calls'] == 1, 'fresh_candidate_used')
    observer.validate_report(report,identity)
    results['cached_module_mutation'] = {'fresh_module':True,'actual_fast_calls':1,'report_validated':True}
finally:
    instance.uninstall()

instance = observer.NativeCostObserver(root,serializer_choice='SCOPED_FLAT_CHECKED').install()
try:
    helper = instance._serializer_helper
    original_audit = helper.audit
    audit_count = [0]
    def counted_audit():
        audit_count[0] += 1
        return original_audit()
    helper.audit = counted_audit
    first = instance.report()
    need(audit_count[0] == 1, 'exactly_one_audit_first_report')
    observer.validate_report(first,identity)
    second = instance.report()
    need(audit_count[0] == 2, 'exactly_one_audit_second_report')
    observer.validate_report(second,identity,first)
    results['sparse_audit'] = {'reports':2,'helper_audit_calls':2,'report_validated':True}
finally:
    del helper.audit
    instance.uninstall()

print(json.dumps({'status':'PASS','optimize':sys.flags.optimize,
                  'observer_blob':observer.blob(path.read_bytes()), 'tests':results},sort_keys=True))
