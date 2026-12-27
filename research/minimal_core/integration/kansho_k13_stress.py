"""Independent lower-bound table and attaining controls on 49-key traces."""
import sys,runpy,json,hashlib
from pathlib import Path
src=runpy.run_path(str(Path(__file__).with_name('kansho_k13_models.py')))
mix=src['mix']
keys=range(49)
def certified(trace,ref):
    nxt={(k,m):0 for k in keys for m in (0,1)}
    path=[]
    for q in reversed(trace):
        vals={}
        pick={}
        for k,m in nxt:
            if k!=q:
                vals[k,m]=49+nxt[k,m]
                continue
            if ref:
                options=[(51+2*m+nxt[k,0],k)]+[(55+2*(1-m)+nxt[j,1],j) for j in keys if j!=k]
                v,j=min(options)
            else:
                bypass=src['price'](m!=0,False,True)+nxt[k,0]
                j=min((x for x in keys if x!=k),key=lambda x:nxt[x,1])
                v=src['price'](m!=1,True,True)+nxt[j,1]
                if (bypass,k)<(v,j):v,j=bypass,k
            assert v<=51+2*m+nxt[k,0]
            assert all(v<=55+2*(1-m)+nxt[x,1] for x in keys if x!=k)
            vals[k,m]=v
            pick[m]=j
        path.append(pick)
        nxt=vals
    s=set(range(48))
    k=48
    mode=spent=swaps=switches=passes=0
    for q,acts in zip(trace,reversed(path)):
        assert len(s)==48 and k not in s
        if q in s:
            spent+=49
            continue
        j=acts[mode]
        if j!=k:
            swaps+=1
            s.remove(j)
            s.add(q)
        else:passes+=1
        switches+=mode!=(j!=k)
        spent+=src['price'](mode!=(j!=k),j!=k,True)
        mode=int(j!=k)
        k=j
    assert spent==nxt[48,0]
    if not ref:
        v,f,b=src['solve'](trace,False)
        assert spent==v
    else:
        f=49*len(trace)
        age={x:x-48 for x in range(48)}
        for t,q in enumerate(trace):
            if q not in age:
                f+=6+2*(f==49*len(trace))
                del age[min(age,key=age.get)]
                age[q]=t
        b=49*len(trace)+2*trace.count(48)
    return [spent,f,b,swaps,passes,switches]
def run(ref):
    rows=[]
    for seed in range(12):
        def order(t):return sorted(keys,key=lambda k:mix(seed,k,t))
        for policy in ('cycle','shuffle','bursts'):
            trace=[]
            for t in range(6):
                for k in (keys if policy=='cycle' else order(t)):
                    trace.extend([k]*(1 if policy!='bursts' else 1+mix(k,t,seed)%7))
            rows.append([seed,policy,len(trace),*certified(trace,ref)])
    return rows
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    print(json.dumps(run(sys.argv[1]=='reference')))
