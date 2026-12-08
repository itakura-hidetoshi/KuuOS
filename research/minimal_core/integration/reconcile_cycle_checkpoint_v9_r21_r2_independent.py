"""Independent R21 R2 checkpoint bytes and live read-host reconciliation.
Original R16/R46/R44 mechanisms are exercised, not replaced. The reference
record and reservation bytes are constructed separately. Fixture only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict,replace
from pathlib import Path
from hashlib import sha256
import json,signal,sys,tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def write(path,raw):
    with path.open('xb') as f:f.write(raw)

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r46'))
    from recovery_service import RecoveryLog,live_group
    from terminal_read import AuthenticatedArchive
    from monotone_read import domain_for
    from restart_service import root
    from bound_archive import Held
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CyclePoint,CYCLE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Owner,restore_anchor,POLICY_HOST,REVOKE
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    p=c/'evidence/integration/reassembly-v9-r21-cycle-checkpoint-r2'
    previous=json.loads((p/'receipt.json').read_bytes())
    need(previous['status']=='SCOPED_REASSEMBLY_V9_R21_R2_CYCLE_CHECKPOINT_PASS','prior_scope')
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    receipt=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();invraw=(e/'normal/root-inventory.json').read_bytes()
    need(h(archive)==ARCHIVE and h(invraw)==INVENTORY,'archive_pins')
    inv=json.loads(invraw);plan=receipt['stages'][-1]['choice']
    active=tuple(sorted(inv['case_parents']))
    initial=CyclePoint(POLICY_HOST,0,'genesis',active,(),h(seal(plan)))
    initial_dict=asdict(initial)
    initial_id=h(seal(initial_dict))
    successor={**initial_dict,'epoch':1,'previous':initial_id,'revoked':[REVOKE]}
    img=distill_history.restore(archive,ARCHIVE,receipt['original_image_sha256'])
    exact={k:memory_image.unpack(img,k,v['sha256']) for k,v in inv['roots'].items()}
    need(len(exact)==228 and len(img['objects'])==897,'eager_reference')
    old=c/'memoryos/data';auth=AuthenticatedArchive(repo,old/'r21',old/'r23');domain=domain_for(auth.archive)
    profile=h(seal([CYCLE,ARCHIVE,INVENTORY,'r21-r2-boot-reservations',initial_id]))
    first=root(domain,profile)
    # Independent reservation-chain construction, not RecoveryLog.prepare.
    lines=[first]
    for i in range(1,4):
        lines.append(seal(dict(seq=i,parent=h(lines[-1]),kind='boot',data=dict(incarnation=i))))
    prefixes=[b'\n'.join(lines[:i+1])+b'\n' for i in range(4)]
    tips=list(map(h,lines))
    def expected_record(point,seq,parent,reservation_index):
        sc=dict(schema='r21-r2-cycle-checkpoint-v1',cycle=CYCLE,archive=ARCHIVE,
                inventory=INVENTORY,policy_host=POLICY_HOST,reservation_profile=profile,
                reservation=tips[reservation_index])
        v=dict(schema='r16_paired_checkpoint_v1',sequence=seq,parent=parent,scope=sc,
               transcript_sha256=h(prefixes[reservation_index]),state=dict(point=point,plan=plan),
               receipts=[],rows=[],authority=False,execution_permission=False)
        raw=seal(v)+b'\n'
        return dict(pin=h(raw),sequence=seq,parent=parent,reservation=tips[reservation_index],
                    transcript_sha256=h(prefixes[reservation_index])),raw
    a0,b0=expected_record(initial_dict,0,None,0)
    a1,b1=expected_record(successor,1,a0['pin'],1)
    parents=inv['case_parents'];held_cases={REVOKE};front=[REVOKE]
    for source in front:
        for child,ps in parents.items():
            if source in ps and child not in held_cases:
                held_cases.add(child);front.append(child)
    need(sum(k.split('/',1)[0] in held_cases for k in exact)==61,'independent_closure')
    safe='source-matched/debt.json'
    results=[];refusals=[];decisions=reads=held=0;cross_case_ticket=None
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def inspect(port,revoked):
        nonlocal decisions,reads,held
        counts=dict(reads=0,held=0)
        for key,expected in sorted(exact.items()):
            decisions+=1
            if revoked and key.split('/',1)[0] in held_cases:
                try:port.validate(key)
                except Held as ex:need(str(ex)=='HOLD:revoked_dependency','revoked_contract')
                else:raise ValueError('revoked_root:'+key)
                counts['held']+=1;held+=1
            else:
                evidence=port.validate(key)
                need(evidence['address']==key and evidence['content']==h(expected) and
                     evidence['execution_permission'] is False,'evidence_binding')
                need(port.read(key,evidence)==expected,'exact_root:'+key)
                counts['reads']+=1;reads+=1
        return counts
    out.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory(prefix='r21-r2-independent-') as tmp:
        for i,accept in enumerate((False,True)):
            name='after_accept' if accept else 'before_accept'
            t=Path(tmp)/name;t.mkdir();store=t/'objects';store.mkdir()
            log=RecoveryLog(t/'reservations.jsonl',domain,profile,prefixes[0],tips[0])
            owner=Owner(archive,invraw,store,log,initial,plan)
            try:
                need(asdict(owner.genesis)==a0 and (store/(a0['pin']+'.json')).read_bytes()==b0,'genesis_bytes')
                p1,r1=owner.start()
                need(log.checked()[0]==prefixes[1] and log.tip==tips[1],'first_reservation_bytes')
                initial_reads=inspect(p1,False)
                ticket=p1.validate(safe)
                if cross_case_ticket is None:cross_case_ticket=ticket
                else:
                    need(ticket['point']==cross_case_ticket['point'],'same_fixture_term')
                    deny('same_term_foreign_secret',lambda:p1.read(safe,cross_case_ticket),'stale_or_wrong_read_evidence')
                deny(name+':read_channel_prepare',lambda:owner.worker.reader.request('prepare_candidate',[]),'read_operation_not_allowed')
                candidate=owner.prepare_candidate()
                need(asdict(candidate)==a1 and (store/(a1['pin']+'.json')).read_bytes()==b1,'candidate_bytes')
                need(owner.anchor==owner.genesis,'not_automatically_accepted')
                deny(name+':prepared_read',lambda:p1.validate(safe),'cycle_candidate_pending')
                if accept:
                    owner.accept_candidate(candidate)
                    deny(name+':duplicate_accept',lambda:owner.accept_candidate(candidate),'external_acceptance')
                chosen=a1 if accept else a0
                need(asdict(owner.anchor)==chosen,'external_pin')
                # Reject tampering in a separate disposable copy; original
                # accepted and candidate objects are never modified.
                fake=t/'tampered';fake.mkdir()
                write(fake/(a0['pin']+'.json'),b0)
                write(fake/(a1['pin']+'.json'),b1+b' ')
                deny(name+':tampered_checkpoint',lambda:restore_anchor(fake,candidate,owner.genesis,
                    domain,profile,prefixes[1],tips[1]),'checkpoint_byte_pin')
                w=owner.worker;need(w.confirmed and w.process.is_alive(),'observed_live')
                w.process.kill();w.process.join(15)
                need(w.process.exitcode==-signal.SIGKILL and not live_group(w.pgid),'actual_death')
                death=owner.recover_dead()
                need(death==previous['cases'][i]['death'],'death_reference')
                deny(name+':dead_port',lambda:p1.validate(safe),'inactive_cycle_generation')
                # Different real prefix interruption positions from R2 Sandbox.
                suffix=lines[2]+b'\n';cut=1 if not accept else len(suffix)-1
                deny(name+':interrupted_reservation',lambda:log.append('boot',dict(incarnation=2),fixture_cut=cut),'injected_append_interruption')
                need((t/'reservations.jsonl').read_bytes()==prefixes[1]+suffix[:cut],'actual_partial_bytes')
                deny(name+':pending_boot',owner.start,'pending_transcript_append')
                need(log.recover()==tips[2] and log.checked()[0]==prefixes[2],'exact_prefix_recovery')
                p3,r3=owner.start()
                need(log.checked()[0]==prefixes[3] and log.tip==tips[3],'third_reservation_bytes')
                expected_point={**(successor if accept else initial_dict),
                    'host':'r21-r2-boot:'+tips[3],'epoch':(1 if accept else 0)+3,
                    'previous':h(seal(successor if accept else initial_dict))}
                need(r3['state']['term']==h(seal(expected_point)) and r3['anchor']==chosen,'independent_boot_term')
                deny(name+':old_ticket',lambda:p3.read(safe,ticket),'stale_or_wrong_read_evidence')
                recovered=inspect(p3,accept)
                need(initial_reads==previous['cases'][i]['initial'] and
                     recovered==previous['cases'][i]['recovered'] and
                     r3['state']['term']==previous['cases'][i]['recovered_term'],'sandbox_case_exact')
                need(owner.stop()==r3,'observed_stop')
                need(len(list(store.iterdir()))==2 and
                     (store/(a0['pin']+'.json')).read_bytes()==b0 and
                     (store/(a1['pin']+'.json')).read_bytes()==b1,'all_immutable_bytes')
                d=out/name;d.mkdir()
                write(d/'genesis.json',b0);write(d/'candidate.json',b1)
                write(d/'reservations.jsonl',log.checked()[0])
                write(d/'external-anchor.json',seal(chosen)+b'\n')
                results.append(dict(case=name,selected=chosen,actual_death=death,initial=initial_reads,
                    recovered=recovered,interruption_cut=cut,term=r3['state']['term'],
                    genesis_sha256=h(b0),candidate_sha256=h(b1),transcript_sha256=h(prefixes[3])))
            finally:owner.dispose_fixture()
    need((decisions,reads,held)==(912,851,61) and len(refusals)==16,'independent_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R2_INDEPENDENT_PASS',cases=results,
        root_decisions=decisions,exact_reads=reads,revoked_refusals=held,refusals=refusals,
        independent_checkpoint_byte_comparisons=4,independent_reservation_chains=2,
        actual_read_host_deaths=2,fresh_recoveries=2,foreign_same_term_ticket_refused=True,
        retained_supervisor=True,external_supervisor_loss_recovered=False,R52_boot_connected=False,
        pending_ticket_restored=False,full_integration=False,formal_descent=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    write(out/'result.json',seal(result)+b'\n')
    print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
