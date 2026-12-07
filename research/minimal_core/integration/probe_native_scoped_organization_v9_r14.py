"""R14 finite parallel R31-adapted native cycles coupled to R13 commits.

Reconstruct the R11 predecessor states and gates first, then run the
unchanged native functions with actual simultaneous worker observations.
The six local states are separate; no global policy or external write.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,sys,tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict,replace
from pathlib import Path
from threading import Barrier,Lock
from types import SimpleNamespace
from runtime.kuuos_minimal_core_reassembly_v9_r14 import NativeScopedCoordinator
from runtime import kuuos_self_organization_cycle_v0_78 as so
from runtime import kuuos_self_organization_types_v0_78 as st
from runtime import kuuos_self_organization_supervisor_v0_78 as sup
from research.minimal_core.integration import probe_scoped_adoption_v9_r13 as p13
from research.minimal_core.integration import reassemble_scoped_adoption_v9_r13_independent as r13
from research.minimal_core.integration import reassemble_bound_organization_v9_r11_r2_independent as r11
from research.minimal_core.memoryos.inputs import h as hash_bytes
from research.minimal_core.memoryos.inputs import read_members

r4=p13.r4;hw=p13.hw;core=p13.core;v1=p13.v1
need=p13.need;digest=p13.digest;read=p13.read;write=p13.write;image=p13.image
seal=p13.seal;blob=p13.blob;h=p13.h
TARGETS=p13.TARGETS;GROUPS=p13.GROUPS
NAMES=('coarse','activate_exact','return_coarse','reactivate_exact','transferred_exact','empty_scope')
PROTECTED=dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.)

def run(repo,catalog,pin,out):
    repo=Path(repo).resolve();out=Path(out)
    for m,oid in ((so,'143209ae860586c251a05681093d23886ae9a005'),(st,'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678'),(sup,'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b')):
        need(blob(Path(m.__file__).read_bytes())==oid,'original_native_source')
    o=r11.oracle();want13=r13.expected();ready=o['ready'];ro=o['ro']
    need(want13['ready']==ready and want13['scans']==o['scans'],'common_original_scopes')
    oldstages=read(r11.PRE/'stages.json');oldnative=read(r11.PRE/'native-cycles.json')
    oldgates=read(r11.PRE/'gate-observations.json');oldjoint=read(r11.PRE/'joint-observations.json')
    need(len(oldstages)==6 and len(oldgates)==37 and len(oldjoint)==6 and oldnative['original_cycles']==o['cycles'],'R11_original_inventory')
    need(oldnative['protected']==PROTECTED,'original_protected_coordinates')
    raw,_=r11.r10.r6.derive(ro);lines=raw.splitlines();raws=[]
    for rd in ready[:5]:
        at=next(i for i,x in enumerate(lines) if h(x)==rd['transcript_tip'])
        raws.append(b''.join(x+b'\n' for x in lines[:at+1]))
    raws.append((p13.MEM/'evidence/adaptive-v2/r52-replay/continuation.jsonl').read_bytes())
    b,p,pins,inv=v1.inputs();cat=r4.v1.STORE/'catalog';catpins=read(r11.R4/'catalog-inventory.json')
    cat_before={x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}
    manifest=Path(catalog).read_bytes();allrows=[];reports=[];gates={};joint={};rollback=None;transfer=None
    foreign=0;consumed=0
    with tempfile.TemporaryDirectory(prefix='r14-native-fixtures-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,p,pins,inv)
        def stable():
            for name,expected in r4.r32.PINS.items():
                need(hash_bytes((r4.r32.BASE/name).read_bytes())==expected,'R32_input_pin:'+name)
            need({k:h(v) for k,v in read_members(r23).items()}==pins,'R23_original_member_pins')
        stable()
        r21=p13.MEM/'data/r21';r42=p13.MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=p13.AuthenticatedArchive(repo,r21,r23);domain=p13.domain_for(auth.archive)
        grave=p13.GraveArchive.load(r42);profile,_=grave.verify(repo,p13.TIP);profile=profile['sha256']
        need(blob(Path(p13.lc.__file__).read_bytes())=='2724d61bf605936d6fed48715a5c9215791dc265','original_lifecycle')
        _,_,_,g=r4.r2.modules(p13.lc)
        with p13.r4b.restored_member_scope(r23):e=r4.r32.build()
        need(e.graph==ro['graph'] and len(e.rows)==93,'original_comparison_environment')
        e_pin=digest([e.graph,e.atlas,e.rows,e.words]);bindings=r4.Bindings(e,g)
        requests=tuple((i,*bindings.entry(i)) for i in range(920))
        need([bindings.match(i,b,r) for i,b,r in requests]==o['refs'],'all_original_binding_identities')
        native=r4.r32.extract('r31_local/r31_self_organizing_memory.py',{'SENSORS','COARSE','MODES','PROTECTED','support','initial','context','POLICY','cycle','run_stage'},dict(st=st,so=so,sup=sup,H=h,canon=seal,need=need,replace=replace,Counter=Counter))
        targets={'coarse':('abelian','trace'),'exact':('word',)}
        cost={s:len(seal([v[s] for v in e.rows.values()])) for s in native.SENSORS}
        def environment(gate):
            return SimpleNamespace(rows=e.rows,protected=dict(PROTECTED),cost=dict(cost),stable=stable,gate=gate)
        def gate_value(state,mode,allowed):
            need(all(state.values[k]==v for k,v in PROTECTED.items()),'protected_native_coordinates')
            support=native.support(state);table,witness=e.r1.table_for(e.rows,support,mode)
            if table is None:return dict(ok=False,witness=witness),False
            if not allowed:return dict(ok=False,witness=dict(reason='NO_DATA:no_eligible_binding')),True
            return dict(ok=True,readout_count=93,classes=len(table),support=list(support),mode=mode),True
        # Derive the actual immutable stage source states by re-running the
        # original native adapter on the original finite support relation.
        sources=[];ends=[];state=native.initial(native.COARSE,PROTECTED)
        for i,(root,mode) in enumerate(TARGETS):
            sources.append(state)
            allow=bool(p13.expected_observation(o,i,root,mode)['view_accepted_indices'])
            env=environment(lambda s,m,a=allow:gate_value(s,m,a)[0])
            state,rs=native.run_stage(env,state,mode,targets[mode],NAMES[i])
            need(state.digest==oldstages[i]['final_state'] and sources[-1].digest==oldstages[i]['source_state'] and json.loads(seal(rs))==oldstages[i]['native_cycles'],'R11_prefix_reconstruction:'+str(i+1))
            ends.append(state)
        states0=p13.initial(o)
        baseline=(core.serve,core.activate,core.CommonWorker,core.ti,r4.r32.read_members)
        def unchanged():
            need(all(a is b for a,b in zip(baseline,(core.serve,core.activate,core.CommonWorker,core.ti,r4.r32.read_members),strict=True)),'parent_modules_changed')
        for group in GROUPS:
            workers={};lock=Lock();barrier=Barrier(3)
            def launch(i):
                d=out/'workers'/str(i+1);d.mkdir(parents=True,exist_ok=False);barrier.wait(timeout=60)
                w=hw.CommonWorker(inputs,raws[i],ready[i]['transcript_tip'],'direct','indexed',d)
                with lock:workers[i]=w
            try:
                with ThreadPoolExecutor(max_workers=3) as pool:
                    for q in [pool.submit(launch,i) for i in group]:q.result()
                need(len({w.process.pid for w in workers.values()})==3,'distinct_worker_processes')
                for i in group:
                    need(p13.confirm(workers[i],domain,profile,raws[i],ready[i]['transcript_tip'],'direct')==ready[i],'original_worker_ready')
                need(all(w.process.is_alive() for w in workers.values()),'three_live_workers')
                sessions={i:p13.BoundFunctionalSession(repo,manifest,pin,budget=16384) for i in group}
                def make_view():
                    return r4.BoundViews(r4.compact.Model(e,cat,r4.v1.receipt()['files']['catalog/index.json'],catpins),bindings)
                views={i:make_view() for i in group}
                tx={i:p13.ScopedViewTransaction(sessions[i],views[i],requests,workers[i].read,ready[i]) for i in group}
                coords={i:NativeScopedCoordinator(sources[i],tx[i]) for i in group}
                need(len({id(v.model) for v in views.values()})==len({id(s) for s in sessions.values()})==len({id(c) for c in coords.values()})==3,'separate_native_and_view_contexts')
                for i in group:
                    ns,vs=coords[i].snapshot()
                    need(ns==sources[i] and image(vs)==states0,'source_state_identity')
                io0={i:p13.payload_reads(views[i]) for i in group}
                # Gate and its recorder are local to each computation. The
                # original module functions and shared pinned inputs are
                # never patched while any of these workers is active.
                def computation(owner,scope_idx,root,mode,name,stage,logs,observed,*,rollback_case=False,session=None,view=None):
                    s=sessions[owner] if session is None else session
                    v=views[owner] if view is None else view
                    def observe(actual_mode):
                        x=s.observe_bound(workers[scope_idx].read,ready[scope_idx],v,requests,root,actual_mode)
                        need(x==p13.expected_observation(o,scope_idx,root,actual_mode),'fresh_original_scope')
                        return x
                    def compute(source):
                        first=observe(mode)
                        def gate(state,actual_mode):
                            support=native.support(state);table,witness=e.r1.table_for(e.rows,support,actual_mode)
                            joint_id=None
                            need(all(state.values[k]==v for k,v in PROTECTED.items()),'protected_native_values')
                            if table is None:value=dict(ok=False,witness=witness)
                            else:
                                actual=observe(actual_mode);joint_id=digest(actual)
                                need(observed.get(joint_id,actual)==actual,'observation_identity')
                                observed[joint_id]=actual
                                value=gate_value(state,actual_mode,bool(actual['view_accepted_indices']))[0]
                            logs.append(dict(stage=stage,state=state.digest,support=list(support),mode=actual_mode,gate=value,joint_observation=joint_id,authority=False))
                            return value
                        env=environment(gate)
                        if rollback_case:
                            after,rec=native.cycle(env,source,mode,targets[mode],name,reobserve_mode='exact');rs=[rec]
                        else:after,rs=native.run_stage(env,source,mode,targets[mode],name)
                        last=observe(mode);need(first==last,'native_scope_reobserved')
                        return after,rs,last
                    return compute
                records={i:[] for i in group};observations={i:{} for i in group};barrier=Barrier(3)
                def prepare(i):
                    root,mode=TARGETS[i];barrier.wait(timeout=120)
                    return coords[i].prepare(root,mode,computation(i,i,root,mode,NAMES[i],i+1,records[i],observations[i]))
                with ThreadPoolExecutor(max_workers=3) as pool:
                    fs={i:pool.submit(prepare,i) for i in group};prepared={i:fs[i].result() for i in group}
                tickets={}
                for i in group:
                    status,t=prepared[i];need(status=='PREPARED_LOCAL' and t is not None,'prepared_native')
                    need(coords[i].snapshot()[0]==sources[i] and image(coords[i].snapshot()[1])==states0,'provisional_native_not_published')
                    need([json.loads(x) for x in t.receipts]==oldstages[i]['native_cycles'] and t.provisional==ends[i],'parallel_native_receipts')
                    tickets[i]=t
                for i in group:
                    j=group[(group.index(i)+1)%3];before=coords[i].snapshot()
                    need(coords[i].commit(tickets[j])==('HOLD:foreign_or_consumed_native_ticket',(),None) and coords[i].snapshot()==before,'foreign_native_ticket')
                    foreign+=1
                barrier=Barrier(3)
                def commit(i):
                    barrier.wait(timeout=120);return coords[i].commit(tickets[i])
                with ThreadPoolExecutor(max_workers=3) as pool:
                    fs={i:pool.submit(commit,i) for i in group};results={i:fs[i].result() for i in group}
                for i in group:
                    root,mode=TARGETS[i];status,rows,obs=results[i];ns,vs=coords[i].snapshot()
                    want=want13['reports'][i];after,expected_rows=p13.expected_transition(states0,want['observation'])
                    need(status=='COMMITTED_LOCAL' and obs==want['observation'] and list(rows)==expected_rows==want13['transitions'][i]['rows'] and ns==ends[i] and image(vs)==after,'paired_local_publication')
                    before=coords[i].snapshot()
                    need(coords[i].commit(tickets[i])==('HOLD:foreign_or_consumed_native_ticket',(),None) and coords[i].snapshot()==before,'consumed_native_ticket')
                    consumed+=1
                    if i==5:need(p13.payload_reads(views[i])==io0[i] and ns==sources[i] and all(x['status']=='HOLD:revoked_dependency' for x in rows),'empty_scope_no_native_or_view_adoption')
                    allrows.append(dict(stage=i+1,rows=list(rows),authority=False))
                    reports.append(dict(stage=i+1,root=root,mode=mode,source_state=sources[i].digest,final_state=ns.digest,native_cycles=[json.loads(x) for x in tickets[i].receipts],joint_observation=digest(obs),view_final_sha256=digest(image(vs)),counts=dict(Counter(x['status'] for x in rows)),consumed_ticket_refused=True,authority=False))
                if group==GROUPS[0]:
                    # Original R11 rollback, also refuse the paired view
                    # transaction rather than publishing a numerical preference.
                    s=p13.BoundFunctionalSession(repo,manifest,pin,budget=16384);v=make_view()
                    t=p13.ScopedViewTransaction(s,v,requests,workers[0].read,ready[0])
                    mixed=native.initial((*targets['coarse'],'word'),PROTECTED)
                    c=NativeScopedCoordinator(mixed,t);old=c.snapshot()
                    fn=computation(0,0,0,'coarse','changed_context',1,records[0],observations[0],rollback_case=True,session=s,view=v)
                    captured=[]
                    def capture(source):
                        after,rs,obs=fn(source);captured.extend(json.loads(seal(rs)));return after,rs,obs
                    need(c.prepare(0,'coarse',capture)==('HOLD:native_rollback',None) and c.snapshot()==old,'native_and_view_rollback')
                    need(captured==[oldnative['rollback']],'original_rollback_receipt')
                    rollback=dict(receipt=captured[0],status='HOLD:native_rollback',native_source_unchanged=True,view_source_unchanged=True,authority=False)
                    # Old exact native result is numerically identical to
                    # the fresh result, but its associated view ticket has
                    # lost the observed scope generation after rebind.
                    a=coords[0];old=a.snapshot();oldlogs=[];oldobs={}
                    status,stale=a.prepare(2,'exact',computation(0,0,2,'exact','activate_exact',2,oldlogs,oldobs))
                    need(status=='PREPARED_LOCAL' and stale.provisional==ends[1] and len(stale.view_ticket.proposals)==920 and a.snapshot()==old,'old_native_prepared')
                    next_obs=a.transfer(workers[1].read,ready[1],2,'exact')
                    need(next_obs==want13['reports'][1]['observation'],'actual_forward_scope')
                    need(a.commit(stale)==('HOLD:scope_generation_changed',(),None) and a.snapshot()==old,'stale_pair_no_publication')
                    eligible=set(next_obs['view_accepted_indices']);rev=tuple(next_obs['revoked']);io=p13.payload_reads(views[0]);rr=[]
                    for i,proposal in stale.view_ticket.proposals:
                        _,bd,row=requests[i];old_view=old[1][i]
                        new,reason=views[0].commit(old_view,bd,row,proposal,'exact',rev)
                        need(new==old_view,'stale_bound_state')
                        rr.append(dict(index=i,status=reason,state_sha256=digest(asdict(new)),authority=False))
                    need(rr==want13['stale']['rows'] and p13.payload_reads(views[0])==io,'all_920_old_proposals_no_payload')
                    other=coords[1].snapshot();freshlogs=[];freshobs={}
                    status,fresh=a.prepare(2,'exact',computation(0,1,2,'exact','activate_exact',2,freshlogs,freshobs))
                    need(status=='PREPARED_LOCAL' and a.snapshot()==old and fresh.receipts==stale.receipts and fresh.provisional==stale.provisional and fresh.view_ticket.observation!=stale.view_ticket.observation,'fresh_native_same_preference_distinct_scope')
                    status,rows,obs=a.commit(fresh);ns,vs=a.snapshot();after,want=p13.expected_transition(image(old[1]),next_obs)
                    need(status=='COMMITTED_LOCAL' and obs==next_obs and list(rows)==want==want13['fresh']['rows'] and ns==ends[1] and image(vs)==after and coords[1].snapshot()==other,'fresh_native_pair_and_other_scope')
                    need(workers[0].process.is_alive(),'old_fixture_still_live')
                    transfer=dict(old_receipts=[json.loads(x) for x in stale.receipts],fresh_receipts=[json.loads(x) for x in fresh.receipts],old_observations=oldobs,fresh_observations=freshobs,old_gates=oldlogs,fresh_gates=freshlogs,old_ticket_status='HOLD:scope_generation_changed',old_source_unchanged=True,old_proposal_rows=rr,old_proposal_counts=dict(Counter(x['status'] for x in rr)),no_old_payload_read=True,fresh_rows=list(rows),fresh_counts=dict(Counter(x['status'] for x in rows)),fresh_native_final=ns.digest,other_state_unchanged=True,old_fixture_still_live=True,authority=False)
                for i in group:
                    gates[i]=records[i]
                    for oid,obs in observations[i].items():
                        need(joint.get(oid,obs)==obs,'joint_digest_identity');joint[oid]=obs
                    w=workers[i]
                    need(w.admin.request('status',[])==ready[i],'original_worker_status')
                    need(w.stop()==ready[i] and not p13.live_group(w.pgid),'worker_stop')
                unchanged();print('PASS R14 three live native-view contexts',tuple(i+1 for i in group),flush=True)
            finally:
                for w in workers.values():
                    if w.process.is_alive():p13.cleanup(w)
                    else:w.disconnect()
        stable();need(digest([e.graph,e.atlas,e.rows,e.words])==e_pin,'original_environment_unchanged')
    need({x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}==cat_before,'original_catalog_unchanged')
    reports.sort(key=lambda x:x['stage']);allrows.sort(key=lambda x:x['stage'])
    allgates=[x for i in range(6) for x in gates[i]]
    need(allgates==oldgates and joint==oldjoint and len(allgates)==37,'all_original_live_gates')
    need(allrows==want13['transitions'],'all_R13_local_transition_rows')
    need(len(reports)==6 and sum(len(x['native_cycles']) for x in reports)==13 and rollback is not None and transfer is not None,'original_native_receipt_domain')
    need(foreign==consumed==6,'ticket_refusal_domain')
    write(out/'native-stages.json',reports);write(out/'gate-observations.json',allgates);write(out/'joint-observations.json',joint)
    write(out/'rollback.json',rollback);write(out/'local-transitions.json',allrows);write(out/'native-transfer.json',transfer)
    write(out/'probe-result.json',dict(status='SCOPED_R14_PARALLEL_NATIVE_VIEW_PASS',workers=6,peak_live_workers=3,original_native_cycles=11,additional_native_cycles=2,rollback_receipts=1,original_gate_observations=37,original_joint_observations=6,local_binding_checks=5520,counts=want13['probe']['counts'],stale_native_ticket_refusals=1,stale_proposal_checks=920,stale_counts=transfer['old_proposal_counts'],fresh_transfer_checks=920,fresh_transfer_counts=transfer['fresh_counts'],extra_transfer_native_receipts=6,foreign_native_ticket_refusals=foreign,consumed_native_ticket_refusals=consumed,empty_scope_no_payload=True,parallel_native_cycle_finite_fixture=True,original_archive_unchanged=True,external_atomicity_certified=False,global_revocation_certified=False,full_integration=False,authority=False,production_authority=False,execution_permission=False))
if __name__=='__main__':run(*sys.argv[1:])
