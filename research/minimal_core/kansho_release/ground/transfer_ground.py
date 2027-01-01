"""Post-repair validation. Fixed generated programs, not model performance."""
from random import Random
import json
from grounded import Rule, replay, review, solve, select, schedule
from recall_di import REV, extract
import sys


def di(paths):
    rules, _ = extract(paths)
    # Directly authored suggestions; not a sample from a provider benchmark.
    base = dict(revision=REV,head='E',body=['M','A'],sources=['fromAccum','escape.mp'])
    cases = [base,dict(base,body=['A']), dict(base,revision='old'),
             dict(base,head='L',body=[],sources=['escape.mp','escape.mpr']),
             dict(base,sources=['unknown']),dict(base,body=['E']),dict(base,authority=True)]
    results = [review(REV,rules,p) is not None for p in cases]
    assert results == [True]+[False]*6
    return results


def transfer():
    rng = Random(9317)
    out = dict(tasks=0,positive=0,old=0,guarded=0,regression=0,unsound=0,
               replayed=0,replayed_scans=0,order_regressions=0,forward_order=0,old_scans=0,guarded_scans=0,extra_input_tests=0)
    for i in range(160):
        n = rng.randrange(3,20)
        path = [Rule('s'+str(j),'v'+str(j),('v'+str(j-1),'x'+str(j))) for j in range(1,n+1)]
        required = ['v0']+['x'+str(j) for j in range(1,n+1)]
        goal = path[-1].head
        side = [Rule('noise','w',('z',)),Rule('cycle','z',('w',))]
        if i%2:
            side.append(Rule('direct',goal,('alt',)))
        order = path+side
        rng.shuffle(order)
        # Isolate dispatch from induction by supplying a valid full path.
        m = review('fresh',order,dict(revision='fresh',head=goal,body=required,
                                      sources=[r.source for r in path]))
        assert m
        bank = select(order,goal,[m])
        # Recover the order without consulting the original generation order.
        shuffled = dict(revision='fresh',head=goal,body=required,
                        sources=[r.source for r in order if r in path])
        recovered = schedule('fresh',order,review('fresh',order,shuffled))
        assert set(recovered)==set(order) and len(recovered)==len(order)
        for b in [set(required),{'alt'},set(required)-{rng.choice(required)},set()]:
            truth = goal in replay(order,b)
            a,c = solve('fresh',order,b,goal,[],len(order))
            d,k = solve('fresh',order,b,goal,bank,len(order))
            top = solve('fresh',path+side,b,goal,[],len(order))[0]
            ordered,steps = solve('fresh',recovered,b,goal,[],len(order))
            assert not ordered or truth
            out['replayed'] += ordered
            out['replayed_scans'] += steps
            out['order_regressions'] += a and not ordered
            out['tasks'] += 1
            out['positive'] += truth
            out['old'] += a
            out['guarded'] += d
            out['regression'] += a and not d
            out['unsound'] += d and not truth
            out['forward_order'] += top
            out['old_scans'] += c
            out['guarded_scans'] += k
            out['extra_input_tests'] += len(bank)
    assert not out['unsound'] and not out['regression']
    return out


if __name__=='__main__':
    print(json.dumps(dict(di=di(sys.argv[1:]),transfer=transfer()),sort_keys=True,indent=2))
