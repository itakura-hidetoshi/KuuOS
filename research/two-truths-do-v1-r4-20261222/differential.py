import json, itertools
from check_kuuos_runtime_two_truths_noncollapse_v7_11 import descent_source
from runtime.kuuos_runtime_two_truths_noncollapse_v7_11 import _descent_check
from runtime.kuuos_runtime_invariant_projection_choice_independence_v7_10 import _normalized_carrier_id
print("import KUOS.Architecture.TwoTruthsReobservationV1")
print("open KUOS.Architecture.TwoTruthsReobservationV1")
def fam(xs):
    vals=['none' if v is None else 'some '+json.dumps(v) for v in xs]
    return '(fun i : Fin 2 => if i.val = 0 then '+vals[0]+' else '+vals[1]+')'
for a,b,c,d,mismatch in itertools.product([None,'a'*64,'b'*64],[None,'a'*64,'b'*64],[None,'a'*64,'b'*64],[None,'a'*64,'b'*64],[False,True]):
    old=descent_source('same',refreshed=True)
    new=descent_source('same',refreshed=True)
    for packet, values in [(old,[a,b]),(new,[c,d])]:
        for row,v in zip(packet['semantic_subjects'][0]['projection_presentations'],values):
            row.update(invariant_state='observed' if v else 'held', normalized_observable_digest=v or '')
    claim='a'*64
    key=_normalized_carrier_id(new['normalized_observable_id'],new['normalized_schema_digest'],claim)
    actual='bad' if mismatch else key
    new['semantic_subjects'][0].update(normalized_observable_digest=claim,choice_independent_carrier_element_id=actual)
    outcome=_descent_check(old,new,{'subject-A'})
    flag=str(outcome=='verified').lower()
    print(f'#guard gate {fam([a,b])} {fam([c,d])} "{claim}" (fun _ => "{key}") "{actual}" == {flag}')
