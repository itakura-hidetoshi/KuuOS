"""R44: bounded read protocol over the existing R43 successor.

No new issuer or lifecycle engine. The owner capability stays inside a
spawned trusted worker. JSON bytes only across the two exposed channels;
never unpickle caller-supplied messages. This is same-host isolation of
the protocol, NOT a security boundary against the host/worker owner.
"""
from multiprocessing import get_context
from multiprocessing.connection import wait
from pathlib import Path
from threading import Lock
import json,sqlite3,sys,tempfile
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r43'))
from grave_transfer import GraveArchive,activate,TIP,OPS,ReadKernel
from shared_read import Bundle,encode,decode,expand,pack_legacy
from coordinator_transfer import CoordinatorFence,TermEvidence
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS,r22
from bound_archive import Held,Missing,Conflict,need,seal,sha

R43_RECEIPT='research/minimal_core/evidence/r43/independent-ci-47621935386-job-145994748481.json'
R43_PIN='d05a183e03b2ac45aefc4754d3315f7c0c26c515'
R43_RESULT='c6356762f2e80c07e0925a0b3eb2a2692de72d9f982b54a5826cf801a4f0bcc2'
MAX_MESSAGE=2*1024*1024
ERRORS={'Held':Held,'Missing':Missing,'Conflict':Conflict,'ValueError':ValueError,
        'TypeError':TypeError,'KeyError':KeyError,'DatabaseError':sqlite3.DatabaseError,
        'OperationalError':sqlite3.OperationalError}

def parse(raw):
    need(type(raw) is bytes and len(raw)<=MAX_MESSAGE,'wire_size')
    try:x=json.loads(raw)
    except (ValueError,UnicodeError,RecursionError) as ex:raise Conflict('wire_json') from ex
    try:need(seal(x)==raw,'wire_canonical')
    except (ValueError,TypeError,RecursionError) as ex:raise Conflict('wire_canonical') from ex
    return x

def fields(x,names):
    need(type(x) is dict and set(x)==set(names),'wire_fields')

def hexbytes(x):
    need(type(x) is str and len(x)%2==0 and all(c in '0123456789abcdef' for c in x),'wire_hex')
    return bytes.fromhex(x)

def string(x):
    need(type(x) is str and bool(x),'wire_string');return x

def scope_evidence(k,e):
    return encode(pack_legacy(((k,e),))).hex()

def scalar_evidence(k,raw):
    if raw is None:return None
    entries=expand(decode(hexbytes(raw)))
    need(len(entries)==1 and entries[0][0]==k,'wire_scalar_key_binding')
    return entries[0][1]

def request_args(op,args):
    need(type(args) is list,'wire_args')
    if op=='scalar_validate':
        need(len(args)==1,'wire_arity')
        return (string(args[0]),)
    if op=='scalar_read':
        need(len(args)==2,'wire_arity')
        k=string(args[0]);return k,scalar_evidence(k,args[1])
    if op in ('batch_validate','immediate'):
        need(len(args)==1 and type(args[0]) is list,'wire_arity')
        return (tuple(string(k) for k in args[0]),)
    if op=='batch_read':
        need(len(args)==1,'wire_arity')
        return (decode(hexbytes(args[0])),)
    raise Conflict('read_operation_not_allowed')

def read_result(op,args,v):
    if op=='scalar_validate':return scope_evidence(args[0],v)
    if op=='scalar_read':return v.hex()
    if op=='batch_validate':return dict(bundle=encode(v[0]).hex(),refused=v[1])
    if op=='batch_read':return dict(reads=[(k,b.hex()) for k,b in v[0]],refused=v[1])
    if op=='immediate':
        return dict(bundle=encode(v[0]).hex(),validation_refused=v[1],
                    reads=[(k,b.hex()) for k,b in v[2]],read_refused=v[3])
    raise Conflict('read_operation_not_allowed')

def _refusals(x):return tuple(tuple(v) for v in x)
def _reads(x):return tuple((k,hexbytes(b)) for k,b in x)

def from_result(op,args,v):
    if op=='scalar_validate':return scalar_evidence(args[0],v)
    if op=='scalar_read':return hexbytes(v)
    if op=='batch_validate':
        fields(v,('bundle','refused'))
        return decode(hexbytes(v['bundle'])),_refusals(v['refused'])
    if op=='batch_read':
        fields(v,('reads','refused'))
        return _reads(v['reads']),_refusals(v['refused'])
    fields(v,('bundle','validation_refused','reads','read_refused'))
    return decode(hexbytes(v['bundle'])),_refusals(v['validation_refused']),_reads(v['reads']),_refusals(v['read_refused'])

def _state(controller):
    with controller.reader.pin() as rows:
        f=controller._fence
        q=validate_history(f._group.domain,rows)
        return dict(term=f.tip,membership=f._group.membership_tip,checkpoint=sha(rows[-1]),
                    contexts=q['contexts'],revoked=q['revoked'])

def verify_prior(repo):
    ev=json.loads(r22.fixed(Path(repo)/R43_RECEIPT,R43_PIN))
    need(ev['status']=='R43_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and ev['result']['result_sha256']==R43_RESULT and
         ev['result']['old_capability_invalidated'] and ev['result']['owner_reissue_obstruction'],
         'R43_scope')
    return ev

def _serve(repo,r21,r23,r42,read_pipe,admin_pipe):
    # Trusted bootstrap only; no caller-supplied path, imports, callback,
    # controller, profile selection, object reference or code in requests.
    try:
        ev=verify_prior(repo)
        archive=GraveArchive.load(r42);archive.verify(repo,TIP)
        auth=AuthenticatedArchive(repo,r21,r23);domain=domain_for(auth.archive)
        with tempfile.TemporaryDirectory(prefix='r44-worker-') as tmp,CoordinatorFence(domain) as fence:
            tmp=Path(tmp)
            paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
            originals={k:sha(v.read_bytes()) for k,v in paths.items()}
            projection=Projection.provision(tmp/'projection.sqlite',domain)
            old=fence.controller();term,state=old.checkpoint()
            controller,port=activate(repo,archive,TIP,auth,paths,projection,old,term,state)
            need(port.transfer_term==ev['result']['final_coordinator_term'],'R43_transfer_identity')
            del old
            admin_pipe.send_bytes(seal(dict(ok=dict(state=_state(controller),archive_tip=TIP,
                        profile_sha=port.profile_sha,execution_permission=False,authority_granted=False))))
            running=True
            while running:
                for pipe in wait((read_pipe,admin_pipe)):
                    try:raw=pipe.recv_bytes(MAX_MESSAGE)
                    except (EOFError,OSError):return
                    try:
                        x=parse(raw);fields(x,('op','args'));op=string(x['op'])
                        if pipe is read_pipe:
                            need(op in OPS,'read_operation_not_allowed')
                            args=request_args(op,x['args'])
                            result=read_result(op,args,port.call(op,*args))
                        else:
                            need(op in ('status','configure','stop'),'admin_operation_not_allowed')
                            if op in ('status','stop'):
                                need(x['args']==[],'admin_arity')
                                result=_state(controller)
                                if op=='stop':
                                    result=dict(state=result,terminal_bytes_unchanged=originals=={k:sha(v.read_bytes()) for k,v in paths.items()})
                                    running=False
                            else:
                                y=x['args'];fields(y,('expected','contexts','revoked'))
                                current=_state(controller)
                                expected={k:current[k] for k in ('term','membership','checkpoint')}
                                if y['expected']!=expected:raise Held('HOLD:stale_configuration_request')
                                req=controller.prepare(y['contexts'],y['revoked'])
                                need((req.term,req.membership,req.checkpoint)==tuple(expected[k] for k in ('term','membership','checkpoint')),'configuration_binding')
                                controller.submit(req)
                                projection.synchronize(controller.reader)
                                result=_state(controller)
                        reply=seal(dict(ok=result))
                        need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
                        reply=seal(dict(error=[type(ex).__name__,str(ex)]))
                    pipe.send_bytes(reply)
                    if not running:break
    finally:
        read_pipe.close();admin_pipe.close()

class Channel:
    def __init__(self,pipe):
        self._pipe=pipe;self._lock=Lock();self._closed=False
    def _receive(self):
        try:
            if not self._pipe.poll(30):
                self._closed=True;self._pipe.close()
                raise Missing('NO_DATA:worker_timeout')
            raw=self._pipe.recv_bytes(MAX_MESSAGE)
        except (EOFError,OSError) as ex:
            self._closed=True;raise Missing('NO_DATA:worker_unavailable') from ex
        x=parse(raw)
        if type(x) is dict and set(x)=={'error'}:
            t,msg=x['error'];need(t in ERRORS and type(msg) is str,'wire_error')
            # KeyError.__str__ quotes its argument. No valid probe depends
            # on this transport edge; malformed requests stay refused.
            raise ERRORS[t](msg)
        fields(x,('ok',));return x['ok']
    def raw(self,raw):
        with self._lock:
            if self._closed:raise Missing('NO_DATA:worker_unavailable')
            need(type(raw) is bytes and len(raw)<=MAX_MESSAGE,'wire_size')
            try:self._pipe.send_bytes(raw)
            except (EOFError,OSError) as ex:
                self._closed=True;raise Missing('NO_DATA:worker_unavailable') from ex
            return self._receive()
    def request(self,op,args):return self.raw(seal(dict(op=op,args=args)))
    def close(self):
        with self._lock:self._closed=True;self._pipe.close()

class ReadPort:
    """Consumer obtains just this endpoint, not the admin channel."""
    def __init__(self,pipe):self._channel=Channel(pipe)
    def call(self,op,*args):
        need(type(op) is str and op in OPS,'read_operation_not_allowed')
        if op=='scalar_read':
            need(len(args)==2,'wire_arity')
            k,e=args
            wire=[k,None if e is None else scope_evidence(k,e)]
        elif op=='batch_read':
            need(len(args)==1,'wire_arity')
            wire=[encode(args[0]).hex()]
        else:wire=list(args)
        return from_result(op,args,self._channel.request(op,wire))

class ResearchService:
    """Trusted host owns process and admin channel. No general owner port."""
    def __init__(self,repo,r21,r23,r42):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.reader=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=_serve,args=(repo,r21,r23,r42,rs,as_))
        self.process.start();rs.close();as_.close()
        try:self.ready=self.admin._receive()
        except BaseException:self.close();raise
    def close(self):
        result=None
        try:
            if self.process.is_alive():
                try:result=self.admin.request('stop',[])
                except Missing:pass
                self.process.join(5)
                if self.process.is_alive():self.process.terminate();self.process.join(5)
        finally:
            self.reader._channel.close();self.admin.close()
        return result
    def __enter__(self):return self
    def __exit__(self,*args):self.close()
