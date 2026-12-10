"""R21 R3: R52 common boot and recovery with two typed read domains.
Use the existing R52 boot, report, legacy wire and R46 stopped owner.
The externally selected R2 cycle checkpoint is immutable for an owner.
No new canonical writer, live reconfiguration or historical effect.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass,asdict,replace
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
import json,os,secrets,tempfile,sqlite3
import common_service as common
from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
    verify_log,UnpublishedFence,CoordinatorFence,Projection,provision_research_copy,
    NEW_LABELS,measure_boot,boot,ReadKernel,verify_report,_state,MODES)
from recovery_service import GroupWorker,RecoveryOwner
from bounded_service import Channel,MAX_MESSAGE,parse,fields,string,OPS
from bound_archive import Held,Missing,need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21 import (
    CycleReadKernel,CycleEvidence,CYCLE,GRAVE)
from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor,restore_anchor

@dataclass(frozen=True)
class CycleInputs:
    archive: bytes
    inventory: bytes
    store: Path
    anchor: Anchor
    genesis: Anchor
    history: bytes
    history_tip: str
    profile: str

def cycle_policy(inputs,domain):
    need(type(inputs) is CycleInputs,'cycle_inputs')
    return restore_anchor(inputs.store,inputs.anchor,inputs.genesis,
        domain,inputs.profile,inputs.history,inputs.history_tip)

def cycle_point(durable,inputs,legacy):
    identity=sha(seal([CYCLE,inputs.anchor.pin,legacy['profile_sha'],
        legacy['transcript_tip'],legacy['state']['term'],legacy['state']['checkpoint']]))
    return replace(durable,host='r21-r3-boot:'+identity,
        epoch=durable.epoch+legacy['incarnations'],previous=durable.identity())

def combined_report(legacy,durable,inputs):
    p=cycle_point(durable,inputs,legacy)
    return dict(**legacy,cycle=dict(domain=CYCLE,anchor=asdict(inputs.anchor),
        durable_policy=durable.identity(),point=p.identity(),active=list(p.active),
        revoked=list(p.revoked),execution_permission=False))

def ticket(domain,key,inner):
    return dict(domain=domain,key=key,inner=inner)
def unticket(domain,key,evidence):
    fields(evidence,('domain','key','inner'))
    if (evidence['domain'],evidence['key'])!=(domain,key):
        raise Held('HOLD:domain_evidence_mismatch')
    return evidence['inner']
def bundle(domain,inner):
    return dict(domain=domain,inner=inner)
def unbundle(domain,value):
    fields(value,('domain','inner'))
    if value['domain']!=domain:raise Held('HOLD:domain_bundle_mismatch')
    return value['inner']

def cycle_keys(args):
    need(type(args) is list and len(args)==1 and type(args[0]) is list,'cycle_batch_args')
    keys=tuple(string(k) for k in args[0])
    need(len(keys)<=16 and len(keys)==len(set(keys)),'cycle_batch_keys')
    return keys
def cycle_evidence(value):
    fields(value,('point','address','content','mac','domain','execution_permission'))
    return CycleEvidence(**value)

def cycle_operation(kernel,point,op,args):
    need(type(args) is list,'wire_args')
    if op=='scalar_validate':
        need(len(args)==1,'wire_arity');k=string(args[0])
        return ticket(CYCLE,k,asdict(kernel.scalar_validate(k)))
    if op=='scalar_read':
        need(len(args)==2,'wire_arity');k=string(args[0])
        return kernel.scalar_read(k,cycle_evidence(unticket(CYCLE,k,args[1]))).hex()
    if op not in ('batch_validate','batch_read','immediate'):
        raise Held('HOLD:read_operation_not_allowed')
    with kernel.frame() as f:
        if op=='batch_read':
            need(len(args)==1,'wire_arity')
            b=unbundle(CYCLE,args[0]);fields(b,('point','entries'))
            if b['point']!=point.identity():raise Held('HOLD:stale_cycle_bundle')
            entries=b['entries'];need(type(entries) is list and len(entries)<=16,'cycle_batch_entries')
            need(all(type(e) is list and len(e)==2 for e in entries),'cycle_batch_entry')
            keys=tuple(string(e[0]) for e in entries)
            need(len(keys)==len(set(keys)),'cycle_batch_keys')
            reads=[];refused=[]
            for k,e in entries:
                try:reads.append([k,f.read_evidence(k,cycle_evidence(unticket(CYCLE,k,e))).hex()])
                except ValueError as ex:refused.append([k,type(ex).__name__,str(ex)])
            return dict(reads=reads,refused=refused)
        keys=cycle_keys(args);entries=[];refused=[];reads=[];read_refused=[]
        for k in keys:
            try:e=f.validate(k)
            except ValueError as ex:
                refused.append([k,type(ex).__name__,str(ex)]);continue
            entries.append([k,ticket(CYCLE,k,asdict(e))])
            if op=='immediate':
                try:reads.append([k,f.read_evidence(k,e).hex()])
                except ValueError as ex:read_refused.append([k,type(ex).__name__,str(ex)])
        b=bundle(CYCLE,dict(point=point.identity(),entries=entries))
        if op=='batch_validate':return dict(bundle=b,refused=refused)
        return dict(bundle=b,validation_refused=refused,reads=reads,read_refused=read_refused)

def domain_operation(raw,legacy,cycle,point,report):
    """Keep the original R52 legacy wire codec/error contract inside its tag."""
    try:
        x=parse(raw);fields(x,('op','args'))
        need(x['op']=='read','read_operation_not_allowed')
        args=x['args'];need(type(args) is list and len(args)==3,'domain_read_args')
        domain,op,params=args
        need(type(op) is str and type(params) is list,'wire_args')
        if domain==CYCLE:
            result=cycle_operation(cycle,point,op,params)
        elif domain==GRAVE:
            need(op in OPS,'read_operation_not_allowed')
            if op=='scalar_read':
                need(len(params)==2,'wire_arity')
                params=[params[0],unticket(GRAVE,params[0],params[1])]
            elif op=='batch_read':
                need(len(params)==1,'wire_arity')
                params=[unbundle(GRAVE,params[0])]
            reply,_=common.respond(seal(dict(op=op,args=params)),True,legacy,report)
            x=parse(reply)
            if 'error' in x:return reply
            result=x['ok']
            if op=='scalar_validate':result=ticket(GRAVE,params[0],result)
            elif op in ('batch_validate','immediate'):
                result={**result,'bundle':bundle(GRAVE,result['bundle'])}
        else:raise Missing('NO_DATA:domain_provider')
        response=seal(dict(ok=result));need(len(response)<=MAX_MESSAGE,'wire_reply_size')
        return response
    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
        return seal(dict(error=[type(ex).__name__,str(ex)]))

def serve(inputs,cycle_inputs,raw,tip,mode,read_pipe,admin_pipe):
    os.setsid()
    try:
        need(type(mode) is str and mode in MODES,'boot_mode')
        repo,r21,r23,r42=inputs
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP);profile=profile['sha256']
        _,policy,boots=verify_log(raw,domain,profile,tip)
        durable,plan=cycle_policy(cycle_inputs,domain)
        factory=UnpublishedFence if mode=='direct' else CoordinatorFence
        with tempfile.TemporaryDirectory(prefix='r21-r3-common-') as tmp,factory(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(p.read_bytes()) for k,p in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            with measure_boot() as counts:
                c,_=boot(mode,repo,archive,auth,paths,projection,fence,raw,tip)
            legacy=ReadKernel(auth,paths,projection,c)
            def legacy_report():
                with c.reader.pin() as rows:
                    need(rows==policy,'replayed_policy_exact')
                    with projection.tx() as db:projection.exact(db,rows)
                return dict(state=_state(c),transcript_tip=tip,incarnations=boots,
                    policy_history=[json.loads(x) for x in policy],term_records=[json.loads(x) for x in fence.records],
                    image_sha256=[sha(x) for x in fence.images],counts=counts,grave_tip=TIP,
                    profile_sha=profile,terminal_bytes_unchanged=originals=={k:sha(p.read_bytes()) for k,p in paths.items()},
                    execution_permission=False)
            first=verify_report(legacy_report(),domain,profile,raw,tip,mode)
            point=cycle_point(durable,cycle_inputs,first)
            @contextmanager
            def provider():yield point,plan
            cycle=CycleReadKernel(cycle_inputs.archive,cycle_inputs.inventory,
                provider,point.identity(),secrets.token_bytes(32))
            try:
                with cycle.frame():pass
                def report():return combined_report(legacy_report(),durable,cycle_inputs)
                admin_pipe.send_bytes(seal(dict(ok=report())))
                running=True
                while running:
                    for pipe in wait((read_pipe,admin_pipe)):
                        try:message=pipe.recv_bytes(MAX_MESSAGE)
                        except (EOFError,OSError):return
                        if pipe is read_pipe:
                            reply=domain_operation(message,legacy,cycle,point,report);stop=False
                        else:reply,stop=common.respond(message,False,legacy,report)
                        pipe.send_bytes(reply)
                        if stop:running=False;break
            finally:cycle.close()
    finally:read_pipe.close();admin_pipe.close()

class DomainReadPort:
    def __init__(self,pipe):self._channel=Channel(pipe)
    def call(self,domain,op,*args):
        return self._channel.request('read',[domain,op,list(args)])

class Worker(GroupWorker):
    def __init__(self,inputs,cycle_inputs,raw,tip,mode):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,ats=ctx.Pipe()
        self.read=DomainReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,cycle_inputs,raw,tip,mode,rs,ats))
        self.process.start();rs.close();ats.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

class Owner(RecoveryOwner):
    """One R52 reservation owner. Cycle anchor selection is fixed per owner.
    No second live log or cycle update API; old policy updates remain stopped.
    """
    def __init__(self,inputs,cycle_inputs,log,mode='direct'):
        need(type(mode) is str and mode in MODES,'boot_mode')
        super().__init__(inputs,log);self._mode=mode;self._cycle=cycle_inputs
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        durable,_=cycle_policy(self._cycle,self.log.domain)
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        w=Worker(self.inputs,self._cycle,raw,self.log.tip,self._mode);self.worker=w
        ready=w.observe_ready()
        old={k:v for k,v in ready.items() if k!='cycle'}
        previous=None if self.last is None else {k:v for k,v in self.last.items() if k!='cycle'}
        verify_report(old,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,previous)
        need(ready==combined_report(old,durable,self._cycle),'cycle_report_exact')
        need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
        w.confirmed=True
        return w.read,ready
