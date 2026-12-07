"""R2 isolated spawn: original v6 execution body, immutable plan resolver."""
from pathlib import Path
from unittest.mock import patch
from multiprocessing import get_context
from .inputs import blob,need
from . import plan_atlas_r2 as pa,plan_worker as prev
core=prev.core
r52=core.r52
def serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic):
    need(blob(Path(prev.__file__))=='7eaa7ece1c7a7c5d75556556111b366046ad4ff3','r1_worker_pin')
    with patch.object(prev,'pa',pa):
        prev.serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic)
class CommonWorker(prev.CommonWorker):
    def __init__(self,inputs,raw,tip,mode,representation,diagnostic):
        need(type(mode) is str and mode in core.MODES,'boot_mode')
        need(type(representation) is str and representation in ('legacy','adaptive','indexed'),'representation')
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=core.ReadPort(r);self.admin=core.Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,raw,tip,mode,rs,as_,representation,diagnostic))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid
class CommonOwner(prev.CommonOwner):
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        d=self._diagnostics/str(n+1);d.mkdir(parents=True,exist_ok=False)
        self.worker=CommonWorker(self.inputs,raw,self.log.tip,self._mode,self._representation,d)
        ready=core.confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
