"""K13. No network effects. DP knows the future only as a benchmark."""
import sys,runpy,json,hashlib
from collections import Counter, deque
from pathlib import Path
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k10_counterfactual.py')))
mix=lib['mix']
def price(change,buy,miss):
    # inspect, retain (48 unit slots), drop, acquire, communicate, act/change
    return sum([1,48,int(buy),3*buy,2*miss,2*change])

def solve(trace,ref):
    universe=frozenset(range(49))
    init=universe-{48}
    if ref:
        # compressed backwards recursion: one missing key and previous mode
        values={(k,m):0 for k in universe for m in (0,1)}
        for q in reversed(trace):
            table={}
            for k,m in values:
                if q!=k:table[k,m]=49+values[k,m]
                else:table[k,m]=min(51+2*m+values[k,0],min(55+2*(1-m)+values[j,1] for j in universe if j!=k))
            values=table
        cost=values[48,0]
    else:
        # full banks, every eviction, forward shortest paths
        states={(init,0):0}
        for q in trace:
            step={}
            for (s,m),d in states.items():
                assert len(s)==48
                def add(bank,mode,t):
                    key=bank,mode
                    step[key]=min(step.get(key,10**9),d+t)
                if q in s:add(s,m,price(False,False,False))
                else:
                    add(s,0,price(m==1,False,True))
                    for victim in s:add((s-{victim})|{q},1,price(m==0,True,True))
            states=step
        cost=min(states.values())
    fifo=deque(range(48))
    mode=0
    total=0
    for q in trace:
        miss=q not in fifo
        total+=price(miss and not mode,miss,miss)
        if miss:
            mode=1
            fifo.popleft()
            fifo.append(q)
    bypass=49*len(trace)+2*trace.count(48)
    assert cost<=min(total,bypass)
    return cost,total,bypass

def trials(ref):
    out={}
    base=lib['k']['graph'](ref)
    runs=[]
    counts=Counter()
    for seed in range(12):
        for name in ('return','grid','irregular'):
            g=lib['skeleton'](base,seed,name)
            words={}
            sequence=[]
            for j in range(320):
                if len(sequence)>=128:break
                groups=lib['world'](g,seed+911000,j,name,ref)
                for i in range(64):
                    t=mix(seed,i+13,j+53)
                    a=groups[t%len(groups)]
                    x=t%len(a)
                    diff=a[x]^a[(x+1)%len(a)]
                    if not diff:continue
                    for w in sorted(diff,key=lambda w:(len(w),w)):
                        if len(words)<49:words.setdefault(w,len(words))
                    if len(words)==49:
                        valid=[words[w] for w in diff if w in words]
                        if valid:sequence.append(sorted(valid)[t%len(valid)])
            assert len(words)==49 and len(sequence)>=128,(name,seed,len(words),len(sequence))
            # Rotate naming so the most frequently requested key is initially absent.
            # This is a deliberate stress condition, not a blind prediction score.
            part=sequence[:128]
            hot=Counter(part).most_common(1)[0][0]
            part=[48 if q==hot else hot if q==48 else q for q in part]
            runs.append([seed,name,part.count(48),*solve(part,ref)])
    out['cost']=runs
    keys={(a,b) for a,adj in enumerate(base) for b in adj|{a}}
    local=[]
    for a,adj in enumerate(base):
        u=adj|{a}
        local.append({k:(('L',k),('R',k)) for k in keys if set(k)<=u})
    if ref:
        L={k:v[0] for piece in local for k,v in piece.items()}
        R={k:v[1] for piece in local for k,v in piece.items()}
        full={k:('trans',L[k],R[k]) for k in keys}
    else:
        full={}
        for piece in local:
            for k,(l,r) in piece.items():
                t=('trans',l,r)
                assert full.setdefault(k,t)==t
    assert full.keys()==keys
    bad=0
    for k in keys:
        x=full[k]
        y=('trans',('trans',x,x),x)
        z=('trans',x,('trans',x,x))
        assert y!=z
        values=[y if k in piece else None for piece in local]
        values.remove(y)
        bad+=y in values
    out['glue']=[len(full),bad,hashlib.sha256(str(sorted(full.items())).encode()).hexdigest()]
    # Observed tests are extended along actual edges, never along phantom transitions.
    for a in range(len(base)):
        for b in base[a]:
            if a>=b:continue
            for c in base[b]:
                if c==a:continue
                for seed in range(8):
                    def paths(v):
                        if ref:return {(len(base[v]),len(base[j]),len(base[k]),k%3) for j in base[v] for k in base[j] if k!=v and mix(seed,j,k)%3}
                        ans=set()
                        for j in base[v]:
                            front={(len(base[k]),k%3) for k in base[j]-{v} if mix(seed,j,k)%3}
                            ans.update((len(base[v]),len(base[j]))+tail for tail in front)
                        return ans
                    x,y=paths(a),paths(c)
                    if x==y or {w[:2] for w in x}!={w[:2] for w in y}:continue
                    counts['pairs']+=1
                    counts['generated']+=len(x^y)
    out['growth']=counts
    # Ledger survives outages. Purge is final and covers all copies of that id.
    ledger=[]
    stats=Counter()
    for t in range(4096):
        offline=(t%53 in range(5,24) or t%19 in (1,2))
        if not offline:
            ledger=[i for i in ledger if t-i<4 or (mix(77,t,i)%8==0 and t-i<32)]
        ledger.append(t)
        if offline:stats['disconnected']+=1
        if offline:continue
        cert=(min(ledger)>t-8) if ref else all(i<=t<i+8 for i in ledger)
        stats['holds']+=not cert
        for i in ledger:
            if (i-t)%8==0 and i<t:
                stats['stale_without']+=1
                assert not cert
        stats['fresh']+=cert
    out['transport']=stats
    for order in ('fifo','lifo'):
        queue=deque()
        birth={}
        served=[]
        for t in range(4096):
            if queue and t%7!=0:
                k=queue.popleft() if order=='fifo' else queue.pop()
                served.append(t-birth[k])
            for j in range(3 if t%3==0 else 0):
                k=(t,j)
                birth[k]=t
                queue.append(k)
        out[order]=[len(served),len(queue),max(served),max(4096-birth[k] for k in queue)]
    return out
if __name__=='__main__':
    assert sys.argv[1] in ('candidate','reference')
    print(json.dumps(trials(sys.argv[1]=='reference'),sort_keys=True))
