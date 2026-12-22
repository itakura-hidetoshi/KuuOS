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
print(counts)
