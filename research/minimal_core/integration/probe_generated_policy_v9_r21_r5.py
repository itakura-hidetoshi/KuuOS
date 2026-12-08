"""R21 R5 generated policies, retained R4 prefix and actual worker recovery.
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
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r5 import Authority,Owner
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
    prior4=c/'evidence/integration/reassembly-v9-r21-stopped-policy-r4'
    rec4=json.loads((prior4/'receipt.json').read_bytes())
    need(rec4['status']=='SCOPED_REASSEMBLY_V9_R21_R4_STOPPED_POLICY_PASS','R4_scope')
    rows=[];refusals=[];deaths=[];cuts=[];candidate_count=0
    reads=held=old_reads=old_held_count=boots=0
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
    def append(raw,kind,data):
        lines=raw.splitlines()
        return raw+seal(dict(seq=len(lines),parent=h(lines[-1]),kind=kind,data=data))+b'\n'
    def scan(port,tag,allkeys,want,reference,chunk_size):
        got={}
        for i in range(0,len(allkeys),chunk_size):
            chunk=allkeys[i:i+chunk_size]
            z=port.call(tag,'immediate',chunk)
            allow=[k for k in chunk if k in want];block=[k for k in chunk if k not in want]
            need([k for k,_ in z['reads']]==allow and
                 [k for k,_,_ in z['validation_refused']]==block and not z['read_refused'],'read_partition')
            b=port.call(tag,'batch_read',z['bundle'])
            need(b['reads']==z['reads'] and not b['refused'],'batch_bytes')
            for k,v in b['reads']:
                ticket=port.call(tag,'scalar_validate',k)
                need(bytes.fromhex(v)==reference[k] and bytes.fromhex(port.call(tag,'scalar_read',k,ticket))==reference[k],
                     'scalar_eager_bytes')
                got[k]=h(reference[k])
        need(set(got)==want,'root_domain')
        return [len(got),len(allkeys)-len(got),h(seal([[k,got[k]] for k in sorted(got)]))]
    def observe(owner,authority,raw,projected,seq,active,revoked,anchor,prior_point):
        nonlocal boots,reads,held,old_reads,old_held_count
        port,ready=owner.start()
        tip=h(raw.splitlines()[-1]);ltip=h(projected.splitlines()[-1])
        need(authority.path.read_bytes()==raw and ready['transcript_tip']==ltip and
             ready['r5']['unified_tip']==tip and ready['r5']['unified_sha256']==h(raw) and
             ready['r5']['generated_adoptions']==seq-1,'worker_verified_history')
        point=ready['cycle']
        need(point['anchor_pin']==anchor and point['sequence']==seq and
             point['active']==active and point['revoked']==revoked and
             point['durable_policy']==h(seal(prior_point)) and not point['execution_permission'],
             'worker_policy')
        ident=h(seal(['r21-r5-generated-stopped-policy-v1',anchor,tip,ltip,profile,
                     ready['state']['term'],ready['state']['checkpoint']]))
        expected={**prior_point,'host':'r21-r5-boot:'+ident,
                  'epoch':seq+ready['incarnations'],'previous':h(seal(prior_point))}
        need(point['point']==h(seal(expected)),'worker_point')
        blocked=closure(inv['case_parents'],revoked)
        want={k for k in keys if k.split('/',1)[0] in active and k.split('/',1)[0] not in blocked}
        z=scan(port,CYCLE,keys,want,ref,4);v=scan(port,GRAVE,oldkeys,old_allowed,oldref,25)
        boots+=1;reads+=z[0];held+=z[1];old_reads+=v[0];old_held_count+=v[1]
        return port,dict(cycle=z,legacy=v,point=point['point'],unified_tip=tip,term=ready['state']['term'])
    def new_record(raw,prev_point,parent,active,revoked,seq,plan):
        p={**prev_point,'epoch':seq,'previous':h(seal(prev_point)),'active':active,'revoked':revoked}
        record=dict(schema='r16_paired_checkpoint_v1',sequence=seq,parent=parent,
            scope=dict(schema='r21-r5-generated-stopped-policy-v1',cycle=CYCLE,archive=ARCHIVE,
                       inventory=INVENTORY,authority_tip=h(raw.splitlines()[-1]),prior_policy=h(seal(prev_point))),
            transcript_sha256=h(raw),state=dict(point=p,plan=plan),receipts=[],rows=[],
            authority=False,execution_permission=False)
        return seal(record)+b'\n',p
    def compare_candidate(store,raw,prev,parent,active,revoked,seq,plan,q):
        expected,p=new_record(raw,prev,parent,active,revoked,seq,plan)
        pin=h(expected)
        need(q==dict(parent=parent,base_tip=h(raw.splitlines()[-1]),active=active,revoked=revoked,pin=pin)
             and (store/(pin+'.json')).read_bytes()==expected,'independent_candidate_bytes')
        return p
    with tempfile.TemporaryDirectory(prefix='r21-r5-') as tmp:
        t=Path(tmp)
        history=(d/'reservations.jsonl').read_bytes();need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected']);accepted=Anchor(**after['selected'])
        active=sorted(inv['case_parents']);safe=next(k for k in keys if k.startswith('source-inconclusive/'))
        revoke0=['source-divergent'];revoke1=sorted(revoke0+['source-conflicted'])
        revoke2=sorted(revoke1+['source-matched']);active2=[k for k in active if k!='next-inconclusive-hold']
        for mode in MODES:
            store=t/(mode+'-objects');store.mkdir()
            for name,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                blob=(d/name).read_bytes();need(h(blob)==pin,'R2_checkpoint_pin')
                (store/(pin+'.json')).write_bytes(blob)
            gen=json.loads((store/(genesis.pin+'.json')).read_bytes())
            accepted_record=json.loads((store/(accepted.pin+'.json')).read_bytes())
            p0=accepted_record['state']['point'];plan=accepted_record['state']['plan']
            need(p0['active']==active and p0['revoked']==revoke0,'R4_initial_policy')
            base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),gen['scope']['reservation_profile'])
            n='r21-r4-normal/'+mode+'-unified.jsonl';m='r21-r4-normal/'+mode+'-projection.jsonl'
            prefix=(prior4/n).read_bytes();projected=(prior4/m).read_bytes()
            need(h(prefix)==rec4['files'][n] and h(projected)==rec4['files'][m],'R4_prefix_bytes')
            path=t/(mode+'.jsonl');path.write_bytes(prefix);raw=prefix
            authority=Authority.reopen(path,domain,profile,base,h(prefix.splitlines()[-1]))
            owner=Owner(inputs,authority,mode)
            try:
                need(authority.checked()[1].anchor_pin==accepted.pin and authority.checked()[1].legacy==projected,'R4_reopen_exact')
                raw=append(raw,'boot',dict(incarnation=4));projected=append(projected,'boot',dict(incarnation=4))
                port,initial=observe(owner,authority,raw,projected,1,active,revoke0,accepted.pin,p0)
                ticket=port.call(CYCLE,'scalar_validate',safe)
                deny(mode+':live_generate',lambda:owner.prepare_policy(active,revoke1),'worker_still_selected')
                owner.stop()
                deny(mode+':noop',lambda:owner.prepare_policy(active,revoke0),'policy_no_change')
                deny(mode+':unknown',lambda:owner.prepare_policy(active,sorted(revoke0+['unknown-case'])),'unknown_or_duplicate_case')
                deny(mode+':rollback',lambda:owner.prepare_policy(active,[]),'revocation_rollback')
                deny(mode+':not_closed',lambda:owner.prepare_policy([k for k in active if k!='source-inconclusive'],revoke1),'context_not_closed')
                q1=owner.prepare_policy(active,revoke1)
                alt_rev=sorted(revoke0+['source-matched'])
                alt=owner.prepare_policy(active,alt_rev)
                need(owner.prepare_policy(active,revoke1)==q1,'idempotent_candidate_bytes')
                p1=compare_candidate(store,raw,p0,accepted.pin,active,revoke1,2,plan,q1)
                compare_candidate(store,raw,p0,accepted.pin,active,alt_rev,2,plan,alt)
                need(path.read_bytes()==raw and authority.checked()[1].anchor_pin==accepted.pin,'candidate_not_adopted')
                deny(mode+':substituted_pin',lambda:owner.adopt_policy({**q1,'pin':alt['pin']}),'candidate_record')
                owner.adopt_policy(q1);raw=append(raw,'cycle_adopt_v5',q1)
                deny(mode+':stale_sibling',lambda:owner.adopt_policy(alt),'stale_candidate_base')
                raw=append(raw,'boot',dict(incarnation=5));projected=append(projected,'boot',dict(incarnation=5))
                port,first=observe(owner,authority,raw,projected,2,active,revoke1,q1['pin'],p1)
                deny(mode+':stale_ticket',lambda:port.call(CYCLE,'scalar_read',safe,ticket),'stale_or_wrong_read_evidence')
                ticket2=port.call(CYCLE,'scalar_validate',safe);owner.stop()
                q2=owner.prepare_policy(active2,revoke2)
                p2=compare_candidate(store,raw,p1,q1['pin'],active2,revoke2,3,plan,q2)
                full=append(raw,'cycle_adopt_v5',q2);suffix=full[len(raw):]
                if mode=='direct':
                    cut=len(suffix)//2
                    deny(mode+':partial',lambda:owner.adopt_policy(q2,fixture_cut=cut),'injected_append_interruption')
                    need(path.read_bytes()==raw+suffix[:cut],'partial_exact')
                    deny(mode+':pending_boot',owner.start,'pending_transcript_append')
                    authority.recover();cuts.append(dict(cut=cut,suffix_bytes=len(suffix),sha256=h(full)))
                else:owner.adopt_policy(q2)
                raw=full
                need(path.read_bytes()==raw,'adoption_exact')
                deny(mode+':widening',lambda:owner.prepare_policy(active,revoke2),'context_widening')
                raw=append(raw,'boot',dict(incarnation=6));projected=append(projected,'boot',dict(incarnation=6))
                port,second=observe(owner,authority,raw,projected,3,active2,revoke2,q2['pin'],p2)
                deny(mode+':stale_second',lambda:port.call(CYCLE,'scalar_read',safe,ticket2),'stale_or_wrong_read_evidence')
                w=owner.worker;need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                death=owner.recover_dead();need(death['exitcode']==-9 and death['group_nonrunning'],'actual_death')
                deaths.append(death)
                retained=authority.tip
                deny(mode+':stale_reopen',lambda:Authority.reopen(path,domain,profile,base,h(prefix.splitlines()[-1])),'unified_tip_mismatch')
                authority=Authority.reopen(path,domain,profile,base,retained);owner=Owner(inputs,authority,mode)
                raw=append(raw,'boot',dict(incarnation=7));projected=append(projected,'boot',dict(incarnation=7))
                port,recovered=observe(owner,authority,raw,projected,3,active2,revoke2,q2['pin'],p2)
                need(recovered['cycle']==second['cycle'] and recovered['legacy']==second['legacy'],'recovery_equivalence')
                owner.stop();s=authority.checked()[1]
                need(path.read_bytes()==raw and raw.startswith(prefix) and s.legacy==projected and
                     s.anchor_pin==q2['pin'] and s.generated_adoptions==2,'retained_R4_prefix')
                for q in (q1,alt,q2):
                    obj=(store/(q['pin']+'.json')).read_bytes()
                    (out/(mode+'-'+q['pin']+'.json')).write_bytes(obj);candidate_count+=1
                (out/(mode+'-unified.jsonl')).write_bytes(raw)
                (out/(mode+'-projection.jsonl')).write_bytes(projected)
                rows.append(dict(mode=mode,initial=initial,first=first,second=second,recovered=recovered,
                                 orphan_pin=alt['pin'],adopted=[q1['pin'],q2['pin']],
                                 prefix_sha256=h(prefix),final_sha256=h(raw)))
            finally:dispose(owner.worker)
    need((boots,reads,held,old_reads,old_held_count)==(16,1452,2196,240,160),'exact_counts')
    need(candidate_count==12 and len(deaths)==4 and len(cuts)==1 and len(refusals)==46,'refusal_and_candidate_counts')
    need(all([row[k]['cycle'][:2] for k in ('initial','first','second','recovered')]==
             [[167,61],[106,122],[45,183],[45,183]] for row in rows),'monotone_partition')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R5_GENERATED_POLICY_PASS',
        boots=boots,cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_held_count,legacy_reads=old_reads,legacy_refusals=old_held_count,
        generated_candidates=candidate_count,adoptions=8,inert_siblings=4,actual_deaths=len(deaths),
        partial_cuts=cuts,rows=rows,refusals=refusals,retained_R4_prefix=True,worker_history_verified=True,
        single_authority_log=True,live_cycle_policy_update=False,global_revocation_certified=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,reads+held,old_reads+old_held_count)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
