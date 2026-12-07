"""Independent R10 R2: original transcript, finite planning and support oracle.

Repeat the fixed repaired candidate in separate normal/optimized processes.
Derive the admitted root partitions from original policy histories, verify
the preexisting trace/cost computations and independently reconstruct
route selection, support decoder tables and receipt chains. Preserve type
and historical obstructions. No new authority or live policy change.
"""
import json,sys,tempfile,shutil
from collections import Counter
from itertools import combinations
from pathlib import Path
from . import reassemble_adaptive_entry_v9_r10_r2 as candidate
from . import reassemble_runtime_boundary_v9_r6_independent as r6
from . import reassemble_launch_boundary_v9_r7_independent as r7
from . import recompute_c60_and_bound_views_v9_r4b as r4b
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,h,seal,blob,need,read_members
PRE=CORE/'evidence/integration/reassembly-v9-r10-adaptive-entry-r2'
SAVED='1ff8cc97f1945c3cc0b1748a5ca9cdef18246228'
SAVED_TREE='4d35bc27a138f2ce3e337d55020efe01a034381a'
TESTED='efb7ce81365ee2338df556efc61403477afb9338'
TESTED_TREE='8ab853d7b8603ebe893386d8e65b3bb792352d34'
RECEIPT='c852310f3b4781cea95f5945219e011f21e31a83'
RESULT='0bcbcc7501a5c2834d911a8ea3ff0a5e550dfa20715eabf709755d125cbeb7c0'
REPAIR='c910c344227abc8f2d31abd2629861bde6880c134eb3cef72ce8ff8a3f6039c6'
MAIN_OBSERVED='f2e83e0357e37e619d7fe7111d7cd754e6a9ac9b'
MAIN_OBSERVED_TREE='12ceef9b02ff6ad240a8eac777d02131588ed4a3'
STATUS='SCOPED_REASSEMBLY_V9_R10_R2_INDEPENDENT_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def canonical(p):
    raw=Path(p).read_bytes();x=json.loads(raw)
    need(seal(x)+b'\n'==raw,'canonical:'+str(p));return x
def deterministic(p):
    return {k:v for k,v in candidate.inventory(p).items() if k not in ('receipt.json','preflight.log') and Path(k).name not in candidate.TIMING_NAMES and not k.startswith('optimized-timings/')}

def verify_prior():
    need(blob(Path(candidate.__file__))=='5888e0b5d6c7fb87a17c098308132c71ead2b754' and blob(candidate.PROBE)=='7bdc11d9456fd9252f8199f889a2e4ccfd94df3c','R10_R2_source')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==candidate.FAILED_SAVED,'R10_fixed_trees')
    need(blob(PRE/'receipt.json')==RECEIPT,'R10_receipt_pin')
    r=read(PRE/'receipt.json');a=candidate.inventory(PRE);a.pop('receipt.json')
    need(a==r['files'] and len(a)==48 and a['result.json']==RESULT and a['repair-reconciliation.json']==REPAIR,'R10_all_48_hashes')
    need(len(deterministic(PRE))==33 and sum(Path(k).name in candidate.TIMING_NAMES for k in a)==14,'R10_evidence_domains')
    need(r['tested_head']==TESTED and r['run_id']=='47836728847' and r['normal_optimized_deterministic_equal'] is True and r['timing_equality_claimed'] is False and r['full_integration'] is False and r['production_authority'] is False,'R10_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R1 all 39 ordinary hashes match downloaded artifact member inventory plus tested head; 29 deterministic outputs retained')==2,'both_preflight_modes')
    fixed=candidate.verify_prior()
    old=candidate.deterministic(candidate.FAIL_OUT)
    need(len(old)==29 and all(a[k]==v for k,v in old.items()),'retained_R1_outputs')
    print('PASS R10 R2 all 48 sandbox hashes, 33 deterministic outputs and 29 original failure outputs',flush=True)
    return r,fixed

def main_comparison():
    # This is a pinned comparison, not certification against an arbitrary
    # later main. All candidate execution remains on the original anchor.
    need(f.object_tree(MAIN_OBSERVED)==MAIN_OBSERVED_TREE,'new_main_tree')
    a=f.tree_map(f.MAIN,'runtime');b=f.tree_map(MAIN_OBSERVED,'runtime')
    need(a==b and len(a)==2100,'new_main_runtime_exact')
    rows=f.git('diff','--name-status',f.MAIN,MAIN_OBSERVED).decode().splitlines()
    need(rows==['A\tformal/KUOS/Architecture/QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47.lean'],'observed_main_diff')
    return dict(original_main=f.MAIN,original_tree=f.MAIN_TREE,observed_main=MAIN_OBSERVED,observed_tree=MAIN_OBSERVED_TREE,runtime_paths_equal=2100,added_nonruntime_paths=[rows[0].split('\t')[1]],new_main_execution_repeated=False,authority=False)

def support_oracle():
    from research.minimal_core.memoryos import r32,verify_selective as v1
    b,pin,pins,inv=v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r10-independent-support-') as t:
        d=v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(d).items()}==pins,'R23_original_members')
        with r4b.restored_member_scope(d):e=r32.build()
    need(len(e.rows)==93 and len(e.graph)==99,'original_support_domain')
    def table(active,mode):
        used=[k for k in active if k in e.r1.MODES[mode]]
        lookup={};labels={}
        for label,row in e.rows.items():
            key=tuple(row[k] for k in used);target=tuple(row[k] for k in e.r1.MODES[mode])
            if key in lookup and lookup[key]!=target:
                return None,dict(left=labels[key],right=label,active=list(active),used=used,mode=mode)
            lookup[key]=target;labels[key]=label
        return lookup,None
    audit={};selected={}
    for mode,domain in e.r1.MODES.items():
        candidates=[]
        for n in range(len(domain)+1):
            for active in combinations(domain,n):
                tab,witness=table(active,mode)
                if tab is None:
                    candidates.append(dict(active=list(active),status='REJECTED',witness=witness));continue
                keys=[];indices=[]
                for row in e.rows.values():
                    key=tuple(row[k] for k in active)
                    if key not in keys:keys.append(key)
                    indices.append(keys.index(key))
                payload=dict(active=list(active),labels=list(e.rows),keys=keys,indices=indices,decoder=[tab[key] for key in keys])
                need(all(tab[keys[i]]==tuple(row[k] for k in domain) for i,row in zip(indices,e.rows.values(),strict=True)),'independent_decoder_exact')
                candidates.append(dict(active=list(active),status='EXACT',bytes=len(seal(payload))+1,classes=len(keys),payload=payload))
        audit[mode]=candidates
        selected[mode]=min((x for x in candidates if x['status']=='EXACT'),key=lambda x:(x['bytes'],len(x['active']),x['active']))['active']
    need(selected==dict(coarse=['abelian','trace'],exact=['word']) and table(selected['coarse'],'exact')[0] is None,'no_coarse_exact_promotion')
    need(e.exact['pair/0/0']!=e.exact['commutator_cube'] and all(e.rows['pair/0/0'][k]==e.rows['commutator_cube'][k] for k in e.r1.COARSE),'preserved_word_counterexample')
    support=json.loads(seal(dict(schema='R31_GATE_R32_SUPPORT_DISTILLATION_V1',selected=selected,audit=audit,authority=False,scope='finite 93 rows; original R31 table gate; not full R31 replay')))
    return support,table

def read_oracle():
    ro=r6.source_oracle();raw,ready=r6.derive(ro)
    src=CORE/'evidence/integration/reassembly-v9-r6-runtime-boundary-independent'
    need(raw==(src/'original-transcript.jsonl').read_bytes(),'R6_transcript')
    scopes=[r6.scan_oracle(r,s,ro) for r,s in zip(ready,ro['stages'],strict=True)]
    old=read(src/'original-trajectory.json')['observations']
    need(all(x['ready']==r and x['scan']==s for x,r,s in zip(old,ready,scopes,strict=True)),'R6_derived_scopes')
    hist=MEM/'evidence/adaptive-v2/r52-replay'
    raw=(hist/'continuation.jsonl').read_bytes();last=read(hist/'continuation-observation.json')[-1]
    twentieth=r7.derive_nested(raw,h(raw.splitlines()[-1]),ro)['direct']
    need(twentieth==last and twentieth['incarnations']==20,'original_twentieth_transcript')
    q=twentieth['state'];stage=dict(name='historical_empty',contexts=q['contexts'],revoked=q['revoked'],archive_accepted=[],synthetic_refusal_digest=ro['stages'][0]['synthetic_refusal_digest'])
    scan=r6.scan_oracle(twentieth,stage,ro)
    r7p=CORE/'evidence/integration/reassembly-v9-r7-launch-boundary-independent'
    j=next(x for x in read(r7p/'joined-workers.json') if x['purpose']=='ambiguous')
    oldscan=read(r7p/'mixed'/j['purpose']/j['outer_generation']/(j['worker']+'.json'))['scan']
    need(scan==oldscan,'R7_empty_read_scope')
    ready.append(twentieth);scopes.append(scan)
    need([s['archive_read'] for s in scopes]==[25,17,15,17,17,0],'six_scope_partition')
    return ro,ready,scopes

def planning_oracle(ro,scopes):
    from research.minimal_core.memoryos import verify_selective as v1,trace_index as ti,plan_atlas_r2 as pa,hierarchical_planner as hp,cost_residency as cost
    b,pin,pins,inv=v1.inputs()
    index,trace_certificate=ti.certify(b,pin,inv)
    atlas=pa.Atlas(index);calibration=hp.certify_calibration(index)
    real=tuple(sorted(ro['roots']));full=real+tuple(ro['synthetic'])
    need(real==index.roots and len(full)==945 and atlas.bytes==8378 and index.byte_count==2261,'original_planner_domain')
    schedule=[
        (1,'cold-small',real[:3],1,None,True),
        (1,'same-count-other',real[3:6],1,None,True),
        (1,'forecast-small',real[:3],64,None,True),
        (1,'full-cold',real,1,None,True),
        (1,'full-warm',real,1,None,False),
        (1,'warm-small',real[:3],1,None,False),
        (1,'changed-profile',real[:3],1,dict(cost.DEFAULT,memory=64),False)]
    schedule.extend((i,'mixed-scope',full,1,None,True) for i in range(1,7))
    trace=False;active_atlas=False;out=[]
    for i,label,keys,forecast,profile,reset in schedule:
        if reset:trace=active_atlas=False
        s=scopes[i-1];scope=s['scope']['bundle']
        accepted=tuple(k for k in keys if k in s['archive_accepted'])
        refused=[x for x in s['readout'][1] if x[0] in keys]
        need(len(accepted)+len(refused)==len(keys),'request_partition')
        q=cost.profile(profile)
        code=bytes(real.index(k) for k in accepted).hex()
        comparison=None;source=None
        calls=dict(trace_opens=0,atlas_opens=0,fresh_calls=0,trace_retires=0,atlas_retires=0)
        if not accepted:
            calls['trace_retires']=int(trace);calls['atlas_retires']=int(active_atlas)
            trace=active_atlas=False;route='empty_dormant'
        else:
            times=hp.CALIBRATION.get(code) if q==cost.DEFAULT else None
            reuse=False
            if times is not None:
                fresh,cold,warm=times
                fcost=fresh*forecast;rcost=(warm if active_atlas else cold)+(forecast-1)*warm
                comparison=dict(fresh_lower_ns=fcost,reuse_upper_ns=rcost,atlas_already_active=active_atlas,source='fixed_predecessor_finite_observations')
                reuse=rcost<fcost
            calls['trace_opens']=int(not trace);trace=True
            if reuse:
                calls['atlas_opens']=int(not active_atlas);active_atlas=True
                source=atlas.row(accepted)['plan_sha256'];route='atlas_reuse'
            else:
                calls['atlas_retires']=int(active_atlas);active_atlas=False
                calls['fresh_calls']=1;route='indexed_fresh'
        choice=json.loads(seal(cost.plan(index,accepted,q)))
        if source is not None:need(json.loads(seal(atlas.lookup(accepted,q)))==choice,'atlas_plan_equals_original_fresh')
        record=dict(route=route,roots=len(accepted),scope_code=code,expected_plans=forecast,observed_cost_comparison=comparison,source_plan_sha256=source,predecessor_cost_reused=source is not None,calls=calls,active=dict(trace_payload_bytes=index.byte_count if trace else 0,atlas_payload_bytes=atlas.bytes if active_atlas else 0),authority=False)
        plan=dict(scope=scope,requested=list(keys),accepted=list(accepted),refused=refused,root_digests={k:h(ro['docs'][k]) for k in accepted},choice=choice,route=record,reobserved=True,authority=False,execution_permission=False,live_policy_changed=False)
        out.append(dict(stage=i,label=label,plan=plan,actual_calls={k:calls[k] for k in ('trace_opens','atlas_opens','fresh_calls')},actual_parent_restores=dict(history_restores=0,trace_restores=0),authority=False))
    need(len(out)==13 and Counter(x['plan']['route']['route'] for x in out)==Counter(atlas_reuse=9,indexed_fresh=3,empty_dormant=1),'independent_plan_schedule')
    return out,trace_certificate,calibration

def reconcile(folder,fixed,oracle):
    folder=Path(folder);ro,ready,scopes,plans,trace,calibration,support,table=oracle
    need(canonical(folder/'plan-decisions.json')==plans,'all_thirteen_plan_values')
    mixed={x['stage']:x['plan'] for x in plans if x['label']=='mixed-scope'}
    obs=canonical(folder/'plan-observation.json');workers=[];residency=[]
    for i,(r,s) in enumerate(zip(ready,scopes,strict=True),1):
        p=mixed[i];n=s['archive_read'];d=folder/'workers'/str(i)
        boot=canonical(d/'boot.json');stop=canonical(d/'stop.json');hier=canonical(d/'hierarchy.json');cost=canonical(d/'cost-planning.json')
        need(boot['ready_sha256']==stop['ready_sha256']==digest(r) and boot['representation']==stop['representation']=='indexed','worker_ready_binding')
        sel=boot['selection'];need(sel['accepted']==s['archive_accepted'] and sel['scope']==s['scope']['bundle'] and sel['cache_authority'] is False and sel['legacy_archive_collected'] is True,'worker_scope')
        need(sel['choice']==cost['choice']==p['choice'] and sel['planning']['route']==p['route']['route'],'worker_choice')
        need(all(hier[k]==v for k,v in p['route'].items()) and hier['actual_calls']=={k:hier['calls'][k] for k in ('trace_opens','atlas_opens','fresh_calls')} and hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0),'worker_hierarchy')
        need(hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'worker_planning_restores')
        budget=p['choice']['budget'];resident=stop['stats']['resident_bytes']
        need(0<=resident<=stop['stats']['peak_resident_bytes']<=budget and stop['stats']['budget']==budget and all(x['authority'] is False for x in (boot,stop,hier,cost)),'worker_budget')
        if not n:need(resident==budget==0 and all(v==0 for v in stop['read_work'].values()),'empty_scope_dormant')
        workers.append(dict(stage=i,incarnation=r['incarnations'],ready_sha256=digest(r),readout_sha256=s['readout_sha256'],accepted=n,synthetic_refusals=920,stopped=True,planning_dormant=dict(active=False,trace_payload_bytes=0,atlas_payload_bytes=0,authority=False),authority=False))
        residency.append(dict(stage=i,roots=n,budget=budget,resident_bytes=resident,authority=False))
    denied=[dict(stage=1,kind='duplicate_request',result=['error','Conflict','duplicate_root_key'])]
    denied.extend(dict(stage=i,kind=k,result=v) for i in range(2,7) for k,v in [('old_plan_port',['error','Missing','NO_DATA:worker_unavailable']),('stale_bundle',['error','Held','HOLD:stale_coordinator_evidence'])])
    need(obs==dict(workers=workers,decisions=13,routes=dict(atlas_reuse=9,indexed_fresh=3,empty_dormant=1),refusals=denied,synthetic_refusals=5520,actual_parent_planning_restores=0,all_planning_retired=True,alias_merge_status='HOLD_DISTINCT_TYPE_IDENTITY',authority=False,execution_permission=False),'actual_plan_observation')
    aliases=canonical(folder/'alias-observation.json')
    names=['memory_image','research.minimal_core.r23.memory_image']
    need(blob(CORE/'r23/memory_image.py')=='558ea0c5707d87ec90b36b8e6944f6f909f1cfce','alias_source_pin')
    need(aliases==dict(names=names,source='research/minimal_core/r23/memory_image.py',blob='558ea0c5707d87ec90b36b8e6944f6f909f1cfce',same_objects=dict(module=False,missing_type=False,conflict_type=False,unpack_function=False),root_hashes={k:h(v) for k,v in ro['docs'].items()},exceptions=[dict(module=n,exception='Missing',message='root_missing:missing',caught_by_other_type=False) for n in names],merge_status='HOLD_DISTINCT_TYPE_IDENTITY',alias_removed=False,authority=False),'actual_alias_obstruction')
    cap=CORE/'recovery_capsules/20261207_restart_v1/evidence/r32'
    need(canonical(folder/'support_audit.json')==support and len(support['audit']['coarse'])+len(support['audit']['exact'])==18,'independent_all_supports')
    for name in ('support_audit.json','native_self_organization.json'):
        need((folder/name).read_bytes()==(cap/name).read_bytes(),'original_organization_bytes')
    native=canonical(folder/'native_self_organization.json');org=canonical(folder/'organization-observation.json');typed=canonical(folder/'support-type-observation.json')
    need(native['targets']==support['selected'] and native['authority'] is False and len(native['receipts'])==11,'native_scoped_targets')
    need(typed==dict(original_list_tuple_equality=False,selection_types=dict(coarse='list',exact='list'),native_types=dict(coarse='tuple',exact='tuple'),ordered_elements_equal=True,selection=support['selected'],native_targets=native['targets'],original_runtime_changed=False,authority=False),'typed_support_reconciliation')
    receipts=native['receipts'];rollback=native['rollback']
    for x in receipts+[rollback]:
        payload={k:v for k,v in x.items() if k!='receipt_sha256'}
        need(digest(payload)==x['receipt_sha256'] and all(x[k] is False for k in ('authority_granted','host_state_write','writeback')),'native_receipt_digest')
        if x['status']=='ADOPTED':need(x['reobservation']['gate']['ok'] is True and x['final_revision']==x['source_revision']+1 and table(x['final_support'],x['mode'])[0] is not None,'adopted_native_gate')
        else:need(x['source_digest']==x['final_digest'] and x['source_revision']==x['final_revision'] and x['source_support']==x['final_support'],'nonadoption_source_preserved')
    need(all(a['final_digest']==b['source_digest'] for a,b in zip(receipts,receipts[1:])),'native_lineage_chain')
    cursor=0;stages=[]
    for name,mode,count in [('coarse','coarse',2),('activate_exact','exact',3),('return_coarse','coarse',3),('reactivate_exact','exact',3)]:
        rs=receipts[cursor:cursor+count];cursor+=count
        need([x['cycle_id'] for x in rs]==[name+'/'+str(i) for i in range(count)] and all(x['mode']==mode for x in rs) and [x['status'] for x in rs]==['ADOPTED']*(count-1)+['NO_CHANGE'],'native_stage_chain')
        stages.append(dict(name=name,mode=mode,support=native['targets'][mode],cycles=count,final=rs[-1]['final_digest']))
        need(rs[-1]['final_support']==native['targets'][mode],'native_final_support')
    need(stages==native['stages'] and cursor==11,'native_stages')
    need(rollback['status']=='ROLLED_BACK' and rollback['source_restored'] is True and rollback['reobservation']['mode']=='exact' and rollback['reobservation']['gate']==dict(ok=False,witness=table(native['targets']['coarse'],'exact')[1]),'native_context_rollback')
    need(org==dict(support_candidates=18,sections=93,stages=stages,receipts=11,rollback='ROLLED_BACK',source_restored=True,original_bytes_equal=True,protected=native['protected'],original_R31_full_run=False,new_920_binding_certification=False,authority=False,execution_permission=False),'organization_observations')
    need(native['protected']==dict(archive_retained=1.,binding_count=0.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.),'original_scoped_protected_values')
    old=candidate.deterministic(candidate.FAIL_OUT);actual=deterministic(folder)
    need(len(old)==29 and all(actual[k]==v for k,v in old.items()),'all_R1_deterministic_outputs')
    repair=canonical(folder/'repair-reconciliation.json')
    need(h((folder/'repair-reconciliation.json').read_bytes())==REPAIR and repair['status']==candidate.STATUS and repair['failed_R1_typed_condition_reproduced'] is True and repair['ordered_support_equivalence'] is True and repair['original_candidate_runtime_unchanged'] is True,'R2_repair_binding')
    result=canonical(folder/'result.json')
    need(result['status']==candidate.original.STATUS and result['prior_relation']==fixed and result['workers']==6 and result['decisions']==13 and result['archive_reads']==[25,17,15,17,17,0] and result['synthetic_refusals']==5520 and result['plan_refusals']==11 and result['organization_candidates']==18 and result['organization_receipts']==11 and result['organization_stages']==4 and result['alias_same_source_root_checks']==25 and result['retained_cost_objections']==12,'R10_summary')
    need(all(result[k] is False for k in ('all_stage_operational_connections_certified','complete_runtime_dependency_proof','source_retirement','original_R31_full_run','new_920_binding_certification','alias_removed','original_r24_r25_authentication','original_R33_R1_recovered','original_R33_R2_certified','full_R6_scope_launch_authorized','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','full_integration','production_authority','execution_permission','lean_executed')),'R10_scope')
    return dict(workers=6,admitted_roots=[s['archive_read'] for s in scopes],decisions=13,routes=obs['routes'],all_plan_values_recomputed=True,all_readout_digests_recomputed=True,synthetic_refusals=5520,plan_refusals=11,actual_parent_planning_restores=0,all_planning_retired=True,worker_residency=residency,trace_certificate=trace,calibration=calibration,organization_candidates=18,organization_receipts=11,organization_rollback=True,organization_original_bytes_equal=True,all_native_receipt_digests_recomputed=True,alias_root_checks=25,alias_distinct_types_observed=True,alias_merge_status=aliases['merge_status'],alias_removed=False,failed_R1_outputs_recomputed=29,retained_cost_objections=12,original_R31_full_run=False,new_920_binding_certification=False,full_integration=False,authority=False)

def build_oracle():
    ro,ready,scopes=read_oracle()
    plans,trace,calibration=planning_oracle(ro,scopes)
    support,table=support_oracle()
    return ro,ready,scopes,plans,trace,calibration,support,table

def check_times(folder):
    rows=canonical(folder/'plan-timing.json');decisions=canonical(folder/'plan-decisions.json')
    need(len(rows)==len(decisions)==13 and all(x['stage']==y['stage'] and x['label']==y['label'] and type(x['ns']) is int and x['ns']>0 for x,y in zip(rows,decisions,strict=True)),'separate_measured_plan_times')
    for i in range(1,7):
        t=canonical(folder/'workers'/str(i)/'timing.json')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'separate_worker_time')
def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out));_,fixed=verify_prior()
    for p in (normal,optimized):
        a=candidate.inventory(p)
        need(len(a)==40 and sum(Path(k).name in candidate.TIMING_NAMES for k in a)==7,'runtime_output_inventory')
        check_times(p)
    need(len(deterministic(PRE))==33 and deterministic(normal)==deterministic(optimized)==deterministic(PRE),'all_33_recomputed_bytes')
    oracle=build_oracle();relation=reconcile(normal,fixed,oracle)
    need(reconcile(optimized,fixed,oracle)==reconcile(PRE,fixed,oracle)==relation,'independent_structural_equality')
    main=main_comparison()
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    for p in optimized.rglob('*.json'):
        if p.name in candidate.TIMING_NAMES:
            dst=out/'optimized-timings'/p.relative_to(optimized);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
    write(out/'structural-reconciliation.json',relation);write(out/'fixed-main-comparison.json',main)
    summary=dict(status=STATUS,sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=48,deterministic_files=33,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=relation,fixed_main_comparison=main,original_candidate_unchanged=True,source_retirement=False,all_stage_operational_connections_certified=False,complete_runtime_dependency_proof=False,original_R31_full_run=False,new_920_binding_certification=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,operational_successor_authorized=False,global_old_route_revocation=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary)
    print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        _,fixed=verify_prior()
        reconcile(PRE,fixed,build_oracle());main_comparison()
        print('PASS independent R10 six scopes, thirteen plan choices, eighteen support candidates and eleven native receipts',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
