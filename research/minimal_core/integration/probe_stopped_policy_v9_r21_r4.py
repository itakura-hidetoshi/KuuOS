"""R21 R4 stopped unified policy, actual four-route read/boot and death.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from dataclasses import asdict, replace
from hashlib import sha256
import json, os, signal, sys, tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def closure(parents,roots):
    seen=set(roots);todo=list(roots)
    while todo:
        x=todo.pop()
        for child,ps in parents.items():
            if x in ps and child not in seen:seen.add(child);todo.append(child)
    return seen

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r52'))
    from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP,MODES
    from recovery_service import live_group
    from restart_service import root
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r4 import Authority,Owner
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();invraw=(e/'normal/root-inventory.json').read_bytes()
    need(h(archive)==ARCHIVE and h(invraw)==INVENTORY,'cycle_pins')
    inv=json.loads(invraw);image=distill_history.restore(archive,ARCHIVE,r['original_image_sha256'])
    ref={k:memory_image.unpack(image,k,v['sha256']) for k,v in inv['roots'].items()}
    old=c/'memoryos/data';inputs=(repo,old/'r21',old/'r23',old/'r42/normal-archive')
    a=AuthenticatedArchive(*inputs[:3]).archive;domain=domain_for(a)
    profile=GraveArchive.load(inputs[3]).verify(repo,TIP)[0]['sha256']
    oldref={k:a.restore(k) for k in sorted(a.inventory())}
    keys=sorted(ref);oldkeys=sorted(oldref)
    need(len(keys)==228 and len(oldkeys)==25 and not set(keys)&set(oldkeys),'domain_inventory')
    contexts={k:'all' for k in domain.labels};contexts['r18-initial']='memorial'
    old_rev=['r22-independent-g3:0'];old_held=closure(a.graph(),old_rev)
    old_allowed={k for k in oldkeys if (contexts[k.split('/')[0]]=='all' or
        k.endswith('/'+contexts[k.split('/')[0]])) and a.binding(k).origin not in old_held}
    cycle_held=closure(inv['case_parents'],['source-divergent'])
    cycle_allowed={k for k in keys if k.split('/',1)[0] not in cycle_held}
    need(len(old_allowed)==15 and len(cycle_allowed)==167,'reference_partition')
    source=c/'evidence/integration/reassembly-v9-r21-cycle-checkpoint-r2-independent'
    prior=json.loads((source/'receipt.json').read_bytes())
    need(prior['status']=='SCOPED_REASSEMBLY_V9_R21_R2_INDEPENDENT_PASS','R2_scope')
    before=next(x for x in prior['cases'] if x['case']=='before_accept')
    after=next(x for x in prior['cases'] if x['case']=='after_accept')
    need(before['genesis_sha256']==after['genesis_sha256'] and
         before['candidate_sha256']==after['candidate_sha256'] and
         before['transcript_sha256']==after['transcript_sha256'],'same_R2_lineage')
    d=source/'r21-r2-independent-normal'/'before_accept'
    out.mkdir(parents=True,exist_ok=False)
    refusals=[];rows=[];deaths=[];partial=0;reopens=0
    cycle_reads=cycle_denied=legacy_reads=legacy_denied=0
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def dispose(w):
        if w is None:return
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
        w.process.join(15);w.disconnect()
    def scan(port,domain_tag,allkeys,want,reference,chunk_size):
        got=[]
        for i in range(0,len(allkeys),chunk_size):
            chunk=allkeys[i:i+chunk_size]
            z=port.call(domain_tag,'immediate',chunk)
            allowed=[k for k in chunk if k in want];blocked=[k for k in chunk if k not in want]
            need([k for k,_ in z['reads']]==allowed and
                 [k for k,_,_ in z['validation_refused']]==blocked and not z['read_refused'],'read_partition')
            b=port.call(domain_tag,'batch_read',z['bundle'])
            need(b['reads']==z['reads'] and not b['refused'],'batch_bytes')
            for k,v in z['reads']:
                need(bytes.fromhex(v)==reference[k],'reference_bytes:'+k)
                got.append([k,h(reference[k])])
        return len(got),len(allkeys)-len(got),h(seal(got))
    def scan_both(port,configured):
        nonlocal cycle_reads,cycle_denied,legacy_reads,legacy_denied
        z=scan(port,CYCLE,keys,cycle_allowed if configured else set(keys),ref,4)
        v=scan(port,GRAVE,oldkeys,old_allowed if configured else set(oldkeys),oldref,25)
        cycle_reads+=z[0];cycle_denied+=z[1];legacy_reads+=v[0];legacy_denied+=v[1]
        return dict(cycle=list(z),legacy=list(v))
    def extend(raw,kind,data):
        lines=raw.splitlines();line=seal(dict(seq=len(lines),parent=h(lines[-1]),kind=kind,data=data))
        return raw+line+b'\n'
    with tempfile.TemporaryDirectory(prefix='r21-r4-') as tmp:
        t=Path(tmp);store=t/'objects';store.mkdir()
        for name,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
            raw=(d/name).read_bytes();need(h(raw)==pin,'checkpoint_pin')
            (store/(pin+'.json')).write_bytes(raw)
        history=(d/'reservations.jsonl').read_bytes()
        need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected']);candidate=Anchor(**after['selected'])
        gen=json.loads((store/(genesis.pin+'.json')).read_bytes())
        base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),gen['scope']['reservation_profile'])
        initial=seal(dict(schema='r21-r4-stopped-typed-authority-v1',
            legacy_root=json.loads(root(domain,profile)),cycle_genesis=asdict(genesis),
            cycle_history_sha256=h(history),cycle_history_tip=base.history_tip,
            cycle_profile=base.profile,archive=h(archive),inventory=h(invraw)))+b'\n'
        cfg=dict(contexts=contexts,revoked=old_rev);change=dict(previous=genesis.pin,anchor=asdict(candidate))
        safe='source-matched/debt.json'
        for index,mode in enumerate(MODES):
            path=t/(mode+'.jsonl');authority=Authority(path,domain,profile,base)
            owner=Owner(inputs,authority,mode);canonical=initial
            projection=root(domain,profile)+b'\n'
            try:
                need(path.read_bytes()==canonical,'independent_root')
                first_tip=authority.tip
                port,ready=owner.start()
                canonical=extend(canonical,'boot',dict(incarnation=1))
                projection=extend(projection,'boot',dict(incarnation=1))
                need(path.read_bytes()==canonical and ready['unified_tip']==h(canonical.splitlines()[-1]),'boot1_chain')
                first=scan_both(port,False)
                stale=port.call(CYCLE,'scalar_validate',safe)
                deny(mode+':live_cycle',lambda:owner.cycle_accept(genesis.pin,candidate),'worker_still_selected')
                deny(mode+':live_legacy',lambda:owner.configure(contexts,old_rev),'worker_still_selected')
                owner.stop()
                deny(mode+':wrong_parent',lambda:owner.cycle_accept('wrong',candidate),'cycle_parent')
                need(path.read_bytes()==canonical,'failed_transition_no_write')
                if index%2==0:
                    owner.configure(contexts,old_rev);canonical=extend(canonical,'configure',cfg)
                    owner.cycle_accept(genesis.pin,candidate);canonical=extend(canonical,'cycle_accept',change)
                    transition='separate'
                else:
                    deny(mode+':cut',lambda:owner.configure_both(contexts,old_rev,genesis.pin,candidate,fixture_cut=13),'injected_append_interruption')
                    deny(mode+':pending_boot',owner.start,'pending_transcript_append')
                    authority.recover();partial+=1
                    canonical=extend(canonical,'configure_both',dict(legacy=cfg,cycle=change))
                    transition='atomic'
                projection=extend(projection,'configure',cfg)
                need(path.read_bytes()==canonical,'independent_transition_bytes')
                deny(mode+':duplicate_accept',lambda:owner.cycle_accept(genesis.pin,candidate),'cycle_parent')
                deny(mode+':rollback',lambda:owner.cycle_accept(candidate.pin,genesis),'cycle_successor_only')
                need(path.read_bytes()==canonical,'rejected_changes_no_write')
                port,ready=owner.start();canonical=extend(canonical,'boot',dict(incarnation=2))
                projection=extend(projection,'boot',dict(incarnation=2))
                need(ready['transitions']==1 and ready['worker']['cycle']['anchor']==asdict(candidate)
                     and ready['legacy_tip']==h(projection.splitlines()[-1]) and path.read_bytes()==canonical,
                     'post_change_binding')
                second=scan_both(port,True)
                deny(mode+':stale_cycle',lambda:port.call(CYCLE,'scalar_read',safe,stale),'stale_or_wrong_read_evidence')
                stale2=port.call(CYCLE,'scalar_validate',safe)
                w=owner.worker
                need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                death=owner.recover_dead();need(death['exitcode']==-9 and death['group_nonrunning'],'actual_death')
                deaths.append(death)
                retained=authority.tip
                deny(mode+':stale_external_tip',lambda:Authority.reopen(path,domain,profile,base,first_tip),'unified_tip_mismatch')
                deny(mode+':missing_external_tip',lambda:Authority.reopen(path,domain,profile,base,None),'retained_unified_tip')
                authority=Authority.reopen(path,domain,profile,base,retained);reopens+=1
                need(authority.checked()[1].legacy==projection,'reopen_projection')
                owner=Owner(inputs,authority,mode)
                port,third_ready=owner.start();canonical=extend(canonical,'boot',dict(incarnation=3))
                projection=extend(projection,'boot',dict(incarnation=3))
                need(third_ready['worker']['term_records'][:len(ready['worker']['term_records'])]==ready['worker']['term_records']
                     and third_ready['worker']['state']['term']!=ready['worker']['state']['term'],'term_continuity')
                third=scan_both(port,True);need(third==second,'recovery_read_equivalence')
                deny(mode+':stale_recovery',lambda:port.call(CYCLE,'scalar_read',safe,stale2),'stale_or_wrong_read_evidence')
                owner.stop()
                raw,s=authority.checked()
                need(raw==canonical and s.legacy==projection and s.selected.anchor==candidate and
                     s.boots==3 and s.transitions==1,'final_exact_history')
                (out/(mode+'-unified.jsonl')).write_bytes(raw)
                (out/(mode+'-projection.jsonl')).write_bytes(projection)
                rows.append(dict(mode=mode,transition=transition,first=first,second=second,third=third,
                    unified_sha256=h(raw),projected_sha256=h(projection),tip=authority.tip))
            finally:dispose(owner.worker)
    need(len({r['projected_sha256'] for r in rows})==1 and
         all(r['first']==rows[0]['first'] and r['second']==rows[0]['second'] and
             r['third']==rows[0]['third'] for r in rows),'four_mode_equivalence')
    need((cycle_reads,cycle_denied,legacy_reads,legacy_denied)==(2248,488,220,80),'exact_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R4_STOPPED_POLICY_PASS',
        boots=12,cycle_root_decisions=2736,cycle_reads=cycle_reads,cycle_refusals=cycle_denied,
        legacy_root_decisions=300,legacy_reads=legacy_reads,legacy_refusals=legacy_denied,
        actual_deaths=len(deaths),reopens=reopens,partial_append_recoveries=partial,
        single_authority_log=True,scoped_stopped_policy_transition=True,
        live_cycle_policy_update=False,global_revocation_certified=False,external_supervisor_loss_recovered=False,
        formal_descent=False,full_integration=False,production_authority=False,
        execution_permission=False,source_retirement=False,rows=rows,refusals=refusals,deaths=deaths)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],result['boots'],result['cycle_root_decisions'],result['legacy_root_decisions'])

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
