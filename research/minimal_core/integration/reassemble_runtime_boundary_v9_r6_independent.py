"""Independent R6 certification: fresh actual workers and source-derived readout/term oracle.

Recompute exact R6 deterministic outputs on a separate runner in both Python
modes. Reconstruct the finite transcript, policy, membership, term and root
evidence hashes without calling a worker or admission kernel in the oracle.
Process-death and stop facts remain actual fixture observations, not inferred
from the transcript. No live authority or general refinement.
"""
import json,sys,tempfile,shutil
from pathlib import Path
from . import reassemble_runtime_boundary_v9_r6 as candidate
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,blob,h,seal,need,read_members
from research.minimal_core.r23 import memory_image as codec
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r6-runtime-boundary'
CANDIDATE='1410df15e62c37527e89abce8199e80dcef2ac4d'
CANDIDATE_TREE='c6b9f54eea16b551cc3cbe8386533fb34e15411b'
SAVED='a0cd690e285b04eddd801bf83931971d30241bf9'
SAVED_TREE='e2b48fa74c666f935b07ea3f8c17471f6f670227'
SOURCE='5ade2fd2f8ddfd447f5b2d473f8d4a8024e0dae0'
RECEIPT='1bd428342b3ee996cdf8e084f686f531bc726123'
RESULT='a327efa97a596780a47c4c46c50639ed97c54f954683fa8be17037e849005232'
STATUS='SCOPED_REASSEMBLY_V9_R6_INDEPENDENT_PASS'
VERSION='r35_retained_process_witness_v1'
GRAVE='74e2c97a8896b0eab10a6cb50dd1ce3ec171c19a7936bae9761f64f5c9a144b9'
PROFILE='b2cf5c2c11c9d7f727f28fcf08d8540a2049bdbb24262e046aacfe263131fe43'
R43_RESULT='c6356762f2e80c07e0925a0b3eb2a2692de72d9f982b54a5826cf801a4f0bcc2'
MODES=('sequential','batch','seed','direct')
def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def write(p,v):candidate.write(p,v)
def inventory(p):return candidate.prior.inventory(p)
def canonical(p):return candidate.prior.canonical(p)
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if k not in ('receipt.json','preflight.log') and Path(k).name not in ('timing.json','reuse-timing.json') and not k.startswith('optimized-timings/')}
def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'R6_candidate_receipt_pin')
    need(git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE and git('rev-parse',SAVED+'^{tree}').decode().strip()==SAVED_TREE and git('rev-parse',CANDIDATE+'^{tree}').decode().strip()==CANDIDATE_TREE,'R6_candidate_trees')
    rec=read(PRE/'receipt.json');actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==55 and actual['result.json']==RESULT,'all_55_sandbox_bytes')
    need(len(deterministic(PRE))==38 and len([k for k in actual if Path(k).name=='timing.json'])==16,'timing_boundary')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47813322954' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'sandbox_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R5 nine independent files, five common outputs, 15 original execution-stage sources, V8 R3 153 files')==2,'both_preflight_modes')
    fixed=candidate.verify_prior()
    print('PASS all 55 R6 sandbox file hashes, 38 deterministic outputs and retained R5/V8',flush=True)
    return rec,fixed

def source_oracle():
    roots,graph,anc,refs,relations=candidate.prior.source_oracle()
    v1=candidate.prior.candidate.R4.r2.v1
    b,pin,pins,inv=v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r6-independent-roots-') as tmp:
        d=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        m=read_members(d);need({k:h(v) for k,v in m.items()}==pins,'R23_exact_members')
        image=json.loads(m['memory-image.json'])
        docs={k:codec.unpack(image,k,v['content_sha256']) for k,v in roots.items()}
        need(all(h(raw)==roots[k]['content_sha256'] for k,raw in docs.items()),'original_root_bytes')
    labels=sorted({k.split('/')[0] for k in roots})
    terminals={label:[json.loads(docs[label+'/journal'].splitlines()[-1])['ref'],json.loads(docs[label+'/basis'])['successor_head'],h(docs[label+'/memorial'])] for label in labels}
    domain=digest([VERSION,terminals,{k:v['identity'] for k,v in roots.items()},graph])
    need(domain=='49b27e61ef9333dd7ecddcb635915052cfdc8d6098137b020ff19a8febc0bcac','derived_domain_identity')
    r42=MEM/'data/r42/normal-archive/basis.json'
    need(blob(r42)=='3992aeafafb21d5c521a12539606f0df6f066a9a','original_profile_basis')
    entries=read(r42)['successor_entries'];need(len(entries)==1 and entries[0]['sha256']==PROFILE and entries[0]['authority_granted'] is False and entries[0]['execution_permission'] is False,'original_profile_scope')
    stages=read(candidate.PRE/'read-boundary-stages.json')
    need(len(stages)==5 and len(roots)==25 and len(refs)==920,'R5_scope')
    synthetic=['r32-binding/'+r['record_sha256'] for r in refs]
    need(len(set(synthetic))==920 and not set(synthetic)&set(roots),'separate_read_domains')
    return dict(roots=roots,graph=graph,anc=anc,docs=docs,terminals=terminals,domain=domain,pins=pins,stages=stages,synthetic=synthetic)

def derive(oracle):
    domain=oracle['domain'];labels=sorted(oracle['terminals']);stages=oracle['stages']
    history=[dict(version=VERSION,domain=domain,generation=0,parent=None,contexts={k:'all' for k in labels},revoked=[])]
    membership=dict(domain=domain,generation=0,parent=None,old=[],new=['a','b','c'],configuration=digest(history[0]),retired=[])
    def image_hash():return digest(dict(domain=domain,history=history,membership=[membership],active=['a','b','c'],retired=[]))
    records=[dict(domain=domain,generation=0,parent=None,old=None,new='coordinator-0',state=image_hash(),retired=[])]
    def transfer(name):
        prev=records[-1];records.append(dict(domain=domain,generation=len(records),parent=digest(prev),old=prev['new'],new=name,state=image_hash(),retired=sorted(set(prev['retired'])|{prev['new']})))
    transfer('r43:'+digest([GRAVE,PROFILE,digest(records[0]),records[0]['state']]))
    need(digest(records[-1])=='8f77f764318561a62e02170cba5b2aa77cc4435ee0d245f49df48985442a6bbe','certified_R43_base_term')
    rows=[dict(domain=domain,grave=GRAVE,profile=PROFILE,version='r45_stopped_transcript_v1')]
    def append(kind,data):
        rows.append(dict(data=data,kind=kind,parent=digest(rows[-1]),seq=len(rows)))
    observed=[]
    for i,stage in enumerate(stages):
        ctx=stage['contexts'];rev=stage['revoked']
        if i in (1,2,3):
            prev=history[-1];need(set(prev['revoked'])<=set(rev) and (ctx,rev)!=(prev['contexts'],prev['revoked']),'monotone_scope')
            append('configure',dict(contexts=ctx,revoked=rev))
            history.append(dict(version=VERSION,domain=domain,generation=len(history),parent=digest(prev),contexts=ctx,revoked=rev))
        need((ctx,rev)==(history[-1]['contexts'],history[-1]['revoked']),'stopped_scope')
        append('boot',dict(incarnation=i+1));top=digest(rows[-1]);transfer('r45:'+top)
        state=dict(term=digest(records[-1]),membership=digest(membership),checkpoint=digest(history[-1]),contexts=ctx,revoked=rev)
        n=len(history)-1
        ready=dict(counts=dict(handovers=1,group_updates=0,witness_updates=0,projection_syncs=int(n>0)),execution_permission=False,grave_tip=GRAVE,image_sha256=[r['state'] for r in records],incarnations=i+1,policy_history=list(history),profile_sha=PROFILE,state=state,term_records=list(records),terminal_bytes_unchanged=True,transcript_tip=top)
        observed.append(ready)
    need(len(rows)==9 and len(observed)==5 and len({x['state']['term'] for x in observed})==5,'transcript_domain')
    return b''.join(seal(row)+b'\n' for row in rows),observed

def scan_oracle(ready,stage,oracle):
    scope={k:ready['state'][k] for k in ('term','membership','checkpoint')}
    ctx=stage['contexts'];rev=stage['revoked'];roots=oracle['roots'];anc=oracle['anc'];pins=oracle['pins']
    entries=[];bad=[];reads=[]
    for k,v in sorted(roots.items()):
        label,kind=k.split('/')
        if ctx[label] not in ('all',kind):
            bad.append([k,'Conflict','read_context']);continue
        if anc[v['origin']]&set(rev):
            bad.append([k,'Held','HOLD:revoked_dependency']);continue
        tip,succ,mem=oracle['terminals'][label]
        point=dict(stream=label,lifecycle_tip=tip,phase='GRAVE',successor=succ,memorial=mem,generation=ready['policy_history'][-1]['generation'],context=ctx[label],revoked=rev,archive=pins['memory-image.json'],graph=pins['provenance-image.json'],inventory=pins['root-inventory.json'])
        entries.append([k,dict(point=digest(point),binding=v['identity'],content=v['content_sha256'],authority=False)])
        reads.append([k,dict(sha256=h(oracle['docs'][k]),size=len(oracle['docs'][k]))])
    accepted=[k for k,_ in reads]
    need(accepted==stage['archive_accepted'],'R5_root_partition')
    synthetic=[[k,'Missing','NO_DATA:unbound_object'] for k in oracle['synthetic']]
    need(digest(synthetic)==stage['synthetic_refusal_digest'],'all_synthetic_refusal_digests')
    readout=[dict(scope=scope,entries=entries),bad+synthetic,reads,[]]
    return dict(name=stage['name'],scope=dict(bundle=scope,contexts=ctx,revoked=rev),archive_accepted=accepted,archive_read=len(accepted),synthetic_refusals=len(synthetic),synthetic_refusal_digest=digest(synthetic),readout=readout,readout_sha256=digest(readout),scalar_refusal=['error','Missing','NO_DATA:unbound_object'],evidence_refusal=['error','Held','HOLD:stale_coordinator_evidence'],authority=False)

def faults_oracle():
    faults=[]
    def add(name,typ,reason):faults.append(dict(name=name,result=['error',typ,reason]))
    for i in range(5):
        if i==3:
            add('interrupted_append','Held','HOLD:injected_append_interruption');add('pending_start','Held','HOLD:pending_transcript_append')
        if i:
            add('closed_old_port:'+str(i),'Missing','NO_DATA:worker_unavailable');add('stale_bundle:'+str(i),'Held','HOLD:stale_coordinator_evidence')
        add('overlapping_start:'+str(i),'Conflict','worker_still_selected')
        add('live_death:'+str(i),'Held','HOLD:worker_death_unconfirmed')
        add('live_configure:'+str(i),'Conflict','worker_still_selected')
    need(len(faults)==25,'fault_domain')
    return faults

def diagnostic(folder,ready,scan,dead,oracle):
    boot=canonical(folder/'boot.json');sel=boot['selection']
    need(boot['ready_sha256']==digest(ready) and boot['authority'] is False and boot['representation']=='indexed','adaptive_boot_binding')
    need(sel['accepted']==scan['archive_accepted'] and sel['scope']==scan['scope']['bundle'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'adaptive_authorized_scope_only')
    plan=canonical(folder/'hierarchy.json');cost=canonical(folder/'cost-planning.json')
    real=sorted(oracle['roots']);want=sel['accepted'];n=len(want)
    need(plan['roots']==n and plan['scope_code']==bytes(real.index(k) for k in want).hex() and plan['authority'] is False,'planning_scope')
    need(plan['actual_restores']=={'history_restores':0,'trace_restores':0} and plan['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'planning_retired')
    need(cost['choice']==sel['choice'] and cost['authority'] is False and cost['actual_restores']==plan['actual_restores'],'cost_choice_binding')
    need(sel['planning']['actual_training_root_restores']==0 and sel['planning']['modeled_training_requests']==3*n and sel['planning']['route']==plan['route'],'planner_contract')
    budget=sel['choice']['budget'];need(type(budget) is int and budget>=0 and boot['stats']['resident_bytes']==0,'cold_adoption')
    timing=canonical(folder/'timing.json');need(type(timing['cost_plan_ns']) is int and timing['cost_plan_ns']>=0,'timing_observed_not_equal')
    if dead:
        need(not (folder/'stop.json').exists(),'no_fabricated_stop')
        resident=None
    else:
        stop=canonical(folder/'stop.json');resident=stop['stats']['resident_bytes']
        need(stop['ready_sha256']==digest(ready) and stop['authority'] is False and stop['representation']=='indexed' and 0<=resident<=budget,'resident_bound')
    return dict(roots=n,route=plan['route'],budget=budget,resident_bytes=resident,observed_stop=not dead,authority=False)

def reconcile(folder,fixed,oracle):
    folder=Path(folder);report=canonical(folder/'result.json')
    need(report['status']==candidate.STATUS and report['r5_relation']==fixed['r5_relation'] and report['retained_v8']==fixed,'fixed_predecessor_relation')
    false_fields=('full_integration','production_authority','execution_permission','lean_executed','original_R33_R1_recovered','original_R33_R2_certified','original_r24_r25_authentication','r55_r56_new_launch_path_reexecuted','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized')
    need(all(report[k] is False for k in false_fields) and report['original_and_adaptive_exact'] is True and report['original_sources_preserved'] is True and report['r5_live_coordinator_transfer_not_replayed_as_live'] is True,'retained_scope')
    transcript,ready=derive(oracle)
    need((folder/'original-transcript.jsonl').read_bytes()==(folder/'adaptive-transcript.jsonl').read_bytes()==transcript,'exact_nine_transcript_rows')
    a=canonical(folder/'original-trajectory.json');z=canonical(folder/'adaptive-trajectory.json')
    need(a==z and a['prefix_recovered'] is True and a['faults']==faults_oracle() and len(a['observations'])==5,'trajectory_observations')
    death=dict(incarnation=3,reserved_tip=ready[2]['transcript_tip'],term=ready[2]['state']['term'],exitcode=-9,group_nonrunning=True,ready_observed=True)
    need(a['death']==death,'observed_idle_death_binding')
    scans=[];residency=[]
    for i,(obs,r,stage) in enumerate(zip(a['observations'],ready,oracle['stages'],strict=True),1):
        scan=scan_oracle(r,stage,oracle);scans.append(scan)
        closed=dict(kind='observed_idle_death',record=death) if i==3 else dict(kind='normal_stop',report_sha256=digest(r))
        need(obs==dict(incarnation=i,ready=r,scan=scan,closed=closed),'source_derived_observation:'+str(i))
        residency.append(diagnostic(folder/'diagnostics/adaptive'/str(i),r,scan,i==3,oracle))
    extra=canonical(folder/'extra-mode-comparisons.json')
    need([x['mode'] for x in extra]==list(MODES[:3]),'extra_boot_modes')
    for x in extra:
        mode=x['mode'];r=dict(ready[0],counts=dict(handovers=2,group_updates=0,witness_updates=0,projection_syncs=0))
        need(x==dict(mode=mode,ready=r,scan=scans[0],adaptive_exact=True),'extra_boot_report:'+mode)
        residency.append(diagnostic(folder/'diagnostics/extra-modes'/mode,r,scans[0],False,oracle))
    r43=canonical(folder/'r43-regression.json')
    need(h((folder/'r43-regression.json').read_bytes())==R43_RESULT and r43['transported_cases']==58 and r43['captured_endpoints_refused']==13 and r43['total_trust_reset_counterexample'] is True and r43['production_authority'] is False,'R43_original_result')
    reads=[x['archive_read'] for x in scans];n=2*(len(scans)+len(extra))
    need(reads==report['archive_reads']==[25,17,15,17,17] and n==report['actual_workers']==16 and report['normal_stops']==14 and report['observed_idle_deaths']==2 and report['exact_interrupted_append_recoveries']==2 and report['synthetic_refusals_immediate_all_workers']==report['synthetic_refusals_batch_validate_all_workers']==n*920==14720 and report['r43_transported_cases']==58 and report['r43_captured_endpoint_refusals']==13,'summary_counts')
    return dict(actual_workers=n,worker_pairs=8,boot_modes=list(MODES),transcript_rows=9,distinct_trajectory_terms=5,archive_reads=reads,synthetic_refusals_immediate=14720,synthetic_refusals_batch_validate=14720,trajectory_faults_per_representation=25,normal_stops=14,observed_idle_deaths=2,exact_interrupted_append_recoveries=2,root_readout_digests_recomputed=True,policy_and_term_digests_recomputed=True,adaptive_residency=residency,r43_transported_cases=58,r43_captured_endpoint_refusals=13,full_integration=False,authority=False)

def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out))
    rec,fixed=verify_prior();expected=deterministic(PRE)
    for p in (normal,optimized):
        actual=inventory(p);need(len(actual)==46 and len([k for k in actual if Path(k).name=='timing.json'])==8,'runtime_output_inventory')
    need(len(expected)==38 and deterministic(normal)==deterministic(optimized)==expected,'all_38_recomputed_bytes')
    oracle=source_oracle();relation=reconcile(normal,fixed,oracle)
    need(reconcile(optimized,fixed,oracle)==reconcile(PRE,fixed,oracle)==relation,'independent_structural_equality')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    for p in optimized.rglob('timing.json'):
        dest=out/'optimized-timings'/p.relative_to(optimized);dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dest)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=55,deterministic_files=38,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=relation,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,r55_r56_new_launch_path_reexecuted=False,actual_inflight_death_recovered=False,operational_successor_authorized=False,global_old_route_revocation=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary)
    print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        _,fixed=verify_prior();reconcile(PRE,fixed,source_oracle());print('PASS independent R6 source-derived runtime reconciliation',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
