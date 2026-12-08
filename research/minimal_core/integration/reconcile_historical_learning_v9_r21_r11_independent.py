"""Independent finite historical learning certification.
Separate eager R10 decoder, independent fixed-source extraction, native
LearnStore ledger replay, actual R11 regeneration and R9 live eligibility.
No promotion of historical observations to a current VerifyOS verdict.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'))
    sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import (
        need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import (
        build,read_product,semantic,organization)
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from runtime.kuuos_learn_os_kernel_v0_1 import build_initial_learn_state
    from runtime.kuuos_learn_os_store_v0_1 import LearnStore
    from run_generation import build_loop,PASS
    from closed_loop_replay import audit_loop
    obs='legacy_compiler_route_projection_mismatch'
    schema='r21-r11-historical-counterevidence-v1'
    dg=lambda x:h(seal(x))
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',
                'SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r10=e/'reassembly-v9-r21-derived-cycle-r10-independent'
    rr10=receipt(r10,'e073b88a3641e4561a8b489ab72519ca22b7abff',
                'SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',22)
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca',
                'SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    saved=e/'reassembly-v9-r21-historical-learning-r11'
    rec=receipt(saved,'898f9964df38f1e08c431f1faafaed774aabb0e0',
                'SCOPED_REASSEMBLY_V9_R21_R11_HISTORICAL_LEARNING_PASS',22)
    need(rec['run_id']=='48051579581' and rec['tested_head']=='a5123ad54feac70602917b793f84bf97d56fc599',
         'R11_fixed_identity')
    sd=saved/'r21-r11-normal'
    need(inventory(sd)==inventory(saved/'r21-r11-optimized'),'R11_fixed_normal_optimized')
    # Decode original old-domain archive directly, rather than the candidate's
    # selected historical document or its semantic projection.
    olddir=c/'memoryos/data/r23'
    ib=(olddir/'root-inventory.json').read_bytes()
    mb=(olddir/'memory-image.json').read_bytes()
    need(blob(ib)=='976e1b9aff1279d0b82f580e678efd9c369d9dd4' and
         blob(mb)=='47b703848825ba33cba591a809a34f9452b14a0e','fixed_R33_image')
    oldroots,_=decode_image(json.loads(mb),{k:v['sha256'] for k,v in json.loads(ib).items()})
    oldraw=oldroots['r18-initial/memorial'];old=json.loads(oldraw)
    need(h(oldraw)=='aaea6388cbb5f1baa2e1f75cf399e0fd0181d1ce38fe53d0c7968b23c74d6c1a','old_document_pin')
    source=next(x for x in rr18['source_cases'] if x['name']=='inconclusive')
    nextrow=next(x for x in rr18['successors'] if x['name']=='inconclusive-reobserve')
    sdocs,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),source['memory']['pins'])
    ndocs,_=decode_image(json.loads((r18/'normal/next-inconclusive-reobserve.json').read_bytes()),nextrow['memory']['pins'])
    vr=sdocs['VerifyOS/snapshot.json'];lr=sdocs['LearnOS/snapshot.json'];base=ndocs['successor/witness.json']
    verify,prior,baseline=map(json.loads,(vr,lr,base))
    need(lr==ndocs['source/learn.json'] and verify['route']=='VERIFICATION_INDETERMINATE' and
         prior['source_verify_state_digest']==verify['verify_state_digest'] and
         h(base)=='ae1ff6bcb5d161f8f0472178f72a999daf85997165a2a86ec8975e5f71a6cd4d','baseline_scope')
    need(obs in baseline['receipt']['old_native_obstructions'],'current_fixture_obstruction')
    # Independently enumerate all original rows and distinguish an already
    # consumed prefix, missing evidence, and genuinely matching obstruction.
    selected=[x for x in old['legacy_prefix_evidence'] if 'compiler:'+obs in x['errors']]
    need(len(old['legacy_prefix_evidence'])==5 and
         [x['name'] for x in selected]==['previous-prefix-conflict','intact-obstructed-prefix'] and
         len({x['source_checkpoint'] for x in selected})==1,'independent_historical_selection')
    need(old['read_only'] and old['non_resurrection'] and not old['old_authority_transferred'] and
         old['old_schema_equivalence']=='NO_DATA' and all(
         x['ok'] and x['source_status']=='BLOCKED' and x['status'] in ('BLOCKED','NO_DATA') and
         not x['admission_allowed'] and not x['authority_granted'] and not x['execution_permission']
         for x in selected),'independent_historical_scope')
    rowpins=[dg(x) for x in selected]
    need(rowpins==['c3dabc2a2418c0156dd8914874d1d60c48737b15a1d3980727b9e49594b33f66',
                   'ee21eb595e30146c0275ee1e803a8c27ba2f82e7b65fec08f5a7551dbdfc485e'],'fixed_historical_row_pins')
    proposal=dict(active_from_cycle=2,active_now=False,execution_permission=False,expected_check=obs,
                  future_only=True,kind='reobservation',observation_request='recheck_native_compiler_route_compatibility',
                  retain_counterevidence=True,retain_missing_evidence=True,target_scope='observation_policy')
    expected_projection=dict(schema=schema,old_status='historical_counterevidence_only',
        historical_rows=selected,historical_row_digests=rowpins,old_document_sha256=h(oldraw),
        source_verify_sha256=h(vr),source_learn_sha256=h(lr),obstruction=obs,current_verdict=verify['route'],
        proposal=proposal,authority=False,execution_permission=False)
    expected_semantic=raw(dict(old_document=old,projection=expected_projection))
    rows={r['mode']:r for r in rec['rows']};r9rows={r['mode']:r for r in rr9['rows']}
    need(set(rows)==set(r9rows)=={'sequential','batch','seed','direct'},'mode_domain')
    out.mkdir(parents=True,exist_ok=False)
    state={};checks=[];results=[];neg=[];object_count=0;native_commits=0;native_replays=0

    def native_replay(doc,w,path):
        nonlocal native_commits,native_replays
        l=doc['snapshot'];ap=l['abstraction_packet'];cp=l['learning_challenge_packet'];d=l['learning_delta']
        require_genesis=build_initial_learn_state(learn_id=l['learn_id'],verify_state=verify,now_ms=200000)
        need(doc['genesis']==require_genesis,'native_genesis_from_actual_verify')
        need([x['event']['target_phase'] for x in doc['ledger']]==['abstract','challenge','delta','middle_way_gate','commit'],'native_phase_domain')
        store=LearnStore(path);store.initialize(require_genesis)
        for i,q in enumerate(doc['ledger'],1):
            result=store.apply(q['event'])
            need(result['status']=='APPLIED' and result['state']['learn_state_digest']==q['result_learn_state_digest'] and
                 store.ledger_commit_count()==i,'independent_native_commit:'+str(i))
            native_commits+=1
        need(store.genesis_path.read_bytes()==raw(doc['genesis']) and
             store.ledger_path.read_bytes()==b''.join(raw(q) for q in doc['ledger']) and
             store.snapshot_path.read_bytes()==raw(l) and store.recover()==l,'independent_native_store_exact')
        native_replays+=1
        a0=prior['abstraction_packet'];c0=prior['learning_challenge_packet'];d0=prior['learning_delta']
        need(ap['unresolved_pattern_digests']==list(dict.fromkeys(a0['unresolved_pattern_digests']+rowpins)) and
             cp['alternative_explanation_digests']==list(dict.fromkeys(c0['alternative_explanation_digests']+rowpins)) and
             ap['supported_pattern_digests']==a0['supported_pattern_digests'] and
             ap['failed_pattern_digests']==a0['failed_pattern_digests'] and
             ap['counterevidence_digests']==a0['counterevidence_digests'] and
             l['source_counterevidence_digests']==prior['source_counterevidence_digests'] and
             l['source_verify_state_digest']==verify['verify_state_digest'],'native_historical_challenge')
        need(d['after_candidate_digest']==dg(proposal) and d['change_rationale_digest']==dg(expected_projection) and
             d['before_digest']==d0['before_digest'] and d['learning_delta_digest']!=d0['learning_delta_digest'] and
             d['learning_kind']=='reobservation' and d['target_scope']=='observation_policy' and
             d['future_only'] and d['activation_requires_replan'] and not any(d[k] for k in
             ('active_now','memory_overwrite','scope_widening','invariant_removal','current_cycle_mutation','past_record_mutation')),
             'independent_native_delta')
        need(l['route']=='LEARNING_REOBSERVATION_CANDIDATE' and l['learning_recorded'] and l['replan_required'] and
             l['current_cycle_unchanged'] and l['past_records_unchanged'] and
             not any(l[k] for k in ('active_now','automatic_truth_promotion','automatic_belief_update','automatic_plan_update',
              'automatic_criterion_update','automatic_policy_activation','automatic_rollback','automatic_self_modification')),
             'native_nonpromotion')
        p=w['replan']['genesis'];r=w['receipt']
        need(p['source_learn_state_digest']==l['learn_state_digest'] and p['source_learning_delta']==d and
             p['source_learning_delta_digest']==d['learning_delta_digest'] and
             p['source_middle_way_report']==l['middle_way_report'] and
             r['replan_basis_digest']!=baseline['receipt']['replan_basis_digest'] and
             r['old_native_obstructions']==baseline['receipt']['old_native_obstructions'] and
             r['route']=='OBSERVATION_PLAN' and r['active_from_cycle']==2 and
             not any(r[k] for k in ('authority_granted','execution_permission','debt_discharged','canonical_compiler_receipt_issued',
                                   'plan_phase_activation_issued','single_use_consumption_certified')) and
             all(not x['effectful'] for x in w['plan']['snapshot']['steps']),'independent_successor_semantic_link')
        need(w['historical_debt']['learn_state_digest']==l['learn_state_digest'] and
             w['historical_debt']['learning_delta_digest']==d['learning_delta_digest'],'independent_debt_binding')
        return dict(delta=d['learning_delta_digest'],basis=r['replan_basis_digest'],store_commits=5,
                    verify_digest=verify['verify_state_digest'],proposal_digest=dg(proposal))

    for mode,row in rows.items():
        pin=row['product_pin'];b=(sd/mode/(pin+'.json')).read_bytes();v=json.loads(b)
        need(h(b)==pin and raw(v)==b and v['schema']==schema and not v['authority'] and
             not v['execution_permission'],'saved_product')
        need((sd/(mode+'-recovered')/(pin+'.json')).read_bytes()==b,'saved_recovered_bytes')
        mrow=r9rows[mode];ids=[mrow['manifest_a'],mrow['manifest_b']]
        need(set(v['entries'])==set(ids) and len(set(ids))==2,'binding_domain')
        pins={mp+'/'+n:p for mp,entry in v['entries'].items() for n,p in entry['roots'].items()}
        image=expand_archive(v);docs,count=decode_image(image,pins);object_count+=count
        need(len(docs)==6 and v['source_bytes']==sum(map(len,docs.values()))==row['source_bytes'] and
             len(raw(v['archive']))==row['archive_bytes'] and len(b)==row['record_bytes'],'storage_bytes')
        dist=v['distillation']
        need(dist['root_count']==6 and dist['objects']==count and dist['source_bytes']==len(raw(image)) and
             dist['stored_bytes']==len(raw(v['archive'])) and dist['sha256']==h(raw(v['archive'])) and
             dist['original_sha256']==h(raw(image)) and not dist['authority'],'distillation_report')
        # Identity is recomputed from the fixed R19 content/inventory pins.
        vdesc=dict(kind='native_root',domain='R19_CYCLE',key='source-inconclusive/VerifyOS/snapshot.json',
                   origin='source-inconclusive',sha256=h(vr),
                   identity=dg(['R19_CYCLE',None,None,'source-inconclusive/VerifyOS/snapshot.json',h(vr),'source-inconclusive']))
        for side,mp,view in zip(('a','b'),ids,('views_a','views_b'),strict=True):
            mb=(r9/'r21-r9-independent-normal'/(mode+'-manifest-'+side+'.json')).read_bytes()
            need(h(mb)==mp,'manifest_pin')
            m=json.loads(mb);entry=v['entries'][mp]
            vdesc['identity']=dg(['R19_CYCLE',m['cycle_archive'],m['cycle_inventory'],
                                  vdesc['key'],h(vr),vdesc['origin']])
            sb=dict(manifest=mp,view='view/cycle-combined',
                view_sha256=mrow[view][0]['content_sha256']['view/cycle-combined'],
                cycle=m['nodes']['root/cycle'],grave=m['nodes']['root/grave'],old_semantic_input=False)
            need(entry['binding']==dict(source_binding=sb,verify_binding=vdesc),'independent_source_bindings')
            need(docs[mp+'/semantic']==expected_semantic and sb['cycle']['sha256']==h(lr) and
                 sb['grave']['sha256']==h(oldraw),'independent_semantic_bytes')
            with tempfile.TemporaryDirectory(prefix='r11-independent-store-') as tmp:
                report=native_replay(json.loads(docs[mp+'/learn']),json.loads(docs[mp+'/witness']),Path(tmp))
            need(report['delta']==row['learning']['new_delta'] and report['basis']==row['learning']['new_basis'] and
                 h(docs[mp+'/witness'])==row['witness_pin'],'saved_learning_receipt')
            checks.append(dict(mode=mode,manifest=mp,root_pins=entry['roots'],native=report))
        need(v['entries'][ids[0]]['binding']!=v['entries'][ids[1]]['binding'] and
             all(docs[ids[0]+'/'+n]==docs[ids[1]+'/'+n] for n in ('semantic','learn','witness')),
             'separate_provenance_same_content')
        state[mode]=dict(pin=pin,record=v,bytes=b,expected=row['witness_pin'],
             product={n:docs[ids[0]+'/'+n] for n in ('semantic','learn','witness')},org=None,stages=[])
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(b,d,x):return read_product(b,d,x['pin'],x['expected'])
    def hook(phase,mode,a,b,reference,oracle):
        x=state[mode];pin=x['pin'];v=x['record']
        need(reference['next-inconclusive-reobserve/successor/witness.json']==base and
             reference['source-inconclusive/VerifyOS/snapshot.json']==vr and
             reference['source-inconclusive/LearnOS/snapshot.json']==lr,'live_R18_reference')
        if phase=='initial':
            d=out/mode;d.mkdir();x['store']=d
            with tempfile.TemporaryDirectory(prefix='r11-independent-native-') as tmp:
                t=Path(tmp)
                loop,_=build_loop(t/'original','inconclusive','INCONCLUSIVE','INDETERMINATE',
                                  'reobservation','observation_policy')
                need(audit_loop(loop)['status']==PASS,'actual_baseline')
                pp,record=build((a,b),loop,d,t/'products',base)
            need(pp==pin and raw(record)==x['bytes'] and (d/(pin+'.json')).read_bytes()==x['bytes'],
                 'independent_regeneration_exact')
            removed=deepcopy(old);removed['legacy_prefix_evidence']=[q for q in removed['legacy_prefix_evidence'] if q not in selected]
            deny(lambda:semantic(removed,verify,prior),'NO_DATA:matching_historical_obstruction',mode+':all_matching_removed')
            one=deepcopy(old);one['legacy_prefix_evidence']=[q for q in one['legacy_prefix_evidence'] if q!=selected[0]]
            deny(lambda:semantic(one,verify,prior),'finite_historical_domain',mode+':one_matching_removed')
            deny(lambda:semantic({**old,'old_authority_transferred':True},verify,prior),'historical_nonpromotion',mode+':old_authority')
            deny(lambda:semantic(old,{**verify,'route':'VERIFICATION_PASSED'},prior),'current_verify_scope',mode+':current_verdict')
            deny(lambda:read_product(a,d,pin,'0'*64),'r11_entry_binding',mode+':wrong_witness')
            with tempfile.TemporaryDirectory(prefix='r11-independent-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,bad,x),'bridge_manifest_object',mode+':missing')
                (bad/(pin+'.json')).write_bytes(x['bytes']+b' ')
                deny(lambda:call(a,bad,x),'bridge_manifest_bytes',mode+':corrupt')
                swapped={**v['entries'],a.pin:v['entries'][b.pin]}
                wrong_verify=deepcopy(v['entries']);wrong_verify[a.pin]['binding']['verify_binding']['identity']='0'*64
                for label,reason,mut in [
                    ('swapped','r11_entry_binding',dict(entries=swapped)),
                    ('wrong_verify','r11_entry_binding',dict(entries=wrong_verify)),
                    ('wrong_prefix','r11_creation_lineage',dict(creation_sha256='0'*64)),
                    ('wrong_archive','capsule_hash',dict(archive_sha256='0'*64))]:
                    q=persist(bad,{**v,**mut})
                    deny(lambda:read_product(a,bad,q,x['expected']),reason,mode+':'+label)
        d=x['store']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(pin+'.json')).read_bytes()))==pin,'cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,d,x)==x['product'],'independent_read_exact')
                decision='OBSERVED_R11_NEXT_CYCLE';eligible[bridge.pin]=True
            else:
                decision=dict(o['denied'])[view]
                try:call(bridge,d,x)
                except ValueError as ex:need(str(ex)==decision,'independent_refusal_reason')
                else:raise ValueError('unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        fixed=rows[mode]['stages'][len(x['stages'])]
        need(fixed['phase']==phase and fixed['decisions']==decisions,'independent_oracle')
        org,ev=organization(x['org'],eligible,'r21-r11/'+mode+'/'+phase)
        need(org.values==dict(archive_retained=1,authority_granted=0,root_count=6,
                **{'binding/'+k:int(v) for k,v in eligible.items()}) and
                raw(ev)==raw(fixed['organization']),'organization_canonical_exact')
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(pin+'.json')).read_bytes()==x['bytes'],'immutable_after_phase')
        if phase=='recovered':
            results.append(dict(mode=mode,product_pin=pin,stages=x['stages'],cold_copy_exact=True))
        print('PASS independent R11 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py';before=src.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,hook_code in [
        ("                deny(mode+':cross_manifest_ticket'","                r11_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r11_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r11_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r11_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r11_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r11_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'oracle_hook_anchor');code=code.replace(anchor,hook_code+'\n'+anchor)
    scope=dict(__name__='r11_independent_oracle',__file__=str(src),r11_hook=hook,r11_fenced=fenced,r11_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r11-independent-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_actual_exact')
    need(src.read_bytes()==before and len(results)==4,'independent_scope')
    decisions=[z for r in results for s in r['stages'] for z in s['decisions']]
    reads=sum(z[1]=='OBSERVED_R11_NEXT_CYCLE' for z in decisions)
    need((len(decisions),reads,len(neg),native_replays,native_commits,object_count)==
         (32,12,68,8,40,876),'independent_scope_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',
        sandbox_members=22,R9_members=52,R10_members=22,R18_members=29,
        independent_decoded_roots=24,independent_decoded_objects=object_count,
        native_learn_store_replays=native_replays,native_learn_store_commits=native_commits,
        actual_native_learning_forks=8,actual_native_successors=8,
        historical_matching_rows=2,distinct_historical_checkpoints=1,
        lifecycle_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        additional_refusals=neg,actual_R9_worker_deaths=4,cold_record_copies=4,
        checks=checks,rows=results,R9_oracle_exact=True,sandbox_product_bytes_exact=True,
        finite_historical_counterevidence_learning=True,semantic_current_verdict_promotion=False,
        arbitrary_old_domain_learning=False,external_supervisor_loss_recovered=False,
        execution_permission=False,production_authority=False,formal_descent=False,
        full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
