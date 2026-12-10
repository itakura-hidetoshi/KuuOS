"""R18 finite native learning-to-next-cycle connection.
R7 R2 is a distinct historical fixture, never substituted for R17.
Reconstruct its eight actual native stores through v0.2, then pass the
reconstructed witness to unchanged R10 generation. Replay the resulting
four native decision/plural/Wa/plan ledgers through the same writer.
No new selector, compiler, issuer, host action, or canonical mission
semantics. Preserve the known native compiler obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import replace
from hashlib import sha256
from pathlib import Path
from unittest.mock import patch
import importlib.util
import json,sys,tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def seal(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def digest(raw):return sha256(raw).hexdigest()
def write(p,v):
    with p.open('xb') as f:f.write(seal(v)+b'\n')

STEMS=('decision','plural','wa','plan','act','observe','verify','learn')
UPPER={'DecisionOSPlural':('plural_id','thresholds'),'DecisionOSWa':('wa_id','weights','thresholds'),
       'PlanOS':('plan_id','plan_budget','maximum_step_risk')}

def surfaces(store):
    return tuple(p.read_bytes() for p in (store.genesis_path,store.ledger_path,store.snapshot_path))

def replay(original,root,names,receipts,core,path):
    """Use the common native writer, and the real upper handoff constructor.
    Other genesis images are already validated by original R7/R10 audits.
    """
    roots={name:root/stem for name,stem in zip(names,STEMS)}
    tips={};terminal={};genesis={};docs={};counts={};stores={};edges=[]
    for i,name in enumerate(names):
        before=surfaces(original[name]);g=json.loads(before[0])
        store=core._new_store(name,roots[name])[0]
        if name in UPPER:
            prev=names[i-1];key=prev+'->'+name
            config={k:g[k] for k in UPPER[name]};config['now_ms']=g['updated_at_ms']
            x=core.initialize_successor(prev,roots[prev],name,roots[name],
                 expected_source_tip=tips[prev],config=config,replan_activation_receipt=receipts.get(key))
            need(x.target.state==g and x.source_tip==tips[prev],'constructor:'+name)
        else:store.initialize(g)
        tip=core.observe_native(name,roots[name]).tip
        rows=[json.loads(row) for row in before[1].splitlines()]
        need(bool(rows),'empty_ledger:'+name)
        for row in rows:
            c=core.commit_native(name,roots[name],row['event'],expected_tip=tip)
            need(c.result['status']=='APPLIED' and c.tip.commit_digest==row[STEMS[i]+'_store_commit_digest'],'commit:'+name)
            tip=core.observe_native(name,roots[name]).tip
            need(tip==c.tip,'retained_tip:'+name)
        state=core.observe_native(name,roots[name]).state
        need(surfaces(store)==before and state==json.loads(before[2]),'exact_native_bytes:'+name)
        need(surfaces(original[name])==before,'original_mutation:'+name)
        tips[name]=tip;terminal[name]=state;genesis[name]=g;stores[name]=store;counts[name]=len(rows)
        for k,raw in zip(('genesis.json','ledger.jsonl','snapshot.json'),before):
            docs[name+'/'+k]=('jsonl' if k.endswith('jsonl') else 'json',raw)
        if i:
            prev=names[i-1];key=prev+'->'+name
            z=path.audit_typed_path({prev:terminal[prev],name:g},
                receipts={key:receipts[key]} if key in receipts else {},start=prev,end=name)
            need(z.status==path.PASS and len(z.edge_audits)==1,'typed_edge:'+key+':'+str(z.violations)+str(z.missing))
            edges.append(key)
    for n in names:need(core.observe_native(n,roots[n]).tip==tips[n],'final_reobservation:'+n)
    return dict(roots=roots,tips=tips,states=terminal,genesis=genesis,stores=stores,counts=counts,docs=docs,edges=edges)

def load_codec(repo):
    spec=importlib.util.spec_from_file_location('r23_fixed_codec',repo/'research/minimal_core/r23/memory_image.py')
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module

def pack(codec,docs,out):
    image=codec.pack(docs);pins={k:digest(v[1]) for k,v in docs.items()}
    need(all(codec.unpack(image,k,pins[k])==v[1] for k,v in docs.items()),'exact_memory_roundtrip')
    write(out,image)
    return dict(roots=len(docs),pins=pins,original_bytes=sum(len(v[1]) for v in docs.values()),compact_bytes=len(out.read_bytes()),shared_objects=len(image['objects']))

def run(repo,out):
    c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r10'))
    from run_generation import assessment,build_loop,construct,audit_generation,PASS,BLOCKED,NO_DATA
    from closed_loop_replay import audit_loop
    from upper_replay import capture as capture_upper
    from run_original_store_replay import capture as capture_lower
    from grave_registry import verify_repository,assert_active_imports
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_minimal_core_reassembly_v9_r17 as r17
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    codec=load_codec(repo);out.mkdir(parents=True,exist_ok=False)
    results=[];sources=[];negatives=[]
    variants=[('divergent','DIVERGENT','FAILED','repair','plan_assumption','repair'),
              ('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve'),
              ('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve'),
              ('matched','MATCHED','PASSED','hold','no_change','hold')]
    with tempfile.TemporaryDirectory(prefix='r18-core-cycle-') as tmp:
        t=Path(tmp)
        for label,obs,ver,learning,scope,kind in variants:
            original_root=t/('original-'+label)
            loop,info=build_loop(original_root,label,obs,ver,learning,scope)
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('R18_no_reinvoke')) as forbidden:
                prior=audit_loop(loop);need(prior['status']==PASS,'original_R7:'+label)
                original={n:core._new_store(n,(original_root/'upper'/stem if i<4 else original_root/stem))[0]
                         for i,(n,stem) in enumerate(zip(r17.NAMES,STEMS))}
                rc={'DecisionOSWa->PlanOS':json.loads(loop.wa_activation),'PlanOS->ActOS':json.loads(loop.plan_activation)}
                x=replay(original,t/('replay-'+label),r17.NAMES,rc,core,path)
                audit=r17.audit_cycle(x['roots'],x['tips'],rc)
                need(audit['status']==r17.STATUS and len(audit['edges'])==7,'R17_source_cycle:'+label)
                # Construct the input witness from the actual replayed native files.
                upper=tuple(capture_upper(stem,x['stores'][n],json.loads(q.arguments))
                      for stem,n,q in zip(STEMS[:4],r17.NAMES[:4],loop.upper))
                act=capture_upper('act',x['stores']['ActOS'],json.loads(loop.act.arguments))
                lower=tuple(capture_lower(x['stores'][b],(a,b),x['states'][a],json.loads(q.initial.arguments))
                      for (a,b),q in zip(zip(r17.NAMES[4:7],r17.NAMES[5:8]),loop.lower))
                reconstructed=replace(loop,upper=upper,act=act,lower=lower)
                need(reconstructed==loop,'historical_witness_exact:'+label)
                rr=audit_loop(reconstructed);need(rr['status']==PASS and rr['open_debts']==prior['open_debts'],'replayed_R7:'+label)
                learn=x['states']['LearnOS'];need(seal(learn)==reconstructed.lower[-1].snapshot,'learn_source_bytes')
                prefix=[json.loads(v) for v in reconstructed.first_cycle.commits+reconstructed.mission.commits[:-1]]
                need(len(prefix)==11 and prefix[-1]['event']['to_phase']=='learn','mission_learn_prefix')
                source_docs=dict(x['docs'])
                source_docs.update({'mission/prefix.json':('json',seal(prefix)+b'\n'),
                    'mission/historical_tail.json':('json',seal([json.loads(v) for v in reconstructed.mission.commits])+b'\n'),
                    'mission/contract.json':('json',reconstructed.first_cycle.contract+b'\n'),
                    'mission/state.json':('json',reconstructed.first_cycle.mission_state+b'\n'),
                    'debt.json':('json',reconstructed.debt+b'\n')})
                sm=pack(codec,source_docs,out/('source-'+label+'.json'))
                sources.append(dict(name=label,native_events=sum(x['counts'].values()),edges=x['edges'],memory=sm,
                    learn_state_digest=learn['learn_state_digest'],learning_delta_digest=learn['learning_delta_digest'],
                    observation=obs,verification=ver,open_debts=rr['open_debts']))
                opts=[('hold',assessment(reconstructed,kind),'HOLD','r10-hold')] if kind=='hold' else [
                    (kind,assessment(reconstructed,kind,veto=kind=='repair',appeal=kind=='reobserve'),
                     'REPAIR_PLAN' if kind=='repair' else 'OBSERVATION_PLAN','r10-'+kind),
                    ('hold',assessment(reconstructed,kind,favor_hold=True),'HOLD','r10-hold')]
                pair=[]
                for suffix,spec,route,selected in opts:
                    name=label+'-'+suffix;dest=t/('next-'+name)
                    w=construct(reconstructed,spec,dest)
                    a=audit_generation(reconstructed,spec,seal(w))
                    need(a['status']==PASS and a['receipt']==w['receipt'],'R10_generation:'+name)
                    r=w['receipt'];rp=w['replan']['genesis']
                    need(rp['source_learn_state_digest']==learn['learn_state_digest'] and rp['source_learning_delta_digest']==learn['learning_delta_digest'] and rp['source_learning_delta']==learn['learning_delta'],'learn_replan_link:'+name)
                    need(w['mission_commits'][:11]==prefix and len(w['mission_commits'])==13 and r['active_from_cycle']==2,'mission_fork:'+name)
                    need(all(learn['learn_state_digest'] in v['supporting_evidence_digests'] for v in w['decision']['snapshot']['options']),'learn_decision_link:'+name)
                    need(r['route']==route and r['selected_candidate_id']==selected and r['previous_wa_state_digest']!=r['new_wa_state_digest'],'route:'+name)
                    need(r['source_debt_sha256']==digest(reconstructed.debt) and r['open_debts']==rr['open_debts'],'debt_preserved:'+name)
                    need(not any(r[k] for k in ('debt_discharged','canonical_compiler_receipt_issued','plan_phase_activation_issued','single_use_consumption_certified','execution_permission','authority_granted')),'future_nonpromotion:'+name)
                    need(r['old_native_obstructions']==['current_plan_source_wa_state_digest_mismatch','legacy_compiler_route_projection_mismatch'],'compiler_obstructions:'+name)
                    ns=r17.NAMES[:4]
                    originals={n:core._new_store(n,dest/stem)[0] for n,stem in zip(ns,STEMS)}
                    nxt=replay(originals,t/('next-replay-'+name),ns,{'DecisionOSWa->PlanOS':w['wa_activation']},core,path)
                    need(all(nxt['states'][n]==w[stem]['snapshot'] for n,stem in zip(ns,STEMS)),'successor_store_binding:'+name)
                    need(all(not v['effectful'] for v in nxt['states']['PlanOS']['steps']),'no_effectful_successor:'+name)
                    if suffix=='repair':need(len(r['veto_records'])==1,'veto_preserved')
                    if suffix=='reobserve':need(len(r['appeal_history'])==1,'appeal_preserved')
                    docs=dict(nxt['docs']);docs['successor/witness.json']=('json',seal(w)+b'\n')
                    docs['successor/assessment.json']=('json',seal(spec)+b'\n')
                    docs['source/learn.json']=('json',seal(learn)+b'\n')
                    docs['source/debt.json']=('json',reconstructed.debt+b'\n')
                    nm=pack(codec,docs,out/('next-'+name+'.json'))
                    results.append(dict(name=name,route=route,selected=selected,native_events=sum(nxt['counts'].values()),
                        edges=nxt['edges'],replan_events=len(w['replan']['events']),mission_events=len(w['mission_commits']),
                        learn_state_digest=learn['learn_state_digest'],memory=nm,receipt=r))
                    pair.append((spec,w))
                    for n in r17.NAMES:need(surfaces(original[n])==surfaces(x['stores'][n]),'source_still_exact:'+n)
                if len(pair)==2:
                    s,w=pair[0];other,hold=pair[1]
                    need(w['constrained']==hold['constrained'] and w['receipt']['selected_candidate_id']!=hold['receipt']['selected_candidate_id'],'preference_not_admissibility:'+label)
                    z=audit_generation(reconstructed,other,seal(w));need(z['status']==BLOCKED,'cross_assessment')
                    negatives.append([label,'cross_assessment',z['status']])
                s,w=pair[0]
                for name,raw,want in [('missing_witness',None,NO_DATA),('other_learning',seal(dict(w,replan=dict(w['replan'],genesis=dict(w['replan']['genesis'],source_learn_state_digest='0'*64)))),BLOCKED)]:
                    z=audit_generation(reconstructed,s,raw);need(z['status']==want,'negative:'+label+':'+name)
                    negatives.append([label,name,z['status']])
                forbidden.assert_not_called()
            print('PASS source and successors '+label,flush=True)
    assert_active_imports(repo,profile['grave_paths'])
    need(len(sources)==4 and len(results)==7 and len(negatives)==11,'case_domain')
    write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R18_LEARN_NEXT_CYCLE_PASS',
        source_cases=sources,successors=results,negative_checks=negatives,
        source_native_stores=32,source_typed_edges=28,successor_native_stores=28,successor_typed_edges=21,
        source_native_events=sum(x['native_events'] for x in sources),successor_native_events=sum(x['native_events'] for x in results),
        replan_events=sum(x['replan_events'] for x in results),
        exact_restored_roots=sum(x['memory']['roots'] for x in sources+results),
        original_bytes=sum(x['memory']['original_bytes'] for x in sources+results),
        compact_bytes=sum(x['memory']['compact_bytes'] for x in sources+results),
        R17_independent_preserved=True,R17_fixture_identity_substitution=False,
        finite_learn_next_cycle_connected=True,live_memory_authority_connected=False,
        self_organization_connected=False,full_integration=False,authority=False,
        execution_permission=False,formal_descent=False,R16_independent_pending=True))
    print('SCOPED_REASSEMBLY_V9_R18_LEARN_NEXT_CYCLE_PASS',flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
