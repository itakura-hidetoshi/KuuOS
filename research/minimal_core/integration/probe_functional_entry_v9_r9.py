"""R9 exact original R17 and R52 fixture routes through the shared entry."""
import contextlib,io,json,os,signal,sys,tempfile
from collections import Counter
from pathlib import Path
from unittest.mock import patch
from runtime.kuuos_minimal_core_reassembly_v9_r9 import FunctionalSession,HistoricalMissing,HistoricalConflict
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,blob

BASE='research/minimal_core/'
R6=BASE+'evidence/integration/reassembly-v9-r6-runtime-boundary-independent/'
R1=BASE+'evidence/integration/reassembly-v9-r1-independent/'
R5=BASE+'evidence/integration/reassembly-v9-r5-read-boundary-independent/'
def need(ok,msg):
    if not ok:raise ValueError(msg)
def digest(v):return h(seal(v))
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def refusal(fn,typ,why):
    try:fn()
    except typ as e:need(why in str(e),'wrong_refusal:'+str(e));return [type(e).__name__,str(e)]
    raise ValueError('accepted:'+why)

def loaded(repo,runtime_root,session):
    # Observe actual modules in this process. Not a claim about dynamic
    # imports not exercised or spawned children's complete memory image.
    rows=[]
    for name,m in sorted(tuple(sys.modules.items())):
        p=getattr(m,'__file__',None)
        if not p:continue
        p=Path(p).resolve()
        if p.is_relative_to(runtime_root/'runtime'):
            rel=p.relative_to(runtime_root).as_posix()
            rows.append(dict(module=name,path=rel,blob=blob(p.read_bytes()),domain='isolated_runtime'))
        elif p.is_relative_to(repo/'research/minimal_core'):
            rel=p.relative_to(repo).as_posix()
            v=session.member(rel);need(v.data==p.read_bytes(),'loaded_member_bytes')
            rows.append(dict(module=name,path=rel,blob=blob(v.data),domain='retained_research'))
    return rows

def partial(repo,rt,session,out):
    inactive=refusal(lambda:session.audit_partial(None,None,None,None),HistoricalMissing,'inactive_service:partial_evidence')
    need('bounded_service' not in sys.modules and 'partial_evidence' not in sys.modules,'cold_partial_route')
    sys.path.insert(0,str(repo/BASE/'r17'))
    import run_partial_evidence as original
    profile=original.verify_repository(repo);original.assert_active_imports(repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='r9-partial-') as t:
        root=Path(t);buf=io.StringIO()
        with patch.object(original,'audit_partial',session.audit_partial),contextlib.redirect_stdout(buf):
            result=original.run(root/'fixtures',repo)
        original.assert_active_imports(repo,profile['grave_paths'])
    result.update(commit=original.PIN,tree=original.TREE,runtime_blobs_verified=2099,grave_active_imports=0)
    actual=buf.getvalue().encode()+json.dumps(result,sort_keys=True).encode()+b'\n'
    expected=session.member(R1+'r17/partial-cases.jsonl').data
    need(actual==expected and result['cases']==31 and result['old_schema_equivalence']=='NO_DATA' and result['retirement']=='HOLD','exact_R17_original_cases')
    (out/'partial-cases.jsonl').write_bytes(actual)
    rows=[json.loads(x) for x in actual.splitlines()[:-1]]
    need(len(rows)==31 and all(x['ok'] and x['authority_granted'] is False and x['execution_permission'] is False and x['admission_status']=='NO_DATA' for x in rows),'R17_original_boundaries')
    status=session.functional_status()
    need(status['calls']=={'partial_audit':31,'bounded_read':0} and not status['memory']['active'] and 'bounded_service' not in sys.modules,'partial_lazy_domain')
    trace=loaded(repo,rt,session)
    write(out/'partial-observation.json',dict(cases=31,counts=dict(Counter(x['status'] for x in rows)),original_sha256=h(expected),exact_original=True,inactive_refusal=inactive,legacy_obligations=result['remaining_legacy_obligations'],old_schema_equivalence=result['old_schema_equivalence'],retirement=result['retirement'],status=status,loaded_modules=trace,authority=False))

def read_route(repo,rt,session,out):
    inactive=refusal(lambda:session.read_current(None,'immediate',()),HistoricalMissing,'inactive_service:bounded_service')
    invalid_op=refusal(lambda:session.read_current(None,'launch',()),HistoricalConflict,'read_operation_not_allowed')
    need('partial_evidence' not in sys.modules and 'bounded_service' not in sys.modules,'cold_read_route')
    from research.minimal_core.memoryos import hierarchical_worker as hw,verify_selective as v1
    from common_service import AuthenticatedArchive,GraveArchive,TIP,domain_for,confirm
    from test_scoped_selector import capture,value_image
    from recovery_service import live_group
    from research.minimal_core.memoryos.inputs import read_members
    fake=refusal(lambda:session.read_current(None,'immediate',()),HistoricalConflict,'original_read_port_required')
    orig=json.loads(session.member(R6+'original-trajectory.json').data)
    raw=session.member(R6+'original-transcript.jsonl').data
    lines=raw.splitlines();need(len(lines)==9,'fixed_transcript')
    observations=orig['observations'];need(len(observations)==5,'five_scopes')
    refs=json.loads(session.member(R5+'binding-root-relations.json').data)
    synthetic=tuple('r32-binding/'+x['record_sha256'] for x in refs);need(len(set(synthetic))==920,'synthetic_domain')
    b,pin,pins,inv=v1.inputs();real=tuple(sorted(inv));keys=real+synthetic
    need(len(real)==25 and not set(real)&set(synthetic),'real_root_domain')
    readouts=[];denied=[];prior_port=None;prior_bundle=None
    def dispose(w):
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()
    with tempfile.TemporaryDirectory(prefix='r9-read-') as t:
        t=Path(t);r23=v1.make_directory(t/'r23',b,pin,pins,inv)
        need({k:h(v) for k,v in read_members(r23).items()}==pins,'R23_member_pins')
        r21=repo/BASE/'memoryos/data/r21';r42=repo/BASE/'memoryos/data/r42/normal-archive'
        inputs=(repo,r21,r23,r42)
        auth=AuthenticatedArchive(repo,r21,r23);archive=auth.archive;domain=domain_for(archive)
        grave=GraveArchive.load(r42);profile,_=grave.verify(repo,TIP);profile=profile['sha256']
        for i,obs in enumerate(observations,1):
            expected=obs['ready'];scan=obs['scan'];top=expected['transcript_tip']
            at=next(j for j,x in enumerate(lines) if h(x)==top)
            prefix=b''.join(x+b'\n' for x in lines[:at+1])
            d=out/'read-workers'/str(i);d.mkdir(parents=True,exist_ok=False)
            w=hw.CommonWorker(inputs,prefix,top,'direct','indexed',d)
            try:
                ready=confirm(w,domain,profile,prefix,top,'direct');need(ready==expected,'R6_ready:'+str(i))
                if prior_port is not None:
                    old=capture(lambda:session.read_current(prior_port,'immediate',real))
                    stale=capture(lambda:session.read_current(w.read,'batch_read',prior_bundle))
                    need(old==('error','Missing','NO_DATA:worker_unavailable') and stale==('error','Held','HOLD:stale_coordinator_evidence'),'old_port_and_term')
                    denied.extend([dict(stage=i,kind='old_port',result=list(old)),dict(stage=i,kind='stale_bundle',result=list(stale))])
                now=session.read_current(w.read,'immediate',keys);bundle,bad,reads,readbad=now
                need(value_image(now)==scan['readout'] and digest(value_image(now))==scan['readout_sha256'],'R6_exact_readout')
                need(session.read_current(w.read,'batch_validate',keys)==(bundle,bad) and session.read_current(w.read,'batch_read',bundle)==(reads,readbad),'original_batch_contract')
                need(len([x for x in bad if x[0] in synthetic])==920 and all(x[1:]==('Missing','NO_DATA:unbound_object') for x in bad if x[0] in synthetic),'synthetic_refusals')
                for key,data in reads:
                    v=session.historical_root(key)
                    need(v.data==data and v.authority is False,'historical_current_byte_overlap')
                missing=capture(lambda:session.read_current(w.read,'scalar_validate',synthetic[0]))
                invalid=capture(lambda:session.read_current(w.read,'scalar_read','r18-initial/memorial',None))
                need(list(missing)==scan['scalar_refusal'] and list(invalid)==scan['evidence_refusal'],'scalar_refusals')
                ev=session.read_current(w.read,'scalar_validate','r18-initial/memorial')
                need(session.read_current(w.read,'scalar_read','r18-initial/memorial',ev)==archive.restore('r18-initial/memorial'),'scalar_exact')
                held=[k for k,_,_ in bad if k in real]
                for k in held:
                    v=session.historical_root(k)
                    need(v.data==archive.restore(k) and v.authority is False,'historical_preserved_not_current_authority')
                need(w.admin.request('status',[])==ready and w.stop()==ready and not live_group(w.pgid),'normal_observed_stop')
                readouts.append(dict(stage=i,ready_sha256=digest(ready),readout_sha256=digest(value_image(now)),accepted=len(reads),historical_held_still_recoverable=len(held),synthetic_refusals=920,authority=False))
                prior_port,prior_bundle=w.read,bundle
                session.retire_memory();need(not session.memory_status()['active'],'history_retired')
            finally:
                if w.process.is_alive():dispose(w)
    status=session.functional_status();need(status['calls']['partial_audit']==0 and status['calls']['bounded_read']==43 and not status['memory']['active'],'read_call_inventory')
    need('partial_evidence' not in sys.modules,'partial_route_not_activated')
    need([x['accepted'] for x in readouts]==[25,17,15,17,17] and sum(x['synthetic_refusals'] for x in readouts)==4600 and sum(x['historical_held_still_recoverable'] for x in readouts)==34,'five_scope_partition')
    trace=loaded(repo,rt,session)
    write(out/'read-observation.json',dict(workers=5,readouts=readouts,refusals=denied,initial_refusals=[inactive,invalid_op,fake],status=status,loaded_modules=trace,authority=False))
def run(repo,rt,catalog,pin,route,out):
    repo=Path(repo).resolve();rt=Path(rt).resolve();out=Path(out)
    session=FunctionalSession(repo,Path(catalog).read_bytes(),pin,budget=16384)
    need(session.functional_status()==dict(calls={'partial_audit':0,'bounded_read':0},memory=dict(active=False,stats=None,authority=False),authority=False),'cold_session')
    if route=='partial':partial(repo,rt,session,out)
    elif route=='read':read_route(repo,rt,session,out)
    else:raise ValueError('unknown_route')
if __name__=='__main__':run(*sys.argv[1:])
