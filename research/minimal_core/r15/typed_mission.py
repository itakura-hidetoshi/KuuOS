"""R15 candidate typed Mission Cycle successor, not canonical runtime v0.21.

The original native fixture cycle and the R14 non-effect review cycle have
different evidence constructors. A common replan/next-plan boundary retains
the constructor tag, source history and outstanding obligations. Typed rows
are a deterministic append-only materialization of authenticated accepted
source receipts, committed in the SAME SQLite transaction, never a second
admission or an execution license.
"""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.append(str(ROOT/'r14'))
import review_cycle as rc
import native_anchor as na
from native_anchor import seal,unpack,digest,require,Conflict,Missing,NativeConflict,NativeMissing

VERSION='r15_typed_mission_candidate_v1'
EFFECT='EFFECT_GROUNDED_FIXTURE'
REVIEW='NON_EFFECT_SNAPSHOT_REVIEW'
# Exact phase and evidence-kind map. The branch joins only at LEARN -> REPLAN.
RULES={
 'native_act':('plan','act',EFFECT),
 'native_observe':('act','observe',EFFECT),
 'native_verify':('observe','verify',EFFECT),
 'native_learn':('verify','learn',EFFECT),
 'review_observe':('plan','observe',REVIEW),
 'review_verify':('observe','verify',REVIEW),
 'review_learn':('verify','learn',REVIEW),
 'native_replan':('learn','replan',EFFECT),
 'review_replan':('learn','replan',REVIEW),
 'native_next_plan':('replan','plan',EFFECT),
 'review_next_plan':('replan','plan',REVIEW),
}
def h(x):return digest(seal(x))
def hex64(x):return type(x) is str and len(x)==64 and all(z in '0123456789abcdef' for z in x)

def genesis(anchor,ref,plan,plan_event,bootstrap):
    c=anchor['source']['scope'][2]
    require(c==1 and plan['route']=='PLAN_CANDIDATE','typed_native_initial_plan')
    require(plan_event['to_phase']=='plan' and plan_event['cycle_index']==c and
            plan_event['artifact_digest']==plan['plan_state_digest'],'typed_native_initial_event')
    return dict(version=VERSION,mission=anchor['mission_id'],lineage=anchor['lineage_id'],
        contract_digest=anchor['contract_digest'],anchor_ref=ref,cycle=c,phase='plan',
        branch=None,event_index=0,previous_event=None,plan_sha256=h(plan),plan_route=plan['route'],
        plan_kind='ORIGINAL_EFFECT_CANDIDATE',last_learning=None,replan_basis=None,
        obligations=None,bootstrap_history_sha256=h(bootstrap),last_source_time=plan_event['issued_at_ms'],
        original_mission_cycle=1,execution_permission=False,authority_granted=False)

def make_event(s,kind,source_ref,artifact,at_ms,*,obligations=None):
    require(kind in RULES,'typed_event_kind')
    before,after,branch=RULES[kind]
    require(type(artifact) is dict and hex64(source_ref),'typed_source_reference')
    return dict(version=VERSION,mission=s['mission'],lineage=s['lineage'],contract_digest=s['contract_digest'],
        anchor_ref=s['anchor_ref'],event_index=s['event_index']+1,source_state_sha256=h(s),
        predecessor_event=s['previous_event'],source_cycle=s['cycle'],
        target_cycle=s['cycle']+(1 if after=='plan' else 0),from_phase=before,to_phase=after,
        kind=kind,evidence_type=branch,source_receipt_ref=source_ref,artifact=artifact,
        artifact_sha256=h(artifact),obligations=obligations,source_time_ms=at_ms,
        execution_permission=False,authority_granted=False)

def apply(s,e):
    """Pure candidate transition relation; authentic source reconstruction is
    an additional REQUIRED gate in TypedLedger, not supplied by this function."""
    require(type(s) is dict and s['version']==VERSION and type(e) is dict,'typed_state_or_event')
    require(e['kind'] in RULES,'typed_event_kind')
    before,after,branch=RULES[e['kind']];kind=e['kind'];a=e['artifact']
    expected=make_event(s,kind,e['source_receipt_ref'],a,e['source_time_ms'],obligations=e['obligations'])
    require(seal(expected)==seal(e),'typed_event_image')
    require(s['phase']==before,'typed_phase_order')
    require(type(e['source_time_ms']) is int and e['source_time_ms']>=s['last_source_time'],'typed_time_order')
    if before=='plan':
        if branch==EFFECT:
            require(s['plan_kind']=='ORIGINAL_EFFECT_CANDIDATE' and s['plan_route']=='PLAN_CANDIDATE','typed_effect_requires_effect_candidate')
        else:
            require(s['plan_kind'] in ('ORIGINAL_RESTRICTED_PLAN','RESEARCH_REVIEW_PLAN') and
                s['plan_route'] in ('REPAIR_PLAN','OBSERVATION_PLAN','REPAIR_REVIEW','REOBSERVE_REVIEW','HOLD'),
                'typed_review_requires_non_effect_plan')
    else:require(s['branch']==branch,'typed_branch_substitution')
    if kind=='native_act':
        require(a['type']=='original_act_snapshot' and a['state']['route']=='EFFECT_RECORDED' and
            a['state']['effect_recorded'] is True and a['state']['host_receipt_digest']==a['event']['artifact_digest'],
            'typed_native_act_evidence')
    elif kind=='native_observe':
        require(a['type']=='original_observe_snapshot' and a['state']['observe_state_digest']==a['event']['artifact_digest'],'typed_native_observe_evidence')
    elif kind=='native_verify':
        require(a['type']=='original_verify_snapshot' and a['state']['verification_evidence_digest']==a['event']['artifact_digest'],'typed_native_verify_evidence')
    elif kind=='native_learn':
        require(a['type']=='original_learn_snapshot' and a['state']['learning_delta_digest']==a['event']['artifact_digest'] and
            a['event']['metadata']['future_only'] is True and a['event']['metadata']['memory_overwrite'] is False,'typed_native_learn_evidence')
    elif kind=='review_observe':
        require(a['type']=='r14_observation' and a['receipt']['effect_grounded'] is False and
            a['receipt']['original_obligations_discharged'] is False,'typed_review_observation_evidence')
    elif kind=='review_verify':
        require(a['type']=='r14_verification' and a['receipt']['scope']=='exact_snapshot_bytes_only' and
            a['receipt']['external_independence_proved'] is False and a['receipt']['truth_authority'] is False,'typed_review_verification_evidence')
    elif kind=='review_learn':
        require(a['type']=='r14_learning' and a['receipt']['future_only'] is True and
            a['receipt']['active_from_cycle']==s['cycle']+1 and a['receipt']['memory_overwrite'] is False and
            a['receipt']['original_debts_discharged'] is False and a['receipt']['review_debts_discharged'] is False,
            'typed_review_learning_evidence')
    elif after=='replan':
        require(s['last_learning'] is not None and s['last_learning']['evidence_type']==branch and
            a['type']==('original_replan_binding' if branch==EFFECT else 'r14_replan_binding') and
            a['learning_artifact_sha256']==s['last_learning']['artifact_sha256'] and
            hex64(a['next_basis']) and a['active_from_cycle']==s['cycle']+1,'typed_replan_learning_link')
    elif after=='plan':
        require(a['type']==('original_restricted_plan' if branch==EFFECT else 'r14_review_plan') and
            a['next_basis']==s['replan_basis'] and a['cycle']==s['cycle']+1,'typed_next_plan_basis')
        require(all(x['effectful'] is False and x['step_class']!='act_candidate' for x in a['plan']['steps']),'typed_next_plan_effect')
        require(a['plan']['route'] in (('REPAIR_PLAN','OBSERVATION_PLAN','HOLD') if branch==EFFECT else
            ('REPAIR_REVIEW','REOBSERVE_REVIEW','HOLD')),'typed_next_plan_route')
    old=s['obligations'];new=e['obligations']
    if kind=='native_act':
        require(old is None and type(new) is dict and set(new)=={'spent'} and
            new['spent']['host_receipt_digest']==a['state']['host_receipt_digest'] and
            new['spent']['authorization_digest']==a['state']['step_authorization_digest'] and
            new['spent']['invocation_digest']==a['state']['host_invocation_digest'],'typed_initial_spent')
    elif kind=='native_learn':
        require(type(old) is dict and set(old)=={'spent'} and type(new) is dict and
            set(new)=={'spent','native_debts','native_counterevidence','review_debts','review_counterevidence'} and
            old['spent']==new['spent'] and new['review_debts']==[] and new['review_counterevidence']==[],
            'typed_learning_obligations')
    elif kind=='native_replan':
        require(type(old) is dict and type(new) is dict and set(new)==set(old)|{'dissent'} and
            all(new[k]==v for k,v in old.items()),'typed_replan_dissent_provenance')
    elif after=='plan' and branch==REVIEW:
        require(type(old) is dict and type(new) is dict,'typed_review_obligations')
        for key in ('native_debts','native_counterevidence','dissent','spent'):
            require(seal(old[key])==seal(new[key]),'typed_native_obligation_changed:'+key)
        for key in ('review_debts','review_counterevidence'):
            require(new[key][:len(old[key])]==old[key],'typed_review_obligation_erased:'+key)
    else:
        require(seal(old)==seal(new),'typed_obligation_changed_outside_boundary')
    z=deepcopy(s);z.update(event_index=e['event_index'],previous_event=h(e),cycle=e['target_cycle'],
        phase=after,last_source_time=e['source_time_ms'],branch=None if after=='plan' else branch,obligations=deepcopy(new))
    if after=='learn':z['last_learning']=dict(evidence_type=branch,artifact_sha256=e['artifact_sha256'])
    if after=='replan':z['replan_basis']=a['next_basis']
    if after=='plan':
        z.update(plan_sha256=h(a['plan']),plan_route=a['plan']['route'],
            plan_kind='ORIGINAL_RESTRICTED_PLAN' if branch==EFFECT else 'RESEARCH_REVIEW_PLAN',
            last_learning=None,replan_basis=None)
        if branch==EFFECT:z['original_mission_cycle']=e['target_cycle']
    return z

def anchor_obligations(anchor):
    t=anchor['target']
    return dict(native_debts=deepcopy(t['inherited_debts']),native_counterevidence=deepcopy(t['inherited_counterevidence']),
        dissent=dict(transport_sha256=h(t['transport']),prior_dissent=deepcopy(t['prior_dissent']),
            veto_records=deepcopy(t['current_veto_records']),appeal_history=deepcopy(t['current_appeal_history']),
            minority_digests=deepcopy(t['minority_digests']),dissent_digests=deepcopy(t['dissent_digests'])),
        spent=deepcopy(anchor['source']['spent']),review_debts=[],review_counterevidence=[])

def native_trace(anchor,ref):
    """Source is the already verified R13 envelope, not an arbitrary event list.
    Cycle 0 is retained as opaque bootstrap provenance, not claimed as a
    separately effect-certified cycle. Cycle 1 is the fully replayed fixture."""
    require(anchor['version']=='r13_native_anchor_v1' and hex64(ref),'typed_anchor')
    loop=na.unwire(anchor['archive']['loop'])
    g=unpack(na.hexbytes(anchor['archive']['successor_raw']),'typed_successor')['generation']
    rows=g['mission_commits'];require(len(rows)==13,'typed_native_row_count')
    require([x['event']['to_phase'] for x in rows[6:]]==['plan','act','observe','verify','learn','replan','plan'],'typed_native_suffix')
    require(rows[10]['result_state_digest']==anchor['source']['state_digest'] and
        rows[12]['result_state_digest']==anchor['target']['mission_binding']['mission_plan_state_digest'],'typed_native_anchor_boundary')
    require([x['event_digest'] for x in rows[:11]]==anchor['source']['mission_event_digests'],'typed_native_history_identity')
    require(h(rows[:11])==anchor['source']['mission_history_sha256'],'typed_native_history_bytes')
    old_plan=unpack(loop.upper[-1].snapshot,'typed_initial_plan')
    s=genesis(anchor,ref,old_plan,rows[6]['event'],rows[:6]);initial=deepcopy(s);events=[]
    states=[unpack(loop.act.snapshot,'typed_act')]+[unpack(x.snapshot,'typed_lower') for x in loop.lower]
    obligations=anchor_obligations(anchor)
    learned={k:deepcopy(v) for k,v in obligations.items() if k!='dissent'}
    def append(kind,a,ts,new=None):
        nonlocal s
        e=make_event(s,kind,ref,a,ts,obligations=s['obligations'] if new is None else new)
        s=apply(s,e);events.append(dict(event=e,result=s))
    for row,stage,kind in zip(rows[7:11],states,('act','observe','verify','learn'),strict=True):
        e=row['event'];a=dict(type='original_'+kind+'_snapshot',state=stage,event=e,store_commit_digest=row['mission_cycle_store_commit_digest'])
        carried={'spent':deepcopy(obligations['spent'])} if kind=='act' else learned if kind=='learn' else None
        append('native_'+kind,a,e['issued_at_ms'],carried)
    b=anchor['target']['mission_binding'];p=anchor['target']['plan']
    require(b['committed_replan_basis']==rows[11]['event']['artifact_digest']==rows[12]['event']['artifact_digest'],'typed_native_basis')
    append('native_replan',dict(type='original_replan_binding',learning_artifact_sha256=s['last_learning']['artifact_sha256'],
        next_basis=b['committed_replan_basis'],active_from_cycle=2,phase_receipt=g['phase_receipt'],
        compiler_receipt=anchor['target']['compiler_receipt'],event=rows[11]['event']),rows[11]['event']['issued_at_ms'],obligations)
    append('native_next_plan',dict(type='original_restricted_plan',cycle=2,next_basis=b['committed_replan_basis'],
        plan=p,mission_binding=b,event=rows[12]['event']),max(rows[12]['event']['issued_at_ms'],p['updated_at_ms']))
    return initial,events,s

def review_extension(s,p,ref):
    require(p['version']=='r14_non_effect_cycle_receipt_v1' and p['anchor_ref']==s['anchor_ref'] and
        p['mission']==s['mission'] and p['lineage']==s['lineage'] and p['source_cycle']==s['cycle'] and
        p['target_cycle']==s['cycle']+1 and p['request']['expected_snapshot_sha256']==s['plan_sha256'],'typed_review_source')
    require(p['canonical_mission_cycle_advanced'] is False and p['native_act_or_host_receipt_issued'] is False and
        p['original_observe_verify_learn_receipts_issued'] is False and p['execution_permission'] is False,'typed_review_false_native_claim')
    o=deepcopy(s['obligations']);plan=p['next_plan'];events=[]
    require(plan['inherited_debts']==o['native_debts'] and plan['inherited_counterevidence']==o['native_counterevidence'] and
        plan['dissent']==o['dissent'] and plan['spent_native_identifiers']==o['spent'],'typed_review_inherited_image')
    o.update(review_debts=deepcopy(plan['review_debts']),review_counterevidence=deepcopy(plan['review_counterevidence']))
    def append(kind,a,new=None):
        nonlocal s
        e=make_event(s,kind,ref,a,p['issued_at_ms'],obligations=s['obligations'] if new is None else new)
        s=apply(s,e);events.append(dict(event=e,result=s))
    for kind in ('observation','verification','learning'):
        stem={'observation':'observe','verification':'verify','learning':'learn'}[kind]
        append('review_'+stem,dict(type='r14_'+kind,receipt=p[kind]))
    basis=plan['review_plan_basis_sha256']
    append('review_replan',dict(type='r14_replan_binding',learning_artifact_sha256=s['last_learning']['artifact_sha256'],
        next_basis=basis,active_from_cycle=p['target_cycle'],receipt=p['replan']))
    append('review_next_plan',dict(type='r14_review_plan',cycle=p['target_cycle'],next_basis=basis,plan=plan),o)
    return events,s

SCHEMA="""
CREATE TABLE IF NOT EXISTS typed_mission_rows(
 mission TEXT NOT NULL REFERENCES native_commits(mission), seq INTEGER NOT NULL,
 ref TEXT UNIQUE NOT NULL, body BLOB NOT NULL, PRIMARY KEY(mission,seq));
"""

class TypedLedger(rc.ReviewLedger):
    """The materialization must match verified original source rows exactly.
    No source-less typed commit method exists. New rows and original source
    acceptance share one writer transaction; missing old rows fail closed."""
    def _typed_expected(self,c):
        # Retain all original R13/R14 admission/recovery checks, including logs.
        anchors,_=super()._native_checked(c)
        traces={}
        for row in anchors.values():
            anchor=na.authenticate(na.NativeEnvelope(row['body'],row['tag']),self._keys['mission'],self._native_policy)
            initial,steps,s=native_trace(anchor,row['ref'])
            last_ref=row['ref']
            for q in c.execute('SELECT ref,body,tag FROM review_commits WHERE mission=? ORDER BY source_cycle',(row['mission'],)):
                p=rc.checked(rc.Signed(q['body'],q['tag']),self._keys['mission'],self._native_policy,'mission')
                require(p['parent_ref']==last_ref,'typed_review_parent')
                more,s=review_extension(s,p,q['ref']);steps.extend(more);last_ref=q['ref']
            traces[row['mission']]=dict(initial=initial,steps=steps,final=s,source_tip=last_ref)
        return traces

    @staticmethod
    def _typed_rows(traces):
        rows={}
        for m,t in traces.items():
            # Include genesis as an explicit historical anchor row.
            bodies=[dict(initial=t['initial'])]+t['steps']
            rows[m]=[(i,h(x),seal(x)) for i,x in enumerate(bodies)]
        return rows

    def _typed_sync(self,c,*,append=False):
        try:
            traces=self._typed_expected(c);expected=self._typed_rows(traces);actual={}
            for row in c.execute('SELECT mission,seq,ref,body FROM typed_mission_rows ORDER BY mission,seq'):
                actual.setdefault(row['mission'],[]).append((row['seq'],row['ref'],row['body']))
            require(set(actual)<=set(expected),'typed_orphan_rows')
            for m,rows in expected.items():
                previous=actual.get(m,[])
                require(previous==rows[:len(previous)],'typed_materialization_prefix_mismatch')
                if not append:require(previous==rows,'typed_materialization_missing')
                else:
                    c.executemany('INSERT INTO typed_mission_rows VALUES(?,?,?,?)',[(m,*x) for x in rows[len(previous):]])
            return traces
        except (Conflict,Missing,NativeConflict,NativeMissing,KeyError,TypeError,ValueError,AttributeError) as exc:
            raise self._native_integrity('typed_mission_integrity:'+str(exc)) from exc

    def mission_view(self,mission):
        with self._connection() as c:
            c.execute('BEGIN')
            # Full original replay for this mission, not just signed digests.
            anchor,*_=super()._review_context(c,mission)
            traces=self._typed_sync(c)
            if mission not in traces:raise Missing('typed_mission_missing')
            t=traces[mission];s=t['final']
            return dict(version=VERSION,mission=mission,initial=t['initial'],events=t['steps'],state=s,
                tip=h(s),source_tip=t['source_tip'],native_anchor_sha256=h(anchor),
                canonical_runtime_replaced=False,execution_permission=False,authority_granted=False)

    def review_view(self,mission):
        # The parent views must not expose a valid-looking plan if this
        # generation's own materialization was corrupted. Same read snapshot.
        with self._connection() as c:
            c.execute('BEGIN');context=self._review_context(c,mission)
            anchor,ref,prior,prior_ref,at=context
            traces=self._typed_sync(c)
            q,plan=rc.request_for(*context)
            t=traces[mission]
            require(t['final']['cycle']==q['source_cycle'] and t['final']['plan_sha256']==h(plan) and
                t['source_tip']==q['parent_ref'],'typed_view_source')
            history=[r[0] for r in c.execute('SELECT ref FROM review_commits WHERE mission=? ORDER BY source_cycle',(mission,))]
            return dict(mission=mission,anchor_ref=ref,native_anchor=anchor,native_anchor_current=prior is None,
                active_research_cycle=q['source_cycle'],active_plan=plan,tip=q['parent_ref'],review_history=history,last_review=prior,
                canonical_mission_cycle=anchor['target']['scope'][2],abstract_receipts_issued=0,
                execution_permission=False,authority_granted=False)
