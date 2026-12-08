"""R21 R17 sandbox probe using the independently decoded R16 fixed evidence.
New recovery tests are real store operations on isolated copies. Parent
certificates are rehashed, not represented as freshly executed regressions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from contextlib import contextmanager
from unittest.mock import patch
from tempfile import TemporaryDirectory
import fcntl
import json
import sys


def run(repo, out):
    c = repo / 'research/minimal_core'
    e = c / 'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):
        sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import (
        need, h, raw, receipt, expand_archive, decode_image)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r17 import (
        bind_learning, generate, recover_candidate, recover_strict, qualify,
        RecoveryHold, MODES)
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (
        NextCycleAdapterStore, NextCycleAdapterStoreError)
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import adapter_store_state_digest
    from bound_archive import Held

    parent_specs = (
        ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca',29,'47960422793'),
        ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',52,'48039902850'),
        ('R10','reassembly-v9-r21-derived-cycle-r10-independent','e073b88a3641e4561a8b489ab72519ca22b7abff',22,'48049933239'),
        ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916',22,'48053022699'),
        ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992',38,'48056843869'),
        ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44',24,'48063582101'),
        ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf',26,'48071526704'),
        ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95',26,'48082468763'),
        ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5',26,'48155587163'))
    certified = {}
    parent_results = []
    for name, directory, pin, count, run_id in parent_specs:
        status = 'SCOPED_REASSEMBLY_V9_' + ('' if name == 'R18' else 'R21_') + name + '_INDEPENDENT_PASS'
        r = receipt(e/directory,pin,status,count)
        need(r['run_id']==run_id,'r17_parent_run:'+name)
        certified[name]=r
        parent_results.append(dict(name=name,receipt_blob=pin,files_rehashed=count,
                                   run_id=run_id,fresh_parent_execution=False))
    rr = certified['R16']
    need(rr['tested_head']=='1845f65d0e7bf8c20885eb5f1afcc6dce13b2183' and
         rr['independent_runner_certified'] is True and
         rr['independent_future_learning_candidates']==8 and
         rr['independent_binding_audits']==8 and
         rr['independent_decoded_roots']==32 and
         len(rr['audits'])==8 and len(rr['rows'])==4 and
         len(rr['original_refusals'])==72 and len(rr['additional_refusals'])==48 and
         all(rr[k] is False for k in ('production_activation','production_authority',
             'execution_permission','new_mission_event_issued','new_native_learn_receipt_issued')),
         'r17_R16_fixed_scope')
    prior = e / parent_specs[-1][1]
    rows = {q['mode']:q for q in rr['rows']}
    audits = {(q['mode'],q['manifest']):q for q in rr['audits']}
    need(set(rows)=={'sequential','batch','seed','direct'} and len(audits)==8,
         'r17_fixed_binding_domain')
    out.mkdir(parents=True,exist_ok=False)
    all_results=[]
    object_count=0
    root_count=0

    def files(store):
        return (store.genesis_path,store.ledger_path,store.snapshot_path)

    def copy_bytes(store):
        return tuple(p.read_bytes() if p.exists() else None for p in files(store))

    def create(path, parts):
        path.mkdir(parents=True,exist_ok=False)
        store=NextCycleAdapterStore(path)
        for p,b in zip(files(store),parts,strict=True):
            if b is not None:p.write_bytes(b)
        return store

    def observed(store, invoke):
        before=copy_bytes(store)
        try:
            recovered=invoke()
        except NextCycleAdapterStoreError as exc:
            result=dict(accepted=False,reason=str(exc),recovered_sha256=None)
        else:
            result=dict(accepted=True,reason='',recovered_sha256=h(raw(recovered)))
        need(copy_bytes(store)==before,'r17_recovery_changed_files')
        return dict(**result,raw_files_unchanged=True)

    def cases_for(obs):
        clean=obs['clean']
        g,l,s=(clean[k].encode('utf-8') for k in
               ('genesis_bytes','ledger_bytes','snapshot_bytes'))
        old=json.loads(s)
        changed=obs['changed']['snapshot_bytes'].encode('utf-8')
        ts=dict(old,updated_at_ms=old['updated_at_ms']+1)
        resealed=json.loads(changed)
        resealed['adapter_store_state_digest']=adapter_store_state_digest(resealed)
        ledger=json.loads(l)
        ledger['compiler_receipt']['issued_at_ms']+=1
        need(s.endswith(b'}\n'),'r17_snapshot_format')
        duplicate=s[:-2]+b',"committed_records":'+str(old['committed_records']).encode()+b'}\n'
        return dict(clean=(g,l,s),changed_count=(g,l,changed),
            changed_timestamp=(g,l,raw(ts)),noncanonical_whitespace=(g,l,s+b' '),
            resealed_changed=(g,l,raw(resealed)),duplicate_key=(g,l,duplicate),
            ledger_corrupt=(g,raw(ledger),s),missing_snapshot=(g,l,None),
            missing_ledger=(g,None,s),missing_genesis=(None,l,s),
            stale_snapshot=(g,l,g),coherent_rollback=(g,b'',g),
            malformed_snapshot=(g,l,b'{'),nonobject_snapshot=(g,l,b'[]'))

    def denied(fn, error_type, reason):
        try:fn()
        except error_type as exc:
            need(reason in str(exc),'r17_wrong_refusal:'+str(exc))
        else:raise ValueError('r17_missing_refusal:'+reason)
        return reason

    def lock_observation(store, context, selection):
        events=[]
        original_lock=store._locked
        original_fold=store._recover_unlocked
        original_read=Path.read_bytes
        mapping={p:n for p,n in zip(files(store),('genesis','ledger','snapshot'),strict=True)}
        def held():
            with store.lock_path.open('a+') as handle:
                try:fcntl.flock(handle.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
                except BlockingIOError:return
                else:
                    fcntl.flock(handle.fileno(),fcntl.LOCK_UN)
                    raise ValueError('r17_native_lock_not_held')
        @contextmanager
        def lock():
            with original_lock():
                events.append('enter')
                yield
                events.append('exit')
        def read(p):
            if p in mapping:
                held();events.append(mapping[p])
            return original_read(p)
        def fold():
            held();events.append('fold')
            return original_fold()
        with patch.object(store,'_locked',lock), patch.object(store,'_recover_unlocked',fold), patch.object(Path,'read_bytes',read):
            result=recover_strict(store,context,selection)
        need(events==['enter','genesis','ledger','fold','snapshot','exit'] and
             h(raw(result))==context['expected_state_sha256'],'r17_single_lock_boundary')
        return events

    with TemporaryDirectory(prefix='r17-isolated-') as temp:
        work=Path(temp)
        for mode,row in sorted(rows.items()):
            pin=row['product_pin']
            paths=[prior/f'r21-r16-independent-{kind}'/'live'/d/(pin+'.json')
                   for kind in ('normal','optimized') for d in (mode,mode+'-recovered')]
            records=[p.read_bytes() for p in paths]
            need(all(h(b)==pin and b==records[0] for b in records),'r17_cold_product_pin')
            record=json.loads(records[0])
            need(raw(record)==records[0] and record['authority'] is False and
                 record['execution_permission'] is False,'r17_product_scope')
            bindings=sorted(m for md,m in audits if md==mode)
            need(len(bindings)==2 and set(record['entries'])==set(bindings),'r17_binding_domain')
            roots={m+'/'+k:v for m,x in record['entries'].items() for k,v in x['roots'].items()}
            decoded,n=decode_image(expand_archive(record),roots)
            need(n==21 and len(decoded)==8,'r17_independent_decode')
            object_count+=n;root_count+=len(decoded)
            for manifest in bindings:
                audit=audits[(mode,manifest)]
                entry=record['entries'][manifest]
                need(audit['product_pin']==pin and entry['roots']==audit['roots'] and
                     entry['parent_product']==audit['parent_product']==row['parent_product'] and
                     entry['ancestor_product']==audit['ancestor_product']==row['ancestor_product'],
                     'r17_parent_binding')
                data={k:decoded[manifest+'/'+k] for k in entry['roots']}
                context=bind_learning(data,audit)
                obs=json.loads(data['observation'])
                cases=cases_for(obs)
                root=work/mode/manifest
                candidates=generate(context)
                assessments=[]
                for candidate in candidates:
                    name=candidate['mode']; verdicts={}
                    for case,parts in cases.items():
                        store=create(root/name/case,parts)
                        verdicts[case]=observed(store,lambda:recover_candidate(store,context,name))
                    eligible=all(q['accepted']==(k=='clean') and
                        (not q['accepted'] or q['recovered_sha256']==context['expected_state_sha256'])
                        for k,q in verdicts.items())
                    assessments.append(dict(candidate_id=candidate['candidate_id'],
                        mode=name,eligible=eligible,verdicts=verdicts,authority=False,
                        execution_permission=False))
                native=assessments[0]['verdicts']
                need(all(native[k]['accepted'] for k in
                    ('clean','changed_count','changed_timestamp','noncanonical_whitespace','duplicate_key','coherent_rollback')),
                    'r17_native_counterexamples_reobserved')
                need([q['eligible'] for q in assessments]==[False,False,False,True],
                     'r17_unique_observed_qualification')
                selection=qualify(context,assessments)
                missing=[dict(q,eligible=False) for q in assessments]
                multiple=[dict(q,eligible=True) for q in assessments]
                refusals=[denied(lambda:qualify(context,missing),Held,'HOLD:r14_no_unique_qualified_candidate'),
                          denied(lambda:qualify(context,multiple),Held,'HOLD:r14_no_unique_qualified_candidate')]
                altered=dict(data,learning=data['learning']+b' ')
                refusals.append(denied(lambda:bind_learning(altered,audit),RecoveryHold,'r17_learning_root_mismatch'))
                altered_context=dict(context,active_now=True)
                clean_copy=create(root/'activated_refusal',cases['clean'])
                refusals.append(denied(lambda:recover_strict(clean_copy,altered_context,selection),
                                       RecoveryHold,'r17_selected_context'))
                need(copy_bytes(clean_copy)==cases['clean'],'r17_activation_refusal_immutable')

                cold=create(root/'cold_recovery',cases['clean'])
                cold_result=observed(cold,lambda:recover_strict(cold,context,selection))
                need(cold_result['accepted'] and cold_result['recovered_sha256']==context['expected_state_sha256'],
                     'r17_selected_cold_recovery')
                lock_events=lock_observation(cold,context,selection)
                rc=json.loads(cases['clean'][1])['compiler_receipt']
                before=copy_bytes(cold)
                replay=cold.commit(rc)
                need(replay['status']=='REPLAYED' and cold.ledger_commit_count()==1 and
                     copy_bytes(cold)==before and
                     h(raw(recover_strict(cold,context,selection)))==context['expected_state_sha256'],
                     'r17_native_replay_no_new_commit')

                damaged=create(root/'isolated_repair',cases['changed_count'])
                pre=observed(damaged,lambda:recover_strict(damaged,context,selection))
                need(not pre['accepted'],'r17_pre_repair_refusal')
                bad=copy_bytes(damaged)
                repaired=damaged.repair_snapshot()
                post=observed(damaged,lambda:recover_strict(damaged,context,selection))
                need(post['accepted'] and copy_bytes(damaged)==cases['clean'] and
                     bad==cases['changed_count'] and h(raw(repaired))==context['expected_state_sha256'],
                     'r17_isolated_native_snapshot_repair')
                evidence={k:[b.decode('utf-8') if b is not None else None for b in v] for k,v in cases.items()}
                all_results.append(dict(mode=mode,manifest=manifest,parent_product=pin,
                    context=context,source_root_pins=entry['roots'],cases=evidence,
                    candidates=candidates,assessments=assessments,selection=selection,
                    selection_refusals=refusals,lock_events=lock_events,cold_result=cold_result,
                    replay_status=replay['status'],repair_before=pre,repair_after=post,
                    counterexample_retained=True,authority=False,execution_permission=False))

    need(len(all_results)==8 and object_count==84 and root_count==32,'r17_total_scope')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',
        parent_certificates=parent_results,parent_files_rehashed=sum(q['files_rehashed'] for q in parent_results),
        decoded_objects=object_count,decoded_roots=root_count,binding_count=len(all_results),
        candidate_assessments=sum(len(q['assessments']) for q in all_results),
        real_recovery_experiments=sum(len(a['verdicts']) for q in all_results for a in q['assessments']),
        single_lock_observations=len(all_results),native_replays=len(all_results),isolated_repairs=len(all_results),
        bindings=all_results,future_only=True,active_from_cycle=3,active_now=False,
        parent_regressions_reexecuted=False,canonical_compiler_repaired=False,
        production_activation=False,production_authority=False,execution_permission=False,
        new_mission_event_issued=False,new_native_verify_receipt_issued=False,
        new_native_learn_receipt_issued=False,external_supervisor_loss_recovered=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result))
    print('R17 scoped recovery experiments:',result['real_recovery_experiments'],
          'bindings:',len(all_results),'parent files rehashed:',result['parent_files_rehashed'])


if __name__=='__main__':
    run(Path(sys.argv[1]),Path(sys.argv[2]))
