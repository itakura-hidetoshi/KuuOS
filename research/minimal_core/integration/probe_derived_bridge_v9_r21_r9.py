"""R21 R9 actual cross-domain derived views and scoped revocation propagation.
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
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import Bridge,generate,native_descriptor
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
    rows=[];refusals=[];deaths=[];boots=updates=legacy_updates=stopped_updates=reads=held=old_reads=old_denied=bridge_reads=bridge_held=0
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
    e8=c/'evidence/integration/reassembly-v9-r21-atomic-dual-r8-independent'
    saved8=json.loads((e8/'receipt.json').read_bytes())
    need(saved8['status']=='SCOPED_REASSEMBLY_V9_R21_R8_INDEPENDENT_PASS','R8_scope')
    specs=(
        ('view/cycle-local',CYCLE,('root/cycle',)),
        ('view/grave-local',GRAVE,('root/grave',)),
        ('view/cycle-from-grave',CYCLE,('root/grave',)),
        ('view/grave-from-cycle',GRAVE,('root/cycle',)),
        ('view/cycle-combined',CYCLE,('view/cycle-from-grave','view/grave-from-cycle')),
        ('view/grave-combined',GRAVE,('view/cycle-combined',)),
    )
    viewnames=[x[0] for x in specs]
    def fixed8(n):
        b=(e8/n).read_bytes();need(h(b)==saved8['files'][n],'R8_member:'+n);return b
    def expected_manifest(raw,cycle_key,grave_key):
        origin=cycle_key.split('/')[0];pin=h(ref[cycle_key]);b=a.binding(grave_key)
        nodes={'root/cycle':dict(kind='native_root',domain=CYCLE,key=cycle_key,origin=origin,sha256=pin,
                    identity=h(seal([CYCLE,ARCHIVE,INVENTORY,cycle_key,pin,origin]))),
               'root/grave':dict(kind='native_root',domain=GRAVE,key=grave_key,origin=b.origin,
                    sha256=h(oldref[grave_key]),identity=b.identity)}
        graph={tag+'/'+key:[tag+'/'+p for p in ps] for tag,source in
               (('native/'+CYCLE,inv['case_parents']),('native/'+GRAVE,a.graph())) for key,ps in source.items()}
        graph['root/cycle']=['native/'+CYCLE+'/'+origin];graph['root/grave']=['native/'+GRAVE+'/'+b.origin]
        blobs={}
        for name,target,parents in specs:
            v=dict(schema='r21-r9-cross-domain-views-v1',view=name,target=target,
                   parents=[dict(node=k,identity=nodes[k]['identity'],sha256=nodes[k]['sha256']) for k in parents],
                   authority=False,execution_permission=False)
            b=seal(v)+b'\n';pin=h(b);blobs[name]=b
            nodes[name]=dict(kind='derived_view',domain=target,parents=list(parents),sha256=pin,
                identity=h(seal(['r21-r9-cross-domain-views-v1',name,target,pin])))
            graph[name]=list(parents)
        return dict(schema='r21-r9-cross-domain-views-v1',creation_tip=h(raw.splitlines()[-1]),creation_sha256=h(raw),
            cycle_archive=ARCHIVE,cycle_inventory=INVENTORY,legacy_domain=domain.identity,nodes=nodes,graph=graph,
            authority=False,execution_permission=False),blobs
    def scan_bridge(bridge,expected,blobs,cycle_revoked,legacy_revoked):
        nonlocal bridge_reads,bridge_held
        blocked=closure(expected['graph'],['native/'+CYCLE+'/'+x for x in cycle_revoked]+
                                             ['native/'+GRAVE+'/'+x for x in legacy_revoked])
        allowed=[];denied=[];tickets={}
        for name in viewnames:
            if name in blocked:
                try:bridge.validate(name)
                except ValueError as ex:need(str(ex)=='HOLD:bridge_revoked_dependency','bridge_reason');denied.append(name)
                else:raise ValueError('revoked_view:'+name)
            else:
                e=bridge.validate(name)
                need(e['manifest']==bridge.pin and e['execution_permission'] is False and
                     e['content']==h(blobs[name]) and bridge.read(name,e)==blobs[name],'bridge_exact_bytes')
                allowed.append(name);tickets[name]=e
        bridge_reads+=len(allowed);bridge_held+=len(denied)
        return dict(allowed=allowed,denied=denied,content_sha256={n:h(blobs[n]) for n in allowed}),tickets
    # Same-content roots remain distinct native bindings. This is an actual
    # R19 copied learning root, not a claim of unrelated causal histories.
    same_a='source-inconclusive/LearnOS/snapshot.json'
    same_b='next-inconclusive-reobserve/source/learn.json'
    need(ref[same_a]==ref[same_b] and
         native_descriptor(CYCLE,same_a,inv,a)['identity']!=native_descriptor(CYCLE,same_b,inv,a)['identity'],
         'equal_bytes_distinct_bindings')
    overlap=set(v['sha256'] for v in inv['roots'].values())&set(a.binding(k).content_sha256 for k in oldkeys)
    with tempfile.TemporaryDirectory(prefix='r21-r9-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes();need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected']);safe=same_a;oldkey=sorted(want1)[0]
        for mode in MODES:
            row=next(v for v in saved['rows'] if v['mode']==mode)
            writable=mode in ('sequential','batch')
            # Writable cases continue the R8 precommit-death saved histories.
            # Seed/direct retain the R7 parent because R8 revoked their last
            # legacy root. All R8 evidence is still re-executed by CI.
            if writable:
                parent_row=next(v for v in saved8['rows'] if v['mode']==mode and v['boundary']=='frozen')
                stem=mode+'-frozen'
                prefix=fixed8('r21-r8-independent-normal/'+stem+'-unified.jsonl')
                projection=fixed8('r21-r8-independent-normal/'+stem+'-projection.jsonl')
                inc0=14
            else:
                parent_row=next(v for v in saved7['rows'] if v['mode']==mode and v['boundary']=='read_only')
                stem=mode+'-read_only'
                prefix=fixed7('r21-r7-independent-normal/'+stem+'-unified.jsonl')
                projection=fixed7('r21-r7-independent-normal/'+stem+'-projection.jsonl')
                inc0=12
            need(h(prefix)==parent_row['final_sha256'] and parent_row['final']['cycle'][:2]==[45,183] and
                 parent_row['final']['legacy'][:2]==[1,24],'selected_parent')
            for route in ('legacy_first','cycle_first'):
                name=mode+'-'+route;store=t/(name+'-objects');store.mkdir()
                mstore=t/(name+'-manifests');mstore.mkdir()
                for n,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                    b=(d/n).read_bytes();need(h(b)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(b)
                for pin in row['adopted']:
                    b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json')
                    need(h(b)==pin,'R5_pin');(store/(pin+'.json')).write_bytes(b)
                anchor=row['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
                initial_state=json.loads((store/(anchor+'.json')).read_bytes())['state']
                point=initial_state['point'];plan=initial_state['plan']
                need(parent_row['final']['anchor']==anchor and point['epoch']==3,'selected_anchor')
                base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),g['scope']['reservation_profile'])
                path=t/(name+'.jsonl');path.write_bytes(prefix);raw=prefix;projected=projection;inc=inc0
                authority=Authority.reopen(path,domain,profile,base,h(raw.splitlines()[-1]));owner=Owner(inputs,authority,mode)
                def start_here():
                    nonlocal raw,projected,boots
                    raw=extend(raw,'boot',dict(incarnation=inc));projected=extend(projected,'boot',dict(incarnation=inc))
                    p,r=owner.start();boots+=1;need(path.read_bytes()==raw,'boot_exact');return p,r
                try:
                    port,ready=start_here();w=owner.worker
                    legacy_rev=rev1;oldwant=want1
                    initial=observe(port,ready,raw,projected,point,anchor,oldwant)
                    initial_manifest,blobs=expected_manifest(raw,safe,oldkey)
                    mbytes=seal(initial_manifest)+b'\n';mpin=h(mbytes)
                    need(generate(owner,port,mstore,safe,oldkey)==mpin and
                         generate(owner,port,mstore,safe,oldkey)==mpin and
                         (mstore/(mpin+'.json')).read_bytes()==mbytes and path.read_bytes()==raw,
                         'actual_generation_inert')
                    deny(name+':missing_pin',lambda:Bridge(owner,port,mstore,None),'bridge_manifest_pin')
                    deny(name+':missing_object',lambda:Bridge(owner,port,mstore,'0'*64),'bridge_manifest_object')
                    obj=mstore/(mpin+'.json');obj.write_bytes(mbytes+b' ')
                    try:deny(name+':corrupt_object',lambda:Bridge(owner,port,mstore,mpin),'bridge_manifest_bytes')
                    finally:obj.write_bytes(mbytes)
                    # Correct hash of an invented edge is not an admissible
                    # dependency. Test a forged graph in the scratch store.
                    bad=json.loads(mbytes);bad['graph']['view/cycle-local']=['root/grave']
                    bb=seal(bad)+b'\n';bp=h(bb);(mstore/(bp+'.json')).write_bytes(bb)
                    deny(name+':invented_edge',lambda:Bridge(owner,port,mstore,bp),'bridge_manifest_exact')
                    bridge=Bridge(owner,port,mstore,mpin)
                    initial_views,tickets=scan_bridge(bridge,initial_manifest,blobs,point['revoked'],legacy_rev)
                    need(len(initial_views['allowed'])==6 and len(initial_manifest['graph'])==118,'initial_views')
                    deny(name+':unknown_view',lambda:bridge.validate('view/unknown'),'bridge_view')
                    deny(name+':wrong_ticket',lambda:bridge.read('view/cycle-local',tickets['view/grave-local']),'stale_or_wrong_bridge_evidence')
                    phases=[];records=[]
                    order=('legacy','cycle') if route=='legacy_first' else ('cycle','legacy')
                    for index,tag in enumerate(order):
                        phase=name+':'+tag;prior_port=port;prior_bridge=bridge
                        if tag=='cycle':
                            more=sorted(point['revoked']+['source-inconclusive'])
                            q,p,b=proposal(owner,store,raw,point,anchor,point['active'],more,plan)
                            target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1])
                            need(owner.freeze_live(q)==tip,'cycle_freeze')
                            fenced(phase,port,w,safe,oldkey)
                            deny(phase+':bridge_frozen',lambda:bridge.validate('view/cycle-local'),'live_policy_frozen')
                            need(owner.commit_live()==tip,'cycle_commit')
                            ready=owner.publish_live();updates+=1
                            raw=target;point=p;anchor=q['pin'];records.append((q,b))
                        else:
                            target=extend(raw,'configure',cfg2);tip=h(target.splitlines()[-1])
                            if writable:
                                need(owner.freeze_legacy(contexts,rev2)==tip,'legacy_freeze')
                                fenced(phase,port,w,safe,oldkey)
                                deny(phase+':bridge_frozen',lambda:bridge.validate('view/grave-local'),'live_policy_frozen')
                                need(owner.commit_live()==tip,'legacy_commit')
                                ready=owner.publish_live();legacy_updates+=1
                                raw=target;projected=extend(projected,'configure',cfg2)
                            else:
                                deny(phase+':read_only_owner',lambda:owner.freeze_legacy(contexts,rev2),'read_only_witness_route')
                                deny(phase+':read_only_worker',lambda:w.admin.request('freeze_legacy',[authority.tip,tip]),'read_only_witness_route')
                                need(path.read_bytes()==raw and owner._live is None,'read_only_inert')
                                owner.stop()
                                deny(phase+':stopped_bridge',lambda:prior_bridge.validate('view/cycle-local'),'inactive_generation')
                                owner.configure(contexts,rev2);raw=target;projected=extend(projected,'configure',cfg2)
                                inc+=1;port,ready=start_here();w=owner.worker
                                bridge=Bridge(owner,port,mstore,mpin);stopped_updates+=1
                            legacy_rev=rev2;oldwant=want2
                        need(path.read_bytes()==raw and obj.read_bytes()==mbytes,'immutable_view_manifest')
                        obs=observe(port,ready,raw,projected,point,anchor,oldwant)
                        views,newtickets=scan_bridge(bridge,initial_manifest,blobs,point['revoked'],legacy_rev)
                        if index==0:
                            expected_alive=['view/cycle-local','view/grave-from-cycle'] if tag=='legacy' else ['view/grave-local','view/cycle-from-grave']
                            need(set(views['allowed'])==set(expected_alive) and len(views['denied'])==4,'first_transitive_closure')
                            k=expected_alive[0];badk='view/cycle-from-grave' if tag=='legacy' else 'view/grave-from-cycle'
                            deny(phase+':stale_surviving_ticket',lambda:bridge.read(k,tickets[k]),'stale_or_wrong_bridge_evidence')
                            deny(phase+':cross_domain_blocked',lambda:bridge.validate(badk),'bridge_revoked_dependency')
                            before_names=sorted(p.name for p in mstore.iterdir())
                            deny(phase+':revoked_source_generate',lambda:generate(owner,port,mstore,safe,oldkey),'bridge_revoked_dependency')
                            need(sorted(p.name for p in mstore.iterdir())==before_names,'refused_generation_inert')
                        else:need(not views['allowed'] and len(views['denied'])==6,'all_dependent_views_held')
                        phases.append(dict(domain=tag,native=obs,views=views))
                    oldbridge=bridge
                    need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                    os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                    death=owner.recover_dead();need(death['exitcode']==-9 and death['group_nonrunning'] and
                        death['unified_tip']==h(raw.splitlines()[-1]),'actual_death')
                    deaths.append(dict(mode=mode,route=route,record=death))
                    deny(name+':dead_bridge',lambda:oldbridge.validate('view/grave-local'),'inactive_generation')
                    authority=Authority.reopen(path,domain,profile,base,h(raw.splitlines()[-1]));owner=Owner(inputs,authority,mode)
                    inc+=1;port,ready=start_here();bridge=Bridge(owner,port,mstore,mpin)
                    recovered=observe(port,ready,raw,projected,point,anchor,want2)
                    final_views,_=scan_bridge(bridge,initial_manifest,blobs,point['revoked'],legacy_rev)
                    need(final_views==phases[-1]['views'] and recovered['cycle']==phases[-1]['native']['cycle'] and
                         recovered['legacy']==phases[-1]['native']['legacy'] and obj.read_bytes()==mbytes,'recovered_views')
                    owner.stop();r,s=authority.checked()
                    need(r==raw and r.startswith(prefix) and s.legacy==projected and s.sequence==4 and
                         s.generated_adoptions==3 and s.boots==inc,'retained_parent')
                    for q,b in records:
                        need((store/(q['pin']+'.json')).read_bytes()==b,'retained_checkpoint')
                        (out/(name+'-'+q['pin']+'.json')).write_bytes(b)
                    (out/(name+'-manifest.json')).write_bytes(mbytes)
                    (out/(name+'-rejected-edge.json')).write_bytes(bb)
                    (out/(name+'-unified.jsonl')).write_bytes(raw)
                    (out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,route=route,initial=initial,initial_views=initial_views,
                        phases=phases,recovered=recovered,recovered_views=final_views,manifest=mpin,
                        prefix_sha256=h(prefix),final_sha256=h(raw)))
                finally:dispose(owner.worker)
    need((boots,updates,legacy_updates,stopped_updates,reads,held,old_reads,old_denied,bridge_reads,bridge_held)==
         (20,8,4,4,540,6756,12,788,64,128),'exact_counts')
    need(len(rows)==8 and len(deaths)==8 and len(refusals)==140,'domain_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R9_DERIVED_BRIDGE_PASS',boots=boots,
        live_cycle_publications=updates,live_legacy_publications=legacy_updates,stopped_legacy_updates=stopped_updates,
        actual_deaths=len(deaths),cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        bridge_decisions=bridge_reads+bridge_held,bridge_reads=bridge_reads,bridge_refusals=bridge_held,
        manifest_cases=len(rows),graph_nodes=118,derived_views_per_manifest=6,
        cross_domain_equal_content_hashes=len(overlap),equal_content_distinct_bindings=True,
        rows=rows,deaths=deaths,refusals=refusals,scoped_derived_revocation=True,single_authority_log=True,
        historical_cross_domain_edges_certified=False,global_revocation_certified=False,
        production_authority=False,execution_permission=False,external_supervisor_loss_recovered=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,reads+held,old_reads+old_denied,bridge_reads+bridge_held)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
