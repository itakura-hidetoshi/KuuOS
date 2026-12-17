"""R85AZ finite test only. No production leases."""
import sys,json,hashlib,itertools
from collections import Counter
from functools import cache
from pathlib import Path
from time import process_time_ns as clock
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ay_candidate import record,check
nodes=range(4)
def obs(i,b):
    return record(b,'I' if i%2 else 'P','full','both')
def shift(i):return 5 if i%2 else 1

def local_table():
    catalog={}
    for i in nodes:
        for b in range(1,256,2):
            log,v=obs(i,b)
            j=shift(i)
            catalog.setdefault((i,log,b&~(1<<j)),{})[(b>>j)&1]=(b,v)
    def consult(i,log,visible):
        g=catalog[i,log,visible]
        if len(set(a[1] for a in g.values()))==1:return (next(iter(g.values()))[1],)*2
        check(len(g)==2)
        return g[0][1],g[1][1]
    return consult

@cache
def assign(arm,t,need,pref,failed):
    grants=[4]*4
    free=set(nodes)-{failed}
    for i in nodes:
        if need[i] and (t+i)%4<2 and i in free:
            grants[i]=i
            free.remove(i)
    unmet=[i for i in nodes if need[i] and grants[i]==4]
    proposals=[]
    if arm=='M':
        options=[sorted(({(i-1)%4,(i+1)%4}&free)|{4}) for i in unmet]
        possible=[]
        for match in itertools.product(*options):
            used=[p for p in match if p!=4]
            if len(set(used))==len(used):
                v=grants.copy()
                for i,p in zip(unmet,match):v[i]=p
                possible.append(v)
        grants=min(possible,key=lambda v:(v.count(4),v))
    if arm in ('L','F'):
        for i in unmet:proposals.append((i,(i+pref[i])%4))
        for p in free:
            senders=[i for i,q in proposals if q==p]
            if senders:grants[min(senders,key=lambda i:(i-t)%4)]=p
    return tuple(grants),tuple(proposals)

def revise(arm,grants,proposals,pref):
    d=list(pref)
    if arm=='L':
        for i,p in proposals:
            if grants[i]==4:d[i]=-d[i]
    return tuple(d)

def main():
    start=clock()
    consult=local_table()
    stats={}
    traces=hashlib.sha256()
    paired={}
    witnesses={}
    for seed in range(128):
        clean=[]
        for env in ['clean','failure']:
            last={k:(4,)*4 for k in 'LFCMNR'}
            direction={k:(1,)*4 for k in last}
            for t in range(12):
                phase=t//4
                failed=1 if env=='failure' and phase==1 else -1
                tapes=[1+2*((seed+17*i+13*(t//3))%128) for i in nodes]
                info=[obs(i,b) for i,b in enumerate(tapes)]
                choices=[consult(i,info[i][0],b&~(1<<shift(i))) for i,b in enumerate(tapes)]
                need=tuple(x!=y for x,y in choices)
                for i in nodes:
                    if need[i]:
                        a=tapes[i]&~(1<<shift(i))
                        z=a|(1<<shift(i))
                        check(obs(i,a)[0]==obs(i,z)[0] and obs(i,a)[1]!=obs(i,z)[1])
                        witnesses[str(i)+'/'+str(a)]=[a,z]
                answers={}
                for arm,old in list(last.items()):
                    key=f'{env}/{phase}/{arm}'
                    r=stats.setdefault(key,Counter())
                    pref=direction[arm]
                    if arm=='R':
                        g,msg,bits=clean[t]
                    else:
                        if arm=='N':g,msg=(4,)*4,()
                        else:g,msg=assign(arm,t,need,pref,failed)
                        bits=tuple((tapes[i]>>shift(i))&1 if g[i]!=4 else None for i in nodes)
                    if arm=='L' and env=='clean':clean.append((g,msg,bits))
                    if arm=='R' and env=='clean':check((g,msg,bits)==clean[t])
                    if arm!='R':check(failed not in g)
                    check(all(g.count(j)<=1 for j in nodes))
                    check(all(p==4 or (need[i] and (p==i or (p-i)%2)) for i,p in enumerate(g)))
                    nxt=revise('L' if arm=='R' else arm,g,msg,pref)
                    direction[arm]=nxt
                    last[arm]=g
                    result=[]
                    for i,(left,right) in enumerate(choices):
                        bit=bits[i]
                        ans=(left if not need[i] else -1 if bit is None else choices[i][bit])
                        check(ans==-1 or ans==info[i][1])
                        result.append(ans)
                        if arm=='L' and bit is not None:
                            r['flip_wrong' if choices[i][1-bit]!=info[i][1] else 'flip_same']+=1
                    answers[arm]=result
                    own=sum(p==i for i,p in enumerate(g))
                    peer=sum(p!=4 and p!=i for i,p in enumerate(g))
                    r.update(sites=4,requests=sum(need),correct=4-result.count(-1),
                             hold=result.count(-1),errors=0,service=own+peer,self_use=own,
                             peer=peer,proposals=len(msg) if arm!='R' else 0,
                             remote_replies=peer if arm!='R' else 0,failed_replay=g.count(failed),
                             wake=sum(p in g and p not in old for p in nodes),
                             sleep=sum(p not in g and p in old for p in nodes),
                             recycle=sum(p in g and p in old and g.index(p)!=old.index(p) for p in nodes),
                             new=sum(p!=4 and p!=i and old[i]!=p for i,p in enumerate(g)),
                             release=sum(p!=4 and p!=i and g[i]!=p for i,p in enumerate(old)),
                             reuse=sum(p!=4 and p!=i and old[i]==p for i,p in enumerate(g)),
                             reverse=sum(a!=b for a,b in zip(nxt,pref)))
                    traces.update(str((seed,t,key,choices,g,msg,bits,nxt,result)).encode())
                for arm in 'FCMR':
                    pair=paired.setdefault(f'{env}/{phase}/L-{arm}',Counter())
                    for a,b in zip(answers['L'],answers[arm]):
                        pair['gain' if a>b else 'loss' if b>a else 'tie']+=1
                if env=='clean':check(answers['L']==answers['R'] and direction['L']==direction['R'])
                check(answers['M'].count(-1)<=answers['L'].count(-1))
    for r in stats.values():
        check(r['requests']==4*(2*64+2*16) and r['sites']==2048 and r['requests']==r['hold']+r['service'])
    out=dict(phases=stats,pairs=paired,witnesses=witnesses,trace=traces.hexdigest())
    print(json.dumps(out,sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=clock()-start)))

if __name__=='__main__':main()
