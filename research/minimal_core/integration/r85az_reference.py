"""R85AZ finite test only. No production leases."""
import sys,json,hashlib,itertools
from collections import Counter
from functools import cache
from pathlib import Path
from time import process_time_ns as clock
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ay_reference import record,check
nodes=range(4)
def obs(i,b):
    return record(b,'I' if i%2 else 'P','full','both')
def shift(i):return 5 if i%2 else 1

def local_table():
    @cache
    def consult(i,log,visible):
        replies={}
        for bit in (0,1):
            key,value=obs(i,visible+bit*2**shift(i))
            if key==log:replies[bit]=value
        check(bool(replies))
        if len(replies)<2:return (list(replies.values())[0],)*2
        return tuple(replies.values())
    return consult

@cache
def assign(arm,t,need,pref,failed):
    v=[i if need[i] and (i+t)%4 in (0,1) and failed!=i else 4 for i in nodes]
    todo={i for i in nodes if need[i] and v[i]==4}
    offers={}
    if arm=='M':
        def visit(rest,current):
            if not rest:return tuple(current)
            i=min(rest)
            choices=[visit(rest-{i},current)]
            for q in nodes:
                if (q-i)%2 and q!=failed and q not in current:
                    nxt=current.copy()
                    nxt[i]=q
                    choices.append(visit(rest-{i},nxt))
            return min(choices,key=lambda a:(a.count(4),a))
        v=visit(todo,v)
    if arm in ['L','F']:
        for offset in nodes:
            i=(t+offset)%4
            if i in todo:
                p=(i+pref[i])%4
                offers[i]=p
                if p not in v and p!=failed:v[i]=p
    return tuple(v),tuple(sorted(offers.items()))

def revise(arm,grants,proposals,pref):
    losers={i for i,p in proposals if grants[i]!=p}
    return tuple(-u if arm=='L' and i in losers else u for i,u in enumerate(pref))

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
