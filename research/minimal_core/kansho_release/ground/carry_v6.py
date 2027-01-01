"""Isolate cache retention at mode switches. Requires select_v6.py."""
from collections import Counter,OrderedDict,deque
from statistics import median
from time import process_time_ns
from select_v6 import streams6, tasks, rank, accept, compile_order,measure
import sys,json


def audit(stream,carry,mode='past',cap=8):
    plans=OrderedDict()
    last=OrderedDict()
    gaps=deque(maxlen=2*cap)
    z=Counter()
    for t,(i,g,b) in enumerate(stream):
        previous=last.pop(i,None)
        if previous is not None:
            gaps.append(t-previous)
        last[i]=t
        if len(last)>4*cap:
            last.popitem(last=False)
        if t%(5*cap)==0:
            if not carry:
                plans.clear()
            switch=(median(gaps)>cap if gaps else False) if mode=='past' else mode=='selective'
            z['protect_blocks']+=int(switch)
        row=plans.pop(i,None)
        if row and accept(g,row[1],row[2]):
            z['hits']+=1
            q=row[0]
        else:
            q=compile_order(g,b,b)[0]
            assert sorted(q)==b
            row=(q,rank(b),rank(q))
            z['cold']+=1
        assert len(measure(g,q))==len(g)
        if len(plans)==cap:
            if switch:
                # Every protected record must have returned within the measured horizon.
                horizon=median(gaps) if gaps else cap
                victim=next((x for x in plans if t-last.get(x,-horizon)>horizon),None)
                if victim is None:
                    continue
                del plans[victim]
            else:
                plans.popitem(last=False)
        plans[i]=row
        assert len(plans)<=cap
    return z


def run(path,timing):
    items=[(x['graph'],sorted(x['graph'])) for x in tasks(path) if x['arm']=='before']
    output={}
    for name,s in streams6(items):
        rows={}
        for c in [False,True]:
            rows[str(c)]=audit(s,c)
        assert rows['True']['protect_blocks']==rows['False']['protect_blocks']
        if timing:
            samples={True:[],False:[]}
            for n in range(12):
                for c in [n%2==0,n%2!=0]:
                    t=process_time_ns()
                    a=audit(s,c)
                    samples[c].append(process_time_ns()-t)
                    assert a==rows[str(c)]
            for c in [False,True]:
                rows[str(c)]['ns']=median(samples[c])
        output[name]=rows
    print(json.dumps(output,sort_keys=True))


if __name__=='__main__':
    run(sys.argv[1],len(sys.argv)>2)
