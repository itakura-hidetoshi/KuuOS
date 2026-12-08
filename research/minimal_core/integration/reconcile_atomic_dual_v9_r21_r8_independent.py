"""Independent R8: both-or-neither recovery, object loss, actual R52 shadows.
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
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r8 import Authority,Owner,DUAL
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
    rows=[];refusals=[];deaths=[];object_checks=[];confirmed_publications=0
    e6=c/'evidence/integration/reassembly-v9-r21-live-cycle-r6-independent'
    saved6=json.loads((e6/'receipt.json').read_bytes())
    e7=c/'evidence/integration/reassembly-v9-r21-dual-route-r7'
    saved7=json.loads((e7/'receipt.json').read_bytes())
    need(saved6['status']=='SCOPED_REASSEMBLY_V9_R21_R6_INDEPENDENT_PASS' and saved7['status']=='SCOPED_REASSEMBLY_V9_R21_R7_DUAL_ROUTE_PASS','fixed_parent_scope')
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
    def observe(port,ready,raw,projected,p,pin,mode,want_old):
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
                 [k for k,_ in z['reads']]==[k for k in order if k in want_old] and
                 [k for k,_,_ in z['validation_refused']]==[k for k in order if k not in want_old],
                 'original_R52_wire')
            for k,val in z['reads']:
                t=port.call(GRAVE,'scalar_validate',k)
                need(bytes.fromhex(val)==oldref[k] and bytes.fromhex(port.call(GRAVE,'scalar_read',k,t))==oldref[k],
                     'legacy_scalar_bytes')
            need(shadow.stop()==expected and not live_group(shadow.pgid),'shadow_stop')
            shadows+=1
        finally:dispose(shadow)
        cycle=scan_cycle(port,p)
        legacy=[len(want_old),len(oldkeys)-len(want_old),
                h(seal([[k,h(oldref[k])] for k in sorted(want_old)]))]
        boots+=1;reads+=cycle[0];held+=cycle[1];old_reads+=legacy[0];old_denied+=legacy[1]
        return dict(cycle=cycle,legacy=legacy,point=ready['cycle']['point'],
                    tip=ready['r5']['unified_tip'],term=ready['state']['term'],anchor=pin)
    def fenced(name,port,w,safe,oldkey):
        deny(name+':owner_gate',lambda:port.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':cycle_gate',lambda:w.read.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':legacy_gate',lambda:w.read.call(GRAVE,'scalar_validate',oldkey),'live_policy_frozen')
    def fixed6(n):
        data=(e6/n).read_bytes();need(h(data)==saved6['files'][n],'R6_member:'+n);return data
    def eligible(revoked):
        blocked=closure(a.graph(),revoked)
        return {k for k in oldkeys if (contexts[k.split('/')[0]]=='all' or
                k.endswith('/'+contexts[k.split('/')[0]])) and a.binding(k).origin not in blocked}
    # Choose independently from the actual graph and check the saved R7 selection.
    opts=[sorted(set(old_rev)|{a.binding(k).origin}) for k in sorted(old_allowed)]
    rev1=next(v for v in opts if 0<len(eligible(v))<len(old_allowed))
    want1=eligible(rev1)
    need(rev1==saved7['legacy_revocations'][0] and len(want1)==1,'independent_legacy_partition')
    rev2=sorted(set(rev1)|{a.binding(k).origin for k in want1})
    want2=eligible(rev2)
    need(rev2==saved7['legacy_revocations'][1] and not want2,'independent_final_partition')
    cfg=dict(contexts=contexts,revoked=rev2)
    e7i=c/'evidence/integration/reassembly-v9-r21-dual-route-r7-independent'
    saved7i=json.loads((e7i/'receipt.json').read_bytes())
    need(saved7i['status']=='SCOPED_REASSEMBLY_V9_R21_R7_INDEPENDENT_PASS','R7_independent_scope')
    def fixed7(n):
        data=(e7i/n).read_bytes();need(h(data)==saved7i['files'][n],'R7_member:'+n);return data
    def proposal(owner,store,raw,point,parent,active,plan):
        p={**point,'epoch':point['epoch']+1,'previous':h(seal(point)),'active':active}
        record=dict(schema='r16_paired_checkpoint_v1',sequence=p['epoch'],parent=parent,
             scope=dict(schema='r21-r5-generated-stopped-policy-v1',cycle=CYCLE,archive=ARCHIVE,inventory=INVENTORY,
                        authority_tip=h(raw.splitlines()[-1]),prior_policy=h(seal(point))),
             transcript_sha256=h(raw),state=dict(point=p,plan=plan),receipts=[],rows=[],
             authority=False,execution_permission=False)
        blob=seal(record)+b'\n';pin=h(blob)
        q=owner.prepare_live(active,point['revoked'])
        need(q==dict(parent=parent,base_tip=h(raw.splitlines()[-1]),active=active,revoked=point['revoked'],pin=pin)
             and (store/(pin+'.json')).read_bytes()==blob,'independent_candidate_bytes')
        return q,p,blob
    with tempfile.TemporaryDirectory(prefix='r21-r8-independent-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes()
        need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected'])
        safe=next(k for k in keys if k.startswith('source-inconclusive/'))
        oldkey=sorted(want1)[0]
        for mode in MODES:
            oldrow=next(v for v in saved['rows'] if v['mode']==mode)
            writable=mode in ('sequential','batch')
            parent_boundary='committed' if writable else 'read_only'
            parent_row=next(v for v in saved7i['rows'] if v['mode']==mode and v['boundary']==parent_boundary)
            stem=mode+'-'+parent_boundary
            prefix=fixed7('r21-r7-independent-normal/'+stem+'-unified.jsonl')
            projection=fixed7('r21-r7-independent-normal/'+stem+'-projection.jsonl')
            need(h(prefix)==parent_row['final_sha256'] and parent_row['adopted'] and
                 parent_row['final']['cycle'][:2]==[45,183] and parent_row['final']['legacy'][:2]==[1,24],
                 'R7_prefix_pin')
            baseline=None;committed_final=None
            boundaries=('frozen','committed','worker_published') if writable else ('read_only',)
            for boundary in boundaries:
                name=mode+'-'+boundary;store=t/(name+'-objects');store.mkdir()
                for fn,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                    data=(d/fn).read_bytes();need(h(data)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(data)
                for pin in oldrow['adopted']:
                    data=fixed('r21-r5-normal/'+mode+'-'+pin+'.json')
                    need(h(data)==pin,'R5_object_pin');(store/(pin+'.json')).write_bytes(data)
                selected=oldrow['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
                state=json.loads((store/(selected+'.json')).read_bytes())['state']
                point=state['point'];plan=state['plan']
                need(parent_row['final']['anchor']==selected and point['epoch']==3,'R7_selected_anchor')
                base=CycleInputs(archive,invraw,store,genesis,genesis,history,
                    h(history.splitlines()[-1]),g['scope']['reservation_profile'])
                path=t/(name+'.jsonl');path.write_bytes(prefix);raw=prefix;projected=projection
                authority=Authority.reopen(path,domain,profile,base,h(prefix.splitlines()[-1]))
                owner=Owner(inputs,authority,mode)
                try:
                    port,ready=owner.start();w=owner.worker
                    raw=extend(raw,'boot',dict(incarnation=12));projected=extend(projected,'boot',dict(incarnation=12))
                    need(path.read_bytes()==raw and ready['state']['revoked']==rev1,'initial_bytes')
                    initial=observe(port,ready,raw,projected,point,selected,mode,want1)
                    if baseline is None:baseline=initial
                    need(initial==baseline and initial['cycle'][:2]==[45,183] and initial['legacy'][:2]==[1,24],'same_start')
                    ct=port.call(CYCLE,'scalar_validate',safe);lt=port.call(GRAVE,'scalar_validate',oldkey)
                    smaller=[n for n in point['active'] if n!='next-inconclusive-reobserve']
                    q,nxt,blob=proposal(owner,store,raw,point,selected,smaller,plan)
                    body=dict(cycle=q,legacy=cfg)
                    target=extend(raw,DUAL,body);projected_target=extend(projected,'configure',cfg)
                    tip=h(target.splitlines()[-1]);prior_tip=h(raw.splitlines()[-1]);old_ltip=h(projected.splitlines()[-1])
                    deny(name+':invalid_legacy',lambda:authority.prepare(DUAL,dict(cycle=q,
                         legacy=dict(contexts=contexts,revoked=rev1))),'dual_legacy_tighten_only')
                    deny(name+':invalid_cycle',lambda:authority.prepare(DUAL,dict(cycle={**q,'base_tip':'0'*64},
                         legacy=cfg)),'stale_candidate_base')
                    deny(name+':unknown_legacy',lambda:authority.prepare(DUAL,dict(cycle=q,
                         legacy=dict(contexts=contexts,revoked=sorted(rev2+['unknown-fixture-node'])))),'unknown_revocation')
                    need(authority.pending is None and authority.tip==prior_tip and path.read_bytes()==raw and
                         authority.checked()[1].anchor_pin==selected and
                         bytes.fromhex(port.call(CYCLE,'scalar_read',safe,ct))==ref[safe] and
                         bytes.fromhex(port.call(GRAVE,'scalar_read',oldkey,lt))==oldref[oldkey],
                         'invalid_pairs_inert')
                    committed=boundary!='frozen';worker_seen=None
                    if writable:
                        need(owner.freeze_dual(q,contexts,rev2)==tip,'freeze_target')
                        fenced(name+':frozen',port,w,safe,oldkey)
                        deny(name+':wrong_kind',lambda:w.admin.request('publish_legacy',[tip]),'publish_kind')
                        deny(name+':early_worker',lambda:w.admin.request('publish_dual',[tip]),'live_history_prefix')
                        deny(name+':early_owner',owner.publish_live,'live_not_committed')
                        if committed:
                            need(owner.commit_live()==tip and path.read_bytes()==target and authority.pending is None,
                                 'durable_before_publish')
                            fenced(name+':committed',port,w,safe,oldkey)
                            if boundary=='worker_published':
                                worker_seen=w.admin.request('publish_dual',[tip])
                                old=policy_report(worker_seen,target,projected_target,nxt,q['pin'])
                                need(old['state']['checkpoint']==h(seal(old['policy_history'][-1])) and
                                     old['state']['contexts']==contexts and old['state']['revoked']==rev2 and
                                     old['state']['term']==ready['state']['term'] and
                                     old['state']['membership']==ready['state']['membership'] and
                                     old['policy_history'][:-1]==ready['policy_history'] and
                                     old['term_records']==ready['term_records'] and old['image_sha256']==ready['image_sha256'] and
                                     old['counts']=={k:ready['counts'][k]+v for k,v in
                                         dict(handovers=0,group_updates=1,witness_updates=3,projection_syncs=1).items()},
                                     'actual_dual_publication')
                                need(w.ready==ready and owner._selected_tip==prior_tip and owner._live['phase']=='committed',
                                     'owner_unconfirmed')
                                deny(name+':unconfirmed_gate',lambda:port.call(GRAVE,'scalar_validate',oldkey),'live_policy_frozen')
                                deny(name+':worker_stale_legacy',lambda:w.read.call(GRAVE,'scalar_read',oldkey,lt),'stale_checkpoint_evidence')
                                deny(name+':worker_stale_cycle',lambda:w.read.call(CYCLE,'scalar_read',safe,ct),'stale_or_wrong_read_evidence')
                                fresh=w.read.call(CYCLE,'scalar_validate',safe)
                                need(bytes.fromhex(w.read.call(CYCLE,'scalar_read',safe,fresh))==ref[safe],'worker_new_cycle_bytes')
                                z=w.read.call(GRAVE,'immediate',oldkeys)
                                need(not z['reads'] and len(z['validation_refused'])==25 and not z['read_refused'],
                                     'worker_both_new_policies')
                                confirmed_publications+=1
                        deny(name+':premature_recovery',owner.recover_dead,'live_death_unconfirmed')
                        need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                        os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                        death=owner.recover_dead()
                        chosen=target if committed else raw;chosen_tip=tip if committed else prior_tip
                        chosen_projected=projected_target if committed else projected
                        need(death['exitcode']==-9 and death['group_nonrunning'] and death['committed'] is committed and
                             death['worker_seen_tip']==prior_tip and death['unified_tip']==chosen_tip and
                             death['boot_reservation']==old_ltip and death['reserved_tip']==old_ltip and
                             death['durable_legacy_tip']==h(chosen_projected.splitlines()[-1]) and
                             death['phase']==('committed' if committed else 'frozen') and path.read_bytes()==chosen,
                             'independent_dual_death_boundary')
                        deaths.append(dict(mode=mode,boundary=boundary,**death))
                    else:
                        deny(name+':owner_read_only',lambda:owner.freeze_dual(q,contexts,rev2),'read_only_witness_route')
                        deny(name+':worker_read_only',lambda:w.admin.request('freeze_dual',[prior_tip,tip]),'read_only_witness_route')
                        need(owner._live is None and authority.pending is None and authority.tip==prior_tip and
                             path.read_bytes()==raw and bytes.fromhex(port.call(GRAVE,'scalar_read',oldkey,lt))==oldref[oldkey] and
                             bytes.fromhex(port.call(CYCLE,'scalar_read',safe,ct))==ref[safe],'read_only_inert')
                        owner.stop();need(owner.adopt_dual(q,contexts,rev2)==tip,'stopped_atomic_adoption')
                        chosen=target;chosen_tip=tip;chosen_projected=projected_target
                        need(path.read_bytes()==chosen and authority.tip==chosen_tip,'stopped_adoption_exact')
                    deny(name+':old_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                    # Remove/corrupt the newly generated object in this scratch
                    # fixture only. No replay of just the legacy half is allowed.
                    obj=store/(q['pin']+'.json');backup=store/'retained-proposal';obj.rename(backup)
                    try:
                        if committed:
                            deny(name+':missing_adopted',lambda:Authority.reopen(path,domain,profile,base,chosen_tip),'checkpoint_object')
                            with obj.open('xb') as f:f.write(blob+b' ')
                            deny(name+':corrupt_adopted',lambda:Authority.reopen(path,domain,profile,base,chosen_tip),'checkpoint_byte_pin')
                            need(path.read_bytes()==chosen,'failed_replay_no_write')
                        else:
                            inert=Authority.reopen(path,domain,profile,base,chosen_tip).checked()[1]
                            need(inert.anchor_pin==selected and inert.legacy==projected,'unselected_object_not_needed')
                        object_checks.append(dict(mode=mode,boundary=boundary,adopted=committed))
                    finally:
                        if obj.exists():obj.unlink()
                        backup.rename(obj)
                    expected_pin=q['pin'] if committed else selected;expected_p=nxt if committed else point
                    authority=Authority.reopen(path,domain,profile,base,chosen_tip)
                    need(authority.checked()[1].legacy==chosen_projected and
                         authority.checked()[1].anchor_pin==expected_pin,'both_or_neither_replay')
                    owner=Owner(inputs,authority,mode)
                    raw=extend(chosen,'boot',dict(incarnation=13));projected=extend(chosen_projected,'boot',dict(incarnation=13))
                    port,finalready=owner.start();need(path.read_bytes()==raw,'recovery_boot_bytes')
                    final=observe(port,finalready,raw,projected,expected_p,expected_pin,mode,want2 if committed else want1)
                    need(final['term']!=initial['term'] and final['point']!=initial['point'] and
                         final['cycle'][:2]==([29,199] if committed else [45,183]) and
                         final['legacy'][:2]==([0,25] if committed else [1,24]),'both_or_neither_partition')
                    deny(name+':old_cycle_ticket',lambda:port.call(CYCLE,'scalar_read',safe,ct),'stale_or_wrong_read_evidence')
                    deny(name+':old_legacy_ticket',lambda:port.call(GRAVE,'scalar_read',oldkey,lt),'stale_coordinator_evidence')
                    deny(name+':stale_proposal',lambda:authority.prepare('cycle_adopt_v5',q),'stale_candidate_base')
                    owner.stop();r,s=authority.checked()
                    need(r==raw and r.startswith(prefix) and s.legacy==projected and s.anchor_pin==expected_pin and
                         s.sequence==(4 if committed else 3) and s.generated_adoptions==(3 if committed else 2) and s.boots==13 and
                         sum(json.loads(x).get('kind')==DUAL for x in raw.splitlines())==int(committed),'final_exact')
                    if writable and committed:
                        if committed_final is None:committed_final=final
                        need(final==committed_final,'same_committed_state_different_boundary')
                    need(obj.read_bytes()==blob,'retained_proposal')
                    (out/(name+'-'+q['pin']+'.json')).write_bytes(blob)
                    (out/(name+'-unified.jsonl')).write_bytes(raw)
                    (out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,boundary=boundary,initial=initial,final=final,adopted=committed,
                         candidate=q['pin'],worker_publication_unconfirmed=worker_seen is not None,
                         prefix_sha256=h(prefix),final_sha256=h(raw)))
                finally:dispose(owner.worker)
    need((boots,shadows,reads,held,old_reads,old_denied)==(16,16,624,3024,10,390),'independent_counts')
    need(len(rows)==8 and len(deaths)==6 and len(object_checks)==8 and confirmed_publications==2 and
         len(refusals)==132 and sum(x['adopted'] for x in rows)==6,'independent_domain_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R8_INDEPENDENT_PASS',boots=boots,legacy_shadows=shadows,
        cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        actual_deaths=len(deaths),writable_committed=4,writable_precommit_inert=2,read_only_stopped_routes=2,
        generated_candidates=8,object_checks=object_checks,worker_publications_unconfirmed=confirmed_publications,
        rows=rows,deaths=deaths,refusals=refusals,retained_R7_prefix=True,single_authority_log=True,
        scoped_atomic_dual_adoption=True,all_modes_live_dual_update=False,uninterrupted_reading=False,
        global_revocation_certified=False,external_supervisor_loss_recovered=False,
        formal_descent=False,full_integration=False,production_authority=False,
        execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,len(deaths),reads+held,old_reads+old_denied)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
