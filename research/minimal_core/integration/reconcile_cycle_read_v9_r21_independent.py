"""Independent comparison of R21 R1 cycle reads and actual R41 scalar reads.
Fixture host only; no external action, new canonical writer, GRAVE coercion,
or R52 boot integration. Preserve both read domains and exact failure modes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import replace, asdict
from pathlib import Path
from hashlib import sha256
from threading import Lock, Thread
from hmac import new
import json, secrets, sys, tempfile

def need(ok,k):
    if not ok: raise ValueError(k)
def h(b): return sha256(b).hexdigest()
def seal(x): return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def blob(b): return __import__('hashlib').sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def run(repo,out):
    sys.path.append(str(repo))
    c=repo/'research/minimal_core'
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import (
        CyclePoint,CycleEvidence,CycleReadKernel,DomainReadBoundary,DomainEvidence,
        CYCLE,GRAVE,Held,Missing,Conflict)
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    p=e/'receipt.json'; raw=p.read_bytes()
    need(blob(raw)=='fd8d91489911bdafa4ac3e15039ea34b98bba84e','R19_receipt')
    receipt=json.loads(raw); invraw=(e/'normal/root-inventory.json').read_bytes()
    archive=(e/'normal/archive.json').read_bytes(); inv=json.loads(invraw)
    need(h(invraw)==receipt['files']['normal/root-inventory.json'] and
         h(archive)==receipt['lazy_sha256'],'archive_pins')
    # Eager full-image decoder, independent of R20's selective Table/History.
    image=distill_history.restore(archive,receipt['lazy_sha256'],receipt['original_image_sha256'])
    reference={k:memory_image.unpack(image,k,v['sha256']) for k,v in inv['roots'].items()}
    need(len(reference)==228 and len(image['objects'])==897,'reference_domain')
    need(all(h(b)==inv['roots'][k]['sha256'] for k,b in reference.items()),'all_reference_bytes')
    parents=inv['case_parents']; keys=tuple(sorted(reference))
    def affected(seed):
        seen=set(seed); frontier=list(seed)
        for node in frontier:
            for child,ps in parents.items():
                if node in ps and child not in seen:
                    seen.add(child);frontier.append(child)
        return seen
    class Host:
        def __init__(self):
            self.lock=Lock();self.point=None;self.plan=None
        def publish(self,active,plan,revoked=()):
            with self.lock:
                old=self.point;self.plan=plan
                self.point=CyclePoint('independent-local-host',
                    0 if old is None else old.epoch+1,
                    'genesis' if old is None else h(seal(asdict(old))),
                    tuple(sorted(active)),tuple(sorted(revoked)),h(seal(plan)))
        @contextmanager
        def pin(self):
            with self.lock: yield self.point,self.plan
    host=Host(); stages=receipt['stages']
    host.publish(stages[0]['active'],stages[0]['choice'])
    secret=secrets.token_bytes(32)
    initial=h(seal(asdict(host.point)))
    kernel=CycleReadKernel(archive,invraw,host.pin,initial,secret)
    # Authenticate original legacy archive with the unchanged R34 constructor,
    # then use the real R41 kernel and R37 fence, not a fake scalar provider.
    sys.path.insert(0,str(c/'r41'))
    from read_kernel import ReadKernel
    from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
    from monotone_read import Projection,domain_for
    from coordinator_transfer import CoordinatorFence
    old_data=c/'memoryos/data'
    auth=AuthenticatedArchive(repo,old_data/'r21',old_data/'r23')
    old=auth.archive; old_keys=tuple(sorted(old.inventory()))
    need(len(old_keys)==25 and not set(keys)&set(old_keys),'domain_addresses')
    need(not {h(b) for b in reference.values()} &
        {v['sha256'] for v in old.inventory().values()},'domain_content_separation')
    refusals=[];rows=[];old_reads=0;checks=0;macs=0;cycle_reads=0
    def deny(name,fn,kind,reason):
        try:fn()
        except kind as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    with tempfile.TemporaryDirectory(prefix='r21-independent-') as tmp:
        t=Path(tmp);domain=domain_for(old)
        paths={k:provision_research_copy(t/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        originals={k:h(p.read_bytes()) for k,p in paths.items()}
        projection=Projection.provision(t/'projection.sqlite',domain)
        with CoordinatorFence(domain) as fence:
            controller=fence.controller()
            legacy=ReadKernel(auth,paths,projection,controller)
            port=DomainReadBoundary(legacy,kernel)
            for k in old_keys:
                direct=legacy.scalar_validate(k);ticket=port.validate(GRAVE,k)
                need(ticket.inner==direct and port.read(GRAVE,k,ticket)==old.restore(k),'legacy_exact:'+k)
                old_reads+=1
            old_ticket=port.validate(GRAVE,old_keys[0])
            key='source-divergent/debt.json';initial_ticket=port.validate(CYCLE,key)
            deny('legacy_ticket_to_cycle',lambda:port.read(CYCLE,key,old_ticket),Held,'domain_evidence')
            deny('cycle_ticket_to_legacy',lambda:port.read(GRAVE,old_keys[0],initial_ticket),Held,'domain_evidence')
            deny('wrapped_legacy_ticket',lambda:kernel.scalar_read(key,old_ticket.inner),Held,'stale_or_wrong')
            for name,value in [('point','0'*64),('address','other'),('content','0'*64),
                               ('mac','0'*64),('domain',GRAVE),('execution_permission',True)]:
                deny('changed_'+name,lambda name=name,value=value:kernel.scalar_read(
                    key,replace(initial_ticket.inner,**{name:value})),Held,'stale_or_wrong')
            for i,stage in enumerate(stages):
                active=set(stage['active'])
                if i:host.publish(active,stage['choice'])
                count=held=0;point=h(seal(asdict(host.point)))
                for k in keys:
                    checks+=1
                    if k.split('/',1)[0] not in active:
                        try:port.validate(CYCLE,k)
                        except Held as ex:need(str(ex)=='HOLD:inactive_context','inactive_contract');held+=1
                        else:raise ValueError('inactive_allowed:'+k)
                        continue
                    evidence=port.validate(CYCLE,k)
                    expected=new(secret,seal([CYCLE,point,k,h(reference[k]),False]),'sha256').hexdigest()
                    need(evidence==DomainEvidence(CYCLE,k,CycleEvidence(point,k,h(reference[k]),expected)),'independent_mac:'+k)
                    macs+=1
                    need(port.read(CYCLE,k,evidence)==reference[k],'independent_eager:'+k)
                    count+=1;cycle_reads+=1
                need(count==stage['root_count'] and count+held==228,'stage_partition')
                rows.append(dict(stage=i,context=stage['context'],reads=count,inactive=held))
                if i==5:
                    deny('old_epoch_after_reactivation',lambda:port.read(CYCLE,key,initial_ticket),Held,'stale_or_wrong')
            # Independent closure from source adjacency, checked against actual
            # root decisions after every monotone single-case revocation.
            revoked=set();revoke_rows=[];active=set(parents);plan=stages[-1]['choice']
            for owner in sorted(parents, key=lambda x:(not x.startswith('source-'),x)):
                revoked.add(owner);host.publish(active,plan,revoked)
                held_cases=affected(revoked);ok=bad=0
                with kernel.frame() as frame:
                    for k in keys:
                        checks+=1
                        if k.split('/',1)[0] in held_cases:
                            try:frame.validate(k)
                            except Held as ex:need(str(ex)=='HOLD:revoked_dependency','revoked_contract');bad+=1
                            else:raise ValueError('revoked_allowed:'+k)
                        else:
                            need(frame.read(*k.split('/',1))==reference[k],'unaffected_bytes:'+k);ok+=1
                    need(ok+bad==228,'revocation_partition')
                revoke_rows.append(dict(seed=owner,reads=ok,held=bad))
            need(revoke_rows[-1]['held']==228,'all_revoked')
            # The real legacy kernel must remain unchanged after new-domain
            # context/revocation changes; no implied global causal overlay.
            for k in old_keys:
                evidence=port.validate(GRAVE,k)
                need(port.read(GRAVE,k,evidence)==old.restore(k),'legacy_unchanged:'+k)
                old_reads+=1
            need(port.read(GRAVE,old_keys[0],old_ticket)==old.restore(old_keys[0]),'legacy_ticket_unchanged')
            with kernel.frame() as frame:
                errors=[]
                def other_thread():
                    try:frame.validate(key)
                    except Held as ex:errors.append(str(ex))
                t1=Thread(target=other_thread);t1.start();t1.join()
                need(errors==['HOLD:frame_expired'],'cross_thread_frame')
            need(originals=={k:h(p.read_bytes()) for k,p in paths.items()},'legacy_bytes_unchanged')
    kernel.close()
    need(old_reads==50 and len(rows)==7 and macs==517 and cycle_reads==517 and checks==4104,'counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R1_INDEPENDENT_PASS',
        roots=228,objects=897,legacy_roots=25,legacy_reads=old_reads,cycle_reads=cycle_reads,
        independent_mac_checks=macs,root_decisions=checks,stages=rows,revocations=revoke_rows,
        refusals=refusals,cross_thread_refused=True,actual_legacy_R41_scalar_connected=True,
        R52_boot_connected=False,external_host_fixture=True,global_revocation_certified=False,
        formal_descent=False,full_integration=False,production_authority=False,
        execution_permission=False,source_retirement=False)
    with out.open('xb') as f:f.write(seal(result)+b'\n')
    print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
