import json, itertools
from check_kuuos_runtime_two_truths_noncollapse_v7_11 import descent_source
from runtime.kuuos_runtime_two_truths_noncollapse_v7_11 import _descent_check
from runtime.kuuos_runtime_invariant_projection_choice_independence_v7_10 import _normalized_carrier_id
print("import KUOS.Architecture.TwoTruthsReobservationV2")
print("open KUOS.Architecture.TwoTruthsReobservationV2")
def fam(packet):
    vals=[]
    for row in packet['semantic_subjects'][0]['projection_presentations']:
        fields=('projection_id','projection_schema_digest','comparison_certificate_digest','invariant_state','local_invariant_digest','normalized_observable_digest')
        vals.append('Row.mk '+' '.join(json.dumps(row[k]) for k in fields))
    return '(fun i : Fin 2 => if i.val = 0 then '+vals[0]+' else '+vals[1]+')'
states=['held','missing','unavailable','a'*64,'b'*64]
for a,b,c,d,mismatch in itertools.product(states,states,states,states,[False,True]):
    old=descent_source('same',refreshed=True)
    new=descent_source('same',refreshed=True)
    for packet, values in [(old,[a,b]),(new,[c,d])]:
        for row,v in zip(packet['semantic_subjects'][0]['projection_presentations'],values):
            if len(v)==64:
                row.update(invariant_state='observed',normalized_observable_digest=v)
            else:
                row.update(invariant_state=v,normalized_observable_digest='',local_invariant_digest='')
    claim='a'*64
    key=_normalized_carrier_id(new['normalized_observable_id'],new['normalized_schema_digest'],claim)
    actual='bad' if mismatch else key
    new['semantic_subjects'][0].update(normalized_observable_digest=claim,choice_independent_carrier_element_id=actual)
    outcome=_descent_check(old,new,{'subject-A'})
    flag=str(outcome=='verified').lower()
    print(f'#guard packetGate {fam(old)} {fam(new)} "{claim}" (fun _ => "{key}") "{actual}" == {flag}')
