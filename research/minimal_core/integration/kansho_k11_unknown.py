"""K11 rolling counts on three unseen graph families. Use candidate or reference."""
from collections import Counter
from pathlib import Path
from itertools import permutations
import hashlib,json,runpy,sys
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k10_counterfactual.py')))
mix=lib['mix']
orders=list(permutations(('torus','branch','chords')))
modes=[(rule,warm) for rule in ('clock','miss','adaptive','ratio','scaled') for warm in (0,)]

def update(bank,rule,diff,hit,tick,reference,bonus):
    # Ordered word slots; one saturating 3-bit score per slot.
    if rule=='clock' and tick or rule=='miss' and diff and not hit:
        for q in bank:
            bank[q]=max(0,bank[q]-1)
    if rule!='fifo':
        for q in hit:
            bank[q]=min(7,bank[q]+bonus)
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

def new_graph(base,seed,p):
    if p=='return':return base
    n={'torus':48,'branch':58,'chords':53}[p]
    g=[set() for _ in range(n)]
    def edge(i,j):
        if i!=j:g[i].add(j);g[j].add(i)
    for i in range(n):
        if p=='torus':
            edge(i,8*(i//8)+(i+1)%8);edge(i,(i+8)%48)
        if p=='branch' and i:
            edge(i,(i-1)//3)
            if i>19 and i%3==0:edge(i-1,i)
        if p=='chords':
            edge(i,(i+1)%n)
            if i%2==0:edge(i,(i+5)%n)
            if i%3==0:edge(i,mix(seed,i,2027)%n)
    return g

def choose(old,fresh,scaled,ref):
    # Binary outcome records. Low recent loss selects miss-aging.
    # Compare the recent error fraction to the previous window without floating point.
    if not old or not fresh:return 'miss',2
    if ref:
        from fractions import Fraction
        high=Fraction(sum(fresh),len(fresh))>Fraction(sum(old),len(old))
    else:
        high=sum(fresh)*len(old)>sum(old)*len(fresh)
    # Bonus is the smallest positive number that compensates past misses per success.
    # A neutral 1 is retained for every successful observation.
    good=len(old)-sum(old)
    if not scaled:bonus=2
    elif not good:bonus=7
    elif ref:bonus=next((b for b in range(1,8) if (b-1)*good>=sum(old)),7)
    else:bonus=min(7,1+(sum(old)+good-1)//good)
    return ('clock' if high else 'miss'),bonus

def run(ref):
    base=lib['k']['graph'](ref)
    digest=hashlib.sha256()
    rows=[]
    for seed in range(480,492):
        phases=orders[seed%6]+('return',)
        banks=[{} for _ in modes]
        pressure=[0 for _ in modes]
        old=[[] for _ in modes]
        fresh=[[] for _ in modes]
        stats={p:Counter() for p in phases}
        for j in range(1536):
            p=phases[j//384]
            g=new_graph(base,seed,p)
            groups=lib['world'](g,187000+seed,abs(j),p,ref)
            if not groups:
                if j>=0: stats[p]['absent']+=256
                continue
            for i in range(256):
                h=mix(seed+1613,i,abs(j)*319)
                a=groups[h%len(groups)]
                u=(h>>4)%len(a)
                x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                diff=x^y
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
                        # Selection before using this sample to adjust pressure.
                        active=rule;bonus=2
                        if rule in ('scaled','ratio'):
                            active,bonus=choose(old[m],fresh[m],rule=='scaled',ref)
                            z[label+'_clock']+=int(active=='clock')
                            z[label+'_bonus'+str(bonus)]+=1
                            if diff:
                                fresh[m].append(int(not hit))
                                if len(fresh[m])>64:
                                    old[m].append(fresh[m].pop(0))
                                    old[m]=old[m][-256:]
                        if rule in ('adaptive','reverse'):
                            high=pressure[m]>=32
                            active='clock' if high==(rule=='adaptive') else 'miss'
                            z[label+'_clock']+=int(active=='clock')
                            if diff:
                                pressure[m]=min(63,pressure[m]+7) if not hit else max(0,pressure[m]-1)
                        z[label+'_evict']+=update(b,active,diff,hit,i==0,ref,bonus)
                digest.update(bytes([mask,bool(diff)]))
        rows.append(dict(seed=seed,order=phases,stats=stats))
    return dict(rows=rows,digest=digest.hexdigest())

if __name__=='__main__':
    if sys.argv[1] not in ('candidate','reference'):
        raise ValueError('lane')
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
