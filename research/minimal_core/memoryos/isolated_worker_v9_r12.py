"""R12 opt-in worker launch without parent module replacement.

Existing child service and inherited R52/R46 lifecycle are unchanged.
The child-local patches in hierarchical_worker.serve are retained: each
spawned interpreter has exactly one service. No same-owner concurrency,
global revocation, read admission or production authority is granted.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from multiprocessing import get_context
from . import indexed_worker as core, hierarchical_worker as hierarchy
from .inputs import need

class CommonWorker(core.CommonWorker):
    def __init__(self,inputs,raw,tip,mode,representation,diagnostic):
        need(type(mode) is str and mode in core.MODES,'boot_mode')
        need(type(representation) is str and representation in ('legacy','adaptive','indexed'),'representation')
        ctx=get_context('spawn')
        r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=core.ReadPort(r);self.admin=core.Channel(a)
        self.process=ctx.Process(target=hierarchy.serve,args=(inputs,raw,tip,mode,rs,as_,representation,diagnostic))
        try:
            self.process.start()
        except BaseException:
            if self.process.pid is not None and self.process.is_alive():
                self.process.kill();self.process.join(10)
            self.disconnect()
            raise
        finally:
            rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid

class CommonOwner(core.CommonOwner):
    """An individual owner is still single-threaded; distinct owners may launch."""
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        d=self._diagnostics/str(n+1);d.mkdir(parents=True,exist_ok=False)
        self.worker=CommonWorker(self.inputs,raw,self.log.tip,self._mode,self._representation,d)
        ready=core.confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
