"""Original Observe constructor + validator, exact MCP fragment, isolated namespace.
Act validator and hash functions use R1 transcriptions; host receipt hash is a
synthetic dependency shim. This is not full original import/real-host evidence.
"""
from pathlib import Path
from hashlib import sha1
import json
from copy import deepcopy
from typing import Any, Mapping
from source_probe import validate_act_state, sha, canonical_json, digest_without, witness
from typed_handoff_adapter import Backend
ROOT=Path(__file__).parent

def load_observe():
    meta=json.loads((ROOT/'source_fragments/observe_manifest.json').read_text())
    content={}
    for r in meta:
        data=(ROOT/r['local']).read_bytes()
        if sha1(data).hexdigest()!=r['fragment_sha1']:raise RuntimeError('fragment_sha_mismatch')
        if r['lines'] is None and sha1(f'blob {len(data)}\0'.encode()+data).hexdigest()!=r['sha']:raise RuntimeError('blob_sha_mismatch')
        content[r['path']]=data.decode()
    # Execute original type module in isolated namespace with imported names
    # supplied by R1 transcriptions. Only its external import is substituted.
    types_path='runtime/kuuos_observe_os_types_v0_1.py'
    src=content[types_path]
    imported='from runtime.kuuos_belief_os_types_v0_1 import canonical_json, sha'
    if src.count(imported)!=1:raise RuntimeError('unexpected_import')
    env={'canonical_json':canonical_json,'sha':sha}
    exec(compile(src.replace(imported,'# dependency shim: canonical_json, sha'),types_path,'exec'),env)
    env.update(validate_act_state=validate_act_state,HOST_READY='KUUOS_COOPERATIVE_HOST_ADAPTER_V0_17_READY',
               HOST_RECEIPT_VERSION='kuuos_cooperative_host_receipt_v0_17',
               host_receipt_digest=lambda r:digest_without(r,'host_receipt_digest'))
    fragment_path='runtime/kuuos_observe_os_kernel_v0_1.py'
    exec(compile(content[fragment_path],fragment_path+':164-334','exec'),env)
    return env

def backend():
    e=load_observe()
    return Backend({'ActOS':validate_act_state,'ObserveOS':e['validate_observe_state']},
                   {'ObserveOS':e['build_initial_observe_state']},'exact_observe_fragment_with_dependency_shims')
