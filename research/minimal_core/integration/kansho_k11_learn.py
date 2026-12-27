"""K11 retrospective threshold learner, new seeds. Use candidate or reference."""
from collections import Counter
from pathlib import Path
from itertools import permutations
import hashlib,json,runpy,sys
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k10_counterfactual.py')))
mix=lib['mix']
orders=list(permutations(('grid','tree','irregular')))
modes=[(rule,warm) for rule in ('clock','miss','adaptive','learn','static') for warm in (0,)]

def update(bank,rule,diff,hit,tick,reference,bonus=2):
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

def fit(hist,previous,static,ref):
    # Thresholds arise at observed breakpoints. Lexicographic tie rule.
    if not hist:return (0,2,'clock')
    cuts={0,17}
    if not static:cuts.update(k+1 for k,v in hist)
    if ref:
        best=min((sum(loss[2*(b-1)+int(k>=c)] for k,loss in hist),abs(b-2),b,c)
                 for c in cuts for b in range(1,8))
    else:
        grouped=[[0]*14 for _ in range(17)]
        for k,v in hist:
            for i,cost in enumerate(v):grouped[k][i]+=cost
        totals=[sum(r[i] for r in grouped) for i in range(1,14,2)]
        candidates=[]
        for c in range(18):
            if c in cuts:
                candidates.extend((z,abs(j-1),j+1,c) for j,z in enumerate(totals))
            if c<17:
                for j in range(7):totals[j]+=grouped[c][2*j]-grouped[c][2*j+1]
        best=min(candidates)
    return best[3],best[2],'clock' if previous>=best[3] else 'miss'

def run(ref):
    base=lib['k']['graph'](ref)
    digest=hashlib.sha256()
    rows=[]
    for seed in range(360,372):
        phases=orders[seed%6]+('return',)
        banks=[{} for _ in modes]
        pressure=[0 for _ in modes]
        histories=[[] for _ in modes]
        last=[0]*len(modes)
        stats={p:Counter() for p in phases}
        for j in range(768):
            p=phases[j//192]
            g=lib['skeleton'](base,seed,p)
            groups=lib['world'](g,187000+seed,abs(j),p,ref)
            if not groups:
                if j>=0: stats[p]['absent']+=256
                continue
            choices={}
            for m,(rule,_) in enumerate(modes):
                if rule in ('learn','static'):
                    choices[m]=fit(histories[m],last[m],rule=='static',ref)
                    z0=stats[p]
                    z0[rule+'_threshold_'+str(choices[m][0])]+=1
                    z0[rule+'_bonus_'+str(choices[m][1])]+=1
                    z0[rule+'_clock']+=int(choices[m][2]=='clock')
            original={m:banks[m].copy() for m in choices}
            trace=[]
            for i in range(256):
                h=mix(seed+1613,i,abs(j)*319)
                a=groups[h%len(groups)]
                u=(h>>4)%len(a)
                x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                diff=x^y
                if i%16==0:trace.append(diff)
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
                        active=rule
                        bonus=2
                        if m in choices: _,bonus,active=choices[m]
                        if rule in ('adaptive','reverse'):
                            high=pressure[m]>=32
                            active='clock' if high==(rule=='adaptive') else 'miss'
                            z[label+'_clock']+=int(active=='clock')
                            if diff:
                                pressure[m]=min(63,pressure[m]+7) if not hit else max(0,pressure[m]-1)
                        z[label+'_evict']+=update(b,active,diff,hit,i==0,ref,bonus)
                digest.update(bytes([mask,bool(diff)]))
            for m in choices:
                losses=[]
                for bonus in range(1,8):
                    for action in ('miss','clock'):
                        tmp=original[m].copy()
                        fail=0
                        for t,obs in enumerate(trace):
                            hit=obs.intersection(tmp)
                            fail+=int(bool(obs) and not hit)
                            update(tmp,action,obs,hit,t==0,ref,bonus)
                        losses.append(fail)
                previous=last[m]
                last[m]=losses[2*(choices[m][1]-1)+int(choices[m][2]=='clock')]
                histories[m].append((previous,losses))
                histories[m]=histories[m][-16:]
        rows.append(dict(seed=seed,order=phases,stats=stats))
    return dict(rows=rows,digest=digest.hexdigest())

if __name__=='__main__':
    if sys.argv[1] not in ('candidate','reference'):
        raise ValueError('lane')
    print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
