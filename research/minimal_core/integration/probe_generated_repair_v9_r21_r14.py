"""R14 finite repair generation integrated with R13 live qualification.
All previous observations are retained; no production authority or code synthesis.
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
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r14 as r14
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import organization
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    r13=e/'reassembly-v9-r21-qualified-repair-r13-independent'
    rr=receipt(r13,'cea68fd7acb9792339ecb574d6f736a4620fca44',
        'SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24)
    need(rr['run_id']=='48063582101' and rr['tested_head']=='bc514c87acbf9fa03283481b07c2010c90797fb0' and
         rr['independent_decoded_roots']==24 and rr['independent_decoded_objects']==152 and
         rr['independent_plan_commits']==56 and rr['sandbox_product_bytes_exact'] and
         len(rr['additional_refusals'])==48 and len(rr['original_refusals'])==64,'R13_independent_identity')
    fixed=r13/'r21-r13-independent-normal/live'
    need(inventory(fixed)==inventory(r13/'r21-r13-independent-optimized/live'),'R13_fixed_live_exact')
    fixedrows={q['mode']:q for q in rr['rows']}
    need(set(fixedrows)=={'sequential','batch','seed','direct'},'mode_domain')
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[]
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(bridge,x,s13,d,pin=None,expected=None):
        return r14.read_product(bridge,x['s11'],x['p11'],x['s12'],x['p12'],
            s13,x['p13'],x['expected13'],d,x['pin'] if pin is None else pin,
            x['expected'] if expected is None else expected)
    def initial(mode,a,b,reference,x13):
        p13=x13['pin'];s13=x13['store'];expected13=x13['expected']
        need(p13==fixedrows[mode]['product_pin'] and
             (s13/(p13+'.json')).read_bytes()==(fixed/mode/(p13+'.json')).read_bytes(),'R13_fixed_product')
        previous=json.loads(reference['source-inconclusive/PlanOS/snapshot.json'])
        oldwa=json.loads(reference['source-inconclusive/DecisionOSWa/snapshot.json'])
        s11,p11,s12,p12=(x13[k] for k in ('s11','p11','s12','p12'))
        parent=read_r12(a,s11,p11,s12,p12,r14.R12_WITNESS)
        d=out/mode;d.mkdir()
        with tempfile.TemporaryDirectory(prefix='r14-search-') as tmp:
            pin,r=r14.build((a,b),previous,oldwa,s11,p11,s12,p12,s13,p13,expected13,d,Path(tmp))
        expected=r['entries'][a.pin]['roots']['selection']
        x=dict(s11=s11,p11=p11,s12=s12,p12=p12,p13=p13,expected13=expected13,
            store=d,pin=pin,expected=expected,record=r,org=None,stages=[])
        data=call(a,x,s13,d)
        need(call(b,x,s13,d)==data,'R14_equal_content_distinct_binding')
        search=json.loads(data['search']);org=json.loads(data['organization']);sel=json.loads(data['selection'])
        reports=search['assessments'];candidates=search['candidates']
        need(len(candidates)==len(reports)==4 and sum(q['eligible'] for q in reports)==1 and
             sum(q['native_adapter_invoked'] for q in reports)==3 and
             sum(q['native_shadow_genesis_invoked'] for q in reports)==1 and
             sum(q['reason']=='HOLD:unmodified_compiler_retry' for q in reports)==1 and
             sum(q['reason'].startswith('ADAPTER:') for q in reports)==2 and
             any(q['reason']=='SHADOW_COMPATIBILITY_OBSERVED' for q in reports),'R14_finite_actual_assessments')
        chosen=next(q for q in candidates if q['candidate_id']==sel['selected_candidate'])
        need(chosen['historical_wa']==oldwa['wa_state_digest'] and chosen['successor_wa']==
             json.loads(parent['witness'])['wa']['snapshot']['wa_state_digest'] and
             sel['parent_roots']==sel['reobserved_roots']=={k:h(v) for k,v in x13['product'].items()} and
             org['supervisor']['stop_reason']=='STOP_NO_CHANGE','R14_selected_observed')
        # Test the actual search path with simulated changed shadow evidence.
        # The executable implementation must not be invoked in either case.
        base={q['candidate_id']:q for q in reports}
        for label,eligible in [('no_candidate',False),('ambiguous',True)]:
            with tempfile.TemporaryDirectory(prefix='r14-denied-search-') as tmp:
                def simulated(candidate,*_):
                    return {**base[candidate['candidate_id']],'eligible':eligible}
                with patch.object(r14,'assess',side_effect=simulated),patch.object(r14,'run_candidate',
                        side_effect=AssertionError('R14_unqualified_invocation')) as invocation:
                    deny(lambda:r14.search_and_observe(parent,x13['product'],previous,oldwa,Path(tmp)/'candidate'),
                         'HOLD:r14_no_unique_qualified_candidate',mode+':'+label)
                    invocation.assert_not_called()
        deny(lambda:r14.unique_eligible(reports+[reports[0]]),'r14_duplicate_assessment',mode+':duplicate')
        deny(lambda:call(a,x,s13,d,expected='0'*64),'r14_entry_binding',mode+':wrong_selection')
        with tempfile.TemporaryDirectory(prefix='r14-negative-') as tmp:
            bad=Path(tmp)
            deny(lambda:call(a,x,s13,bad),'bridge_manifest_object',mode+':missing')
            (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
            deny(lambda:call(a,x,s13,bad),'bridge_manifest_bytes',mode+':corrupt')
            swapped={**r['entries'],a.pin:r['entries'][b.pin]}
            q=deepcopy(r['entries']);q[a.pin]['parent_product']='0'*64
            z=deepcopy(r['entries']);z[a.pin]['ancestor_product']='0'*64
            for label,entries in [('swapped',swapped),('parent',q),('ancestor',z)]:
                altered=persist(bad,{**r,'entries':entries})
                deny(lambda:call(a,x,s13,bad,pin=altered),'r14_entry_binding',mode+':'+label)
            altered=persist(bad,{**r,'creation_sha256':'0'*64})
            deny(lambda:call(a,x,s13,bad,pin=altered),'r14_creation_lineage',mode+':wrong_creation')
        # Separate eager decoder checks the compressed archive before lifecycle use.
        decoded,n=decode_image(expand_archive(r),{mp+'/'+k:p for mp,v in r['entries'].items() for k,p in v['roots'].items()})
        need(n==r['distillation']['objects'] and len(decoded)==6 and all(
            decoded[mp+'/'+k]==data[k] for mp in r['entries'] for k in data),'R14_independent_decode')
        x.update(data=data,summary=dict(candidate_ids=[q['candidate_id'] for q in candidates],
            assessments=reports,selected=sel['selected_candidate'],selection_pin=expected,
            organization_pin=h(data['organization']),search_pin=h(data['search']),
            organization_cycles=len(org['cycles']),independent_objects=n,
            reobserved_roots=sel['reobserved_roots']))
        states[mode]=x
    def phase_hook(phase,mode,a,b,s13,oracle):
        x=states[mode];d=x['store']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(x['pin']+'.json')).read_bytes()))==x['pin'],'R14_cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,x,s13,d)==x['data'],'R14_live_exact')
                result='OBSERVED_R14_GENERATED_REPAIR';eligible[bridge.pin]=True
            else:
                result=dict(o['denied'])[view]
                try:call(bridge,x,s13,d)
                except ValueError as ex:need(str(ex)==result,'R14_live_reason')
                else:raise ValueError('R14_unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,result])
        org,ev=organization(x['org'],eligible,'r21-r14/'+mode+'/'+phase)
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(x['pin']+'.json')).read_bytes()==raw(x['record']),'R14_record_immutable')
        if phase=='recovered':
            r=x['record'];rows.append(dict(mode=mode,product_pin=x['pin'],parent_product=x['p13'],
                ancestor_product=x['p12'],source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),
                record_bytes=len(raw(r)),summary=x['summary'],stages=x['stages'],cold_copy_exact=True))
        print('PASS R21 R14 '+mode+' '+phase,flush=True)
    def frozen(mode,label,a,b,x13):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x,x13['store'],x['store']),
            'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b,x13):
        x=states[mode]
        for bridge in (a,b):deny(lambda:call(bridge,x,x13['store'],x['store']),
            'inactive_generation',mode+':dead:'+bridge.pin)

    # Reuse the pinned R13 regression in memory; preserve its existing bytes.
    src=c/'integration/probe_qualified_repair_v9_r21_r13.py';before=src.read_bytes()
    need(blob(before)=='4f49dd637b5dfe20f7454af1ac4bd0be58a4ea09','R13_probe_pin')
    code=before.decode()
    for anchor,addition in [
        ('            states[mode]=x','            r14_initial(mode,a,b,reference,x)'),
        ("        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))",
         '        r14_phase(phase,mode,a,b,d,oracle)'),
        ("        for bridge in (a,b):deny(lambda:call(bridge,x['store'],x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)",
         '        r14_frozen(mode,label,a,b,x)'),
        ("        for bridge in (a,b):deny(lambda:call(bridge,x['store'],x),'inactive_generation',mode+':dead:'+bridge.pin)",
         '        r14_dead(mode,a,b,x)')]:
        need(code.count(anchor)==1,'R14_hook_anchor');code=code.replace(anchor,anchor+'\n'+addition)
    scope=dict(__name__='r14_live_regression',__file__=str(src),r14_initial=initial,
        r14_phase=phase_hook,r14_frozen=frozen,r14_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r14-r13-regression-') as tmp:
        live=Path(tmp)/'r13';scope['run'](repo,live)
        inv=inventory(live)
        need(inv==inventory(fixed),'R13_actual_regression_exact')
        actual=json.loads((live/'result.json').read_bytes())
    need(src.read_bytes()==before and len(rows)==4 and actual['R9_oracle_exact'] and actual['actual_R9_worker_deaths']==4 and
         len(actual['explicit_refusals'])==64,'R14_R13_regression_scope')
    decisions=[q for row in rows for stage in row['stages'] for q in stage['decisions']]
    reads=sum(q[1]=='OBSERVED_R14_GENERATED_REPAIR' for q in decisions)
    need((len(decisions),reads,len(neg))==(32,12,64) and len({q['summary']['selected'] for q in rows})==1,'R14_scope')
    # Every mode has two separately qualified bindings, each assessed anew.
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R14_GENERATED_REPAIR_PASS',
        generated_role_candidates=32,actual_candidate_shadow_assessments=32,
        native_adapter_checks=24,native_shadow_genesis_checks=8,
        rejected_role_candidates=24,qualified_candidate_reobservations=8,
        independent_decoded_roots=24,independent_decoded_objects=sum(q['summary']['independent_objects'] for q in rows),
        binding_decisions=32,qualified_reads=reads,lifecycle_refusals=32-reads,
        explicit_refusals=neg,R13_original_refusals=len(actual['explicit_refusals']),
        R13_regression_exact=True,R13_regression_inventory_sha256=h(raw(inv)),R9_oracle_exact=True,
        actual_R9_worker_deaths=4,cold_record_copies=4,rows=rows,
        scoped_finite_role_generation=True,scoped_candidate_organization=True,
        independent_runner_certified=False,arbitrary_source_generation=False,
        canonical_compiler_repaired=False,canonical_compiler_receipt_issued=False,
        single_use_consumption_certified=False,new_act_receipt_issued=False,new_verify_verdict_issued=False,
        native_new_mission_cycle_completed=False,external_supervisor_loss_recovered=False,
        execution_permission=False,production_authority=False,formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
