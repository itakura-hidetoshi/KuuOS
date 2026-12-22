import itertools,json,collections,sys
from runtime import kuuos_runtime_middle_way_action_lifting_v7_12 as rt
from check_kuuos_runtime_middle_way_action_lifting_v7_12 import action,auth,plan,source_packet
codes=[rt.EXECUTE_EXACT,rt.EXECUTE_TRANSFERRED,rt.EXECUTE_WORLD_INDEPENDENT,rt.READY_NOT_REQUESTED,rt.BOUNDED_PROBE,rt.ADVISORY_CANDIDATE,rt.EXPLICIT_PROHIBITION,rt.REVIEW_REQUIRED,rt.EVIDENCE_REQUIRED,rt.AUTHORITY_RENEWAL_REQUIRED,rt.FRESH_AUTHORITY_REQUIRED,rt.WORLD_RESOLUTION_REQUIRED,rt.REPLAN_REQUIRED]
names="exactWorld transferred independent eligible probe advisory prohibit review evidence renew fresh reconcile replan".split()
print("import KUOS.Architecture.TwoTruthsReobservationV4")
print("open KUOS.Architecture.TwoTruthsReobservationV4 KUOS.Architecture.TwoTruthsReobservationV3")
print("def code : Route → Nat")
for i,k in enumerate(names):print("  | ."+k+" => "+str(i))
print("def runAction (x : Subject) (a : Request) (g : Grant) : Nat × Bool × Bool × Bool × Bool :=")
print("  (code (selectRoute x a g), authorized x a g, usable (binding x a), candidate (selectRoute x a g), (assessment x a g).2)")
worlds=[('observed','','contextual','none',False,''),('observed','B','contextual','certified',False,'w'),('observed','B','contextual','certified',False,''),('observed','B','strong','action_invariant',True,''),('held','B','contextual','none',True,''),('held','','strong','none',True,''),('unavailable','','none','none',False,'')]
def fmt(ctor,*xs):return '('+ctor+'.mk '+' '.join(json.dumps(x) for x in xs)+')'
counts=collections.Counter()
for idx,(spec,direct,kind,condition) in enumerate(itertools.product(worlds,[True,False],['wild','local','stale','absent','held','expired','revoked','action','lease','auth','noprobe','independent'],['normal','ban','review','missing','risk','probeRisk'])):
    state,target,dep,mode,inv,wit=spec
    grant=auth(state=kind if kind in rt.AUTHORITY_STATES else 'valid',fresh=kind!='stale',worlds=['A'] if kind=='local' else ['WORLD_INDEPENDENT'] if kind=='independent' else ['*'],action_classes=['other'] if kind=='action' else ['local_action'],probe=kind!='noprobe')
    if kind=='lease':grant['capability_lease_digest']=''
    if kind=='auth':grant['authorization_digest']=''
    raw=action('test','s',target_world=target,direct=direct,world_dependence=dep,invariant_across_worlds=inv,transfer_mode=mode,transfer_witness=wit,risk={'risk':0.8,'probeRisk':0.35}.get(condition,0.20),human_review=condition=='review',prohibited=condition=='ban',authority=grant)
    if condition=='missing':raw['available_evidence_digests']=[]
    basis=['paramartha_equivalence_available','paramartha_equivalence_held','paramartha_equivalence_obstructed'][(idx//6)%3]
    subjects={'s':dict(paramartha_state=basis,samvrti_state=state,samvrti_world_id='A')}
    errors=[]
    res=rt._assess_action(raw,index=0,subjects=subjects,thresholds=plan(source_packet()),blockers=errors)
    assert not errors,errors
    x=fmt('Subject','s',basis,'K','A',state,'sig' if state=='observed' else '')
    a=fmt('Request','local_action',target,dep,mode,wit,inv,direct,condition=='ban',condition=='review',condition!='missing',res['execution_fit'],res['bounded_probe_fit'])
    g=fmt('Grant',grant['state'],grant['fresh'],grant['authorization_digest'],grant['capability_lease_digest'],grant['authorized_action_classes'],grant['authorized_world_ids'],grant['probe_authorized'])
    counts[res['action_route']]+=1
    expected=[codes.index(res['action_route'])]+[res[k] for k in ['authority_valid_for_action_and_world','world_usable_for_requested_action','execution_candidate','assessment_executes_action']]
    print('#guard runAction',x,a,g,'== ('+', '.join(map(json.dumps,expected))+')')
assert set(counts)==set(codes)
print(counts,file=sys.stderr)
