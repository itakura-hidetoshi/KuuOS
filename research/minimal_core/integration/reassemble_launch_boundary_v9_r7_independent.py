"""Independent R7: repeat actual admitted nested workers and derive their joins.

Use original profile/receipt pins and the R6 independent source oracle.
Reconstruct historical nested policy, term, transcript and mixed readouts,
plus outer reservation and transfer identities. Verify original evidence
and preserve the finite observation scope. No new launch credentials.
"""
import json,sys,tempfile,shutil
from pathlib import Path
from collections import Counter
from . import reassemble_launch_boundary_v9_r7 as candidate
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,blob,h,seal,need,read_members
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r7-launch-boundary'
CANDIDATE='7dfde188e3283f7d3fa4f116df97ae618c1d1dc5'
CANDIDATE_TREE='7f1ddb1394074bf49475b5532237cbb6710f2a9d'
SAVED='e7c600b1d5c1b30632f077ce9db4382128fbf737'
SAVED_TREE='2f8875a724990f43a9f704b4a4b01be1e8ed61d1'
SOURCE='d8707826d9a0f807f38197b430e2ed19bd2ea58d'
RECEIPT='9603ff42ec5fcc2e0033caf7051bfd419e4178dd'
RESULT='3e67c3394e87052c2fcfa0ddcf2716fe6d5136debdd90bdfdb8157f1368c826a'
STATUS='SCOPED_REASSEMBLY_V9_R7_INDEPENDENT_PASS'
r6=candidate.prior
MODES=r6.MODES
def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def write(p,v):candidate.write(p,v)
def inventory(p):return r6.inventory(p)
def canonical(p):return r6.canonical(p)
def deterministic(p):
    return {k:v for k,v in inventory(p).items() if k not in ('receipt.json','preflight.log') and Path(k).name not in ('timing.json','reuse-timing.json') and not k.startswith('optimized-timings/')}

def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(PRE/'receipt.json')==RECEIPT,'R7_candidate_receipt_pin')
    need(git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE and git('rev-parse',SAVED+'^{tree}').decode().strip()==SAVED_TREE and git('rev-parse',CANDIDATE+'^{tree}').decode().strip()==CANDIDATE_TREE,'R7_fixed_trees')
    rec=read(PRE/'receipt.json');actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==183 and actual['result.json']==RESULT,'all_183_sandbox_bytes')
    need(len(deterministic(PRE))==140 and len([k for k in actual if Path(k).name=='timing.json'])==42,'timing_boundary')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47818863035' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'sandbox_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R6 58 independent files, 38 common outputs, V8 R3 152 sandbox and 153 independent files')==2,'both_preflight_modes')
    relation=candidate.verify_prior()
    print('PASS all 183 R7 sandbox hashes, 140 deterministic outputs and fixed R6/V8',flush=True)
    return rec,relation

def derive_nested(raw,tip,oracle):
    """Independent finite JSON reconstruction; not a live worker observation."""
    domain=oracle['domain'];labels=sorted(oracle['terminals'])
    lines=raw.splitlines();rows=[json.loads(x) for x in lines]
    need(raw==b''.join(seal(x)+b'\n' for x in rows) and h(lines[-1])==tip,'nested_transcript_bytes')
    need(rows[0]==dict(domain=domain,grave=r6.GRAVE,profile=r6.PROFILE,version='r45_stopped_transcript_v1'),'nested_root')
    history=[dict(version=r6.VERSION,domain=domain,generation=0,parent=None,contexts={k:'all' for k in labels},revoked=[])]
    membership=dict(domain=domain,generation=0,parent=None,old=[],new=['a','b','c'],configuration=digest(history[0]),retired=[])
    def image_hash():return digest(dict(domain=domain,history=history,membership=[membership],active=['a','b','c'],retired=[]))
    records=[dict(domain=domain,generation=0,parent=None,old=None,new='coordinator-0',state=image_hash(),retired=[])]
    def transfer(name):
        prev=records[-1]
        records.append(dict(domain=domain,generation=len(records),parent=digest(prev),old=prev['new'],new=name,state=image_hash(),retired=sorted(set(prev['retired'])|{prev['new']})))
    transfer('r43:'+digest([r6.GRAVE,r6.PROFILE,digest(records[0]),records[0]['state']]))
    need(digest(records[-1])=='8f77f764318561a62e02170cba5b2aa77cc4435ee0d245f49df48985442a6bbe','R43_base')
    boots=0
    for i,row in enumerate(rows[1:],1):
        need(set(row)=={'seq','parent','kind','data'} and type(row['seq']) is int and row['seq']==i and row['parent']==h(lines[i-1]),'nested_chain')
        if row['kind']=='configure':
            d=row['data'];old=history[-1];ctx=d['contexts'];rev=d['revoked']
            need(set(d)=={'contexts','revoked'} and set(ctx)==set(labels) and all(x in ('all','profile','memorial') for x in ctx.values()) and rev==sorted(set(rev)) and set(old['revoked'])<=set(rev)<=set(oracle['graph']) and (ctx,rev)!=(old['contexts'],old['revoked']),'nested_policy')
            history.append(dict(version=r6.VERSION,domain=domain,generation=len(history),parent=digest(old),contexts=ctx,revoked=rev))
        else:
            boots+=1;need(row['kind']=='boot' and row['data']=={'incarnation':boots},'nested_boot')
            transfer('r45:'+h(lines[i]))
    need(rows[-1]['kind']=='boot' and boots in (1,20),'nested_fixed_incarnation')
    q=history[-1]
    state=dict(term=digest(records[-1]),membership=digest(membership),checkpoint=digest(q),contexts=q['contexts'],revoked=q['revoked'])
    ready=dict(execution_permission=False,grave_tip=r6.GRAVE,image_sha256=[r['state'] for r in records],incarnations=boots,policy_history=history,profile_sha=r6.PROFILE,state=state,term_records=records,terminal_bytes_unchanged=True,transcript_tip=tip)
    n=len(history)-1
    return {mode:dict(ready,counts=dict(handovers=1 if mode=='direct' else 2,group_updates=n if mode=='sequential' else 0,witness_updates=3*n if mode in ('sequential','batch') else 0,projection_syncs=n if mode=='sequential' else int(n>0))) for mode in MODES}

def reservation_rows(raw,domain,scope):
    lines=raw.splitlines();rows=[json.loads(x) for x in lines]
    need(raw==b''.join(seal(x)+b'\n' for x in rows),'outer_reservation_bytes')
    need(rows[0]==dict(domain=domain,grave=r6.GRAVE,profile=scope,version='r45_stopped_transcript_v1'),'outer_reservation_domain')
    for i,row in enumerate(rows[1:],1):
        need(row==dict(seq=i,parent=h(lines[i-1]),kind='boot',data=dict(incarnation=i)),'outer_reservation_chain')
    return [h(x) for x in lines]

def outer_ready(s,gen,n,scope,port):
    state=s['historical_transfer'][0]['state'];domain=s['domain'].identity;profile=s['entry']['sha256']
    name='adaptive-v8-r3-fixture:'+gen
    old=dict(domain=domain,generation=0,parent=None,old=None,new=name,state=state,retired=[])
    parent=digest(old);new='adaptive-v8-r2:'+digest([port.GRAVE,profile,parent,state])
    rec=dict(domain=domain,generation=1,parent=parent,old=name,new=new,state=state,retired=[name])
    term=digest(rec)
    ready=dict(generation=gen,incarnations=n,scope_profile=scope,term=term,grave_tip=port.GRAVE,profile=profile,port_blob=candidate.PORT_PIN,modes=list(MODES),completed=0,denied=0,old_entry_calls=0,old_credential_revoked=True,execution_permission=False,authority_granted=False)
    return ready,[old,rec]

def denied_fixture(folder,port,s,oracle):
    d=canonical(folder/'denied-scope-result.json')
    scope=digest(['adaptive-v8-r3-launch-reservations','wire',port.RESULT,port.R2_RECEIPT,port.GRAVE,s['entry']['sha256'],candidate.PORT_PIN])
    raw=(folder/'denied-scope-reservations.jsonl').read_bytes()
    ids=reservation_rows(raw,oracle['domain'],scope);need(len(ids)==2,'denied_reservation')
    gen=ids[1];ready,transfer=outer_ready(s,gen,1,scope,port);q=folder/'denied-scope'/gen
    expected=[dict(name='R6_unadmitted_incarnation_'+str(n),result=['error','ValueError','launch_scope']) for n in (2,3,4,5)]
    expected += [dict(name='R6_transcript_injection',result=['error','Conflict','wire_fields']),dict(name='R6_read_evidence_injection',result=['error','Conflict','wire_fields']),dict(name='nested_term_not_launch_term',result=['error','ValueError','launch_term_mismatch']),dict(name='nested_transcript_not_reservation',result=['error','ValueError','launch_generation_mismatch'])]
    status=dict(ready,denied=8)
    need(d==dict(ready=dict(transcript_tip=gen,incarnations=1,state=dict(term=ready['term']),port=ready),faults=expected,stop=dict(reservation=gen,incarnation=1,status=status,group_nonrunning=True),actual_nested_workers=0,authority=False),'denied_scope_exact')
    need(canonical(q/'ready.json')==ready and canonical(q/'transfer.json')==transfer and canonical(q/'stop-status.json')==status,'denied_observation_binding')
    need(canonical(q/'lifecycle.json')==dict(grave_tip=port.GRAVE,archive_sha256=s['archive']['archive_sha256'],rows=10,read_only_replay=True,authority=False),'denied_lifecycle')
    need({p.relative_to(folder/'denied-scope').as_posix() for p in (folder/'denied-scope').rglob('*') if p.is_file()}=={gen+'/'+n for n in ('ready.json','transfer.json','lifecycle.json','stop-status.json')},'no_denied_nested_worker_evidence')
    return len(expected)

def reconcile(folder,relation,oracle,inputs):
    folder=Path(folder);report=canonical(folder/'result.json')
    need(report['status']==candidate.STATUS and report['r6_relation']==relation,'R6_relation')
    false_fields=('full_integration','production_authority','execution_permission','lean_executed','full_R6_scope_launch_authorized','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','original_R33_R1_recovered','original_R33_R2_certified','original_r24_r25_authentication')
    true_fields=('original_v8_result_exact','fixture_observer_only','r55_r56_new_launch_path_reexecuted','r6_genesis_match','outer_and_nested_term_disjoint','withheld_reply_fixture','pending_request_recovery_blocked','old_credential_revoked','raw_host_obstruction')
    need(all(report[k] is False for k in false_fields) and all(report[k] is True for k in true_fields),'authority_boundary')
    from research.minimal_core.memoryos import verify_successor_v8_r3_independent as v8i
    port=v8i.port;replay=folder/'replay'
    result,delta=candidate.compare_replay(replay,v8i)
    need(canonical(folder/'observer-delta.json')==delta and len(delta)==8 and report['observer_only_stop_deltas']==8 and report['unchanged_v8_files']==102 and report['old_v8_deterministic_files']==110,'original_observer_deltas')
    need(v8i.reconcile(replay,inputs,result)==dict(actual_workers=21,distinct_outer_terms=5,actual_reservations=5),'original_V8_reconciliation')
    s=port.setup(inputs,candidate.PORT_PIN,'wire')
    need(s['domain'].identity==oracle['domain'] and s['profile']==r6.PROFILE and set(s['transcripts'])=={1,20},'original_admission_scope')
    source=MEM/'evidence/adaptive-v2/r52-replay/continuation.jsonl'
    need(blob(source)=='2d6a2ec6407e506207d17807c8b8995be6b6665c','R52_historical_transcript')
    raw=source.read_bytes()
    need(s['transcripts'][20]==(raw,h(raw.splitlines()[-1])) and s['transcripts'][1]==(b''.join(x+b'\n' for x in raw.splitlines()[:2]),h(raw.splitlines()[1])),'fixed_nested_transcripts')
    nested={i:derive_nested(*s['transcripts'][i],oracle) for i in (1,20)}
    baseline={(v['incarnation'],v['mode']):v for v in s['baseline']}
    need(len(baseline)==8,'original_baseline')
    for i in (1,20):
        for mode in MODES:need(digest(nested[i][mode])==baseline[i,mode]['ready_sha256'],'nested_ready_from_transcript')
    _,r6ready=r6.derive(oracle);need(nested[1]['direct']==r6ready[0],'R6_genesis_ready')
    wire=canonical(replay/'wire-result.json');recovery=canonical(replay/'recovery-result.json');amb=canonical(replay/'ambiguous-result.json')
    groups={'wire':[(wire['ready'],wire['consumer']['actual'],True)],'recovery':list(zip(recovery['ready'],recovery['comparisons'],(True,False,True),strict=True)),'ambiguous':[(amb['ready'],[amb['observer_stopped_result']],False)]}
    joined=[];paths=set();terms=set();gens=set();inner=set();root_counts=Counter()
    for purpose,group in groups.items():
        scope=digest(['adaptive-v8-r3-launch-reservations',purpose,port.RESULT,port.R2_RECEIPT,port.GRAVE,s['entry']['sha256'],candidate.PORT_PIN])
        ids=reservation_rows((replay/(purpose+'-reservations.jsonl')).read_bytes(),oracle['domain'],scope)
        need(len(ids)==(5 if purpose=='recovery' else 2),'outer_reservation_count')
        if purpose=='recovery':need(recovery['unlaunched']==ids[2] and not (replay/purpose/ids[2]).exists(),'unlaunched_not_observed')
        for ready,cases,stopped in group:
            gen=ready['transcript_tip'];n=ready['incarnations'];need(gen==ids[n] and gen not in gens,'outer_generation_identity')
            outer,transfer=outer_ready(s,gen,n,scope,port);term=outer['term'];need(term not in terms,'outer_term_distinct')
            need(ready==dict(transcript_tip=gen,incarnations=n,state=dict(term=term),port=outer),'outer_ready_derived')
            d=replay/purpose/gen
            need(canonical(d/'ready.json')==outer and canonical(d/'transfer.json')==transfer and (d/'stop-status.json').exists()==stopped,'outer_evidence_binding')
            gens.add(gen);terms.add(term)
            for j,case in enumerate(cases,1):
                i=case['incarnation'];mode=case['mode'];need(case==baseline[i,mode],'original_case')
                nr=nested[i][mode];q=nr['state']
                stage=oracle['stages'][0] if i==1 else dict(name='historical_empty',contexts=q['contexts'],revoked=q['revoked'],archive_accepted=[],synthetic_refusal_digest=oracle['stages'][0]['synthetic_refusal_digest'])
                scan=r6.scan_oracle(nr,stage,oracle)
                ordinal=f'{j:03d}';rel=Path(purpose)/gen/(ordinal+'.json')
                record=dict(purpose=purpose,outer_generation=gen,outer_term=term,outer_profile=outer['profile'],outer_ready_sha256=digest(outer),outer_transfer_sha256=digest(transfer),worker=ordinal,nested_incarnation=i,nested_mode=mode,nested_term=q['term'],nested_transcript_tip=nr['transcript_tip'],nested_ready_sha256=digest(nr),scan=scan,actual_readout=scan['readout'],actual_stop_observed=True,read_only=True,authority=False)
                need(canonical(folder/'mixed'/rel)==record and gen!=nr['transcript_tip'] and term!=q['term'],'nested_mixed_observation:'+rel.as_posix())
                b=canonical(d/'workers'/ordinal/'boot.json');z=canonical(d/'workers'/ordinal/'stop.json')
                need(b['ready_sha256']==z['ready_sha256']==digest(nr) and b['selection']['accepted']==scan['archive_accepted'] and b['authority'] is False and z['authority'] is False and z['stats']['resident_bytes']<=b['selection']['choice']['budget'],'actual_nested_worker_read_scope')
                joined.append({k:record[k] for k in ('purpose','outer_generation','outer_term','outer_profile','worker','nested_incarnation','nested_mode','nested_term','nested_transcript_tip','nested_ready_sha256','actual_stop_observed','authority')}|dict(roots=scan['archive_read'],readout_sha256=scan['readout_sha256'],synthetic_refusals=920))
                paths.add(rel.as_posix());inner.add(q['term']);root_counts[i]+=1
    need(canonical(folder/'joined-workers.json')==joined and paths=={p.relative_to(folder/'mixed').as_posix() for p in (folder/'mixed').rglob('*.json')},'all_joint_records')
    need(len(joined)==21 and len(gens)==len(terms)==5 and len(inner)==2 and not terms&inner and root_counts==Counter({1:8,20:13}),'joint_domain')
    denied=denied_fixture(folder,port,s,oracle)
    need(report['actual_nested_workers']==21 and report['distinct_original_outer_generations']==5 and report['distinct_nested_terms']==2 and report['genesis_nested_workers']==8 and report['empty_nested_workers']==13 and report['synthetic_immediate_refusals']==report['synthetic_batch_refusals']==21*920==19320 and report['extra_denied_launches']==denied==8 and report['extra_denied_nested_workers']==0 and report['r6_middle_incarnations_unadmitted']==[2,3,4,5],'summary_counts')
    need(report['recovery_generations']==[1,3,4] and report['unlaunched_reservations']==[2] and report['observed_idle_deaths']==1 and report['retained_cost_objections']==12 and amb['host_pending'] is True and amb['host_completed']==0 and amb['retry'] is False and amb['recovery'] is False,'recovery_and_obstruction')
    return dict(nested_workers=21,outer_generations=5,nested_terms=2,outer_inner_terms_disjoint=True,genesis_workers=8,empty_workers=13,synthetic_immediate_refusals=19320,synthetic_batch_refusals=19320,unchanged_v8_files=102,observer_stop_deltas=8,extra_denied_launches=8,extra_denied_nested_workers=0,actual_recovery_generations=[1,3,4],unlaunched_reservations=[2],observed_idle_deaths=1,withheld_reply_pending=True,raw_host_obstruction=True,retained_cost_objections=12,all_joined_readouts_recomputed=True,all_outer_and_nested_terms_recomputed=True,full_R6_scope_launch_authorized=False,full_integration=False,authority=False)

def check_folders(folders,relation):
    from research.minimal_core.memoryos import verify_successor_v8_r3 as r3
    oracle=r6.source_oracle();v1=r3.v1;b,pin,pins,inv=v1.inputs()
    r1=MEM/'evidence/adaptive-v8-r1-independent/recovered'
    with tempfile.TemporaryDirectory(prefix='r7-independent-') as tmp:
        directory=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(directory).items()}==pins,'R23_exact_members')
        inputs=(CORE.parents[1],MEM/'data/r21',directory,MEM/'data/r42/normal-archive',MEM/'evidence/adaptive-v2/r52-replay',r1/'r53/replay',r1/'r54/replay')
        return [reconcile(folder,relation,oracle,inputs) for folder in folders]

def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out))
    _,relation=verify_prior();expected=deterministic(PRE)
    for p in (normal,optimized):
        actual=inventory(p);need(len(actual)==161 and len([k for k in actual if Path(k).name=='timing.json'])==21,'runtime_output_inventory')
    need(len(expected)==140 and deterministic(normal)==deterministic(optimized)==expected,'all_140_recomputed_bytes')
    a,b,c=check_folders((normal,optimized,PRE),relation);need(a==b==c,'independent_structural_equality')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    for p in optimized.rglob('timing.json'):
        dst=out/'optimized-timings'/p.relative_to(optimized);dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
    write(out/'structural-reconciliation.json',a)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=183,deterministic_files=140,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,relation=a,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,operational_successor_authorized=False,global_old_route_revocation=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary)
    print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        _,relation=verify_prior();check_folders((PRE,),relation);print('PASS independent R7 source-derived joint launch and readout reconciliation',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
