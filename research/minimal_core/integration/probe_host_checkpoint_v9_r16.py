"""R16: actual host-process loss at a stopped-worker checkpoint.

Separate supervisor retains the accepted content pin across host death.
Actual R14 local computation is serialized in full, not merely its
digest. A fresh host restores typed states and reobserves a new worker.
Only two deterministic process-loss boundaries are exercised.
"""
import json,os,select,signal,subprocess,sys,tempfile
from collections import Counter
from contextlib import contextmanager
from dataclasses import asdict,replace
from pathlib import Path
from types import SimpleNamespace
from runtime.kuuos_minimal_core_reassembly_v9 import HistoricalMissing,HistoricalConflict
from runtime.kuuos_minimal_core_reassembly_v9_r14 import NativeScopedCoordinator
from runtime.kuuos_minimal_core_reassembly_v9_r16 import snapshot_image,make_record,persist,load,RecoveredViewTransaction
from runtime import kuuos_self_organization_cycle_v0_78 as so
from runtime import kuuos_self_organization_types_v0_78 as st
from runtime import kuuos_self_organization_supervisor_v0_78 as sup
from research.minimal_core.integration import probe_scoped_adoption_v9_r13 as p13
from research.minimal_core.integration import reassemble_inflight_recovery_v9_r15_independent as r15
from research.minimal_core.integration import reassemble_bound_organization_v9_r11_r2_independent as r11
from research.minimal_core.memoryos.inputs import read_members

r4=p13.r4;v1=p13.v1;hw=p13.hw
need=p13.need;digest=p13.digest;read=p13.read;write=p13.write
h=p13.h;seal=p13.seal;blob=p13.blob
PROTECTED=dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.)
CASES=('before_anchor_accept','after_anchor_accept')

def sync_write(path,value):
    with Path(path).open('xb') as z:
        z.write(seal(value)+b'\n');z.flush();os.fsync(z.fileno())
    fd=os.open(Path(path).parent,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)

def native_state(value):
    need(set(value)=={'revision','coordinates','protected_coordinates','lineage','version'},'native_checkpoint_fields')
    s=st.StructureState(value['revision'],tuple(tuple(x) for x in value['coordinates']),tuple(value['protected_coordinates']),tuple(value['lineage']),value['version'])
    need(s.to_dict()==value and all(s.values[k]==v for k,v in PROTECTED.items()),'native_checkpoint_exact')
    return s

def view_states(value):
    states=[]
    for x in value:
        need(set(x)=={'index','binding_sha256','record_sha256','inner'},'bound_checkpoint_fields')
        q=x['inner'];need(set(q)=={'origin','view','revision','lineage'},'inner_checkpoint_fields')
        v=r4.r32.View(**q['view'])
        inner=r4.r32.State(q['origin'],v,q['revision'],q['lineage'])
        s=r4.BoundState(x['index'],x['binding_sha256'],x['record_sha256'],inner)
        need(asdict(s)==x,'typed_checkpoint_exact')
        states.append(s)
    need(len(states)==920 and [s.index for s in states]==list(range(920)),'checkpoint_binding_domain')
    return tuple(states)

def oracle():
    o=r15.expected();n=o['native'];ready=n['ready']
    raw,_=r11.r10.r6.derive(n['ro']);lines=raw.splitlines()
    def prefix(rd):
        ix=[i for i,x in enumerate(lines) if h(x)==rd['transcript_tip']]
        need(len(ix)==1,'original_transcript_tip')
        return b''.join(x+b'\n' for x in lines[:ix[0]+1])
    raws=[prefix(ready[i]) for i in (1,2)]
    need(raws[1].startswith(raws[0]) and ready[2]['term_records'][:len(ready[1]['term_records'])]==ready[1]['term_records'],'fresh_forward_scope')
    initial=p13.initial(n)
    obs=p13.expected_observation(n,1,2,'exact')
    fresh=p13.expected_observation(n,2,2,'exact')
    final,rows=p13.expected_transition(initial,obs)
    need(rows==o['recoveries']['native_gate']['fresh_rows'],'R15_original_fresh_rows')
    need([digest(s) for s in initial]==o['retained']['binding_digests'] and [digest(s) for s in final]==o['final']['binding_digests'],'R15_state_digests')
    need(obs['scope']!=fresh['scope'] and obs['view_accepted_indices']==fresh['view_accepted_indices'],'fresh_observation_scope')
    return dict(original=o,native=n,raws=raws,initial=initial,final=final,rows=rows,obs=obs,fresh=fresh,receipts=o['recoveries']['native_gate']['fresh_receipts'])

def check_record(v,sequence,parent,o):
    need(v['sequence']==sequence and v['parent']==parent and v['scope']==o['obs'] and v['transcript_sha256']==h(o['raws'][0]),'record_scope_lineage')
    state=v['state'];need(set(state)=={'native','views'},'paired_state_fields')
    ns=native_state(state['native']);vs=view_states(state['views'])
    want=o['original']['retained' if sequence==0 else 'final']
    need(ns.digest==want['native_digest'] and digest(state['views'])==want['view_digest'] and [digest(x) for x in state['views']]==want['binding_digests'],'original_pair_digest')
    need(state['views']==o['initial' if sequence==0 else 'final'] and v['receipts']==([] if sequence==0 else o['receipts']) and v['rows']==([] if sequence==0 else o['rows']),'original_pair_rows')
    return ns,vs

@contextmanager
def fixture(repo,catalog,pin,out,scope,o):
    n=o['native'];ready=n['ready'][scope];raw=o['raws'][scope-1]
    b,p,pins,inv=v1.inputs();cat=r4.v1.STORE/'catalog';catpins=read(r11.R4/'catalog-inventory.json')
    before={x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}
    with tempfile.TemporaryDirectory(prefix='r16-host-fixtures-') as tmp:
        r23=v1.make_directory(Path(tmp)/'r23',b,p,pins,inv)
        def stable():
            for name,want in r4.r32.PINS.items():
                need(h((r4.r32.BASE/name).read_bytes())==want,'R32_source_pin')
            need({k:h(v) for k,v in read_members(r23).items()}==pins,'original_member_bytes')
        stable()
        r21=p13.MEM/'data/r21';r42=p13.MEM/'data/r42/normal-archive';inputs=(repo,r21,r23,r42)
        auth=p13.AuthenticatedArchive(repo,r21,r23);domain=p13.domain_for(auth.archive)
        grave=p13.GraveArchive.load(r42);profile,_=grave.verify(repo,p13.TIP);profile=profile['sha256']
        need(blob(Path(p13.lc.__file__).read_bytes())=='2724d61bf605936d6fed48715a5c9215791dc265','original_lifecycle')
        _,_,_,g=r4.r2.modules(p13.lc)
        with p13.r4b.restored_member_scope(r23):e=r4.r32.build()
        need(e.graph==n['ro']['graph'] and len(e.rows)==93,'original_comparison_environment')
        e_pin=digest([e.graph,e.atlas,e.rows,e.words])
        bindings=r4.Bindings(e,g);requests=tuple((i,*bindings.entry(i)) for i in range(920))
        need([bindings.match(i,x,y) for i,x,y in requests]==n['refs'],'all_original_bindings')
        native=r4.r32.extract('r31_local/r31_self_organizing_memory.py',{'SENSORS','COARSE','MODES','PROTECTED','support','initial','context','POLICY','cycle','run_stage'},dict(st=st,so=so,sup=sup,H=h,canon=seal,need=need,replace=replace,Counter=Counter))
        cost={s:len(seal([v[s] for v in e.rows.values()])) for s in native.SENSORS}
        def table_gate(s,mode):
            need(all(s.values[k]==v for k,v in PROTECTED.items()),'protected_native_coordinates')
            support=native.support(s);table,witness=e.r1.table_for(e.rows,support,mode)
            return dict(ok=False,witness=witness) if table is None else dict(ok=True,readout_count=93,classes=len(table),support=list(support),mode=mode)
        def env(gate):return SimpleNamespace(rows=e.rows,protected=dict(PROTECTED),cost=dict(cost),stable=stable,gate=gate)
        source,rs=native.run_stage(env(table_gate),native.initial(native.COARSE,PROTECTED),'coarse',('abelian','trace'),'coarse')
        need(source.digest==o['original']['retained']['native_digest'],'original_native_source')
        out.mkdir(parents=True,exist_ok=False)
        worker=hw.CommonWorker(inputs,raw,ready['transcript_tip'],'direct','indexed',out)
        try:
            need(p13.confirm(worker,domain,profile,raw,ready['transcript_tip'],'direct')==ready,'actual_ready')
            session=p13.BoundFunctionalSession(repo,Path(catalog).read_bytes(),pin,budget=16384)
            view=r4.BoundViews(r4.compact.Model(e,cat,r4.v1.receipt()['files']['catalog/index.json'],catpins),bindings)
            expected=o['obs' if scope==1 else 'fresh']
            def observe(mode='exact'):
                x=session.observe_bound(worker.read,ready,view,requests,2,mode)
                need(x==expected,'actual_scope_observation')
                return x
            def compute(state):
                first=observe()
                def gate(s,mode):
                    val=table_gate(s,mode)
                    if val['ok']:need(observe(mode)['view_accepted_indices'],'live_native_gate')
                    return val
                after,rs=native.run_stage(env(gate),state,'exact',('word',),'activate_exact')
                last=observe()
                need(first==last,'native_reobservation')
                return after,rs,last
            yield SimpleNamespace(worker=worker,session=session,view=view,requests=requests,ready=ready,source=source,observe=observe,compute=compute,expected=expected)
            need(worker.admin.request('status',[])==ready and worker.stop()==ready and not p13.live_group(worker.pgid),'actual_worker_stop')
        finally:
            if worker.process.is_alive():p13.cleanup(worker)
            else:worker.disconnect()
        stable();need(digest([e.graph,e.atlas,e.rows,e.words])==e_pin,'original_environment_unchanged')
    need({x.name:h(x.read_bytes()) for x in cat.iterdir() if x.is_file()}==before,'original_catalog_unchanged')

def send(fd,value):
    raw=seal(value)+b'\n';need(len(raw)<4096 and os.write(fd,raw)==len(raw),'ipc_send')
def host(repo,catalog,pin,case,fd):
    o=oracle();store=case/'objects'
    with fixture(repo,catalog,pin,case/'host-worker',1,o) as x:
        tx=p13.ScopedViewTransaction(x.session,x.view,x.requests,x.worker.read,x.ready)
        c=NativeScopedCoordinator(x.source,tx)
        before=c.snapshot();obs=x.observe()
        a=make_record(0,None,obs,h(o['raws'][0]),snapshot_image(*before),[],[])
        check_record(a,0,None,o)
        old=persist(store,a)
        send(fd,dict(kind='genesis',pin=old))
        need(sys.stdin.buffer.readline()==b'proceed\n','supervisor_genesis_acceptance')
        status,t=c.prepare(2,'exact',x.compute)
        need(status=='PREPARED_LOCAL' and c.snapshot()==before,'old_pair_still_private')
        status,rows,obs=c.commit(t)
        need(status=='COMMITTED_LOCAL' and list(rows)==o['rows'] and obs==o['obs'],'actual_R14_local_candidate')
        b=make_record(1,old,obs,h(o['raws'][0]),snapshot_image(*c.snapshot()),[json.loads(x) for x in t.receipts],list(rows))
        check_record(b,1,old,o)
        new=persist(store,b)
        worker_group=x.worker.pgid
    # Worker actually stopped before this host-loss boundary. The new
    # object is not externally adopted merely because it is on disk.
    send(fd,dict(kind='candidate',pin=new,worker_group=worker_group,stopped=True))
    need(sys.stdin.buffer.readline()==b'ack\n','supervisor_ack_not_received')
    raise ValueError('host_should_be_terminated_before_ack')

def recover(repo,catalog,pin,case,anchor,seq,parent):
    o=oracle()
    v=load(case/'objects',anchor,seq,parent)
    ns,vs=check_record(v,seq,parent,o)
    if seq:check_record(load(case/'objects',parent,0,None),0,None,o)
    restored=snapshot_image(ns,vs);need(restored==v['state'],'full_typed_state_restore')
    with fixture(repo,catalog,pin,case/'recovery-worker',2,o) as x:
        tx=RecoveredViewTransaction(x.session,x.view,x.requests,x.worker.read,x.ready,vs)
        c=NativeScopedCoordinator(ns,tx)
        need(snapshot_image(*c.snapshot())==restored,'restored_actual_coordinator')
        need(c.commit(None)==('HOLD:foreign_or_consumed_native_ticket',(),None),'no_pending_ticket_restored')
        obs=x.observe();need(obs==o['fresh'] and obs['scope']!=v['scope']['scope'],'new_live_scope')
        source=c.snapshot()
        status,t=c.prepare(2,'exact',x.compute)
        need(status=='PREPARED_LOCAL' and c.snapshot()==source,'fresh_prepare_only')
        status,rows,actual=c.commit(t);final=snapshot_image(*c.snapshot())
        expected_states,expected_rows=p13.expected_transition(restored['views'],o['fresh'])
        need(status=='COMMITTED_LOCAL' and actual==obs and list(rows)==expected_rows and final['views']==expected_states==o['final'],'fresh_local_revalidation')
        need(native_state(final['native']).digest==o['original']['final']['native_digest'],'fresh_native_result')
        if seq:
            need(final==restored and len(t.receipts)==1 and json.loads(t.receipts[0])['status']=='NO_CHANGE','accepted_state_not_reapplied')
        else:
            need([json.loads(x) for x in t.receipts]==o['receipts'],'unaccepted_state_fresh_regeneration')
        need(c.commit(t)==('HOLD:foreign_or_consumed_native_ticket',(),None),'once_only_fresh_ticket')
    write(case/'recovered.json',dict(anchor=anchor,sequence=seq,restored_state=restored,restored_native_digest=ns.digest,restored_view_sha256=digest(restored['views']),fresh_observation=obs,fresh_receipts=[json.loads(x) for x in t.receipts],fresh_rows=list(rows),fresh_counts=dict(Counter(x['status'] for x in rows)),final_state=final,pending_ticket_restored=False,worker_stopped=True,authority=False))

def refused(fn,kind,message):
    try:fn()
    except (HistoricalMissing,HistoricalConflict) as exc:
        need(type(exc).__name__==kind and str(exc)==message,'wrong_checkpoint_refusal')
        return dict(kind=kind,reason=message)
    raise ValueError('checkpoint_should_be_refused')

def negative(store,old,new):
    out={}
    out['no_external_pin']=refused(lambda:load(store,None,0,None),'HistoricalMissing','NO_DATA:external_checkpoint_pin')
    out['missing_object']=refused(lambda:load(store,'0'*64,0,None),'HistoricalMissing','NO_DATA:checkpoint_object')
    out['candidate_as_genesis']=refused(lambda:load(store,new,0,None),'HistoricalConflict','checkpoint_lineage')
    out['old_as_successor']=refused(lambda:load(store,old,1,old),'HistoricalConflict','checkpoint_lineage')
    out['wrong_parent']=refused(lambda:load(store,new,1,'0'*64),'HistoricalConflict','checkpoint_lineage')
    with tempfile.TemporaryDirectory(prefix='r16-negative-') as t:
        t=Path(t);p=t/(old+'.json')
        p.write_bytes((store/(old+'.json')).read_bytes()+b'x')
        out['tampered_object']=refused(lambda:load(t,old,0,None),'HistoricalConflict','checkpoint_byte_pin')
        p.unlink();p.symlink_to((store/(old+'.json')).resolve())
        out['symlink_object']=refused(lambda:load(t,old,0,None),'HistoricalConflict','checkpoint_symlink')
    return out

def child_command(role,repo,catalog,pin,case,*extra):
    script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
    path=Path(__file__).resolve()
    return [sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(repo),str(path.parent),str(path),role,str(repo),str(catalog),pin,str(case),*map(str,extra)]

def receive(fd):
    need(bool(select.select([fd],[],[],240)[0]),'host_boundary_timeout')
    raw=os.read(fd,4096)
    need(raw.endswith(b'\n') and len(raw.splitlines())==1,'host_boundary_message')
    return json.loads(raw)

def supervise(repo,catalog,pin,out):
    repo=Path(repo).resolve();out=Path(out);o=oracle();reports=[]
    for index,name in enumerate(CASES):
        case=out/name;case.mkdir();store=case/'objects';store.mkdir()
        r,w=os.pipe()
        with tempfile.TemporaryFile() as log:
            proc=subprocess.Popen(child_command('host',repo,catalog,pin,case,w),stdin=subprocess.PIPE,stdout=log,stderr=log,pass_fds=(w,),start_new_session=True)
            os.close(w)
            try:
                a=receive(r);need(set(a)=={'kind','pin'} and a['kind']=='genesis' and proc.poll() is None,'actual_host_genesis')
                old=a['pin'];check_record(load(store,old,0,None),0,None,o)
                anchor=old;sync_write(case/'anchor-genesis.json',dict(sequence=0,pin=old,parent=None,external_supervisor=True,authority=False))
                proc.stdin.write(b'proceed\n');proc.stdin.flush()
                b=receive(r);need(set(b)=={'kind','pin','worker_group','stopped'} and b['kind']=='candidate' and b['stopped'] is True and proc.poll() is None,'actual_host_candidate')
                need(not p13.live_group(b['worker_group']),'worker_already_stopped')
                new=b['pin'];check_record(load(store,new,1,old),1,old,o)
                need(old!=new and len(list(store.iterdir()))==2,'both_checkpoint_objects_retained')
                if index:
                    anchor=new;sync_write(case/'anchor-successor.json',dict(sequence=1,pin=new,parent=old,external_supervisor=True,authority=False))
                # Actual separate host process killed before acknowledgment.
                # The supervisor is still alive and holds the accepted pin.
                need(proc.poll() is None,'host_still_live_before_kill')
                proc.kill();code=proc.wait(timeout=20)
                need(code==-signal.SIGKILL,'actual_host_death')
            except BaseException:
                log.seek(0);sys.stderr.buffer.write(log.read());raise
            finally:
                os.close(r)
                if proc.stdin:proc.stdin.close()
                if proc.poll() is None:
                    try:proc.wait(timeout=10)
                    except subprocess.TimeoutExpired:proc.terminate();proc.wait(timeout=10)
        need(anchor==(new if index else old),'external_acceptance_boundary')
        write(case/'host-death.json',dict(case=name,exitcode=code,host_observed_alive=True,worker_stopped_before_death=True,acknowledgment_sent=False,genesis_pin=old,candidate_pin=new,retained_external_pin=anchor,accepted_sequence=index,authority=False))
        refusals=negative(store,old,new);write(case/'refusals.json',refusals)
        cmd=child_command('recover',repo,catalog,pin,case,anchor,index,old if index else '-')
        run=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=300)
        if run.returncode:sys.stdout.buffer.write(run.stdout);sys.stderr.buffer.write(run.stderr)
        need(run.returncode==0,'fresh_host_recovery')
        v=read(case/'recovered.json')
        want=o['original']['final' if index else 'retained']
        need(v['restored_native_digest']==want['native_digest'] and v['restored_view_sha256']==want['view_digest'] and [digest(x) for x in v['restored_state']['views']]==want['binding_digests'],'all_920_recovered_states')
        counts={'NO_CHANGE' if index else 'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340}
        need(v['fresh_counts']==counts and len(v['fresh_rows'])==920 and v['fresh_observation']==o['fresh'] and v['pending_ticket_restored'] is False,'fresh_recovery_partition')
        need(v['final_state']==load(store,new,1,old)['state'],'same_final_pair')
        reports.append(dict(case=name,actual_host_death=True,accepted_sequence=index,restored_bindings=920,fresh_binding_checks=920,fresh_counts=counts,refusals=len(refusals),fresh_host_exitcode=0,authority=False))
        print('PASS R16 actual host death and externally pinned recovery',name,flush=True)
    write(out/'probe-result.json',dict(status='SCOPED_R16_HOST_CHECKPOINT_RECOVERY_PASS',cases=reports,actual_host_deaths=2,fresh_host_recoveries=2,restored_binding_checks=1840,fresh_binding_checks=1840,checkpoint_refusals=14,accepted_state_not_reapplied=True,external_pin_required=True,worker_stopped_before_host_death=True,host_crash_recovery_finite_fixture=True,arbitrary_host_crash_recovery_certified=False,live_worker_host_loss_certified=False,external_anchor_loss_recovered=False,power_loss_certified=False,external_atomicity_certified=False,global_revocation_certified=False,full_integration=False,authority=False,production_authority=False,execution_permission=False))
if __name__=='__main__':
    for m,oid in ((so,'143209ae860586c251a05681093d23886ae9a005'),(st,'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678'),(sup,'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b')):
        need(blob(Path(m.__file__).read_bytes())==oid,'fixed_native_source')
    role,repo,catalog,pin,case,*extra=sys.argv[1:]
    if role=='supervise':supervise(repo,catalog,pin,case)
    elif role=='host':host(Path(repo),catalog,pin,Path(case),int(extra[0]))
    elif role=='recover':recover(Path(repo),catalog,pin,Path(case),extra[0],int(extra[1]),None if extra[2]=='-' else extra[2])
    else:raise ValueError('unknown_role')
