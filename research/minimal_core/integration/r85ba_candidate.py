"""Research-only four-node intervention. No authority or live sensors."""
import sys,json,hashlib
from pathlib import Path
from time import process_time_ns
from collections import Counter,defaultdict
from functools import cache
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85az_candidate import local_table,assign,obs,shift,check,nodes

arms=('L','F','M','E1','E2','E4','E8','R','D')

# Clock stamps of last requests. Only the requester's local feedback is retained.
def initial():
    return ((1,None),)*4

def prepare(a,t,state):
    p=[]
    cleared=[]
    for i,(d,stamp) in enumerate(state):
        if a.startswith('E') and d==-1 and t-stamp>int(a[1:]):
            d=1
            cleared.append(i)
        p.append(d)
    return tuple(p),tuple(cleared)

def update(a,t,state,p,offers,first,total):
    out=[(x,state[i][1]) for i,x in enumerate(p)]
    for i,q in offers:
        reverse=first[i]==4 and a!='F' and not (a=='D' and total[i]==4)
        out[i]=(-p[i] if reverse else p[i],t)
    return tuple(out)

def second(t,offers,first,failed):
    left=set(nodes)-set(first)-{failed}
    retry=tuple((i,(q+2)%4) for i,q in offers if first[i]==4)
    v=list(first)
    for j in left:
        senders=[i for i,p in retry if p==j]
        if senders:v[min(senders,key=lambda i:(i-t)%4)]=j
    return tuple(v),retry

def main():
    start=process_time_ns()
    consult=local_table()
    metrics=defaultdict(Counter)
    paired=defaultdict(Counter)
    events=hashlib.sha256()
    cases=[]
    recovered=Counter()
    prefix=Counter()
    for seed in range(128):
        history={}
        for env in ('clean','return','persist'):
            state={a:initial() for a in arms}
            prev={a:(4,)*4 for a in arms}
            sight=[]
            first_seen=False
            for t in range(12):
                failed=1 if t>=4 and (env=='persist' or env=='return' and t<8) else -1
                b=[1+2*((seed+17*i+13*(t//3))%128) for i in nodes]
                log,truth=zip(*(obs(i,b[i]) for i in nodes))
                visible=[b[i]&~(1<<shift(i)) for i in nodes]
                decoder=[consult(i,log[i],visible[i]) for i in nodes]
                need=tuple(x!=y for x,y in decoder)
                results={}
                for a in arms:
                    p,removed=prepare(a,t,state[a])
                    g,msg=assign(a if a in ('M','F') else 'L',t,need,p,failed)
                    total,retry=second(t,msg,g,failed) if a in ('R','D') else (g,())
                    check(failed not in total)
                    check(all(total.count(i)<=1 and (g[i]==4 or total[i]==g[i]) for i in nodes))
                    check(all(g[i]==4 and (i,(q+2)%4) in msg for i,q in retry))
                    check(all(j==4 or (need[i] and (j==i or (j-i)%2)) for i,j in enumerate(total)))
                    state[a]=update(a,t,state[a],p,msg,g,total)
                    ans=tuple(decoder[i][0] if not need[i] else -1 if total[i]==4
                              else decoder[i][b[i]>>shift(i)&1] for i in nodes)
                    check(all(v==-1 or v==truth[i] for i,v in enumerate(ans)))
                    results[a]=ans
                    rec=(log,visible,p,removed,g,msg,retry,total,ans)
                    if a=='L':
                        baseline=(p,g,msg)
                        if env=='return':history[t]=rec
                        if env=='persist' and t<8:check(rec==history[t])
                        if env=='persist' and t==8:
                            check(failed==1 and history[t][:3]==rec[:3])
                            prefix['same_pre8']+=1
                        if env!='clean' and not first_seen:
                            sight.append((log[0],visible[0],p[0],dict(msg).get(0)))
                            if t>=8 and 0 in dict(msg):first_seen=True
                            else:sight.append((total[0],ans[0]))
                    if a=='R':check(baseline==(p,g,msg))
                    r=metrics[f'{env}/{t//4}/{a}']
                    old=prev[a]
                    extra=sum(j==4 and k!=4 for j,k in zip(g,total))
                    r.update(sites=4,need=sum(need),correct=4-ans.count(-1),hold=ans.count(-1),
                        first=len(msg),denials=sum(g[i]==4 for i,q in msg),retry=len(retry),
                        rescued=extra,retry_failed=len(retry)-extra,
                        remote=sum(j!=4 and j!=i for i,j in enumerate(total)),
                        active=4-total.count(4),wakes=sum(i in total and i not in old for i in nodes),
                        sleeps=sum(i in old and i not in total for i in nodes),
                        resets=len(removed),reverse_memory=p.count(-1),errors=0)
                    prev[a]=total
                    events.update(str((seed,env,t,a,rec)).encode())
                check(all(results['M'].count(-1)<=v.count(-1) for v in results.values()))
                for a,v in results.items():
                    for i,(base,new) in enumerate(zip(results['L'],v)):
                        label='gain' if new>base else 'loss' if new<base else 'tie'
                        paired[f'{env}/{t//4}/{a}'][label]+=1
                        if a=='R':check(label!='loss')
                if env=='clean':history['clean',t]=results['L']
                if env=='return' and t>=8:
                    for i,(normal,current) in enumerate(zip(history['clean',t],results['L'])):
                        if normal!=current:
                            check(normal!=-1 and current==-1)
                            cases.append([seed,t,i])
                            for a in arms:recovered[a]+=int(results[a][i]!=-1)
            if env=='return':prior=(sight,first_seen)
            if env=='persist':
                check(prior==(sight,first_seen))
                prefix['proposal' if first_seen else 'censored']+=1
    check(cases==[[5+16*k,10,0] for k in range(8)])
    for k,r in metrics.items():
        check(r['need']==640 and r['sites']==2048 and r['active']+r['hold']==640)
    print(json.dumps(dict(metrics=metrics,pairs=paired,cases=cases,recovered=recovered,
                    prefix=prefix,trace=events.hexdigest()),sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=process_time_ns()-start)))

if __name__=='__main__':main()
