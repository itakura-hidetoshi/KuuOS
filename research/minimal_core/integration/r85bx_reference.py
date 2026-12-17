"""R85BX. Frozen R85BF reachability prefix and imported refinement."""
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
        from functools import reduce
        divisor=reduce(math.gcd,scaled)
        self.w=list(map(lambda x:x//divisor,scaled))
        self.hist.append(a)
        self.hist=self.hist[-8:]
        self.tick+=1
        return post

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

def enclose(l,u,e,b):
    q=1
    while max(u)>=q*(2**b):q*=2
    return [x//q for x in l],[-(-x//q) for x in u],e+q.bit_length()-1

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

def replay(h,k):
    x=[1]*4
    tail=[]
    for a in h:
        x=advance(x,likelihood(k,tail,a))
        tail=(tail+[a])[-2:]
    return x

def decideBox(l,u,e,b,h,k):
    cap=select(l,u,h,k)
    if cap is not None:return cap,l,u,e,0
    x=replay(h,k)
    limit=select(x,x,h,k)
    return limit,*enclose(x,x,0,b),len(h)

def probes():
    check(test([1,3,1,1],[1,3,1,1],1) is True)
    check(test([1,2,1,1],[1,2,1,1],1) is False)
    check(test([1,2,1,1],[1,3,1,1],1) is None)
    for k in [9,13]:
        h=[0,1,0,1]
        c,l,u,e,r=decideBox([0]*4,[2**100]*4,0,12,h,k)
        x=replay(h,k)
        check(r==4 and c==select(x,x,h,k) and all(l[i]<<e<=x[i]<=u[i]<<e for i in range(4)))
    return 5

def forecast(w,h,k):
    return [sum(x*y for x,y in zip(w,likelihood(k,h,a))) for a in range(k)]

LAW='BU-share-1-8'
def pack(k,end,x,tail):
    raw=json.dumps([LAW,k,end,x,tail],separators=(',',':')).encode()
    return (raw,bytes(bytearray(raw)),hashlib.sha256(raw).digest())

def loadcut(cp,k,end,law=LAW):
    raw=next((r for r in cp[:2] if hashlib.sha256(r).digest()==cp[-1]),None)
    if raw is None:return None
    record=json.loads(raw.decode())
    return tuple(record[3:]) if record[:3]==[law,k,end] else None

def recover(cp,k,end,suffix):
    if cp is None:
        check(end==0)
        x,tail=[1]*4,[]
    else:
        value=loadcut(cp,k,end)
        check(value is not None)
        x,tail=value
    seq=tail+suffix
    for j in range(len(tail),len(seq)):
        row=likelihood(k,seq[max(0,j-2):j],seq[j])
        x=advance(x,row)
    return x,seq[-8:]

def savecut(cp,k,end,suffix,recent):
    x,h=recover(cp,k,end,suffix)
    check(h==recent)
    at=end+len(suffix)
    new=pack(k,at,x,h)
    check(loadcut(new,k,at)==(x,h))
    check(loadcut((new[1],new[0],new[2]),k,at)==(x,h))
    return new

def faults(cp,k,at,x,h):
    a,b,d=cp
    corrupt=bytes([a[0]^1])+a[1:]
    check(loadcut(cp,k,at)==(x,h))
    check(loadcut((corrupt,b,d),k,at)==(x,h))
    check(loadcut((corrupt,corrupt,d),k,at) is None)
    check(loadcut(cp,k,at,LAW+'-changed') is None)
    check(loadcut(cp,k,at-1) is None)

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
        order=['D','M','W','E','I12','C32','C128','C256']
        offset=len(panels)%len(order)
        for mode in order[offset:]+order[:offset]:
            cache={}
            old=None
            last={}
            stat=Counter()
            perf=Counter()
            output=[]
            ctl=Control(mode,width) if mode=='M' else None
            records[mode]=[]
            limit=2
            recent=[]
            period=int(mode[1:]) if mode.startswith('C') else 0
            bits=12 if period or mode=='I12' else 0
            cp=None
            endcut=0
            l=u=[1]*4
            exponent=0
            prefix=[]
            sparse=bits>0 or mode=='E'
            low=set()
            trace=[]
            for j,item in enumerate(data):
                saved=False
                begin=wall()
                t0=cpu()
                if ctl:
                    w=ctl.w
                    law=ctl.predict()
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
                if ctl:
                    raw=ctl.update(law,a)
                elif sparse:
                    weights=likelihood(width,recent if period else prefix,a)
                    if bits:
                        if period:recent=(recent+[a])[-8:]
                        prefix.append(a)
                        l,u,exponent=enclose(advance(l,weights),advance(u,weights),exponent,bits)
                    else:
                        prefix=(prefix+[a])[-8:]
                        l=u=advance(l,weights)
                t5=cpu()
                if ctl:
                    reviewed=ctl.review(miss)
                    limit=ctl.cap
                elif sparse:
                    if bits:
                        if period:
                            limit=select(l,u,recent,width)
                            steps=0
                            if limit is None:
                                full,h0=recover(cp,width,endcut,prefix)
                                limit=select(full,full,h0,width)
                                l,u,exponent=enclose(full,full,0,bits)
                                steps=len(prefix)
                                del full,h0
                            if (j+1)%period==0:
                                ts=cpu()
                                cp=savecut(cp,width,endcut,prefix,recent)
                                endcut=j+1
                                stat['saveSteps']+=len(prefix)
                                prefix=[]
                                saved=True
                                perf['checkpoint']+=cpu()-ts
                        else:
                            limit,l,u,exponent,steps=decideBox(l,u,exponent,bits,prefix,width)
                    else:
                        limit=select(l,l,prefix,width)
                        steps=0
                elif mode=='W':
                    recent.append(a)
                    if len(recent)>8:recent.pop(0)
                    size=len(Counter(recent))
                    limit=width if size>=5 else 4 if size>=3 else 2
                if mode!='D':
                    while len(cache)>limit:
                        del cache[next(iter(cache))]
                        stat['evict']+=1
                t6=cpu()
                elapsed=wall()-begin
                check(answers==truth)
                output.extend(answers)
                records[mode].append((limit,tuple(cache),stat['generated'],tuple(answers)))
                if mode=='W' or sparse:
                    state=recent if mode=='W' else [l,u,exponent,prefix] if bits else [l,prefix]
                    snap=0
                    if period:
                        snap=sum(map(len,cp)) if cp else 0
                        state=[state,recent,endcut]
                        stat['snapshotPeak']=max(stat['snapshotPeak'],snap)
                        stat['snapshotPeriods']+=snap
                    stat['statePeak']=max(stat['statePeak'],len(compact([state,limit]))+snap)
                    del state
                    stat['up']+=int(limit>cap)
                    stat['down']+=int(limit<cap)
                if sparse or ctl:
                    exact,normalized,goal,tail=oracleWeights[j]
                    check(limit==goal)
                    if period:
                        check(endcut+len(prefix)==j+1 and recent==tail)
                        stat['suffixPeak']=max(stat['suffixPeak'],len(prefix))
                        if saved:
                            fs=cpu()
                            faults(cp,width,j+1,exact,tail)
                            perf['faultCPU']+=cpu()-fs
                            stat['saves']+=1
                            stat['bitPeak']=max(stat['bitPeak'],max(exact).bit_length())
                            stat['released']=max(0,endcut-8)
                    if sparse:
                        check(all((l[i]<<exponent)<=exact[i]<=(u[i]<<exponent) for i in range(4)))
                        stat['fallback']+=int(steps>0)
                        stat['replayed']+=steps
                        stat['prefixPeak']=max(stat['prefixPeak'],len(compact(prefix)))
                    if (j+1)%64 in (0,47):
                        tag='sync' if (j+1)%64==0 else 'offset'
                        stWall=wall()
                        stamp=cpu()
                        if period:
                            state0,h0=recover(cp,width,endcut,prefix)
                        else:
                            state0=replay(prefix,width) if bits else l if sparse else ctl.w
                            h0=prefix if sparse else ctl.hist
                        observed=forecast(state0,h0,width)
                        duration=cpu()-stamp
                        perf[tag+'Wall']+=wall()-stWall
                        perf[tag+'CPU']+=duration
                        expectedLaw=forecast(normalized,tail,width)
                        check(all(x*sum(expectedLaw)==y*sum(observed) for x,y in zip(observed,expectedLaw)))
                        stat[tag+'Probes']+=1
                        stat[tag+'Steps']+=len(prefix) if bits else 0
                        del state0,h0,observed,expectedLaw
                if a in last:stat['gapSum']+=j-last[a]
                last[a]=j
                if ctl:
                    correct=score(stat,w,law,a,raw)
                    trace.append((ctl.cap,correct))
                    stat['up']+=int(ctl.cap>cap)
                    stat['down']+=int(ctl.cap<cap)
                    stat['sleep']+=int(not reviewed)
                    stat['suspended']+=sum(int(mode=='S' and j%8!=0 and i>0 and 16*x<sum(w)) for i,x in enumerate(w))
                    for i,x in enumerate(ctl.w):
                        if 16*x<sum(ctl.w):low.add(i)
                        if i in low and 2*x>=sum(ctl.w):
                            low.remove(i)
                            stat['return'+str(i)]+=1
                    stat['statePeak']=max(stat['statePeak'],len(compact(vars(ctl))))
                length=32*sum(map(len,cache.values()))
                stat['byteSlots']+=length
                stat['pages']+=len(cache)
                stat['peak']=max(stat['peak'],length)
                perf.update(dict(version=t2-t1,generate=gen,monitor=t3-t2+t6-t5,resolve=t4-t3,predict=t1-t0+t5-t4,
                                 total=t6-t0,wall=elapsed,late=int(elapsed>5000000)))
                perf['max']=max(perf['max'],elapsed)
                perf['evaluation']+=cpu()-t6
            if ctl:
                changes=switches.get(env,[])+[(512,None)]
                for (start0,target),(stop,_) in zip(changes,changes[1:]):
                    for key,fn in [('cap',lambda x:x[0]==target),('top',lambda x:x[1])]:
                        stat[key+str(start0)]=next((j-start0 for j in range(start0,stop) if fn(trace[j])),-1)
            results[mode]=[dict(stat),bf.digest(output)]
            costs[mode]=dict(perf)
        check(all(records[x]==records['M'] for x in ['E','I12','C32','C128','C256']))
        for name in order:
            results[name][0]['path']=bf.digest([r[:3] for r in records[name]])
        results['W'][0]['different']=sum(x[0]!=y[0] for x,y in zip(records['W'],records['M']))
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
    prior=json.loads((root/'R85BU_RESULTS_20261218.json').read_text())['panels']
    for (context,result,negative),(ctx,old,neg) in zip(panels,prior,strict=True):
        check(context==ctx and negative==neg)
        for mode in ['M','D']:
            source,answer=old[mode]
            check(answer==result[mode][1] and all(result[mode][0][k]==v for k,v in source.items()))
    previous=json.loads((root/'R85BV_RESULTS_20261218.json').read_text())['panels']
    for (ctx,res,neg),(oldctx,old,oldneg) in zip(panels,previous,strict=True):
        check(ctx==oldctx and neg==oldneg)
        for mode in ['M','W','D']:
            check(res[mode][0]['path']==old[mode][0]['path'])
        check(res['W'][0]['different']==old['W'][0]['different'])
    original=json.loads((root/'R85BW_RESULTS_20261218.json').read_text())['panels']
    for (ctx,res,neg),(oldctx,old,oldneg) in zip(panels,original,strict=True):
        check(ctx==oldctx and neg==oldneg)
        for mode in ['E','I12','M','D','W']:
            check(res[mode][0]['path']==old[mode][0]['path'])
        for mode in ['C32','C128','C256']:
            z=res[mode][0]
            check(z['released']==504 and z['saves']==512//int(mode[1:]))
            check(z['fallback']==old['I12'][0]['fallback'])
    print(json.dumps(dict(edges=count,panels=panels,probes=probes()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
