"""Research successor: reuse the fixed v4 spawn execution body.

The planner is bound only inside this isolated child. No read gate or
recovery code is replaced. The original v4 source remains immutable.
"""
from pathlib import Path
from multiprocessing import get_context
from unittest.mock import patch
from .inputs import blob,need
from . import indexed_worker as core,trace_index as ti,cost_residency as cost
from . import verify_trace_index_v4 as audit
r52=core.r52
def serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic):
    need(blob(Path(core.__file__))=='2223797a6567536993b62b44e8fa34385b243612','v4_worker_pin')
    def select(index,keys):
        result,count,elapsed=audit.observe(lambda:cost.plan(index,keys))
        need(count=={'history_restores':0,'trace_restores':0},'cost_planning_restores')
        core.write_once(Path(diagnostic)/'cost-planning.json',dict(choice=result,actual_restores=count,authority=False))
        core.write_once(Path(diagnostic)/'timing.json',dict(cost_plan_ns=elapsed))
        return result
    with patch.object(ti.Index,'plan',select):
        core.serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic)
class CommonWorker(core.CommonWorker):
    def __init__(self,inputs,raw,tip,mode,representation,diagnostic):
        need(type(mode) is str and mode in core.MODES,'boot_mode')
        need(type(representation) is str and representation in ('legacy','adaptive','indexed'),'representation')
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=core.ReadPort(r);self.admin=core.Channel(a)
        self.process=ctx.Process(target=serve,args=(inputs,raw,tip,mode,rs,as_,representation,diagnostic))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False;self.reservation=tip;self.pgid=self.process.pid
class CommonOwner(core.CommonOwner):
    def start(self):
        self.stopped();_,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        d=self._diagnostics/str(n+1);d.mkdir(parents=True,exist_ok=False)
        self.worker=CommonWorker(self.inputs,raw,self.log.tip,self._mode,self._representation,d)
        ready=core.confirm(self.worker,self.log.domain,self.log.profile,raw,self.log.tip,self._mode,self.last)
        return self.worker.read,ready
