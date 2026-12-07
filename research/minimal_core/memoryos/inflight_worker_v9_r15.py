"""R15 fixture-only wire interruption; reuse actual R12/R46 worker lifecycle.

The child has received an actual request before the parent may terminate
that confirmed fixture process group. No response, production fault
injection, external effect or host crash recovery is implied.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,os,tempfile
from multiprocessing import get_context
from pathlib import Path
from . import isolated_worker_v9_r12 as r12, indexed_worker as core, hierarchical_worker as hierarchy
from .inputs import need,h,seal

def retain(path,data):
    with Path(path).open('xb') as f:
        f.write(data);f.flush();os.fsync(f.fileno())

class ReceiveBoundary:
    def __init__(self,pipe,armed,arrived,diagnostic,tip):
        self.pipe=pipe;self.armed=armed;self.arrived=arrived
        self.diagnostic=Path(diagnostic);self.tip=tip
    def fileno(self):return self.pipe.fileno()
    def close(self):self.pipe.close()
    def send_bytes(self,*a,**kw):return self.pipe.send_bytes(*a,**kw)
    def recv_bytes(self,*a,**kw):
        raw=self.pipe.recv_bytes(*a,**kw)
        if self.armed.is_set():
            q=json.loads(raw)
            need(q['op']=='immediate' and type(q['args']) is list,'fault_request_domain')
            retain(self.diagnostic/'received-request.bin',raw)
            retain(self.diagnostic/'request-boundary.json',seal(dict(operation=q['op'],request_sha256=h(raw),request_bytes=len(raw),transcript_tip=self.tip,received=True,response_not_started=True,authority=False))+b'\n')
            self.arrived.set()
            # The parent must observe the actual receipt and terminate the
            # confirmed process. Timeout fails, never simulates a response.
            import time
            deadline=time.monotonic()+90
            while time.monotonic()<deadline:time.sleep(0.1)
            raise RuntimeError('fixture_interruption_not_observed')
        return raw

def serve(inputs,raw,tip,mode,r,a,rep,diagnostic,armed,arrived,scratch):
    tempfile.tempdir=str(scratch)
    hierarchy.serve(inputs,raw,tip,mode,ReceiveBoundary(r,armed,arrived,diagnostic,tip),a,rep,diagnostic)

class InterruptedWorker(core.CommonWorker):
    def __init__(self,inputs,raw,tip,mode,representation,diagnostic,scratch):
        need(type(mode) is str and mode in core.MODES,'boot_mode')
        need(representation=='indexed','fixture_representation')
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.armed=ctx.Event();self.arrived=ctx.Event()
        self.read=core.ReadPort(r);self.admin=core.Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,raw,tip,mode,rs,as_,representation,diagnostic,self.armed,self.arrived,scratch))
        try:self.process.start()
        except BaseException:
            if self.process.pid is not None and self.process.is_alive():
                self.process.kill();self.process.join(10)
            self.disconnect();raise
        finally:rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

class InterruptedOwner(r12.CommonOwner):
    def start_interrupted(self,scratch):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        d=self._diagnostics/str(n+1);d.mkdir(parents=True,exist_ok=False)
        self.worker=InterruptedWorker(self.inputs,raw,self.log.tip,self._mode,self._representation,d,scratch)
        ready=core.confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
