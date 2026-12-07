"""Actual six live scopes; independently reconstructed local view transitions."""
import json,os,signal,sys,tempfile
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from dataclasses import asdict
from pathlib import Path
from threading import Barrier,Lock
from runtime.kuuos_minimal_core_reassembly_v9_r11 import BoundFunctionalSession
from runtime.kuuos_minimal_core_reassembly_v9_r13 import ScopedViewTransaction
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,blob
from research.minimal_core.integration import recompute_c60_and_bound_views_v9_r4 as r4
from research.minimal_core.integration import recompute_c60_and_bound_views_v9_r4b as r4b
from research.minimal_core.integration import reassemble_bound_organization_v9_r11_r2_independent as r11
from research.minimal_core.memoryos import isolated_worker_v9_r12 as hw,indexed_worker as core,verify_selective as v1
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,read_members
from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm
from recovery_service import live_group
import lifecycle_common as lc

GROUPS=((0,1,5),(2,3,4))
TARGETS=((0,'coarse'),(2,'exact'),(5,'coarse'),(8,'exact'),(8,'exact'),(8,'exact'))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def digest(v):return h(seal(v))
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):
    with Path(p).open('xb') as f:f.write(seal(v)+b'\n')
def image(states):return [asdict(s) for s in states]
def payload_reads(view):return {m:view.model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}
def cleanup(w):
    if w.process.is_alive():
        if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
        else:w.process.kill()
        w.process.join(10)
    w.disconnect()

def expected_observation(o,i,root,mode):
    scan=o['scans'][i];refs=o['refs'];rev=o['ready'][i]['state']['revoked']
    accepted=[x for x in refs if not o['anc'][x['origin']]&set(rev)]
    held=[dict(x,reason='HOLD:revoked_dependency') for x in refs if o['anc'][x['origin']]&set(rev)]
    old=o['views'][root,mode]
    return dict(scope=scan['scope']['bundle'],contexts=scan['scope']['contexts'],revoked=rev,root=root,mode=mode,archive_readout_sha256=scan['readout_sha256'],archive_accepted=scan['archive_accepted'],synthetic_refusal_digest=scan['synthetic_refusal_digest'],synthetic_refusals=920,view_pin=old['view_pin'],view_accepted_indices=[x['index'] for x in accepted],view_held_indices=[x['index'] for x in held],view_accepted_digest=digest(accepted),view_held_digest=digest(held),payload_sha256=old['payload_sha256'] if accepted else None,payload_rows=93 if accepted else 0,reobserved=True,authority=False,execution_permission=False)
def initial(o):
    view=dict(root=0,mode='coarse',pin=o['views'][0,'coarse']['view_pin'])
    return [dict(index=x['index'],binding_sha256=x['binding_sha256'],record_sha256=x['record_sha256'],inner=dict(origin=x['origin'],view=view,revision=0,lineage=digest(['r32',x['origin']]))) for x in o['refs']]
def expected_transition(states,obs):
    # Primitive recurrence from original record identities and view pins;
    # never call the candidate transaction or original proposal kernel.
    accepted=set(obs['view_accepted_indices']);rev=obs['revoked'];mode=obs['mode']
    target=dict(root=obs['root'],mode=mode,pin=obs['view_pin'])
    out=[];rows=[]
    for i,s in enumerate(states):
        q=s['inner']
        if i not in accepted:n=s;status='HOLD:revoked_dependency'
        elif q['view']==target:n=s;status='NO_CHANGE'
        else:
            inner=dict(origin=q['origin'],view=target,revision=q['revision']+1,lineage=digest(dict(parent=q['lineage'],source=digest(q),target=target,context=mode,revocation_epoch=digest(sorted(rev)))))
            n=dict(s,inner=inner);status='ADOPTED_LOCAL_VIEW'
        rows.append(dict(index=i,source=digest(s),result=digest(n),status=status,revision=n['inner']['revision'],authority=False))
        out.append(n)
    return out,rows

def run(repo,catalog,pin,out):
    repo=Path(repo).resolve();out=Path(out)
    o=r11.oracle();ready=o['ready'];scans=o['scans'];ro=o['ro']
    raw,_=r11.r10.r6.derive(ro);lines=raw.splitlines()
    raws=[]
    for rd in ready[:5]:
        at=next(i for i,x in enumerate(lines) if h(x)==rd['transcript_tip'])
        raws.append(b''.join(x+b'\n' for x in lines[:at+1]))
    raws.append((MEM/'evidence/adaptive-v2/r52-replay/continuation.jsonl').read_bytes())
    b,p,pins,inv=v1.inputs();cat=r4.v1.STORE/'catalog';catpins=read(r11.R4/'catalog-inventory.json')
    before={x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}
    manifest=Path(catalog).read_bytes()
    allrows=[];reports=[];foreign=[];stale=None;transfer=None
    with tempfile.TemporaryDirectory(prefix='r13-bound-fixtures-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,p,pins,inv)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_member_pins')
        r21=MEM/'data/r21';r42=MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        grave=GraveArchive.load(r42);profile,_=grave.verify(repo,TIP);profile=profile['sha256']
        need(blob(Path(lc.__file__).read_bytes())=='2724d61bf605936d6fed48715a5c9215791dc265','original_lifecycle')
        _,_,_,g=r4.r2.modules(lc)
        # One original reconstruction before the threads start. The
        # restored member-reader patch has exited before any worker launch.
        with r4b.restored_member_scope(r23):e=r4.r32.build()
        need(e.graph==ro['graph'] and len(e.rows)==93,'original_graph_and_rows')
        bindings=r4.Bindings(e,g);requests=tuple((i,*bindings.entry(i)) for i in range(920))
        need([bindings.match(i,b,r) for i,b,r in requests]==o['refs'],'all_original_binding_identities')
        states0=initial(o);e_pin=digest([e.graph,e.atlas,e.rows,e.words])
        baseline=(core.serve,core.activate,core.CommonWorker,core.ti,r4.r32.read_members)
        def unchanged():need(all(a is b for a,b in zip(baseline,(core.serve,core.activate,core.CommonWorker,core.ti,r4.r32.read_members),strict=True)),'parent_modules_changed')
        for group in GROUPS:
            workers={};lock=Lock();barrier=Barrier(3)
            def launch(i):
                d=out/'workers'/str(i+1);d.mkdir(parents=True,exist_ok=False)
                barrier.wait(timeout=30)
                w=hw.CommonWorker(inputs,raws[i],ready[i]['transcript_tip'],'direct','indexed',d)
                with lock:workers[i]=w
            try:
                with ThreadPoolExecutor(max_workers=3) as pool:
                    for q in [pool.submit(launch,i) for i in group]:q.result()
                need(len({w.process.pid for w in workers.values()})==3,'distinct_worker_processes')
                for i in group:
                    need(confirm(workers[i],domain,profile,raws[i],ready[i]['transcript_tip'],'direct')==ready[i],'original_ready')
                need(all(w.process.is_alive() for w in workers.values()),'simultaneous_workers')
                sessions={i:BoundFunctionalSession(repo,manifest,pin,budget=16384) for i in group}
                views={i:r4.BoundViews(r4.compact.Model(e,cat,r4.v1.receipt()['files']['catalog/index.json'],catpins),bindings) for i in group}
                tx={i:ScopedViewTransaction(sessions[i],views[i],requests,workers[i].read,ready[i]) for i in group}
                need(len({id(v.model) for v in views.values()})==3 and len({id(s) for s in sessions.values()})==3,'distinct_host_state')
                for i in group:need(image(tx[i].snapshot())==states0,'initial_binding_state')
                io0={i:payload_reads(views[i]) for i in group}
                barrier=Barrier(3)
                def prepare(i):
                    barrier.wait(timeout=60)
                    return tx[i].prepare(*TARGETS[i])
                with ThreadPoolExecutor(max_workers=3) as pool:
                    futures={i:pool.submit(prepare,i) for i in group};tickets={i:futures[i].result() for i in group}
                for i in group:
                    j=group[(group.index(i)+1)%3];s=tx[i].snapshot()
                    need(tx[i].commit(tickets[j])==('HOLD:foreign_or_consumed_ticket',(),None) and tx[i].snapshot()==s,'cross_context_ticket_refusal')
                    foreign.append(dict(target=i+1,source=j+1,status='HOLD:foreign_or_consumed_ticket',state_unchanged=True,authority=False))
                barrier=Barrier(3)
                def commit(i):
                    barrier.wait(timeout=60);return tx[i].commit(tickets[i])
                with ThreadPoolExecutor(max_workers=3) as pool:
                    futures={i:pool.submit(commit,i) for i in group};results={i:futures[i].result() for i in group}
                for i in group:
                    root,mode=TARGETS[i];status,rows,obs=results[i];expected=expected_observation(o,i,root,mode)
                    after,want=expected_transition(states0,expected)
                    need(status=='COMMITTED_LOCAL' and obs==expected and list(rows)==want and image(tx[i].snapshot())==after,'all_local_transitions:'+str(i+1))
                    need(tx[i].commit(tickets[i])==('HOLD:foreign_or_consumed_ticket',(),None),'consumed_ticket')
                    if i==5:need(payload_reads(views[i])==io0[i],'empty_scope_no_payload')
                    allrows.append(dict(stage=i+1,rows=list(rows),authority=False))
                    reports.append(dict(stage=i+1,observation=obs,counts=dict(Counter(x['status'] for x in rows)),final_states_sha256=digest(after),consumed_ticket_refused=True,empty_scope_no_payload=(i==5),authority=False))
                if group==GROUPS[0]:
                    # Prepare all 920 in the unrestricted live scope, then
                    # explicitly rebind that host transaction to the already
                    # observed forward worker whose policy revokes 340.
                    a=tx[0];old=a.snapshot();t=a.prepare(2,'exact')
                    need(len(t.proposals)==920,'all_old_prepared')
                    newobs=a.transfer(workers[1].read,ready[1],2,'exact')
                    need(newobs==expected_observation(o,1,2,'exact'),'actual_forward_scope')
                    need(a.commit(t)==('HOLD:scope_generation_changed',(),None) and a.snapshot()==old,'old_ticket_hold')
                    rev=tuple(newobs['revoked']);eligible=set(newobs['view_accepted_indices']);io=payload_reads(views[0])
                    rr=[]
                    for i,p in t.proposals:
                        _,b0,r0=requests[i];v,status=views[0].commit(old[i],b0,r0,p,'exact',rev)
                        want='HOLD:revocation_epoch_changed' if i in eligible else 'HOLD:revoked_dependency'
                        need(v==old[i] and status==want,'actual_old_proposal_guard')
                        rr.append(dict(index=i,status=status,state_sha256=digest(asdict(v)),authority=False))
                    need(payload_reads(views[0])==io,'stale_proposals_no_payload')
                    stale=dict(old_ticket_status='HOLD:scope_generation_changed',rows=rr,counts=dict(Counter(x['status'] for x in rr)),source_unchanged=True,no_payload_read=True,authority=False)
                    need(stale['counts']=={'HOLD:revocation_epoch_changed':580,'HOLD:revoked_dependency':340},'stale_partition')
                    # Fresh proposal in the new observed scope is not an
                    # old-ticket retry. Other host-local states stay intact.
                    other=tx[1].snapshot();fresh=a.prepare(2,'exact')
                    status,rows,obs=a.commit(fresh);after,want=expected_transition(image(old),newobs)
                    need(status=='COMMITTED_LOCAL' and obs==newobs and list(rows)==want and image(a.snapshot())==after and tx[1].snapshot()==other,'fresh_forward_adoption')
                    transfer=dict(observation=obs,rows=list(rows),counts=dict(Counter(x['status'] for x in rows)),other_state_unchanged=True,authority=False)
                    need(transfer['counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340},'fresh_forward_partition')
                    # Historical fixture worker remains live: no assertion
                    # that transfer globally revoked its read scope.
                    need(workers[0].process.is_alive(),'old_fixture_still_live')
                    write(out/'stale-proposals.json',stale);write(out/'fresh-transfer.json',transfer)
                for i in group:
                    w=workers[i]
                    need(w.admin.request('status',[])==ready[i],'original_worker_status')
                    need(w.stop()==ready[i] and not live_group(w.pgid),'worker_stop')
                unchanged()
                print('PASS R13 live local contexts',tuple(i+1 for i in group),flush=True)
            finally:
                for w in workers.values():
                    if w.process.is_alive():cleanup(w)
                    else:w.disconnect()
        need(digest([e.graph,e.atlas,e.rows,e.words])==e_pin,'original_comparison_environment_unchanged')
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_archive_unchanged')
    need({x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}==before,'original_catalog_unchanged')
    allrows.sort(key=lambda x:x['stage']);reports.sort(key=lambda x:x['stage']);foreign.sort(key=lambda x:x['target'])
    counts=dict(Counter(x['status'] for a in allrows for x in a['rows']))
    need(len(allrows)==len(reports)==len(foreign)==6 and counts=={'ADOPTED_LOCAL_VIEW':2320,'NO_CHANGE':920,'HOLD:revoked_dependency':2280},'all_5520_local_transitions')
    need(stale is not None and transfer is not None,'transfer_evidence')
    write(out/'local-transitions.json',allrows);write(out/'scope-reports.json',reports);write(out/'foreign-tickets.json',foreign)
    write(out/'probe-result.json',dict(status='SCOPED_R13_LOCAL_ADOPTION_PASS',workers=6,peak_live_workers=3,distinct_context_states=True,local_binding_checks=5520,counts=counts,foreign_ticket_refusals=6,consumed_ticket_refusals=6,old_ticket_refusals=1,stale_proposal_checks=920,stale_counts=stale['counts'],fresh_transfer_checks=920,fresh_transfer_counts=transfer['counts'],empty_scope_no_payload=True,original_archive_unchanged=True,global_revocation_certified=False,parallel_native_cycle_certified=False,external_atomicity_certified=False,full_integration=False,authority=False,production_authority=False,execution_permission=False))
if __name__=='__main__':run(*sys.argv[1:])
