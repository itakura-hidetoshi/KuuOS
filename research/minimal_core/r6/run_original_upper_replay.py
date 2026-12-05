"""R6 original upper OS and persisted Mission Cycle fixture runner.

All state is synthetic, temporary and local. Never invoke ActOS, host registries
or external services. The fixed mission-state first cycle is a restricted
fixture; the replan artifact digest convention is not canonical semantics.
"""
from __future__ import annotations
from dataclasses import replace
from pathlib import Path
import argparse, json, subprocess, sys, tempfile, traceback

sys.path.insert(0,str(Path(__file__).resolve().parent))
from upper_replay import (api, audit_upper, capture, digest, seal, unpack,
                          ReplanWitness, PASS, BLOCKED, NO_DATA, PIN)
from run_original_integration import copy_runtime, ENTRY_BLOBS, TREE

EXTRA_BLOBS={
 'runtime/kuuos_decision_os_kernel_v0_1.py':'7fbe347c0ae22f7efea0cb0147f1e1934ee743d4',
 'runtime/kuuos_decision_os_types_v0_1.py':'7a8432fad3eca3d04ac14e17cc4178833fd3c9aa',
 'runtime/kuuos_decision_os_store_v0_1.py':'7ddcc08cc7f3d4a6e274ff0406805ef632457931',
 'runtime/kuuos_decision_os_plural_types_v0_2.py':'2fa6dced94e4cf296ff8243c6101e343807385da',
 'runtime/kuuos_decision_os_plural_store_v0_2.py':'45fb12e558c5ee6c442e4806022f2677c8ce777e',
 'runtime/kuuos_decision_os_wa_types_v0_3.py':'9c1a67003adf61b340c3ff5a8266706fd3ea19d7',
 'runtime/kuuos_decision_os_wa_store_v0_3.py':'7cd55ee49358df4e1b4e048195b258fd7bdd612b',
 'runtime/kuuos_plan_os_kernel_v0_1.py':'6942b32353b476fe8848d39c548d3cd2fe93ccff',
 'runtime/kuuos_plan_os_types_v0_1.py':'fa3945092610c38d748342e0c7aba1c7cebf08dc',
 'runtime/kuuos_plan_os_store_v0_1.py':'106a4adae2750bc543786c1ff36cd746a4d838d4',
 'runtime/v01_decision_os_relational_deliberation.py':'1c3afe01401bff1758575377ab24aa66b8ca2eee',
 'runtime/kuuos_autonomous_mission_cycle_kernel_v0_21.py':'3fb7f458be375fda91550d75a75de59c560ef9b7',
 'runtime/kuuos_autonomous_mission_cycle_types_v0_21.py':'7fd09e5bcee73965397477f94fadba469ee63c25',
 'runtime/kuuos_autonomous_mission_cycle_store_v0_21.py':'57409a4e21ca82bfe9323fec82c161ad7ebc92c0',
 'runtime/v021_autonomous_mission_cycle_kernel.py':'30a8474d590125f86e2d8cf96ccd5cded4dfb267',
}

def insist(ok,label):
    if not ok:
        raise AssertionError(label)

def mission_witness(root,c,ms,label):
    from runtime.v021_autonomous_mission_cycle_kernel import _phase_metadata
    from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import (
        build_initial_mission_cycle_state,build_mission_cycle_event)
    from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import (
        initialize_mission_cycle_store,apply_mission_cycle_event_persisted,
        recover_mission_cycle_store)
    start=2
    s=build_initial_mission_cycle_state(contract=c,mission_state=ms,now_ms=start)
    initial=seal(s)
    initialize_mission_cycle_store(store_dir=root,contract=c,mission_state=ms,initial_cycle_state=s)
    events=[]
    for i,phase in enumerate(('plan','act','observe','verify','learn','replan'),1):
        metadata=_phase_metadata(phase)
        artifact_digest='r6-synthetic-'+label+'-'+phase
        if phase=='replan':
            metadata={'next_plan_basis_digest':'r6-future-plan-'+label}
            artifact=seal({'mission_id':c['mission_id'],'lineage_id':c['lineage_id'],
                'contract_digest':c['mission_contract_digest'],'closed_cycle_index':s['cycle_index'],
                'next_plan_basis_digest':metadata['next_plan_basis_digest']})
            artifact_digest=digest(artifact)
        e=build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=s,
            artifact_digest=artifact_digest,actor_id='fixture-agent',actor_role='worker',
            issued_at_ms=40_000+i,cost=1.0 if phase=='act' else 0.0,
            artifact_refs=['r6-fixture-'+label+'-'+phase],metadata=metadata)
        result=apply_mission_cycle_event_persisted(store_dir=root,contract=c,mission_state=ms,event=e)
        insist(result['status']=='APPLIED','native_mission_apply:'+phase)
        s=result['result_state'];events.append(seal(e))
    recovered=recover_mission_cycle_store(store_dir=root,contract=c)
    genesis_raw=(root/'genesis.json').read_bytes()
    snapshot_raw=(root/'snapshot.json').read_bytes()
    ledger_raw=(root/'cycle-ledger.jsonl').read_bytes()
    insist(all(x.endswith(b'\n') for x in (genesis_raw,snapshot_raw,ledger_raw)),'mission_store_truncated')
    rows=tuple(ledger_raw[:-1].split(b'\n'))
    insist(len(rows)==6 and seal(recovered)==seal(s)==seal(json.loads(snapshot_raw)),'native_mission_snapshot')
    # Native genesis and snapshot are pretty JSON, native ledger is canonical JSONL.
    w=ReplanWitness(seal(c),seal(ms),initial,start,tuple(events),seal(s),artifact,
        seal(json.loads(genesis_raw)),rows)
    return w,{'genesis_file_sha256':digest(genesis_raw),'snapshot_file_sha256':digest(snapshot_raw),
              'ledger_file_sha256':digest(ledger_raw)}

def build_chain(root,label,plural_route,wa_route,*,veto=False,distinct_lineage=False,
                suspected=False,minority=False,force_quarantine=False):
    from runtime.v021_autonomous_mission_cycle_kernel import _fixture
    from runtime.v01_decision_os_relational_deliberation import (
        WEIGHTS,THRESHOLDS,_option,_challenge,_middle,_complete_cycle,sha)
    from runtime.v02_decision_os_plural_harmony_appeal import (
        PLURAL_THRESHOLDS,MISSION_SAFETY,_stakeholders,_veto,_appeal,_complete_plural_cycle)
    from runtime.v03_decision_os_wa_relational_harmony import (
        WA_WEIGHTS,WA_THRESHOLDS,_standard_profiles,_profile,_complete_wa_cycle)
    from runtime.v01_plan_os_replan_bound_synthesis import _step,_candidate_steps,_complete_plan
    from runtime.kuuos_decision_os_store_v0_1 import DecisionStore
    from runtime.kuuos_decision_os_plural_store_v0_2 import PluralDecisionStore
    from runtime.kuuos_decision_os_wa_store_v0_3 import WaDecisionStore
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
    c,ms=_fixture()
    d_args=dict(decision_id=label+'-decision',lineage_id=c['lineage_id'],
        mission_contract_digest=c['mission_contract_digest'],mission_state_digest=ms['mission_state_digest'],
        source_belief_receipt_digest=sha('r6-synthetic-belief'),
        decision_context_digest=sha({'context':'r6-local-deliberation'}),
        decision_budget=1.0,weights=WEIGHTS,thresholds=THRESHOLDS,now_ms=1_000)
    ds=DecisionStore(root/'decision')
    d=ds.initialize(api('decision').init(**d_args))
    evidence=sha('required-evidence-v02')
    options=[
        _option(option_id='option-a',action_class='exploit',positive=(.86,.94),negative=(.04,.10),
                information_gain=(.30,.45),required_evidence=[evidence],available_evidence=[evidence]),
        _option(option_id='option-b',action_class='observe',positive=(.38,.52),negative=(.28,.38),
                information_gain=(.45,.58)),
        _option(option_id='option-c',action_class='local_action',positive=(.90,.96),negative=(.02,.06),prohibited=True)]
    d,_=_complete_cycle(ds,d,options=options,challenge=_challenge(),middle_way=_middle(),
        tick_base=10,requested_route='SELECT_CANDIDATE')
    insist(d['selected_option_id']=='option-a','original_decision_option')
    p_args=dict(plural_id=label+'-plural',lineage_id='separate-r6-lineage' if distinct_lineage else c['lineage_id'],
                thresholds=PLURAL_THRESHOLDS,now_ms=10_000)
    ps=PluralDecisionStore(root/'plural')
    p=ps.initialize(api('plural').init(source_decision_state=d,**p_args))
    appeals=[];stakeholders=_stakeholders()
    if plural_route=='APPEAL':
        appeals=[_appeal(appeal_id=label+'-appeal',stakeholder_id='patient',target_option_id='option-a',
                         materiality=.80,protected=True)]
    if plural_route=='HOLD':
        stakeholders=_stakeholders(minimum_override=.95)
    if plural_route=='REJECT':
        stakeholders=_stakeholders(patient_veto=[_veto('option-a',MISSION_SAFETY,label+'-a'),
                                                _veto('option-b',MISSION_SAFETY,label+'-b')])
    if veto:
        stakeholders=_stakeholders(patient_veto=[_veto('option-a',MISSION_SAFETY,label+'-veto')])
    p,_=_complete_plural_cycle(store=ps,state=p,stakeholders=stakeholders,appeals=appeals,
        handover_required=plural_route=='HANDOVER',requested_route=plural_route,tick_base=10)
    insist(p['route']==plural_route,'native_plural_route')
    if veto:
        insist(p['selected_option_id']=='option-b' and p['veto_excluded_option_ids']==['option-a'],
            'native_validated_veto_reselection')
    w_args=dict(wa_id=label+'-wa',weights=WA_WEIGHTS,thresholds=WA_THRESHOLDS,now_ms=30_000)
    ws=WaDecisionStore(root/'wa')
    w=ws.initialize(api('wa').init(source_plural_state=p,**w_args))
    profiles=_standard_profiles(p)
    if veto:
        profiles[1]=_profile(p,'option-b',positive_lower=.82,positive_upper=.92)
    if wa_route=='REPAIR':
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,
                             weak_dimension='dialogue',weak_interval=(.20,.30))
    if suspected:
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,
                             suspected_dimension='false_stability',suspected_interval=(.20,.52))
    if minority:
        profiles[0]=_profile(p,'option-a',positive_lower=.82,positive_upper=.92,minority_preserved=False)
    if force_quarantine:
        try:
            _complete_wa_cycle(ws,w,profiles=profiles,requested_route='QUARANTINE',tick_base=20)
        except AssertionError as exc:
            insist('wa_requested_route_mismatch' in str(exc),'unexpected_quarantine_probe:'+str(exc))
            state=ws.recover(require_snapshot_match=True)
            insist(state['current_phase']=='plurality_check' and ws.ledger_commit_count()==4,
                   'quarantine_rejected_gate_committed')
            return {'native_quarantine_request_rejected':True,'commits':4,'scope':'requested-route probe, not global impossibility'}
        raise AssertionError('unjustified_quarantine_request_accepted')
    w,_=_complete_wa_cycle(ws,w,profiles=profiles,requested_route=wa_route,tick_base=20)
    insist(w['route']==wa_route,'native_wa_route')
    stages=(capture('decision',ds,d_args),capture('plural',ps,p_args),capture('wa',ws,w_args))
    for q,store,state in zip(stages,(ds,ps,ws),(d,p,w)):
        insist(q.snapshot==seal(state)==seal(store.recover(require_snapshot_match=True)),
               'native_upper_snapshot:'+q.stem)
    if wa_route in ('REJECT','QUARANTINE'):
        insist(w['pending_replan_activation'] is False,'terminal_pending')
        try:
            build_replan_wa_activation_receipt(state=w,mission_cycle_phase='replan',
                mission_cycle_state_digest='fixture-cycle',replan_receipt_digest='fixture-replan',
                next_plan_basis_digest='fixture-plan',now_ms=50_000)
        except ValueError as exc:
            insist(str(exc)=='wa_not_pending_activation','terminal_activation_wrong_error')
        else:
            raise AssertionError('terminal_activation_accepted')
        return stages,None,None,{'decision_selected':d['selected_option_id'],'plural_selected':p['selected_option_id']}
    m,evidence=mission_witness(root/'mission',c,ms,label)
    final=unpack(m.final,'mission_final')
    event=unpack(m.events[-1],'replan_event')
    activation=build_replan_wa_activation_receipt(state=w,mission_cycle_phase='replan',
        mission_cycle_state_digest=final['mission_cycle_state_digest'],
        replan_receipt_digest=event['artifact_digest'],
        next_plan_basis_digest=event['metadata']['next_plan_basis_digest'],now_ms=50_000)
    plan_args=dict(plan_id=label+'-plan',plan_budget=2.0,maximum_step_risk=.40,now_ms=60_000)
    plan_store=PlanStore(root/'plan')
    plan=plan_store.initialize(api('plan').init(source_wa_state=w,replan_activation_receipt=activation,**plan_args))
    if wa_route=='ENDORSE':
        steps=_candidate_steps()
        if veto:
            steps=[dict(x,source_option_id='option-b') for x in steps]
    elif wa_route=='REOBSERVE':
        steps=[_step('collect','observe',0),_step('verify-observation','verify',1,depends_on=['collect'])]
    elif wa_route=='REPAIR':
        steps=[_step('repair-dialogue','repair',0),_step('observe-repair','observe',1,depends_on=['repair-dialogue'])]
    elif wa_route=='ESCALATE':
        steps=[_step('prepare-handover','prepare',0),_step('handover','handover',1,depends_on=['prepare-handover'])]
    elif wa_route=='HOLD':
        steps=[]
    else:
        raise AssertionError('unexpected_route:'+wa_route)
    plan,_=_complete_plan(plan_store,plan,steps,10)
    q=capture('plan',plan_store,plan_args)
    insist(q.snapshot==seal(plan)==seal(plan_store.recover(require_snapshot_match=True)),'native_plan_snapshot')
    return stages+(q,),seal(activation),m,dict(evidence,decision_selected=d['selected_option_id'],
            plural_selected=p['selected_option_id'],plan_route=plan['route'])

def exercise(root):
    cases=[];chains={}
    def emit(row):
        cases.append(row)
        print(json.dumps(row,ensure_ascii=False,sort_keys=True),flush=True)
    def failed(name,exc):
        emit({'name':name,'status':BLOCKED,'ok':False,'exception':type(exc).__name__,
              'detail':str(exc),'traceback':traceback.format_exc()})
    def check(name,stages,activation,mission,expected,*,reason=None,**extra):
        try:
            a=audit_upper(stages,activation,mission)
            ok=a['status']==expected and a['admission_status']==NO_DATA and a['authority_granted'] is False
            if reason is not None:
                ok=ok and any(reason in x for x in a['errors']+a['missing'])
            if expected==PASS:
                ok=ok and len(a['local_traces'])==len(stages) and all(
                    x['status']==PASS and x['checked_steps']==x['expected_steps'] for x in a['local_traces'])
                ok=ok and (len(stages)==3 or bool(a['replan_state_digest']))
            emit(dict(name=name,expected=expected,ok=ok,**extra,**a))
        except Exception as exc:
            failed(name,exc)
    specs=(
        ('endorse','CONSENSUS_CANDIDATE','ENDORSE',{}),
        ('veto-reselection','CONSENSUS_CANDIDATE','ENDORSE',{'veto':True}),
        ('appeal','APPEAL','REOBSERVE',{}),
        ('false-harmony','CONSENSUS_CANDIDATE','REOBSERVE',{'suspected':True}),
        ('repair','CONSENSUS_CANDIDATE','REPAIR',{}),
        ('handover','HANDOVER','ESCALATE',{}),
        ('minority','CONSENSUS_CANDIDATE','ESCALATE',{'minority':True}),
        ('hold','HOLD','HOLD',{}),
        ('reject','REJECT','REJECT',{}),
        ('distinct-lineage','CONSENSUS_CANDIDATE','ENDORSE',{'distinct_lineage':True}),
    )
    for name,pr,wr,kwargs in specs:
        try:
            q,a,m,extra=build_chain(root/name,name,pr,wr,**kwargs)
            chains[name]=(q,a,m)
            check(name,q,a,m,NO_DATA if name=='distinct-lineage' else PASS,
                  reason='independent_lineage_transport_required' if name=='distinct-lineage' else None,
                  fixture=extra)
        except Exception as exc:
            failed(name,exc)
    try:
        result=build_chain(root/'quarantine-probe','quarantine-probe','CONSENSUS_CANDIDATE',
                           'ENDORSE',force_quarantine=True)
        emit(dict(name='quarantine-request-rejected',status='NATIVE_REJECTED',ok=True,**result))
    except Exception as exc:
        failed('quarantine-request-rejected',exc)
    if 'endorse' in chains:
        q,a,m=chains['endorse']
        for i,stage in enumerate(q):
            def change(**kw):
                return q[:i]+(replace(stage,**kw),)+q[i+1:]
            stem=stage.stem
            try:
                check(stem+'-missing-commit',change(commits=stage.commits[:-1]),a,m,NO_DATA)
                check(stem+'-missing-arguments',change(arguments=None),a,m,NO_DATA)
                check(stem+'-missing-snapshot',change(snapshot=None),a,m,NO_DATA)
                forged=unpack(stage.snapshot,'snapshot')
                forged['event_history'][0]['artifact_digest']='r6-forged-history'
                check(stem+'-snapshot-unchanged-digest',change(snapshot=seal(forged)),a,m,BLOCKED)
                forged[stem+'_state_digest']=api(stem).state_digest(forged)
                check(stem+'-snapshot-resealed',change(snapshot=seal(forged)),a,m,BLOCKED)
                cd=stem+'_store_commit_digest';rows=[];previous=''
                for n,raw in enumerate(stage.commits):
                    row=unpack(raw,'commit');row['predecessor_commit_digest']=previous
                    if n==0:row['commit_index']=999
                    row[cd]=api(stem).commit_digest(row);previous=row[cd];rows.append(seal(row))
                check(stem+'-resealed-commit-index',change(commits=tuple(rows)),a,m,BLOCKED,
                      reason='commit_identity')
                rows[0]=None
                # A later independent bad record must not disappear behind missing earlier data.
                later=unpack(rows[-1],'later');later['commit_index']=999
                later[cd]=api(stem).commit_digest(later);rows[-1]=seal(later)
                check(stem+'-missing-and-conflicting-commit',change(commits=tuple(rows)),a,m,BLOCKED,
                      reason='commit_identity')
            except Exception as exc:
                failed(stem+'-negative-setup',exc)
        check('missing-plan',q[:3],None,None,NO_DATA,reason='plan_stage_missing')
        check('missing-activation',q,None,m,NO_DATA)
        check('missing-mission',q,a,None,NO_DATA)
        check('missing-mission-event',q,a,replace(m,events=m.events[:-1]),NO_DATA)
        check('missing-mission-store',q,a,replace(m,commits=None),NO_DATA,
              reason='complete_mission_store_evidence_required')
        check('missing-mission-genesis',q,a,replace(m,store_genesis=None),NO_DATA)
        check('extra-mission-event',q,a,replace(m,events=m.events+(m.events[-1],)),BLOCKED)
        try:
            from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import store_commit_digest
            row=unpack(m.commits[-1],'mission_commit')
            row['mission_usage_delta']['completed_cycles']=9
            row['mission_cycle_store_commit_digest']=store_commit_digest(row)
            check('resealed-mission-usage',q,a,replace(m,commits=m.commits[:-1]+(seal(row),)),
                  BLOCKED,reason='mission_store_commit_image')
            bad=unpack(m.artifact,'artifact');bad['next_plan_basis_digest']='substitute'
            check('substituted-replan-artifact',q,a,replace(m,artifact=seal(bad)),BLOCKED)
            bad=unpack(q[2].snapshot,'wa_snapshot');bad['route']='QUARANTINE';bad['pending_replan_activation']=False
            bad['wa_state_digest']=api('wa').state_digest(bad)
            check('resealed-false-quarantine',q[:2]+(replace(q[2],snapshot=seal(bad)),),None,None,BLOCKED)
        except Exception as exc:
            failed('mission-negative-setup',exc)
        if 'appeal' in chains:
            other,oa,om=chains['appeal']
            check('activation-from-other-wa',q,oa,m,BLOCKED)
            check('mission-from-other-replan',q,a,om,BLOCKED,reason='activation_mission_replan_binding')
            check('plan-from-other-wa',q[:3]+other[3:],a,m,BLOCKED)
        else:
            emit(dict(name='cross-receipt-probes',status=NO_DATA,ok=False))
        if 'reject' in chains:
            terminal,_,_=chains['reject']
            check('rejected-wa-activation-injected',terminal,a,None,BLOCKED,reason='terminal_wa_cannot_activate')
            check('rejected-wa-plan-injected',terminal+q[3:],a,m,BLOCKED)
        else:
            emit(dict(name='reject-injection-probes',status=NO_DATA,ok=False))
    else:
        emit(dict(name='negative-probes-unavailable',status=NO_DATA,ok=False))
    positives=[x for x in cases if x.get('expected')==PASS and x.get('ok')]
    transitions=sum(t['checked_steps'] for x in positives for t in x['local_traces'])
    mission_steps=6*sum(bool(x['replan_state_digest']) for x in positives)
    statuses={k:sum(x.get('status')==k for x in cases) for k in (PASS,BLOCKED,NO_DATA,'NATIVE_REJECTED')}
    names={x['name'] for x in cases}
    required={x[0] for x in specs}|{'quarantine-request-rejected','resealed-false-quarantine',
              'activation-from-other-wa','mission-from-other-replan','rejected-wa-activation-injected'}
    ok=(len(names)==len(cases)==54 and required<=names and len(positives)==9
        and transitions==263 and mission_steps==48 and all(x['ok'] for x in cases))
    return {'status':PASS if ok else BLOCKED,'cases':len(cases),'statuses':statuses,
            'positive_upper_transitions':transitions,'positive_mission_transitions':mission_steps,
            'successful_routes':sorted({x['wa_route'] for x in positives}),
            'failed_cases':[x['name'] for x in cases if not x['ok']],
            'scope':'fixed original synthetic stores; first fixed-mission-state cycle only; no external effect, canonical receipt semantics, refinement or authority'}

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--repo',type=Path,required=True)
    p.add_argument('--run-original-fixtures',action='store_true')
    a=p.parse_args()
    if not a.run_original_fixtures:
        print(json.dumps({'status':NO_DATA,'reason':'fixture_execution_not_requested'}));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):
        raise RuntimeError('runtime_loaded_before_pin_verification')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-r6-original-') as tmp:
            root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**EXTRA_BLOBS})
            insist(n==2099,'runtime_blob_count')
            sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            result=exercise(root/'fixtures')
            result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n)
            print(json.dumps(result,ensure_ascii=False,sort_keys=True),flush=True)
            return 0 if result['status']==PASS else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps({'status':NO_DATA,'reason':'pinned_source_or_fixture_unavailable','detail':str(exc)}))
        return 2

if __name__=='__main__':raise SystemExit(main())
