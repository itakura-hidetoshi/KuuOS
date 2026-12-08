"""R21 R17 independent strict recovery reconciliation.
Decode pinned R16 evidence and reconstruct expected ledger state and challenge
bytes without importing the R17 sandbox probe. Exercise the actual candidate
and add real cooperating-writer flock contention. Research scope only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from contextlib import contextmanager
from concurrent.futures import ThreadPoolExecutor
from threading import Event
from tempfile import TemporaryDirectory
from unittest.mock import patch
import fcntl
import json
import sys


def run(repo,out):
    c=repo/'research/minimal_core'; e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,seal,raw,receipt,expand_archive,decode_image
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r17 import bind_learning,generate,recover_candidate,qualify,recover_strict,RecoveryHold
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore,NextCycleAdapterStoreError
    from bound_archive import Held

    specs=[
        ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca',29,'47960422793'),
        ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',52,'48039902850'),
        ('R10','reassembly-v9-r21-derived-cycle-r10-independent','e073b88a3641e4561a8b489ab72519ca22b7abff',22,'48049933239'),
        ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916',22,'48053022699'),
        ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992',38,'48056843869'),
        ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44',24,'48063582101'),
        ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf',26,'48071526704'),
        ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95',26,'48082468763'),
        ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5',26,'48155587163')]
    parents={}
    for name,d,pin,n,rid in specs:
        status='SCOPED_REASSEMBLY_V9_'+('' if name=='R18' else 'R21_')+name+'_INDEPENDENT_PASS'
        r=receipt(e/d,pin,status,n);need(r['run_id']==rid,'independent_parent_run')
        parents[name]=r
    r16=parents['R16']; prior=e/specs[-1][1]
    need(r16['tested_head']=='1845f65d0e7bf8c20885eb5f1afcc6dce13b2183' and
         r16['independent_runner_certified'] is True and len(r16['audits'])==8 and
         len(r16['rows'])==4 and r16['independent_decoded_roots']==32 and
         r16['independent_future_learning_candidates']==8,'independent_parent_scope')
    sb=e/'reassembly-v9-r21-learned-strict-recovery-r17'
    sbr=receipt(sb,'dc99ef4b1e815b40485a899dbacd87617f828a39',
        'SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',6)
    need(sbr['tested_head']=='33877098e4c626e1e2603b4f1452ca96a92c34e7' and
         sbr['run_id']=='48164435821' and sbr['R16_independent_saved_head']=='001fa06c8de7761bafd35747af36462cf8b0f745' and
         sbr['parent_files_rehashed']==265 and sbr['real_recovery_experiments']==448 and
         sbr['independent_runner_certified'] is False,'independent_sandbox_scope')
    sbbytes=(sb/'r21-r17-normal/result.json').read_bytes()
    need(sbbytes==(sb/'r21-r17-optimized/result.json').read_bytes() and
         (sb/'r21-r17-normal.log').read_bytes()==(sb/'r21-r17-optimized.log').read_bytes(),
         'independent_sandbox_normal_optimized')
    original=json.loads(sbbytes)
    fixed={(q['mode'],q['manifest']):q for q in original['bindings']}
    aud={(q['mode'],q['manifest']):q for q in r16['audits']}
    rows={q['mode']:q for q in r16['rows']}
    need(set(fixed)==set(aud) and len(fixed)==8 and
         set(rows)=={'sequential','batch','seed','direct'},'independent_binding_domain')
    allowed={
        'native':{'clean','changed_count','changed_timestamp','coherent_rollback','duplicate_key','noncanonical_whitespace'},
        'digest':{'clean','duplicate_key','noncanonical_whitespace'},
        'semantic':{'clean','duplicate_key','noncanonical_whitespace'},
        'strict':{'clean'}}
    kinds=tuple(allowed)
    outputs=[]; objects=roots=experiments=strict_invocations=contentions=0
    checks=['canonical_snapshot_bytes_equal_reconstructed_state','snapshot_digest_recomputed']

    def digest_without(doc,key):
        return h(seal({k:v for k,v in doc.items() if k!=key}))

    def independently_fold(gb,lb):
        g=json.loads(gb); log=[json.loads(x) for x in lb.splitlines()]
        need(raw(g)==gb and len(log)==1 and raw(log[0])==lb and g['committed_records']==0 and
             g['adapter_store_state_digest']==digest_without(g,'adapter_store_state_digest'),
             'independent_genesis')
        row=log[0];rc=row['compiler_receipt']
        need(row['commit_index']==1 and row['predecessor_commit_digest']=='' and
             row['predecessor_state_digest']==g['adapter_store_state_digest'] and
             row['adapter_store_commit_digest']==digest_without(row,'adapter_store_commit_digest') and
             rc['next_cycle_compiler_receipt_digest']==digest_without(rc,'next_cycle_compiler_receipt_digest'),
             'independent_chain')
        q=deepcopy(g)
        q.update(committed_records=1,updated_at_ms=rc['issued_at_ms'],
            consumed_replan_receipt_digests=[rc['replan_phase_receipt_digest']],
            consumed_next_plan_basis_digests=[rc['next_plan_basis_digest']],
            compiler_receipt_digests=[rc['next_cycle_compiler_receipt_digest']])
        fields=('replan_phase_receipt_digest','next_plan_activation_receipt_digest','next_plan_basis_digest',
            'compiled_plan_state_digest','compiled_plan_basis_digest','next_cycle_compiler_receipt_digest')
        q['records']=[{k:rc[k] for k in fields}]
        q['adapter_store_state_digest']=digest_without(q,'adapter_store_state_digest')
        need(q['adapter_store_state_digest']==row['result_state_digest'] and not any(q['non_authority'].values()),
             'independent_result_digest')
        return q,rc

    def challenge_bytes(g,l,s,bad):
        q=json.loads(s); timestamp=deepcopy(q); timestamp['updated_at_ms']+=1
        sealed=json.loads(bad); sealed['adapter_store_state_digest']=digest_without(sealed,'adapter_store_state_digest')
        row=json.loads(l);row['compiler_receipt']['issued_at_ms']+=1
        duplicate=s[:-2]+b',"committed_records":1}\n'
        return {'clean':(g,l,s),'changed_count':(g,l,bad),'changed_timestamp':(g,l,raw(timestamp)),
            'coherent_rollback':(g,b'',g),'duplicate_key':(g,l,duplicate),'ledger_corrupt':(g,raw(row),s),
            'malformed_snapshot':(g,l,b'{'),'missing_genesis':(None,l,s),'missing_ledger':(g,None,s),
            'missing_snapshot':(g,l,None),'noncanonical_whitespace':(g,l,s+b' '),
            'nonobject_snapshot':(g,l,b'[]'),'resealed_changed':(g,l,raw(sealed)),
            'stale_snapshot':(g,l,g)}

    def paths(store):return (store.genesis_path,store.ledger_path,store.snapshot_path)
    def read(store):return tuple(p.read_bytes() if p.exists() else None for p in paths(store))
    def create(path,parts):
        path.mkdir(parents=True,exist_ok=False);store=NextCycleAdapterStore(path)
        for p,b in zip(paths(store),parts,strict=True):
            if b is not None:p.write_bytes(b)
        return store
    def invoke(fn):
        try:state=fn()
        except NextCycleAdapterStoreError as ex:return dict(accepted=False,reason=str(ex),recovered_sha256=None)
        return dict(accepted=True,reason='',recovered_sha256=h(raw(state)))
    def observe(store,fn):
        before=read(store);v=invoke(fn);need(read(store)==before,'independent_immutable')
        return dict(**v,raw_files_unchanged=True)

    def actual_contention(store,context,selection,bad,final):
        """A distinct open file description observes real flock contention.
        The cooperating writer holds the native lock until the final snapshot
        bytes are published. The reader then executes the candidate normally.
        """
        native_lock=store._locked; attempted=Event();blocked=[]
        @contextmanager
        def monitored_lock():
            with store.lock_path.open('a+') as fd:
                try:fcntl.flock(fd.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
                except BlockingIOError:
                    blocked.append(True);attempted.set()
                else:
                    fcntl.flock(fd.fileno(),fcntl.LOCK_UN)
                    attempted.set()
                    raise ValueError('independent_expected_contention')
            with native_lock():yield
        before=read(store)
        with ThreadPoolExecutor(max_workers=1) as pool:
            with patch.object(store,'_locked',monitored_lock):
                with native_lock():
                    store.snapshot_path.write_bytes(bad)
                    future=pool.submit(invoke,lambda:recover_strict(store,context,selection))
                    need(attempted.wait(10) and blocked==[True] and not future.done(),
                         'independent_reader_not_excluded')
                    store.snapshot_path.write_bytes(final)
                result=future.result(timeout=10)
        need(read(store)==(before[0],before[1],final),'independent_contention_files')
        return dict(**result,writer_lock_contention_observed=True,final_snapshot_sha256=h(final))

    out.mkdir(parents=True,exist_ok=False)
    with TemporaryDirectory(prefix='r17-independent-') as temp:
        work=Path(temp)
        for mode,row in sorted(rows.items()):
            pin=row['product_pin']
            rec=(prior/'r21-r16-independent-normal/live'/mode/(pin+'.json')).read_bytes()
            need(h(rec)==pin and rec==(prior/'r21-r16-independent-optimized/live'/(mode+'-recovered')/(pin+'.json')).read_bytes(),
                 'independent_parent_product_bytes')
            record=json.loads(rec)
            need(raw(record)==rec and record['authority'] is False and record['execution_permission'] is False,
                 'independent_parent_product_scope')
            manifests=sorted(m for md,m in aud if md==mode)
            need(set(record['entries'])==set(manifests) and len(manifests)==2,'independent_mode_bindings')
            docpins={m+'/'+k:p for m,en in record['entries'].items() for k,p in en['roots'].items()}
            docs,n=decode_image(expand_archive(record),docpins);objects+=n;roots+=len(docs)
            need(n==21 and len(docs)==8,'independent_root_count')
            for m in manifests:
                a=aud[(mode,m)];s=fixed[(mode,m)];entry=record['entries'][m]
                need(a['product_pin']==pin==s['parent_product'] and entry['roots']==a['roots']==s['source_root_pins'] and
                     entry['parent_product']==a['parent_product']==row['parent_product'] and
                     entry['ancestor_product']==a['ancestor_product']==row['ancestor_product'],
                     'independent_source_binding')
                data={k:docs[m+'/'+k] for k in entry['roots']}
                pins={k:h(b) for k,b in data.items()}
                obs=json.loads(data['observation']);ver=json.loads(data['verification'])
                learning=json.loads(data['learning']);belief=json.loads(data['belief'])
                need(pins==a['roots'] and obs['mode']==mode and obs['cycle_index']==2 and
                     obs['act_constructor_obstruction']=='source_plan_not_effect_candidate' and
                     ver['observation_pin']==pins['observation'] and
                     learning['source_observation_pin']==pins['observation'] and
                     learning['source_verification_pin']==pins['verification'] and
                     learning['source_belief_pin']==pins['belief'] and
                     learning['proposal']['required_checks']==checks and
                     learning['proposal']['condition']=='native_recovery_return_is_not_snapshot_byte_verification' and
                     learning['proposal']['reject_on_mismatch'] is True and learning['proposal']['retain_counterevidence'] is True and
                     learning['active_from_cycle']==3 and learning['future_only'] is True and
                     all(learning[k] is False for k in ('active_now','past_records_changed','current_cycle_changed','execution_permission','authority','native_learn_receipt')) and
                     belief['snapshot']['claims']['changed']['status']=='observed_negative',
                     'independent_learning')
                g,l,snapshot=(obs['clean'][k].encode() for k in ('genesis_bytes','ledger_bytes','snapshot_bytes'))
                expected,rc=independently_fold(g,l);expected_bytes=raw(expected)
                bad=obs['changed']['snapshot_bytes'].encode()
                need(snapshot==expected_bytes and obs['changed']['native_recovered_bytes'].encode()==expected_bytes and
                     bad!=snapshot and h(bad)==a['report']['changed_snapshot_pin'] and
                     learning['counterevidence_sha256']==[h(bad)]==a['report']['counterevidence'],
                     'independent_counterexample')
                context=dict(schema='r21-r17-learned-strict-recovery-v1',mode=mode,binding=m,
                    parent_product=pin,learning_pin=pins['learning'],counterevidence_sha256=h(bad),
                    genesis_sha256=h(g),ledger_sha256=h(l),expected_state_sha256=h(snapshot),
                    required_checks=checks,active_from_cycle=3,future_only=True,
                    active_now=False,authority=False,execution_permission=False)
                need(context==s['context']==bind_learning(data,a),'independent_context')
                cases=challenge_bytes(g,l,snapshot,bad)
                need(len(cases)==14 and {k:[x.decode() if x is not None else None for x in v] for k,v in cases.items()}==s['cases'],
                     'independent_challenge_bytes')
                candidates=[]
                for kind in kinds:
                    desc=dict(context_pin=h(raw(context)),mode=kind)
                    candidates.append(dict(**desc,candidate_id=h(raw(desc))))
                need(candidates==s['candidates']==generate(context),'independent_candidate_domain')
                root=work/mode/m
                assessments=[]
                for desc in candidates:
                    kind=desc['mode'];v={}
                    for name,parts in sorted(cases.items()):
                        st=create(root/kind/name,parts)
                        q=observe(st,lambda:recover_candidate(st,context,kind))
                        need(q['accepted']==(name in allowed[kind]),'independent_oracle:'+kind+':'+name)
                        if q['accepted']:
                            need(q['recovered_sha256']==h(g if name=='coherent_rollback' else snapshot),'independent_return_state')
                        v[name]=q;experiments+=1
                    eligible=all(x['accepted']==(name=='clean') for name,x in v.items())
                    assessments.append(dict(candidate_id=desc['candidate_id'],mode=kind,eligible=eligible,
                        verdicts=v,authority=False,execution_permission=False))
                need(assessments==s['assessments'] and [x['mode'] for x in assessments if x['eligible']]==['strict'],
                     'independent_sandbox_assessments')
                selection=qualify(context,assessments)
                need(raw(selection)==raw(s['selection']) and selection['candidate']==candidates[-1] and
                     selection['authority'] is False and selection['execution_permission'] is False and selection['active_now'] is False,
                     'independent_selection')
                org=selection['organization'];final=dict(org['final']['coordinates'])
                need(final['archive_retained']==1 and final['authority_granted']==0 and final['candidate_count']==4 and
                     all(final['candidate/'+x['candidate_id']]==int(x['eligible']) for x in assessments) and
                     org['supervisor']['stop_reason']=='STOP_NO_CHANGE' and
                     org['supervisor']['host_state_write_performed'] is False and
                     not any(cy['authority_widening_performed'] or cy['host_state_write_performed'] for cy in org['cycles']),
                     'independent_organization_scope')
                for name,parts in sorted(cases.items()):
                    st=create(root/'selected'/name,parts)
                    q=observe(st,lambda:recover_strict(st,context,selection))
                    need(q==assessments[-1]['verdicts'][name],'independent_selected_gate:'+name)
                    strict_invocations+=1
                for flags in ((False,False,False,False),(True,True,True,True)):
                    try:qualify(context,[dict(q,eligible=v) for q,v in zip(assessments,flags,strict=True)])
                    except Held as exc:need('HOLD:r14_no_unique_qualified_candidate' in str(exc),'independent_hold_reason')
                    else:raise ValueError('independent_selection_fail_open')
                try:bind_learning(dict(data,learning=data['learning']+b' '),a)
                except RecoveryHold as exc:need(str(exc)=='r17_learning_root_mismatch','independent_wrong_root_reason')
                else:raise ValueError('independent_wrong_root_accepted')
                st=create(root/'replay',cases['clean']);before=read(st)
                replay=st.commit(rc)
                need(replay['status']=='REPLAYED' and st.ledger_commit_count()==1 and read(st)==before and
                     h(raw(recover_strict(st,context,selection)))==h(snapshot),'independent_native_replay')
                repaired=create(root/'repair',cases['changed_count'])
                need(not observe(repaired,lambda:recover_strict(repaired,context,selection))['accepted'],'independent_before_repair')
                repaired.repair_snapshot()
                need(read(repaired)==cases['clean'] and observe(repaired,lambda:recover_strict(repaired,context,selection))['accepted'],
                     'independent_after_repair')
                races={}
                for name,final_bytes in (('writer_restored',snapshot),('writer_left_bad',bad)):
                    st=create(root/name,cases['clean'])
                    race=actual_contention(st,context,selection,bad,final_bytes)
                    need(race['accepted']==(name=='writer_restored'),'independent_contention_outcome')
                    if race['accepted']:need(race['recovered_sha256']==h(snapshot),'independent_contention_recovered')
                    races[name]=race;contentions+=1
                outputs.append(dict(mode=mode,manifest=m,source_product=pin,context=context,
                    independent_case_pins={k:[h(b) if b is not None else None for b in v] for k,v in cases.items()},
                    assessments=assessments,selected_candidate=selection['candidate'],
                    organization_sha256=h(raw(org)),selection_holds=2,wrong_root_refused=True,
                    replay='REPLAYED',isolated_repair_exact=True,contention=races,
                    old_counterexample_retained=True,authority=False,execution_permission=False))
    need(len(outputs)==8 and objects==84 and roots==32 and experiments==448 and strict_invocations==112 and contentions==16,
         'independent_total_scope')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R17_INDEPENDENT_PASS',
        parent_files_rehashed=sum(n for _,_,_,n,_ in specs),sandbox_members_rehashed=6,
        sandbox_result_sha256=h(sbbytes),independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_binding_audits=len(outputs),independent_recovery_experiments=experiments,
        independent_selected_gate_invocations=strict_invocations,independent_real_lock_contentions=contentions,
        independent_native_replays=8,independent_isolated_repairs=8,
        independent_selection_holds=16,independent_wrong_root_refusals=8,
        sandbox_assessments_exact=True,independent_runner_certified=True,
        parent_regressions_reexecuted=False,active_from_cycle=3,future_only=True,active_now=False,
        canonical_compiler_repaired=False,production_activation=False,production_authority=False,
        execution_permission=False,new_mission_event_issued=False,new_native_verify_receipt_issued=False,
        new_native_learn_receipt_issued=False,external_supervisor_loss_recovered=False,formal_descent=False,
        full_integration=False,source_retirement=False,bindings=outputs)
    (out/'result.json').write_bytes(raw(result))
    print('R17 independent recoveries:',experiments,'selected:',strict_invocations,'real lock contentions:',contentions)


if __name__=='__main__':
    run(Path(sys.argv[1]),Path(sys.argv[2]))
