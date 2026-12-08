"""R16 independent non-effect observation and evidence-bound learning audit.
Recreate the actual native recovery observations on isolated copies, compute
expected bytes by a separate ledger fold, replay the native epistemic kernel
and reconstruct the future-only candidate. No R16 observation, verification
or learning wrapper is used in this independent pass.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore,NextCycleAdapterStoreError,validate_adapter_store_state
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import adapter_store_state_digest,adapter_store_commit_digest,next_cycle_compiler_receipt_digest,STORE_COMMIT_VERSION,NON_AUTHORITY_FLAGS
    from runtime.kuuos_plan_os_types_v0_1 import plan_activation_receipt_digest
    from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state
    from runtime.kuuos_act_os_kernel_v0_1 import build_initial_act_state
    from runtime import kuuos_observation_belief_state_kernel_v0_21 as ep
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r16 import read_product
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    dg=lambda v:h(seal(v))
    pins=lambda d:{k:h(v) for k,v in d.items()}
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    r12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    r13=e/'reassembly-v9-r21-qualified-repair-r13-independent'
    r14=e/'reassembly-v9-r21-generated-repair-r14-independent'
    r15=e/'reassembly-v9-r21-native-consumption-r15-independent'
    r16=e/'reassembly-v9-r21-readonly-learning-r16'
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    rr12=receipt(r12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    rr13=receipt(r13,'cea68fd7acb9792339ecb574d6f736a4620fca44','SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24)
    rr14=receipt(r14,'dca84e6405ea8ca2a66a197cbf76cb4007900ebf','SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',26)
    rr15=receipt(r15,'5eb7d169954041741b8566826c4e82cfa571dd95','SCOPED_REASSEMBLY_V9_R21_R15_INDEPENDENT_PASS',26)
    rr16=receipt(r16,'07b89bde63a255167090f779d356f937359c5d66','SCOPED_REASSEMBLY_V9_R21_R16_READONLY_LEARNING_PASS',22)
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    need(rr16['run_id']=='48086933700' and rr16['tested_head']=='5a8c88fed54b6ddb962d90d3fb03a099c24023ad' and rr16['R15_independent_saved_head']=='32ea511a703707e8e01e5ce3f6026f8840d729c9','R16_fixed_identity')
    need(rr15['run_id']=='48082468763' and rr15['independent_native_plan_commits']==56 and rr15['independent_adapter_commits']==4 and rr15['independent_concurrent_requests']==8 and len(rr15['additional_refusals'])==60 and rr15['sandbox_product_bytes_exact'],'R15_fixed_scope')
    maps=[{q['mode']:q for q in r['rows']} for r in (rr9,rr12,rr13,rr14,rr15,rr16)]
    modes=('sequential','batch','seed','direct')
    need(all(set(m)==set(modes) for m in maps),'mode_domain')
    s12=r12/'r21-r12-independent-normal';s13=r13/'r21-r13-independent-normal/live'
    s14=r14/'r21-r14-independent-normal/live';s15=r15/'r21-r15-independent-normal/live'
    s16=r16/'r21-r16-normal'
    for a,b in ((s12,r12/'r21-r12-independent-optimized'),(s13,r13/'r21-r13-independent-optimized/live'),
        (s14,r14/'r21-r14-independent-optimized/live'),(s15,r15/'r21-r15-independent-optimized/live'),(s16,r16/'r21-r16-optimized')):
        need(inventory(a)==inventory(b),'fixed_normal_optimized:'+a.name)
    src=next(q for q in rr18['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),src['memory']['pins'])
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    historical_verify=json.loads(source['VerifyOS/snapshot.json'])
    original=raw([contract,mission,historical_verify])
    out.mkdir(parents=True,exist_ok=False)
    audits=[];challenges=[];extra=[];fixed={};objects=0;roots=0;recoveries=0;verdicts=0;updates=0;replays=0;act_denials=0
    def unpack(store,mode,pin):
        b=(store/mode/(pin+'.json')).read_bytes();z=json.loads(b)
        need(h(b)==pin and raw(z)==b and z['authority'] is False and z['execution_permission'] is False,'record_integrity')
        rootpins={mp+'/'+k:p for mp,en in z['entries'].items() for k,p in en['roots'].items()}
        data,n=decode_image(expand_archive(z),rootpins)
        need(z['distillation']['objects']==n and z['distillation']['root_count']==len(data),'archive_counts')
        return z,b,data,n
    def fold(ad,rc):
        g=ad['genesis'];rows=ad['ledger']
        need(not validate_adapter_store_state(g) and g['committed_records']==0 and len(rows)==1,'independent_genesis')
        row=rows[0]
        need(row['version']==STORE_COMMIT_VERSION and row['commit_index']==1 and row['predecessor_commit_digest']=='' and
             row['predecessor_state_digest']==g['adapter_store_state_digest'] and
             row['adapter_store_commit_digest']==adapter_store_commit_digest(row) and row['compiler_receipt']==rc,'independent_commit')
        fields=('replan_phase_receipt_digest','next_plan_activation_receipt_digest','next_plan_basis_digest',
                'compiled_plan_state_digest','compiled_plan_basis_digest','next_cycle_compiler_receipt_digest')
        q=deepcopy(g)
        q['committed_records']=1;q['updated_at_ms']=rc['issued_at_ms']
        for a,b in (('consumed_replan_receipt_digests','replan_phase_receipt_digest'),
                    ('consumed_next_plan_basis_digests','next_plan_basis_digest'),
                    ('compiler_receipt_digests','next_cycle_compiler_receipt_digest')):
            q[a]=[rc[b]]
        q['records']=[{k:rc[k] for k in fields}]
        q['adapter_store_state_digest']=adapter_store_state_digest(q)
        need(not validate_adapter_store_state(q) and q==ad['snapshot'] and row['result_state_digest']==q['adapter_store_state_digest'],'independent_fold')
        return q
    def sample(path,gb,lb,sb):
        path.mkdir(parents=True,exist_ok=False);store=NextCycleAdapterStore(path)
        files=(store.genesis_path,store.ledger_path,store.snapshot_path)
        for f,b in zip(files,(gb,lb,sb),strict=True):f.write_bytes(b)
        before=tuple(f.read_bytes() for f in files)
        try:
            state=store.recover(require_snapshot_match=True)
        except NextCycleAdapterStoreError as exc:
            need(tuple(f.read_bytes() for f in files)==before,'rejected_copy_immutable')
            return None,str(exc)
        count=store.ledger_commit_count()
        need(tuple(f.read_bytes() for f in files)==before,'observed_copy_immutable')
        return dict(genesis_bytes=before[0].decode(),ledger_bytes=before[1].decode(),
            snapshot_bytes=before[2].decode(),native_recovered_bytes=raw(state).decode(),
            native_recover_returned=True,raw_files_unchanged=True,native_ledger_commit_count=count,
            snapshot_validation_errors=validate_adapter_store_state(json.loads(before[2]))),''
    def check(mode,parent,prior,data,product):
        nonlocal recoveries,verdicts,updates,replays,act_denials
        w=json.loads(parent['witness']);rp=w['replan']['snapshot'];m=w['mission_snapshot']
        old=json.loads(parent['learn'])['snapshot'];feedback=json.loads(parent['feedback'])['projection']
        plan=json.loads(prior['compiler'])['result']['plan_trace']['snapshot']
        rc=json.loads(data['compiler_receipt']);ad=json.loads(data['adapter_image']);act=json.loads(data['activation'])
        a=act['receipt'];binding=act['binding']
        need(h(parent['witness'])=='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87' and old['source_verify_state_digest']==historical_verify['verify_state_digest'] and
             old['learning_delta']['after_candidate_digest']==dg(feedback['proposal']) and rp['source_learning_delta']==old['learning_delta'],'independent_historical_sources')
        need(not validate_plan_state(plan) and plan['route']=='OBSERVATION_PLAN' and plan['current_phase']=='commit' and plan['pending_plan_phase_activation'] and
             len(plan['steps'])==2 and {q['step_class'] for q in plan['steps']}=={'observe','verify'} and all(not q['effectful'] for q in plan['steps']),'independent_plan_scope')
        need(rc['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(rc) and rc['compiled_plan_state_digest']==plan['plan_state_digest']==a['plan_state_digest'] and
             rc['next_plan_basis_digest']==plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
             a['plan_activation_receipt_digest']==plan_activation_receipt_digest(a) and a['plan_phase_receipt_digest']==dg(binding) and
             binding['compiler_receipt_digest']==rc['next_cycle_compiler_receipt_digest'] and binding['adapter_state_digest']==ad['snapshot']['adapter_store_state_digest'] and
             binding['mission_state_digest']==m['mission_cycle_state_digest'] and m['current_phase']=='plan' and m['cycle_index']==rc['active_from_cycle']==2 and
             plan['mission_contract_digest']==contract['mission_contract_digest']==mission['contract_digest'] and
             plan['lineage_id']==contract['lineage_id']==mission['lineage_id'] and mission['lifecycle_state']=='active' and
             rc['non_authority']==NON_AUTHORITY_FLAGS and not rc['host_license_granted'] and not act['production_activation'] and not act['execution_permission'],'independent_plan_receipt_binding')
        before=raw([plan,rc,ad,act,m,old])
        expected=fold(ad,rc);gb=raw(ad['genesis']);lb=b''.join(raw(q) for q in ad['ledger']);sb=raw(expected)
        modified=dict(expected,committed_records=expected['committed_records']+1)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('independent_no_host')) as host:
            try:build_initial_act_state(act_id='r21-r16/'+mode,plan_state=plan,plan_activation_receipt=a,now_ms=380000)
            except ValueError as ex:obstruction=str(ex)
            else:raise ValueError('effect_only_boundary_missing')
            need(obstruction=='source_plan_not_effect_candidate','independent_act_obstruction');act_denials+=1
            with tempfile.TemporaryDirectory(prefix='r16-independent-observation-') as tmp:
                captures={}
                for name,b in (('clean',sb),('changed',raw(modified))):
                    value,error=sample(Path(tmp)/name,gb,lb,b)
                    need(not error and value['native_ledger_commit_count']==1 and value['native_recovered_bytes'].encode()==sb,'independent_actual_native_return')
                    captures[name]=value;recoveries+=1
            host.assert_not_called()
        obs=dict(schema='r16-readonly-native-observation-v1',mode=mode,parent_roots=pins(data),prior_roots=pins(prior),
            plan_digest=plan['plan_state_digest'],compiler_receipt_digest=rc['next_cycle_compiler_receipt_digest'],
            activation_digest=a['plan_activation_receipt_digest'],mission_cycle_digest=m['mission_cycle_state_digest'],cycle_index=2,
            observation_targets=[{k:q[k] for k in ('step_id','step_digest','expected_observation_digest','verification_criterion_digest')} for q in plan['steps']],
            act_constructor_obstruction=obstruction,clean=captures['clean'],changed=captures['changed'],
            challenge='isolated_snapshot_record_count_changed_digest_field_retained',
            authority=False,execution_permission=False,host_invoked=False,new_mission_event=False)
        need(raw(obs)==product['observation'],'independent_observation_bytes')
        rows=[]
        for name in ('clean','changed'):
            x=captures[name];image=x['snapshot_bytes'].encode();q=json.loads(image)
            exact=image==sb;valid=q['adapter_store_state_digest']==adapter_store_state_digest(q)
            need(q['adapter_store_state_digest']==expected['adapter_store_state_digest'] and exact==valid==(name=='clean') and
                 bool(x['snapshot_validation_errors'])==(name=='changed'),'independent_counterexample')
            rows.append(dict(case=name,raw_snapshot_sha256=h(image),recovered_sha256=h(sb),ledger_sha256=h(lb),
                native_recovery_returned=True,snapshot_bytes_exact=exact,snapshot_digest_valid=valid,
                local_verdict='PASSED' if exact else 'FAILED',counterexample=not exact));verdicts+=1
        ver=dict(schema='r16-readonly-verification-v1',observation_pin=h(raw(obs)),results=rows,
            native_recovery_return_state_correct=True,native_snapshot_byte_check_insufficient=True,
            effect_route_obstruction_retained=True,verification_scope='two isolated single-commit adapter copies',
            authority=False,execution_permission=False,native_effect_verify_receipt=False)
        need(raw(ver)==product['verification'],'independent_verification_bytes')
        chart='r21-r16/'+mode;genesis=ep.build_initial_belief_state(contract=contract,mission_state=mission,chart_id=chart,now_ms=380000)
        state=deepcopy(genesis);events=[]
        texts=('Clean isolated snapshot equals reconstructed native ledger state','Native recovery return establishes exact bytes of challenged snapshot')
        for i,(q,prop) in enumerate(zip(rows,texts,strict=True),1):
            name=q['case'];p=ep.build_observation(contract=contract,mission_state=mission,observation_id=chart+'/'+name,chart_id=chart,
                claim_id=name,proposition=prop,relation='supports' if q['snapshot_bytes_exact'] else 'opposes',
                source_id=chart+'/actual-native-recovery/'+name,source_kind='isolated_runtime',raw_artifact_digest=q['raw_snapshot_sha256'],
                provenance_digests=[ver['observation_pin'],q['ledger_sha256'],q['recovered_sha256']],observed_at_ms=380000+i,
                valid_until_ms=390000,confidence=1.0,inference_rule_digest=dg(ver))
            result=ep.apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=p)
            need(result['status']=='APPLIED' and result['result_state']['revision']==i,'independent_native_epistemic_event')
            events.append(dict(observation=p,result=result));state=result['result_state'];updates+=1
        need(not ep.validate_belief_state(state,contract,mission) and state['claims']['clean']['status']=='observed_positive' and
             state['claims']['changed']['status']=='observed_negative' and not any(state['non_authority'].values()),'independent_native_epistemic_state')
        repeat=ep.apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
        need(repeat['status']=='REPLAYED' and repeat['result_state']==state,'independent_epistemic_replay');replays+=1
        belief=dict(genesis=genesis,events=events,snapshot=state,replay_exact=True)
        need(raw(belief)==product['belief'],'independent_belief_bytes')
        counter=[q['raw_snapshot_sha256'] for q in rows if q['local_verdict']=='FAILED']
        need(len(counter)==1 and counter[0]==rows[1]['raw_snapshot_sha256'],'independent_counterevidence_retained')
        learning=dict(schema='r16-future-only-readonly-learning-v1',source_verification_pin=h(raw(ver)),source_belief_pin=h(raw(belief)),source_observation_pin=h(raw(obs)),
            historical_learn_state_digest=old['learn_state_digest'],historical_learning_delta_digest=old['learning_delta_digest'],historical_verify_digest=old['source_verify_state_digest'],
            counterevidence_sha256=counter,proposal=dict(kind='repair',target_scope='observation_policy',
                condition='native_recovery_return_is_not_snapshot_byte_verification',
                required_checks=['canonical_snapshot_bytes_equal_reconstructed_state','snapshot_digest_recomputed'],
                reject_on_mismatch=True,retain_counterevidence=True,retain_effect_route_obstruction=True),
            active_from_cycle=3,future_only=True,active_now=False,past_records_changed=False,current_cycle_changed=False,
            execution_permission=False,authority=False,native_learn_receipt=False)
        need(raw(learning)==product['learning'] and raw([plan,rc,ad,act,m,old])==before,'independent_learning_bytes')
        return dict(observation_pin=h(product['observation']),verification_pin=h(product['verification']),
            belief_pin=h(product['belief']),learning_pin=h(product['learning']),clean_snapshot_pin=rows[0]['raw_snapshot_sha256'],
            changed_snapshot_pin=rows[1]['raw_snapshot_sha256'],native_recovery_pin=rows[1]['recovered_sha256'],
            counterevidence=counter,active_from_cycle=3,act_obstruction=obstruction)
    def additional_challenges(mode,data):
        rc=json.loads(data['compiler_receipt']);ad=json.loads(data['adapter_image']);q=fold(ad,rc)
        gb=raw(ad['genesis']);lb=b''.join(raw(row) for row in ad['ledger']);sb=raw(q)
        time_changed=dict(q,updated_at_ms=q['updated_at_ms']+1)
        resealed=dict(q,committed_records=q['committed_records']+1)
        resealed['adapter_store_state_digest']=adapter_store_state_digest(resealed)
        broken=deepcopy(ad['ledger'][0]);broken['result_state_digest']='0'*64
        tests=[('changed_timestamp_retained_digest',lb,raw(time_changed),'',False),
               ('noncanonical_snapshot_bytes',lb,sb+b' ','',True),
               ('changed_snapshot_resealed',lb,raw(resealed),'adapter_snapshot_ledger_mismatch',True),
               ('changed_ledger_retained_digest',raw(broken),sb,'adapter_commit_digest_invalid:1',True)]
        with tempfile.TemporaryDirectory(prefix='r16-independent-challenges-') as tmp:
            for label,ledger,snapshot,want,digest_valid in tests:
                got,reason=sample(Path(tmp)/label,gb,ledger,snapshot)
                need(reason==want,label+':native_outcome')
                parsed=json.loads(snapshot)
                need((parsed['adapter_store_state_digest']==adapter_store_state_digest(parsed))==digest_valid,label+':digest_outcome')
                if not want:
                    need(got['native_recovered_bytes'].encode()==sb and snapshot!=sb,label+':strict_bytes_refute')
                challenges.append(dict(mode=mode,case=label,native_returned=got is not None,native_error=reason,
                    strict_snapshot_bytes_match=snapshot==sb,snapshot_digest_valid=digest_valid,
                    raw_snapshot_sha256=h(snapshot),raw_ledger_sha256=h(ledger),expected_state_sha256=h(sb),
                    native_recovery_sha256=h(got['native_recovered_bytes'].encode()) if got else '',
                    raw_files_unchanged=True))
    for mode in modes:
        r0,r2,r3,r4,r5,r6=(x[mode] for x in maps);p12,p13,p14,p15,p16=(q['product_pin'] for q in (r2,r3,r4,r5,r6))
        a,_,ad,_=unpack(s12,mode,p12);b,_,bd,_=unpack(s13,mode,p13)
        v,_,vd,_=unpack(s14,mode,p14);u,_,ud,_=unpack(s15,mode,p15);z,zb,zd,n=unpack(s16,mode,p16)
        ids={r0['manifest_a'],r0['manifest_b']}
        need(len(ids)==2 and all(set(q['entries'])==ids for q in (a,b,v,u,z)) and r3['parent_product']==p12 and r4['parent_product']==p13 and r5['parent_product']==p14 and r6['parent_product']==p15 and r6['ancestor_product']==p14,'independent_lineage_domain')
        need(z['schema']=='r21-r16-readonly-learning-v1' and len(zd)==8 and len(zb)==r6['record_bytes'] and len(raw(z['archive']))==r6['archive_bytes'] and sum(map(len,zd.values()))==z['source_bytes']==r6['source_bytes'] and (s16/(mode+'-recovered')/(p16+'.json')).read_bytes()==zb,'independent_storage')
        objects+=n;roots+=len(zd)
        for mp in sorted(ids):
            ae,be,ve,ue,ze=(q['entries'][mp] for q in (a,b,v,u,z))
            need(ae['binding']==be['binding']==ve['binding']==ue['binding']==ze['binding'] and
                 be['parent_product']==p12 and be['parent_roots']==ae['roots'] and
                 ve['parent_product']==p13 and ve['parent_roots']==be['roots'] and
                 ue['parent_product']==p14 and ue['ancestor_product']==p13 and ue['parent_roots']==ve['roots'] and
                 ze['parent_product']==p15 and ze['ancestor_product']==p14 and ze['parent_roots']==ue['roots'] and
                 set(ze['roots'])=={'observation','verification','belief','learning'},'independent_entry_lineage')
            parent={k:ad[mp+'/'+k] for k in ae['roots']};prior={k:bd[mp+'/'+k] for k in be['roots']}
            data={k:ud[mp+'/'+k] for k in ue['roots']};product={k:zd[mp+'/'+k] for k in ze['roots']}
            report=check(mode,parent,prior,data,product)
            need(report=={k:v for k,v in r6['summary'].items() if k!='independent_objects'},'independent_summary')
            audits.append(dict(mode=mode,manifest=mp,product_pin=p16,parent_product=p15,ancestor_product=p14,roots=ze['roots'],report=report))
        one,two=sorted(ids)
        need(z['entries'][one]['binding']!=z['entries'][two]['binding'] and all(zd[one+'/'+k]==zd[two+'/'+k] for k in z['entries'][one]['roots']),'independent_distinct_binding')
        additional_challenges(mode,data)
        fixed[mode]=(p16,zb)
    need(raw([contract,mission,historical_verify])==original and (len(audits),roots,objects,recoveries,verdicts,updates,replays,act_denials,len(challenges))==(8,32,84,16,16,16,8,8,16),'independent_counts')
    need(sum(q['native_returned'] for q in challenges)==8 and sum(not q['native_returned'] for q in challenges)==8,'challenge_counts')
    (out/'prelive-audit.json').write_bytes(raw(dict(audits=audits,additional_challenges=challenges)))
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));extra.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def extra_live(mode,a,b,x):
        chain=x['chain'];p14=chain[8];p15=x['p15'];pin=x['pin'];d=x['store'];s15=x['s15']
        old14=(chain[7]/(p14+'.json')).read_bytes();old15=(s15/(p15+'.json')).read_bytes()
        need(fixed[mode]==(pin,(d/(pin+'.json')).read_bytes()),'live_fixed_product')
        for bridge in (a,b):
            with tempfile.TemporaryDirectory(prefix='r16-independent-negative-') as tmp:
                t=Path(tmp);bad14=t/'ancestor';bad15=t/'parent';bad=t/'product'
                for q in (bad14,bad15,bad):q.mkdir()
                def call(u=chain[7],v=s15,w=d,q=pin):
                    ch=list(chain);ch[7]=u
                    return read_product(bridge,tuple(ch),v,p15,x['expected15'],x['contract'],x['mission'],w,q,x['expected'])
                label=mode+':'+bridge.pin+':'
                deny(lambda:call(v=bad15),'bridge_manifest_object',label+'missing_parent')
                (bad15/(p15+'.json')).write_bytes(old15+b' ')
                deny(lambda:call(v=bad15),'bridge_manifest_bytes',label+'corrupt_parent')
                deny(lambda:call(u=bad14),'bridge_manifest_object',label+'missing_ancestor')
                (bad14/(p14+'.json')).write_bytes(old14+b' ')
                deny(lambda:call(u=bad14),'bridge_manifest_bytes',label+'corrupt_ancestor')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['parent_roots']['activation']='0'*64
                q=persist(bad,altered);deny(lambda:call(w=bad,q=q),'r16_entry_binding',label+'wrong_parent_root')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['roots']['learning']='0'*64
                q=persist(bad,altered);deny(lambda:call(w=bad,q=q),'r16_entry_binding',label+'wrong_learning_root')
                need(call()==x['data'],'qualified_read_after_denials')
        need((chain[7]/(p14+'.json')).read_bytes()==old14 and (s15/(p15+'.json')).read_bytes()==old15,'live_parent_immutable')
    src=c/'integration/probe_readonly_learning_v9_r21_r16.py';before=src.read_bytes()
    need(blob(before)=='ce98f317b28621b44e1b6c0226f60dac79e02d4b','R16_probe_pin')
    code=before.decode();anchor='\n        states[mode]=x\n'
    need(code.count(anchor)==1,'R16_exact_live_anchor')
    scope=dict(__name__='r16_independent_live',__file__=str(src),extra_live=extra_live)
    exec(compile(code.replace(anchor,'\n        states[mode]=x\n        extra_live(mode,a,b,x)\n'),str(src),'exec'),scope)
    live=out/'live';scope['run'](repo,live)
    need(inventory(live)==inventory(s16) and src.read_bytes()==before and len(extra)==48,'live_exact_and_denials')
    actual=json.loads((live/'result.json').read_bytes())
    need(actual['R15_regression_exact'] and actual['R14_regression_exact'] and actual['R13_regression_exact'] and actual['R9_oracle_exact'] and actual['actual_R9_worker_deaths']==4 and len(actual['explicit_refusals'])==72,'live_scope')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R16_INDEPENDENT_PASS',
        sandbox_members=22,R15_independent_members=26,independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_binding_audits=len(audits),independent_actual_recoveries=recoveries,independent_evidence_verdicts=verdicts,
        independent_clean_passes=8,independent_changed_counterexamples=8,independent_act_refusals=act_denials,
        independent_epistemic_updates=updates,independent_epistemic_replays=replays,independent_future_learning_candidates=8,
        additional_isolated_challenges=len(challenges),additional_native_rejections=8,additional_strict_byte_counterexamples=8,
        sandbox_product_bytes_exact=True,R15_regression_exact=True,R14_regression_exact=True,R13_regression_exact=True,R9_oracle_exact=True,
        actual_R9_worker_deaths=4,cold_record_copies=4,binding_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        original_refusals=actual['explicit_refusals'],additional_refusals=extra,rows=actual['rows'],audits=audits,challenge_audits=challenges,
        scoped_readonly_evidence=True,scoped_native_epistemic_updates=True,scoped_future_learning=True,independent_runner_certified=True,
        canonical_compiler_repaired=False,production_activation=False,new_mission_cycle_completed=False,new_mission_event_issued=False,
        new_act_receipt_issued=False,new_native_effect_verify_receipt_issued=False,new_native_learn_receipt_issued=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
