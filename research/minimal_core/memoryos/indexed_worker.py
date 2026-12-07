"""R52 successor common entry: indexed or fresh observed residency.

Source-derived from the fixed v3 common worker. The same active entry
supports legacy, fresh and indexed policies; previous source is preserved.

The unchanged R52 boot algorithms, report verifier, wire response function,
R41 ReadKernel and R46 stop/death recovery are reused. The existing R52
source remains immutable. This additive entry shares one body for legacy
and adaptive modes; the only representation change occurs after boot.
"""
import gc,weakref
from pathlib import Path
import sys,json,os,tempfile
from multiprocessing import get_context
from multiprocessing.connection import wait
from .inputs import HERE,CORE,blob
sys.path.insert(0,str(CORE/'r52'))
import common_service as r52
from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
    verify_log,UnpublishedFence,CoordinatorFence,NEW_LABELS,provision_research_copy,
    sha,Projection,measure_boot,boot,ReadKernel,_state,verify_report,seal,respond,
    MAX_MESSAGE,MODES,need,ReadPort,Channel,confirm)
from . import dependency_residency as dep,verify_selective as v1,trace_index as ti

R52_BLOB='9a216e8f28d2151c8b9d5dca890e29ade78d952a'
def write_once(path,value):
    with Path(path).open('xb') as f:f.write(seal(value)+b'\n')

def activate(auth,domain,paths,projection,controller,representation):
    need(blob(Path(r52.__file__))==R52_BLOB,'R52_source_pin')
    need(representation in ('legacy','adaptive','indexed'),'representation')
    if representation=='legacy':return None,None
    b,pin,pins,inv=v1.inputs();old=weakref.ref(auth.archive)
    history=dep.adopt(auth,b,pin,inv,pins['memory-image.json'])
    gc.collect()
    need(old() is None and not hasattr(auth.archive,'_image_bytes'),'legacy_archive_not_collected')
    need(domain_for(auth.archive)==domain,'domain_changed')
    kernel=ReadKernel(auth,paths,projection,controller)
    observed=kernel.immediate(tuple(sorted(inv)))
    keys=tuple(k for k,_ in observed[2]);expected={k:v['sha256'] for k,v in inv.items()}
    need(all(not e.authority for _,e in observed[0].entries),'authority')
    if representation=='indexed':
        index=ti.open_index(b,pin,inv)
        choice=index.plan(keys)
        planning=dict(method='pinned_trace_index',index_sha256=ti.INDEX_PIN,index_bytes=index.byte_count,actual_training_root_restores=0,modeled_training_requests=choice['training_requests'],modeled_training_events=choice['training_events'],modeled_training_decode_bytes=choice['training_decode_bytes'])
    else:
        choice=dep.plan(lambda:dep.Trace(b,pin,inv,budget=0),keys,expected)
        planning=None
    # Revalidate the real observed bundle before changing representation.
    need(kernel.batch_read(observed[0])==(observed[2],observed[3]),'scope_reobservation')
    history.configure(choice)
    need(history.report()['resident_bytes']==0,'cold_adoption')
    selection=dict(legacy_archive_collected=True,accepted=list(keys),scope=vars(observed[0].scope),choice=choice,cache_authority=False)
    if planning is not None:selection['planning']=planning
    return history,selection

def serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic):
    os.setsid()
    try:
        need(type(mode) is str and mode in MODES,'boot_mode')
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        _,policy,boots=verify_log(raw,domain,profile,tip)
        factory=UnpublishedFence if mode=='direct' else CoordinatorFence
        with tempfile.TemporaryDirectory(prefix='r52-boot-') as tmp,factory(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(p.read_bytes()) for k,p in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            with measure_boot() as counts:
                c,_=boot(mode,repo,archive,auth,paths,projection,fence,raw,tip)
            history,selection=activate(auth,domain,paths,projection,c,representation)
            kernel=ReadKernel(auth,paths,projection,c)
            def report():
                with c.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(c),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,grave_tip=TIP,
                    profile_sha=profile,terminal_bytes_unchanged=originals=={k:sha(p.read_bytes()) for k,p in paths.items()},
                    execution_permission=False)
            first=verify_report(report(),domain,profile,raw,tip,mode)
            diagnostic=Path(diagnostic)
            write_once(diagnostic/'boot.json',dict(representation=representation,selection=selection,ready_sha256=sha(seal(first)),stats=None if history is None else history.report(),authority=False))
            before=None if history is None else history.report()
            admin_pipe.send_bytes(seal(dict(ok=first)))
            running=True
            while running:
                for pipe in wait((read_pipe,admin_pipe)):
                    try:msg=pipe.recv_bytes(MAX_MESSAGE)
                    except (EOFError,OSError):return
                    reply,stop=respond(msg,pipe is read_pipe,kernel,report)
                    if stop:
                        after=None if history is None else history.report()
                        write_once(diagnostic/'stop.json',dict(representation=representation,ready_sha256=sha(seal(report())),stats=after,read_work=None if history is None else dep.metrics(before,after),authority=False))
                    pipe.send_bytes(reply)
                    if stop:running=False;break
    finally:read_pipe.close();admin_pipe.close()

class CommonWorker(r52.CommonWorker):
    def __init__(self,inputs,raw,tip,mode,representation,diagnostic):
        need(type(mode) is str and mode in MODES,'boot_mode')
        need(type(representation) is str and representation in ('legacy','adaptive','indexed'),'representation')
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,raw,tip,mode,rs,as_,representation,diagnostic))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

class CommonOwner(r52.CommonOwner):
    def __init__(self,inputs,log,mode,diagnostics,representation='indexed'):
        super().__init__(inputs,log,mode)
        need(type(representation) is str and representation in ('legacy','adaptive','indexed'),'representation')
        self._representation=representation;self._diagnostics=Path(diagnostics)
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        d=self._diagnostics/str(n+1);d.mkdir(parents=True,exist_ok=False)
        self.worker=CommonWorker(self.inputs,raw,self.log.tip,self._mode,self._representation,d)
        ready=confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
