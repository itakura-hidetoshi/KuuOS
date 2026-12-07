"""R11 actual R31 native candidate gates inside six fixed live read contexts."""
import json,os,signal,sys,tempfile
from collections import Counter
from dataclasses import asdict,replace
from pathlib import Path
from runtime.kuuos_minimal_core_reassembly_v9_r11 import BoundFunctionalSession
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,blob
from research.minimal_core.integration import recompute_c60_and_bound_views_v9_r4 as r4
from research.minimal_core.integration import recompute_c60_and_bound_views_v9_r4b as r4b
from research.minimal_core.integration import reassemble_adaptive_entry_v9_r10_r2_independent as r10
from research.minimal_core.memoryos import hierarchical_worker as hw,verify_selective as v1
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,read_members
from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm
from recovery_service import live_group
from test_scoped_selector import capture,value_image
import lifecycle_common as lc

def need(ok,msg):
    if not ok:raise ValueError(msg)
def digest(v):return h(seal(v))
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def cleanup(w):
    if w.process.is_alive():
        if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
        else:w.process.kill()
        w.process.join(10)
    w.disconnect()

def run(repo,catalog,pin,out):
    repo=Path(repo).resolve();out=Path(out)
    session=BoundFunctionalSession(repo,Path(catalog).read_bytes(),pin,budget=16384)
    ro,ready,scans=r10.read_oracle()
    raw,_=r10.r6.derive(ro);lines=raw.splitlines()
    raws=[]
    for rd in ready[:5]:
        at=next(i for i,x in enumerate(lines) if h(x)==rd['transcript_tip'])
        raws.append(b''.join(x+b'\n' for x in lines[:at+1]))
    raws.append((MEM/'evidence/adaptive-v2/r52-replay/continuation.jsonl').read_bytes())
    r3=CORE/'evidence/integration/reassembly-v9-r3-closed-and-r31-independent/r31'
    r4d=CORE/'evidence/integration/reassembly-v9-r4d-c60-and-bound-views-independent/r32'
    r5=CORE/'evidence/integration/reassembly-v9-r5-read-boundary-independent'
    original=[json.loads(x) for x in (r3/'r2/r31_r2_cycles.jsonl').read_bytes().splitlines()]
    old_views={(x['root'],x['mode']):x for x in read(r4d/'view-bindings.json')}
    old_plans={x['stage']:x['plan'] for x in read(r10.PRE/'plan-decisions.json') if x['label']=='mixed-scope'}
    need(len(original)==11 and len(old_views)==18 and len(old_plans)==6,'fixed_predecessor_domain')
    b,p,pins,inv=v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r11-fixtures-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,p,pins,inv)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_r23_members')
        r21=MEM/'data/r21';r42=MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        grave=GraveArchive.load(r42);profile,_=grave.verify(repo,TIP);profile=profile['sha256']
        need(blob(Path(lc.__file__).read_bytes())=='2724d61bf605936d6fed48715a5c9215791dc265','original_lifecycle_engine')
        _,_,_,g=r4.r2.modules(lc)
        from runtime import kuuos_self_organization_cycle_v0_78 as so
        from runtime import kuuos_self_organization_types_v0_78 as st
        from runtime import kuuos_self_organization_supervisor_v0_78 as sup
        for m,oid in [(so,'143209ae860586c251a05681093d23886ae9a005'),(st,'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678'),(sup,'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b')]:
            need(blob(Path(m.__file__).read_bytes())==oid,'original_native_source')
        r32=r4.r32
        with r4b.restored_member_scope(r23):
            e=r32.build()
            need(e.graph==ro['graph'] and len(e.rows)==93,'shared_original_graph')
            bindings=r4.Bindings(e,g);requests=tuple((i,*bindings.entry(i)) for i in range(920))
            refs=[bindings.match(i,x,y) for i,x,y in requests]
            historical_refs=read(r5/'binding-root-relations.json')
            need(all({k:z[k] for k in x}==x and z['candidate_is_read_evidence'] is False for x,z in zip(refs,historical_refs,strict=True)),'exact_920_binding_identity')
            cat=r4.v1.STORE/'catalog';catpins=read(r4d/'catalog-inventory.json')
            before={p.name:h(p.read_bytes()) for p in cat.iterdir() if p.is_file()}
            model=r4.compact.Model(e,cat,r4.v1.receipt()['files']['catalog/index.json'],catpins)
            view=r4.BoundViews(model,bindings)
            names={'SENSORS','COARSE','MODES','PROTECTED','support','initial','context','POLICY','cycle','run_stage'}
            r=r32.extract('r31_local/r31_self_organizing_memory.py',names,dict(st=st,so=so,sup=sup,H=h,canon=seal,need=need,replace=replace,Counter=Counter))
            e.protected=dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.)
            need(len(e.graph)==99 and len(e.r1.partition(e.rows,('word',)))==76 and sum(len(x['mismatches']) for x in e.obs['tamper'])==144,'protected_original_inventory')
            e.cost={s:len(seal([v[s] for v in e.rows.values()])) for s in r.SENSORS}
            e.stable=r32.check_inputs
            targets={mode:tuple(x) for mode,x in [('coarse',['abelian','trace']),('exact',['word'])]}
            state=r.initial(r.COARSE,e.protected)
            states=[view.start(i,x,y) for i,x,y in requests]
            real=tuple(sorted(inv));synthetic=tuple('r32-binding/'+x['record_sha256'] for x in refs)
            keys=real+synthetic
            gate_records=[];observations={};cycles=[];stages=[];transitions=[];faults=[]
            schedule=[(0,'coarse','coarse'),(2,'exact','activate_exact'),(5,'coarse','return_coarse'),(8,'exact','reactivate_exact'),(8,'exact','transferred_exact'),(8,'exact','empty_scope')]
            prior_port=None;prior_ready=None;stale=None;rollback=None
            (out/'stage-evidence').mkdir(exist_ok=False)
            for i,(expected,scan,raw,(root,mode,name)) in enumerate(zip(ready,scans,raws,schedule,strict=True),1):
                diag=out/'workers'/str(i);diag.mkdir(parents=True,exist_ok=False)
                w=hw.CommonWorker(inputs,raw,expected['transcript_tip'],'direct','indexed',diag)
                try:
                    rd=confirm(w,domain,profile,raw,expected['transcript_tip'],'direct')
                    need(rd==expected,'original_ready:'+str(i))
                    rev=tuple(rd['state']['revoked'])
                    stage_mode_reads={m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}
                    eligible=[x for x in refs if not ro['anc'][x['origin']]&set(rev)]
                    held=[x for x in refs if ro['anc'][x['origin']]&set(rev)]
                    need(len(eligible)==[920,580,580,580,580,0][i-1],'independent_binding_partition')
                    if prior_port is not None:
                        before_io=dict(model.io)
                        a=capture(lambda:session.observe_bound(prior_port,rd,view,requests,root,mode))
                        z=capture(lambda:session.observe_bound(w.read,prior_ready,view,requests,root,mode))
                        need(a==('error','Missing','NO_DATA:worker_unavailable') and z==('error','HistoricalConflict','bound_scope_changed') and dict(model.io)==before_io,'stale_scope_no_view_read')
                        faults.extend([dict(stage=i,kind='old_port',result=list(a)),dict(stage=i,kind='old_policy',result=list(z))])
                    session.retire_planning()
                    plan=session.plan_current(w.read,keys)
                    need(plan==old_plans[i],'original_adaptive_plan_exact')
                    def observe(actual_mode):
                        v=session.observe_bound(w.read,rd,view,requests,root,actual_mode)
                        old=old_views[root,actual_mode]
                        need(v['archive_readout_sha256']==scan['readout_sha256'] and v['archive_accepted']==scan['archive_accepted'] and v['scope']==scan['scope']['bundle'] and v['synthetic_refusal_digest']==scan['synthetic_refusal_digest'],'actual_archive_scope')
                        need(v['view_accepted_indices']==[x['index'] for x in eligible] and v['view_held_indices']==[x['index'] for x in held] and v['view_accepted_digest']==digest(eligible) and v['view_held_digest']==digest([dict(x,reason='HOLD:revoked_dependency') for x in held]),'actual_binding_partition')
                        need(v['view_pin']==old['view_pin'] and v['payload_sha256']==(old['payload_sha256'] if eligible else None) and v['payload_rows']==(93 if eligible else 0),'actual_exact_view_payload')
                        oid=digest(v)
                        need(observations.get(oid,v)==v,'observation_identity')
                        observations[oid]=v
                        return oid
                    def gate(candidate,actual_mode):
                        need(all(candidate.values[k]==v for k,v in e.protected.items()),'protected_value')
                        support=r.support(candidate);table,witness=e.r1.table_for(e.rows,support,actual_mode)
                        evidence=None
                        if table is None:result=dict(ok=False,witness=witness)
                        else:
                            evidence=observe(actual_mode)
                            result=dict(ok=True,readout_count=93,classes=len(table),support=list(support),mode=actual_mode) if eligible else dict(ok=False,witness=dict(reason='NO_DATA:no_eligible_binding'))
                        gate_records.append(dict(stage=i,state=candidate.digest,support=list(support),mode=actual_mode,gate=result,joint_observation=evidence,authority=False))
                        return result
                    e.gate=gate
                    before_state=state.digest
                    initial_observation=observe(mode)
                    if i<=4:
                        state,rs=r.run_stage(e,state,mode,targets[mode],name)
                        need(r.support(state)==targets[mode] and rs[-1]['status']=='NO_CHANGE','native_convergence')
                        n=sum(len(x['native_cycles']) for x in stages)
                        need(json.loads(seal(rs))==original[n:n+len(rs)],'original_920_bound_native_receipts')
                        cycles+=rs
                    else:
                        state,rec=r.cycle(e,state,mode,targets[mode],name+'/0');rs=[rec]
                        need(state.digest==before_state and rec['status']==('NO_CHANGE' if eligible else 'HOLD'),'no_adoption_in_transfer_or_empty')
                    if i==1:
                        mix=r.initial((*targets['coarse'],'word'),e.protected)
                        back,rollback=r.cycle(e,mix,'coarse',targets['coarse'],'changed_context',reobserve_mode='exact')
                        need(rollback['status']=='ROLLED_BACK' and back.digest==mix.digest and rollback['source_restored'],'native_context_rollback')
                    if i==2:
                        j,ss,bd,row,proposal=stale
                        before_io=dict(model.io)
                        z,reason=view.commit(ss,bd,row,proposal,'exact',rev)
                        need(z==ss and reason=='HOLD:revoked_dependency' and dict(model.io)==before_io,'revoked_prepared_candidate')
                        faults.append(dict(stage=i,kind='revoked_prepared_candidate',result=reason))
                    rows=[]
                    eligible_ids={x['index'] for x in eligible}
                    before_mode_reads={m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}
                    for j,bd,row in requests:
                        s=states[j];source=digest(asdict(s))
                        if j in eligible_ids:
                            proposal=view.proposal(s,bd,row,root,mode,rev)
                            new,status=view.commit(s,bd,row,proposal,mode,rev)
                            need(status in ('ADOPTED_LOCAL_VIEW','NO_CHANGE') and new.inner.view==view.view(root,mode),'local_view_revalidation')
                            need((new.index,new.binding_sha256,new.record_sha256,new.inner.origin)==(s.index,s.binding_sha256,s.record_sha256,s.inner.origin),'binding_identity_preserved')
                            states[j]=new
                        else:
                            result=capture(lambda:view.proposal(s,bd,row,root,mode,rev))
                            need(result==('error','Held','HOLD:revoked_dependency'),'held_binding_unchanged')
                            status='HOLD:revoked_dependency';new=s
                        rows.append(dict(index=j,source=source,result=digest(asdict(new)),status=status,revision=new.inner.revision,authority=False))
                    if not eligible:
                        need({m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}==before_mode_reads,'empty_scope_no_view_payload')
                    if i==1:
                        j=next(x['index'] for x in refs if ro['anc'][x['origin']]&set(ready[1]['state']['revoked']))
                        _,bd,row=requests[j];s=states[j]
                        stale=(j,s,bd,row,view.proposal(s,bd,row,2,'exact',rev))
                    final_observation=observe(mode)
                    need(initial_observation==final_observation,'same_stage_reobservation')
                    if not eligible:need({m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}==stage_mode_reads,'whole_empty_stage_no_view_payload')
                    need(w.admin.request('status',[])==rd,'actual_worker_status')
                    session.retire_planning()
                    need(w.stop()==rd and not live_group(w.pgid),'actual_worker_stop')
                    prior_port,prior_ready=w.read,rd
                    transitions.append(dict(stage=i,rows=rows,authority=False))
                    stages.append(dict(stage=i,root=root,mode=mode,ready_sha256=digest(rd),plan_sha256=digest(plan),joint_observation=final_observation,archive_roots=len(scan['archive_accepted']),eligible=len(eligible),held=len(held),source_state=before_state,final_state=state.digest,native_cycles=rs,counts=dict(Counter(x['status'] for x in rows)),authority=False))
                    stage_scope=scan['scope']['bundle']
                    write(out/'stage-evidence'/f'{i}.json',dict(stage=stages[-1],transitions=transitions[-1],gates=[x for x in gate_records if x['stage']==i],observations={k:v for k,v in observations.items() if v['scope']==stage_scope},faults=[x for x in faults if x['stage']==i],rollback=rollback if i==1 else None,worker_stop_observed=True,authority=False))
                    print('PASS R11 live scope',i,'roots',len(scan['archive_accepted']),'eligible',len(eligible),flush=True)
                finally:
                    if w.process.is_alive():cleanup(w)
            need(json.loads(seal(cycles))==original and rollback is not None,'all_eleven_original_native_cycles')
            need(len(faults)==11 and len({digest(asdict(s)) for s in states})==920,'all_distinct_bound_states')
            need({p.name:h(p.read_bytes()) for p in cat.iterdir() if p.is_file()}==before,'original_catalog_unchanged')
            need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_archive_unchanged')
            counts=Counter(x['status'] for a in transitions for x in a['rows'])
            need(counts==Counter({'ADOPTED_LOCAL_VIEW':1740,'NO_CHANGE':1500,'HOLD:revoked_dependency':2280}),'joint_transition_partition')
            write(out/'joint-observations.json',observations);write(out/'gate-observations.json',gate_records)
            write(out/'native-cycles.json',dict(original_cycles=cycles,rollback=rollback,protected=e.protected,authority=False))
            write(out/'bound-transitions.json',transitions);write(out/'stages.json',stages);write(out/'refusals.json',faults)
            write(out/'probe-result.json',dict(status='SCOPED_R11_LIVE_BOUND_ORGANIZATION_PASS',workers=6,original_native_cycles=11,additional_native_cycles=2,rollback=True,bindings=920,stage_binding_checks=5520,counts=dict(counts),archive_roots=[x['archive_roots'] for x in stages],eligible=[x['eligible'] for x in stages],held=[x['held'] for x in stages],gate_observations=len(gate_records),joint_observations=len(observations),distinct_final_bound_states=920,synthetic_refusals_per_scope=920,stale_scope_refusals=10,revoked_prepared_refusals=1,empty_scope_no_payload=True,all_original_cycles_equal=True,original_R31_full_run=False,view_is_read_credential=False,live_policy_changed=False,alias_removed=False,authority=False,full_integration=False,execution_permission=False))
if __name__=='__main__':run(*sys.argv[1:])
