"""R7: joint finite launch admission, nested memory readout and recovery.

The original V8 R3 launch gate and fixed profile remain unchanged. Only
within owned test processes, observe an additional read-only request on
the already admitted actual nested worker, before its original stop.
Never use a view, read receipt, or R6 transcript as launch credentials.
No new launch scope, production cutover, or general in-flight recovery.
"""
import json,sys,tempfile
from pathlib import Path
from collections import Counter
from unittest.mock import patch
from . import reassemble_runtime_boundary_v9_r6_independent as prior
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,blob,h,seal,need,read_members
from .reassembly_frontier import git

PRE=CORE/'evidence/integration/reassembly-v9-r6-runtime-boundary-independent'
SAVED='d514db09f3c983cd7034a172ddb01361fffe8c01'
SAVED_TREE='e61b7772894bd22522bd248654c79996e39f7af8'
TESTED='4f86d9967439910304d44eeaa1917d5f453ec7cc'
TESTED_TREE='8008784d5c4e2140dc04766736e41747b1a57156'
RECEIPT='672ecd87ebd52777c6eead62bd9bb24a2ead0654'
RESULT='a327efa97a596780a47c4c46c50639ed97c54f954683fa8be17037e849005232'
STATUS='SCOPED_REASSEMBLY_V9_R7_LAUNCH_BOUNDARY_PASS'
PORT_PIN='4eefa0c914d76cfded636563b0ae8830a7f225de'
V8_RESULT='677e8b07a782d8e70c615882de13d0c386178789366afdbce3795eed733fb1a8'
def read(p):return json.loads(Path(p).read_bytes())
def digest(v):return h(seal(v))
def write(p,v):
    p=Path(p);p.parent.mkdir(parents=True,exist_ok=True)
    with p.open('xb') as f:f.write(seal(v)+b'\n')

def verify_prior():
    need(blob(Path(prior.__file__))=='865a6d0663f8d79d19fb6541bea25458af002a74','R6_independent_source')
    need(git('rev-parse',SAVED+'^').decode().strip()==TESTED and git('rev-parse',SAVED+'^{tree}').decode().strip()==SAVED_TREE and git('rev-parse',TESTED+'^{tree}').decode().strip()==TESTED_TREE,'R6_independent_fixed_trees')
    need(blob(PRE/'receipt.json')==RECEIPT,'R6_independent_receipt')
    r=read(PRE/'receipt.json');actual=prior.inventory(PRE);actual.pop('receipt.json')
    need(actual==r['files'] and len(actual)==58 and actual['result.json']==RESULT,'R6_all_58_files')
    need(r['tested_head']==TESTED and r['run_id']=='47817155709' and r['status']==prior.STATUS and r['deterministic_files']==38 and r['normal_optimized_sandbox_equal'] is True,'R6_independent_scope')
    need(all(v is False for k,v in r.items() if k.startswith('original_') or k in ('full_integration','production_authority','execution_permission','lean_executed','r55_r56_new_launch_path_reexecuted','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized')),'R6_limits')
    s,fixed=prior.verify_prior()
    expected=prior.deterministic(prior.PRE)
    need(len(expected)==38 and all(actual[k]==v for k,v in expected.items()),'R6_38_common_outputs')
    relation=prior.reconcile(PRE,fixed,prior.source_oracle())
    need(relation==r['relation']==read(PRE/'structural-reconciliation.json'),'R6_independent_relation')
    from research.minimal_core.memoryos import verify_successor_v8_r3_independent as v8i
    need(blob(Path(v8i.__file__))=='d46605d7339c2ed4f2d5c4603b7a80872c0a3b6f','V8_R3_independent_source')
    old=v8i.verify_prior()
    need(len(old['files'])==152 and len(v8i.deterministic(v8i.PRE))==110,'V8_R3_baseline')
    print('PASS R6 58 independent files, 38 common outputs, V8 R3 152 sandbox and 153 independent files',flush=True)
    return relation

def observed_group_entry(inputs,port_pin,purpose,raw,tip,client,admin,survivor,diagnostic):
    # Spawn target of the original fixture launcher. The adapter exists
    # only inside this child and wraps a nested worker's stop observation,
    # not its credentials, boot inputs, return value or execution code.
    from research.minimal_core.memoryos import successor_port as port
    from test_scoped_selector import capture,value_image
    need(port_pin==PORT_PIN and blob(Path(port.__file__))==PORT_PIN,'original_port')
    fixed=port.setup(inputs,port_pin,purpose);oracle=prior.source_oracle()
    need(fixed['domain'].identity==oracle['domain'] and fixed['profile']==prior.PROFILE,'same_archive_domain')
    outer=Path(diagnostic)/tip
    mixed=Path(diagnostic).parent.parent/'mixed'/purpose/tip
    original=port.sp.hw.CommonWorker
    original_group=port.group_entry
    real=tuple(sorted(oracle['roots']));synthetic=tuple(oracle['synthetic']);keys=real+synthetic
    need(len(real)==25 and len(synthetic)==920,'mixed_request_domain')
    _,r6ready=prior.derive(oracle)
    class ObservedWorker(original):
        def __init__(self,inputs,raw,tip,mode,representation,diagnostic):
            self.fixture_raw=raw;self.fixture_tip=tip;self.fixture_mode=mode;self.fixture_diag=Path(diagnostic)
            super().__init__(inputs,raw,tip,mode,representation,diagnostic)
        def stop(self):
            ready=self.ready;mode=self.fixture_mode;n=ready['incarnations']
            need(self.confirmed and n in (1,20) and (self.fixture_raw,self.fixture_tip)==fixed['transcripts'][n],'fixed_nested_scope')
            port.r53.common.verify_report(ready,fixed['domain'],fixed['profile'],self.fixture_raw,self.fixture_tip,mode)
            q=ready['state']
            if n==1:
                stage=oracle['stages'][0]
                expected_ready=dict(r6ready[0])
                if mode!='direct':expected_ready=dict(expected_ready,counts=dict(handovers=2,group_updates=0,witness_updates=0,projection_syncs=0))
                need(ready==expected_ready,'R6_genesis_ready')
            else:
                stage=dict(name='historical_empty',contexts=q['contexts'],revoked=q['revoked'],archive_accepted=[],synthetic_refusal_digest=oracle['stages'][0]['synthetic_refusal_digest'])
            expected=prior.scan_oracle(ready,stage,oracle)
            now=self.read.call('immediate',keys);bundle,bad,reads,readbad=now
            observed=value_image(now)
            need(observed==expected['readout'] and digest(observed)==expected['readout_sha256'],'actual_mixed_readout')
            need(all(b==oracle['docs'][k] for k,b in reads) and all(not ev.authority for _,ev in bundle.entries),'actual_root_bytes')
            need(self.read.call('batch_validate',keys)==(bundle,bad) and self.read.call('batch_read',bundle)==(reads,readbad),'mixed_wire_contracts')
            unknown=capture(lambda:self.read.call('scalar_validate',synthetic[0]))
            invalid=capture(lambda:self.read.call('scalar_read','r18-initial/memorial',None))
            need(list(unknown)==expected['scalar_refusal'] and list(invalid)==expected['evidence_refusal'],'mixed_scalar_refusals')
            need(self.admin.request('status',[])==ready,'nested_status_unchanged')
            parent_ready=read(outer/'ready.json');records=read(outer/'transfer.json')
            term=parent_ready['term']
            need(parent_ready['generation']==outer.name and parent_ready['profile']==fixed['entry']['sha256'] and records==port.expected_transfer(fixed,outer.name) and term==digest(records[-1]),'actual_outer_generation')
            need(term!=q['term'] and outer.name!=self.fixture_tip,'nested_outer_distinction')
            result=super().stop()
            need(result==ready and not port.live_group(self.pgid),'actual_nested_stop')
            ordinal=self.fixture_diag.name
            record=dict(purpose=purpose,outer_generation=outer.name,outer_term=term,outer_profile=parent_ready['profile'],outer_ready_sha256=digest(parent_ready),outer_transfer_sha256=digest(records),worker=ordinal,nested_incarnation=n,nested_mode=mode,nested_term=q['term'],nested_transcript_tip=self.fixture_tip,nested_ready_sha256=digest(ready),scan=expected,actual_readout=observed,actual_stop_observed=True,read_only=True,authority=False)
            write(mixed/(ordinal+'.json'),record)
            return result
    with patch.object(port.sp.hw,'CommonWorker',ObservedWorker):
        original_group(inputs,port_pin,purpose,raw,tip,client,admin,survivor,diagnostic)
    need(port.sp.hw.CommonWorker is original,'observer_restored')

def compare_replay(replay,v8i):
    old=v8i.deterministic(v8i.PRE);new=v8i.deterministic(replay)
    need(set(old)==set(new) and len(old)==110,'V8_original_deterministic_inventory')
    result=read(replay/'result.json')
    need(h((replay/'result.json').read_bytes())==V8_RESULT,'V8_original_result_exact')
    allowed={f"{r['purpose']}/{r['generation']}/workers/{r['worker']}/stop.json" for r in result['actual_workers']}
    delta=[]
    for k in sorted(old):
        if old[k]==new[k]:continue
        need(k in allowed,'nonobservation_change:'+k)
        a,z=read(v8i.PRE/k),read(replay/k)
        need({i:v for i,v in a.items() if i not in ('stats','read_work')}=={i:v for i,v in z.items() if i not in ('stats','read_work')},'original_stop_contract')
        need(a['authority'] is False and z['authority'] is False and a['stats']['budget']==z['stats']['budget'] and z['stats']['resident_bytes']<=z['stats']['budget'],'observer_budget')
        for name in ('root_requests','root_decodes','decoded_template_bytes','object_decodes','template_decodes'):
            need(z['stats'].get(name,0)>=a['stats'].get(name,0),'observer_work_monotone:'+name)
        delta.append(dict(path=k,old_sha256=old[k],new_sha256=new[k],changed_fields=sorted(i for i in a if a[i]!=z[i]),scope='extra read observations only',authority=False))
    need(len(allowed)==21 and all(set(x['changed_fields'])<= {'stats','read_work'} for x in delta),'observer_delta_scope')
    return result,delta

def rejected_scope_fixture(inputs,out,oracle):
    from research.minimal_core.memoryos import successor_port as port
    from test_scoped_selector import capture
    # A separate disposable wire fixture. Its deterministic reservation
    # identity may match the historical wire test; it is not a new domain.
    with tempfile.TemporaryDirectory(prefix='r7-denied-scope-') as tmp:
        owner=port.Owner(inputs,PORT_PIN,'wire',Path(tmp)/'denied.jsonl',out/'denied-scope')
        try:
            p,r=owner.start();w=owner.worker
            args=dict(generation=p.generation,term=p.term,profile=owner.new['sha256'],mode='direct',incarnation=1)
            transcript,ready=prior.derive(oracle)
            faults=[]
            def reject(name,request,why):
                q=capture(lambda:w.client.request('launch',request))
                need(q[0]=='error' and why in q[-1],'scope_refusal:'+name)
                faults.append(dict(name=name,result=list(q)))
            for n in (2,3,4,5):
                reject('R6_unadmitted_incarnation_'+str(n),dict(args,incarnation=n),'launch_scope')
            reject('R6_transcript_injection',dict(args,transcript=transcript.hex()),'wire_fields')
            reject('R6_read_evidence_injection',dict(args,read_evidence=ready[0]['state']['checkpoint']),'wire_fields')
            reject('nested_term_not_launch_term',dict(args,term=ready[0]['state']['term']),'launch_term_mismatch')
            reject('nested_transcript_not_reservation',dict(args,generation=ready[0]['transcript_tip']),'launch_generation_mismatch')
            state=w.admin.request('status',[])
            need(state==dict(r['port'],denied=len(faults)) and owner.completed==0 and not owner.pending,'all_denied_no_launch')
            need(not any((owner.diagnostics/p.generation/'workers').iterdir()),'no_nested_worker_for_denied_requests')
            owner.denied=len(faults);stop=owner.stop()
            need(stop['status']==state and stop['group_nonrunning'] is True,'denied_fixture_stop')
            write(out/'denied-scope-result.json',dict(ready=r,faults=faults,stop=stop,actual_nested_workers=0,authority=False))
            (out/'denied-scope-reservations.jsonl').write_bytes(owner.log.checked()[0])
            return faults
        finally:owner.dispose_fixture()

def run(out):
    relation=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    from research.minimal_core.memoryos import verify_successor_v8_r3 as r3,verify_successor_v8_r3_independent as v8i
    port=r3.port;original=port.group_entry
    # The original run still exercises separate consumer, credentialed
    # launch, interrupted reservation, survivor, idle death, and withheld
    # reply. Only the new scoped observer runs inside its outer child.
    with patch.object(port,'group_entry',observed_group_entry):
        r3.run(out/'replay')
    need(port.group_entry is original,'original_launch_entry_restored')
    result,delta=compare_replay(out/'replay',v8i)
    oracle=prior.source_oracle();v1=r3.v1;b,pin,pins,inv=v1.inputs();r1=MEM/'evidence/adaptive-v8-r1-independent/recovered'
    with tempfile.TemporaryDirectory(prefix='r7-reconcile-') as tmp:
        directory=v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(directory).items()}==pins,'R23_exact_members')
        inputs=(CORE.parents[1],MEM/'data/r21',directory,MEM/'data/r42/normal-archive',MEM/'evidence/adaptive-v2/r52-replay',r1/'r53/replay',r1/'r54/replay')
        old=v8i.reconcile(out/'replay',inputs,result)
        need(old==dict(actual_workers=21,distinct_outer_terms=5,actual_reservations=5),'original_R55_R56_relations')
        faults=rejected_scope_fixture(inputs,out,oracle)
    workers=[];gen=set();terms=set();nested_terms=set()
    expected_paths=set()
    for row in result['actual_workers']:
        rel=Path(row['purpose'])/row['generation']/(row['worker']+'.json')
        expected_paths.add(rel.as_posix());v=read(out/'mixed'/rel)
        need(v['purpose']==row['purpose'] and v['outer_generation']==row['generation'] and v['outer_term']==row['term'] and v['worker']==row['worker'] and v['nested_ready_sha256']==row['ready_sha256'] and v['scan']['archive_read']==row['roots'],'actual_launch_join')
        need(v['actual_readout']==v['scan']['readout'] and digest(v['actual_readout'])==v['scan']['readout_sha256'] and v['actual_stop_observed'] is True and v['read_only'] is True and v['authority'] is False,'readout_join')
        need(v['scan']['synthetic_refusals']==920 and len([x for x in v['actual_readout'][1] if x[0].startswith('r32-binding/')])==920,'all_nested_synthetic_refusals')
        gen.add(v['outer_generation']);terms.add(v['outer_term']);nested_terms.add(v['nested_term'])
        workers.append({k:v[k] for k in ('purpose','outer_generation','outer_term','outer_profile','worker','nested_incarnation','nested_mode','nested_term','nested_transcript_tip','nested_ready_sha256','actual_stop_observed','authority')}|dict(roots=v['scan']['archive_read'],readout_sha256=v['scan']['readout_sha256'],synthetic_refusals=920))
    actual_paths={p.relative_to(out/'mixed').as_posix() for p in (out/'mixed').rglob('*.json')}
    need(actual_paths==expected_paths and len(workers)==21 and len(gen)==len(terms)==5 and len(nested_terms)==2 and not terms&nested_terms,'exact_joint_observation_inventory')
    need(Counter(x['nested_incarnation'] for x in workers)==Counter({1:8,20:13}) and all(x['roots']==(25 if x['nested_incarnation']==1 else 0) for x in workers),'admitted_original_nested_scopes')
    for v in workers:
        if v['nested_incarnation']==1:
            need(v['readout_sha256']==read(PRE/'original-trajectory.json')['observations'][0]['scan']['readout_sha256'],'R6_genesis_mixed_readout')
    ambiguous=read(out/'replay/ambiguous-result.json');need(ambiguous['host_pending'] is True and ambiguous['host_completed']==0 and ambiguous['retry'] is False and ambiguous['recovery'] is False,'withheld_reply_not_resolved')
    need(result['actual_inflight_death_recovered'] is False and result['pending_request_recovery_blocked'] is True and result['raw_host_obstruction'] is True and result['old_credential_revoked'] is True,'retained_R55_R56_limits')
    write(out/'joined-workers.json',workers);write(out/'observer-delta.json',delta)
    need(len(faults)==8,'negative_launch_scope_inventory')
    report=dict(status=STATUS,r6_relation=relation,actual_nested_workers=21,distinct_original_outer_generations=5,distinct_nested_terms=2,outer_and_nested_term_disjoint=True,genesis_nested_workers=8,empty_nested_workers=13,synthetic_immediate_refusals=920*21,synthetic_batch_refusals=920*21,old_v8_deterministic_files=110,unchanged_v8_files=110-len(delta),observer_only_stop_deltas=len(delta),r6_genesis_match=True,r6_middle_incarnations_unadmitted=[2,3,4,5],extra_denied_launches=8,extra_denied_nested_workers=0,recovery_generations=[1,3,4],unlaunched_reservations=[2],observed_idle_deaths=1,withheld_reply_fixture=True,pending_request_recovery_blocked=True,old_credential_revoked=True,raw_host_obstruction=True,retained_cost_objections=12,original_v8_result_exact=True,fixture_observer_only=True,r55_r56_new_launch_path_reexecuted=True,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='actual original fixed V8 R3 launch and recovery with additional mixed read-only IPC observation on each admitted nested worker; original profile and launch scope unchanged; no new launch authority')
    write(out/'result.json',report);verify_prior()
    print(STATUS,flush=True)
if __name__=='__main__':
    # Import the canonical module name for multiprocessing spawn targets.
    from research.minimal_core.integration import reassemble_launch_boundary_v9_r7 as entry
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':entry.verify_prior()
    else:entry.run(Path(sys.argv[1]))
