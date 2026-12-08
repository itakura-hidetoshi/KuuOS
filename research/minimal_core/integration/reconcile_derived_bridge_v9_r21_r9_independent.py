"""Independent R9: retained manifest replay, equal bytes distinct contexts, atomic dual revocation.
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
    rows=[];refusals=[];deaths=[];boots=shadows=updates=live_duals=stopped_duals=reads=held=old_reads=old_denied=bridge_reads=bridge_held=0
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
    e9=c/'evidence/integration/reassembly-v9-r21-derived-bridge-r9'
    saved9=json.loads((e9/'receipt.json').read_bytes())
    need(saved9['status']=='SCOPED_REASSEMBLY_V9_R21_R9_DERIVED_BRIDGE_PASS','R9_scope')
    def fixed9(n):
        b=(e9/n).read_bytes();need(h(b)==saved9['files'][n],'R9_member:'+n);return b
    same_a='source-inconclusive/LearnOS/snapshot.json'
    same_b='next-inconclusive-reobserve/source/learn.json'
    need(ref[same_a]==ref[same_b] and
         native_descriptor(CYCLE,same_a,inv,a)['identity']!=native_descriptor(CYCLE,same_b,inv,a)['identity'],
         'same_bytes_distinct_origins')
    need(saved9['cross_domain_equal_content_hashes']==0,'fixed_cross_domain_overlap')
    # Independent source eligibility and reverse closure, including context
    # rather than treating inactivity as a permanent causal revocation.
    def inspect_bridge(bridge,manifest,blobs,point,legacy_rev):
        nonlocal bridge_reads,bridge_held
        graph=manifest['graph']
        revoked=closure(graph,['native/'+CYCLE+'/'+n for n in point['revoked']]+
                             ['native/'+GRAVE+'/'+n for n in legacy_rev])
        inactive=set()
        if manifest['nodes']['root/cycle']['origin'] not in point['active']:
            inactive=closure(graph,['root/cycle'])
        allowed=[];denied=[];tickets={}
        for n in reversed(viewnames):
            reason='HOLD:bridge_revoked_dependency' if n in revoked else (
                   'HOLD:inactive_context' if n in inactive else None)
            if reason is not None:
                try:bridge.validate(n)
                except ValueError as ex:need(str(ex)==reason,'independent_bridge_reason:'+n+':'+str(ex));denied.append([n,reason])
                else:raise ValueError('unexpected_derived_read:'+n)
            else:
                e=bridge.validate(n)
                need(e['manifest']==bridge.pin and e['content']==h(blobs[n]) and
                     e['execution_permission'] is False and bridge.read(n,e)==blobs[n],
                     'independent_view_bytes')
                tickets[n]=e;allowed.append(n)
        bridge_reads+=len(allowed);bridge_held+=len(denied)
        return dict(allowed=allowed,denied=denied,content_sha256={n:h(blobs[n]) for n in allowed}),tickets
    def check_shadow(port,ready,projected,mode,want):
        nonlocal shadows
        shadow=CommonWorker(inputs,projected,h(projected.splitlines()[-1]),mode)
        try:
            expected=confirm(shadow,domain,profile,projected,h(projected.splitlines()[-1]),mode)
            need(expected=={k:v for k,v in ready.items() if k not in ('cycle','r5')},'actual_R52_shadow_report')
            order=list(reversed(oldkeys))
            z=port.call(GRAVE,'immediate',order);v=shadow.read._channel.request('immediate',[order])
            need({**z,'bundle':z['bundle']['inner']}==v and
                 [k for k,_ in z['reads']]==[k for k in order if k in want],
                 'actual_R52_shadow_wire')
            need(shadow.stop()==expected and not live_group(shadow.pgid),'shadow_stopped')
            shadows+=1
        finally:dispose(shadow)
    with tempfile.TemporaryDirectory(prefix='r21-r9-independent-') as tmp:
        t=Path(tmp);history=(d/'reservations.jsonl').read_bytes()
        need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected']);oldkey=sorted(want1)[0]
        for mode in MODES:
            name=mode+'-legacy_first'
            row9=next(v for v in saved9['rows'] if v['mode']==mode and v['route']=='legacy_first')
            row5=next(v for v in saved['rows'] if v['mode']==mode)
            old_manifest_bytes=fixed9('r21-r9-normal/'+name+'-manifest.json')
            old_manifest=json.loads(old_manifest_bytes);mpin=h(old_manifest_bytes)
            need(mpin==row9['manifest'],'saved_manifest_pin')
            full=fixed9('r21-r9-normal/'+name+'-unified.jsonl')
            full_projection=fixed9('r21-r9-normal/'+name+'-projection.jsonl')
            need(h(full)==row9['final_sha256'],'saved_history_pin')
            pos=[i for i,l in enumerate(full.splitlines()) if h(l)==old_manifest['creation_tip']]
            need(len(pos)==1,'saved_creation_lineage')
            prefix=b'\n'.join(full.splitlines()[:pos[0]+1])+b'\n'
            need(h(prefix)==old_manifest['creation_sha256'],'exact_creation_prefix')
            event=json.loads(prefix.splitlines()[-1]);need(event['kind']=='boot','creation_boot')
            n=event['data']['incarnation']
            j=[i for i,l in enumerate(full_projection.splitlines()) if json.loads(l).get('kind')=='boot'
               and json.loads(l)['data']['incarnation']==n]
            need(len(j)==1,'creation_projection')
            projected=b'\n'.join(full_projection.splitlines()[:j[0]+1])+b'\n'
            expected_a,blobs_a=expected_manifest(prefix,same_a,oldkey)
            need(seal(expected_a)+b'\n'==old_manifest_bytes,'independent_historical_manifest')
            store=t/(mode+'-objects');store.mkdir()
            mstore=t/(mode+'-manifests');mstore.mkdir()
            for fn,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
                b=(d/fn).read_bytes();need(h(b)==pin,'R2_pin');(store/(pin+'.json')).write_bytes(b)
            for pin in row5['adopted']:
                b=fixed('r21-r5-normal/'+mode+'-'+pin+'.json');need(h(b)==pin,'R5_pin')
                (store/(pin+'.json')).write_bytes(b)
            anchor=row5['adopted'][-1];g=json.loads((store/(genesis.pin+'.json')).read_bytes())
            initial_state=json.loads((store/(anchor+'.json')).read_bytes())['state']
            point=initial_state['point'];plan=initial_state['plan']
            base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),g['scope']['reservation_profile'])
            path=t/(mode+'.jsonl');path.write_bytes(prefix);raw=prefix;inc=n+1
            authority=Authority.reopen(path,domain,profile,base,old_manifest['creation_tip'])
            need(authority.checked()[1].anchor_pin==anchor and authority.checked()[1].legacy==projected,'cold_creation_replay')
            owner=Owner(inputs,authority,mode)
            obj_a=mstore/(mpin+'.json');obj_a.write_bytes(old_manifest_bytes)
            bad=fixed9('r21-r9-normal/'+name+'-rejected-edge.json')
            badpin=h(bad);(mstore/(badpin+'.json')).write_bytes(bad)
            def start_here(want):
                nonlocal raw,projected,boots
                raw=extend(raw,'boot',dict(incarnation=inc));projected=extend(projected,'boot',dict(incarnation=inc))
                port,ready=owner.start();boots+=1
                need(path.read_bytes()==raw,'boot_bytes')
                check_shadow(port,ready,projected,mode,want)
                return port,ready
            def both_frozen(label):
                fenced(label,port,w,same_a,oldkey)
                deny(label+':a_frozen',lambda:ba.validate('view/cycle-local'),'live_policy_frozen')
                deny(label+':b_frozen',lambda:bb.validate('view/cycle-local'),'live_policy_frozen')
            try:
                port,ready=start_here(want1);w=owner.worker
                initial=observe(port,ready,raw,projected,point,anchor,want1)
                ba=Bridge(owner,port,mstore,mpin)
                expected_b,blobs_b=expected_manifest(raw,same_b,oldkey)
                bbytes=seal(expected_b)+b'\n';bpin=h(bbytes)
                need(generate(owner,port,mstore,same_b,oldkey)==bpin and
                     (mstore/(bpin+'.json')).read_bytes()==bbytes and bpin!=mpin and
                     expected_a['nodes']['root/cycle']['sha256']==expected_b['nodes']['root/cycle']['sha256'] and
                     expected_a['nodes']['root/cycle']['identity']!=expected_b['nodes']['root/cycle']['identity'],
                     'equal_source_bytes_distinct_manifest')
                bb=Bridge(owner,port,mstore,bpin);obj_b=mstore/(bpin+'.json')
                need(blobs_a['view/grave-local']==blobs_b['view/grave-local'] and
                     blobs_a['view/cycle-local']!=blobs_b['view/cycle-local'],'typed_view_identity')
                a0,ta=inspect_bridge(ba,expected_a,blobs_a,point,rev1)
                b0,tb=inspect_bridge(bb,expected_b,blobs_b,point,rev1)
                need(len(a0['allowed'])==len(b0['allowed'])==6,'initial_views')
                deny(mode+':cross_manifest_ticket',lambda:bb.read('view/grave-local',ta['view/grave-local']),'stale_or_wrong_bridge_evidence')
                other=Bridge(owner,port,mstore,mpin)
                deny(mode+':cross_instance_ticket',lambda:other.read('view/grave-local',ta['view/grave-local']),'stale_or_wrong_bridge_evidence')
                deny(mode+':bad_mac',lambda:ba.read('view/grave-local',{**ta['view/grave-local'],'mac':'0'*64}),'stale_or_wrong_bridge_evidence')
                deny(mode+':saved_rejected_edge',lambda:Bridge(owner,port,mstore,badpin),'bridge_manifest_exact')
                smaller=[x for x in point['active'] if x!='next-inconclusive-reobserve']
                q,p,b=proposal(owner,store,raw,point,anchor,smaller,point['revoked'],plan)
                target=extend(raw,'cycle_adopt_v5',q);tip=h(target.splitlines()[-1])
                need(owner.freeze_live(q)==tip,'shrink_freeze');both_frozen(mode+':shrink')
                need(owner.commit_live()==tip,'shrink_commit');ready=owner.publish_live();updates+=1
                raw=target;point=p;anchor=q['pin'];records=[(q,b)]
                shrunk=observe(port,ready,raw,projected,point,anchor,want1)
                a1,t1=inspect_bridge(ba,expected_a,blobs_a,point,rev1)
                b1,u1=inspect_bridge(bb,expected_b,blobs_b,point,rev1)
                need(len(a1['allowed'])==6 and set(b1['allowed'])=={'view/grave-local','view/cycle-from-grave'} and
                     len(b1['denied'])==4 and all(reason=='HOLD:inactive_context' for _,reason in b1['denied']),
                     'context_not_revocation')
                deny(mode+':a_stale',lambda:ba.read('view/cycle-local',ta['view/cycle-local']),'stale_or_wrong_bridge_evidence')
                deny(mode+':b_inactive',lambda:bb.read('view/cycle-local',tb['view/cycle-local']),'inactive_context')
                deny(mode+':b_survivor_stale',lambda:bb.read('view/grave-local',tb['view/grave-local']),'stale_or_wrong_bridge_evidence')
                deny(mode+':inactive_generation',lambda:generate(owner,port,mstore,same_b,oldkey),'bridge_inactive_cycle_source')
                reopened=Bridge(owner,port,mstore,bpin)
                need(reopened.read('view/grave-local',reopened.validate('view/grave-local'))==blobs_b['view/grave-local'],
                     'inactive_source_historical_manifest_open')
                more=sorted(point['revoked']+['source-inconclusive'])
                q,p,b=proposal(owner,store,raw,point,anchor,point['active'],more,plan)
                body=dict(cycle=q,legacy=cfg2);target=extend(raw,DUAL,body);tip=h(target.splitlines()[-1])
                deny(mode+':invalid_legacy_half',lambda:authority.prepare(DUAL,dict(cycle=q,
                     legacy=dict(contexts=contexts,revoked=rev1))),'dual_legacy_tighten_only')
                deny(mode+':invalid_cycle_half',lambda:authority.prepare(DUAL,dict(cycle={**q,'base_tip':'0'*64},
                     legacy=cfg2)),'stale_candidate_base')
                need(path.read_bytes()==raw and ba.read('view/cycle-local',t1['view/cycle-local'])==blobs_a['view/cycle-local'],
                     'invalid_pair_no_revocation')
                writable=mode in ('sequential','batch')
                if writable:
                    need(owner.freeze_dual(q,contexts,rev2)==tip,'dual_freeze');both_frozen(mode+':dual')
                    deny(mode+':wrong_kind',lambda:w.admin.request('publish_cycle',[tip]),'publish_kind')
                    deny(mode+':early_owner',owner.publish_live,'live_not_committed')
                    need(owner.commit_live()==tip and path.read_bytes()==target,'dual_commit');both_frozen(mode+':committed')
                    ready=owner.publish_live();live_duals+=1
                    need(owner.worker is w,'same_worker_dual')
                    raw=target;projected=extend(projected,'configure',cfg2)
                else:
                    deny(mode+':read_only_owner',lambda:owner.freeze_dual(q,contexts,rev2),'read_only_witness_route')
                    deny(mode+':read_only_worker',lambda:w.admin.request('freeze_dual',[authority.tip,tip]),'read_only_witness_route')
                    need(path.read_bytes()==raw and owner._live is None,'read_only_inert')
                    owner.stop()
                    deny(mode+':stopped_a',lambda:ba.validate('view/cycle-local'),'inactive_generation')
                    deny(mode+':stopped_b',lambda:bb.validate('view/grave-local'),'inactive_generation')
                    need(owner.adopt_dual(q,contexts,rev2)==tip,'stopped_dual');stopped_duals+=1
                    raw=target;projected=extend(projected,'configure',cfg2)
                    inc+=1;port,ready=start_here(want2);w=owner.worker
                    ba=Bridge(owner,port,mstore,mpin);bb=Bridge(owner,port,mstore,bpin)
                point=p;anchor=q['pin'];records.append((q,b))
                dual=observe(port,ready,raw,projected,point,anchor,want2)
                a2,_=inspect_bridge(ba,expected_a,blobs_a,point,rev2)
                b2,_=inspect_bridge(bb,expected_b,blobs_b,point,rev2)
                need(not a2['allowed'] and not b2['allowed'] and all(reason=='HOLD:bridge_revoked_dependency'
                     for _,reason in a2['denied']+b2['denied']),'revocation_supersedes_context')
                deny(mode+':a_revoked_ticket',lambda:ba.read('view/cycle-local',t1['view/cycle-local']),'bridge_revoked_dependency')
                deny(mode+':b_revoked_ticket',lambda:bb.read('view/grave-local',u1['view/grave-local']),'bridge_revoked_dependency')
                deny(mode+':revoked_generation',lambda:generate(owner,port,mstore,same_a,oldkey),'bridge_revoked_dependency')
                need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid),'owned_group')
                os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                death=owner.recover_dead();need(death['exitcode']==-9 and death['group_nonrunning'] and
                     death['unified_tip']==h(raw.splitlines()[-1]),'actual_death')
                deaths.append(dict(mode=mode,record=death))
                deny(mode+':dead_a',lambda:ba.validate('view/cycle-local'),'inactive_generation')
                deny(mode+':dead_b',lambda:bb.validate('view/grave-local'),'inactive_generation')
                authority=Authority.reopen(path,domain,profile,base,h(raw.splitlines()[-1]));owner=Owner(inputs,authority,mode)
                inc+=1;port,ready=start_here(want2)
                ba=Bridge(owner,port,mstore,mpin)
                backup=mstore/'retained-b';obj_b.rename(backup)
                try:
                    deny(mode+':missing_b',lambda:Bridge(owner,port,mstore,bpin),'bridge_manifest_object')
                    with obj_b.open('xb') as f:f.write(bbytes+b' ')
                    deny(mode+':corrupt_b',lambda:Bridge(owner,port,mstore,bpin),'bridge_manifest_bytes')
                    deny(mode+':a_independently_revoked',lambda:ba.validate('view/cycle-local'),'bridge_revoked_dependency')
                finally:
                    if obj_b.exists():obj_b.unlink()
                    backup.rename(obj_b)
                bb=Bridge(owner,port,mstore,bpin)
                recovered=observe(port,ready,raw,projected,point,anchor,want2)
                a3,_=inspect_bridge(ba,expected_a,blobs_a,point,rev2)
                b3,_=inspect_bridge(bb,expected_b,blobs_b,point,rev2)
                need(a3==a2 and b3==b2 and recovered['cycle']==dual['cycle'] and recovered['legacy']==dual['legacy'],
                     'recovery_equivalence')
                owner.stop();r,s=authority.checked()
                need(r==raw and r.startswith(prefix) and s.legacy==projected and s.sequence==5 and
                     s.generated_adoptions==4 and s.boots==inc and
                     sum(json.loads(l).get('kind')==DUAL for l in raw.splitlines())==1,'final_exact')
                for q,b in records:
                    need((store/(q['pin']+'.json')).read_bytes()==b,'retained_checkpoint')
                    (out/(mode+'-'+q['pin']+'.json')).write_bytes(b)
                need(obj_a.read_bytes()==old_manifest_bytes and obj_b.read_bytes()==bbytes,'manifest_bytes_retained')
                (out/(mode+'-manifest-a.json')).write_bytes(old_manifest_bytes)
                (out/(mode+'-manifest-b.json')).write_bytes(bbytes)
                (out/(mode+'-unified.jsonl')).write_bytes(raw)
                (out/(mode+'-projection.jsonl')).write_bytes(projected)
                rows.append(dict(mode=mode,writable=writable,creation_prefix_sha256=h(prefix),
                    manifest_a=mpin,manifest_b=bpin,initial=initial,shrunk=shrunk,dual=dual,recovered=recovered,
                    views_a=[a0,a1,a2,a3],views_b=[b0,b1,b2,b3],final_sha256=h(raw)))
            finally:dispose(owner.worker)
    need((boots,shadows,updates,live_duals,stopped_duals,reads,held,old_reads,old_denied,bridge_reads,bridge_held)==
         (10,10,4,2,2,296,3352,8,392,80,112),'independent_counts')
    need(len(rows)==4 and len(deaths)==4 and len(refusals)==124,'independent_domain_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',boots=boots,legacy_shadows=shadows,
        live_cycle_publications=updates,live_dual_publications=live_duals,stopped_dual_adoptions=stopped_duals,
        actual_deaths=len(deaths),cycle_root_decisions=reads+held,cycle_reads=reads,cycle_refusals=held,
        legacy_root_decisions=old_reads+old_denied,legacy_reads=old_reads,legacy_refusals=old_denied,
        bridge_decisions=bridge_reads+bridge_held,bridge_reads=bridge_reads,bridge_refusals=bridge_held,
        retained_manifests=4,generated_manifests=4,equal_bytes_distinct_bindings=True,
        rows=rows,deaths=deaths,refusals=refusals,scoped_derived_revocation=True,single_authority_log=True,
        scoped_atomic_dual_revocation=True,historical_cross_domain_edges_certified=False,
        global_revocation_certified=False,production_authority=False,execution_permission=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,reads+held,old_reads+old_denied,bridge_reads+bridge_held)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
