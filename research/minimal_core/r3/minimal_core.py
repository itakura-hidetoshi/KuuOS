"""Isolated reference monitor; no KuuOS imports or real host effects.
Trusted issuer/clock and process isolation are assumptions, not established here.
Only receipt references are accepted; issuing receipts is outside the model API.
"""
from dataclasses import dataclass
from hashlib import sha256
import json
from threading import RLock
from typing import Callable

PASS, BLOCKED, NO_DATA = 'RUNTIME_CHECK_PASSED', 'BLOCKED', 'NO_DATA'
ROUTES = {'ENDORSE':'PLAN_CANDIDATE', 'REOBSERVE':'OBSERVATION_PLAN',
          'REPAIR':'REPAIR_PLAN', 'ESCALATE':'HANDOVER_PLAN', 'HOLD':'HOLD',
          'REJECT':'REJECT', 'QUARANTINE':'QUARANTINE'}
ACTIVE = {'ENDORSE', 'REOBSERVE', 'REPAIR', 'ESCALATE', 'HOLD'}
ROLES = {'decision':'decision', 'plural':'plural', 'wa':'wa', 'replan':'mission',
         'plan':'plan', 'capability':'authorization', 'host':'host',
         'observe':'observation', 'verify':'verification', 'learn':'learning'}

def canonical(x):
    return json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(',', ':'), allow_nan=False).encode()

def digest(x):
    return sha256(canonical(x)).hexdigest()

@dataclass(frozen=True)
class Scope:
    mission: str
    context: str
    cycle: int

@dataclass(frozen=True)
class Receipt:
    kind: str
    issuer: str
    scope: Scope
    parent: str
    body: bytes

    @property
    def ref(self):
        return digest([self.kind, self.issuer, self.scope.mission,
                       self.scope.context, self.scope.cycle, self.parent,
                       self.body.decode()])

@dataclass(frozen=True)
class Result:
    status: str
    reason: str
    tip: str
    # This is never execution authorization or truth authority.
    scope: str = 'isolated runtime reference model only'

@dataclass(frozen=True)
class Attempt:
    expected_tip: str
    receipt_ref: str
    observed_tip: str
    status: str
    reason: str

class Missing(Exception): pass
class Conflict(Exception): pass

def req(b, key):
    if key not in b or b[key] is None:
        raise Missing(key)
    return b[key]

def exact(b, key, value):
    v = req(b, key)
    if type(v) is not type(value) or v != value:
        raise Conflict(key)

def nonempty(b, key):
    v = req(b,key)
    if not isinstance(v,str) or not v.strip(): raise Conflict(key)
    return v

def boolean(b,key):
    v=req(b,key)
    if type(v) is not bool: raise Conflict(key)
    return v

def textset(b,key):
    v=req(b,key)
    if not isinstance(v,list) or any(not isinstance(x,str) or not x for x in v) or len(v)!=len(set(v)):
        raise Conflict(key)
    return set(v)

def wa_gate(b):
    # Upstream CONSENSUS_CANDIDATE branch only; other routes handled explicitly.
    for k in ('all_profiled','retained','identity','stakeholders','veto_appeal'):
        if not boolean(b,k): return 'QUARANTINE'
    if boolean(b,'silent_substitution'): return 'QUARANTINE'
    direct={'NEGOTIATE':'REOBSERVE','APPEAL':'REOBSERVE','HANDOVER':'ESCALATE',
            'HOLD':'HOLD','REJECT':'REJECT','QUARANTINE':'QUARANTINE'}
    upstream=nonempty(b,'upstream_route')
    if upstream in direct: return direct[upstream]
    if upstream!='CONSENSUS_CANDIDATE': raise Conflict('upstream_route')
    confirmed=boolean(b,'confirmed')
    suspected=boolean(b,'suspected')
    minority=boolean(b,'minority')
    dissent=boolean(b,'dissent')
    if confirmed or not minority: return 'ESCALATE'
    if suspected or not dissent: return 'REOBSERVE'
    values=[]
    for key in ('wa_lower','weakest_lower','wa_floor','weakest_floor'):
        v=req(b,key)
        if type(v) is not int or not 0<=v<=100: raise Conflict(key)
        values.append(v)
    wa,weak,floor,weak_floor=values
    return 'REPAIR' if wa<floor or weak<weak_floor else 'ENDORSE'

class Core:
    """One mission/context/cycle; same-process atomic CAS. No dispatch API.
    Resolver must be a trusted append-only authenticated store. Clock is trusted.
    New cycles and production durable/atomic host integration are NOT implemented.
    """
    def __init__(self, scope: Scope, resolve: Callable[[str], Receipt | None], clock: Callable[[], int]):
        self.scope=scope; self._resolve=resolve; self._clock=clock
        self._lock=RLock(); self._history=(); self._attempts=(); self._records={}; self._spent=set()
        self._debts=frozenset(); self._counterevidence=frozenset()
        self._tip=digest(['genesis',scope.mission,scope.context,scope.cycle])
    @property
    def tip(self): return self._tip
    @property
    def history(self): return self._history
    @property
    def attempts(self): return self._attempts
    @property
    def debts(self): return self._debts
    @property
    def counterevidence(self): return self._counterevidence
    @property
    def spent(self): return frozenset(self._spent)
    def _get(self, ref):
        r=self._resolve(ref)
        if r is None: raise Missing('receipt_not_in_trusted_store')
        if r.ref!=ref: raise Conflict('receipt_digest')
        if ROLES.get(r.kind)!=r.issuer: raise Conflict('issuer_role')
        if r.scope!=self.scope: raise Conflict('scope')
        b=json.loads(r.body)
        if not isinstance(b,dict) or canonical(b)!=r.body: raise Conflict('noncanonical_body')
        return r,b
    def _body(self,kind):
        try: return self._records[kind][1]
        except KeyError: raise Missing(kind)
    def _ref(self,kind):
        try: return self._records[kind][0]
        except KeyError: raise Missing(kind)
    def _append(self,r,b,debts,counter):
        self._history += (r.ref,)
        self._records[r.kind]=(r.ref,b)
        self._tip=r.ref; self._debts=frozenset(debts); self._counterevidence=frozenset(counter)
    def _report(self, expected_tip, receipt_ref, status, reason):
        self._attempts += (Attempt(expected_tip,receipt_ref,self.tip,status,reason),)
        return Result(status,reason,self.tip)
    def submit(self, expected_tip: str, receipt_ref: str):
        """One atomic transition, including capability reservation before any host call.
        Unknown outcome stays open. Replays do not duplicate admission or reservation.
        No production host dispatch or real authorization is granted here.
        """
        with self._lock:
            try:
                if receipt_ref in self._history:
                    r,_=self._get(receipt_ref)
                    if r.parent!=expected_tip: raise Conflict('replay_parent')
                    return self._report(expected_tip,receipt_ref,PASS,'REPLAYED_NO_EFFECT')
                if expected_tip!=self.tip: raise Conflict('stale_tip')
                r,b=self._get(receipt_ref)
                if r.parent!=self.tip: raise Conflict('parent')
                debts=set(self.debts); counter=set(self.counterevidence); nonce=None
                previous='genesis' if not self.history else next(k for k,(ref,_) in self._records.items() if ref==self.tip)
                expected={'decision':'genesis','plural':'decision','wa':'plural','replan':'wa',
                          'plan':'replan','capability':'plan','host':'capability','observe':'host',
                          'verify':'observe','learn':'verify'}[r.kind]
                if previous!=expected: raise Conflict('phase_or_bypass')
                if 'counterevidence' in b: counter |= textset(b,'counterevidence')
                if r.kind=='decision':
                    selected=nonempty(b,'selected'); options=textset(b,'options')
                    if selected not in options: raise Conflict('selected_not_in_options')
                elif r.kind=='plural':
                    d=self._body('decision'); exact(b,'selected',d['selected'])
                    if textset(b,'options')!=set(d['options']): raise Conflict('option_set')
                    if not textset(b,'retained_options')<=set(d['options']): raise Conflict('retained_options')
                    nonempty(b,'stakeholder_digest'); nonempty(b,'veto_appeal_digest'); nonempty(b,'route')
                elif r.kind=='wa':
                    p=self._body('plural'); exact(b,'selected',p['selected']); exact(b,'upstream_route',p['route'])
                    exact(b,'stakeholder_digest',p['stakeholder_digest']); exact(b,'veto_appeal_digest',p['veto_appeal_digest'])
                    if textset(b,'profiled_options')!=set(p['options']): raise Conflict('profiles')
                    if textset(b,'retained_options')!=set(p['retained_options']): raise Conflict('retained_options')
                    exact(b,'route',wa_gate(b))
                elif r.kind=='replan':
                    if self._body('wa')['route'] not in ACTIVE: raise Conflict('wa_route_not_activatable')
                    exact(b,'wa_ref',self._ref('wa')); exact(b,'phase','replan')
                    exact(b,'future_only',True); exact(b,'memory_overwrite',False); exact(b,'host_license_granted',False)
                elif r.kind=='plan':
                    w=self._body('wa'); exact(b,'wa_ref',self._ref('wa')); exact(b,'route',ROUTES[w['route']])
                    exact(b,'selected',w['selected']); effect=boolean(b,'local_effect')
                    if effect and w['route']!='ENDORSE': raise Conflict('restricted_route_effect')
                    if effect:
                        for k in ('step','operation','input_digest','criterion','projection','host_license'):
                            nonempty(b,k)
                elif r.kind=='capability':
                    p=self._body('plan'); exact(p,'local_effect',True); exact(b,'plan_ref',self._ref('plan'))
                    for k in ('step','operation','input_digest','criterion','projection','host_license'): exact(b,k,p[k])
                    exact(b,'single_use',True); exact(b,'license_valid',True); exact(b,'approval_valid',True)
                    nonce=nonempty(b,'nonce'); nonempty(b,'invocation')
                    if nonce in self._spent: raise Conflict('capability_already_spent')
                    now=self._clock(); issued=req(b,'issued_at'); expires=req(b,'expires_at')
                    if any(type(v) is not int for v in (issued,expires,now)) or not 0<=issued<=now<expires: raise Conflict('authorization_time')
                    debts|={'effect_resolution','observation','verification'}
                elif r.kind=='host':
                    cap=self._body('capability'); exact(b,'capability_ref',self._ref('capability'))
                    for k in ('invocation','operation','input_digest','criterion'): exact(b,k,cap[k])
                    outcome=nonempty(b,'outcome')
                    if outcome=='UNKNOWN': raise Missing('effect_outcome_unknown')
                    if outcome!='EFFECT_RECORDED': raise Conflict('not_recorded_effect_outside_model')
                    nonempty(b,'effect_digest'); debts.remove('effect_resolution')
                elif r.kind=='observe':
                    h=self._body('host'); exact(b,'host_ref',self._ref('host'))
                    for k in ('invocation','effect_digest','criterion'): exact(b,k,h[k])
                    nonempty(b,'evidence_digest'); nonempty(b,'quality_digest'); nonempty(b,'collector')
                    verdict=nonempty(b,'verdict')
                    if verdict in ('MATCHED','DIVERGENT'): debts.discard('observation')
                    elif verdict not in ('INCONCLUSIVE','CONFLICTED'): raise Conflict('observation_verdict')
                elif r.kind=='verify':
                    o=self._body('observe'); exact(b,'observe_ref',self._ref('observe'))
                    exact(b,'criterion',o['criterion']); exact(b,'evidence_digest',o['evidence_digest'])
                    for k in ('challenge_digest','corroboration_digest','adjudication_digest','assessor'): nonempty(b,k)
                    independent=boolean(b,'independent'); sufficient=boolean(b,'sufficient')
                    intact=boolean(b,'provenance_intact'); reproducible=boolean(b,'reproducible'); covered=boolean(b,'criterion_covered')
                    conflict=boolean(b,'unresolved_conflict'); satisfied=boolean(b,'criterion_satisfied'); falsifier=boolean(b,'falsifier')
                    admissible=(independent and b['assessor']!=o['collector'] and sufficient and intact and reproducible and covered and not conflict and 'observation' not in debts)
                    expected_verdict=('INDETERMINATE' if not admissible else
                                      'PASSED' if o['verdict']=='MATCHED' and satisfied and not falsifier else 'FAILED')
                    exact(b,'verdict',expected_verdict)
                    if admissible: debts.discard('verification')
                    else: debts.add('observation')
                    if expected_verdict=='FAILED': debts.add('correction')
                    debts.add('learning')
                elif r.kind=='learn':
                    v=self._body('verify'); exact(b,'verify_ref',self._ref('verify'))
                    kinds={'PASSED':{'reinforcement','hold'},'FAILED':{'repair','hold'},'INDETERMINATE':{'reobservation','hold'}}
                    kind=nonempty(b,'learning_kind')
                    if kind not in kinds[v['verdict']]: raise Conflict('learning_kind')
                    for k,x in {'future_only':True,'active_now':False,'memory_overwrite':False,'scope_widening':False,'invariant_removal':False,'current_cycle_mutation':False,'past_record_mutation':False}.items(): exact(b,k,x)
                    for k in ('applicability','reversal','expiration','delta_digest'): nonempty(b,k)
                    debts.discard('learning'); debts.add('replan')
                # Commit only after every check; no side effects from failure paths.
                if nonce is not None: self._spent.add(nonce)
                self._append(r,b,debts,counter)
                return self._report(expected_tip,receipt_ref,PASS,'RESERVED_NO_DISPATCH' if nonce else 'APPLIED')
            except Missing as e: return self._report(expected_tip,receipt_ref,NO_DATA,str(e))
            except (Conflict,ValueError,TypeError,KeyError,UnicodeError) as e: return self._report(expected_tip,receipt_ref,BLOCKED,str(e))
