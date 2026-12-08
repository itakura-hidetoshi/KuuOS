"""R21 R6 live fence, same-worker adoption and interrupted durable recovery.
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
    rows=[];refusals=[];deaths=[];cuts=[];boots=updates=reads=held=old_reads=old_denied=0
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
    def observe(port,ready,raw,projected,point,anchor):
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
        z=scan(port,CYCLE,keys,want,ref,4);v=scan(port,GRAVE,oldkeys,old_allowed,oldref,25)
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
    with tempfile.TemporaryDirectory(prefix='r21-r6-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes();need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected'])
        safe=next(k for k in keys if k.startswith('source-inconclusive/'));oldkey=sorted(old_allowed)[0]
        for index,mode in enumerate(MODES):
            row=next(v for v in saved['rows'] if v['mode']==mode)
            store=t/(mode+'-objects');store.mkdir()
            for n,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                b=(d/n).read_bytes();need(h(b)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(b)
            for pin in row['adopted']:
                b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json');need(h(b)==pin,'R5_pin');(store/(pin+'.json')).write_bytes(b)
            anchor=row['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
            p0=json.loads((store/(anchor+'.json')).read_bytes())['state'];point=p0['point'];plan=p0['plan']
            base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),g['scope']['reservation_profile'])
            prefix=fixed('r21-r5-normal/'+mode+'-unified.jsonl');projected=fixed('r21-r5-normal/'+mode+'-projection.jsonl')
            path=t/(mode+'.jsonl');path.write_bytes(prefix);raw=prefix
            authority=Authority.reopen(path,domain,profile,base,h(raw.splitlines()[-1]));owner=Owner(inputs,authority,mode)
            try:
                port,ready=owner.start();boots+=1;w=owner.worker
                raw=extend(raw,'boot',dict(incarnation=8));projected=extend(projected,'boot',dict(incarnation=8))
                initial=observe(port,ready,raw,projected,point,anchor)
                legacy={k:v for k,v in ready.items() if k not in ('cycle','r5')}
                ticket=port.call(CYCLE,'scalar_validate',safe);oldticket=port.call(GRAVE,'scalar_validate',oldkey)
                phases=[];records=[]
                smaller=[n for n in point['active'] if n!='next-inconclusive-reobserve']
                more=sorted(point['revoked']+['source-inconclusive'])
                for j,(active,revoked) in enumerate(((smaller,point['revoked']),(smaller,more)),1):
                    name=mode+':'+str(j)
                    q,nxt,b=proposal(owner,store,raw,point,anchor,active,revoked,plan)
                    need(path.read_bytes()==raw,'generation_not_adoption')
                    target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1])
                    need(owner.freeze_live(q)==tip,'freeze_tip')
                    fenced(name+':before',port,w,safe,oldkey)
                    deny(name+':early_publish',lambda:w.admin.request('publish_cycle',[tip]),'live_history_prefix')
                    deny(name+':owner_early_publish',owner.publish_live,'live_not_committed')
                    need(owner.commit_live()==tip and path.read_bytes()==target,'commit_exact')
                    fenced(name+':after',port,w,safe,oldkey)
                    ready=owner.publish_live();updates+=1
                    need(owner.worker is w and w.process.is_alive() and {k:v for k,v in ready.items() if k not in ('cycle','r5')}==legacy,
                         'same_worker_legacy_state')
                    need(bytes.fromhex(port.call(GRAVE,'scalar_read',oldkey,oldticket))==oldref[oldkey],'unchanged_legacy_ticket')
                    deny(name+':old_cycle_ticket',lambda:port.call(CYCLE,'scalar_read',safe,ticket),
                         'stale_or_wrong_read_evidence' if j==1 else 'revoked_dependency')
                    raw=target;point=nxt;anchor=q['pin'];records.append((q,b))
                    phases.append(observe(port,ready,raw,projected,point,anchor))
                    if j==1:ticket=port.call(CYCLE,'scalar_validate',safe)
                # Third transition remains unpublished: retain the append intent,
                # observe a real process-group death, and replay exact durable bytes.
                q,nxt,b=proposal(owner,store,raw,point,anchor,[],more,plan)
                target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1]);suffix=target[len(raw):]
                need(owner.freeze_live(q)==tip,'third_freeze')
                cut=(0,1,len(suffix)-1,len(suffix))[index]
                deny(mode+':partial',lambda:owner.commit_live(fixture_cut=cut),'injected_append_interruption')
                need(path.read_bytes()==raw+suffix[:cut],'partial_exact')
                fenced(mode+':partial',port,w,safe,oldkey)
                deny(mode+':premature_recovery',owner.recover_dead,'live_death_unconfirmed')
                need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                death=owner.recover_dead()
                need(death['exitcode']==-9 and death['committed'] and death['unified_tip']==tip and
                     death['worker_seen_tip']==h(raw.splitlines()[-1]) and path.read_bytes()==target,'dead_pending_recovery')
                deaths.append(death);cuts.append(dict(mode=mode,cut=cut,suffix_bytes=len(suffix),sha256=h(target)))
                deny(mode+':dead_port',lambda:port.call(GRAVE,'scalar_validate',oldkey),'inactive_generation')
                raw=target;records.append((q,b));point=nxt;anchor=q['pin']
                authority=Authority.reopen(path,domain,profile,base,tip);owner=Owner(inputs,authority,mode)
                port,ready=owner.start();boots+=1
                raw=extend(raw,'boot',dict(incarnation=9));projected=extend(projected,'boot',dict(incarnation=9))
                recovered=observe(port,ready,raw,projected,point,anchor)
                need(recovered['cycle']==phases[-1]['cycle'] and recovered['legacy']==initial['legacy'] and
                     recovered['term']!=initial['term'],'recovered_state')
                owner.stop()
                final,state=authority.checked()
                need(final==raw and final.startswith(prefix) and state.legacy==projected and state.sequence==6 and
                     state.generated_adoptions==5 and state.boots==9,'retained_prefix')
                for q,b in records:
                    need((store/(q['pin']+'.json')).read_bytes()==b,'retained_candidate')
                    (out/(mode+'-'+q['pin']+'.json')).write_bytes(b)
                (out/(mode+'-unified.jsonl')).write_bytes(raw);(out/(mode+'-projection.jsonl')).write_bytes(projected)
                rows.append(dict(mode=mode,initial=initial,live=phases,recovered=recovered,prefix_sha256=h(prefix),final_sha256=h(raw)))
            finally:dispose(owner.worker)
    need((boots,updates,reads,held,old_reads,old_denied)==(8,8,296,3352,240,160),'exact_counts')
    need(len(rows)==4 and len(deaths)==4 and len(cuts)==4 and len(refusals)==96,'domain_counts')
    need(all([r['initial']['cycle'][0],*[v['cycle'][0] for v in r['live']],r['recovered']['cycle'][0]]==[45,29,0,0] for r in rows),'live_partition')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R6_LIVE_CYCLE_PASS',boots=boots,live_publications=updates,
        cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        actual_deaths=len(deaths),partial_cuts=cuts,rows=rows,refusals=refusals,deaths=deaths,
        scoped_fenced_live_cycle_update=True,single_authority_log=True,retained_R5_prefix=True,
        uninterrupted_reading=False,live_legacy_policy_update=False,global_revocation_certified=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,updates,reads+held,old_reads+old_denied)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
