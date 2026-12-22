import itertools,json,collections,sys
from runtime import kuuos_runtime_two_truths_noncollapse_v7_11 as rt
codes={rt.PARAMARTHA_HELD:'held',rt.PARAMARTHA_OBSTRUCTED:'obstructed',rt.DISTINCT_PARAMARTHA:'distinct',rt.SAME_PARAMARTHA_SAMVRTI_UNRESOLVED:'unresolved',rt.SAME_PARAMARTHA_DISTINCT_SAMVRTI:'differentWorlds',rt.SAME_PARAMARTHA_SAME_SAMVRTI:'sameOperation'}
states=(rt.PARAMARTHA_STABLE,rt.PARAMARTHA_HELD,rt.PARAMARTHA_OBSTRUCTED)
worlds=(rt.SAMVRTI_OBSERVED,rt.SAMVRTI_HELD,rt.SAMVRTI_UNAVAILABLE)
def subject(name,basis,carrier,wid,state,sig):
    return dict(semantic_subject_id=name,paramartha_state=basis,paramartha_carrier_element_id=carrier,samvrti_world_id=wid,samvrti_state=state,samvrti_operational_signature=sig if state==rt.SAMVRTI_OBSERVED else '')
def fmt(s):
    return '(Subject.mk '+' '.join(json.dumps(x) for x in s.values())+')'
print('import KUOS.Architecture.TwoTruthsReobservationV3')
print('open KUOS.Architecture.TwoTruthsReobservationV3')
print('def code : RelationCode → Nat')
for i,k in enumerate(codes.values()): print('  | .'+k+' => '+str(i))
print('def runPair (x y : Subject) : Nat × Option Bool × Bool × Bool :=')
print('  let q := classify x y')
print('  (code q, meaning q, permits q, !(permits q))')
counts=collections.Counter()
for a,b,w,v,c,k,l in itertools.product(states,states,worlds,worlds,'AB','ST','XY'):
    x=subject('left',a,'A','X',w,'S')
    y=subject('right',b,c,l,v,k)
    pair,=rt._pair_records([x,y])
    assert (pair['left_paramartha_state'],pair['right_paramartha_state'])==(a,b)
    relation=pair['two_truths_relation']
    counts[relation]+=1
    mid=pair['same_paramartha_meaning']
    meaning='none' if mid is None else 'some '+str(mid).lower()
    op=str(pair['conventional_substitution_allowed']).lower()
    diff=str(pair['samvrti_distinction_required']).lower()
    print(f'#guard runPair {fmt(x)} {fmt(y)} == ({list(codes).index(relation)}, {meaning}, {op}, {diff})')
assert set(counts)==set(codes)
print(counts,file=sys.stderr)
