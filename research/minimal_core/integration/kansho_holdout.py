"""K10 reserved seeds, factorial comparison. Use candidate or reference."""
from collections import Counter
from pathlib import Path
from itertools import permutations
import hashlib,json,runpy,sys
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k10_counterfactual.py')))
mix=lib['mix']
orders=list(permutations(('grid','tree','irregular')))
modes=[(rule,warm) for rule in ('fifo','clock','miss') for warm in (0,1)]

def update(bank,rule,diff,hit,tick,reference):
    # Ordered word slots; one saturating 3-bit score per slot.
    if rule=='clock' and tick or rule=='miss' and diff and not hit:
        for q in bank:
            bank[q]=max(0,bank[q]-1)
    if rule!='fifo':
        for q in hit:
            bank[q]=min(7,bank[q]+2)
    if not diff or hit:
        return 0
    if len(bank)==48:
        if reference:
            least=min(bank.values())
            victim=next(q for q in bank if bank[q]==least)
        else:
            victim=min(bank,key=bank.get)
        del bank[victim]
        cost=1
    else:
        cost=0
    word=min(diff,key=lambda q:(len(q),q))
    bank[word]=1
    if len(bank)>48 or bank[word]!=1:
        raise ValueError("capacity")
    return cost

def run(ref):
    base=lib['k']['graph'](ref)
    digest=hashlib.sha256()
    rows=[]
    for seed in range(120,132):
        phases=orders[seed%6]+('return',)
        banks=[{} for _ in modes]
        stats={p:Counter() for p in phases}
        for j in range(-16,768):
            p='C60' if j<0 else phases[j//192]
            g=lib['skeleton'](base,seed,p)
            groups=lib['world'](g,seed if j<0 else 187000+seed,abs(j),p,ref)
            if j==0:
                if not (list(banks[1])==list(banks[3])==list(banks[5]) and
                        not any(banks[::2])):
                    raise ValueError("initialization")
            if not groups:
                if j>=0: stats[p]['absent']+=256
                continue
            for i in range(256):
                h=mix(seed+1613,i,abs(j)*319)
                a=groups[h%len(groups)]
                u=(h>>4)%len(a)
                x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                diff=x^y
                if j<0:
                    for bank in banks[1::2]:
                        update(bank,'fifo',diff,diff.intersection(bank),False,ref)
                    continue
                z=stats[p]
                z['pairs']+=1
                z['distinct']+=bool(diff)
                mask=0
                for m,(rule,warm) in enumerate(modes):
                    b=banks[m]
                    label=rule+str(warm)
                    hit=diff.intersection(b) if ref else {q for q in b if (q in x)!=(q in y)}
                    ok=bool(hit)
                    z[label]+=ok
                    mask|=ok<<m
                    if i%16==0:
                        z[label+'_evict']+=update(b,rule,diff,hit,i==0,ref)
                digest.update(bytes([mask,bool(diff)]))
        rows.append(dict(seed=seed,order=phases,stats=stats))
    return dict(rows=rows,digest=digest.hexdigest())

if __name__=='__main__':
    if sys.argv[1] not in ('candidate','reference'):
        raise ValueError('lane')
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
