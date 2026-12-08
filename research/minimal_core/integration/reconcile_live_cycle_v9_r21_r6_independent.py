"""Independent R6: actual deaths at three live publication boundaries.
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
    from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP,MODES,CommonWorker,confirm
    from recovery_service import live_group
    from restart_service import root
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r6 import Authority,Owner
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
    e5=c/'evidence/integration/reassembly-v9-r21-generated-policy-r5'
    saved=json.loads((e5/'receipt.json').read_bytes())
    need(saved['status']=='SCOPED_REASSEMBLY_V9_R21_R5_GENERATED_POLICY_PASS','R5_scope')
    rows=[];refusals=[];deaths=[]
    boots=shadows=reads=held=old_reads=old_denied=0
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
    def fixed(n):
        b=(e5/n).read_bytes();need(h(b)==saved['files'][n],'saved_member:'+n);return b
    def extend(raw,kind,data):
        lines=raw.splitlines()
        return raw+seal({'data':data,'kind':kind,'parent':h(lines[-1]),'seq':len(lines)})+b'\n'
    def policy_report(ready,raw,projected,p,pin):
        tip=h(raw.splitlines()[-1]);ltip=h(projected.splitlines()[-1])
        need(ready['r5']==dict(unified_tip=tip,unified_sha256=h(raw),
             generated_adoptions=p['epoch']-1,execution_permission=False) and
             ready['transcript_tip']==ltip,'independent_history')
        ident=h(seal(['r21-r5-generated-stopped-policy-v1',pin,tip,ltip,profile,
                     ready['state']['term'],ready['state']['checkpoint']]))
        wp={**p,'host':'r21-r5-boot:'+ident,'epoch':p['epoch']+ready['incarnations'],
                  'previous':h(seal(p))}
        need(ready['cycle']==dict(domain=CYCLE,anchor_pin=pin,sequence=p['epoch'],
             durable_policy=h(seal(p)),point=h(seal(wp)),active=p['active'],revoked=p['revoked'],
             execution_permission=False),'independent_point')
        return {k:v for k,v in ready.items() if k not in ('cycle','r5')}
    def scan_cycle(port,p):
        blocked_cases=closure(inv['case_parents'],p['revoked'])
        want={k for k in keys if k.split('/',1)[0] in p['active'] and k.split('/',1)[0] not in blocked_cases}
        got={};order=list(reversed(keys))
        for i in range(0,len(order),3):
            chunk=order[i:i+3];allow=[k for k in chunk if k in want];block=[k for k in chunk if k not in want]
            z=port.call(CYCLE,'batch_validate',chunk)
            need([k for k,_ in z['bundle']['inner']['entries']]==allow and
                 [k for k,_,_ in z['refused']]==block,'independent_partition')
            for k,_,why in z['refused']:
                reason='HOLD:revoked_dependency' if k.split('/',1)[0] in blocked_cases else 'HOLD:inactive_context'
                need(why==reason,'independent_refusal_reason')
            b=port.call(CYCLE,'batch_read',z['bundle']);v=port.call(CYCLE,'immediate',chunk)
            need([k for k,_ in b['reads']]==allow and b['reads']==v['reads'] and
                 not b['refused'] and not v['read_refused'] and v['validation_refused']==z['refused'],
                 'independent_batch_immediate')
            for k,val in b['reads']:
                ticket=port.call(CYCLE,'scalar_validate',k)
                need(bytes.fromhex(val)==ref[k] and bytes.fromhex(port.call(CYCLE,'scalar_read',k,ticket))==ref[k],
                     'independent_cycle_bytes')
                got[k]=h(ref[k])
        need(set(got)==want,'independent_cycle_root_set')
        return [len(want),len(keys)-len(want),h(seal([[k,got[k]] for k in sorted(got)]))]
    def observe(port,ready,raw,projected,p,pin,mode):
        nonlocal boots,shadows,reads,held,old_reads,old_denied
        oldready=policy_report(ready,raw,projected,p,pin)
        shadow=CommonWorker(inputs,projected,h(projected.splitlines()[-1]),mode)
        try:
            expected=confirm(shadow,domain,profile,projected,h(projected.splitlines()[-1]),mode)
            need(expected==oldready,'original_R52_shadow')
            order=list(reversed(oldkeys))
            z=port.call(GRAVE,'immediate',order)
            v=shadow.read._channel.request('immediate',[order])
            need({**z,'bundle':z['bundle']['inner']}==v and
                 [k for k,_ in z['reads']]==[k for k in order if k in old_allowed] and
                 [k for k,_,_ in z['validation_refused']]==[k for k in order if k not in old_allowed],
                 'original_R52_wire')
            for k,val in z['reads']:
                t=port.call(GRAVE,'scalar_validate',k)
                need(bytes.fromhex(val)==oldref[k] and bytes.fromhex(port.call(GRAVE,'scalar_read',k,t))==oldref[k],
                     'legacy_scalar_bytes')
            need(shadow.stop()==expected and not live_group(shadow.pgid),'shadow_stop')
            shadows+=1
        finally:dispose(shadow)
        cycle=scan_cycle(port,p)
        legacy=[len(old_allowed),len(oldkeys)-len(old_allowed),
                h(seal([[k,h(oldref[k])] for k in sorted(old_allowed)]))]
        boots+=1;reads+=cycle[0];held+=cycle[1];old_reads+=legacy[0];old_denied+=legacy[1]
        return dict(cycle=cycle,legacy=legacy,point=ready['cycle']['point'],
                    tip=ready['r5']['unified_tip'],term=ready['state']['term'],anchor=pin)
    def proposal(owner,store,raw,point,parent,revoked,plan):
        p={**point,'epoch':point['epoch']+1,'previous':h(seal(point)),'revoked':revoked}
        record=dict(schema='r16_paired_checkpoint_v1',sequence=p['epoch'],parent=parent,
             scope=dict(schema='r21-r5-generated-stopped-policy-v1',cycle=CYCLE,archive=ARCHIVE,inventory=INVENTORY,
                        authority_tip=h(raw.splitlines()[-1]),prior_policy=h(seal(point))),
             transcript_sha256=h(raw),state=dict(point=p,plan=plan),receipts=[],rows=[],
             authority=False,execution_permission=False)
        blob=seal(record)+b'\n';pin=h(blob)
        q=owner.prepare_live(point['active'],revoked)
        need(q==dict(parent=parent,base_tip=h(raw.splitlines()[-1]),active=point['active'],revoked=revoked,pin=pin)
             and (store/(pin+'.json')).read_bytes()==blob,'independent_candidate_bytes')
        return q,p,blob
    def fenced(name,port,w,safe,oldkey):
        deny(name+':owner_gate',lambda:port.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':cycle_gate',lambda:w.read.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':legacy_gate',lambda:w.read.call(GRAVE,'scalar_validate',oldkey),'live_policy_frozen')
    with tempfile.TemporaryDirectory(prefix='r21-r6-independent-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes()
        need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected'])
        safe=next(k for k in keys if k.startswith('source-inconclusive/'));oldkey=sorted(old_allowed)[0]
        for mode in MODES:
            oldrow=next(v for v in saved['rows'] if v['mode']==mode)
            prefix=fixed('r21-r5-normal/'+mode+'-unified.jsonl')
            projection=fixed('r21-r5-normal/'+mode+'-projection.jsonl')
            need(h(prefix)==oldrow['final_sha256'],'R5_prefix_pin')
            baseline=None;committed_final=None
            for boundary in ('frozen','committed','worker_published'):
                name=mode+'-'+boundary;store=t/(name+'-objects');store.mkdir()
                for fn,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                    b=(d/fn).read_bytes();need(h(b)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(b)
                for pin in oldrow['adopted']:
                    b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json')
                    need(h(b)==pin,'R5_object_pin');(store/(pin+'.json')).write_bytes(b)
                selected=oldrow['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
                state=json.loads((store/(selected+'.json')).read_bytes())['state']
                p=state['point'];plan=state['plan']
                base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),g['scope']['reservation_profile'])
                path=t/(name+'.jsonl');path.write_bytes(prefix);raw=prefix;projected=projection
                authority=Authority.reopen(path,domain,profile,base,h(prefix.splitlines()[-1]))
                owner=Owner(inputs,authority,mode)
                try:
                    port,ready=owner.start();w=owner.worker
                    raw=extend(raw,'boot',dict(incarnation=8));projected=extend(projected,'boot',dict(incarnation=8))
                    need(path.read_bytes()==raw,'initial_bytes')
                    initial=observe(port,ready,raw,projected,p,selected,mode)
                    if baseline is None:baseline=initial
                    need(initial==baseline and initial['cycle'][:2]==[45,183],'same_start')
                    oldticket=port.call(CYCLE,'scalar_validate',safe)
                    oldlegacy=port.call(GRAVE,'scalar_validate',oldkey)
                    new_revoked=sorted(p['revoked']+['source-inconclusive'])
                    q,nxt,blob=proposal(owner,store,raw,p,selected,new_revoked,plan)
                    target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1])
                    prior_tip=h(raw.splitlines()[-1])
                    need(authority.tip==prior_tip and path.read_bytes()==raw and
                         bytes.fromhex(port.call(CYCLE,'scalar_read',safe,oldticket))==ref[safe],
                         'proposal_inert')
                    need(owner.freeze_live(q)==tip,'freeze_target')
                    fenced(name+':before_commit',port,w,safe,oldkey)
                    deny(name+':wrong_target',lambda:w.admin.request('publish_cycle',[prior_tip]),'publish_target')
                    deny(name+':early_worker_publish',lambda:w.admin.request('publish_cycle',[tip]),'live_history_prefix')
                    deny(name+':early_owner_publish',owner.publish_live,'live_not_committed')
                    committed=boundary!='frozen';seen=None
                    if committed:
                        need(owner.commit_live()==tip and path.read_bytes()==target and authority.pending is None,
                             'durable_before_publication')
                        fenced(name+':after_commit',port,w,safe,oldkey)
                        if boundary=='worker_published':
                            # Deliver publish over the real admin channel, but do
                            # not reconcile the reply into the owner. This models
                            # an unconfirmed publication, not a lost network packet.
                            seen=w.admin.request('publish_cycle',[tip])
                            need(policy_report(seen,target,projected,nxt,q['pin'])==
                                 {k:v for k,v in ready.items() if k not in ('cycle','r5')},
                                 'worker_published_same_legacy')
                            need(w.ready==ready and owner._selected_tip==prior_tip and owner._live['phase']=='committed',
                                 'owner_not_reconciled')
                            deny(name+':unconfirmed_owner_gate',lambda:port.call(GRAVE,'scalar_validate',oldkey),'live_policy_frozen')
                            deny(name+':worker_new_revocation',lambda:w.read.call(CYCLE,'scalar_read',safe,oldticket),'revoked_dependency')
                            need(bytes.fromhex(w.read.call(GRAVE,'scalar_read',oldkey,oldlegacy))==oldref[oldkey],
                                 'private_worker_unchanged_legacy')
                    deny(name+':unconfirmed_death',owner.recover_dead,'live_death_unconfirmed')
                    need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                    os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                    death=owner.recover_dead()
                    expected_raw=target if committed else raw;expected_tip=tip if committed else prior_tip
                    expected_p=nxt if committed else p;expected_pin=q['pin'] if committed else selected
                    need(death['exitcode']==-9 and death['group_nonrunning'] and death['committed'] is committed and
                         death['worker_seen_tip']==prior_tip and death['unified_tip']==expected_tip and
                         death['phase']==('committed' if committed else 'frozen') and path.read_bytes()==expected_raw,
                         'independent_death_boundary')
                    deaths.append(dict(mode=mode,boundary=boundary,**death))
                    deny(name+':dead_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                    authority=Authority.reopen(path,domain,profile,base,expected_tip)
                    need(authority.checked()[1].anchor_pin==expected_pin,'explicit_selected_tip_only')
                    owner=Owner(inputs,authority,mode)
                    raw=extend(expected_raw,'boot',dict(incarnation=9));projected=extend(projected,'boot',dict(incarnation=9))
                    port,finalready=owner.start();need(path.read_bytes()==raw,'recovery_boot_bytes')
                    final=observe(port,finalready,raw,projected,expected_p,expected_pin,mode)
                    need(final['term']!=initial['term'] and final['point']!=initial['point'] and
                         final['legacy']==initial['legacy'] and final['cycle'][:2]==([0,228] if committed else [45,183]),
                         'correct_post_death_partition')
                    deny(name+':old_cycle_ticket',lambda:port.call(CYCLE,'scalar_read',safe,oldticket),
                         'revoked_dependency' if committed else 'stale_or_wrong_read_evidence')
                    deny(name+':stale_proposal',lambda:owner.freeze_live(q),'stale_candidate_base')
                    owner.stop()
                    r,s=authority.checked()
                    need(r==raw and r.startswith(prefix) and s.legacy==projected and s.anchor_pin==expected_pin and
                         s.sequence==(4 if committed else 3) and s.boots==9,'final_exact')
                    if committed:
                        if committed_final is None:committed_final=final
                        need(final==committed_final,'same_durable_state_different_boundary')
                    need((store/(q['pin']+'.json')).read_bytes()==blob,'candidate_retained')
                    (out/(name+'-'+q['pin']+'.json')).write_bytes(blob)
                    (out/(name+'-unified.jsonl')).write_bytes(raw)
                    (out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,boundary=boundary,initial=initial,final=final,
                         candidate=q['pin'],adopted=committed,worker_published_unconfirmed=seen is not None,
                         worker_report_tip=None if seen is None else seen['r5']['unified_tip'],
                         prefix_sha256=h(prefix),final_sha256=h(raw)))
                finally:dispose(owner.worker)
    need((boots,shadows,reads,held,old_reads,old_denied)==(24,24,720,4752,360,240),'independent_counts')
    need(len(rows)==12 and len(deaths)==12 and len(refusals)==152 and
         sum(x['adopted'] for x in rows)==8 and sum(x['worker_published_unconfirmed'] for x in rows)==4,
         'independent_domain_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R6_INDEPENDENT_PASS',boots=boots,legacy_shadows=shadows,
        cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        actual_deaths=len(deaths),generated_candidates=12,durable_adoptions=8,inert_candidates=4,
        worker_published_unconfirmed=4,rows=rows,deaths=deaths,refusals=refusals,
        scoped_fenced_live_cycle_update=True,single_authority_log=True,retained_R5_prefix=True,
        uninterrupted_reading=False,live_legacy_policy_update=False,global_revocation_certified=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,len(deaths),reads+held,old_reads+old_denied)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
