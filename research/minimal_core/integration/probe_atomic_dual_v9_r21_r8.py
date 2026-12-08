"""R21 R8 atomic dual adoption and exact recovery across four boot modes.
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
    rows=[];refusals=[];deaths=[];cuts=[];boots=updates=live_duals=stopped_duals=recovered_duals=reads=held=old_reads=old_denied=0
    e6=c/'evidence/integration/reassembly-v9-r21-live-cycle-r6-independent'
    saved6=json.loads((e6/'receipt.json').read_bytes())
    need(saved6['status']=='SCOPED_REASSEMBLY_V9_R21_R6_INDEPENDENT_PASS','R6_scope')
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
        lines=raw.splitlines();return raw+seal(dict(seq=len(lines),parent=h(lines[-1]),kind=kind,data=data))+b'\n'
    def scan(port,tag,allkeys,want,reference,n):
        actual={}
        for i in range(0,len(allkeys),n):
            chunk=allkeys[i:i+n];allow=[k for k in chunk if k in want];block=[k for k in chunk if k not in want]
            z=port.call(tag,'immediate',chunk)
            need([k for k,_ in z['reads']]==allow and [k for k,_,_ in z['validation_refused']]==block and not z['read_refused'],'read_partition')
            batch=port.call(tag,'batch_read',z['bundle'])
            need(batch['reads']==z['reads'] and not batch['refused'],'batch_exact')
            for k,v in z['reads']:
                t=port.call(tag,'scalar_validate',k)
                need(bytes.fromhex(v)==reference[k] and bytes.fromhex(port.call(tag,'scalar_read',k,t))==reference[k],'eager_bytes')
                actual[k]=h(reference[k])
        need(set(actual)==want,'root_set')
        return [len(want),len(allkeys)-len(want),h(seal([[k,actual[k]] for k in sorted(actual)]))]
    def observe(port,ready,raw,projected,point,anchor,want_old):
        nonlocal reads,held,old_reads,old_denied
        tip=h(raw.splitlines()[-1]);ltip=h(projected.splitlines()[-1])
        need(ready['r5']==dict(unified_tip=tip,unified_sha256=h(raw),generated_adoptions=point['epoch']-1,execution_permission=False)
             and ready['transcript_tip']==ltip,'worker_history')
        identity=h(seal(['r21-r5-generated-stopped-policy-v1',anchor,tip,ltip,profile,ready['state']['term'],ready['state']['checkpoint']]))
        p={**point,'host':'r21-r5-boot:'+identity,'epoch':point['epoch']+ready['incarnations'],'previous':h(seal(point))}
        need(ready['cycle']==dict(domain=CYCLE,anchor_pin=anchor,sequence=point['epoch'],durable_policy=h(seal(point)),
             point=h(seal(p)),active=point['active'],revoked=point['revoked'],execution_permission=False),'worker_point')
        want={k for k in keys if k.split('/',1)[0] in point['active'] and
              k.split('/',1)[0] not in closure(inv['case_parents'],point['revoked'])}
        z=scan(port,CYCLE,keys,want,ref,4);v=scan(port,GRAVE,oldkeys,want_old,oldref,25)
        reads+=z[0];held+=z[1];old_reads+=v[0];old_denied+=v[1]
        return dict(cycle=z,legacy=v,tip=tip,point=ready['cycle']['point'],term=ready['state']['term'],anchor=anchor)
    def proposal(owner,store,raw,point,parent,active,revoked,plan):
        p={**point,'epoch':point['epoch']+1,'previous':h(seal(point)),'active':active,'revoked':revoked}
        record=dict(schema='r16_paired_checkpoint_v1',sequence=p['epoch'],parent=parent,
            scope=dict(schema='r21-r5-generated-stopped-policy-v1',cycle=CYCLE,archive=ARCHIVE,inventory=INVENTORY,
                       authority_tip=h(raw.splitlines()[-1]),prior_policy=h(seal(point))),
            transcript_sha256=h(raw),state=dict(point=p,plan=plan),receipts=[],rows=[],authority=False,execution_permission=False)
        blob=seal(record)+b'\n';pin=h(blob);q=owner.prepare_live(active,revoked)
        need(q==dict(parent=parent,base_tip=h(raw.splitlines()[-1]),active=active,revoked=revoked,pin=pin)
             and (store/(pin+'.json')).read_bytes()==blob,'independent_proposal')
        return q,p,blob
    def fenced(name,port,w,safe,oldkey):
        deny(name+':gate',lambda:port.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':worker_cycle',lambda:w.read.call(CYCLE,'scalar_validate',safe),'live_policy_frozen')
        deny(name+':worker_legacy',lambda:w.read.call(GRAVE,'scalar_validate',oldkey),'live_policy_frozen')
    def fixed6(n):
        b=(e6/n).read_bytes();need(h(b)==saved6['files'][n],'R6_member:'+n);return b
    def eligible(rev):
        blocked=closure(a.graph(),rev)
        return {k for k in oldkeys if (contexts[k.split('/')[0]]=='all' or
            k.endswith('/'+contexts[k.split('/')[0]])) and a.binding(k).origin not in blocked}
    # Select a known origin from the fixed archive, not a guessed node.
    options=[sorted(set(old_rev)|{a.binding(k).origin}) for k in sorted(old_allowed)]
    rev1=next(v for v in options if 0<len(eligible(v))<len(old_allowed))
    want1=eligible(rev1)
    rev2=sorted(set(rev1)|{a.binding(k).origin for k in want1})
    want2=eligible(rev2)
    need(0<len(want1)<15 and not want2,'legacy_reference_partition')
    cfg2=dict(contexts=contexts,revoked=rev2)
    e7=c/'evidence/integration/reassembly-v9-r21-dual-route-r7-independent'
    saved7=json.loads((e7/'receipt.json').read_bytes())
    need(saved7['status']=='SCOPED_REASSEMBLY_V9_R21_R7_INDEPENDENT_PASS','R7_scope')
    def fixed7(n):
        b=(e7/n).read_bytes();need(h(b)==saved7['files'][n],'R7_member:'+n);return b
    with tempfile.TemporaryDirectory(prefix='r21-r8-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes();need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected'])
        safe=next(k for k in keys if k.startswith('source-inconclusive/'));oldkey=sorted(want1)[0]
        for mode in MODES:
            row=next(v for v in saved['rows'] if v['mode']==mode)
            writable=mode in ('sequential','batch')
            boundary='committed' if writable else 'read_only'
            row7=next(v for v in saved7['rows'] if v['mode']==mode and v['boundary']==boundary)
            parent_name=mode+'-'+boundary
            prefix=fixed7('r21-r7-independent-normal/'+parent_name+'-unified.jsonl')
            projection=fixed7('r21-r7-independent-normal/'+parent_name+'-projection.jsonl')
            need(h(prefix)==row7['final_sha256'] and row7['final']['cycle'][:2]==[45,183] and
                 row7['final']['legacy'][:2]==[1,24] and row7['adopted'],'R7_selected_prefix')
            for scenario in (('live','partial_death') if writable else ('stopped',)):
                name=mode+'-'+scenario;store=t/(name+'-objects');store.mkdir()
                for n,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                    b=(d/n).read_bytes();need(h(b)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(b)
                for pin in row['adopted']:
                    b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json')
                    need(h(b)==pin,'R5_pin');(store/(pin+'.json')).write_bytes(b)
                anchor=row['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
                p0=json.loads((store/(anchor+'.json')).read_bytes())['state'];point=p0['point'];plan=p0['plan']
                need(row7['final']['anchor']==anchor and point['epoch']==3,'R7_selected_anchor')
                base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),g['scope']['reservation_profile'])
                path=t/(name+'.jsonl');path.write_bytes(prefix);raw=prefix;projected=projection
                authority=Authority.reopen(path,domain,profile,base,h(raw.splitlines()[-1]));owner=Owner(inputs,authority,mode)
                inc=12;records=[]
                def start_here():
                    nonlocal raw,projected,boots
                    raw=extend(raw,'boot',dict(incarnation=inc))
                    projected=extend(projected,'boot',dict(incarnation=inc))
                    p,r=owner.start();boots+=1
                    need(path.read_bytes()==raw,'actual_boot_bytes')
                    return p,r
                try:
                    port,ready=start_here();w=owner.worker
                    initial=observe(port,ready,raw,projected,point,anchor,want1)
                    need(ready['state']['revoked']==rev1 and ready['state']['contexts']==contexts,'R7_legacy_policy')
                    ct=port.call(CYCLE,'scalar_validate',safe);lt=port.call(GRAVE,'scalar_validate',oldkey)
                    smaller=[n for n in point['active'] if n!='next-inconclusive-reobserve']
                    q,p,b=proposal(owner,store,raw,point,anchor,smaller,point['revoked'],plan)
                    body=dict(cycle=q,legacy=cfg2)
                    target=extend(raw,DUAL,body);tip=h(target.splitlines()[-1])
                    projected_target=extend(projected,'configure',cfg2)
                    prior_tip=authority.tip;prior_ltip=ready['transcript_tip'];prior_ready=ready
                    # Neither a valid cycle half nor a valid legacy half can
                    # commit an invalid pair. These are actual prepare calls.
                    deny(name+':invalid_legacy',lambda:authority.prepare(DUAL,dict(cycle=q,
                         legacy=dict(contexts=contexts,revoked=rev1))),'dual_legacy_tighten_only')
                    deny(name+':invalid_cycle',lambda:authority.prepare(DUAL,dict(cycle={**q,'base_tip':'0'*64},
                         legacy=cfg2)),'stale_candidate_base')
                    deny(name+':unknown_legacy',lambda:authority.prepare(DUAL,dict(cycle=q,
                         legacy=dict(contexts=contexts,revoked=sorted(rev2+['unknown-fixture-node'])))),'unknown_revocation')
                    need(path.read_bytes()==raw and authority.tip==prior_tip and authority.pending is None and
                         authority.checked()[1].anchor_pin==anchor and
                         bytes.fromhex(port.call(CYCLE,'scalar_read',safe,ct))==ref[safe] and
                         bytes.fromhex(port.call(GRAVE,'scalar_read',oldkey,lt))==oldref[oldkey],
                         'invalid_pairs_inert')
                    if writable:
                        need(owner.freeze_dual(q,contexts,rev2)==tip,'dual_freeze')
                        fenced(name+':frozen',port,w,safe,oldkey)
                        deny(name+':wrong_kind',lambda:w.admin.request('publish_cycle',[tip]),'publish_kind')
                        deny(name+':early_worker',lambda:w.admin.request('publish_dual',[tip]),'live_history_prefix')
                        deny(name+':early_owner',owner.publish_live,'live_not_committed')
                        if scenario=='live':
                            need(owner.commit_live()==tip and path.read_bytes()==target,'dual_commit')
                            fenced(name+':committed',port,w,safe,oldkey)
                            ready=owner.publish_live();live_duals+=1
                            need(owner.worker is w and w.process.is_alive() and
                                 ready['state']['term']==prior_ready['state']['term'] and
                                 ready['state']['checkpoint']!=prior_ready['state']['checkpoint'] and
                                 ready['cycle']['anchor_pin']==q['pin'] and
                                 ready['counts']=={k:prior_ready['counts'][k]+v for k,v in
                                     dict(handovers=0,group_updates=1,witness_updates=3,projection_syncs=1).items()},
                                 'actual_dual_publication')
                        else:
                            suffix=target[len(raw):];cut=1 if mode=='sequential' else len(suffix)-1
                            deny(name+':cut',lambda:owner.commit_live(fixture_cut=cut),'injected_append_interruption')
                            need(path.read_bytes()==raw+suffix[:cut] and authority.pending is not None,'partial_exact')
                            fenced(name+':partial',port,w,safe,oldkey)
                            deny(name+':premature_recovery',owner.recover_dead,'live_death_unconfirmed')
                            need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                            os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                            death=owner.recover_dead()
                            need(death['exitcode']==-9 and death['committed'] and death['group_nonrunning'] and
                                 death['worker_seen_tip']==prior_tip and death['unified_tip']==tip and
                                 death['reserved_tip']==prior_ltip and death['durable_legacy_tip']==h(projected_target.splitlines()[-1]) and
                                 path.read_bytes()==target,'dual_pending_death')
                            deaths.append(dict(mode=mode,record=death))
                            cuts.append(dict(mode=mode,cut=cut,suffix_bytes=len(suffix),target_sha256=h(target)))
                            recovered_duals+=1
                            deny(name+':dead_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                    else:
                        deny(name+':read_only_owner',lambda:owner.freeze_dual(q,contexts,rev2),'read_only_witness_route')
                        deny(name+':read_only_worker',lambda:w.admin.request('freeze_dual',[prior_tip,tip]),'read_only_witness_route')
                        need(owner._live is None and authority.pending is None and path.read_bytes()==raw and
                             bytes.fromhex(port.call(GRAVE,'scalar_read',oldkey,lt))==oldref[oldkey],'read_only_inert')
                        owner.stop()
                        deny(name+':stopped_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                        need(owner.adopt_dual(q,contexts,rev2)==tip and path.read_bytes()==target,'stopped_atomic_adoption')
                        stopped_duals+=1
                    raw=target;projected=projected_target;point=p;anchor=q['pin'];records.append((q,b))
                    need(authority.checked()[1].anchor_pin==anchor and authority.checked()[1].legacy==projected,
                         'both_or_neither_durable')
                    if scenario!='live':
                        authority=Authority.reopen(path,domain,profile,base,tip);owner=Owner(inputs,authority,mode)
                        inc+=1;port,ready=start_here();w=owner.worker
                    deny(name+':old_legacy_ticket',lambda:port.call(GRAVE,'scalar_read',oldkey,lt),
                         'stale_checkpoint_evidence' if scenario=='live' else 'stale_coordinator_evidence')
                    deny(name+':old_cycle_ticket',lambda:port.call(CYCLE,'scalar_read',safe,ct),'stale_or_wrong_read_evidence')
                    second=observe(port,ready,raw,projected,point,anchor,want2)
                    # A subsequent ordinary R5 event must continue the exact
                    # dual history rather than fork or translate it.
                    ticket=port.call(CYCLE,'scalar_validate',safe)
                    more=sorted(point['revoked']+['source-inconclusive'])
                    q,p,b=proposal(owner,store,raw,point,anchor,point['active'],more,plan)
                    target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1])
                    need(owner.freeze_live(q)==tip,'post_dual_cycle_freeze')
                    fenced(name+':post_dual_cycle',port,w,safe,oldkey)
                    need(owner.commit_live()==tip,'post_dual_cycle_commit')
                    ready=owner.publish_live();updates+=1
                    deny(name+':post_dual_revoked',lambda:port.call(CYCLE,'scalar_read',safe,ticket),'revoked_dependency')
                    raw=target;point=p;anchor=q['pin'];records.append((q,b))
                    third=observe(port,ready,raw,projected,point,anchor,want2)
                    owner.stop()
                    deny(name+':retired_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                    authority=Authority.reopen(path,domain,profile,base,tip);owner=Owner(inputs,authority,mode)
                    inc+=1;port,ready=start_here()
                    recovered=observe(port,ready,raw,projected,point,anchor,want2)
                    need(recovered['cycle']==third['cycle'] and recovered['legacy']==third['legacy'] and
                         recovered['term']!=third['term'],'cold_replay')
                    owner.stop();r,s=authority.checked()
                    need(r==raw and r.startswith(prefix) and s.legacy==projected and s.sequence==5 and
                         s.generated_adoptions==4 and s.boots==inc and
                         sum(json.loads(x).get('kind')==DUAL for x in raw.splitlines())==1,'retained_R7_prefix')
                    for q,b in records:
                        need((store/(q['pin']+'.json')).read_bytes()==b,'retained_checkpoint')
                        (out/(name+'-'+q['pin']+'.json')).write_bytes(b)
                    (out/(name+'-unified.jsonl')).write_bytes(raw);(out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,scenario=scenario,initial=initial,dual=second,cycle=third,recovered=recovered,
                        prefix_sha256=h(prefix),final_sha256=h(raw)))
                finally:dispose(owner.worker)
    need((boots,updates,live_duals,stopped_duals,recovered_duals,reads,held,old_reads,old_denied)==
         (16,6,2,2,2,444,5028,6,594),'exact_counts')
    need(len(rows)==6 and len(deaths)==2 and len(cuts)==2 and len(refusals)==108,'domain_counts')
    need(all([r[k]['cycle'][0] for k in ('initial','dual','cycle','recovered')]==[45,29,0,0] and
             [r[k]['legacy'][0] for k in ('initial','dual','cycle','recovered')]==[1,0,0,0]
             for r in rows),'dual_partition')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R8_ATOMIC_DUAL_PASS',boots=boots,
        live_cycle_publications=updates,live_dual_publications=live_duals,
        stopped_dual_adoptions=stopped_duals,recovered_dual_adoptions=recovered_duals,
        actual_deaths=len(deaths),partial_cuts=cuts,
        cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        rows=rows,refusals=refusals,deaths=deaths,retained_R7_prefix=True,single_authority_log=True,
        scoped_atomic_dual_adoption=True,all_modes_live_dual_update=False,
        uninterrupted_reading=False,global_revocation_certified=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,updates,live_duals,reads+held,old_reads+old_denied)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
