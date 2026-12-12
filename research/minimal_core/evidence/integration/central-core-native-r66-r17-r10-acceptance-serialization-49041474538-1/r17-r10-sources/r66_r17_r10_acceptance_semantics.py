"""R10 fixed-source acceptance semantics; local/CI mechanism, not Native admission.

Usage: python [-O] r66_r17_r10_acceptance_semantics.py FIXED_ROOT R23_ZIP
The fixed source files are read only. Mutation checks use disposable exact copies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import threading
import zipfile

HERE = Path(__file__).resolve()
HELPER = HERE.with_name('r66_r17_r10_acceptance_serialization.py')
HELPER_BLOB = '221528f7f25975945047eba0e6bf8cd0031310d8'
FIXED_ROOT = '78697db8eae1471c7291e5d3c8d204175c529a73'
R23_SHA256 = 'ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05'
SOURCES = {
    'typed_handoff_adapter.py': ('r3', '2bb836f8c4970adc56c27d18b465452046af6093'),
    'lifecycle_common.py': ('r22', '2724d61bf605936d6fed48715a5c9215791dc265'),
    'memory_image.py': ('r23', '558ea0c5707d87ec90b36b8e6944f6f909f1cfce'),
}

def blob(value):
    return hashlib.sha1(b'blob ' + str(len(value)).encode() + b'\0' + value).hexdigest()

def historical_inputs(zpath, codec, seal):
    data = zpath.read_bytes()
    need(hashlib.sha256(data).hexdigest() == R23_SHA256, 'exact_R23_archive')
    with zipfile.ZipFile(zpath) as archive:
        need(archive.testzip() is None and len(archive.namelist()) == 12, 'R23_structure')
        image = json.loads(archive.read('memory-image.json'))
        inventory = json.loads(archive.read('root-inventory.json'))
        need(len(inventory) == 25, 'R23_root_count')
        roots = {key: codec.unpack(image, key, entry['sha256']) for key, entry in inventory.items()}
    train, held = [], []
    for key, data in roots.items():
        if not key.startswith('r22-') or not key.endswith('/journal'):
            continue
        rows = [json.loads(line) for line in data.splitlines()]
        need(len(rows) == 12, 'historical_row_count')
        target = train if key.startswith('r22-first-') else held
        for row in rows:
            need(hashlib.sha256(seal(row['body'])).hexdigest() == row['ref'], 'historical_ref')
            target.append([row['body']['policy'], row['seq'], row['ref'], row['accepted_at']])
    train_keys = {seal(value) for value in train}
    held = [value for value in held if seal(value) not in train_keys]
    need(len(train) == 24 and len(held) == 17, 'historical_disjoint_counts')
    return train, held

def boundary_cases():
    p, r = 'a'*64, '0'*64
    class IntChild(int): pass
    class StrChild(str): pass
    class ListChild(list): pass
    return [[],[p,1,r,2],[p,0,r,0],[p,2**63-1,r,2**63-1],[p,2**63,r,0],
      [p,-1,r,2],[p,True,r,2],[p,1.0,r,2],[p,1,r,-0.0],[p,1,r,float('nan')],
      [p,1,r,float('inf')],[p,1,r,None],[p,IntChild(1),r,2],[StrChild(p),1,r,2],
      ListChild([p,1,r,2]),(p,1,r,2),['a'*63+'"',1,r,2],['a'*63+'\\',1,r,2],
      ['a'*63+'\n',1,r,2],['a'*63+'é',1,r,2],['a'*63+'\ud800',1,r,2],
      ['a'*63+' ',1,r,2],['A'*64,1,r,2],['z'*64,1,r,2],{'x':[p,1,r,2]},
      {1:'x'},[p,1,r,{}],['a'*64,1,'0'*64,10**100],b'x',None]

def need(value, why):
    if not value:
        raise AssertionError(why)

def outcome(fn, value):
    try:
        return ('ok', fn(value))
    except BaseException as error:
        return ('error', type(error), error.args)

def main(source_root, r23_archive):
    source_root, r23_archive = Path(source_root).resolve(), Path(r23_archive).resolve()
    need(blob(HELPER.read_bytes()) == HELPER_BLOB, 'helper_source')
    inputs = {}
    for name, (sub, pin) in SOURCES.items():
        path = source_root / 'research/minimal_core' / sub / name
        inputs[name] = path.read_bytes()
        need(blob(inputs[name]) == pin, 'fixed_source:' + name)
    need('typed_handoff_adapter' not in sys.modules and 'lifecycle_common' not in sys.modules,
         'fresh_semantics_process')
    with tempfile.TemporaryDirectory(prefix='r10-semantics-') as directory:
        root = Path(directory)
        for sub, name in [('r3', 'typed_handoff_adapter.py'), ('r22', 'lifecycle_common.py')]:
            destination = root / 'research/minimal_core' / sub / name
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(inputs[name])
        sys.path[:0] = [str(root / 'research/minimal_core/r3'), str(root / 'research/minimal_core/r22'), str(source_root / 'research/minimal_core/r23')]
        typed = importlib.import_module('typed_handoff_adapter')
        core = importlib.import_module('lifecycle_common')
        codec = importlib.import_module('memory_image')
        need(Path(codec.__file__) == source_root / 'research/minimal_core/r23/memory_image.py', 'original_codec_path')
        spec = importlib.util.spec_from_file_location('r10_acceptance', HELPER)
        helper = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = helper
        spec.loader.exec_module(helper)
        adapter = helper.AcceptanceSerialization(root, core, typed)
        train, held = historical_inputs(r23_archive, codec, typed.seal)
        need(len(train) == 24 and len(held) == 17, 'historical_input_counts')
        for value in train + held:
            need(adapter.eligible(value), 'historical_eligible')
            need(adapter.encode_checked(value) == typed.seal(value), 'historical_bytes')
        boundaries = boundary_cases()
        need(len(boundaries) == 30, 'r9_boundary_count')
        for value in boundaries:
            need(outcome(adapter.encode_checked, value) == outcome(typed.seal, value), 'r9_actual_exception_type_args')
        mutable = ['a'*64, 1, '0'*64, 2]
        before = adapter.encode_checked(mutable)
        mutable[1] += 1
        need(before != adapter.encode_checked(mutable)
             and adapter.encode_checked(mutable) == typed.seal(mutable), 'mutable_input_recomputed')
        p, r = 'a' * 64, '0' * 64
        boundary = [
            [p, True, r, 2], [p, 1.0, r, 2], [p, 2**63, r, 2],
            [p, -1, r, 2], [p, 1, r, 2**63], [p, 1, r, -1],
            {1:'x'}, [p, object(), r, 2], [p, 1, r, float('nan')],
            ['a'*63+'\ud800', 1, r, 2],
        ]
        for value in boundary:
            need(not adapter.eligible(value), 'unsupported_domain')
            need(outcome(adapter.encode_checked, value) == outcome(typed.seal, value), 'actual_exception_type_args')
        def type_walks(fn, value):
            count = 0
            def profile(frame, event, arg):
                nonlocal count
                if event == 'call' and frame.f_code is typed._json_type.__code__:
                    count += 1
            sys.setprofile(profile)
            try:
                fn(value)
            finally:
                sys.setprofile(None)
            return count
        need(type_walks(adapter.encode_checked, [p,1,r,2]) == 5, 'fast_one_walk')
        need(type_walks(adapter.encode_checked, [p,2**63,r,2]) == 5, 'fallback_one_walk')
        base = {'old_head':'old', 'successor_head':'new'}
        keys = {'operator':b'o'*32, 'executor':b'e'*32}
        original = typed.seal
        original_replay = core.replay_rows
        def fixture(seq=1, at=2):
            receipt = {'policy':p,'parent':core.h(original(base)),'op':'FADE','role':'operator',
                       'data':{},'at':1,'expires':max(10, at + 10)}
            raw = original(receipt)
            ref = core.h(raw)
            return (seq, ref, raw, core.tag(keys['operator'], raw), at,
                    core.tag(keys['executor'], original([p,seq,ref,at])))
        def replay(row, keyset=keys):
            return core.replay_rows(base, {}, p, keyset, [row])
        expected = {name: replay(row) for name, row in (
            ('eligible', fixture()), ('bool', fixture(seq=True)),
            ('float', fixture(seq=1.0)), ('large_at', fixture(at=2**63)))}
        classifications = []
        def wrapper(*args, **kwargs):
            caller = sys._getframe(1)
            try:
                target = adapter.is_target(caller, args, kwargs)
                handled, value = adapter.try_encode(args, kwargs, caller)
            finally:
                del caller
            classifications.append((target, handled))
            return value if handled else original(*args, **kwargs)
        core.seal = typed.seal = wrapper
        adapter.bind_aliases(wrapper, wrapper, core.replay_rows)
        need(wrapper([p,1,r,2]) == original([p,1,r,2]) and adapter._fast_calls == 0, 'direct_call_not_target')
        need(outcome(lambda value: wrapper(value, unexpected=True), [p,1,r,2])
             == outcome(lambda value: original(value, unexpected=True), [p,1,r,2]),
             'unsupported_keyword_forwarded')
        for name, row in [('eligible',fixture()), ('bool',fixture(seq=True)), ('float',fixture(seq=1.0)), ('large_at',fixture(at=2**63))]:
            before = adapter._fast_calls
            need(replay(row) == expected[name], 'actual_replay:'+name)
            need(adapter._fast_calls - before == (1 if name == 'eligible' else 0), 'site_domain_dispatch:'+name)
        need(sum(a for a,b in classifications) == 4 and sum(b for a,b in classifications) == 1, 'exact_site_counts')
        failures = []
        row = fixture()
        for label, changed, keyset in (
            ('signature', row[:3]+('0'*64,)+row[4:], keys),
            ('acceptance', row[:5]+('0'*64,), keys),
            ('executor_missing', row, {'operator':keys['operator']}),
            ('sequence', (2,)+row[1:], keys),
        ):
            core.seal = typed.seal = original
            before = outcome(lambda value: original_replay(base,{},p,keyset,[value]), changed)
            core.seal = typed.seal = wrapper
            after = outcome(lambda value: original_replay(base,{},p,keyset,[value]), changed)
            need(before == after and before[0] == 'error', 'refusal:'+label)
            failures.append(label)
        foreign = []
        count = adapter._fast_calls
        thread = threading.Thread(target=lambda: foreign.append(replay(fixture())))
        thread.start(); thread.join()
        need(foreign == [expected['eligible']] and adapter._fast_calls == count, 'foreign_thread_original')
        if hasattr(os, 'fork'):
            read, write = os.pipe()
            child = os.fork()
            if child == 0:
                os.close(read)
                try:
                    ok = replay(fixture()) == expected['eligible'] and adapter.report()['foreign_owner']
                    os.write(write, b'PASS' if ok else b'FAIL')
                finally:
                    os.close(write); os._exit(0)
            os.close(write); result = os.read(read, 16); os.close(read)
            _, status = os.waitpid(child, 0)
            need(result == b'PASS' and os.waitstatus_to_exitcode(status) == 0, 'foreign_process_original')
        need(adapter.audit(), 'before_mutation_audit')
        old_type = typed._json_type
        typed._json_type = lambda value: old_type(value)
        need(not adapter.intact(), 'typechecker_replacement_detected')
        typed._json_type = old_type
        for name, replacement in [('type', lambda value: object), ('int', float), ('str', bytes), ('MAX_INTEGER', 2**64-1)]:
            absent = name not in vars(helper)
            previous = vars(helper).get(name)
            try:
                setattr(helper, name, replacement)
                need(not adapter.intact(), 'semantic_global_mutation:'+name)
            finally:
                if absent:
                    delattr(helper, name)
                else:
                    setattr(helper, name, previous)
        previous_method = adapter.encode_checked
        try:
            adapter.encode_checked = lambda value: b'wrong'
            need(not adapter.intact(), 'bound_encoding_method_mutation')
        finally:
            del adapter.encode_checked
        original_indent = json.dumps.__kwdefaults__['indent']
        try:
            json.dumps.__kwdefaults__['indent'] = 1
            need(not adapter.intact(), 'in_place_json_defaults_mutation_detected')
        finally:
            json.dumps.__kwdefaults__['indent'] = original_indent
        path = root / helper.CORE_PATH
        source = path.read_bytes()
        path.write_bytes(source + b'\n# source mutation test\n')
        need(not adapter.audit(), 'source_change_detected')
        path.write_bytes(source)
        count = adapter._fast_calls
        need(replay(fixture()) == expected['eligible'] and adapter._fast_calls == count, 'source_obstruction_disables_fast')
        core.seal = typed.seal = original
        need(adapter.deactivate(), 'restored_aliases')
        clean = helper.AcceptanceSerialization(root,core,typed)
        need(clean.audit() and clean.deactivate() and clean.audit(), 'clean_restoration_no_false_drift')
        for name, (sub, pin) in SOURCES.items():
            need((source_root / 'research/minimal_core' / sub / name).read_bytes() == inputs[name], 'original_source_unchanged')
        print(json.dumps({'schema':'r66-r17-r10-acceptance-semantics-v1', 'status':'PASS',
              'fixed_execution_root':FIXED_ROOT,'source_pins':{name:pin for name,(_,pin) in SOURCES.items()},
              'helper_blob':HELPER_BLOB,'R23_sha256':R23_SHA256,
              'optimize':sys.flags.optimize,'historical_inputs':41,
              'existing_boundaries':30,'extra_boundaries':len(boundary),'original_type_walk_once_both_paths':True,
              'actual_replay_cases':4,'actual_refusal_cases':failures,'foreign_thread_process_original':True,
              'runtime_and_source_mutations_detected':True,'source_obstruction_disables_candidate':True,
              'generic_equivalence_claimed':False,'native_execution_performed':False,
              'authority':False,'current_main_certified':False,'new_cache_created':False},sort_keys=True))

if __name__ == '__main__':
    need(len(sys.argv) == 3, 'usage: FIXED_ROOT R23_ZIP')
    main(sys.argv[1], sys.argv[2])
