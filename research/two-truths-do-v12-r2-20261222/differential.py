import itertools,json,collections,sys
from runtime import kuuos_runtime_middle_way_action_lifting_v7_12 as rt
from check_kuuos_runtime_middle_way_action_lifting_v7_12 import action,auth,plan,source_packet
codes=[rt.EXECUTE_EXACT,rt.EXECUTE_TRANSFERRED,rt.EXECUTE_WORLD_INDEPENDENT,rt.READY_NOT_REQUESTED,rt.BOUNDED_PROBE,rt.ADVISORY_CANDIDATE,rt.EXPLICIT_PROHIBITION,rt.REVIEW_REQUIRED,rt.EVIDENCE_REQUIRED,rt.AUTHORITY_RENEWAL_REQUIRED,rt.FRESH_AUTHORITY_REQUIRED,rt.WORLD_RESOLUTION_REQUIRED,rt.REPLAN_REQUIRED]
names="exactWorld transferred independent eligible probe advisory prohibit review evidence renew fresh reconcile replan".split()
print("import KUOS.Architecture.TwoTruthsReobservationV12")
print("open KUOS.Architecture.TwoTruthsReobservationV5 KUOS.Architecture.TwoTruthsReobservationV4 KUOS.Architecture.TwoTruthsReobservationV3")
print("def code : Route → Nat")
for i,k in enumerate(names):print("  | ."+k+" => "+str(i))
print("def runAction (x : Subject) (a : Request) (g : Grant) : Nat × Bool × Bool × Bool × Bool × Bool × Bool :=")
print("  (code (selectRoute x a g), authorized x a g, usable (binding x a), candidate (selectRoute x a g), (assessment x a g).2, probeEligible x a g, executionEligible x a g)")
worlds=[('observed','','contextual','none',False,''),('observed','B','contextual','certified',False,'w'),('observed','B','contextual','certified',False,''),('observed','B','strong','action_invariant',True,''),('held','B','contextual','none',True,''),('held','','strong','none',True,''),('unavailable','','none','none',False,'')]
def fmt(ctor,*xs):return '('+ctor+'.mk '+' '.join(json.dumps(x) for x in xs)+')'
counts=collections.Counter()
for idx,(spec,direct,kind,condition,basis) in enumerate(itertools.product(worlds,[True,False],['wild','local','stale','absent','held','expired','revoked','action','lease','auth','noprobe','independent'],['normal','ban','review','missing','risk','probeRisk'],["paramartha_equivalence_available","paramartha_equivalence_held","paramartha_equivalence_obstructed"])):
    state,target,dep,mode,inv,wit=spec
    grant=auth(state=kind if kind in rt.AUTHORITY_STATES else 'valid',fresh=kind!='stale',worlds=['A'] if kind=='local' else ['WORLD_INDEPENDENT'] if kind=='independent' else ['*'],action_classes=['other'] if kind=='action' else ['local_action'],probe=kind!='noprobe')
    if kind=='lease':grant['capability_lease_digest']=''
    if kind=='auth':grant['authorization_digest']=''
    raw=action('test','s',target_world=target,direct=direct,world_dependence=dep,invariant_across_worlds=inv,transfer_mode=mode,transfer_witness=wit,risk={'risk':0.8,'probeRisk':0.35}.get(condition,0.20),human_review=condition=='review',prohibited=condition=='ban',authority=grant)
    if condition=='missing':raw['available_evidence_digests']=[]
    subjects={'s':dict(paramartha_state=basis,samvrti_state=state,samvrti_world_id='A')}
    errors=[]
    res=rt._assess_action(raw,index=0,subjects=subjects,thresholds=plan(source_packet()),blockers=errors)
    assert not errors,errors
    x=fmt('Subject','s',basis,'K','A',state,'sig' if state=='observed' else '')
    a=fmt('Request','local_action',target,dep,mode,wit,inv,direct,condition=='ban',condition=='review',condition!='missing',res['execution_fit'],res['bounded_probe_fit'])
    g=fmt('Grant',grant['state'],grant['fresh'],grant['authorization_digest'],grant['capability_lease_digest'],grant['authorized_action_classes'],grant['authorized_world_ids'],grant['probe_authorized'])
    counts[res['action_route']]+=1
    expected=[codes.index(res['action_route'])]+[res[k] for k in ['authority_valid_for_action_and_world','world_usable_for_requested_action','execution_candidate','assessment_executes_action']]
    expected += [res["probe_eligible"],res["execution_eligible"]]
    print('#guard runAction',x,a,g,'== ('+', '.join(map(json.dumps,expected))+')')
assert set(counts)==set(codes)
print(counts,file=sys.stderr)
# Compare retry decisions against the runtime audit trace.
import itertools, pathlib, tempfile, json, collections
from unittest.mock import patch
import check_kuuos_runtime_two_truths_noncollapse_v7_11 as t
stable, held, blocked = states = (t.SOURCE_CHOICE_INVARIANT,t.SOURCE_CHOICE_HELD,t.SOURCE_CHOICE_OBSTRUCTED)
worlds = ('observed','held','unavailable')
counts = collections.Counter()
for a,b,w,v,same,valid in itertools.product(states,states,worlds,worlds,[True,False],[True,False]):
    source = t.source_packet()
    del source['semantic_subjects'][2:]
    left,right = source['semantic_subjects']
    left['projection_choice_status'] = a
    right['projection_choice_status'] = b
    if not same:
        right['choice_independent_carrier_element_id'] = 'paramartha-other'
    rows = [t.world('subject-'+k,k,'value',state=s) for k,s in zip('AB',(w,v))]
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        t.write_case(root,source,t.samvrti_packet(source,rows))
        rights = t.authority()
        rights['source_choice_packet_read_allowed'] = valid
        with patch('time.sleep') as wait:
            result=t.build_two_truths_noncollapse(runtime_context=t.ctx(root),authority_packet=rights)
        trace=json.loads(pathlib.Path(result.audit_path).read_text())['reobservation']
        expected=int(valid and (held in (a,b) or (a==b==stable and same and 'held' in (w,v))))
        assert wait.call_count == trace['attempts'] == expected, (a,b,w,v,same,valid,result)
        counts[valid,expected]+=1
        bases={stable:"paramartha_equivalence_available",held:"paramartha_equivalence_held",blocked:"paramartha_equivalence_obstructed"}
        x=fmt("Subject","subject-A",bases[a],"K","A",w,"sig")
        y=fmt("Subject","subject-B",bases[b],"K" if same else "L","B",v,"sig")
        print("#guard retryPair",x,y,json.dumps(valid),"false ==",json.dumps(bool(trace["attempts"])))
print(counts,file=sys.stderr)
print("open KUOS.Architecture.TwoTruthsReobservationV7")
print("def terminalCode : Phase → Nat")
for i,name in enumerate(["denied","invalid","failedDescent","incompatible","noGrant","eligible"]):
    print("  | .halt ."+name+" =>",i)
print("  | _ => 6")
for flags in itertools.product([True,False],repeat=7):
    a,v,r,k,d,c,q=flags
    code=0 if not a else 1 if not (v and k) else 2 if not d else 3 if not c else 4 if not q else 5
    print("#guard terminalCode (run",fmt("Gates",*flags),"6 .admission) ==",code)
from check_kuuos_runtime_middle_way_action_lifting_v7_12 import write_case,ctx,authority_packet,OUTPUT,SOURCE,INPUT,packet
print("open KUOS.Architecture.TwoTruthsReobservationV8")
print("""def batchCheck (a b c d e f : Bool) : Bool × Nat × Nat × Nat :=
  let q := {mixed with
    initial := fun j => {localGrant with probe := if j.val = 0 then a else if j.val = 1 then b else c}
    current := fun j => {localGrant with fresh := if j.val = 0 then d else if j.val = 1 then e else f}}
  (sharedRead q, terminalCode (state q 0 6), terminalCode (state q 1 6), terminalCode (state q 2 6))""")
for flags in itertools.product([True,False],repeat=6):
    with tempfile.TemporaryDirectory() as td:
        root=pathlib.Path(td)
        def publish(refreshed):
            data=t.descent_source("same",refreshed=refreshed)
            rows=[t.world("subject-"+k,k,"private-value") for k in "ABC"]
            if not refreshed:rows[0]=t.world("subject-A","A",state="held")
            t.write_case(root,data,t.samvrti_packet(data,rows))
        publish(False)
        with patch("time.sleep"):
            t.build_two_truths_noncollapse(runtime_context=t.ctx(root),authority_packet=t.authority())
        src=json.loads((root/SOURCE).read_text())
        requests=[dict(action(str(j),"subject-A",target_world="A",risk=0.1,impact=0.1,authority=auth(worlds=["A"],action_classes=["local_action"],probe=flags[j])),substitute_for_subject_id="subject-B") for j in range(3)]
        write_case(root,src,requests)
        def update(delay):
            publish(True)
            for j,row in enumerate(requests):row["authority"]["fresh"]=flags[j+3]
            (root/INPUT).write_text(json.dumps(packet(src,requests)))
        rights=dict(authority_packet(),two_truths_plan_read_allowed=True,source_choice_packet_read_allowed=True,samvrti_input_read_allowed=True)
        with patch("time.sleep",side_effect=update) as wait:
            result=rt.build_middle_way_action_lifting(runtime_context=ctx(root),authority_packet=rights)
        assert result.output_written and wait.call_count==int(any(flags[:3]))
        rows=json.loads((root/OUTPUT).read_text())["action_assessments"]
        resultCodes=[5 if row["execution_eligible"] else 4 if flags[j] else 0 for j,row in enumerate(rows)]
        print("#guard batchCheck",*map(json.dumps,flags),"== ("+", ".join(map(json.dumps,[bool(wait.call_count)]+resultCodes))+")")
print("open KUOS.Architecture.TwoTruthsReobservationV9")
print("""def raceCheck (delay reply cancel change : Nat) : Nat :=
  let sched : Schedule 3 :=
    ⟨fun _ t => decide (t ≥ delay), fun t => decide (t = reply),
     fun t => decide (t = change), fun j t => decide (j.val = 0 ∧ t = cancel)⟩
  terminalCode (phaseAt mixed sched 0 8)""")
for delay,reply,cancel,change in itertools.product([0,1,2,3],[0,3,5,8],[0,5,7,8],[1,6,7,8]):
    finish=max(delay+2,reply)+4
    code=1 if min(cancel,change)<8 else 5 if finish<=8 else 6
    print("#guard raceCheck",delay,reply,cancel,change,"==",code)
print("open KUOS.Architecture.TwoTruthsReobservationV10")
print("""def epochCheck (changes : Nat) (oldReply oldInitial oldCurrent cancel : Bool) (t : Nat) : Nat × Nat × Nat :=
  let scenario : History 2 3 :=
    ⟨fun _ => mixed, fun e => race cancel (decide (e < changes)),
     fun e _ => if oldReply then 0 else e, fun e _ => if oldInitial then 0 else e,
     fun e _ => if oldCurrent then 0 else e⟩
  let p := cursor scenario t
  (p.epoch, p.age, terminalCode (outcome scenario 0 t))""")
for changes,a,b,c,d in itertools.product(range(4),[False,True],[False,True],[False,True],[False,True]):
    for t in [0,5,6,7,12,13,14,20,21,27,30]:
        epoch=min(changes,t//7)
        age=t-7*epoch
        invalid=(epoch>0 and (b or c)) or (age>=6 and (d or epoch<changes))
        code=1 if invalid else 6 if age<6 or (epoch>0 and a) else 5
        print("#guard epochCheck",changes,*map(json.dumps,[a,b,c,d]),t,"==",f"({epoch}, {age}, {code})")
print("open KUOS.Architecture.TwoTruthsReobservationV11")
print("""def localCheck (a b c d x y z w urgent : Bool) : Bool :=
  let support := ([a,b,c,d] : List Bool)
  let row := ([x,y,z,w] : List Bool)
  let D : Finset (Fin 4) := Finset.univ.filter (fun j => support[j.val]? = some true)
  let updates := fun (_ : Nat) (j : Fin 4) => row[j.val]?.getD false
  let h := {exampleHistory with events := fun _ => {frozen with changed := fun _ => urgent}}
  pulse h (hit D updates) 0 0 0""")
for flags in itertools.product([True,False],repeat=9):
    changed=flags[8] or any(x and y for x,y in zip(flags[:4],flags[4:8]))
    print("#guard localCheck",*map(json.dumps,flags),"==",json.dumps(changed))
print("open KUOS.Architecture.TwoTruthsReobservationV12")
print("""def supportCheck (a b c d : Bool) (x : Fin 2) : Bool :=
  decide (x ∈ required (fun w : Fin 2 → Bool =>
    [if w 0 then (if w 1 then d else c) else (if w 1 then b else a)]))""")
for a,b,c,d in itertools.product([False,True],repeat=4):
    for x,expected in enumerate([a!=c or b!=d,a!=b or c!=d]):
        print("#guard supportCheck",*map(json.dumps,[a,b,c,d]),x,"==",json.dumps(expected))
