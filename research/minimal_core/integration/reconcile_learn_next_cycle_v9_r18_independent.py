"""Independent finite R18 reconciliation, using the prior independent decoder.

Do not import the R18 probe. Build the original R7 R2 and R10 witnesses in
separate local fixture stores. Reconcile original bytes against each archived
root and check the typed source/successor boundary with original validators.
No real host action or production authority; fixture construction only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from unittest.mock import patch
import json,sys,tempfile

def run(repo,normal,optimized,out):
    c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'integration'))
    from reconcile_native_cycle_v9_r17_independent import decode_image,need,digest,seal,read,inv,NAMES,STEMS
    sys.path.insert(0,str(c/'r10'))
    from run_generation import assessment,build_loop,construct,audit_generation,PASS,BLOCKED,NO_DATA
    from closed_loop_replay import audit_loop
    from grave_registry import verify_repository,assert_active_imports
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    saved=c/'evidence/integration/reassembly-v9-r18-learn-next-cycle'
    receipt=json.loads((saved/'receipt.json').read_bytes())
    actual=inv(saved);actual.pop('receipt.json')
    need(actual==receipt['files'] and len(actual)==27,'all_27_saved_evidence_hashes')
    need(receipt['tested_head']=='c4e2bd26630f21872f4e33e919c8a306f0c24e8f' and receipt['run_id']=='47959777930','fixed_sandbox_identity')
    need(inv(saved/'normal')==inv(saved/'optimized')==inv(normal)==inv(optimized) and len(inv(normal))==12,'all_12_deterministic_files')
    result=read(normal/'result.json')
    need(all(receipt[k]==v for k,v in result.items()),'sandbox_result_binding')
    need(result['status']=='SCOPED_REASSEMBLY_V9_R18_LEARN_NEXT_CYCLE_PASS','candidate_status')
    source_rows={v['name']:v for v in result['source_cases']}
    next_rows={v['name']:v for v in result['successors']}
    variants=[('divergent','DIVERGENT','FAILED','repair','plan_assumption','repair'),
              ('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve'),
              ('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve'),
              ('matched','MATCHED','PASSED','hold','no_change','hold')]
    checks=[];negative=[];totals=dict(roots=0,objects=0,original_bytes=0,compact_bytes=0)
    def image_check(name,docs,row):
        p=normal/(name+'.json')
        pins,objects=decode_image(read(p),docs)
        info=dict(roots=len(pins),pins=pins,original_bytes=sum(map(len,docs.values())),
                  compact_bytes=len(p.read_bytes()),shared_objects=objects)
        need(info==row['memory'],'archive_relation:'+name)
        for key,field in [('roots','roots'),('objects','shared_objects'),('original_bytes','original_bytes'),('compact_bytes','compact_bytes')]:totals[key]+=info[field]
        return info
    def native(root,names,upper=False):
        docs={};initial={};terminal={};counts={}
        for i,(n,s) in enumerate(zip(names,STEMS)):
            loc=(root/'upper'/s if upper and i<4 else root/s)
            st=core._new_store(n,loc)[0]
            g,l,f=(p.read_bytes() for p in (st.genesis_path,st.ledger_path,st.snapshot_path))
            initial[n]=json.loads(g);terminal[n]=json.loads(f)
            need(st.recover(require_snapshot_match=True)==terminal[n],'original_native_recovery:'+n)
            rows=[json.loads(x) for x in l.splitlines()];counts[n]=len(rows)
            for ix,row in enumerate(rows):
                need(row['commit_index']==ix+1,'commit_index:'+n)
                if ix:need(row['predecessor_commit_digest']==rows[ix-1][s+'_store_commit_digest'],'commit_chain:'+n)
            for k,b in zip(('genesis.json','ledger.jsonl','snapshot.json'),(g,l,f)):docs[n+'/'+k]=b
        return docs,initial,terminal,counts
    def edges(names,initial,terminal,receipts):
        ok=[]
        for a,b in zip(names,names[1:]):
            key=a+'->'+b
            v=path.audit_typed_path({a:terminal[a],b:initial[b]},receipts={key:receipts[key]} if key in receipts else {},start=a,end=b)
            need(v.status==path.PASS and len(v.edge_audits)==1,'original_edge:'+key)
            ok.append(key)
        return ok
    with tempfile.TemporaryDirectory(prefix='r18-independent-original-') as tmp:
        t=Path(tmp)
        for label,obs,ver,learning,scope,kind in variants:
            source=t/('source-'+label);loop,_=build_loop(source,label,obs,ver,learning,scope)
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('independent_no_host')) as no_host:
                audit=audit_loop(loop);need(audit['status']==PASS,'original_R7:'+label)
                docs,initial,terminal,counts=native(source,NAMES,True)
                learn=terminal['LearnOS'];row=source_rows[label]
                prefix=[json.loads(x) for x in loop.first_cycle.commits+loop.mission.commits[:-1]]
                need(len(prefix)==11 and prefix[-1]['event']['to_phase']=='learn','mission_prefix')
                docs.update({'mission/prefix.json':seal(prefix)+b'\n',
                     'mission/historical_tail.json':seal([json.loads(v) for v in loop.mission.commits])+b'\n',
                     'mission/contract.json':loop.first_cycle.contract+b'\n',
                     'mission/state.json':loop.first_cycle.mission_state+b'\n','debt.json':loop.debt+b'\n'})
                rc={'DecisionOSWa->PlanOS':json.loads(loop.wa_activation),'PlanOS->ActOS':json.loads(loop.plan_activation)}
                es=edges(NAMES,initial,terminal,rc)
                need(row['native_events']==sum(counts.values())==52 and row['edges']==es,'source_transition_relation')
                need(row['learn_state_digest']==learn['learn_state_digest'] and row['learning_delta_digest']==learn['learning_delta_digest'] and row['open_debts']==audit['open_debts'],'source_learning_relation')
                image_check('source-'+label,docs,row)
                checks.append(dict(name='source-'+label,stores=8,edges=len(es),events=sum(counts.values()),roots=len(docs)))
                opts=[('hold',assessment(loop,kind))] if kind=='hold' else [(kind,assessment(loop,kind,veto=kind=='repair',appeal=kind=='reobserve')),('hold',assessment(loop,kind,favor_hold=True))]
                pair=[]
                for suffix,spec in opts:
                    name=label+'-'+suffix;dst=t/('next-'+name);row=next_rows[name]
                    w=construct(loop,spec,dst);z=audit_generation(loop,spec,seal(w))
                    need(z['status']==PASS and z['receipt']==w['receipt']==row['receipt'],'independent_generation:'+name)
                    q=w['receipt'];rp=w['replan']['genesis']
                    need(rp['source_learn_state_digest']==learn['learn_state_digest'] and rp['source_learning_delta_digest']==learn['learning_delta_digest'] and rp['source_learning_delta']==learn['learning_delta'],'actual_learning_link')
                    need(w['mission_commits'][:11]==prefix and len(w['mission_commits'])==13 and q['active_from_cycle']==2,'mission_fork')
                    need(q['source_debt_sha256']==digest(loop.debt) and q['open_debts']==audit['open_debts'],'debt_relation')
                    need(q['old_native_obstructions']==['current_plan_source_wa_state_digest_mismatch','legacy_compiler_route_projection_mismatch'],'obstructions')
                    need(all(not q[k] for k in ('debt_discharged','canonical_compiler_receipt_issued','plan_phase_activation_issued','single_use_consumption_certified','execution_permission','authority_granted')),'no_promotion')
                    ns=NAMES[:4];nd,ni,nt,nc=native(dst,ns)
                    ee=edges(ns,ni,nt,{'DecisionOSWa->PlanOS':w['wa_activation']})
                    need(row['native_events']==sum(nc.values())==30 and row['edges']==ee and row['replan_events']==len(w['replan']['events'])==7,'next_transition_relation')
                    need(all(nt[n]==w[s]['snapshot'] for n,s in zip(ns,STEMS)) and all(not s['effectful'] for s in nt['PlanOS']['steps']),'successor_native_relation')
                    nd.update({'successor/witness.json':seal(w)+b'\n','successor/assessment.json':seal(spec)+b'\n',
                               'source/learn.json':seal(learn)+b'\n','source/debt.json':loop.debt+b'\n'})
                    image_check('next-'+name,nd,row)
                    checks.append(dict(name='next-'+name,stores=4,edges=len(ee),events=sum(nc.values()),roots=len(nd)))
                    pair.append((spec,w))
                if len(pair)==2:
                    spec,w=pair[0];other,hold=pair[1]
                    need(w['constrained']==hold['constrained'] and w['receipt']['selected_candidate_id']!=hold['receipt']['selected_candidate_id'],'same_constraint_different_choice')
                    z=audit_generation(loop,other,seal(w));need(z['status']==BLOCKED,'cross_assessment')
                    negative.append([label,'cross_assessment',z['status']])
                spec,w=pair[0]
                z=audit_generation(loop,spec,None);need(z['status']==NO_DATA,'missing_witness')
                negative.append([label,'missing_witness',z['status']])
                changed=dict(w,replan=dict(w['replan'],genesis=dict(w['replan']['genesis'],source_learn_state_digest='0'*64)))
                z=audit_generation(loop,spec,seal(changed));need(z['status']==BLOCKED,'different_learning')
                negative.append([label,'other_learning',z['status']])
                no_host.assert_not_called()
            print('PASS independent original bytes, learning links and archive '+label,flush=True)
    assert_active_imports(repo,profile['grave_paths'])
    need(len(checks)==11 and sum(v['stores'] for v in checks)==60 and sum(v['edges'] for v in checks)==49 and sum(v['events'] for v in checks)==418,'whole_domain')
    need(totals['roots']==sum(v['roots'] for v in checks)==228 and totals['original_bytes']==result['original_bytes']==3722111 and totals['compact_bytes']==result['compact_bytes']==2674873,'archive_totals')
    need(negative==result['negative_checks'] and len(negative)==11,'all_negatives')
    final=dict(status='SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',saved_evidence_files=27,deterministic_files=12,
               original_native_stores=60,typed_edges=49,native_events=418,replan_events=49,
               source_cases=4,successors=7,exact_restored_roots=228,archive_totals=totals,
               checks=checks,negative_checks=negative,original_byte_reconciliation=True,independent_decoder_reused=True,
               R16_independent_pending=True,authority=False,execution_permission=False,full_integration=False,
               live_memory_authority_connected=False,self_organization_connected=False,formal_descent=False)
    with out.open('xb') as f:f.write(seal(final)+b'\n')
    print(final['status'],flush=True)
if __name__=='__main__':run(*(Path(x) for x in sys.argv[1:]))
