"""R14 original-runtime fixture continuation, no effect or fabricated ActOS.
All data/keys/observation roles are offline synthetic fixtures.
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing,contextmanager
from copy import deepcopy
from dataclasses import replace
from pathlib import Path
from unittest.mock import patch
import argparse,json,sqlite3,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from dependency_guard import install,assert_detached
install()
import durable_core_r16 as dc
import typed_mission_r16 as tm
import review_cycle_r16 as rc
import native_anchor_r16 as na
from fixture_support import historical_policy_probe
from run_native_compat import (KEYS,NOW,PASS,BLOCKED,NO_DATA,require,r10,construct_successor,
    seal,unpack,digest,assessment,build_loop,copy_runtime,ENTRY_BLOBS,R5_BLOBS,R6_BLOBS,R7_BLOBS,R8_BLOBS,
    TREE,PIN,verify_repository,assert_active_imports)

def run(root,repo,profile,sources):
    rows=[];anchors={}
    def emit(name,status,expected,ok,**details):
        x=dict(name=name,status=status,expected=expected,ok=bool(ok),**details)
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def case(name,fn,expected=PASS):
        try:
            status,details=fn();emit(name,status,expected,status==expected,**details)
        except Exception as exc:emit(name,BLOCKED,expected,False,error=str(exc),traceback=traceback.format_exc())
    def reject(fn,types,reason,status=BLOCKED):
        try:fn()
        except types as exc:
            require(reason in str(exc),'wrong_rejection:'+str(exc))
            return status,dict(reason=str(exc))
        raise AssertionError('expected_rejection_missing:'+reason)
    def result(q,status,reason=None):
        require(q['status']==status and not q['execution_permission'] and not q['authority_granted'],'review_result:'+repr(q))
        if reason is not None:require(reason in q['reason'],'review_reason:'+repr(q))
        return dict(result=q)
    def create(name,clock):
        return dc.DurableCore(root/(name+'.sqlite'),KEYS,lambda:clock[0])
    trusted={}
    for loop in sources.values():
        c=unpack(loop.first_cycle.contract,'contract');trusted[c['mission_id']]=na.source_checkpoint(loop)
    issuer=na.NativeIssuer(dc.POLICY_HASH,KEYS['mission'],trusted)
    now=[NOW];db=create('review',now)
    def setup(name,kind,veto,appeal,zero,route):
        def f():
            loop=sources[name];spec=assessment(loop,kind,veto=veto,appeal=appeal)
            prior=r10.construct(loop,spec,root/('prior-'+name))
            a={k:deepcopy(spec[k]) for k in ('scores','weak_dialogue_ids','minimum_override')}
            a['wa_zero_profile']=zero
            if zero:a['weak_dialogue_ids']=[]
            w=construct_successor(loop,spec,seal(prior),a,root/('target-'+name))
            env=issuer.issue(loop,spec,seal(prior),a,seal(w))
            p=unpack(env.body,'anchor');require(p['target']['plan']['route']==route,'anchor_route')
            result(db.native_commit(env),'COMMITTED')
            q=db.review_view(p['mission_id'])
            require(q['native_anchor_current'] and q['active_research_cycle']==q['canonical_mission_cycle']==2,'initial_review_context')
            obstruction=rc.original_obstructions(p,NOW+1)
            anchors[name]=(env,p)
            return PASS,dict(route=route,mission=p['mission_id'],source_checkpoint=p['source']['checkpoint'],
                original_obstructions=obstruction,native_activation_present=p['target']['mission_binding']['native_plan_activation'] is not None)
        case(name+'-native-source',f)
    setup('repair-veto','repair',True,False,True,'REPAIR_PLAN')
    setup('reobserve-veto-appeal','reobserve',True,True,False,'OBSERVATION_PLAN')
    setup('hold-no-activation','hold',False,False,False,'HOLD')
    if len(anchors)!=3:return dict(status=BLOCKED,cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],reason='native_sources_unavailable')
    env,anchor=anchors['repair-veto'];mission=anchor['mission_id']
    oe,oa=anchors['reobserve-veto-appeal'];om=oa['mission_id']
    he,ha=anchors['hold-no-activation'];hm=ha['mission_id']
    saved={}
    def raw_variant(plan,label):
        return seal(dict(plan,fixture_capture_difference=label))
    def prepared(store,mission,kind,choice):
        z=store.review_request(mission);q=z['request'];plan=z['expected_snapshot']
        raw=seal(plan);different=raw_variant(plan,'different-observed-snapshot')
        left,right={'matched':(raw,raw),'divergent':(different,different),
            'conflicted':(raw,different),'unavailable':(None,raw)}[kind]
        t=q['not_before_ms']
        o=rc.capture(dc.POLICY_HASH,KEYS['observation'],'observation',q,left,t)
        v=rc.capture(dc.POLICY_HASH,KEYS['verification'],'verification',q,right,t+1)
        return q,o,v,choice,t+2
    def prepare(store,args):return store.prepare_review(*args)
    def commit(store,clock,e):
        p=unpack(e.body,'review');clock[0]=max(clock[0],p['issued_at_ms']+1)
        q=store.review_commit(e);result(q,'COMMITTED')
        return p
    def next_cycle(name,m,kind,choice,cycle,verdict):
        def f():
            args=prepared(db,m,kind,choice);e=prepare(db,args);p=commit(db,now,e)
            v=db.review_view(m);source=v['native_anchor']
            require(v['active_research_cycle']==cycle and v['canonical_mission_cycle']==2 and not v['native_anchor_current'],'cycle_progress')
            require(v['active_plan']==p['next_plan'] and p['verification']['verdict']==verdict and p['next_plan']['route']==choice,'cycle_verdict')
            require(p['next_plan']['inherited_debts']==source['target']['inherited_debts'] and
                p['next_plan']['inherited_counterevidence']==source['target']['inherited_counterevidence'] and
                p['next_plan']['dissent']['veto_records']==source['target']['current_veto_records'] and
                p['next_plan']['dissent']['appeal_history']==source['target']['current_appeal_history'],'inherited_evidence_loss')
            require(p['next_plan']['spent_native_identifiers']==source['source']['spent'] and
                p['canonical_mission_cycle_advanced'] is False and p['native_act_or_host_receipt_issued'] is False and
                p['original_observe_verify_learn_receipts_issued'] is False and p['next_plan']['activated'] is False and
                p['learning']['original_debts_discharged'] is False,'false_effect_or_debt_discharge')
            saved[name]=(e,p,args)
            return PASS,dict(cycle=cycle,verdict=verdict,combined=p['verification']['combined_observation'],route=choice,
                inherited_debts=p['next_plan']['inherited_debts'],review_debts=p['next_plan']['review_debts'],
                veto_count=len(p['next_plan']['dissent']['veto_records']),appeal_count=len(p['next_plan']['dissent']['appeal_history']),
                review_ref=digest(e.body),native_cycle_unchanged=v['canonical_mission_cycle'])
        case(name,f)
    next_cycle('repair-cycle-2-to-3',mission,'divergent','REPAIR_REVIEW',3,'FAILED')
    next_cycle('conflicted-cycle-3-to-4',mission,'conflicted','REOBSERVE_REVIEW',4,'INDETERMINATE')
    next_cycle('matched-cycle-4-to-5-hold',mission,'matched','HOLD',5,'PASSED')
    def history():
        v=db.review_view(mission)
        a,b,c=[saved[x][1] for x in ('repair-cycle-2-to-3','conflicted-cycle-3-to-4','matched-cycle-4-to-5-hold')]
        require(b['next_plan']['review_debts'][:1]==a['next_plan']['review_debts'] and
            c['next_plan']['review_debts']==b['next_plan']['review_debts'] and len(c['next_plan']['review_debts'])==2,'review_debt_erasure')
        require(len(v['review_history'])==3 and v['active_plan']['route']=='HOLD','history_count')
        return PASS,dict(cycles=[2,3,4,5],review_debts=len(v['active_plan']['review_debts']),canonical_cycle=v['canonical_mission_cycle'])
    case('multicycle-debts-and-history-preserved',history)
    case('unchanged-research-hold-remains-hold',lambda:reject(lambda:prepare(db,prepared(db,mission,'matched','HOLD')),
        (dc.Missing,na.NativeMissing),'hold_requires_new_observation',NO_DATA),NO_DATA)
    next_cycle('new-observation-reopens-cycle-5-to-6',mission,'conflicted','REOBSERVE_REVIEW',6,'INDETERMINATE')
    next_cycle('explicit-unavailability-reobserve-cycle-2-to-3',om,'unavailable','REOBSERVE_REVIEW',3,'INDETERMINATE')
    case('unchanged-native-hold-no-progression',lambda:reject(lambda:prepare(db,prepared(db,hm,'matched','HOLD')),
        (dc.Missing,na.NativeMissing),'hold_requires_new_observation',NO_DATA),NO_DATA)
    next_cycle('native-hold-reopens-on-new-conflicting-observation',hm,'conflicted','REOBSERVE_REVIEW',3,'INDETERMINATE')
    def missing():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        return reject(lambda:db.prepare_review(q,None,v,ch,t),(dc.Missing,na.NativeMissing),'signed_capture_missing',NO_DATA)
    case('missing-signed-observation-is-no-data',missing,NO_DATA)
    def bad_capture():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        return reject(lambda:db.prepare_review(q,replace(o,tag='0'*64),v,ch,t),
            (dc.Conflict,na.NativeConflict),'review_signature:observation')
    case('forged-observation-signature-rejected',bad_capture,BLOCKED)
    def wrong_role():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        return reject(lambda:db.prepare_review(q,o,o,ch,t),(dc.Conflict,na.NativeConflict),'review_signature:verification')
    case('observer-cannot-serve-as-verifier',wrong_role,BLOCKED)
    def wrong_scope():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        other=deepcopy(q);other['lineage']='another-lineage'
        z=rc.capture(dc.POLICY_HASH,KEYS['observation'],'observation',other,
            seal(db.review_request(mission)['expected_snapshot']),q['not_before_ms'])
        return reject(lambda:db.prepare_review(q,z,v,ch,t),(dc.Conflict,na.NativeConflict),'capture_scope_or_content')
    case('capture-from-other-lineage-rejected',wrong_scope,BLOCKED)
    def wrong_time():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        z=rc.capture(dc.POLICY_HASH,KEYS['observation'],'observation',q,
            seal(db.review_request(mission)['expected_snapshot']),q['not_before_ms']-1)
        return reject(lambda:db.prepare_review(q,z,v,ch,t),(dc.Conflict,na.NativeConflict),'capture_time_or_expiry')
    case('capture-before-source-acceptance-rejected',wrong_time,BLOCKED)
    def wrong_choice():
        q,o,v,ch,t=prepared(db,mission,'matched','HOLD')
        return reject(lambda:db.prepare_review(q,o,v,'REPAIR_REVIEW',t),(dc.Conflict,na.NativeConflict),'review_route_incompatible')
    case('evidence-incompatible-route-rejected',wrong_choice,BLOCKED)
    def stale():
        e,p,args=saved['repair-cycle-2-to-3']
        return reject(lambda:prepare(db,args),(dc.Conflict,na.NativeConflict),'review_request_stale')
    case('old-request-cannot-reopen-retired-cycle',stale,BLOCKED)
    def restart():
        d=create('review',now);v=d.review_view(mission);old=d.native_commit(env);result(old,'REPLAYED')
        require(d.review_view(mission)==v and v['active_research_cycle']==6 and len(v['review_history'])==4,'native_replay_reactivated_old_plan')
        e,p,args=saved['repair-cycle-2-to-3'];q=d.review_commit(e);result(q,'REPLAYED')
        require(d.review_view(mission)==v,'review_replay_changed_tip')
        return PASS,dict(active_cycle=v['active_research_cycle'],history=len(v['review_history']),native_anchor_current=False)
    case('restart-and-replay-do-not-reactivate-history',restart)
    def fresh(name):
        clock=[NOW];s=create(name,clock);result(s.native_commit(env),'COMMITTED')
        return s,clock
    def contenders():
        s,clock=fresh('contenders');args=prepared(s,mission,'divergent','REPAIR_REVIEW')
        e=prepare(s,args);other=prepare(s,(*args[:3],'HOLD',args[4]));clock[0]=args[4]+1
        with ThreadPoolExecutor(max_workers=4) as pool:rs=list(pool.map(s.review_commit,[e,other]*4))
        counts={x:sum(y['status']==x for y in rs) for x in ('COMMITTED','REPLAYED','BLOCKED')}
        require(counts=={'COMMITTED':1,'REPLAYED':3,'BLOCKED':4} and len(s.review_view(mission)['review_history'])==1,'review_contention')
        return PASS,dict(counts=counts)
    case('eight-competing-review-successors-consumed-once',contenders)
    def tampered(name,change):
        s,clock=fresh(name);args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args);p=unpack(e.body,'review')
        change(p);b=seal(p);forged=rc.Signed(b,rc.mac(KEYS['mission'],dc.POLICY_HASH,'mission',b));clock[0]=args[4]+1
        return BLOCKED,result(s.review_commit(forged),BLOCKED,'review_exact_cycle_image')
    case('signed-original-debt-erasure-rejected',lambda:tampered('erase-debt',lambda p:p['next_plan'].update(inherited_debts=[])),BLOCKED)
    case('signed-false-effect-receipt-rejected',lambda:tampered('effect',lambda p:p.update(native_act_or_host_receipt_issued=True)),BLOCKED)
    case('signed-cycle-skip-rejected',lambda:tampered('skip',lambda p:p.update(target_cycle=8)),BLOCKED)
    case('signed-dissent-erasure-rejected',lambda:tampered('erase-veto',lambda p:p['next_plan']['dissent'].update(veto_records=[])),BLOCKED)
    def signature():
        s,clock=fresh('signature');args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args);clock[0]=args[4]+1
        return BLOCKED,result(s.review_commit(replace(e,tag='0'*64)),BLOCKED,'review_signature:mission')
    case('forged-cycle-signature-rejected',signature,BLOCKED)
    def revoke():
        s,clock=fresh('revoked');args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args);clock[0]=args[4]+1
        s.revoke_role('verification')
        return BLOCKED,result(s.review_commit(e),BLOCKED,'review_issuer_revoked:verification')
    case('revoked-reviewer-cannot-start-new-cycle',revoke,BLOCKED)
    def expired():
        s,clock=fresh('expired');args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args)
        clock[0]=args[0]['expires_at_ms'];return BLOCKED,result(s.review_commit(e),BLOCKED,'review_not_current')
    case('expired-cycle-rejected',expired,BLOCKED)
    def rollback():
        s,clock=fresh('rollback');args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args);clock[0]=args[4]+1
        @contextmanager
        def interrupted():
            with s._connection() as c:
                c.execute('BEGIN IMMEDIATE')
                yield c
                raise RuntimeError('injected-after-review-insert')
        with patch.object(s,'_tx',interrupted):
            try:s.review_commit(e)
            except RuntimeError as exc:require('injected-after-review-insert' in str(exc),'rollback_exception')
            else:raise AssertionError('rollback_not_injected')
        with s._connection() as c:
            require(c.execute('SELECT count(*) FROM review_commits').fetchone()[0]==c.execute('SELECT count(*) FROM review_attempts').fetchone()[0]==0,'partial_review_commit')
        return PASS,result(s.review_commit(e),'COMMITTED')
    case('review-and-attempt-rollback-together',rollback)
    def stored_tamper():
        s,clock=fresh('stored-tamper');e=prepare(s,prepared(s,mission,'divergent','REPAIR_REVIEW'));commit(s,clock,e)
        with closing(sqlite3.connect(s.path)) as c,c:
            try:c.execute('DELETE FROM review_commits')
            except sqlite3.IntegrityError:pass
            else:raise AssertionError('review_delete_allowed')
            c.execute('DROP TRIGGER no_update_review_commits');c.execute("UPDATE review_commits SET tag='bad'")
        return reject(lambda:s.review_view(mission),dc.IntegrityError,'stored_review_invalid')
    case('review-store-append-only-and-tamper-rejection',stored_tamper,BLOCKED)
    def missing_log():
        s,clock=fresh('missing-log');e=prepare(s,prepared(s,mission,'divergent','REPAIR_REVIEW'));commit(s,clock,e)
        with closing(sqlite3.connect(s.path)) as c,c:
            c.execute('DROP TRIGGER no_delete_review_attempts');c.execute('DELETE FROM review_attempts')
        return reject(lambda:s.review_view(mission),dc.IntegrityError,'review_unlogged_commit')
    case('missing-review-attempt-detected',missing_log,BLOCKED)
    def old_policy():
        s,clock=fresh('old-policy')
        reason=historical_policy_probe(repo,s.path,KEYS,clock[0])
        assert_detached()
        return BLOCKED,dict(reason=reason)
    case('old-native-policy-cannot-open-r14-store',old_policy,BLOCKED)
    def clock_regression():
        s,clock=fresh('clock');e=prepare(s,prepared(s,mission,'divergent','REPAIR_REVIEW'));commit(s,clock,e)
        clock[0]-=1
        return reject(lambda:s.review_commit(e),dc.IntegrityError,'clock_regression')
    case('shared-clock-regression-rejected',clock_regression,BLOCKED)
    def preserved():
        v=db.review_view(mission)
        require(v['native_anchor']==anchor and v['canonical_mission_cycle']==2 and
            v['active_research_cycle']==6 and v['abstract_receipts_issued']==0 and
            v['active_plan']['spent_native_identifiers']==anchor['source']['spent'],'anchor_history_changed')
        return PASS,dict(anchor_ref=v['anchor_ref'],native_cycle=2,research_cycle=6,retirement='HOLD',
            r9_active='r9' in profile['active_suites'])
    case('native-anchor-history-and-reservations-unchanged',preserved)
    def typed_history():
        v=db.mission_view(mission);events=v['events'];state=v['state']
        require(len(events)==26 and state['cycle']==6 and state['original_mission_cycle']==2 and state['phase']=='plan','typed_cycle_history')
        require([x['event']['kind'] for x in events[:6]]==['native_act','native_observe','native_verify','native_learn','native_replan','native_next_plan'],'typed_native_path')
        require([x['event']['kind'] for x in events[6:]]==['review_observe','review_verify','review_learn','review_replan','review_next_plan']*4,'typed_review_path')
        require([x['event']['evidence_type'] for x in events]==[tm.EFFECT]*6+[tm.REVIEW]*20,'typed_evidence_partition')
        require(events[0]['result']['obligations']=={'spent':anchor['source']['spent']} and
            'dissent' not in events[3]['result']['obligations'] and 'dissent' in events[4]['result']['obligations'],'typed_causal_obligations')
        require(state['obligations']['native_debts']==anchor['target']['inherited_debts'] and
            state['obligations']['native_counterevidence']==anchor['target']['inherited_counterevidence'] and
            state['obligations']['spent']==anchor['source']['spent'] and not state['authority_granted'] and not state['execution_permission'],'typed_final_obligations')
        s=v['initial']
        for row in events:
            s=tm.apply(s,row['event']);require(s==row['result'],'typed_event_replay')
        require(s==state and tm.h(s)==v['tip'] and v['source_tip']==db.review_view(mission)['tip'],'typed_view_binding')
        return PASS,dict(typed_transitions=len(events),effect_events=6,review_events=20,active_cycle=state['cycle'],
            original_mission_cycle=state['original_mission_cycle'],initial=v['initial']['bootstrap_history_sha256'],tip=v['tip'])
    case('typed-effect-and-non-effect-common-replan-boundary',typed_history)
    def all_missions():
        detail=[]
        with db._connection() as c:
            stored=c.execute('SELECT count(*) FROM typed_mission_rows').fetchone()[0]
        for name,(ee,aa) in anchors.items():
            v=db.mission_view(aa['mission_id']);s=v['state']
            require(s['obligations']['dissent']['veto_records']==aa['target']['current_veto_records'] and
                s['obligations']['dissent']['appeal_history']==aa['target']['current_appeal_history'],'typed_dissent')
            detail.append(dict(name=name,cycle=s['cycle'],rows=1+len(v['events'])))
        require(stored==sum(x['rows'] for x in detail)==51,'typed_row_count')
        return PASS,dict(missions=detail,stored_rows=stored)
    case('three-native-missions-and-full-dissent-materialized',all_missions)
    def branch_substitute():
        v=db.mission_view(mission);s=v['events'][7]['result'] # review_verify -> learn expected
        a=v['events'][3]['event']['artifact']
        e=tm.make_event(s,'native_learn',v['initial']['anchor_ref'],a,s['last_source_time'],obligations=s['obligations'])
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_branch_substitution')
    case('effect-learning-cannot-substitute-review-learning',branch_substitute,BLOCKED)
    def effect_on_review_plan():
        v=db.mission_view(mission);s=v['events'][5]['result'];a=v['events'][0]['event']['artifact']
        e=tm.make_event(s,'native_act',v['initial']['anchor_ref'],a,s['last_source_time'],obligations=s['obligations'])
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_effect_requires_effect_candidate')
    case('native-effect-cannot-start-restricted-plan',effect_on_review_plan,BLOCKED)
    def review_on_effect_plan():
        v=db.mission_view(mission);s=v['initial'];a=v['events'][6]['event']['artifact']
        e=tm.make_event(s,'review_observe',v['source_tip'],a,s['last_source_time'],obligations=s['obligations'])
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_review_requires_non_effect_plan')
    case('non-effect-evidence-cannot-replace-effect-path',review_on_effect_plan,BLOCKED)
    def basis_swap():
        v=db.mission_view(mission);s=v['events'][9]['result'];a=deepcopy(v['events'][10]['event']['artifact']);a['next_basis']='0'*64
        e=tm.make_event(s,'review_next_plan',v['events'][10]['event']['source_receipt_ref'],a,s['last_source_time'],obligations=v['events'][10]['result']['obligations'])
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_next_plan_basis')
    case('rehashed-wrong-next-plan-basis-rejected',basis_swap,BLOCKED)
    def debt_swap():
        v=db.mission_view(mission);s=v['events'][9]['result'];row=v['events'][10]
        o=deepcopy(row['result']['obligations']);o['native_debts']=[]
        e=tm.make_event(s,'review_next_plan',row['event']['source_receipt_ref'],row['event']['artifact'],s['last_source_time'],obligations=o)
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_native_obligation_changed')
    case('rehashed-native-debt-erasure-rejected',debt_swap,BLOCKED)
    def review_debt_swap():
        v=db.mission_view(mission);s=v['events'][14]['result'];row=v['events'][15]
        o=deepcopy(row['result']['obligations']);o['review_debts']=[]
        e=tm.make_event(s,'review_next_plan',row['event']['source_receipt_ref'],row['event']['artifact'],s['last_source_time'],obligations=o)
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_review_obligation_erased')
    case('rehashed-review-debt-erasure-rejected',review_debt_swap,BLOCKED)
    def rehashed_event_cycle():
        v=db.mission_view(mission);s=v['initial'];e=deepcopy(v['events'][0]['event']);e['target_cycle']=3
        return reject(lambda:tm.apply(s,e),(dc.Conflict,na.NativeConflict),'typed_event_image')
    case('typed-cycle-skip-rejected',rehashed_event_cycle,BLOCKED)
    def typed_restart():
        before=db.mission_view(mission);s=create('review',now)
        require(s.mission_view(mission)==before,'typed_reopen')
        q=s.review_commit(saved['repair-cycle-2-to-3'][0]);result(q,'REPLAYED')
        require(s.mission_view(mission)==before,'typed_replay_appended')
        return PASS,dict(tip=before['tip'],events=len(before['events']))
    case('typed-materialization-restart-and-idempotency',typed_restart)
    def typed_missing():
        s,clock=fresh('typed-missing')
        with closing(sqlite3.connect(s.path)) as c,c:
            try:c.execute('DELETE FROM typed_mission_rows')
            except sqlite3.IntegrityError:pass
            else:raise AssertionError('typed_delete_allowed')
            c.execute('DROP TRIGGER no_delete_typed_mission_rows');c.execute('DELETE FROM typed_mission_rows WHERE seq=6')
        reject(lambda:s.mission_view(mission),dc.IntegrityError,'typed_materialization_missing')
        return reject(lambda:s.native_commit(env),dc.IntegrityError,'typed_materialization_missing')
    case('typed-row-loss-not-silently-reconstructed',typed_missing,BLOCKED)
    def typed_tamper():
        s,clock=fresh('typed-tamper')
        with closing(sqlite3.connect(s.path)) as c,c:
            c.execute('DROP TRIGGER no_update_typed_mission_rows')
            x=c.execute('SELECT body FROM typed_mission_rows WHERE seq=1').fetchone()[0]
            p=unpack(x,'typed_row');p['result']['authority_granted']=True
            c.execute('UPDATE typed_mission_rows SET body=?,ref=? WHERE seq=1',(seal(p),tm.h(p)))
        return reject(lambda:s.review_view(mission),dc.IntegrityError,'typed_materialization_prefix_mismatch')
    case('typed-row-rehash-cannot-change-authority',typed_tamper,BLOCKED)
    def typed_rollback():
        s,clock=fresh('typed-rollback');args=prepared(s,mission,'divergent','REPAIR_REVIEW');e=prepare(s,args);clock[0]=args[4]+1
        original=s._typed_sync
        def fault(c,*,append=False):
            x=original(c,append=append)
            if append:raise RuntimeError('injected-after-typed-materialization')
            return x
        with patch.object(s,'_typed_sync',fault):
            try:s.review_commit(e)
            except RuntimeError as exc:require('injected-after-typed-materialization' in str(exc),'wrong_rollback')
            else:raise AssertionError('typed_rollback_not_injected')
        with s._connection() as c:
            require(c.execute('SELECT count(*) FROM typed_mission_rows').fetchone()[0]==7 and
                c.execute('SELECT count(*) FROM review_commits').fetchone()[0]==0 and c.execute('SELECT count(*) FROM review_attempts').fetchone()[0]==0,'typed_partial_commit')
        q=s.review_commit(e);result(q,'COMMITTED');require(len(s.mission_view(mission)['events'])==11,'typed_retry')
        return PASS,dict(source_review_rows=1,typed_rows=12)
    case('typed-and-source-admission-rollback-atomically',typed_rollback)
    names=[r['name'] for r in rows];ok=len(rows)==47 and len(set(names))==len(names) and all(x['ok'] for x in rows)
    return dict(status=PASS if ok else BLOCKED,cases=len(rows),expected_cases=47,failed_cases=[x['name'] for x in rows if not x['ok']],
        statuses={s:sum(x['status']==s for x in rows) for s in (PASS,BLOCKED,NO_DATA)},
        research_successions=sum(x.get('cycle') is not None and x['ok'] for x in rows),
        original_mission_cycle_advanced=False,original_act_receipts_created=0,
        scope='typed mission successor candidate, exact native effect fixture prefix and non-effect snapshot review; no canonical replacement, real effect, external observation, production trust, debt discharge or live migration')
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');args=p.parse_args()
    if not args.run_original_fixtures:return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    repo=args.repo.resolve();profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='kuuos-r14-original-') as tmp:
        root=Path(tmp);n=copy_runtime(repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        require(n==2099,'runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        fixtures=root/'fixtures';fixtures.mkdir();sources={}
        for name,o,v,l,s in [('repair-veto','DIVERGENT','FAILED','repair','plan_assumption'),
            ('reobserve-veto-appeal','CONFLICTED','INDETERMINATE','reobservation','observation_policy'),
            ('hold-no-activation','MATCHED','PASSED','hold','no_change')]:
            try:sources[name]=build_loop(fixtures/('source-'+name),name,o,v,l,s)[0]
            except Exception as exc:print(json.dumps(dict(source=name,status=BLOCKED,error=str(exc),traceback=traceback.format_exc()),sort_keys=True),flush=True)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r14_no_host')) as forbidden:
            out=run(fixtures,repo,profile,sources);forbidden.assert_not_called()
        assert_active_imports(repo,profile['grave_paths'])
        out.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_paths=len(profile['grave_paths']),grave_active_imports=0,dependency_boundary=assert_detached())
        print(json.dumps(out,sort_keys=True),flush=True)
        return 0 if out['status']==PASS else 1
if __name__=='__main__':raise SystemExit(main())
