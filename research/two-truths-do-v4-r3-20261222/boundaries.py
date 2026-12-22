from check_kuuos_runtime_middle_way_action_lifting_v7_12 import action,auth,plan,source_packet
from runtime import kuuos_runtime_middle_way_action_lifting_v7_12 as rt
from runtime import kuuos_runtime_two_truths_noncollapse_v7_11 as pairs
def sub(world,basis=rt.PARAMARTHA_STABLE):
    return dict(semantic_subject_id=world,paramartha_state=basis,paramartha_carrier_element_id='K',samvrti_state='observed',samvrti_world_id=world,samvrti_operational_signature='sig')
def check(s,grant,**kw):
    blockers=[]
    r=rt._assess_action(action('test',s['semantic_subject_id'],action_class='inspect',authority=grant,**kw),index=0,subjects={s['semantic_subject_id']:s},thresholds=plan(source_packet()),blockers=blockers)
    assert not blockers and not r['assessment_executes_action']
    print(r['action_route'],r['execution_candidate'],r['authority_valid_for_action_and_world'],r['paramartha_basis_stable'])
    return r['action_route']
a,b=sub('A'),sub('B')
grant=auth(worlds=['A'],action_classes=['inspect'])
assert pairs._pair_records([a,b])[0]['conventional_substitution_allowed']
assert check(a,grant)==rt.EXECUTE_EXACT
assert check(b,grant)==rt.FRESH_AUTHORITY_REQUIRED
assert check(a,auth(state='absent',fresh=False,probe=True),target_world='B',direct=False)==rt.BOUNDED_PROBE
held=sub('A',pairs.PARAMARTHA_HELD)
assert check(held,grant)==rt.EXECUTE_EXACT
assert not pairs._pair_records([held,b])[0]['conventional_substitution_allowed']
