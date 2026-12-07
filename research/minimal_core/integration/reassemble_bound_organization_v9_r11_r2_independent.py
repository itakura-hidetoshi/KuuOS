"""Independent R11 R2: all original records, scope and transition digests.

Repeat the exact repaired runtime candidate twice on a separate runner.
Independently reconstruct the 920 record bindings, all six live scopes,
5,520 local view state transitions, finite gate conditions and receipt
chains. No read qualification is inferred from a view identity.
"""
import json,sys,shutil
from collections import Counter
from pathlib import Path
from . import reassemble_bound_organization_v9_r11_r2 as candidate
from . import reassemble_adaptive_entry_v9_r10_r2_independent as r10
from . import recompute_c60_and_bound_views_v9_r4d_independent as r4i
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

PRE=CORE/'evidence/integration/reassembly-v9-r11-bound-organization-r2'
R3=CORE/'evidence/integration/reassembly-v9-r3-closed-and-r31-independent/r31'
R4=CORE/'evidence/integration/reassembly-v9-r4d-c60-and-bound-views-independent/r32'
R5=CORE/'evidence/integration/reassembly-v9-r5-read-boundary-independent'
R10=CORE/'evidence/integration/reassembly-v9-r10-adaptive-entry-r2-independent'
SAVED='8f5406118cb61e9aa17199b1e55d8968df3cfaa0'
SAVED_TREE='d259e8e8dcf5f7fe31e8bd8cb9c6f7832da575b7'
TESTED='ce96249217fb6f9cafeff43b8fc82d9c2b2b10b9'
TESTED_TREE='23366de7d14c28510b9db6d350eb1c575cd192c2'
RECEIPT='ad9371ec544efd5c565fff1fed6aaa5cb657407b'
RESULT='6d393e698f48e343e50f5a541e39133f54a55d7b38114c3f6274ffd69935ef0d'
REPAIR='cbf18b6bdd6dd16650fa6de071084cd0946c28e6225f83bedf066f77439b4d9e'
STATUS='SCOPED_REASSEMBLY_V9_R11_R2_INDEPENDENT_PASS'
SCHEDULE=((0,'coarse','coarse',2),(2,'exact','activate_exact',3),(5,'coarse','return_coarse',3),(8,'exact','reactivate_exact',3),(8,'exact','transferred_exact',1),(8,'exact','empty_scope',1))
def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def canonical(p):
    raw=Path(p).read_bytes();x=json.loads(raw)
    need(raw==seal(x)+b'\n','canonical:'+Path(p).name);return x
def inventory(p):return {q.relative_to(p).as_posix():h(q.read_bytes()) for q in sorted(p.rglob('*')) if q.is_file()}
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if k not in ('receipt.json','preflight.log') and Path(k).name!='timing.json' and not k.startswith('optimized-timings/')}

def verify_prior():
    need(blob(Path(candidate.__file__))=='d90c0cc2e858cc3bfe89d252b4a477a917497781' and blob(candidate.PROBE)=='01ed2413b48ae7533a43c7e2a4649829c3ccf091' and blob(f.REPO/candidate.original.ADAPTER)=='b3bfcad8c36ae336a7dc0baad5406899bab752d2','fixed_R11_R2_sources')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==candidate.FAILED_SAVED,'R11_fixed_trees')
    need(blob(PRE/'receipt.json')==RECEIPT,'receipt_pin')
    rec=read(PRE/'receipt.json');a=inventory(PRE);a.pop('receipt.json')
    need(a==rec['files'] and len(a)==52 and a['result.json']==RESULT and a['repair-reconciliation.json']==REPAIR,'all_52_sandbox_hashes')
    need(len(deterministic(PRE))==39 and sum(Path(k).name=='timing.json' for k in a)==12,'R11_evidence_domains')
    need(rec['tested_head']==TESTED and rec['run_id']=='47915888398' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'R11_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R11 R1 three ordinary failure files, exact TypeError reproduced, all four source byte pins and R10 independent evidence')==2,'both_preflight_modes')
    fixed=candidate.verify_prior()
    print('PASS R11 R2 all 52 sandbox hashes, 39 deterministic files, original R1 failure and R10 independent evidence',flush=True)
    return rec,fixed

def oracle():
    ro,ready,scans,plans,trace,cal,support,table=r10.build_oracle()
    # Derive every original binding independently from exact R29 record
    # bytes and the R30 atlas, not the candidate's BoundViews interface.
    pre=r4i.r4.r3.PRE
    raw=(pre/'r29_segments.jsonl').read_bytes()
    atlas=read(pre/'shared_atlas.json')
    need(h(raw)=='15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13' and h((pre/'shared_atlas.json').read_bytes())=='5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae','original_exact_R29_R30_outputs')
    records=[json.loads(x) for x in raw.splitlines()];refs=[]
    need(len(atlas['objects'])==1 and len(atlas['bindings'])==len(records)==920,'binding_domain')
    aid=next(iter(atlas['objects']));need(digest(atlas['objects'][aid])==aid,'atlas_identity')
    graph=ro['graph'];anc=r4i.closures(graph)
    need(anc==ro['anc'] and len(graph)==99,'independent_provenance_closure')
    for i,(b,row) in enumerate(zip(atlas['bindings'],records,strict=True)):
        n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
        origin=f"{row['history']}:{n}"
        expected=dict(index=i,record_sha256=digest(row),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=origin,atlas_sha256=aid,kind=row['kind'],authority_granted=False)
        need(b==expected and origin in graph and row['authority_granted'] is False,'source_binding:'+str(i))
        refs.append(dict(index=i,binding_sha256=digest(b),record_sha256=digest(row),origin=origin))
    need(len({x['record_sha256'] for x in refs})==len({x['binding_sha256'] for x in refs})==920,'distinct_binding_identities')
    oldrefs=read(R5/'binding-root-relations.json')
    need(all({k:z[k] for k in x}==x and z['candidate_is_read_evidence'] is False for x,z in zip(refs,oldrefs,strict=True)),'original_R5_refs')
    views={(x['root'],x['mode']):x for x in read(R4/'view-bindings.json')}
    need(len(views)==18 and all(x['binding_refs_sha256']==digest(refs) for x in views.values()),'original_view_refs')
    old=[json.loads(x) for x in (R3/'r2/r31_r2_cycles.jsonl').read_bytes().splitlines()]
    need(len(old)==11,'original_cycle_domain')
    mixed={x['stage']:x['plan'] for x in plans if x['label']=='mixed-scope'}
    need(len(mixed)==6 and all(mixed[x['stage']]==x['plan'] for x in read(R10/'plan-decisions.json') if x['label']=='mixed-scope'),'original_plan_values')
    return dict(ro=ro,ready=ready,scans=scans,refs=refs,anc=anc,views=views,cycles=old,plans=mixed,table=table,support=support)

def reconcile(folder,fixed,o):
    folder=Path(folder);refs=o['refs'];anc=o['anc'];views=o['views'];table=o['table']
    def view(root,mode):return dict(root=root,mode=mode,pin=views[root,mode]['view_pin'])
    stages=canonical(folder/'stages.json');transitions=canonical(folder/'bound-transitions.json')
    obs=canonical(folder/'joint-observations.json');gates=canonical(folder/'gate-observations.json')
    native=canonical(folder/'native-cycles.json');faults=canonical(folder/'refusals.json')
    need(len(stages)==len(transitions)==len(obs)==6 and len(gates)==37 and len(faults)==11,'joint_domains')
    need(native['original_cycles']==o['cycles'] and native['authority'] is False,'original_11_cycles')
    need(native['protected']==dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.),'all_protected_values')
    # Pure JSON recurrence for distinct binding states. Never call the
    # candidate transaction kernel to produce the expected state.
    states=[]
    for ref in refs:
        inner=dict(origin=ref['origin'],view=view(0,'coarse'),revision=0,lineage=digest(['r32',ref['origin']]))
        states.append(dict(index=ref['index'],binding_sha256=ref['binding_sha256'],record_sha256=ref['record_sha256'],inner=inner))
    counts=Counter();expected_obs={};expected_faults=[];expected_gates=[];cursor=0;last=None;residency=[]
    gate_counts=[]
    def gate_expected(stage,state,mode,support):
        tab,witness=table(support,mode)
        if tab is None:return dict(ok=False,witness=witness),None
        need(mode==stage['mode'],'unexpected_finite_gate_context')
        result=dict(ok=True,readout_count=93,classes=len(tab),support=support,mode=mode) if stage['eligible'] else dict(ok=False,witness=dict(reason='NO_DATA:no_eligible_binding'))
        return result,stage['joint_observation']
    def append_gate(stage,state,mode,support,reported=None):
        result,joint=gate_expected(stage,state,mode,support)
        if reported is not None:need(result==reported,'native_gate_exact')
        expected_gates.append(dict(stage=stage['stage'],state=state,support=support,mode=mode,gate=result,joint_observation=joint,authority=False))
    def audit_cycle(stage,x):
        need(digest({k:v for k,v in x.items() if k!='receipt_sha256'})==x['receipt_sha256'] and all(x[k] is False for k in ('authority_granted','host_state_write','writeback')),'native_cycle_digest')
        need(len(x['candidates'])==x['candidate_count'],'candidate_inventory')
        for a in x['candidates']:
            gate=a['gate'];sup=gate['support'] if gate.get('ok') else gate['witness'].get('active')
            need(sup is not None,'candidate_support_domain')
            append_gate(stage,a['state_digest'],x['mode'],sup,gate)
        q=x['reobservation']
        if q is not None:
            gate=q['gate'];sup=gate['support'] if gate.get('ok') else gate['witness'].get('active')
            need(sup is not None,'reobservation_support_domain')
            append_gate(stage,q['provisional_digest'],q['mode'],sup,gate)
        else:
            append_gate(stage,x['source_digest'],x['mode'],x['source_support'])
        if x['status']=='ADOPTED':
            need(q is not None and q['gate']['ok'] is True and q['candidate_score']<=q['source_score'] and x['final_revision']==x['source_revision']+1,'native_adoption_guard')
        else:
            need(x['source_digest']==x['final_digest'] and x['source_revision']==x['final_revision'] and x['source_support']==x['final_support'],'native_nonadoption')
    for i,((root,mode,name,ncycle),s,t,ready,scan) in enumerate(zip(SCHEDULE,stages,transitions,o['ready'],o['scans'],strict=True),1):
        rev=ready['state']['revoked']
        accepted=[x for x in refs if not anc[x['origin']]&set(rev)]
        held=[dict(x,reason='HOLD:revoked_dependency') for x in refs if anc[x['origin']]&set(rev)]
        need(len(accepted)==[920,580,580,580,580,0][i-1] and len(accepted)+len(held)==920,'scope_partition')
        image=dict(scope=scan['scope']['bundle'],contexts=scan['scope']['contexts'],revoked=rev,root=root,mode=mode,archive_readout_sha256=scan['readout_sha256'],archive_accepted=scan['archive_accepted'],synthetic_refusal_digest=scan['synthetic_refusal_digest'],synthetic_refusals=920,view_pin=views[root,mode]['view_pin'],view_accepted_indices=[x['index'] for x in accepted],view_held_indices=[x['index'] for x in held],view_accepted_digest=digest(accepted),view_held_digest=digest(held),payload_sha256=views[root,mode]['payload_sha256'] if accepted else None,payload_rows=93 if accepted else 0,reobserved=True,authority=False,execution_permission=False)
        oid=digest(image);expected_obs[oid]=image
        need(s['stage']==i and s['root']==root and s['mode']==mode and s['ready_sha256']==digest(ready) and s['plan_sha256']==digest(o['plans'][i]) and s['joint_observation']==oid and s['archive_roots']==scan['archive_read'] and s['eligible']==len(accepted) and s['held']==len(held) and s['authority'] is False,'stage_scope_binding')
        rs=s['native_cycles'];need(len(rs)==ncycle and [x['cycle_id'] for x in rs]==[name+'/'+str(j) for j in range(ncycle)],'native_stage_inventory')
        if i<=4:
            need(rs==o['cycles'][cursor:cursor+ncycle],'exact_original_native_cycles');cursor+=ncycle
        else:need(rs[0]['status']==('NO_CHANGE' if i==5 else 'HOLD'),'transfer_empty_nonadoption')
        if last is not None:need(s['source_state']==last,'global_native_chain')
        need(s['source_state']==rs[0]['source_digest'] and s['final_state']==rs[-1]['final_digest'] and all(a['final_digest']==b['source_digest'] for a,b in zip(rs,rs[1:])),'native_stage_chain')
        last=s['final_state']
        before=len(expected_gates)
        for x in rs:audit_cycle(s,x)
        if i==1:
            rb=native['rollback'];audit_cycle(s,rb)
            need(rb['status']=='ROLLED_BACK' and rb['source_restored'] is True and rb['reobservation']['mode']=='exact' and rb['reobservation']['gate']['ok'] is False,'original_context_rollback')
        gate_counts.append(len(expected_gates)-before)
        rows=[];ids={x['index'] for x in accepted};target=view(root,mode)
        for j,state in enumerate(states):
            source=digest(state);inner=state['inner']
            if j not in ids:status='HOLD:revoked_dependency'
            elif target==inner['view']:status='NO_CHANGE'
            else:
                status='ADOPTED_LOCAL_VIEW'
                new_inner=dict(origin=inner['origin'],view=target,revision=inner['revision']+1,lineage=digest(dict(parent=inner['lineage'],source=digest(inner),target=target,context=mode,revocation_epoch=digest(sorted(rev)))))
                states[j]=dict(state,inner=new_inner)
            rows.append(dict(index=j,source=source,result=digest(states[j]),status=status,revision=states[j]['inner']['revision'],authority=False))
            counts[status]+=1
        stage_counts=dict(Counter(x['status'] for x in rows))
        need(t==dict(stage=i,rows=rows,authority=False) and s['counts']==stage_counts,'all_920_transition_digests:'+str(i))
        if i>=2:
            expected_faults.extend([dict(stage=i,kind='old_port',result=['error','Missing','NO_DATA:worker_unavailable']),dict(stage=i,kind='old_policy',result=['error','HistoricalConflict','bound_scope_changed'])])
        if i==2:expected_faults.append(dict(stage=i,kind='revoked_prepared_candidate',result='HOLD:revoked_dependency'))
        d=folder/'workers'/str(i)
        boot=canonical(d/'boot.json');stop=canonical(d/'stop.json');hier=canonical(d/'hierarchy.json');cost=canonical(d/'cost-planning.json')
        p=o['plans'][i]
        need(boot['ready_sha256']==stop['ready_sha256']==digest(ready) and boot['representation']==stop['representation']=='indexed','worker_identity')
        sel=boot['selection']
        need(sel['scope']==p['scope'] and sel['accepted']==p['accepted'] and sel['choice']==cost['choice']==p['choice'] and sel['cache_authority'] is False and sel['legacy_archive_collected'] is True,'worker_original_plan')
        need(all(hier[k]==v for k,v in p['route'].items()) and hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0) and hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'worker_planning_boundary')
        budget=p['choice']['budget'];resident=stop['stats']['resident_bytes']
        need(stop['stats']['budget']==budget and 0<=resident<=stop['stats']['peak_resident_bytes']<=budget and all(x['authority'] is False for x in (boot,stop,hier,cost)),'worker_residency')
        if i==6:need(budget==resident==0 and all(v==0 for v in stop['read_work'].values()),'empty_worker_read_work')
        residency.append(dict(stage=i,budget=budget,resident_bytes=resident,archive_roots=scan['archive_read'],authority=False))
    need(cursor==11 and len({digest(s) for s in states})==920,'final_distinct_binding_states')
    need(counts==Counter({'ADOPTED_LOCAL_VIEW':1740,'NO_CHANGE':1500,'HOLD:revoked_dependency':2280}),'all_5520_transition_counts')
    need(obs==expected_obs and faults==expected_faults and gates==expected_gates and gate_counts==[7,10,8,10,1,1],'all_joint_observations_and_37_gates')
    for i,(s,t) in enumerate(zip(stages,transitions,strict=True),1):
        ck=canonical(folder/'stage-evidence'/f'{i}.json')
        need(ck==dict(stage=s,transitions=t,gates=[x for x in gates if x['stage']==i],observations={s['joint_observation']:obs[s['joint_observation']]},faults=[x for x in faults if x['stage']==i],rollback=native['rollback'] if i==1 else None,worker_stop_observed=True,authority=False),'exact_stage_checkpoint:'+str(i))
    z=canonical(folder/'probe-result.json');r=canonical(folder/'result.json');repair=canonical(folder/'repair-reconciliation.json')
    need(z['status']=='SCOPED_R11_LIVE_BOUND_ORGANIZATION_PASS' and r['status']==candidate.original.STATUS and all(r[k]==v for k,v in z.items() if k!='status') and r['original_R10_relation']==fixed,'summary_binding')
    expected=dict(workers=6,bindings=920,stage_binding_checks=5520,counts=dict(counts),archive_roots=[25,17,15,17,17,0],eligible=[920,580,580,580,580,0],held=[0,340,340,340,340,920],original_native_cycles=11,additional_native_cycles=2,gate_observations=37,joint_observations=6,distinct_final_bound_states=920,synthetic_refusals_per_scope=920,stale_scope_refusals=10,revoked_prepared_refusals=1,empty_scope_no_payload=True,all_original_cycles_equal=True,rollback=True)
    need(all(z[k]==v for k,v in expected.items()),'R11_summary_values')
    need(all(r[k] is False for k in ('full_integration','production_authority','execution_permission','authority','source_retirement','complete_runtime_dependency_proof','all_stage_operational_connections_certified','view_is_read_credential','live_policy_changed','alias_removed','original_R31_full_run','original_r24_r25_authentication','original_R33_R1_recovered','original_R33_R2_certified','full_R6_scope_launch_authorized','operational_successor_authorized','actual_inflight_death_recovered','global_old_route_revocation','lean_executed')),'retained_limits')
    need(h((folder/'repair-reconciliation.json').read_bytes())==REPAIR and repair['original_runtime_unchanged'] is True and repair['original_type_error_reproduced'] is True and repair['whole_empty_stage_no_view_payload'] is True and repair['completed_stage_checkpoints']==6,'repair_binding')
    return dict(**expected,all_record_identities_recomputed=True,all_scope_digests_recomputed=True,all_transition_digests_recomputed=True,all_gate_values_recomputed=True,all_native_receipt_digests_recomputed=True,all_stage_checkpoints_reconciled=True,gate_counts=gate_counts,final_states_sha256=digest(states),worker_residency=residency,view_is_read_credential=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,original_R31_full_run=False,full_integration=False,authority=False)

def check_times(folder):
    for i in range(1,7):
        t=canonical(folder/'workers'/str(i)/'timing.json')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'actual_timing')
def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out));_,fixed=verify_prior()
    for p in (normal,optimized):
        a=inventory(p);need(len(a)==45 and sum(Path(k).name=='timing.json' for k in a)==6,'actual_runtime_inventory')
        check_times(p)
    need(len(deterministic(PRE))==39 and deterministic(normal)==deterministic(optimized)==deterministic(PRE),'all_39_recomputed_outputs')
    o=oracle();relation=reconcile(normal,fixed,o)
    need(reconcile(optimized,fixed,o)==reconcile(PRE,fixed,o)==relation,'independent_relation_exact')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    for p in optimized.rglob('timing.json'):
        dst=out/'optimized-timings'/p.relative_to(optimized);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=STATUS,sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=52,deterministic_files=39,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=relation,source_retirement=False,all_stage_operational_connections_certified=False,complete_runtime_dependency_proof=False,original_R31_full_run=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,operational_successor_authorized=False,global_old_route_revocation=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary);print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        _,fixed=verify_prior();reconcile(PRE,fixed,oracle());print('PASS independent R11 920 bindings, 5520 transitions, 37 gates, six original read contexts and 14 cycle receipts',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
