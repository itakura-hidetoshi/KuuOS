"""New, distinctly identified v8 research successor; no operational rights.

Retain R22 lifecycle and R37 fence, and explicitly launch the v7 worker.
Historical R53 identity is the retirement target, never a substitute
credential for this implementation. Trusted local fixture only.
"""
from contextlib import contextmanager
from pathlib import Path
import json,os,signal
from .inputs import HERE,CORE,blob,h,seal,need
from . import launch_bridge as bridge,hierarchical_worker as hw
from coordinator_transfer import state_image
from recovery_service import live_group
from test_scoped_selector import probe,value_image
from test_grave_transfer import reterm
r53=bridge.r53
r22=r53.r22
core=r53.core
MODES=r53.MODES
MANIFEST=HERE/'data/v8_r2_successor_manifest.json'
PARENT='a75b2867a4b9956ee8b9848db114ee4c4d640893'
R1_RESULT='aa6970ed2c1cd8efd93add4286402044ed58886b31865bb9d300c79340a33703'
R1_RECEIPT='f0b80ac7a57eb965c17706bc216ea3030563c2ca'

def identity(expected_blob,path=MANIFEST):
    path=Path(path)
    need(path.is_file() and not path.is_symlink(),'NO_DATA:successor_manifest')
    need(blob(path)==expected_blob,'successor_manifest_pin')
    raw=path.read_bytes();m=json.loads(raw)
    need(seal(m)+b'\n'==raw and set(m)=={'schema','parent','r1_result','r1_receipt','entry','source_blobs','authority','execution_permission'},'successor_manifest_schema')
    need(m['schema']=='kuuos_adaptive_v8_r2_profile_v1' and m['parent']==PARENT and m['r1_result']==R1_RESULT and m['r1_receipt']==R1_RECEIPT and m['authority'] is False and m['execution_permission'] is False,'successor_manifest_identity')
    need(m['entry']=='memoryos/successor_profile.py:execute_case','successor_manifest_entry')
    pins=m['source_blobs']
    need(type(pins) is dict and len(pins)==26 and pins['memoryos/successor_profile.py']==blob(Path(__file__)),'successor_manifest_inventory')
    need(all((CORE/k).is_file() and not (CORE/k).is_symlink() and blob(CORE/k)==v for k,v in pins.items()),'successor_source_pin')
    body=dict(modes=list(MODES),entry='execute_case',source='memoryos/successor_profile.py',source_sha256=h(Path(__file__).read_bytes()),manifest_blob=expected_blob,manifest_sha256=h(raw),r1_result=R1_RESULT,execution_permission=False,authority_granted=False)
    return dict(path='profile:adaptive-v8-r2/g7/hierarchical',kind='logical_launch_profile',sha256=h(seal(body)),**body)

def execute_case(inputs,a,domain,profile,raw,tip,mode,archived_probe,diagnostic):
    """Explicit new implementation; no patch of the old R53 identity or worker."""
    need(type(mode) is str and mode in MODES,'launch_scope')
    d=Path(diagnostic);d.mkdir(parents=True,exist_ok=False)
    w=hw.CommonWorker(inputs,raw,tip,mode,'indexed',d)
    try:
        ready=r53.common.confirm(w,domain,profile,raw,tip,mode)
        keys=tuple(sorted(a.inventory()));v=w.read.call('immediate',keys)
        q=ready['state'];blocked=a.codec.affected(a.graph(),q['revoked'])
        allowed=tuple(k for k in keys if a.binding(k).origin not in blocked and q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
        need(tuple(k for k,_ in v[2])==allowed and len(v[1])==25-len(allowed) and not v[3] and all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'read_partition')
        detail=dict(immediate=value_image(v))
        if ready['incarnations']==1:
            p=probe(w.read.call,keys,a)
            need(p==reterm(archived_probe,archived_probe[0]['result'][1]['term'],q['term']),'probe58')
            detail['probe']=p
        need(w.admin.request('status',[])==ready,'status_exact')
        need(w.stop()==ready and not live_group(w.pgid),'case_stop')
        return dict(incarnation=ready['incarnations'],mode=mode,allowed=len(allowed),held=25-len(allowed),ready_sha256=r53.sha(r53.seal(ready)),read_sha256=r53.sha(r53.seal(detail)),stopped=True)
    finally:
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()

def transfer_name(entry,grave_tip,term,state):
    return 'adaptive-v8-r2:'+h(seal([grave_tip,entry['sha256'],term,state]))

class Gate:
    """Retained-owner research gate; no durable or global credential claim."""
    def __init__(self,store,manifest_blob,inputs,a,domain,profile,transcripts,probe,baseline,diagnostics):
        self.store=store;self.manifest_blob=manifest_blob
        self.entry=identity(manifest_blob)
        need(store.b['generation']==7 and store.b['successor_entries']==[self.entry],'new_lifecycle_binding')
        self.inputs=inputs;self.a=a;self.domain=domain;self.profile=profile
        self.transcripts=transcripts;self.probe=probe;self.baseline=baseline
        self.diagnostics=Path(diagnostics);self.diagnostics.mkdir(parents=True,exist_ok=False);self.calls=0
    @contextmanager
    def state(self,tip):
        need(core.hex64(tip),'trusted_tip_required')
        need(identity(self.manifest_blob)==self.entry,'current_profile_identity')
        with self.store.tx() as db:
            state,actual,_,_=self.store.replay(db)
            need(actual==tip,'external_checkpoint_mismatch')
            yield state
    def _execute(self,mode,inc):
        need(type(mode) is str and mode in MODES and type(inc) is int and inc in self.transcripts,'launch_scope')
        self.calls+=1
        result=execute_case(self.inputs,self.a,self.domain,self.profile,*self.transcripts[inc],mode,self.probe,self.diagnostics/f'{self.calls:03d}')
        expected=[v for v in self.baseline if v['mode']==mode and v['incarnation']==inc]
        need(expected==[result],'new_successor_comparison')
        return result
    def diagnostic(self,tip,entry,mode,inc):
        with self.state(tip) as s:
            need(s['phase'] in ('QUARANTINE','ALERT','OBSERVED'),'diagnostic_not_available')
            need(entry==self.entry,'successor_profile')
            return self._execute(mode,inc)
    def activate(self,tip,controller,term,state,*,fixture_interrupt=False):
        with self.state(tip) as s:
            need(s['phase']=='GRAVE' and s['successor_selected'] is True and not s['leases'],'new_grave_not_selected')
            with controller._fence.use(controller._token) as group:
                need(group.domain.identity==self.domain.identity,'launch_domain')
            return controller.handover(transfer_name(self.entry,tip,term,state),term,state,fixture_interrupt=fixture_interrupt)
    def launch(self,tip,controller,term,entry,mode,inc):
        with self.state(tip) as s:
            need(s['phase']=='GRAVE' and s['successor_selected'] is True and not s['leases'],'new_grave_not_selected')
            f=controller._fence
            with f.use(controller._token) as group:
                need(f.tip==term,'launch_term_mismatch')
                need(group.domain.identity==self.domain.identity,'launch_domain')
                rec=json.loads(f.records[-1])
                need(len(f.records)>1 and rec['new']==transfer_name(self.entry,tip,rec['parent'],rec['state']) and f.name==rec['new'] and rec['parent']==r53.sha(f.records[-2]),'new_transfer_missing')
                need(entry==self.entry,'launch_profile_retired_or_unknown')
                with group.pin():
                    need(r53.sha(state_image(group))==rec['state'],'launch_transfer_state_changed')
                    return self._execute(mode,inc)
