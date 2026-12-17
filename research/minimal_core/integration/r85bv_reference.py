"""R85BV. Frozen R85BF reachability prefix and imported refinement."""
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

def finite():
    alphabet=range(3)
    windows=list(product(alphabet,repeat=4))
    index={x:i for i,x in enumerate(windows)}
    def classify(x):return 2 if len(set(x))<=2 else 4
    sizes=[]
    for depth in range(5):
        suffixes=[w for n in range(depth+1) for w in product(alphabet,repeat=n)]
        groups={}
        labels=[]
        for x in windows:
            key=tuple(classify((x+w)[-4:]) for w in suffixes)
            labels.append(groups.setdefault(key,len(groups)))
        sizes.append(len(groups))
        if depth>0 and sizes[-1]==sizes[-2]:
            sizes.pop()
            break
    exhaustive={tuple(classify((x+w)[-4:]) for n in range(5)
                 for w in product(alphabet,repeat=n)) for x in windows}
    check(len(exhaustive)==sizes[-1])
    age=lambda x:tuple(x[::-1].index(i) if i in x else 4 for i in alphabet)
    check(all(labels[i]==labels[j] for i,x in enumerate(windows)
              for j,y in enumerate(windows) if age(x)==age(y)))
    witness=next([x,y,a,classify(x),classify(x[1:]+(a,)),classify(y[1:]+(a,))]
                 for x in windows for y in windows for a in alphabet
                 if len(set(x))==len(set(y)) and classify(x[1:]+(a,))!=classify(y[1:]+(a,)))
    return dict(windows=len(windows),counts=len(set(len(set(x)) for x in windows)),
                ages=len(set(map(age,windows))),sizes=sizes,partition=labels,witness=witness)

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
        startTape=cpu()
        teacher=Control('M',width)
        tape=[]
        for _,a0,_,_ in data:
            teacher.update(teacher.predict(),a0)
            teacher.review(False)
            tape.append(teacher.cap)
        tapeCost=cpu()-startTape
        del teacher
        records={}
        order=['D','L2','M','P','W','C']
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
            ages={} 
            if mode=='P':
                perf['tapeBuild']=tapeCost
                stat['tapeBytes']=len(compact(tape))
            low=set()
            trace=[]
            for j,item in enumerate(data):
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
                    for u in actions:
                        if u in cache:
                            if mode!='F' and not changed(old,v,u):
                                stat['reused']+=1
                                continue
                            del cache[u]
                            stat['invalidated']+=1
                        if mode in ('F','D'):
                            stamp=cpu()
                            cache[u]=page(v,u)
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
                t5=cpu()
                if ctl:
                    reviewed=ctl.review(miss)
                    limit=ctl.cap
                elif mode=='P':
                    limit=tape[j]
                elif mode=='W':
                    recent.append(a)
                    if len(recent)>8:recent.pop(0)
                    size=len(Counter(recent))
                    limit=width if size>=5 else 4 if size>=3 else 2
                elif mode=='C':
                    for key in list(ages):
                        ages[key]+=1
                        if ages[key]==8:del ages[key]
                    ages[a]=0
                    limit=width if len(ages)>4 else 4 if len(ages)>2 else 2
                if mode in ('M','P','W','C'):
                    while len(cache)>limit:
                        del cache[next(iter(cache))]
                        stat['evict']+=1
                t6=cpu()
                elapsed=wall()-begin
                check(answers==truth)
                output.extend(answers)
                records[mode].append((limit,tuple(cache),stat['generated'],tuple(answers)))
                if mode in ('W','C','P'):
                    state=recent if mode=='W' else ages if mode=='C' else j
                    stat['statePeak']=max(stat['statePeak'],len(compact([state,limit])))
                    stat['up']+=int(limit>cap)
                    stat['down']+=int(limit<cap)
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
        check(records['M']==records['P'] and records['W']==records['C'])
        check([r[0] for r in records['M']]==tape)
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
        for mode in ['M','D','L2']:
            source,answer=old[mode]
            check(answer==result[mode][1] and all(result[mode][0][k]==v for k,v in source.items()))
    print(json.dumps(dict(edges=count,panels=panels,finite=finite()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,phases=timing)))
