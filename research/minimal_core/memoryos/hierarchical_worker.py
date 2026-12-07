"""V7 worker uses the existing R52 serve and R41 activation body.

Only the planning source is replaced by a lazy adapter after actual
admission. This is isolated research execution, not live migration.
"""
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from .inputs import blob,need
from . import indexed_worker as core,hierarchical_planner as hp
from . import verify_trace_index_v4 as audit,trace_index as ti
r52=core.r52
_original_serve=core.serve
_original_activate=core.activate

def serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic):
    need(blob(Path(core.__file__))=='2223797a6567536993b62b44e8fa34385b243612','hierarchy_worker_pin')
    d=Path(diagnostic);records=[]
    class Lazy:
        def __init__(self,b,pin,inv):
            self.session=hp.Session(b,pin,inv);self.byte_count=0
        def plan(self,keys):
            with hp.measure_calls() as calls:
                (choice,route),restores,elapsed=audit.observe(lambda:self.session.choose(keys))
            need(calls=={k:route['calls'][k] for k in calls},'hierarchy_actual_calls')
            need(restores=={'history_restores':0,'trace_restores':0},'hierarchy_observation_restores')
            self.byte_count=route['active']['trace_payload_bytes']
            closed=self.session.retire()
            need(closed=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'hierarchy_retirement')
            rec=dict(**route,actual_calls=calls,after_planning=closed,retirement_counts=self.session.counts(),actual_restores=restores)
            records.append(rec)
            core.write_once(d/'hierarchy.json',rec)
            core.write_once(d/'cost-planning.json',dict(choice=choice,actual_restores=restores,authority=False))
            core.write_once(d/'timing.json',dict(cost_plan_ns=elapsed))
            return choice
    def activate(auth,domain,paths,projection,controller,rep):
        if rep!='indexed':return _original_activate(auth,domain,paths,projection,controller,rep)
        # The original function calls open_index only after R41 immediate
        # and repeats batch_read before configuring the history.
        facade=SimpleNamespace(INDEX_PIN=ti.INDEX_PIN,open_index=Lazy)
        with patch.object(core,'ti',facade):
            history,selection=_original_activate(auth,domain,paths,projection,controller,rep)
        need(len(records)==1,'hierarchy_single_activation')
        rec=records[0]
        planning=selection['planning']
        planning['method']='empty_scope_dormant' if rec['route']=='empty_dormant' else 'pinned_trace_index'
        planning['index_sha256']=None if rec['route']=='empty_dormant' else ti.INDEX_PIN
        planning['route']=rec['route']
        planning['atlas_bytes']=rec['active']['atlas_payload_bytes']
        return history,selection
    with patch.object(core,'activate',activate):
        _original_serve(inputs,raw,tip,mode,read_pipe,admin_pipe,representation,diagnostic)

class CommonWorker(core.CommonWorker):
    def __init__(self,*args,**kwargs):
        # Reuse the original launcher. The replacement is scoped to this
        # sequential research launcher; the child target is top-level.
        with patch.object(core,'serve',serve):
            super().__init__(*args,**kwargs)

class CommonOwner(core.CommonOwner):
    def start(self):
        with patch.object(core,'CommonWorker',CommonWorker):
            return super().start()
