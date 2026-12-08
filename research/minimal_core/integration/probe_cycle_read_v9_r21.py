"""R21 R1 controlled-host actual read and next-cycle integration probe.
No historical effect replay, no production grant. Original R20 reconstruction
and original R10 generation are used through the new bound read frame.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import replace
from pathlib import Path
from threading import RLock
from unittest.mock import patch
import json, secrets, sys, tempfile

def run(repo, out):
    c = repo/'research/minimal_core'
    sys.path.append(str(repo))
    sys.path.insert(0, str(c/'integration'))
    sys.path.insert(0, str(c/'r10'))
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import (
        CyclePoint, CycleReadKernel, DomainReadBoundary, CYCLE, GRAVE,
        Missing, Held, Conflict, h, seal, need)
    from probe_archive_functional_equivalence_v9_r20 import reconstruct
    from generation import construct, audit_generation, PASS
    from grave_registry import verify_repository, assert_active_imports
    profile = verify_repository(repo)
    assert_active_imports(repo, profile['grave_paths'])
    e = c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r = json.loads((e/'receipt.json').read_bytes())
    archive = (e/'normal/archive.json').read_bytes()
    inventory = (e/'normal/root-inventory.json').read_bytes()
    q = json.loads(inventory)
    stages = r['stages']
    rows = []
    refusals = []
    addresses = set()
    def refuse(name, f, kind, reason):
        try:
            f()
        except kind as ex:
            need(reason in str(ex), 'wrong_refusal:'+name+':'+str(ex))
            refusals.append(name)
        else:
            raise ValueError('accepted:'+name)

    class FixtureHost:
        # Test-only owner; not a canonical policy writer or external authority.
        def __init__(self):
            self.lock = RLock()
            self.point = None
            self.plan = None
        def publish(self, active, plan, revoked=()):
            with self.lock:
                old = self.point
                self.plan = plan
                self.point = CyclePoint('R21-fixed-local-host',
                    0 if old is None else old.epoch+1,
                    'genesis' if old is None else old.identity(),
                    tuple(sorted(active)), tuple(sorted(revoked)), h(seal(plan)))
        @contextmanager
        def pin(self):
            with self.lock:
                yield None if self.point is None else (self.point, self.plan)

    host = FixtureHost()
    host.publish(stages[0]['active'], stages[0]['choice'])
    genesis = host.point.identity()
    secret = secrets.token_bytes(32)
    refuse('missing_external_checkpoint', lambda: CycleReadKernel(
        archive, inventory, host.pin, None, secret), Missing, 'host_checkpoint')
    wrong = CycleReadKernel(archive, inventory, host.pin, '0'*64, secret)
    refuse('wrong_initial_checkpoint', lambda: wrong.scalar_validate(
        'source-divergent/debt.json'), Held, 'initial_checkpoint_mismatch')
    wrong.close()
    kernel = CycleReadKernel(archive, inventory, host.pin, genesis, secret)
    port = DomainReadBoundary(None, kernel)
    stale = None
    unique_successors = set()
    reconstructions = generations = 0
    with tempfile.TemporaryDirectory(prefix='r21-cycle-read-') as tmp:
        t = Path(tmp)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',
                   side_effect=AssertionError('R21_no_effect')) as effects:
            for i, stage in enumerate(stages):
                active = set(stage['active'])
                label = stage['context']
                if i:
                    host.publish(active, stage['choice'])
                if i == 0:
                    key = 'source-divergent/debt.json'
                    stale = port.validate(CYCLE, key)
                    need(h(port.read(CYCLE, key, stale)) == q['roots'][key]['sha256'], 'initial_read')
                    refuse('cross_domain', lambda: port.read(GRAVE, key, stale), Held, 'domain_evidence')
                    refuse('uninstalled_grave', lambda: port.validate(GRAVE, key), Missing, 'domain_provider')
                    refuse('forged_ticket', lambda: kernel.scalar_read(key,
                        replace(stale.inner, mac='0'*64)), Held, 'stale_or_wrong')
                    refuse('missing_root', lambda: kernel.scalar_validate(
                        'source-divergent/no-such-root'), Missing, 'NO_DATA:root')
                    alias = 'next-divergent-repair/source/debt.json'
                    need(q['roots'][alias]['sha256'] == q['roots'][key]['sha256'], 'alias_fixture')
                    refuse('content_equal_other_address', lambda: kernel.scalar_read(
                        alias, stale.inner), Held, 'stale_or_wrong')
                if i == 5:
                    refuse('stale_after_reactivation', lambda: port.read(CYCLE,
                        'source-divergent/debt.json', stale), Held, 'stale_or_wrong')
                with kernel.frame() as frame:
                    roots = sorted(k for owner in active for k in q['case_roots'][owner])
                    for key in roots:
                        content = frame.read(*key.split('/',1))
                        need(h(content) == q['roots'][key]['sha256'], 'root:'+key)
                        addresses.add(key)
                    generated = []
                    if label not in ('empty','all'):
                        source = 'source-'+label
                        loop, detail = reconstruct(frame, label, t/('source-'+str(i)))
                        reconstructions += 1
                        for name in sorted(n for n in active if n.startswith('next-')):
                            frame.require_route(source, name)
                            spec = json.loads(frame.read(name,'successor/assessment.json'))
                            actual = construct(loop,spec,t/('next-'+str(i)+'-'+name))
                            expected = frame.read(name,'successor/witness.json')
                            need(seal(actual)+b'\n' == expected, 'next_cycle_exact:'+name)
                            audit = audit_generation(loop,spec,expected[:-1])
                            need(audit['status']==PASS and audit['receipt']==actual['receipt'], 'generation_audit')
                            receipt = actual['receipt']
                            need(not any(receipt[k] for k in ('authority_granted','execution_permission',
                                'debt_discharged','canonical_compiler_receipt_issued','plan_phase_activation_issued')),
                                'future_boundary')
                            need(all(not s['effectful'] for s in actual['plan']['snapshot']['steps']), 'no_effectful_steps')
                            unique_successors.add(name)
                            generations += 1
                            generated.append(dict(name=name,witness=h(expected)))
                    elif label == 'empty':
                        refuse('empty_context',lambda:frame.read('source-divergent','debt.json'),Held,'inactive_context')
                    rows.append(dict(stage=i,context=label,roots=len(roots),generated=generated))
                if i == 0:
                    refuse('expired_frame',lambda:frame.read('source-divergent','debt.json'),Held,'frame_expired')
            key = 'source-divergent/debt.json'
            warm = port.validate(CYCLE,key)
            need(h(port.read(CYCLE,key,warm))==q['roots'][key]['sha256'],'warm_root')
            host.publish(stages[-1]['active'],stages[-1]['choice'],('source-divergent',))
            refuse('revoked_warm_root',lambda:port.read(CYCLE,key,warm),Held,'revoked_dependency')
            with kernel.frame() as f:
                refuse('revoked_successor_route',lambda:f.require_route('source-divergent','next-divergent-repair'),Held,'revoked_dependency')
                refuse('revoked_successor_root',lambda:f.read('next-divergent-repair','source/debt.json'),Held,'revoked_dependency')
                need(h(f.read('source-matched','debt.json'))==q['roots']['source-matched/debt.json']['sha256'],'unaffected_root')
            accepted = host.point
            host.publish(stages[-1]['active'],stages[-1]['choice'])
            refuse('revocation_rollback',lambda:kernel.scalar_validate('source-matched/debt.json'),Held,'revocation_rollback')
            host.point = replace(accepted,epoch=accepted.epoch+1,previous='bad')
            refuse('checkpoint_fork',lambda:kernel.scalar_validate('source-matched/debt.json'),Held,'checkpoint_continuity')
            host.point = accepted
            effects.assert_not_called()
    kernel.close()
    refuse('closed_reader',lambda:kernel.scalar_validate('source-matched/debt.json'),Held,'closed_cycle_reader')
    need(len(addresses)==228 and reconstructions==5 and generations==9 and len(unique_successors)==7,'coverage')
    assert_active_imports(repo,profile['grave_paths'])
    result = dict(status='SCOPED_REASSEMBLY_V9_R21_R1_CYCLE_READ_PASS',
        roots=len(addresses),source_reconstructions=reconstructions,
        successor_generations=generations,unique_successors=len(unique_successors),
        stages=rows,refusals=refusals,host_effect_calls=0,
        external_host_fixture=True,actual_legacy_R41_connected=False,
        R52_boot_connected=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    with out.open('xb') as f:
        f.write(seal(result)+b'\n')
    print(result['status'],flush=True)

if __name__=='__main__':
    run(Path(sys.argv[1]),Path(sys.argv[2]))
