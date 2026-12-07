"""Adaptive v8 R3: distinct generation-scoped bounded research launch port.

Reuse R2 Gate, R22/R37, R44 byte codec, R45 reservation grammar and R46
observed-death recovery. No historical live credential is restored.
Single trusted fixture host; no production or arbitrary code execution.
"""
import json,os,signal,sqlite3,subprocess,sys,tempfile
from pathlib import Path
from contextlib import ExitStack
from multiprocessing import get_context
from multiprocessing.connection import wait
from unittest.mock import patch
from .inputs import HERE,CORE,blob,h,seal,need
from . import verify_successor_v8_r2_independent as prior2
from . import successor_profile as sp
from . import verify_launch_bridge_v8 as v8
from coordinator_transfer import CoordinatorFence
from bounded_service import Channel,MAX_MESSAGE,parse,fields,string
from recovery_service import RecoveryLog,RecoveryOwner,live_group
from restart_service import root
from bound_archive import Held,Missing

PRE=HERE/'evidence/adaptive-v8-r2-independent'
R2_RECEIPT='b8f8b3422f7162d57d63b5a092dea963991c35f6'
RESULT=prior2.RESULT
GRAVE=prior2.GRAVE
HISTORICAL_TERM=prior2.TERM
MANIFEST_PIN=prior2.r2.MANIFEST_PIN
r22=sp.r22;core=sp.core;r53=sp.r53
MODES=sp.MODES
SOURCE_PINS={
    'memoryos/successor_profile.py':'12be2544451bcdd2e695e1f66f56032ad4281f12',
    'memoryos/verify_successor_v8_r2_independent.py':'19350288dcae5ffe3eaaf5e43e0a8274dfa99fd2',
    'r22/lifecycle_common.py':'2724d61bf605936d6fed48715a5c9215791dc265',
    'r37/coordinator_transfer.py':'a0eabf3d2d567d083b966a2c26db32f4af99f806',
    'r44/bounded_service.py':'f9056422c9439f8e79f5badb2916118698f1f38c',
    'r45/restart_service.py':'31f6cb977b2730a1392fe4340975ea18f4976ad6',
    'r46/recovery_service.py':'bc32ecaf26f01ff159e78fe1a386da596df417d7',
    'r56/launch_recovery.py':'8e7b1cea9abd986bb1e64a6c70fad2a342299c40',
}
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):
    with Path(p).open('xb') as f:f.write(seal(x)+b'\n')
def verify_prior(port_pin):
    need(blob(Path(__file__))==port_pin,'new_port_source_pin')
    need(all(blob(CORE/k)==v for k,v in SOURCE_PINS.items()),'port_dependency_pins')
    prior2.verify_prior()
    need(blob(PRE/'receipt.json')==R2_RECEIPT,'R2_independent_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['status']=='SCOPED_ADAPTIVE_V8_R2_INDEPENDENT_PASS' and rec['tested_head']=='038e27605d8dac2ad73134d3cba0445747ae9774' and rec['profile_sha256']==prior2.PROFILE and rec['grave_tip']==GRAVE and rec['transfer_tip']==HISTORICAL_TERM,'R2_independent_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==105 and actual['result.json']==RESULT,'R2_independent_bytes')
    need(rec['operational_successor_authorized'] is False and rec['r55_r56_new_profile_connected'] is False and rec['retained_cost_objections']==12,'R2_scope')
    entry=sp.identity(MANIFEST_PIN);basis=read(PRE/'basis.json');mem=read(PRE/'memorial.json');meta=read(PRE/'archive-identity.json');journal=(PRE/'journal.jsonl').read_bytes()
    need(entry==read(PRE/'profile.json') and entry['sha256']==prior2.PROFILE and basis['successor_entries']==[entry],'R2_profile')
    need(meta['terminal_tip']==GRAVE and meta['basis_sha256']==h(core.seal(basis)) and meta['archive_sha256']==h(journal) and meta['rows']==len(journal.splitlines())==10,'R2_archive')
    archive=dict(mode='new',basis=basis,policy=meta['policy'],keyprefix=meta['keyprefix'],raw=journal,tip=GRAVE,memorial=mem,archive_sha256=meta['archive_sha256'],rows=10)
    restored=r22.restore(archive)
    need(restored['state']['phase']=='GRAVE' and restored['state']['memorial']==mem and restored['admission_allowed'] is False,'R2_readonly_replay')
    need(mem['generation']==7 and len(mem['prior_retired'])==16 and len(mem['retired'])==1 and mem['retired']==basis['old_targets'] and mem['prior_retired']==basis['prior_retired'] and mem['non_resurrection'] is True,'R2_retirement')
    transfer=read(PRE/'transfer.json');comparisons=read(PRE/'comparisons.json')
    need(len(transfer)==2 and h(seal(transfer[1]))==HISTORICAL_TERM and transfer[1]['parent']==h(seal(transfer[0])) and transfer[0]['state']==transfer[1]['state'],'R2_historical_transfer')
    need(comparisons['baseline']==comparisons['diagnostic']==comparisons['credentialed'] and len(comparisons['baseline'])==8,'R2_baseline')
    return dict(entry=entry,archive=archive,baseline=comparisons['baseline'],historical_transfer=transfer)

def setup(inputs,port_pin,purpose):
    need(purpose in ('wire','recovery','ambiguous'),'fixture_purpose')
    fixed=verify_prior(port_pin)
    d,a,domain,profile,probe,transcripts,old,previous,source=v8.bridge.r55.setup(*inputs)
    need(d['comparisons.json']==fixed['baseline'] and fixed['archive']['basis']['old_targets']==[previous],'R2_R54_comparison')
    need(domain.identity==fixed['historical_transfer'][0]['domain'],'R2_domain')
    # Purpose gives disjoint test reservation lineages; a reservation is
    # not the historical transfer term or a transferable credential.
    scope=h(seal(['adaptive-v8-r3-launch-reservations',purpose,RESULT,R2_RECEIPT,GRAVE,fixed['entry']['sha256'],port_pin]))
    return dict(**fixed,a=a,domain=domain,profile=profile,probe=probe,transcripts=transcripts,old=[previous]+old,scope=scope,source=source)

def rehydrate(path,archive):
    # The fixture keys and historical accepted times reconstruct exactly
    # the old bytes; this is not a new lifecycle decision or new approval.
    rows=[json.loads(x) for x in archive['raw'].splitlines()]
    clock=[rows[0]['accepted_at']]
    store=core.Ledger(path,archive['basis'],r22.keys(archive['keyprefix']),lambda:clock[0],expected_basis=h(core.seal(archive['basis'])))
    need(store.policy==archive['policy'],'lifecycle_policy')
    for row in rows:
        clock[0]=row['accepted_at']
        result=store.submit(core.seal(row['body']),row['tag'])
        need(result['status']=='COMMITTED' and result['tip']==row['ref'],'lifecycle_row_replay')
    need(r22.archive(store)==archive['raw'] and store.view(expected_tip=GRAVE)['state']['memorial']==archive['memorial'],'lifecycle_exact_replay')
    return store

def checked(raw,domain,scope,tip):
    return v8.bridge.r56.checked(raw,domain,scope,tip)

def expected_transfer(s,tip):
    state=s['historical_transfer'][0]['state']
    name='adaptive-v8-r3-fixture:'+tip
    old=dict(domain=s['domain'].identity,generation=0,parent=None,old=None,new=name,state=state,retired=[])
    parent=h(seal(old));new=sp.transfer_name(s['entry'],GRAVE,parent,state)
    rec=dict(domain=s['domain'].identity,generation=1,parent=parent,old=name,new=new,state=state,retired=[name])
    return [old,rec]

def ready_image(s,tip,n,port_pin):
    records=expected_transfer(s,tip)
    return dict(generation=tip,incarnations=n,scope_profile=s['scope'],term=h(seal(records[-1])),grave_tip=GRAVE,profile=s['entry']['sha256'],port_blob=port_pin,modes=list(MODES),completed=0,denied=0,old_entry_calls=0,old_credential_revoked=True,execution_permission=False,authority_granted=False)

def group_entry(inputs,port_pin,purpose,raw,tip,client,admin,survivor,diagnostic):
    os.setsid();child=None
    try:
        s=setup(inputs,port_pin,purpose);_,_,n=checked(raw,s['domain'],s['scope'],tip)
        need(n>0,'boot_reservation_required')
        diag=Path(diagnostic)/tip;diag.mkdir(parents=True,exist_ok=False)
        if survivor:child=subprocess.Popen([sys.executable,'-c','import time; time.sleep(120)'])
        with tempfile.TemporaryDirectory(prefix='v8-r3-ledger-') as tmp,CoordinatorFence(s['domain'],name='adaptive-v8-r3-fixture:'+tip) as fence:
            store=rehydrate(Path(tmp)/'g7.sqlite',s['archive'])
            gate=sp.Gate(store,MANIFEST_PIN,inputs[:4],s['a'],s['domain'],s['profile'],s['transcripts'],s['probe'],s['baseline'],diag/'workers')
            former=fence.controller();term,state=former.checkpoint()
            current=gate.activate(GRAVE,former,term,state);newterm,image=current.checkpoint()
            records=[json.loads(x) for x in fence.records]
            need(records==expected_transfer(s,tip) and newterm==h(seal(records[-1])) and image==state and newterm not in (HISTORICAL_TERM,v8.bridge.r55.TERM,tip),'fresh_generation_transfer')
            try:former.checkpoint()
            except Held as ex:need('inactive_coordinator' in str(ex),'old_credential_refusal')
            else:raise ValueError('old_credential_still_active')
            old_calls=[];completed=0;denied=0
            def forbidden(*a,**kw):old_calls.append('retired');raise RuntimeError('retired_entry')
            def status():
                need(current.checkpoint()==(newterm,image),'retained_checkpoint')
                need(store.view(expected_tip=GRAVE)['state']['phase']=='GRAVE' and r22.archive(store)==s['archive']['raw'],'retained_grave')
                return dict(ready_image(s,tip,n,port_pin),completed=completed,denied=denied,old_entry_calls=len(old_calls))
            with ExitStack() as stack:
                for cls in (r53.common.CommonWorker,r53.common.batch.BatchWorker,r53.common.seed.SeedWorker,r53.common.direct.DirectWorker):
                    stack.enter_context(patch.object(cls,'__init__',forbidden))
                first=status();write(diag/'ready.json',first);write(diag/'transfer.json',records)
                write(diag/'lifecycle.json',dict(grave_tip=GRAVE,archive_sha256=h(r22.archive(store)),rows=10,read_only_replay=True,authority=False))
                admin.send_bytes(seal(dict(ok=dict(transcript_tip=tip,incarnations=n,scope_profile=s['scope']))))
                admin.send_bytes(seal(dict(ok=first)))
                running=True
                while running:
                    for pipe in wait((client,admin)):
                        try:message=pipe.recv_bytes(MAX_MESSAGE)
                        except (EOFError,OSError):return
                        try:
                            q=parse(message);fields(q,('op','args'));op=string(q['op']);args=q['args']
                            if pipe is client:
                                need(op in ('status','launch'),'launch_operation_not_allowed')
                                if op=='status':
                                    need(args==[],'wire_arity');value=status()
                                else:
                                    fields(args,('generation','term','profile','mode','incarnation'))
                                    need(type(args['generation']) is str and args['generation']==tip,'launch_generation_mismatch')
                                    need(type(args['term']) is str and args['term']==newterm,'launch_term_mismatch')
                                    need(type(args['profile']) is str and args['profile']==s['entry']['sha256'],'launch_profile_retired_or_unknown')
                                    mode=string(args['mode']);inc=args['incarnation']
                                    need(mode in MODES and type(inc) is int and inc in s['transcripts'],'launch_scope')
                                    value=gate.launch(GRAVE,current,newterm,s['entry'],mode,inc);completed+=1
                            else:
                                need(op in ('status','stop'),'admin_operation_not_allowed')
                                need(args==[],'admin_arity');value=status()
                                if op=='stop':
                                    need(gate.calls==completed and not old_calls,'stop_launch_inventory')
                                    write(diag/'stop-status.json',value);running=False
                            reply=seal(dict(ok=value));need(len(reply)<=MAX_MESSAGE,'wire_reply_size')
                        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
                            if pipe is client:denied+=1
                            reply=seal(dict(error=[type(ex).__name__,str(ex)]))
                        pipe.send_bytes(reply)
                        if not running:break
                need(not old_calls and sp.identity(MANIFEST_PIN)==s['entry'],'retired_entries_and_source')
    finally:
        if child is not None and child.poll() is None:
            child.terminate();child.wait(timeout=10)
        client.close();admin.close()

class Worker:
    def __init__(self,inputs,port_pin,purpose,raw,tip,survivor,diagnostic):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.client=Channel(r);self.admin=Channel(a)
        self.process=ctx.Process(target=group_entry,args=(inputs,port_pin,purpose,raw,tip,rs,as_,survivor,diagnostic))
        self.reservation=tip;self.confirmed=False;self.ready=None
        self.process.start();rs.close();as_.close();self.pgid=self.process.pid
    def disconnect(self):
        self.client.close();self.admin.close()

class Port:
    def __init__(self,owner,worker):
        self._owner=owner;self._worker=worker;self.generation=worker.reservation;self.term=worker.ready['state']['term']
    def launch(self,generation,term,profile,mode,incarnation):
        o=self._owner;w=self._worker
        if o.worker is not w or not w.confirmed:raise Held('HOLD:inactive_launch_generation')
        need(generation==self.generation==o.log.tip,'launch_generation_mismatch')
        need(term==self.term==w.ready['state']['term'],'launch_term_mismatch')
        need(profile==o.new['sha256'],'launch_profile_retired_or_unknown')
        need(type(mode) is str and mode in MODES and type(incarnation) is int and incarnation in (1,20),'launch_scope')
        if o.pending:raise Held('HOLD:launch_outcome_unresolved')
        o.pending=True
        v=w.client.request('launch',dict(generation=generation,term=term,profile=profile,mode=mode,incarnation=incarnation))
        expected=[x for x in o.fixed['baseline'] if x['mode']==mode and x['incarnation']==incarnation]
        need(expected==[v] and v['stopped'],'launch_result_exact')
        o.completed+=1;o.pending=False
        return v

class Owner(RecoveryOwner):
    """Retained trusted host; no automatic retry of unresolved calls."""
    def __init__(self,inputs,port_pin,purpose,path,diagnostics):
        self.fixed=setup(inputs,port_pin,purpose);self.new=self.fixed['entry'];self.old=self.fixed['old']
        self.port_pin=port_pin;self.purpose=purpose
        self.diagnostics=Path(diagnostics);self.diagnostics.mkdir(parents=True,exist_ok=False)
        domain=self.fixed['domain'];scope=self.fixed['scope'];first=root(domain,scope)
        super().__init__(inputs,RecoveryLog(path,domain,scope,first+b'\n',h(first)))
        self.pending=False;self.completed=0;self.denied=0
    def configure(self,*args):raise Held('HOLD:launch_reservations_only')
    def start(self,*,fixture_survivor=False):
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        self.stopped()
        raw,_=self.log.checked();_,_,n=checked(raw,self.log.domain,self.log.profile,self.log.tip)
        self.log.append('boot',dict(incarnation=n+1));raw,_=self.log.checked()
        w=Worker(self.inputs,self.port_pin,self.purpose,raw,self.log.tip,fixture_survivor,self.diagnostics);self.worker=w
        att=w.admin._receive()
        need(att==dict(transcript_tip=self.log.tip,incarnations=n+1,scope_profile=self.log.profile),'boot_reservation_binding')
        ready=w.admin._receive()
        need(ready==ready_image(self.fixed,self.log.tip,n+1,self.port_pin),'generation_ready_exact')
        w.ready=dict(transcript_tip=self.log.tip,incarnations=n+1,state=dict(term=ready['term']),port=ready)
        need(os.getpgid(w.process.pid)==w.pgid and w.pgid!=os.getpgrp(),'fixture_group_identity')
        w.confirmed=True;self.completed=0;self.denied=0
        return Port(self,w),w.ready
    def stop(self):
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        w=self.worker;need(w is not None and w.confirmed,'worker_identity_unconfirmed')
        v=w.admin.request('stop',[]);w.process.join(15)
        need(w.process.exitcode==0 and not live_group(w.pgid),'worker_group_stop_unconfirmed')
        need(v==dict(w.ready['port'],completed=self.completed,denied=self.denied),'stop_status_exact')
        w.disconnect();self.last=w.ready;self.worker=None
        return dict(reservation=w.reservation,incarnation=w.ready['incarnations'],status=v,group_nonrunning=True)
    def recover_dead(self):
        if self.pending:raise Held('HOLD:launch_outcome_unresolved')
        return super().recover_dead()
    def dispose_fixture(self):
        return v8.bridge.r56.Owner.dispose_fixture(self)
