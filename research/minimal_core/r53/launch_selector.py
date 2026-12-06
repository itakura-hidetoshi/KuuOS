"""R53 scoped retirement of old stopped-service ingress profiles.

The R52 common service still imports the old bootstrap algorithms.
Only four logical launch profiles are candidates for GRAVE. This
selector never returns a live endpoint. It runs isolated historical
shadow cases under one retained lifecycle tip and transaction.
"""
from pathlib import Path
from contextlib import contextmanager
import json,os,signal,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r52'))
import common_service as common
from common_service import (MODES,TIP,GraveArchive,r22,need,seal,sha,verify_report)
from terminal_read import core
from recovery_service import live_group
from test_scoped_selector import probe,value_image
from test_grave_transfer import reterm

RECEIPT='research/minimal_core/evidence/r52/independent-ci-47637699199-job-146044597961.json'
PIN='e71e3d7873aa6cc31684911859d40a1fa6f3b9c3'
RESULT='b6cc5fb3d39aab37c9bc6711ef04eacb6892a79f6eaaca4843a1f2bf773eddcb'
PRIOR_TIP='bafa2cf2061ecd7bf65fa4d24ef76abf5436249d1afdf35c080ddc6d6359b9d6'
BASE=Path('research/minimal_core')

def certified_inputs(repo,directory,domain,profile):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R52_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and ev['result']['result_sha256']==RESULT and
         ev['result']['final_transcript_tip']==PRIOR_TIP and ev['result']['legacy_comparisons']==8,
         'R52_identity')
    names=('comparisons.json','legacy-matches.json','death-observation.json','continuation.jsonl','continuation-observation.json')
    need({p.name for p in Path(directory).iterdir()}==set(names),'R52_inventory')
    data={}
    for n in names:
        raw=(Path(directory)/n).read_bytes()
        need(sha(raw)==ev['independent']['artifact']['members']['normal-replay/'+n],'R52_member:'+n)
        data[n]=raw
    raw=data['continuation.jsonl'];lines=raw.splitlines()
    obs=json.loads(data['continuation-observation.json'])
    need(len(lines)==28 and [v['incarnations'] for v in obs]==[19,20],'R52_observations')
    for v in obs:
        indexes=[i for i,row in enumerate(lines) if sha(row)==v['transcript_tip']]
        need(len(indexes)==1,'R52_tip_binding')
        verify_report(v,domain,profile,b''.join(row+b'\n' for row in lines[:indexes[0]+1]),v['transcript_tip'],'direct')
    need(obs[-1]['transcript_tip']==PRIOR_TIP,'R52_terminal')
    need(json.loads(data['legacy-matches.json'])==[dict(incarnation=i,mode=m) for i in (1,19) for m in MODES],'R52_legacy_inventory')
    need(json.loads(data['death-observation.json'])==dict(incarnation=19,reserved_tip=obs[0]['transcript_tip'],
         term=obs[0]['state']['term'],exitcode=-9,group_nonrunning=True,ready_observed=True),'R52_death_binding')
    return data,obs[-1],ev

def identities(repo):
    specs=(('sequential','r49/batch_boot.py','BatchWorker'),
           ('batch','r49/batch_boot.py','BatchWorker'),
           ('seed','r50/seeded_boot.py','SeedWorker'),
           ('direct','r51/direct_boot.py','DirectWorker'))
    source={p:sha((Path(repo)/BASE/p).read_bytes()) for p in sorted({p for _,p,_ in specs}|{'r52/common_service.py'})}
    old=[]
    for mode,p,entry in specs:
        body=dict(mode=mode,entry=entry,source=p,source_sha256=source[p],
                  execution_permission=False,authority_granted=False)
        old.append(dict(path='profile:r53/legacy/'+mode,sha256=sha(seal(body)),kind='logical_launch_profile',**body))
    body=dict(modes=list(MODES),entry='CommonWorker',source='r52/common_service.py',
              source_sha256=source['r52/common_service.py'],execution_permission=False,authority_granted=False)
    new=dict(path='profile:r53/successor/common_service',sha256=sha(seal(body)),kind='logical_launch_profile',**body)
    return old,new,source

def execute_case(inputs,a,domain,profile,raw,tip,mode,legacy,archived_probe):
    if legacy and mode in ('sequential','batch'):
        w=common.batch.BatchWorker(inputs,raw,tip,mode)
        check=lambda:common.batch.confirm(w,domain,profile,raw,tip,mode)
    elif legacy and mode=='seed':
        w=common.seed.SeedWorker(inputs,raw,tip)
        check=lambda:common.seed.confirm(w,domain,profile,raw,tip)
    elif legacy and mode=='direct':
        w=common.direct.DirectWorker(inputs,raw,tip)
        check=lambda:common.direct.confirm(w,domain,profile,raw,tip)
    else:
        need(not legacy and mode in MODES,'launch_mode')
        w=common.CommonWorker(inputs,raw,tip,mode)
        check=lambda:common.confirm(w,domain,profile,raw,tip,mode)
    try:
        ready=check()
        keys=tuple(sorted(a.inventory()))
        v=w.read.call('immediate',keys)
        q=ready['state'];blocked=a.codec.affected(a.graph(),q['revoked'])
        allowed=tuple(k for k in keys if a.binding(k).origin not in blocked and
            q['contexts'][k.split('/')[0]] in ('all',k.split('/')[1]))
        need(tuple(k for k,_ in v[2])==allowed and len(v[1])==25-len(allowed) and not v[3] and
             all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'read_partition')
        detail=dict(immediate=value_image(v))
        if ready['incarnations']==1:
            p=probe(w.read.call,keys,a)
            need(p==reterm(archived_probe,archived_probe[0]['result'][1]['term'],q['term']),'probe58')
            detail['probe']=p
        need(w.admin.request('status',[])==ready,'status_exact')
        need(w.stop()==ready and not live_group(w.pgid),'case_stop')
        return dict(incarnation=ready['incarnations'],mode=mode,allowed=len(allowed),held=25-len(allowed),
            ready_sha256=sha(seal(ready)),read_sha256=sha(seal(detail)),stopped=True)
    finally:
        if w.process.is_alive():
            # Only this explicitly created fixture process group.
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
            w.process.join(10)
        w.disconnect()

class Selector:
    """Local lifecycle scope; no published worker or arbitrary callback."""
    def __init__(self,store,old,new,inputs,a,domain,profile,transcripts,probe):
        need(store.b['old_targets']==old and store.b['successor_entries']==[new],'selector_basis')
        self.store=store;self.old=old;self.new=new;self.inputs=inputs;self.a=a
        self.domain=domain;self.profile=profile;self.transcripts=transcripts;self.probe=probe
    @contextmanager
    def state(self,expected_tip):
        need(core.hex64(expected_tip),'trusted_tip_required')
        with self.store.tx() as db:
            state,tip,_,_=self.store.replay(db)
            need(tip==expected_tip,'external_checkpoint_mismatch')
            yield state
    def _run(self,mode,inc,legacy):
        need(mode in MODES and type(inc) is int and inc in self.transcripts,'launch_scope')
        raw,tip=self.transcripts[inc]
        return execute_case(self.inputs,self.a,self.domain,self.profile,raw,tip,mode,legacy,self.probe)
    def legacy(self,tip,profile,lease,mode,inc):
        with self.state(tip) as state:
            need(state['phase'] in ('ACTIVE','FADE'),'old_ingress_closed')
            need(profile in self.old and state['leases'].get(lease)==profile,'old_lease_binding')
            need(profile['mode']==mode,'profile_contract')
            return self._run(mode,inc,True)
    def diagnostic(self,tip,profile,mode,inc):
        with self.state(tip) as state:
            need(state['phase'] in ('QUARANTINE','ALERT','OBSERVED'),'diagnostic_not_available')
            need(profile==self.new,'successor_profile')
            return self._run(mode,inc,False)
    def successor(self,tip,profile,mode,inc):
        with self.state(tip) as state:
            need(state['phase'] in ('OBSERVED','GRAVE') and state['successor_selected'] is True,'successor_not_selected')
            need(profile==self.new,'successor_profile')
            return self._run(mode,inc,False)
