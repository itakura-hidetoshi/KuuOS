"""Independent R5 continuation: cold replay, inert siblings and order-sensitive histories.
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
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r5 import Authority,Owner,Worker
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
    evidence=c/'evidence/integration/reassembly-v9-r21-generated-policy-r5'
    saved=json.loads((evidence/'receipt.json').read_bytes())
    need(saved['status']=='SCOPED_REASSEMBLY_V9_R21_R5_GENERATED_POLICY_PASS','R5_sandbox_scope')
    rows=[];refusals=[];cold_checks=[];invalid_workers=[];boots=shadows=reads=held=old_reads=old_held_count=0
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
    def extend(raw,kind,data):
        lines=raw.splitlines()
        return raw+seal({'data':data,'kind':kind,'parent':h(lines[-1]),'seq':len(lines)})+b'\n'
    def fixed(name):
        b=(evidence/name).read_bytes()
        need(h(b)==saved['files'][name],'saved_member:'+name)
        return b
    def expected_candidate(raw,point,parent,active,revoked,plan):
        p={**point,'epoch':point['epoch']+1,'previous':h(seal(point)),
           'active':active,'revoked':revoked}
        record={'schema':'r16_paired_checkpoint_v1','sequence':p['epoch'],'parent':parent,
                'scope':{'schema':'r21-r5-generated-stopped-policy-v1','cycle':CYCLE,
                         'archive':ARCHIVE,'inventory':INVENTORY,
                         'authority_tip':h(raw.splitlines()[-1]),'prior_policy':h(seal(point))},
                'transcript_sha256':h(raw),'state':{'point':p,'plan':plan},
                'receipts':[],'rows':[],'authority':False,'execution_permission':False}
        blob=seal(record)+b'\n'
        q={'parent':parent,'base_tip':h(raw.splitlines()[-1]),'active':active,'revoked':revoked,'pin':h(blob)}
        return q,p,blob
    def proposal(owner,store,raw,point,parent,active,revoked,plan):
        q,p,blob=expected_candidate(raw,point,parent,active,revoked,plan)
        observed=owner.prepare_policy(active,revoked)
        need(observed==q and (store/(q['pin']+'.json')).read_bytes()==blob,'new_candidate_exact_bytes')
        return q,p,blob
    def scan(port,active,revoked):
        want={k for k in keys if k.split('/',1)[0] in active and
              k.split('/',1)[0] not in closure(inv['case_parents'],revoked)}
        got={};order=list(reversed(keys))
        for i in range(0,len(order),3):
            chunk=order[i:i+3];allow=[k for k in chunk if k in want];block=[k for k in chunk if k not in want]
            z=port.call(CYCLE,'batch_validate',chunk)
            need([k for k,_ in z['bundle']['inner']['entries']]==allow and
                 [k for k,_,_ in z['refused']]==block,'independent_partition')
            for k,_,reason in z['refused']:
                case=k.split('/',1)[0]
                expected='HOLD:revoked_dependency' if case in closure(inv['case_parents'],revoked) else 'HOLD:inactive_context'
                need(reason==expected,'independent_refusal_reason')
            b=port.call(CYCLE,'batch_read',z['bundle'])
            v=port.call(CYCLE,'immediate',chunk)
            need(b['reads']==v['reads'] and not b['refused'] and not v['read_refused'] and
                 v['validation_refused']==z['refused'] and [k for k,_ in b['reads']]==allow,
                 'independent_batch_immediate')
            for k,val in b['reads']:
                ticket=port.call(CYCLE,'scalar_validate',k)
                need(bytes.fromhex(val)==ref[k] and bytes.fromhex(port.call(CYCLE,'scalar_read',k,ticket))==ref[k],
                     'independent_scalar_bytes')
                got[k]=h(ref[k])
        need(set(got)==want,'root_set')
        return [len(want),len(keys)-len(want),h(seal([[k,got[k]] for k in sorted(got)]))]
    def observe(owner,authority,mode,raw,projected,point,anchor):
        nonlocal boots,shadows,reads,held,old_reads,old_held_count
        port,ready=owner.start();tip=h(raw.splitlines()[-1]);ltip=h(projected.splitlines()[-1])
        need(authority.path.read_bytes()==raw and ready['r5']==dict(unified_tip=tip,unified_sha256=h(raw),
             generated_adoptions=point['epoch']-1,execution_permission=False),'worker_history')
        oldready={k:v for k,v in ready.items() if k not in ('cycle','r5')}
        shadow=CommonWorker(inputs,projected,ltip,mode)
        try:
            want_report=confirm(shadow,domain,profile,projected,ltip,mode)
            need(oldready==want_report,'independent_R52_report')
            order=list(reversed(oldkeys))
            a1=port.call(GRAVE,'immediate',order)
            a2=shadow.read._channel.request('immediate',[order])
            need({**a1,'bundle':a1['bundle']['inner']}==a2 and
                 [k for k,_ in a1['reads']]==[k for k in order if k in old_allowed] and
                 [k for k,_,_ in a1['validation_refused']]==[k for k in order if k not in old_allowed],
                 'independent_R52_wire')
            for k,v in a1['reads']:
                tick=port.call(GRAVE,'scalar_validate',k)
                need(bytes.fromhex(v)==oldref[k] and bytes.fromhex(port.call(GRAVE,'scalar_read',k,tick))==oldref[k],
                     'legacy_eager_bytes')
            need(shadow.stop()==want_report and not live_group(shadow.pgid),'shadow_stop')
            shadows+=1
        finally:dispose(shadow)
        ident=h(seal(['r21-r5-generated-stopped-policy-v1',anchor,tip,ltip,profile,
                     ready['state']['term'],ready['state']['checkpoint']]))
        expected={**point,'host':'r21-r5-boot:'+ident,'epoch':point['epoch']+ready['incarnations'],
                  'previous':h(seal(point))}
        need(ready['cycle']==dict(domain=CYCLE,anchor_pin=anchor,sequence=point['epoch'],
             durable_policy=h(seal(point)),point=h(seal(expected)),active=point['active'],
             revoked=point['revoked'],execution_permission=False),'independent_cycle_point')
        z=scan(port,point['active'],point['revoked'])
        v=[len(old_allowed),len(oldkeys)-len(old_allowed),h(seal([[k,h(oldref[k])] for k in sorted(old_allowed)]))]
        boots+=1;reads+=z[0];held+=z[1];old_reads+=v[0];old_held_count+=v[1]
        return port,dict(cycle=z,legacy=v,point=ready['cycle']['point'],unified_tip=tip,
                         legacy_tip=ltip,term=ready['state']['term'],anchor=anchor)
    with tempfile.TemporaryDirectory(prefix='r21-r5-independent-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes()
        need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected'])
        safe=next(k for k in keys if k.startswith('source-inconclusive/'))
        for mode in MODES:
            oldrow=next(x for x in saved['rows'] if x['mode']==mode)
            prefix=fixed('r21-r5-normal/'+mode+'-unified.jsonl')
            projection=fixed('r21-r5-normal/'+mode+'-projection.jsonl')
            need(h(prefix)==oldrow['final_sha256'],'saved_R5_prefix')
            original=None;foreign=None;finals=[]
            for route in ('context_first','revoke_first'):
                name=mode+'-'+route;store=t/(name+'-objects');store.mkdir()
                for fn,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                    b=(d/fn).read_bytes();need(h(b)==pin,'R2_pin')
                    (store/(pin+'.json')).write_bytes(b)
                # The selected history must replay without the orphan object.
                # Compare the other route with the same unselected object present.
                for pin in oldrow['adopted']:
                    b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json');need(h(b)==pin,'adopted_pin')
                    (store/(pin+'.json')).write_bytes(b)
                orphan=oldrow['orphan_pin'];present=route=='revoke_first'
                if present:
                    b=fixed('r21-r5-normal/'+mode+'-'+orphan+'.json');need(h(b)==orphan,'orphan_pin')
                    (store/(orphan+'.json')).write_bytes(b)
                gen=json.loads((store/(genesis.pin+'.json')).read_bytes())
                base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),gen['scope']['reservation_profile'])
                selected=oldrow['adopted'][-1];obj=store/(selected+'.json')
                final_record=json.loads(obj.read_bytes());point=final_record['state']['point'];plan=final_record['state']['plan']
                need(point['epoch']==3 and 'next-inconclusive-reobserve' in point['active'] and
                     'source-inconclusive' not in point['revoked'],'initial_state')
                smaller=[n for n in point['active'] if n!='next-inconclusive-reobserve']
                more=sorted(point['revoked']+['source-inconclusive'])
                path=t/(name+'.jsonl');path.write_bytes(prefix)
                tip=h(prefix.splitlines()[-1]);raw=prefix;projected=projection
                deny(name+':missing_tip',lambda:Authority.reopen(path,domain,profile,base,None),'retained_unified_tip')
                deny(name+':stale_tip',lambda:Authority.reopen(path,domain,profile,base,h(prefix.splitlines()[0])),'unified_tip_mismatch')
                # Corrupt only a scratch copy, and restore exact bytes before proceeding.
                backup=store/'held-original';obj.rename(backup)
                try:
                    deny(name+':missing_adopted',lambda:Authority.reopen(path,domain,profile,base,tip),'checkpoint_object')
                    with obj.open('xb') as f:f.write(backup.read_bytes()+b' ')
                    deny(name+':corrupt_adopted',lambda:Authority.reopen(path,domain,profile,base,tip),'checkpoint_byte_pin')
                finally:
                    if obj.exists():obj.unlink()
                    backup.rename(obj)
                authority=Authority.reopen(path,domain,profile,base,tip)
                need(authority.checked()[1].anchor_pin==selected and authority.checked()[1].legacy==projection and
                     path.read_bytes()==prefix and (store/(orphan+'.json')).exists()==present,'cold_exact_replay')
                cold_checks.append(dict(mode=mode,route=route,orphan_present=present,selected=selected,prefix_sha256=h(prefix)))
                owner=Owner(inputs,authority,mode)
                try:
                    raw=extend(raw,'boot',dict(incarnation=8));projected=extend(projected,'boot',dict(incarnation=8))
                    port,initial=observe(owner,authority,mode,raw,projected,point,selected)
                    ticket=port.call(CYCLE,'scalar_validate',safe)
                    if original is None:original=initial;foreign=ticket
                    else:
                        need(initial==original,'orphan_inert_same_point')
                        deny(name+':foreign_same_point',lambda:port.call(CYCLE,'scalar_read',safe,foreign),'stale_or_wrong_read_evidence')
                    deny(name+':live_adopt',lambda:owner.adopt_policy({}),'worker_still_selected')
                    owner.stop()
                    a1=smaller if route=='context_first' else point['active']
                    r1=point['revoked'] if route=='context_first' else more
                    q1,p1,b1=proposal(owner,store,raw,point,selected,a1,r1,plan)
                    deny(name+':wrong_parent',lambda:owner.adopt_policy({**q1,'parent':genesis.pin}),'candidate_parent')
                    owner.adopt_policy(q1);raw=extend(raw,'cycle_adopt_v5',q1)
                    # Prepare at the old tip; the next boot is itself a new
                    # reservation, so this candidate may not silently survive it.
                    pre,_,bpre=proposal(owner,store,raw,p1,q1['pin'],smaller,more,plan)
                    raw=extend(raw,'boot',dict(incarnation=9));projected=extend(projected,'boot',dict(incarnation=9))
                    port,first=observe(owner,authority,mode,raw,projected,p1,q1['pin'])
                    deny(name+':stale_or_revoked_ticket',lambda:port.call(CYCLE,'scalar_read',safe,ticket),
                         'stale_or_wrong_read_evidence' if route=='context_first' else 'revoked_dependency')
                    owner.stop()
                    deny(name+':candidate_before_boot',lambda:owner.adopt_policy(pre),'stale_candidate_base')
                    q2,p2,b2=proposal(owner,store,raw,p1,q1['pin'],smaller,more,plan)
                    need(q2['pin']!=pre['pin'] and path.read_bytes()==raw,'new_tip_new_candidate')
                    owner.adopt_policy(q2);raw=extend(raw,'cycle_adopt_v5',q2)
                    deny(name+':widening',lambda:owner.prepare_policy(point['active'],more),'context_widening')
                    raw=extend(raw,'boot',dict(incarnation=10));projected=extend(projected,'boot',dict(incarnation=10))
                    port,last=observe(owner,authority,mode,raw,projected,p2,q2['pin'])
                    deny(name+':terminal_revoked',lambda:port.call(CYCLE,'scalar_validate',safe),'revoked_dependency')
                    owner.stop();r,s=authority.checked()
                    need(r==raw and r.startswith(prefix) and s.legacy==projected and s.anchor_pin==q2['pin'] and
                         s.sequence==5 and s.generated_adoptions==4,'final_history')
                    if route=='context_first':
                        # Actual child, not a host-only verify call: a wrong
                        # retained tip must terminate before exposing a read port.
                        bad=Worker(inputs,base,raw,h(raw.splitlines()[0]),h(projected.splitlines()[-1]),mode)
                        try:
                            bad.process.join(30)
                            need(bad.process.exitcode is not None and bad.process.exitcode!=0 and not bad.confirmed,'bad_worker_exit')
                            try:bad.observe_ready()
                            except ValueError as ex:
                                need('worker_unavailable' in str(ex) or 'worker_timeout' in str(ex),'bad_worker_refusal')
                            else:raise ValueError('bad_worker_ready')
                            invalid_workers.append(mode);refusals.append(name+':worker_wrong_tip')
                        finally:dispose(bad)
                    for q,b in ((q1,b1),(pre,bpre),(q2,b2)):
                        need((store/(q['pin']+'.json')).read_bytes()==b,'retained_candidate')
                        (out/(name+'-'+q['pin']+'.json')).write_bytes(b)
                    (out/(name+'-unified.jsonl')).write_bytes(raw)
                    (out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,route=route,initial=initial,first=first,final=last,
                         adopted=[q1['pin'],q2['pin']],stale_candidate=pre['pin'],old_orphan_present=present,
                         prefix_sha256=h(prefix),final_sha256=h(raw)))
                    finals.append(last)
                finally:dispose(owner.worker)
            x,y=finals
            need(x['cycle']==y['cycle'] and x['legacy']==y['legacy'] and x['term']==y['term'] and
                 x['legacy_tip']==y['legacy_tip'] and x['unified_tip']!=y['unified_tip'] and
                 x['point']!=y['point'] and x['anchor']!=y['anchor'],'semantic_equivalence_not_lineage')
    need((boots,shadows,reads,held,old_reads,old_held_count)==(24,24,476,4996,360,240),'independent_counts')
    need(len(rows)==8 and len(cold_checks)==8 and len(invalid_workers)==4 and len(refusals)==88,'independent_domain_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R5_INDEPENDENT_PASS',boots=boots,
         legacy_shadows=shadows,cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
         legacy_root_decisions=old_reads+old_held_count,legacy_reads=old_reads,legacy_refusals=old_held_count,
         generated_candidates=24,adoptions=16,stale_candidates=8,cold_checks=cold_checks,
         wrong_tip_workers=invalid_workers,rows=rows,refusals=refusals,retained_R5_prefix=True,
         worker_history_verified=True,single_authority_log=True,live_cycle_policy_update=False,
         global_revocation_certified=False,external_supervisor_loss_recovered=False,formal_descent=False,
         full_integration=False,production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,reads+held,old_reads+old_held_count)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
