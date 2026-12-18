"""R85BZ. Frozen R85BF reachability prefix and imported refinement."""
from collections import Counter
from itertools import combinations,product
from pathlib import Path
from time import process_time_ns as cpu
import json,sys,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bd_reference as bd
bb,bc,check=bd.bb,bd.bc,bd.check

import r85bf_reference as bf

import math,random
def primitive(v):
    from functools import reduce
    g=reduce(math.gcd,v)
    return list(map(lambda x:x//g,v)),g

class Control:
    def __init__(self,mode,width):
        self.mode=mode
        self.width=width
        self.w=[1]*4
        self.hist=[]
        self.tick=0
        self.cap=2
        self.stable=self.sleep=0

    def predict(self):
        n=self.width
        past=self.hist
        laws=[]
        for i,mass in enumerate(self.w):
            row=[16]*n
            if i and len(past)>=(1 if i==2 else 2) and (self.mode!='S' or self.tick%8==0 or mass*16>=sum(self.w)):
                guess=past[-1]+1 if i==2 else past[-2]+int(i==3)
                row=[1]*n
                row[guess%n]+=15*n
            laws.append(row)
        return laws

    def update(self,law,a):
        likelihood=list(zip(*law))[a]
        post=list(map(int.__mul__,likelihood,self.w))
        scaled=post[:]
        if self.mode!='B':
            for i in range(4):
                scaled[i]=sum((29 if i==j else 1)*post[j] for j in range(4))
        self.w,g=timed_reduce(scaled)
        return_weight=g
        self.hist.append(a)
        self.hist=self.hist[-8:]
        self.tick+=1
        return post,return_weight

    def review(self,miss):
        if miss:self.sleep=0
        if self.sleep>0:
            self.sleep-=1
            return False
        before=self.cap
        self.cap=4
        if len(Counter(self.hist[-8:]))>=5 or self.w[2]>=sum(self.w)-self.w[2]:self.cap=self.width
        if self.w[1]>=sum(self.w)-self.w[1]:self.cap=2
        self.stable=(self.stable+1)*int(self.cap==before)
        if self.stable==8 and self.mode=='S':self.stable,self.sleep=0,7
        return True

def score(stat,w,law,a,raw):
    k=len(law[0])
    p=[sum(x*y for x,y in zip(w,col))/(16*k*sum(w)) for col in zip(*law)]
    best=p.index(max(p))
    binid=str(int(10*p[best]))
    stat['freq'+binid]+=1
    stat['correct'+binid]+=int(best==a)
    stat['conf'+binid]+=p[best]
    stat['log']-=math.log(p[a])
    stat['brier']+=sum((x-(i==a))**2 for i,x in enumerate(p))
    stat['kl']+=sum((x/sum(raw))*math.log((x*sum(w))/(y*sum(raw))) for x,y in zip(raw,w))
    return best==a

def likelihood(k,h,a):
    targets=[None,h[-2] if len(h)>1 else None,(h[-1]+1)%k if h else None,
             (h[-2]+1)%k if len(h)>1 else None]
    return [16 if x is None else 1+15*k*int(x==a) for x in targets]

def advance(v,l):
    r=list(map(int.__mul__,v,l))
    return [sum((29 if j==i else 1)*x for j,x in enumerate(r)) for i in range(4)]

def test(l,u,i):
    if l[i]>=sum(u[:i]+u[i+1:]):return True
    if sum(l[:i]+l[i+1:])>u[i]:return False
    return None

def select(l,u,h,k):
    first=test(l,u,1)
    if first is None:return None
    if first:return 2
    if len(set(h[-8:]))>4:return k
    second=test(l,u,2)
    return None if second is None else k if second else 4

def timed_reduce(v):
    global gcd_ns
    ts=cpu()
    result=primitive(v)
    gcd_ns=cpu()-ts
    return result

def forecast(w,h,k):
    return [sum(x*y for x,y in zip(w,likelihood(k,h,a))) for a in range(k)]

def roundgrid(x,q):
    mass=sum(x)
    floors=[q*w//mass for w in x]
    rest=q-sum(floors)
    ranks=[(q*w-mass*floors[i],-i) for i,w in enumerate(x)]
    return [v+int(sum(r>ranks[i] for r in ranks)<rest) for i,v in enumerate(floors)]

def guard(x,h,k,num,den):
    def decision(i):
        lo=x[i]*den
        hi=x[i]*num
        remain=sum(x[:i]+x[i+1:])
        if hi<remain*den:return False
        if lo<remain*num:return None
        return True
    if decision(1)==True:return 2
    if decision(1)==None:return None
    if len(Counter(h[-8:]))>=5:return k
    return {True:k,False:4,None:None}[decision(2)]

def refine_window(h,k):
    x=[1]*4
    recent=list(h[:-384])
    tail=h[-384:]
    for a in tail:
        x=advance(x,likelihood(k,recent,a))
        recent=(recent+[a])[-2:]
    if len(h)<=384:return select(x,x,h,k),len(h)
    scale=pow(29,384)
    return guard(x,h,k,scale+pow(28,385),scale),384

def audit_error(ex,app,k,h,q):
    if q:
        check(sum(app)==q and min(app)>=q//32)
        # Extremal ratio by exact pairwise products.
        hi=lo=0
        for i in range(1,4):
            if ex[i]*app[hi]>ex[hi]*app[i]:hi=i
            if ex[i]*app[lo]<ex[lo]*app[i]:lo=i
        check((q-1824)*ex[hi]*app[lo]<=(q+32)*ex[lo]*app[hi])
    observed=forecast(app,h,k)
    truth=forecast(ex,h,k)
    a,b=sum(observed),sum(truth)
    numerator=sum(abs(x*b-y*a) for x,y in zip(observed,truth))
    if q:check((q-1824)*numerator<=1856*a*b)
    else:check(numerator==0)
    return (10**12*numerator+a*b-1)//(a*b)

def witness():
    check(guard([2,4,1,1],[],9,101,100) is None)
    check(guard([1,5,1,1],[],9,101,100)==2)
    check(guard([2,1,2,3],[],9,101,100)==4)
    out={}
    for bits in (12,16,20):
        q=1<<bits
        x=[1]*4
        y=[q//4]*4
        h=[]
        holds=peak=0
        for j in range(2048):
            token=2*j%9
            law=likelihood(9,h,token)
            x=advance(x,law)
            y=roundgrid(advance(y,law),q)
            h=(h+[token])[-8:]
            peak=max(peak,audit_error(x,y,9,h,q))
            cap=guard(y,h,9,q+32,q-1824)
            if cap is None:holds+=1
            else:check(cap==select(x,x,h,9))
        out[bits]=[peak,holds]
    return out

def panel(n,h,t,d,expected):
    start=cpu()
    base=bb.optimum(bb.graph(n,h,t,d,-1),h)
    m=bb.people(base)
    def move(state,a):
        dead,g=state
        if a<2*n:
            p=a%n
            down={k for k in range(n) if dead&(2**k)}
            if a<n:
                down.add(p)
                if p in g:
                    j=g.index(p)
                    g=g[:j]+(n,)+g[j+1:]
            else:down.discard(p)
            return sum(2**k for k in down),g
        edges=bc.after(n,h,t,d,{i for i in range(n) if dead>>i&1})
        new=bd.solve(edges,h,m,g)
        if new is None:
            new=bb.optimum(edges,h)
        return dead,new
    seeds=[(0,base)]
    if n==6:
        seeds.extend([(5,(1,6,3,4,6,6)),(5,(5,6,1,4,6,6))])
    todo=seeds[:]
    arcs={}
    actions=range(2*n+1)
    while todo:
        s=todo.pop()
        if s in arcs:continue
        dead,g=s
        check(not (bb.people(g)&~d) and len(set(g)-{n})==n-g.count(n))
        check(all(p==n or not (dead>>p&1) for p in g))
        arcs[s]=[move(s,a) for a in actions]
        todo.extend(z for z in arcs[s] if z not in arcs)
    rows=sorted(arcs)
    ix={s:i for i,s in enumerate(rows)}
    tr=[[ix[z] for z in arcs[s]] for s in rows]
    obs=[bb.people(g) for dead,g in rows]
    ids=range(len(rows))
    pairs=list(combinations(ids,2))
    mid=cpu()
    dist,levels=bf.refine(obs,tr,pairs)
    end=cpu()
    check(bf.digest([rows,obs,tr])==expected['graph'])
    check(bf.digest([dist[p] for p in pairs])==expected['distances'])
    def sep(i,j):
        return -1 if i==j else dist[min(i,j),max(i,j)]
    classes=[next(j for j in range(i+1) if sep(i,j)<0) for i in ids]
    qset=sorted(set(classes))
    nxt={q:tuple(classes[j] for j in tr[q]) for q in qset}
    check(all(nxt[classes[i]]==tuple(classes[j] for j in tr[i]) for i in ids))
    import struct
    from statistics import median
    compact=lambda obj:json.dumps(obj,separators=(',',':')).encode()
    digest=lambda b:hashlib.sha256(b).digest()
    model=[nxt,{q:tuple(nxt[z][-1] if a<n else z for a,z in enumerate(nxt[q])) for q in qset}]
    tags=[digest(compact([v,expected['graph'],sorted(tab.items())])) for v,tab in enumerate(model)]
    def build(v):
        from itertools import groupby
        rows0=sorted((a,model[v][q][a],q) for a in actions for q in qset)
        return {k:[item[2] for item in group] for k,group in groupby(rows0,key=lambda x:x[:2])}
    def scan(v,a,y,r):
        matches=[]
        for x in qset:
            if model[v][x][a]==y:matches.append(x)
        return matches[r]
    def pred(tab,a,y,r):
        z=tab.get((a,y),())
        return z[r] if r<len(z) else None
    check([n,h,t,d]==expected['context'])
    count=0
    for v in range(2):
        table=build(v)
        for i in ids:
            for a in actions:
                q=classes[i]
                y=model[v][q][a]
                check(y==classes[tr[tr[i][a]][-1] if v and a<n else tr[i][a]])
                r=table[a,y].index(q)
                check(pred(table,a,y,r)==scan(v,a,y,r)==q)
                count+=1
        del table
    if (n,h,t,d) not in ((4,0,0,15),(4,1,0,15),(6,0,0,13)):return count
    import struct
    def buckets(v,a,wanted=None):
        from itertools import groupby
        seq=sorted((model[v][x][a],x) for x in qset)
        return {y:[x for _,x in group] for y,group in groupby(seq,key=lambda z:z[0])
                if wanted is None or y in wanted}
    def changed(old,new,a):
        return [model[old][x][a] for x in qset]!=[model[new][x][a] for x in qset]
    from time import perf_counter_ns as wall
    ctx=[n,h,t,d]
    def cert(a,y,z):return digest(compact([ctx,a,y,z]))
    def page(v,a):return {y:cert(a,y,z) for y,z in buckets(v,a).items()}
    def valid(p,a,b):return all(p.get(y)==cert(a,y,z) for y,z in b.items())
    def authorize(v,header):return header==digest(compact([v,expected['graph'],sorted(model[v].items())]))
    neg=Counter()
    for v in range(2):
        check(not authorize(v,tags[1-v]))
        neg['staleTag']+=1
        for a in actions:
            b=buckets(v,a)
            p=page(v,a)
            check(valid(p,a,b))
            y=min(p)
            p[y]=bytes([p[y][0]^1])+p[y][1:]
            check(not valid(p,a,{y:b[y]}))
            neg['corrupt']+=1
            if changed(1-v,v,a):
                check(not valid(page(1-v,a),a,b))
                neg['oldPage']+=1
    oracle=[build(v) for v in range(2)]
    width=len(actions)
    rng=random.Random(8518)
    switches={'hs':[(256,width)],'sh':[(256,2)],'xs':[(256,width)],'brief':[(192,width),(224,2)],'return':[(128,width),(384,2)]}
    for env in ['hot','sweep','shift',*switches,'stride','iid']:
        data=[]
        for j in range(512):
            v=j//32%2
            hot,sweep,shift=n+j%2,j%width,(j//64+j%2)%width
            a=dict(hot=hot,sweep=sweep,shift=shift,hs=hot if j<256 else sweep,sh=sweep if j<256 else hot,
                   xs=shift if j<256 else sweep,brief=sweep if 192<=j<224 else hot,
                   stride=3*j%7,iid=rng.randrange(width)) [env] if env!='return' else (sweep if 128<=j<384 else hot)
            truth=[qset[(64*j+k)%len(qset)] for k in range(64)]
            requests=[(y,oracle[v][a,y].index(q)) for q in truth for y in [model[v][q][a]]]
            data.append((v,a,requests,truth))
        results={}
        costs={}
        teacher=Control('M',width)
        oracleWeights=[]
        exact=[1]*4
        for _,a0,_,_ in data:
            law0=teacher.predict()
            exact=advance(exact,[row[a0] for row in law0])
            teacher.update(law0,a0)
            teacher.review(False)
            scale=math.gcd(*exact)
            check([x//scale for x in exact]==teacher.w)
            oracleWeights.append((exact,teacher.w,teacher.cap,teacher.hist[:]))
        del teacher
        records={}
        order=['E','Q12','Q16','Q20','R16']
        offset=len(panels)%len(order)
        for mode in order[offset:]+order[:offset]:
            cache={}
            old=None
            last={}
            stat=Counter()
            perf=Counter()
            output=[]
            records[mode]=[]
            limit=2
            q=0 if mode=='E' else 1<<int(mode[1:])
            l=[q//4]*4 if q else [1]*4
            prefix=[]
            wasHold=False
            for j,item in enumerate(data):
                begin=wall()
                t0=cpu()
                v,a,requests,truth=item
                t1=cpu()
                gen=0
                if old!=v:
                    check(authorize(v,tags[v]))
                    stat['epochs']+=1
                    for page_id in actions:
                        if page_id in cache:
                            if mode!='F' and not changed(old,v,page_id):
                                stat['reused']+=1
                                continue
                            del cache[page_id]
                            stat['invalidated']+=1
                        if mode in ('F','D'):
                            stamp=cpu()
                            cache[page_id]=page(v,page_id)
                            gen+=cpu()-stamp
                            stat['generated']+=1
                    old=v
                t2=cpu()
                miss=a not in cache
                if mode not in ('F','D','R'):
                    cap=limit
                    if miss:
                        if len(cache)==cap:
                            del cache[next(iter(cache))]
                            stat['evict']+=1
                        stamp=cpu()
                        cache[a]=page(v,a)
                        gen+=cpu()-stamp
                        stat['generated']+=1
                        stat['regen']+=int(a in last)
                    else:
                        cache[a]=cache.pop(a)
                        stat['hit']+=1
                t3=cpu()
                if mode=='R':
                    answers=[scan(v,a,y,r) for y,r in requests]
                else:
                    b=buckets(v,a,{y for y,r in requests})
                    check(valid(cache[a],a,b))
                    answers=[b[y][r] for y,r in requests]
                    del b
                t4=cpu()
                l=advance(l,likelihood(width,prefix,a))
                if q:l=roundgrid(l,q)
                prefix=(prefix+[a])[-(386 if mode=='R16' else 8):]
                t5=cpu()
                decision=guard(l,prefix,width,q+32,q-1824) if q else select(l,l,prefix,width)
                uncertain=decision is None
                steps=0
                if uncertain and mode=='R16':
                    decision,steps=refine_window(prefix,width)
                if decision is not None:limit=decision
                if mode!='D':
                    while len(cache)>limit:
                        del cache[next(iter(cache))]
                        stat['evict']+=1
                t6=cpu()
                elapsed=wall()-begin
                check(answers==truth)
                output.extend(answers)
                records[mode].append((limit,tuple(cache),stat['generated'],tuple(answers)))
                exact,normalized,goal,tail=oracleWeights[j]
                check(prefix[-8:]==tail)
                if decision is not None:check(decision==goal)
                stat['initialHold']+=int(uncertain)
                stat['hold']+=int(decision is None)
                stat['wrongPoint']+=int(select(l,l,prefix,width)!=goal)
                stat['different']+=int(limit!=goal)
                stat['resumed']+=int(wasHold and decision is not None)
                wasHold=decision is None
                stat['retry']+=int(steps>0)
                stat['steps']+=steps
                stat['stepPeak']=max(stat['stepPeak'],steps)
                stat['windowPeak']=max(stat['windowPeak'],len(prefix))
                serialized=len(compact([[l,prefix],limit]))
                stat['statePeak']=max(stat['statePeak'],serialized)
                stat['bytePeriods']+=serialized
                stat['bitPeak']=max(stat['bitPeak'],max(l).bit_length())
                tag={0:'sync',47:'offset'}.get((j+1)%64)
                if tag:
                    startWall=wall()
                    startCPU=cpu()
                    observed=forecast(l,prefix,width)
                    perf[tag+'CPU']+=cpu()-startCPU
                    perf[tag+'Wall']+=wall()-startWall
                    stat[tag+'Probes']+=1
                err=audit_error(normalized,l,width,tail,q)
                stat['errorPeak']=max(stat['errorPeak'],err)
                stat['errorSum']+=err
                length=32*sum(map(len,cache.values()))
                stat['byteSlots']+=length
                stat['pages']+=len(cache)
                stat['peak']=max(stat['peak'],length)
                perf.update(dict(version=t2-t1,generate=gen,monitor=t3-t2+t6-t5,resolve=t4-t3,predict=t1-t0+t5-t4,
                                 total=t6-t0,wall=elapsed,late=int(elapsed>5000000)))
                perf['max']=max(perf['max'],elapsed)
                perf['evaluation']+=cpu()-t6
            results[mode]=[dict(stat),bf.digest(output)]
            costs[mode]=dict(perf)
        for key in order:
            results[key][0]['cacheDiff']=sum(a0[1]!=b0[1] for a0,b0 in zip(records[key],records['E']))
        for name in order:
            results[name][0]['path']=bf.digest([r[:3] for r in records[name]])
        panels.append([ctx+[env],results,dict(neg)])
        timing.append(costs)
    return count
if __name__=='__main__':
    start=cpu()
    timing=[]
    panels=[]
    root=Path(__file__).parent.parent/'design'
    contexts=json.loads((root/'R85BF_RESULTS_20261217.json').read_text())['panels']
    count=sum(panel(*row['context'],row) for row in contexts)
    check(count==157090 and len(panels)==30)
    prior=json.loads((root/'R85BX_RESULTS_20261218.json').read_text())['panels']
    for (ctx,res,neg),(oldctx,old,oldneg) in zip(panels,prior,strict=True):
        check(ctx==oldctx and neg==oldneg)
        for mode in ['E']:
            check(res[mode][0]['path']==old[mode][0]['path'] and res[mode][1]==old[mode][1])
    print(json.dumps(dict(edges=count,panels=panels,witness=witness()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
