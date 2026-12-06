"""R56: explicit stopped launch-port incarnations with retained R46 recovery.

R55 serve is unchanged. Reuse R46 RecoveryLog, live_group and recover_dead.
Only the trusted single-threaded host sees the actual wire channels. An
outstanding or ambiguous launch blocks recovery: nested R52 workers make
their own sessions, so the outer group's death alone is not sufficient.
"""
from pathlib import Path
from multiprocessing import get_context
import json,os,signal,subprocess,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r55'))
import launch_port as r55
from launch_port import setup,MODES,TERM,Channel,need,seal,sha,r22,admission
from recovery_service import RecoveryLog,RecoveryOwner,live_group,verify_log
from restart_service import root
from bound_archive import Held,Missing

RECEIPT='research/minimal_core/evidence/r55/independent-ci-47646779896-job-146073446111.json'
PIN='147039fbdc17dded038626381d5d05ef29b6a8b8'
RESULT='3442a43483018c96ea22bbe89d22d9f2c3d0f303ab4768615891a4e01b928f7f'
NAMES=('consumer.json','owner.json','obstruction.json')

def prior(repo,r55dir):
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R55_INDEPENDENT_MATCH_SCOPED_ONLY' and ev['independent']['conclusion']=='success' and
         ev['result']['result_sha256']==RESULT and ev['result']['transfer_tip']==TERM and
         ev['result']['scoped_byte_port'] and ev['result']['raw_host_obstruction'] and
         not ev['result']['global_old_route_revocation'],'R55_scope')
    need({p.name for p in Path(r55dir).iterdir()}==set(NAMES),'R55_inventory')
    d={}
    for n in NAMES:
        b=(Path(r55dir)/n).read_bytes()
        need(sha(b)==ev['independent']['artifact']['members']['normal-replay/'+n],'R55_member:'+n)
        d[n]=json.loads(b)
    c=d['consumer.json'];o=d['owner.json']
    need(len(c['actual'])==8 and o['stop']==c['final'] and
         c['final']['completed']==8 and c['final']['denied']==27 and
         c['final']['old_entry_calls']==0 and c['final']['term']==TERM and
         d['obstruction.json']==c['actual'][-1],'R55_observation')
    return d

def scope(repo_inputs,r55dir):
    d,a,domain,profile,probe,transcripts,old,new,source=setup(*repo_inputs)
    p=prior(repo_inputs[0],r55dir)
    need(p['consumer.json']['actual']==d['comparisons.json'] and
         p['obstruction.json']==d['boundary.json']['raw_owner_obstruction'],'R55_R54_exact')
    # Separate namespace from R52's historical transcript. R45 grammar is
    # reused only for boot reservations. R55 historical term is not a live
    # generation identity and remains unchanged across these new processes.
    scope_profile=sha(seal(['r56_launch_port_boot_reservations',RESULT,admission.TIP,new['sha256'],TERM]))
    return p,domain,scope_profile,new,old

def checked(raw,domain,scope_profile,tip):
    lines,policy,boots=verify_log(raw,domain,scope_profile,tip)
    need(policy==(domain.genesis(),) and all(json.loads(x)['kind']=='boot' for x in lines[1:]),
         'launch_reservations_only')
    return lines,policy,boots

def group_entry(inputs,r55dir,raw,tip,client,admin,survivor):
    os.setsid()
    child=None
    try:
        p,domain,scope_profile,_,_=scope(inputs,r55dir)
        _,_,n=checked(raw,domain,scope_profile,tip)
        need(n>0,'boot_reservation_required')
        if survivor:
            child=subprocess.Popen([sys.executable,'-c','import time; time.sleep(120)'])
        admin.send_bytes(seal(dict(ok=dict(transcript_tip=tip,incarnations=n,scope_profile=scope_profile))))
        r55.serve(inputs,client,admin)
    finally:
        if child is not None and child.poll() is None:
            child.terminate();child.wait(timeout=10)
        client.close();admin.close()

class Worker:
    def __init__(self,inputs,r55dir,raw,tip,survivor):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.client=Channel(r);self.admin=Channel(a)
        self.process=ctx.Process(target=group_entry,args=(inputs,r55dir,raw,tip,rs,as_,survivor))
        self.reservation=tip;self.confirmed=False;self.ready=None
        self.process.start();rs.close();as_.close();self.pgid=self.process.pid
    def disconnect(self):
        self.client.close();self.admin.close()

class Port:
    """A host-mediated generation-scoped port; raw IPC is not exposed."""
    def __init__(self,owner,worker):
        self._owner=owner;self._worker=worker;self.generation=worker.reservation
    def launch(self,generation,profile,mode,incarnation):
        o=self._owner;w=self._worker
        if o.worker is not w or not w.confirmed:raise Held('HOLD:inactive_launch_generation')
        need(generation==self.generation==o.log.tip,'launch_generation_mismatch')
        need(profile==o.new['sha256'],'launch_profile_retired_or_unknown')
        need(type(mode) is str and mode in MODES and type(incarnation) is int and incarnation in (1,20),'launch_scope')
        if o.pending:raise Held('HOLD:launch_outcome_unresolved')
        # A transport loss or unexpected result cannot clear this marker.
        # The old service may have started a separate R52 process group.
        o.pending=True
        v=w.client.request('launch',dict(term=TERM,profile=profile,mode=mode,incarnation=incarnation))
        expected=[x for x in o.prior['consumer.json']['actual'] if x['mode']==mode and x['incarnation']==incarnation]
        need(expected==[v] and v['stopped'],'launch_result_exact')
        o.completed+=1;o.pending=False
        return v

class Owner(RecoveryOwner):
    """Single retained host; no automatic retry or recovery of ambiguous launch."""
    def __init__(self,inputs,r55dir,path):
        self.prior,domain,scope_profile,self.new,self.old=scope(inputs,r55dir)
        raw=root(domain,scope_profile)
        super().__init__(inputs,RecoveryLog(path,domain,scope_profile,raw+b'\n',sha(raw)))
        self.r55dir=r55dir;self.pending=False;self.completed=0
    def configure(self,*args):
        raise Held('HOLD:launch_reservations_only')
    def start(self,*,fixture_survivor=False):
        self.stopped()
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        raw,_=self.log.checked();_,_,n=checked(raw,self.log.domain,self.log.profile,self.log.tip)
        self.log.append('boot',dict(incarnation=n+1))
        raw,_=self.log.checked()
        w=Worker(self.inputs,self.r55dir,raw,self.log.tip,fixture_survivor);self.worker=w
        att=w.admin._receive()
        need(att==dict(transcript_tip=self.log.tip,incarnations=n+1,scope_profile=self.log.profile),'boot_reservation_binding')
        ready=w.admin._receive()
        need(ready==self.prior['owner.json']['ready'],'R55_ready_exact')
        # Shape required by the existing R46 recover_dead contract, with
        # the actual historical R54 term and the separate reservation.
        w.ready=dict(transcript_tip=self.log.tip,incarnations=n+1,state=dict(term=ready['term']),port=ready)
        need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
        w.confirmed=True;self.completed=0
        return Port(self,w),w.ready
    def stop(self):
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        w=self.worker;need(w is not None and w.confirmed,'worker_identity_unconfirmed')
        v=w.admin.request('stop',[])
        w.process.join(15)
        need(w.process.exitcode==0 and not live_group(w.pgid),'worker_group_stop_unconfirmed')
        need(v==dict(w.ready['port'],completed=self.completed),'stop_status_exact')
        w.disconnect();self.last=w.ready;self.worker=None
        return dict(reservation=w.reservation,incarnation=w.ready['incarnations'],status=v,group_nonrunning=True)
    def recover_dead(self):
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        return super().recover_dead()
    def dispose_fixture(self):
        # Explicit test teardown, never a permission to restart an unknown
        # worker or an ambiguous separate R52 process group.
        w=self.worker
        if w is None:return
        if w.confirmed and w.pgid==w.process.pid and live_group(w.pgid):
            os.killpg(w.pgid,signal.SIGKILL)
        elif w.process.is_alive():w.process.kill()
        w.process.join(10);w.disconnect()
