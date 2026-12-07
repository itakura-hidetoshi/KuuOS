"""Isolated differential fixture adapter, not a new launch authority.

Reuses the unmodified R53/54/55/56 gates and v7 worker. Historical profile
identity is retained only as the oracle of the fixture. It does NOT
authorize this alternative implementation in any operational environment.
Only trusted test code sets the implementation binding, never the wire.
"""
from contextlib import contextmanager
from functools import partial
from pathlib import Path
from unittest.mock import patch
import sys
from .inputs import CORE,blob,need
from . import hierarchical_worker as hw

sys.path.insert(0,str(CORE/'r56'))
import launch_recovery as r56
import launch_port as r55
import launch_admission as r54
import launch_selector as r53
import test_launch_selector as t53
import test_launch_admission as t54
import test_launch_port as t55
import test_launch_recovery as t56

SOURCE_PINS={
    'r52/common_service.py':'9a216e8f28d2151c8b9d5dca890e29ade78d952a',
    'r53/launch_selector.py':'a56fe7cc206b48432b875fdc8b09f9a0bfd4ab88',
    'r53/test_launch_selector.py':'812ff2e8767fbe3e2b25ddba3ddfd9b663e78d5e',
    'r54/launch_admission.py':'1795b80d8d9b0a97b8e08c02905da728f7996fc4',
    'r54/test_launch_admission.py':'e0762f4f7719f9a39505e525c1d172816fa452b5',
    'r55/launch_port.py':'5475eb0b9ce382da5c49398e3e28eca1b9783563',
    'r55/test_launch_port.py':'a06678f8fda25c4d05e175e8d1c3d5e50553d0af',
    'r56/launch_recovery.py':'8e7b1cea9abd986bb1e64a6c70fad2a342299c40',
    'r56/test_launch_recovery.py':'e46a4480ffc46f91534b0426ce8ad37583a62640',
    'memoryos/hierarchical_worker.py':'50851ee6d41779c59f3c8ad7a9473c95fd304ff4',
    'memoryos/hierarchical_planner.py':'d0905cc087f5abcda78122ba375bf2381f9e6777',
}
def verify_sources():
    need(all(blob(CORE/p)==pin for p,pin in SOURCE_PINS.items()),'bridge_source_pins')
    return dict(SOURCE_PINS)
ORIGINAL_WORKER=r53.common.CommonWorker
ORIGINAL_R55_SERVE=r55.serve
ORIGINAL_GROUP_ENTRY=r56.group_entry

@contextmanager
def bind_successor(diagnostic):
    verify_sources()
    need(r53.common.CommonWorker is ORIGINAL_WORKER,'unexpected_prior_worker_binding')
    d=Path(diagnostic);d.mkdir(parents=True,exist_ok=False)
    counter=0
    def worker(inputs,raw,tip,mode):
        nonlocal counter
        counter+=1
        target=d/f'{counter:03d}';target.mkdir()
        return hw.CommonWorker(inputs,raw,tip,mode,'indexed',target)
    with patch.object(r53.common,'CommonWorker',worker):
        yield
    need(r53.common.CommonWorker is ORIGINAL_WORKER,'binding_not_restored')

def serve_bound(inputs,client,admin,*,diagnostic):
    # Spawned R55 owner retains its original R54 fence and wire parser.
    with bind_successor(diagnostic):
        ORIGINAL_R55_SERVE(inputs,client,admin)

def group_bound(inputs,r55dir,raw,tip,client,admin,survivor,*,diagnostic):
    # Retain original R56 reservation validation, setsid, survivor,
    # attestation and cleanup. Substitution lives only in this fixture.
    with patch.object(r55,'serve',partial(serve_bound,diagnostic=Path(diagnostic)/tip)):
        ORIGINAL_GROUP_ENTRY(inputs,r55dir,raw,tip,client,admin,survivor)

def run_stage(stage,args,diagnostic=None):
    verify_sources()
    fn={53:t53.run,54:t54.run,55:t55.run,56:t56.run}[stage]
    if diagnostic is None:
        return fn(*args)
    if stage in (53,54):
        with bind_successor(diagnostic):
            return fn(*args)
    if stage==55:
        with patch.object(r55,'serve',partial(serve_bound,diagnostic=diagnostic)):
            return fn(*args)
    with patch.object(r56,'group_entry',partial(group_bound,diagnostic=diagnostic)):
        return fn(*args)
