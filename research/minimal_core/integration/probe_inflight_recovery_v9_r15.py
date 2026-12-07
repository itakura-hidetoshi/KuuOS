"""R15 actual worker death at two in-flight wire boundaries.

Use the original R31 finite adapter, R14 paired coordinator, R13 local
transaction, R11 actual observation, R12 launcher and R46 recovery.
The surviving trusted host owns the exact append-only transcript.
No host-crash, external effect or arbitrary schedule proof is claimed.
"""
import json,os,signal,sys,tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict,replace
from pathlib import Path
from types import SimpleNamespace
from runtime.kuuos_minimal_core_reassembly_v9_r14 import NativeScopedCoordinator
from runtime import kuuos_self_organization_cycle_v0_78 as so
from runtime import kuuos_self_organization_types_v0_78 as st
from runtime import kuuos_self_organization_supervisor_v0_78 as sup
from research.minimal_core.integration import probe_scoped_adoption_v9_r13 as p13
from research.minimal_core.integration import reassemble_scoped_adoption_v9_r13_independent as r13
from research.minimal_core.integration import reassemble_bound_organization_v9_r11_r2_independent as r11
from research.minimal_core.memoryos import inflight_worker_v9_r15 as fault
from research.minimal_core.memoryos.inputs import read_members
from recovery_service import RecoveryLog,live_group
from bound_archive import Held,Missing

r4=p13.r4;v1=p13.v1
need=p13.need;digest=p13.digest;read=p13.read;write=p13.write;image=p13.image
seal=p13.seal;blob=p13.blob;h=p13.h
PROTECTED=dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.)
CASES=('native_gate','final_reobservation')

class Session(p13.BoundFunctionalSession):
    def __init__(self,*a,**kw):
        super().__init__(*a,**kw);self.before_observation=None
    def observe_bound(self,*a,**kw):
        if self.before_observation is not None:self.before_observation()
        return super().observe_bound(*a,**kw)

def capture(fn):
    try:fn()
    except (Missing,Held) as exc:return ['error',type(exc).__name__,str(exc)]
    raise ValueError('expected_missing_or_held')

def paired_image(snapshot):
    s,vs=snapshot
    return dict(native_digest=s.digest,view_digest=digest(image(vs)),binding_digests=[digest(asdict(v)) for v in vs])

def run(repo,catalog,pin,out):
    repo=Path(repo).resolve();out=Path(out)
    for m,oid in ((so,'143209ae860586c251a05681093d23886ae9a005'),(st,'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678'),(sup,'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b')):
        need(blob(Path(m.__file__).read_bytes())==oid,'fixed_native_source')
    o=r11.oracle();want=r13.expected();ready=o['ready'];ro=o['ro']
    raw,_=r11.r10.r6.derive(ro);lines=raw.splitlines()
    def prefix(rd):
        n=next(i for i,x in enumerate(lines) if h(x)==rd['transcript_tip'])
        return b''.join(x+b'\n' for x in lines[:n+1])
    first_raw=prefix(ready[0]);next_raw=prefix(ready[1]);genesis=lines[0]+b'\n'
    stages=read(r11.PRE/'stages.json')
    need(len(stages)==6 and next_raw.startswith(first_raw),'fixed_forward_transcript')
    b,p,pins,inv=v1.inputs();cat=r4.v1.STORE/'catalog';catpins=read(r11.R4/'catalog-inventory.json')
    cat_before={x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()};manifest=Path(catalog).read_bytes()
    outcomes=[]
    with tempfile.TemporaryDirectory(prefix='r15-fixtures-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,p,pins,inv)
        def stable():
            for name,expected in r4.r32.PINS.items():
                need(h((r4.r32.BASE/name).read_bytes())==expected,'R32_input_pin:'+name)
            need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_member_pins')
        stable()
        r21=p13.MEM/'data/r21';r42=p13.MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=p13.AuthenticatedArchive(repo,r21,r23);domain=p13.domain_for(auth.archive)
        grave=p13.GraveArchive.load(r42);profile,_=grave.verify(repo,p13.TIP);profile=profile['sha256']
        need(blob(Path(p13.lc.__file__).read_bytes())=='2724d61bf605936d6fed48715a5c9215791dc265','fixed_lifecycle')
        _,_,_,g=r4.r2.modules(p13.lc)
        with p13.r4b.restored_member_scope(r23):e=r4.r32.build()
        need(e.graph==ro['graph'] and len(e.rows)==93,'original_graph_and_rows')
        env_pin=digest([e.graph,e.atlas,e.rows,e.words]);bindings=r4.Bindings(e,g)
        requests=tuple((i,*bindings.entry(i)) for i in range(920))
        need([bindings.match(i,b,r) for i,b,r in requests]==o['refs'],'all_original_binding_identities')
        native=r4.r32.extract('r31_local/r31_self_organizing_memory.py',{'SENSORS','COARSE','MODES','PROTECTED','support','initial','context','POLICY','cycle','run_stage'},dict(st=st,so=so,sup=sup,H=h,canon=seal,need=need,replace=replace,Counter=Counter))
        cost={s:len(seal([v[s] for v in e.rows.values()])) for s in native.SENSORS}
        def table_gate(state,mode):
            need(all(state.values[k]==v for k,v in PROTECTED.items()),'protected_coordinates')
            support=native.support(state);table,witness=e.r1.table_for(e.rows,support,mode)
            return dict(ok=False,witness=witness) if table is None else dict(ok=True,readout_count=93,classes=len(table),support=list(support),mode=mode)
        def environment(gate):
            return SimpleNamespace(rows=e.rows,protected=dict(PROTECTED),cost=dict(cost),stable=stable,gate=gate)
        source,rs=native.run_stage(environment(table_gate),native.initial(native.COARSE,PROTECTED),'coarse',('abelian','trace'),'coarse')
        need(source.digest==stages[0]['final_state'] and json.loads(seal(rs))==stages[0]['native_cycles'],'original_native_source')
        real=tuple(sorted(inv));keys=real+tuple('r32-binding/'+x['record_sha256'] for x in o['refs'])
        need(len(real)==25 and len(keys)==len(set(keys))==945,'request_keys')
        for name in CASES:
            d=out/name;d.mkdir(exist_ok=False);scratch=tmp/name;scratch.mkdir()
            log=RecoveryLog(d/'transcript.jsonl',domain,profile,genesis,h(lines[0]))
            owner=fault.InterruptedOwner(inputs,log,'direct',d/'workers','indexed')
            try:
                old_port,old_ready=owner.start_interrupted(scratch)
                worker=owner.worker
                need(old_ready==ready[0] and log.checked()[0]==first_raw,'actual_initial_ready_and_transcript')
                old_bundle=old_port.call('immediate',real)[0]
                session=Session(repo,manifest,pin,budget=16384)
                view=r4.BoundViews(r4.compact.Model(e,cat,r4.v1.receipt()['files']['catalog/index.json'],catpins),bindings)
                tx=p13.ScopedViewTransaction(session,view,requests,old_port,old_ready)
                c=NativeScopedCoordinator(source,tx);before=c.snapshot();initial=paired_image(before)
                need(image(before[1])==p13.initial(o) and len(set(initial['binding_digests']))==920,'all_initial_binding_states')
                evidence=[];staged=[];ticket=None
                old_observe=p13.expected_observation(o,0,2,'exact');fresh_observe=p13.expected_observation(o,1,2,'exact')
                def computation(port,rd,expected,*,interrupt=False):
                    def compute(s):
                        first=session.observe_bound(port,rd,view,requests,2,'exact')
                        need(first==expected,'actual_initial_native_scope')
                        def gate(candidate,mode):
                            val=table_gate(candidate,mode)
                            if val['ok']:
                                if interrupt and not worker.armed.is_set():
                                    evidence.append(dict(kind='native_gate',candidate_digest=candidate.digest,support=list(native.support(candidate)),source_revision=s.revision))
                                    worker.armed.set()
                                actual=session.observe_bound(port,rd,view,requests,2,mode)
                                need(actual==expected and actual['view_accepted_indices'],'actual_native_gate_scope')
                            return val
                        after,rs=native.run_stage(environment(gate),s,'exact',('word',),'activate_exact')
                        final=session.observe_bound(port,rd,view,requests,2,'exact')
                        need(final==first and json.loads(seal(rs))==stages[1]['native_cycles'] and after.digest==stages[1]['final_state'],'native_exact_receipts')
                        return after,rs,final
                    return compute
                if name=='native_gate':
                    operation=lambda:c.prepare(2,'exact',computation(old_port,old_ready,old_observe,interrupt=True))
                else:
                    status,ticket=c.prepare(2,'exact',computation(old_port,old_ready,old_observe))
                    need(status=='PREPARED_LOCAL' and len(ticket.view_ticket.proposals)==920 and c.snapshot()==before,'old_pair_prepared')
                    original_commit=view.commit
                    def counted(s,b,r,p,m,rev):
                        v,status=original_commit(s,b,r,p,m,rev)
                        staged.append(dict(index=s.index,status=status,source=digest(asdict(s)),provisional=digest(asdict(v))))
                        return v,status
                    view.commit=counted
                    remaining=[2]
                    def hook():
                        remaining[0]-=1
                        if remaining[0]==0:
                            need(len(staged)==920 and [x['index'] for x in staged]==list(range(920)) and all(x['status']=='ADOPTED_LOCAL_VIEW' for x in staged),'all_provisional_views_before_final_read')
                            evidence.append(dict(kind='final_reobservation',staged_count=len(staged),staged_digest=digest(staged),native_provisional_digest=ticket.provisional.digest))
                            worker.armed.set()
                    session.before_observation=hook
                    operation=lambda:c.commit(ticket)
                with ThreadPoolExecutor(max_workers=1) as pool:
                    future=pool.submit(lambda:capture(operation))
                    need(worker.arrived.wait(20),'actual_read_request_not_received')
                    marker=read(d/'workers/1/request-boundary.json');request=(d/'workers/1/received-request.bin').read_bytes()
                    need(marker==dict(operation='immediate',request_sha256=h(request),request_bytes=len(request),transcript_tip=old_ready['transcript_tip'],received=True,response_not_started=True,authority=False),'actual_received_request_receipt')
                    need(json.loads(request)==dict(op='immediate',args=[list(keys)]) or json.loads(request)==dict(op='immediate',args=list(keys)),'exact_received_request_domain')
                    need(not future.done() and worker.process.is_alive() and worker.confirmed,'actual_inflight_request')
                    premature=capture(owner.recover_dead)
                    need(premature==['error','Held','HOLD:worker_death_unconfirmed'] and owner.worker is worker,'premature_recovery_refused')
                    need(os.getpgid(worker.process.pid)==worker.pgid==worker.process.pid and worker.pgid!=os.getpgrp(),'fixture_process_group')
                    os.killpg(worker.pgid,signal.SIGKILL);worker.process.join(10)
                    need(worker.process.exitcode==-signal.SIGKILL and not live_group(worker.pgid),'confirmed_abnormal_death')
                    denied=future.result(timeout=15)
                session.before_observation=None
                if name=='final_reobservation':del view.commit
                need(denied==['error','Missing','NO_DATA:worker_unavailable'] and c.snapshot()==before and paired_image(c.snapshot())==initial,'inflight_no_publication')
                need(log.checked()[0]==first_raw and not (d/'workers/1/stop.json').exists(),'old_transcript_and_no_false_stop_receipt')
                if ticket is not None:
                    need(c.commit(ticket)==('HOLD:foreign_or_consumed_native_ticket',(),None) and c.snapshot()==before,'old_native_ticket_consumed')
                write(d/'interruption.json',dict(case=name,source=initial,retained=paired_image(c.snapshot()),host_boundary=evidence,received=marker,actual_error=denied,premature_recovery=premature,exitcode=worker.process.exitcode,group_nonrunning=True,old_ticket_consumed=ticket is not None,staged_rows=staged,authority=False))
                death=owner.recover_dead()
                need(death==dict(incarnation=old_ready['incarnations'],reserved_tip=old_ready['transcript_tip'],term=old_ready['state']['term'],exitcode=-signal.SIGKILL,group_nonrunning=True,ready_observed=True) and owner.worker is None,'original_R46_recovery')
                need(capture(lambda:old_port.call('immediate',real))==['error','Missing','NO_DATA:worker_unavailable'],'dead_port_refused')
                # Explicit stopped configuration and original R46/R12 boot
                # reproduce the fixed next revoked scope byte for byte.
                owner.configure(ready[1]['state']['contexts'],ready[1]['state']['revoked'])
                new_port,new_ready=owner.start()
                need(new_ready==ready[1] and log.checked()[0]==next_raw,'original_forward_recovery')
                stale_bundle=capture(lambda:new_port.call('batch_read',old_bundle))
                need(stale_bundle==['error','Held','HOLD:stale_coordinator_evidence'],'old_read_bundle_refused')
                obs=c.transfer(new_port,new_ready,2,'exact')
                need(obs==fresh_observe and c.snapshot()==before,'explicit_rebind_no_publication')
                stale=[]
                if ticket is not None:
                    io=p13.payload_reads(view)
                    for i,proposal in ticket.view_ticket.proposals:
                        _,bd,row=requests[i];v,status=view.commit(before[1][i],bd,row,proposal,'exact',tuple(obs['revoked']))
                        need(v==before[1][i],'old_proposal_source')
                        stale.append(dict(index=i,status=status,state_sha256=digest(asdict(v)),authority=False))
                    need(stale==want['stale']['rows'] and p13.payload_reads(view)==io,'all_920_old_proposals_refused')
                status,fresh=c.prepare(2,'exact',computation(new_port,new_ready,fresh_observe))
                need(status=='PREPARED_LOCAL' and c.snapshot()==before and len(fresh.view_ticket.proposals)==580,'fresh_pair_prepared')
                status,rows,actual=c.commit(fresh);after=c.snapshot();expected_states,expected_rows=p13.expected_transition(image(before[1]),fresh_observe)
                need(status=='COMMITTED_LOCAL' and actual==fresh_observe and list(rows)==expected_rows==want['fresh']['rows'] and image(after[1])==expected_states and after[0].digest==stages[1]['final_state'],'fresh_recovery_publication')
                need(c.commit(fresh)==('HOLD:foreign_or_consumed_native_ticket',(),None),'fresh_ticket_once')
                need(owner.stop()==new_ready and log.checked()[0]==next_raw,'actual_recovered_stop')
                write(d/'recovery.json',dict(case=name,death=death,old_ready_sha256=digest(old_ready),new_ready_sha256=digest(new_ready),old_transcript_sha256=h(first_raw),new_transcript_sha256=h(next_raw),old_read_bundle_refusal=stale_bundle,old_proposals=stale,old_receipts=[] if ticket is None else [json.loads(x) for x in ticket.receipts],fresh_receipts=[json.loads(x) for x in fresh.receipts],fresh_observation=actual,fresh_rows=list(rows),fresh_state=paired_image(after),fresh_counts=dict(Counter(x['status'] for x in rows)),explicit_recovery=True,stopped=True,authority=False))
                outcomes.append(dict(case=name,actual_inflight_received=True,old_pair_unchanged=True,old_binding_checks=920,old_proposal_checks=len(stale),fresh_binding_checks=920,fresh_counts=dict(Counter(x['status'] for x in rows)),old_ticket_consumed=ticket is not None,explicit_recovery=True))
                print('PASS R15 actual in-flight death and explicit recovery',name,flush=True)
            finally:
                if owner.worker is not None:
                    p13.cleanup(owner.worker)
        stable();need(digest([e.graph,e.atlas,e.rows,e.words])==env_pin,'original_environment_unchanged')
    need({x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}==cat_before,'original_catalog_unchanged')
    need(len(outcomes)==2 and [x['old_proposal_checks'] for x in outcomes]==[0,920] and all(x['fresh_counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340} for x in outcomes),'recovery_domains')
    write(out/'probe-result.json',dict(status='SCOPED_R15_INFLIGHT_RECOVERY_PASS',cases=outcomes,actual_inflight_deaths=2,explicit_recoveries=2,old_binding_state_checks=1840,stale_proposal_checks=920,fresh_binding_checks=1840,staged_before_death=920,old_state_unchanged=True,original_archive_unchanged=True,actual_inflight_death_recovered_finite_fixture=True,host_crash_recovery_certified=False,external_atomicity_certified=False,global_revocation_certified=False,full_integration=False,authority=False,production_authority=False,execution_permission=False))
if __name__=='__main__':run(*sys.argv[1:])
