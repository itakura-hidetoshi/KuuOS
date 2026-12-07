"""V7 derivative: same R52 semantic oracle, recovery and v5 output; verify truthful dormant planning metadata."""
import json,os,signal,sqlite3,sys,tempfile,time
from pathlib import Path
from .inputs import HERE,CORE,h,seal,blob,need
from . import verify_selective as v1,dependency_residency as dep,hierarchical_worker as cw,trace_index as ti,cost_residency as cost
from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP,certified_inputs,MODES,confirm
from recovery_service import RecoveryLog,live_group
from test_scoped_selector import probe

def raw(o):return seal(o)+b'\n'
def load(p):return json.loads(Path(p).read_bytes())
def capture(fn):
    try:return ('value',fn())
    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:return ('error',type(ex).__name__,str(ex))
def deny(fn,why):
    v=capture(fn);need(v[0]=='error' and why in v[-1],'wrong_refusal:'+why+':'+str(v[:2]))
def dispose(w):
    if w.process.is_alive():
        if w.confirmed and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
        else:w.process.kill()
        w.process.join(10)
    w.disconnect()

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    b,pin,pins,inv=v1.inputs();keys=tuple(sorted(inv));repo=HERE.parents[2]
    old_evidence=HERE/'evidence/adaptive-v2'
    need(blob(old_evidence/'receipt.json')=='10574520319642166964716aa1c81d6d3a586f34','v2_receipt')
    oldpins=load(old_evidence/'receipt.json')['files']
    need(all(h((old_evidence/k).read_bytes())==v for k,v in oldpins.items()),'v2_evidence')
    diagnostics=out/'workers';diagnostics.mkdir()
    comparison=[];audits={};recovery={}
    with tempfile.TemporaryDirectory(prefix='adaptive-v3-') as t:
        t=Path(t);r23=v1.make_directory(t/'r23',b,pin,pins,inv)
        r21=HERE/'data/r21';r42=HERE/'data/r42/normal-archive';r51=HERE/'data/r51/normal-replay'
        inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        data,last=certified_inputs(repo,r51,domain,profile)
        transcript=data['continuation.jsonl'];tip=last['transcript_tip'];lines=transcript.splitlines()
        old_comparisons=load(old_evidence/'r52-replay/comparisons.json')
        log=RecoveryLog(t/'prepare.jsonl',domain,profile,transcript,tip)
        next_raw=transcript+log.prepare('boot',dict(incarnation=19)).suffix
        def scan(port,ready):
            v=port.call('immediate',keys);q=ready['state']
            blocked=a.codec.affected(a.graph(),q['revoked'])
            expected=tuple(k for k in keys if a.binding(k).origin not in blocked and q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
            need(tuple(k for k,_ in v[2])==expected and len(v[1])==len(keys)-len(expected) and not v[3],'oracle_partition')
            need(all(x==a.restore(k) for k,x in v[2]) and all(not e.authority for _,e in v[0].entries),'bound_root')
            return v
        def exercise(w,ready,extra):
            v=scan(w.read,ready)
            bundle,refused=w.read.call('batch_validate',tuple(reversed(keys)))
            got=w.read.call('batch_read',bundle)
            need(dict(got[0])==dict(v[2]) and not got[1],'batch_scalar_scope')
            responses=[]
            for k in (keys[0],keys[-1],'pair/0/1'):
                e=capture(lambda k=k:w.read.call('scalar_validate',k))
                if e[0]=='value':r=capture(lambda k=k,e=e:w.read.call('scalar_read',k,e[1]))
                else:r=None
                responses.append((e,r))
            deny(lambda:w.read.call('batch_validate',(keys[0],keys[0])),'duplicate_root_key')
            deny(lambda:w.admin.request('configure',{}),'stopped_policy_only')
            deny(lambda:w.admin.request('mode',['direct']),'stopped_policy_only')
            deny(lambda:w.read._channel.raw(b'{"op":"immediate", "args":[]}'),'wire_canonical')
            need(w.admin.request('status',[])==ready,'status')
            if extra:
                # Original R42/R43 finite probe suite via the same wire port.
                probes=probe(w.read.call,keys,a)
            else:probes=None
            need(scan(w.read,ready)==v,'reobservation')
            return (v,bundle,refused,got,responses,probes)
        def pair(n,mode,trans,old,extra=False):
            top=h(trans.splitlines()[-1]);d=diagnostics/f'{n}-{mode}';d.mkdir()
            oldw=cw.r52.CommonWorker(inputs,trans,top,mode)
            w=None
            try:
                x=confirm(oldw,domain,profile,trans,top,mode)
                v=exercise(oldw,x,extra)
                need(oldw.stop()==x and not live_group(oldw.pgid),'legacy_stop')
                w=cw.CommonWorker(inputs,trans,top,mode,'indexed',d)
                y=confirm(w,domain,profile,trans,top,mode)
                need(x==y and exercise(w,y,extra)==v,'actual_worker_equivalence')
                need(y['counts']==old['counts'][mode] and y['state']['term']==old['term'] and y['state']['checkpoint']==old['checkpoint'],'historical_comparison')
                need(w.stop()==y and not live_group(w.pgid),'adaptive_stop')
                first=load(d/'boot.json');final=load(d/'stop.json')
                admitted=tuple(k for k,_ in v[0][2]);sel=first['selection']
                need(first['ready_sha256']==final['ready_sha256']==h(seal(x)) and sel['legacy_archive_collected'] and tuple(sel['accepted'])==admitted and sel['cache_authority'] is False,'actual_adoption')
                need(final['stats']['resident_bytes']<=sel['choice']['budget'] and final['authority'] is False,'resident_bound')
                plan=sel['planning'];need(plan['method']==('pinned_trace_index' if admitted else 'empty_scope_dormant') and plan['actual_training_root_restores']==0 and plan['modeled_training_requests']==3*len(admitted),'indexed_plan_binding')
                need(plan['index_bytes']==(2261 if admitted else 0) and plan['route'] in ('atlas_reuse','indexed_fresh','empty_dormant'),'hierarchy_plan_binding')
                if not admitted:need(final['stats']['resident_bytes']==0 and final['read_work']['root_requests']==0,'empty_activity')
                comparison.append(dict(incarnation=n,mode=mode,allowed=len(admitted),refused=len(v[0][1]),choice=sel['choice']['policy'],budget=sel['choice']['budget'],resident_bytes=final['stats']['resident_bytes'],read_work=final['read_work'],legacy_archive_collected=True,actual_worker_equivalence=True))
                if str(n) not in audits:
                    audits[str(n)]=dep.evaluate(b,pin,inv,admitted)
                    need(cost.plan(ti.open_index(b,pin,inv),admitted)==sel['choice'],'observed_cost_plan')
                    audits[str(n)]['cost_choice']=sel['choice']
            finally:
                if oldw.process.is_alive():dispose(oldw)
                if w is not None and w.process.is_alive():dispose(w)
        for prefix,n in ((2,1),(5,3),(7,4),(9,5),(26,19)):
            trans=next_raw if n==19 else b''.join(x+b'\n' for x in lines[:prefix])
            old=next(x for x in old_comparisons if x['incarnation']==n)
            # Every boot algorithm at genesis; all later recorded scopes
            # through direct mode. Eight actual old/new process pairs.
            for mode in MODES if n==1 else ('direct',):
                pair(n,mode,trans,old,extra=(n==1 and mode=='direct'))
        need(len(comparison)==8 and [len(audits[str(n)]['choice']['audit']) for n in (1,3,4,5,19)]==[10,10,10,10,0],'coverage')
        # Retain common successor's legacy mode as a differential control.
        d=diagnostics/'legacy-control';d.mkdir()
        trans=b''.join(x+b'\n' for x in lines[:2]);top=h(trans.splitlines()[-1])
        oldw=cw.r52.CommonWorker(inputs,trans,top,'direct')
        w=None
        try:
            x=confirm(oldw,domain,profile,trans,top,'direct');v=scan(oldw.read,x)
            need(oldw.stop()==x,'control_old_stop')
            w=cw.CommonWorker(inputs,trans,top,'direct','legacy',d)
            y=confirm(w,domain,profile,trans,top,'direct')
            need(x==y and scan(w.read,y)==v and w.stop()==y,'successor_legacy_equivalence')
            need(load(d/'boot.json')['selection'] is None and load(d/'stop.json')['stats'] is None,'legacy_no_adoption')
        finally:
            if oldw.process.is_alive():dispose(oldw)
            if w is not None and w.process.is_alive():dispose(w)
        # Actual R46 recovery inside the new R52 successor: same stopped
        # transcript, reservation and old-term refusals as certified R52.
        owner=cw.CommonOwner(inputs,RecoveryLog(t/'next.jsonl',domain,profile,transcript,tip),'direct',diagnostics/'recovery')
        owner.last=last;read,ready=owner.start()
        try:
            old_bundle=scan(read,ready)[0]
            need(owner.log.path.read_bytes()==next_raw and ready['incarnations']==19,'reserve19')
            deny(owner.start,'worker_still_selected')
            deny(owner.recover_dead,'worker_death_unconfirmed')
            w=owner.worker
            need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp(),'owned_fixture')
            os.killpg(w.pgid,signal.SIGKILL);w.process.join(10)
            for _ in range(200):
                if not live_group(w.pgid):break
                time.sleep(.05)
            need(not live_group(w.pgid),'fixture_group_not_drained')
            death=owner.recover_dead()
            need(raw(death)==(old_evidence/'r52-replay/death-observation.json').read_bytes(),'death_observation')
            deny(lambda:read.call('immediate',keys),'worker_unavailable')
            ctx=dict(ready['state']['contexts']);ctx['r18-initial']='memorial'
            body=dict(contexts=ctx,revoked=ready['state']['revoked'])
            deny(lambda:owner.log.append('configure',body,fixture_cut=1),'injected_append_interruption')
            deny(owner.start,'pending_transcript_append')
            intent=owner.log.pending;need(owner.log.recover()==intent.tip,'exact_append_recovery')
            read,second=owner.start()
            deny(lambda:read.call('batch_read',old_bundle),'stale_coordinator_evidence')
            need(second['incarnations']==20 and not scan(read,second)[2],'generation20')
            need(owner.stop()==second,'second_stop')
            deny(lambda:read.call('immediate',keys),'worker_unavailable')
            need(owner.log.path.read_bytes()==(old_evidence/'r52-replay/continuation.jsonl').read_bytes(),'historical_transcript')
            need(raw([ready,second])==(old_evidence/'r52-replay/continuation-observation.json').read_bytes(),'historical_observation')
            need(not (diagnostics/'recovery/19/stop.json').exists(),'death_not_fabricated_stop')
            recovery=dict(death=death,incarnations=[19,20],transcript_sha256=h(owner.log.path.read_bytes()),old_term_refused=True,pending_append_recovered=True,closed_port_refused=True,exact_prior_observations=True,abnormal_death_has_no_stop_receipt=True)
        finally:
            if owner.worker is not None:dispose(owner.worker)
        need(all(h((old_evidence/k).read_bytes())==v for k,v in oldpins.items()),'source_mutation')
    result=dict(status='SCOPED_ADAPTIVE_V5_COMMON_WORKER_PASS',comparisons=comparison,heldout=audits,successor_legacy_equivalence=True,recovery=recovery,original_R52_retained=True,common_boot_reused=True,common_wire_reused=True,original_R41_read_kernel=True,archive_preserved=True,full_integration=False,production_authority=False,lean_executed=False,scope='finite observed dependency residency; eight actual R52 process pairs, one legacy control and R46 recovery. Template payload not total RSS, no general throughput claim.')
    (out/'result.json').write_bytes(raw(result))
    print(json.dumps({**result,'heldout':{k:{'choice':v['choice']['policy'],'budget':v['choice']['budget'],'heldout':v['heldout'],'training_events':v['choice']['training_events']} for k,v in audits.items()}},indent=2))
if __name__=='__main__':run(Path(sys.argv[1]))
