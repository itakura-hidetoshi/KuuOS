"""Independent R20 archive/native relation, using unchanged original fixtures.

The unchanged R20 probe is separately replayed without host calls. This
checker uses the original *local fixture* construction as an independent
reference for the missing auxiliary witnesses, not a new real host effect.
The R19 dictionary representation is decoded independently, with the pinned
R17 reference walker verifying exact roots against native store bytes.
No R20 probe import, no live authority, no arbitrary recovery certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from unittest.mock import patch
import json,sys,tempfile

def run(repo,normal,optimized,out):
    sys.path.append(str(repo))
    c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'integration'))
    from reconcile_native_cycle_v9_r17_independent import decode_image,need,digest,seal,read,inv,NAMES,STEMS
    sys.path.insert(0,str(c/'r10'))
    from run_generation import assessment,build_loop,construct,audit_generation,PASS,BLOCKED,NO_DATA
    from closed_loop_replay import audit_loop
    from grave_registry import verify_repository,assert_active_imports
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    from runtime.kuuos_lean_python_decision_plan_handoff_v0_3 import EDGE_SPECS
    from runtime.kuuos_lean_python_lineage_handoff_v0_2 import HANDOFF_CONTRACTS
    from runtime.kuuos_lean_python_plan_act_admission_v0_4 import ACT_PLAN_PAIRS
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    e=c/'evidence/integration'
    saved=e/'reassembly-v9-r20-archive-functional-equivalence-r2'
    parent=e/'reassembly-v9-r19-whole-cycle-organization-independent-r2'
    earlier=e/'reassembly-v9-r18-learn-next-cycle-independent'
    receipts={}
    for directory,count,status in ((saved,4,'SCOPED_REASSEMBLY_V9_R20_ARCHIVE_FUNCTIONAL_EQUIVALENCE_PASS'),
         (parent,12,'SCOPED_REASSEMBLY_V9_R19_INDEPENDENT_PASS'),(earlier,29,'SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS')):
        rec=json.loads((directory/'receipt.json').read_bytes());actual=inv(directory);actual.pop('receipt.json')
        need(actual==rec['files'] and len(actual)==count and rec['status']==status,'saved_evidence:'+directory.name)
        receipts[directory.name]=rec
    sr=receipts[saved.name];p=receipts[parent.name]
    need(sr['tested_head']=='612db28b66b830cd5a4865793aaabc47a0ff419a' and sr['run_id']=='47965146639','fixed_R20_scope')
    need(inv(saved/'normal')==inv(saved/'optimized')==inv(normal)==inv(optimized) and len(inv(normal))==1,'all_deterministic_R20')
    result=read(normal/'result.json');need(all(sr[k]==v for k,v in result.items()),'R20_result')
    need(result['source_fixture_executor_calls']==0,'R20_probe_no_fixture_execution')
    archive=(parent/'normal/archive.json').read_bytes()
    need(digest(archive)==p['lazy_sha256'] and len(archive)==1582050,'R19_capsule')
    inventory=read(parent/'normal/root-inventory.json')
    capsule=json.loads(archive);need(seal(capsule)+b'\n'==archive and capsule['schema']=='r23_ref_string_v1','dictionary_schema')
    words=capsule['strings'];need(words==sorted(set(words)),'dictionary_order')
    def index_at(x,items):
        need(type(x) is int and 0<=x<len(items),'index_range');return items[x]
    def dictionary(x):
        if type(x) is list:return [dictionary(y) for y in x]
        if type(x) is not dict:return x
        if '@s' in x:
            need(set(x)=={'@s'},'string_reference');return index_at(x['@s'],words)
        return {k:dictionary(v) for k,v in x.items()}
    index=dictionary(capsule['body']);hashes=index['hashes']
    need(index['schema']=='r23_ref_index_v1' and hashes==sorted(set(hashes)) and len(hashes)==len(index['objects'])==897,'reference_inventory')
    def refs(x):
        if type(x) is list:return [refs(y) for y in x]
        if type(x) is not dict:return x
        if '@r' in x:
            need(set(x)=={'@r'},'object_reference');return {'__r23_exact_ref__':index_at(x['@r'],hashes)}
        return {k:refs(v) for k,v in x.items()}
    image=dict(version='r23_exact_memory_image_v1',roots=refs(index['roots']),objects={k:refs(v) for k,v in zip(hashes,index['objects'],strict=True)})
    raw=seal(image)+b'\n';need(len(raw)==2190655 and digest(raw)==p['original_image_sha256'],'shared_image_identity')
    prior=read(earlier/'normal/result.json')
    sources={r['name']:r for r in prior['source_cases']}
    nexts={r['name']:r for r in prior['successors']}
    saved_sources={};saved_nexts={}
    for case in result['cases']:
        name=case['context'];row=case['source']
        if name in saved_sources:need(saved_sources[name]==row,'reactivated_source')
        saved_sources[name]=row
        for successor in case['successors']:
            k=successor['name']
            if k in saved_nexts:need(saved_nexts[k]==successor,'reactivated_successor')
            saved_nexts[k]=successor
    need(len(saved_sources)==4 and len(saved_nexts)==7,'R20_unique_domain')
    variants=[('divergent','DIVERGENT','FAILED','repair','plan_assumption','repair'),
      ('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve'),
      ('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve'),
      ('matched','MATCHED','PASSED','hold','no_change','hold')]
    docs={};cases={};parents={};rows=[];negative=[]
    count=dict(stores=0,initial_final_state_hashes=0,event_hashes=0,commit_hashes=0,
       event_history_entries=0,typed_edges=0,handoff_equal_fields=0,mission_events=0,
       mission_commits=0,replan_events=0,replan_states=0,successor_receipts=0,auxiliary_images=0)
    def hash_field(x,k):
        return digest(seal({a:b for a,b in x.items() if a!=k}))
    def add(owner,ds,expected):
        pin={k:digest(v) for k,v in ds.items()};need(pin==expected,'prior_root_inventory:'+owner)
        keys=[]
        for k,b in ds.items():
            address=owner+'/'+k;need(address not in docs,'address_collision')
            docs[address]=b;keys.append(address)
        cases[owner]=sorted(keys)
    def mission(rs,c,ms):
        prev=None
        for row in rs:
            ev=row['event']
            need(hash_field(ev,'mission_cycle_event_digest')==ev['mission_cycle_event_digest'] and row['event_digest']==ev['mission_cycle_event_digest'],'mission_event_hash')
            need(hash_field(row,'mission_cycle_store_commit_digest')==row['mission_cycle_store_commit_digest'],'mission_commit_hash')
            need(row['source_state_digest']==ev['source_cycle_state_digest'] and (prev is None or row['source_state_digest']==prev),'mission_chain')
            need(row['mission_id']==ev['mission_id']==c['mission_id'] and row['contract_digest']==ev['contract_digest']==c['mission_contract_digest'] and row['mission_state']==ms,'mission_identity')
            prev=row['result_state_digest'];count['mission_events']+=1;count['mission_commits']+=1
        return prev
    def native(root,names,upper=False):
        ds={};initial={};terminal={};events={};total=0
        for i,(n,s) in enumerate(zip(names,STEMS)):
            loc=root/'upper'/s if upper and i<4 else root/s
            st=core._new_store(n,loc)[0]
            g,l,f=(v.read_bytes() for v in (st.genesis_path,st.ledger_path,st.snapshot_path))
            a,b=json.loads(g),json.loads(f);initial[n]=a;terminal[n]=b
            need(st.recover(require_snapshot_match=True)==b,'native_recovery:'+n)
            sd,ed,cd=(s+'_state_digest',s+'_event_digest',s+'_store_commit_digest')
            for q in (a,b):
                need(hash_field(q,sd)==q[sd],'state_hash:'+n);count['initial_final_state_hashes']+=1
            prev=a[sd];last='';evs=[]
            for j,line in enumerate(l.splitlines(),1):
                r=json.loads(line);ev=r['event']
                need(r['commit_index']==ev['event_index']==j and r['predecessor_commit_digest']==last and r['predecessor_'+sd]==ev['expected_'+sd]==prev,'native_chain:'+n)
                need(hash_field(ev,ed)==ev[ed] and hash_field(r,cd)==r[cd],'native_hashes:'+n)
                hist={k:ev[k] for k in ('event_index','source_phase','target_phase','artifact_digest',ed,'created_at_ms')}
                need(b['event_history'][j-1]==hist and b['processed_event_digests'][j-1]==ev[ed],'native_history:'+n)
                prev=r['result_'+sd];last=r[cd];evs.append(ev)
                count['event_hashes']+=1;count['commit_hashes']+=1;count['event_history_entries']+=1
            need(prev==b[sd] and b['event_index']==len(evs),'terminal_chain:'+n)
            events[n]=evs;total+=len(evs);count['stores']+=1
            for k,raw in zip(('genesis.json','ledger.jsonl','snapshot.json'),(g,l,f)):ds[n+'/'+k]=raw
        return ds,initial,terminal,events,total
    def edges(names,initial,terminal,rc):
        for a,b in zip(names,names[1:]):
            key=a+'->'+b
            z=path.audit_typed_path({a:terminal[a],b:initial[b]},receipts={key:rc[key]} if key in rc else {},start=a,end=b)
            need(z.status==path.PASS and len(z.edge_audits)==1,'typed_edge:'+key)
            if (a,b) in EDGE_SPECS:pairs=EDGE_SPECS[a,b].equal_fields
            elif (a,b) in HANDOFF_CONTRACTS:pairs=HANDOFF_CONTRACTS[a,b].equal_fields
            elif (a,b)==('PlanOS','ActOS'):pairs=tuple((x,y) for y,x in ACT_PLAN_PAIRS)
            else:raise ValueError('unknown_edge')
            for x,y in pairs:
                need(x in terminal[a] and y in initial[b] and seal(terminal[a][x])==seal(initial[b][y]),'edge_field:'+key+':'+x)
                count['handoff_equal_fields']+=1
            count['typed_edges']+=1
    with tempfile.TemporaryDirectory(prefix='r20-independent-reference-') as tmp:
        t=Path(tmp)
        for label,obs,ver,learning,scope,kind in variants:
            source=t/('source-'+label)
            # Only this independent *fixture reference* uses fixture.success.
            # R20's actual replay has zero fixture executor calls.
            loop,_=build_loop(source,label,obs,ver,learning,scope)
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('no_host_during_reconciliation')) as no_host:
                audit=audit_loop(loop);need(audit['status']==PASS,'original_loop')
                ds,ini,ter,evs,total=native(source,NAMES,True)
                edges(NAMES,ini,ter,{'DecisionOSWa->PlanOS':json.loads(loop.wa_activation),'PlanOS->ActOS':json.loads(loop.plan_activation)})
                c0=json.loads(loop.first_cycle.contract);ms=json.loads(loop.first_cycle.mission_state)
                prefix=[json.loads(x) for x in loop.first_cycle.commits+loop.mission.commits[:-1]]
                tail=[json.loads(x) for x in loop.mission.commits]
                need(len(prefix)==11 and len(tail)==6 and prefix[6:]==tail[:5],'mission_prefix_tail')
                need(mission(prefix[:6]+tail,c0,ms)==json.loads(loop.mission.snapshot)['mission_cycle_state_digest'],'mission_final')
                ds.update({'mission/prefix.json':seal(prefix)+b'\n','mission/historical_tail.json':seal(tail)+b'\n',
                    'mission/contract.json':loop.first_cycle.contract+b'\n','mission/state.json':loop.first_cycle.mission_state+b'\n','debt.json':loop.debt+b'\n'})
                owner='source-'+label;parents[owner]=[]
                add(owner,ds,sources[label]['memory']['pins'])
                detail=saved_sources[label]
                aux=dict(mission_initial=digest(loop.first_cycle.initial),mission_final=digest(loop.first_cycle.final),
                    wa_activation=digest(loop.wa_activation),plan_activation=digest(loop.plan_activation),
                    fixture_host_bundle=digest(loop.host_bundle),history_only_replan=digest(loop.replan.snapshot))
                need(aux==detail['auxiliary_reconstructed'],'auxiliary_constructor_reference:'+label)
                count['auxiliary_images']+=len(aux)
                need(detail['root_pins']==sources[label]['memory']['pins'] and detail['native_events']==total==52 and detail['typed_edges']==7 and detail['mission_events']==12 and detail['open_debts']==audit['open_debts'] and detail['learn_state_digest']==ter['LearnOS']['learn_state_digest'],'R20_source_reference')
                need(not detail['authority'] and not detail['external_receipt_authenticated'] and not detail['independently_supplied_request'],'source_nonpromotion')
                learn=ter['LearnOS'];rows.append(dict(case=owner,roots=len(ds),native_events=total,auxiliary=aux))
                opts=[('hold',assessment(loop,kind))] if kind=='hold' else [(kind,assessment(loop,kind,veto=kind=='repair',appeal=kind=='reobserve')),('hold',assessment(loop,kind,favor_hold=True))]
                pair=[]
                for suffix,spec in opts:
                    name=label+'-'+suffix;target='next-'+name;dst=t/target
                    w=construct(loop,spec,dst);r=w['receipt']
                    z=audit_generation(loop,spec,seal(w));need(z['status']==PASS and z['receipt']==r==nexts[name]['receipt'],'R10_original_generation')
                    ns=NAMES[:4];nd,ni,nt,ne,nc=native(dst,ns)
                    edges(ns,ni,nt,{'DecisionOSWa->PlanOS':w['wa_activation']})
                    for n,s in zip(ns,STEMS):
                        need(w[s]['genesis']==ni[n] and w[s]['snapshot']==nt[n] and w[s]['events']==ne[n],'successor_witness_trace')
                    need(w['mission_commits'][:11]==prefix and len(w['mission_commits'])==13,'successor_prefix')
                    need(mission(w['mission_commits'],c0,ms)==w['mission_snapshot']['mission_cycle_state_digest'],'successor_mission')
                    rp=w['replan']
                    for s in (rp['genesis'],rp['snapshot'],w['constrained']):
                        need(hash_field(s,'replan_state_digest')==s['replan_state_digest'],'replan_state_hash');count['replan_states']+=1
                    for ev in rp['events']:
                        need(hash_field(ev,'replan_event_digest')==ev['replan_event_digest'],'replan_event_hash');count['replan_events']+=1
                    need(rp['genesis']['source_learn_state_digest']==learn['learn_state_digest'] and rp['genesis']['source_learning_delta_digest']==learn['learning_delta_digest'],'learning_relation')
                    need(w['historical_debt']==json.loads(loop.debt) and r['open_debts']==audit['open_debts'] and r['source_debt_sha256']==digest(loop.debt),'debt')
                    need(digest(seal(r))==w['receipt_sha256'],'successor_receipt_hash');count['successor_receipts']+=1
                    nd.update({'successor/witness.json':seal(w)+b'\n','successor/assessment.json':seal(spec)+b'\n','source/learn.json':seal(learn)+b'\n','source/debt.json':loop.debt+b'\n'})
                    parents[target]=[owner];add(target,nd,nexts[name]['memory']['pins'])
                    need(all(not r[k] for k in ('authority_granted','execution_permission','debt_discharged','canonical_compiler_receipt_issued','plan_phase_activation_issued','single_use_consumption_certified')) and all(not s['effectful'] for s in nt['PlanOS']['steps']),'future_boundary')
                    detail=dict(name=target,witness_sha256=digest(seal(w)+b'\n'),route=r['route'],selected=r['selected_candidate_id'],
                        native_events=nc,typed_edges=3,replan_events=len(rp['events']),open_debts=r['open_debts'],
                        obstructions=r['old_native_obstructions'],receipt_sha256=w['receipt_sha256'])
                    need(detail==saved_nexts[target],'R20_successor_reference:'+name)
                    rows.append(dict(case=target,roots=len(nd),native_events=nc,receipt_sha256=w['receipt_sha256']))
                    pair.append((spec,w))
                if len(pair)==2:
                    s,w=pair[0];s2,w2=pair[1]
                    need(w['constrained']==w2['constrained'] and w['receipt']['selected_candidate_id']!=w2['receipt']['selected_candidate_id'],'preference_boundary')
                    need(audit_generation(loop,s2,seal(w))['status']==BLOCKED,'independent_cross_assessment')
                    negative.append([label,'cross_assessment','BLOCKED'])
                s,w=pair[0];need(audit_generation(loop,s,None)['status']==NO_DATA,'independent_missing')
                negative.append([label,'missing_witness','NO_DATA'])
                no_host.assert_not_called()
            print('PASS R20 independent fixture reference '+label,flush=True)
    need(len(rows)==11 and len(docs)==228 and sum(map(len,docs.values()))==3722111,'reference_domain')
    pins,objects=decode_image(image,docs)
    need(objects==897 and pins=={k:v['sha256'] for k,v in inventory['roots'].items()},'independent_archive_bytes')
    need(inventory==dict(roots={k:{'sha256':v} for k,v in pins.items()},case_roots=cases,case_parents=parents,authority=False),'full_binding_inventory')
    want=dict(stores=60,initial_final_state_hashes=120,event_hashes=418,commit_hashes=418,event_history_entries=418,typed_edges=49,handoff_equal_fields=656,mission_events=139,mission_commits=139,replan_events=49,replan_states=21,successor_receipts=7,auxiliary_images=24)
    need(count==want,'complete_structural_counts:'+repr(count))
    need(len(result['checks'])==7 and len(result['negative_checks'])==12 and result['actual_source_native_events']==260 and result['actual_successor_native_events']==270 and result['actual_replan_events']==63,'R20_reexecution_scope')
    assert_active_imports(repo,profile['grave_paths'])
    final=dict(status='SCOPED_REASSEMBLY_V9_R20_INDEPENDENT_PASS',counts=count,roots=228,global_objects=897,
        original_bytes=3722111,archive_bytes=len(archive),saved_R20_evidence=4,deterministic_files=1,
        separate_fixture_reference_cases=4,reference_successors=7,actual_R20_source_reconstructions=5,actual_R20_successor_generations=9,
        R20_probe_fixture_executor_calls=0,independent_reference_is_local_fixture_only=True,
        rows=rows,independent_reference_negative_checks=negative,exact_reference_bytes=True,all_auxiliary_images_equal=True,
        R16_independent_pending=True,authority=False,execution_permission=False,full_integration=False,formal_descent=False,
        live_memory_authority_connected=False,independent_request_authenticated=False,source_retirement=False)
    with out.open('xb') as f:f.write(seal(final)+b'\n')
    print(final['status'],flush=True)
if __name__=='__main__':run(*(Path(x) for x in sys.argv[1:]))
