"""R23 MemoryOS connection: exact archived history and finite future responses.

No historical signing, actual admission, MemoryOS writeback or Lean claim.
The existing R22 transition engine and Qi compaction planner are reused.
"""
import argparse,sys,json,hashlib,traceback
from pathlib import Path
from copy import deepcopy
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
for p in (ROOT/'r3',ROOT/'r22',ROOT/'r22_r2',HERE,ROOT.parent.parent):sys.path.insert(0,str(p))
import memory_image as mi
import lifecycle_common as lc
from run_common import inputs,restore,keys,fixed
from runtime.qi_process_tensor_v0_1 import evaluate_qi_process_tensor,BOUNDARY_FIELDS
from runtime.kuuos_runtime_daemon_qi_process_tensor_trace_compaction_planner_v0_1 import compile_qi_process_tensor_trace_compaction_plan as plan
from runtime.kuuos_runtime_daemon_qi_memoryos_process_tensor_retrieval_replay_v0_1 import build_qi_memoryos_process_tensor_retrieval_replay as retrieval
BASE=Path('research/minimal_core')
R22={
 'first':('evidence/r22/r2-ci-47578891315-job-145858547064.json','82f75eb76e2a335dc61d8a63f895ed2814b2b04a'),
 'independent':('evidence/r22/independent-ci-47579642728-job-145860902698.json','48a6ebf150728966246d1aa4aaafb2e1234d97d6')}
PASS='RUNTIME_CHECK_PASSED'
need=mi.need
seal=mi.seal
h=mi.h

def collect(repo,ancestor,first,independent):
    e,history,_=inputs(repo,ancestor)
    docs={};records={}
    def register(label,rec):
        restored=restore(rec)
        need(restored['state']['memorial']==rec['memorial'],'original_memorial')
        for name,kind,raw in [('basis','json',seal(rec['basis'])+b'\n'),
                ('journal','jsonl',rec['raw']),('memorial','json',seal(rec['memorial'])+b'\n')]:
            docs[label+'/'+name]=(kind,raw)
        records[label]=rec
    for k,v in history.items():register('r18-'+k if k!='r21' else 'r21',v)
    for branch,path in [('first',first),('independent',independent)]:
        ep,blob=R22[branch];ev=json.loads(fixed(repo/BASE/ep,blob))
        need(ev['tested_head']=='99ec91d07160243a0e5b8063e86a214269cd8523' and
            ev['tested_tree']=='742bcd194d4254db6cfd444ea0fc8161190676d1' and all(ev['checks'].values()),'r22_evidence')
        need(ev['status']==('SANDBOX_SUCCESS_SCOPED_FIXTURE_ONLY' if branch=='first' else 'INDEPENDENT_CI_SUCCESS_SCOPED_FIXTURE_ONLY'),'r22_status')
        hashes=ev['artifact']['member_sha256']
        need({x.name for x in path.iterdir() if x.is_file()}==set(hashes),'r22_artifact_inventory')
        need(all(h((path/k).read_bytes())==v for k,v in hashes.items()),'r22_member_hashes')
        need(json.loads((path/'summary.json').read_bytes())==ev['summary'],'r22_summary')
        for g in ('g3','g4'):
            b=json.loads((path/f'basis-{g}.json').read_bytes())
            j=(path/f'journal-{g}.jsonl').read_bytes()
            m=json.loads((path/f'memorial-{g}.json').read_bytes())
            label='r22-'+branch+'-'+g
            register(label,dict(mode='new',basis=b,policy=lc.policy_for(b),keyprefix='r22 fixture generation '+str(b['generation'])+' ',
                raw=j,tip=ev['summary']['final_tips'][g],memorial=m,archive_sha256=hashes[f'journal-{g}.jsonl'],rows=12))
            for name in ('basis','memorial'):
                need(docs[label+'/'+name][1]==(path/f'{name}-{g}.json').read_bytes(),'r22_canonical_source:'+label)
            docs[label+'/profile']=('json',(path/f'profile-{g}.json').read_bytes())
    need(len(records)==7 and sum(x['rows'] for x in records.values())==92,'history_inventory')
    return docs,records

def decoded_records(p,docs,records):
    out={}
    for label,r in records.items():
        q=dict(r)
        for name in ('basis','journal','memorial'):
            key=label+'/'+name
            raw=mi.unpack(p,key,h(docs[key][1]))
            if name=='journal':q['raw']=raw
            else:q[name]=json.loads(raw)
        out[label]=q
    return out
def journal_rows(rec):
    rows=[json.loads(x) for x in rec['raw'].splitlines()]
    return rows,[(x['seq'],x['ref'],lc.seal(x['body']),x['tag'],x['accepted_at'],x['acceptance_tag']) for x in rows]
def prefixes(rec):
    rr,rows=journal_rows(rec);pr=lc.profile_for(rec['basis'],rec['mode']);ks=keys(rec['keyprefix'])
    states=[]
    for n in range(len(rows)+1):
        s,tip,last,_=lc.replay_rows(rec['basis'],pr,rec['policy'],ks,rows[:n])
        states.append((s,tip,last))
    need(states[-1][1]==rec['tip'] and states[-1][0]['memorial']==rec['memorial'],'prefix_terminal')
    return rr,pr,states
def intervention_response(state,p,b,profile,at):
    # Pure candidate transition, explicitly NOT authenticated admission.
    try:return dict(status='CANDIDATE_TRANSITION',state=lc.step(state,p,b,at,profile=profile))
    except (ValueError,KeyError,TypeError,IndexError) as e:
        return dict(status='BLOCKED',reason=type(e).__name__+':'+str(e))
def compare_responses(a,b):
    ar,ap,as_=prefixes(a);br,bp,bs=prefixes(b)
    need(ar==br and ap==bp and as_==bs,'prefix_or_profile_changed')
    # Every archived prefix and its actual next intervention; plus each of
    # the nine operation families with the first observed payload of that
    # family at each prefix. This is a finite, stated intervention domain.
    cases=0;actual=0;proposed=0;refused=0;responses=[]
    for i,((x,tip,last),(y,tip2,last2)) in enumerate(zip(as_,bs,strict=True)):
        if i<len(ar):
            row=ar[i];p=row['body'];at=row['accepted_at']
            u=intervention_response(x,p,a['basis'],ap,at)
            v=intervention_response(y,p,b['basis'],bp,at)
            need(u==v and u.get('state')==as_[i+1][0],'actual_next_response')
            actual+=1
        for op in lc.ROLES:
            row=next(r for r in ar if r['body']['op']==op)
            p=deepcopy(row['body']);at=last+1
            p.update(parent=tip,at=at,expires=at+50)
            q=deepcopy(p);q['parent']=tip2
            u=intervention_response(x,p,a['basis'],ap,at)
            v=intervention_response(y,q,b['basis'],bp,last2+1)
            need(u==v,'future_response_changed:'+op)
            cases+=1;proposed+=u['status']=='CANDIDATE_TRANSITION';refused+=u['status']=='BLOCKED'
            responses.append([i,op,h(seal(u))])
    return dict(prefixes=len(as_),actual_next=actual,candidate_interventions=cases,candidate_transition=proposed,
        candidate_blocked=refused,response_digest=h(seal(responses)),authority_granted=False)

def dependency_image(records):
    # Evidence-transport dependencies are explicit across policy scopes;
    # receipt edges are within each scoped history. This is not a claim that
    # the v0.68 Lean same-scope DependsOn predicate covers cross-scope edges.
    result={}
    def end(k):return k+':'+str(records[k]['rows'])
    for label,r in records.items():
        rows,_=journal_rows(r)
        parents=[]
        if label=='r21':
            for k in ('initial','independent'):
                need(r['basis']['ancestor_history_branches'][k]['terminal_tip']==records['r18-'+k]['tip'],'r21_parent')
                parents.append(end('r18-'+k))
        elif label.startswith('r22-'):
            hist=r['basis']['historical_evidence']
            for k in ('initial','independent','r21'):
                target='r18-'+k if k!='r21' else k
                need(hist[k]['tip']==records[target]['tip'] and hist[k]['archive_sha256']==records[target]['archive_sha256'],'r22_parent')
                parents.append(end(target))
            if label.endswith('-g4'):
                target=label[:-2]+'g3';need(hist['g3']['tip']==records[target]['tip'] and
                    r['basis']['ancestor_tip']==records[target]['tip'] and hist['g3']['archive_sha256']==records[target]['archive_sha256'],'g4_parent')
                parents.append(end(target))
        result[label+':0']=parents
        for i,row in enumerate(rows,1):
            need(row['body']['parent']==(h(lc.seal(r['basis'])) if i==1 else rows[i-2]['ref']),'receipt_parent')
            result[label+':'+str(i)]=[label+':'+str(i-1)]
    mi.affected(result,set())
    return result

def run(repo,ancestor,first,independent,out):
    docs,records=collect(repo,ancestor,first,independent)
    rows=[];saved={}
    def case(name,fn):
        try:x=dict(name=name,ok=True,detail=fn())
        except Exception as e:x=dict(name=name,ok=False,error=str(e),traceback=traceback.format_exc())
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def deny(fn,typ,reason):
        try:fn()
        except typ as e:
            need(reason in str(e),'wrong_rejection:'+str(e));return dict(reason=str(e))
        raise AssertionError('missing_rejection:'+reason)
    p=mi.pack(docs);packed=seal(p)+b'\n'
    (out/'memory-image.json').write_bytes(packed)
    # Persist and read the actual compact bytes; do not test in-memory only.
    p=json.loads((out/'memory-image.json').read_bytes())
    original_bytes=sum(len(v[1]) for v in docs.values())
    def exact():
        need(all(mi.unpack(p,k,h(v[1]))==v[1] for k,v in docs.items()),'original_bytes_not_recovered')
        need(len(p['roots'])==len(docs) and len(p['objects'])>0,'root_inventory')
        need(len(packed)<original_bytes,'no_memory_image_reduction')
        return dict(roots=len(docs),shared_objects=len(p['objects']),original_bytes=original_bytes,packed_bytes=len(packed),saved_bytes=original_bytes-len(packed))
    case('actual-archive-bytes-recovered-with-smaller-representation',exact)
    compact=decoded_records(p,docs,records)
    def terminal():
        for name in records:need(restore(records[name])==restore(compact[name]),'terminal_replay:'+name)
        return dict(archives=7,rows=92,tips={k:v['tip'] for k,v in compact.items()},admission_allowed=False)
    case('seven-authenticated-history-replays',terminal)
    def response():
        x={k:compare_responses(v,compact[k]) for k,v in records.items()}
        saved['responses']=x
        total={k:sum(v[k] for v in x.values()) for k in ('prefixes','actual_next','candidate_interventions','candidate_transition','candidate_blocked')}
        need(total['prefixes']==99 and total['actual_next']==92 and total['candidate_interventions']==891,'response_domain')
        return dict(total=total,per_history=x)
    case('all-prefix-and-finite-future-intervention-responses-preserved',response)
    def histories():
        a=compact['r22-first-g4'];b=compact['r22-independent-g4']
        sa=restore(a)['state'];sb=restore(b)['state']
        ops=lambda r:[x['body']['op'] for x in journal_rows(r)[0]]
        need(sa['phase']==sb['phase']=='GRAVE' and ops(a)==ops(b) and a['rows']==b['rows'] and
            a['tip']!=b['tip'] and a['basis']['ancestor_tip']!=b['basis']['ancestor_tip'] and sa!=sb,'history_collapsed')
        need(a['basis']['lineage_id']==b['basis']['lineage_id'],'lineage_split')
        return dict(same_coarse_phase_and_operation_word=True,distinct_full_states=True,same_lineage=True,
            tips=[a['tip'],b['tip']],ancestor_tips=[a['basis']['ancestor_tip'],b['basis']['ancestor_tip']],
            independent_corroboration_not_granted=True)
    case('same-coarse-state-distinct-history-and-same-lineage',histories)
    graph=dependency_image(records);compressed_graph=dependency_image(compact)
    def revocation():
        need(graph==compressed_graph,'causal_graph_changed')
        q='r22-first-g3:12'
        a=mi.affected(graph,{q});b=mi.affected(compressed_graph,{q})
        need(a==b and 'r22-first-g4:12' in a and 'r22-independent-g4:12' not in a and 'r22-independent-g3:12' not in a,'branch_revocation')
        shared=mi.affected(graph,{'r21:16'})
        need(all(k+':12' in shared for k in records if k.startswith('r22-')),'shared_ancestor_revocation')
        need(all(mi.unpack(p,k,h(v[1]))==v[1] for k,v in docs.items()),'revocation_deleted_source')
        return dict(nodes=len(graph),branch_affected=sorted(a),shared_affected_count=len(shared),history_deleted=False,
            scope='hypothetical explicit dependency overlay, not actual revocation')
    case('revocation-propagation-preserved-without-branch-collapse',revocation)
    case('cycle-is-not-admissible-provenance',lambda:deny(lambda:mi.affected({'a':['b'],'b':['a']},set()),mi.Conflict,'causal_cycle'))
    case('missing-dependency-is-not-complete-provenance',lambda:deny(lambda:mi.affected({'a':['b']},set()),mi.Conflict,'missing_parent'))
    def planner():
        r=compact['r22-independent-g4'];ar,pr,states=prefixes(r)
        q=compact['r22-first-g4'];witness=r['basis']['ancestor_tip']!=q['basis']['ancestor_tip'] and r['tip']!=q['tip']
        raw=dict(cycle_id='r23-history-projection',candidate_only=True,nonfinal_marker=True,**{k:True for k in BOUNDARY_FIELDS})
        # Indicators of measured receipt continuity and a coarse-projection
        # history distinction, not a proof of a real-linear process tensor.
        raw['process_history']=[dict(transition_visible=states[i+1][1]==x['ref'],
            memory_link_visible=x['body']['parent']==states[i][1],nonmarkov_link_visible=witness and i==len(ar)-1)
            for i,x in enumerate(ar)]
        receipt=evaluate_qi_process_tensor(raw).to_dict()
        z=plan(process_tensor_summary=receipt).to_dict()
        need(z['compaction_plan_status']=='COMPACTION_READY' and not z['grants_execution_authority'] and not z['grants_memory_overwrite_authority'],'native_planner_not_ready')
        gap=dict(receipt,nonmarkov_memory_visible=False)
        held=plan(process_tensor_summary=gap).to_dict()
        unsafe=plan(process_tensor_summary=receipt,recoverability_projection={'recoverability_status':'UNSAFE_RECOVERY'}).to_dict()
        need(held['compaction_plan_status']==unsafe['compaction_plan_status']=='COMPACTION_HELD' and
            'nonmarkov_memory_missing' in held['compaction_blockers'] and 'UNSAFE_RECOVERY' in unsafe['compaction_blockers'],'native_hold_gate')
        saved['planner']=dict(receipt=receipt,ready=z,missing_history=held,unsafe=unsafe)
        return dict(native_status=z['compaction_plan_status'],missing_history_status=held['compaction_plan_status'],unsafe_status=unsafe['compaction_plan_status'],
            authority_granted=False,linear_realization='NO_DATA')
    case('existing-qi-evaluator-and-compaction-planner-hold-boundaries',planner)
    def retrieval_boundary():
        z=retrieval(memory_entries=[]).to_dict()
        need(z['replay_status']=='QI_MEMORYOS_PROCESS_TENSOR_RETRIEVAL_REPLAY_BLOCKED' and
            not z['memory_write_performed'] and not z['grants_probe_execution_authority'],'native_retrieval_boundary')
        return dict(status=z['replay_status'],reason='no actual Qi append-writeback receipts in lifecycle archive',writeback_created=False)
    case('no-counterfeit-memoryos-writeback-or-retrieval-ready-receipt',retrieval_boundary)
    k='r22-independent-g4/basis'
    case('trusted-root-cannot-be-replaced',lambda:deny(lambda:mi.unpack(p,k,'0'*64),mi.Conflict,'trusted_root_mismatch'))
    def missing_root():
        z=deepcopy(p);del z['roots'][k]
        return deny(lambda:mi.unpack(z,k,h(docs[k][1])),mi.Missing,'root_missing')
    case('unavailable-root-remains-no-data',missing_root)
    def first_ref(x):
        if isinstance(x,dict):
            if mi.MARK in x:return x[mi.MARK]
            for v in x.values():
                z=first_ref(v)
                if z:return z
        if isinstance(x,list):
            for v in x:
                z=first_ref(v)
                if z:return z
        return None
    def missing_object():
        z=deepcopy(p);ref=first_ref(z['roots'][k]['template']);need(ref is not None,'no_test_reference')
        del z['objects'][ref]
        return deny(lambda:mi.unpack(z,k,h(docs[k][1])),mi.Missing,'object_missing')
    case('unavailable-shared-object-remains-no-data',missing_object)
    def altered():
        z=deepcopy(p);ref=first_ref(z['roots'][k]['template']);z['objects'][ref]={'changed':True}
        return deny(lambda:mi.unpack(z,k,h(docs[k][1])),mi.Conflict,'object_hash_mismatch')
    case('shared-object-tampering-blocked',altered)
    def cycle():
        z=deepcopy(p);ref=first_ref(z['roots'][k]['template']);z['objects'][ref]={mi.MARK:ref}
        return deny(lambda:mi.unpack(z,k,h(docs[k][1])),mi.Conflict,'reference_cycle')
    case('shared-object-cycle-blocked',cycle)
    def transplant():
        z=deepcopy(p);z['roots'][k]['template']=z['roots']['r22-first-g4/basis']['template']
        return deny(lambda:mi.unpack(z,k,h(docs[k][1])),mi.Conflict,'reconstructed_root_mismatch')
    case('other-history-cannot-substitute-current-root',transplant)
    def order():
        label='r22-independent-g4';r=dict(compact[label]);rr=r['raw'].splitlines()
        rr[0],rr[1]=rr[1],rr[0];r['raw']=b'\n'.join(rr)+b'\n';r['archive_sha256']=h(r['raw'])
        return deny(lambda:restore(r),ValueError,'journal_chain')
    case('reordered-signed-interventions-not-equivalent',order)
    def no_mutation():
        need(all(mi.unpack(p,k,h(v[1]))==v[1] for k,v in docs.items()),'source_changed')
        need(h((out/'memory-image.json').read_bytes())==h(packed),'memory_image_changed')
        return dict(archive_retained=True,source_overwrite=False,actual_revocation=False,actual_retirement=False)
    case('historical-memory-retained-no-authority-transfer',no_mutation)
    summary=dict(version='r23_memory_bridge_summary_v1',status=PASS if all(x['ok'] for x in rows) else 'BLOCKED',
        cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],histories=7,historical_journal_rows=92,
        root_count=len(docs),shared_objects=len(p['objects']),original_bytes=original_bytes,packed_bytes=len(packed),
        response_domain='all archived prefixes, actual next event, one observed payload per nine operation families at each prefix',
        prefix_count=99 if 'responses' in saved else 0,actual_next_responses=92 if 'responses' in saved else 0,
        candidate_responses=891 if 'responses' in saved else 0,
        archive_image_sha256=h(packed),formal_linear_realization='NO_DATA',general_process_tensor_equivalence='NO_DATA',
        canonical_memoryos_writeback=False,production_authority=False,actual_retirement=False,original_archive_deleted=False)
    for name,obj in [('summary.json',summary),('response-evidence.json',saved),('provenance-image.json',graph),
        ('root-inventory.json',{k:dict(kind=v[0],sha256=h(v[1])) for k,v in docs.items()})]:
        (out/name).write_bytes(seal(obj)+b'\n')
    (out/'cases.jsonl').write_bytes(b''.join(seal(x)+b'\n' for x in rows))
    print(json.dumps(summary,sort_keys=True),flush=True)
    return 0 if summary['status']==PASS else 1
if __name__=='__main__':
    a=argparse.ArgumentParser()
    for k in ('repo','ancestor','first','independent','out'):a.add_argument('--'+k,type=Path,required=True)
    p=a.parse_args();p.out.mkdir(parents=True,exist_ok=True)
    raise SystemExit(run(p.repo.resolve(),p.ancestor.resolve(),p.first.resolve(),p.independent.resolve(),p.out.resolve()))
