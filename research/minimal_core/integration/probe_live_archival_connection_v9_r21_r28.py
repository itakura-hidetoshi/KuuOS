"""R28 focused real sequential owner lifecycle using certified retained
sources, not the nested historical regression harnesses. Test 3 exact
archival observation endpoints, actual policy shrink, revoke and stop.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from hashlib import sha256,sha1
from copy import deepcopy
import json,sys,os,signal

STATUS='SCOPED_REASSEMBLY_V9_R21_R28_LIVE_ARCHIVAL_CONNECTION_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP
    from recovery_service import live_group
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r8 import Authority,Owner
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import Bridge
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as m
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import expand_archive,decode_image
    specs=[
      ('R2','reassembly-v9-r21-cycle-checkpoint-r2-independent','cdf39146b67bbcafc2f30943ad6c4575f158b6c7',32),
      ('R5','reassembly-v9-r21-generated-policy-r5','d4bb0c381e9738bc6222d6cebdd46c03c81c723a',44),
      ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',52),
      ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916',22),
      ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992',38),
      ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44',24),
      ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf',26),
      ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95',26),
      ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5',26),
      ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca',29),
      ('I18','reassembly-v9-r21-non-effect-cycle-r18-independent','8a44731d5164e8fbf101ba59cf64e499d13a2f6e',86),
      ('S19','reassembly-v9-r21-endpoint-recovery-r19-r2','2a189ed99ca86f05ec1834a4d3da0ac715347442',102),
      ('I19','reassembly-v9-r21-endpoint-recovery-r19-r2-independent-r2','9caa017eb2c0506e05b50c32895e58060bdcd139',118),
      ('I20','reassembly-v9-r21-evidence-bound-learning-r20-independent','fda6799999f64bd9d32effd470bd5ea0fc2ad9f6',150),
      ('I21','reassembly-v9-r21-live-evidence-learning-r21-independent','475f81b4c1470a0c4f1c9a8402698178ccf3cfbb',42),
      ('I23','reassembly-v9-r21-native-non-effect-cycle-r23-r2-independent','0bb141e0f9b476a88db12666c4a26964673a0929',154),
      ('I24','reassembly-v9-r21-certified-cycle-journal-r24-independent','808f375401ed426a32b648ed1f737158072cf145',230),
      ('I27','reassembly-v9-r21-common-archival-cycle-r27-independent',m.BLOB,16)]
    dirs={};receipts={};rr={}
    for key,name,pin,count in specs:
        d=e/name;b=(d/'receipt.json').read_bytes();rec=json.loads(b);f=inventory(d);del f['receipt.json']
        need(blob(b)==pin and len(f)==count and f==rec['files'],'r28_fixed:'+key)
        dirs[key]=d;receipts[key]=b;rr[key]=rec
    def member(key,path):
        b=(dirs[key]/path).read_bytes();need(rr[key]['files'].get(path)==h(b),'r28_member:'+key+':'+path);return b
    def row(key):return next(x for x in rr[key]['rows'] if x['mode']=='sequential')
    rb=receipts['I27'];ab=member('I27','r21-r27-independent-normal/independent-reconstruction.json')
    native,rows=m.archive(rb,ab)
    plan_packets={};scope_rows={}
    for p,x in rows.items():
        base='r21-r23-r2-independent-normal/replay/'
        path=base+'candidates/'+p+'/'
        cert=r24.load_certificate(receipts['I23'],member('I23',base+'replay/plans/'+p+'.json'),
            member('I23',path+'candidate.json'),member('I23',path+'native-anchor.json'),member('I23',path+'events.jsonl'))
        scope=json.loads(cert.candidate)['scope']
        if scope['mode']=='sequential':
            scope_rows[(scope['binding'],scope['current_tip'])]=p;plan_packets[p]=cert
    need(len(scope_rows)==len(plan_packets)==3,'r28_sequential_scope_domain')
    r9=row('R9');r5=row('R5');mpa=r9['manifest_a'];mpb=r9['manifest_b']
    need(set(scope_rows)=={(mpa,r9['initial']['tip']),(mpb,r9['initial']['tip']),
                           (mpa,r9['shrunk']['tip'])},'r28_R9_scope')
    src=next(x for x in rr['R18']['source_cases'] if x['name']=='inconclusive')
    docs,_=decode_image(json.loads(member('R18','normal/source-inconclusive.json')),src['memory']['pins'])
    contract=docs['mission/contract.json'];mission=docs['mission/state.json']
    need(h(contract)==r19.CONTRACT_PIN and h(mission)==r19.MISSION_PIN,'r28_native_source')
    a=e/'reassembly-v9-r19-whole-cycle-organization-independent-r2'
    archive=(a/'normal/archive.json').read_bytes();invraw=(a/'normal/root-inventory.json').read_bytes()
    need(h(archive)==ARCHIVE and h(invraw)==INVENTORY,'r28_cycle_archive')
    old=c/'memoryos/data';inputs=(repo,old/'r21',old/'r23',old/'r42/normal-archive')
    dom=domain_for(AuthenticatedArchive(*inputs[:3]).archive)
    profile=GraveArchive.load(inputs[3]).verify(repo,TIP)[0]['sha256']
    before=next(x for x in rr['R2']['cases'] if x['case']=='before_accept')
    prefix='r21-r2-independent-normal/before_accept/'
    history=member('R2',prefix+'reservations.jsonl')
    need(h(history)==before['transcript_sha256'],'r28_reservation_history')
    genesis=Anchor(**before['selected'])
    full=member('R9','r21-r9-independent-normal/sequential-unified.jsonl')
    lines=full.splitlines(keepends=True)
    pos=[i for i,l in enumerate(lines) if h(l.rstrip(b'\n'))==r9['initial']['tip']]
    need(len(pos)==1 and json.loads(lines[pos[0]])['kind']=='boot','r28_initial_boot')
    i=pos[0];pre=b''.join(lines[:i]);initial=b''.join(lines[:i+1])
    need(json.loads(lines[i+1])['kind']=='cycle_adopt_v5' and
         json.loads(lines[i+2])['kind']=='dual_adopt_v8','r28_policy_history')
    shrink=json.loads(lines[i+1])['data'];dual=json.loads(lines[i+2])['data']
    out.mkdir(parents=True,exist_ok=False);observations=[];faults=[];policies=[]
    with TemporaryDirectory(prefix='r28-focused-owner-') as tmp:
        root=Path(tmp);objects=root/'objects';objects.mkdir();manifests=root/'manifests';manifests.mkdir()
        for n,k in (('genesis.json','genesis_sha256'),('candidate.json','candidate_sha256')):
            b=member('R2',prefix+n);need(h(b)==before[k],'r28_R2_pin');(objects/(h(b)+'.json')).write_bytes(b)
        for p in r5['adopted']:
            b=member('R5','r21-r5-normal/sequential-'+p+'.json')
            need(h(b)==p,'r28_R5_pin');(objects/(p+'.json')).write_bytes(b)
        g=json.loads((objects/(genesis.pin+'.json')).read_bytes())
        base=CycleInputs(archive,invraw,objects,genesis,genesis,history,h(history.splitlines()[-1]),
                         g['scope']['reservation_profile'])
        path=root/'unified.jsonl';path.write_bytes(pre)
        authority=Authority.reopen(path,dom,profile,base,h(pre.splitlines()[-1]));owner=Owner(inputs,authority,'sequential')
        for side,pin in (('a',mpa),('b',mpb)):
            b=member('R9','r21-r9-independent-normal/sequential-manifest-'+side+'.json')
            need(h(b)==pin,'r28_manifest');(manifests/(pin+'.json')).write_bytes(b)
        # Copy certified products instead of regenerating R11-R16.
        product={}
        for j in range(11,17):
            key='R'+str(j);p=row(key)['product_pin']
            stem='r21-r'+str(j)+'-independent-normal/'+('live/' if j>=13 else '')+'sequential/'
            b=member(key,stem+p+'.json');need(h(b)==p,'r28_product:'+key)
            dest=root/key;dest.mkdir();(dest/(p+'.json')).write_bytes(b)
            product[j]=(dest,p,json.loads(b))
        def entry(j,mp,k):return product[j][2]['entries'][mp]['roots'][k]
        def live(mp):
            s11,p11,_=product[11];s12,p12,_=product[12];s13,p13,_=product[13]
            s14,p14,_=product[14];s15,p15,_=product[15];s16,p16,_=product[16]
            chain=(s11,p11,s12,p12,s13,p13,entry(13,mp,'compiler'),s14,p14,entry(14,mp,'selection'))
            return r21.LiveR16(chain,s15,p15,entry(15,mp,'compiler_receipt'),s16,p16,
                               entry(16,mp,'learning'),contract,mission)
        def boundary(mp):
            def mem(key,stem,name):return member(key,stem+'normal/sequential/'+mp+'/'+name)
            gb,lb,sb=(mem('I18','r21-r18-independent-',k) for k in ('genesis.json','events.jsonl','state.json'))
            ep=r19.load_endpoint(receipts['I18'],'sequential',mp,gb,lb,sb)
            sr=json.loads(member('S19','r21-r19-normal/result.json'))
            sel=next(x['selection'] for x in sr['bindings'] if x['manifest']==mp and x['mode']=='sequential')
            source=r20.load_source(ep,receipts['I19'],raw(sel),*(mem('I19','r21-r19-r2-independent-',k) for k in r20.MEMBERS))
            cert=r21.load_certified(source,receipts['I20'],*(mem('I20','r21-r20-independent-',k+'.json') for k in r21.KEYS))
            return r21.Boundary(cert)
        bounds={mp:boundary(mp) for mp in (mpa,mpb)}
        lives={mp:live(mp) for mp in (mpa,mpb)}
        records=root/'records';records.mkdir();stores=root/'stores';stores.mkdir()
        data={}
        for p,cert in plan_packets.items():
            basis=json.loads(cert.plan)['basis'];q=basis['live_record_pin'];mp=basis['binding']
            n='r21-r21-independent-normal/replay/records/sequential/'+mp+'/'+q+'.json'
            b=member('I21',n);need(h(b)==q,'r28_record_pin')
            if not (records/(q+'.json')).exists():(records/(q+'.json')).write_bytes(b)
            d=stores/p;d.mkdir()
            for name in ('genesis.json','events.jsonl','journal.lock'):
                b=member('I24','r21-r24-independent-normal/replay/stores/'+p+'/'+name)
                (d/name).write_bytes(b)
            data[p]=(r24.Store(d,cert),q,mp)
        retained=(inventory(records),inventory(stores),{j:inventory(x[0]) for j,x in product.items()})
        def unchanged():
            return retained==(inventory(records),inventory(stores),{j:inventory(x[0]) for j,x in product.items()})
        def call(p,ticket,*,bridge=None,bound=None,receipt=rb,audit=ab,store=None,record=None):
            st,q,mp=data[p]
            return m.observe(receipt,audit,p,st if store is None else store,
                bounds[mp] if bound is None else bound,bridges[mp] if bridge is None else bridge,
                lives[mp],ticket,records,q if record is None else record)
        def deny(label,fn,why):
            try:fn()
            except ValueError as ex:need(why in str(ex),'r28_wrong_refusal:'+label+':'+str(ex))
            else:raise ValueError('r28_fail_open:'+label)
            need(unchanged(),'r28_refusal_mutation')
            faults.append(dict(case=label,reason=why,retained_unchanged=True,**m.FLAGS))
        def positive(p):
            st,q,mp=data[p];ticket=bounds[mp].issue(bridges[mp],lives[mp],4)
            z=call(p,ticket)
            need(z['current_eligibility']=='OBSERVED_RESEARCH_ONLY' and
                 z['candidate_terminal_pin']==rows[p]['terminal_pin'] and z['native_promotion']=='HOLD' and
                 z['observation_not_capability'] is True and unchanged(),'r28_live_positive')
            observations.append(z);return ticket
        try:
            port,ready=owner.start()
            need(path.read_bytes()==initial and ready['r5']['unified_tip']==r9['initial']['tip'],
                 'r28_actual_initial_boot')
            bridges={mp:Bridge(owner,port,manifests,mp) for mp in (mpa,mpb)}
            pa=scope_rows[(mpa,r9['initial']['tip'])];pb=scope_rows[(mpb,r9['initial']['tip'])]
            ps=scope_rows[(mpa,r9['shrunk']['tip'])]
            ta=positive(pa);tb=positive(pb)
            deny('wrong_R27_receipt',lambda:call(pa,ta,receipt=rb+b' '),'r28_R27_receipt')
            deny('wrong_R27_audit',lambda:call(pa,ta,audit=ab+b' '),'r28_R27_reconstruction')
            deny('wrong_plan_store',lambda:call(pa,ta,store=data[pb][0]),'r28_plan_pin')
            deny('wrong_bridge',lambda:call(pa,ta,bridge=bridges[mpb]),'r28_archive_live_binding')
            deny('wrong_record',lambda:call(pa,ta,record='0'*64),'r28_archive_live_binding')
            deny('cross_incarnation_boundary',lambda:call(pa,ta,bound=r21.Boundary(bounds[mpa]._cert)),
                 'r21_stale_or_wrong_live_ticket')
            forged=deepcopy(ta);forged['mac']='0'*64
            deny('forged_ticket',lambda:call(pa,forged),'r21_stale_or_wrong_live_ticket')
            deny('future_scope_before_shrink',lambda:call(ps,ta),'r28_scope_not_current')
            q=owner.prepare_live(shrink['active'],shrink['revoked'])
            need(q==shrink,'r28_shrink_candidate')
            tip=h(lines[i+1].rstrip(b'\n'));need(owner.freeze_live(q)==tip,'r28_shrink_freeze')
            deny('frozen_gate',lambda:call(pa,ta),'HOLD:live_policy_frozen')
            need(owner.commit_live()==tip,'r28_shrink_commit')
            owner.publish_live();need(path.read_bytes()==b''.join(lines[:i+2]),'r28_shrink_bytes')
            policies.append(dict(kind='shrink',tip=tip,actual=True))
            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')
            deny('removed_context_old_scope',lambda:call(pb,tb),'r28_scope_not_current')
            deny('removed_context_fresh_issue',lambda:bounds[mpb].issue(bridges[mpb],lives[mpb],4),'HOLD:inactive_context')
            deny('old_ticket_new_scope',lambda:call(ps,ta),'r21_stale_or_wrong_live_ticket')
            ts=positive(ps)
            q=owner.prepare_live(dual['cycle']['active'],dual['cycle']['revoked'])
            need(q==dual['cycle'],'r28_dual_candidate')
            tip=h(lines[i+2].rstrip(b'\n'));cfg=dual['legacy']
            need(owner.freeze_dual(q,cfg['contexts'],cfg['revoked'])==tip,'r28_dual_freeze')
            deny('dual_frozen_gate',lambda:call(ps,ts),'HOLD:live_policy_frozen')
            need(owner.commit_live()==tip,'r28_dual_commit');owner.publish_live()
            need(path.read_bytes()==b''.join(lines[:i+3]),'r28_dual_bytes')
            policies.append(dict(kind='dual_revocation',tip=tip,actual=True))
            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')
            deny('revoked_fresh_issue',lambda:bounds[mpa].issue(bridges[mpa],lives[mpa],4),'HOLD:bridge_revoked_dependency')
            owner.stop()
            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')
        finally:
            w=owner.worker
            if w is not None:
                if w.process.is_alive():
                    if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                        os.killpg(w.pgid,signal.SIGKILL)
                    else:w.process.kill()
                w.process.join(15);w.disconnect()
        need(unchanged(),'r28_retained_final')
    need(len(observations)==3 and len(faults)==17 and len(policies)==2 and
         {x['plan_pin'] for x in observations}==set(plan_packets),'r28_domain')
    for name,v in (('live-observations',observations),('refusals',faults),('policy-transitions',policies)):
        (out/(name+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,certified_dependency_members_rehashed=sum(x[3] for x in specs),
        actual_worker_boots=1,actual_policy_transitions=2,current_observations=3,additional_refusals=17,
        historical_archive_route_results=13,selected_mode='sequential',all_modes_certified=False,
        retained_bytes_unchanged=True,recursive_parent_worker_replay=False,
        current_worker_qualification_reobserved=True,native_promotion='HOLD',
        native_cycle4_activated=False,canonical_mission_kernel_repaired=False,active_now=False,
        full_integration=False,formal_descent=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
