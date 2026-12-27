"""K10 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']


def skeleton(base,seed,kind):
    if kind=='C60' or kind=='return':return base
    n={'grid':49,'tree':63,'irregular':47}[kind]
    g=[set() for _ in range(n)]
    def add(a,b):
        if a!=b:g[a].add(b);g[b].add(a)
    for i in range(n):
        if kind=='grid':
            if i%7:add(i,i-1)
            if i>=7:add(i,i-7)
        if kind=='tree' and i:add(i,(i-1)//2)
        if kind=='irregular':
            add(i,(i+1)%n)
            for j in range(2):add(i,mix(seed,i,j+827)%n)
    return g

# Nonbacktracking edge states. Only the graph changes between regimes.
def world(g,seed,j,kind,ref):
    def key(a,b):return mix(seed,min(a,b)*128+max(a,b),j*37)
    ports={a:[b for b in sorted(g[a]) if key(a,b)%100>=11] for a in range(len(g))}
    labels={(a,b) for a in ports for b in ports[a]}
    graph={(a,b):[(b,c) for c in ports[b] if c!=a] for a,b in labels}
    # Enabled includes incoming-only nodes. No accepting dead nodes with no incidences.
    live={x for x in graph if graph[x]}|{y for path in graph.values() for y in path}
    # Observed arities are the vocabulary. Never assume a list of token values.
    labels={x:len(graph[x]) for x in live}
    if ref:
        from functools import lru_cache
        @lru_cache(None)
        def walk(x,n):
            if n==0:return {(labels[x],)}
            return {(labels[x],)+w for y in graph[x] for w in walk(y,n-1)}
        lang={x:set().union(*(walk(x,n) for n in range(1,4))) for x in live}
    else:
        part={x:{(labels[x],)} for x in live}
        lang={x:set() for x in live}
        for _ in range(3):
            part={x:{(labels[x],)+w for y in graph[x] for w in part[y]} for x in live}
            for x in live:lang[x]|=part[x]
    groups=defaultdict(list)
    for x in sorted(live):groups[labels[x]].append(lang[x])
    return [groups[a] for a in sorted(groups) if len(groups[a])>=2]



from itertools import permutations
def run(ref):
    base=k['graph'](ref)
    orders=list(permutations(['grid','tree','irregular']))
    modes=['fifo','protect','local','cold','feedback','blank']
    stats=defaultdict(Counter); digest=hashlib.sha256();by=[]
    for seed in range(12):
        phases=orders[seed%6]+('return',)
        stock={m:{} for m in modes};use=Counter();protected=set()
        ever=set();per=defaultdict(Counter)
        for j in range(-16,768):
            phase='C60' if j<0 else phases[j//192]
            g=skeleton(base,seed,phase)
            groups=world(g,seed if j<0 else 187000+seed,abs(j),phase,ref)
            z=stats[phase] if j>=0 else Counter()
            if j==0:
                protected=set(sorted(stock['fifo'],key=lambda q:(-use[q],q))[:12])
                require(len(protected)==12)
                require(stock['feedback'].keys()==stock['fifo'].keys()==stock['protect'].keys()==stock['local'].keys())
                # Seed a 3-bit weight from training evidence. No word history at runtime beyond these 48.
                for q in stock['local']:stock['local'][q]=min(7,use[q])

            for i in range(256):
                if not groups:z['absent']+=1;continue
                h=mix(seed+1613,i,abs(j)*319)
                a=groups[h%len(groups)]
                u=(h>>4)%len(a)
                x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                diff=x^y;mask=0
                if j>=0:
                    z['pairs']+=1;z['distinct']+=bool(diff)
                    for l,m in enumerate(modes):
                        bank=stock[m]
                        ok=bool(diff.intersection(bank)) if ref else any((q in x)!=(q in y) for q in bank)
                        require(not ok or diff)
                        mask|=ok<<l;z[m]+=ok;per[phase][m]+=ok
                        if j%192<4:z['early_'+m]+=ok
                    if j%192<4:z['early_distinct']+=bool(diff)
                    digest.update(bytes([mask,bool(diff)]))
                    if i%16:continue
                else:use.update(diff)
                for l,m in enumerate(modes):
                    if j<0 and m in ('blank','cold'):continue

                    bank=stock[m]
                    adaptive=j>=0 and m in ('local','cold','feedback','blank')
                    if adaptive:
                        # Scores depend on observed separation only. No phase, graph ID or future access.
                        hit=diff.intersection(bank) if ref else {q for q in bank if (q in x)!=(q in y)}
                        if m in ('feedback','blank'):
                            # Counterfactual marginal evidence. Would forgetting one question
                            # destroy the only separation? Repeated misses lower protection.
                            if len(hit)==1:
                                q0=next(iter(hit));bank[q0]=min(7,bank[q0]+3)
                            elif not hit and diff:
                                for w in bank:bank[w]=max(0,bank[w]-1)
                            if i==0:
                                for w in bank:
                                    if diff and w[0]==next(iter(diff))[0]:bank[w]=max(0,bank[w]-1)
                        else:
                            if i==0:
                                for q in bank:bank[q]=max(0,bank[q]-1)
                            for q in hit:bank[q]=min(7,bank[q]+2)
                    if not diff or (j>=0 and mask>>l&1) or (j<0 and diff.intersection(bank)):continue
                    q=min(diff,key=lambda w:(len(w),w))
                    if len(bank)==48:
                        if adaptive:
                            victim=min(bank,key=bank.get) if not ref else next(w for w in bank if bank[w]==min(bank.values()))
                        else:victim=next(w for w in bank if m!='protect' or w not in protected)
                        del bank[victim];z[m+'_evict']+=1
                    if m=='feedback':
                        z['relearn' if q in ever else 'new']+=1;ever.add(q)
                    bank[q]=1
                    require(len(bank)<=48)
        by.append(dict(order=phases,hits=per))
    return dict(stats=stats,by=by,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
