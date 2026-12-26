"""R85CT on the pinned CS harness. Stress and normal runs stay distinct."""
from pathlib import Path
import sys,os,resource,time,json
from itertools import product
ref=sys.argv[1]
root=Path(__file__).parent
source=(root/'r85cs_trial.py').read_text().split('codes=set()')[0]
exec(source)
# Save the inherited function before changing the instrumented source.
original=loop
patch('        rules={}', '''        rules={}
        seenAt={}
        intervals={}
        previousEpoch=-1''')
patch('''                for key,(_,when) in list(rules.items()):
                    if t-when>=32:
                        del rules[key]
                        z['retire']+=1''','''                current=min(t,1023)//128
                if current!=previousEpoch:
                    z['revoked']+=len(rules)
                    rules.clear()
                    seenAt.clear()
                    intervals.clear()
                    previousEpoch=current
                for key,(_,when,ttl,tag) in list(rules.items()):
                    if t-when>=ttl:
                        del rules[key]
                        z['retire']+=1''')
patch('''                    if skip in rules:
                        on=rules[skip][0]
                        z['reuse']+=1
                    else:
                        on=decide('joint',w,skip)
                        z['create']+=1
                    check(on==(skip==3))
                    rules[skip]=(on,t)''','''                    last=seenAt.get(skip)
                    if skip in rules:
                        on,_,_,version=rules[skip]
                        check(version==epoch)
                        z['reuse']+=1
                    else:
                        on=decide('joint',w,skip)
                    check(on==(skip==3))
                    if last is not None:
                        gap0=t-last
                        old=intervals.get(skip,gap0)
                        avg=(old+gap0+1)//2
                        intervals[skip]=avg
                        ttl=min(64,max(2,2*avg))
                        if skip not in rules:z['create']+=1
                        elif rules[skip][2]!=ttl:z['retune']+=1
                        if skip in rules or gap0<=2*old:
                            rules[skip]=(on,t,ttl,epoch)
                        else:
                            z['create']-=1
                            z['hold']+=1
                    seenAt[skip]=t''')
patch("                opts[t]=[t%4] if t%3==0 else [t%4,(t+1)%4]","                opts[t]=[0] if stress and t>=992 else ([t%4] if t%3==0 else [t%4,(t+1)%4])")
patch("queue(t+1+mix(seed,k,t)%5,k,'ask')","queue(t+(5 if stress and t>=992 else 1+mix(seed,k,t)%5),k,'ask')")
patch('                    locks[i]=k','''                    check(all(b<i for b,u in locks.items() if u==k))
                    locks[i]=k''')
patch('            if audit and mode',"""            if audit and mode=='auto':
                check(all(e[0]>t for e in pending))
                check(all(sum(1 for e in pending if e[1]==k)==1 for k in set(locks.values())))
            if audit and mode""")
exec(compile(src,'R85CT','exec'))
adaptive=loop
stress=False
codes=set()
rows=[]
traces=set()
compactMode=True
audit=False
original('ideal')
audit=True
base=original('auto','learn')
prior=rows[:]
rows.clear()
fresh=adaptive('auto','learn')
check(base['trace']==fresh['trace'] and prior==rows)
stress=True
rows.clear()
traces.clear()
heavy=adaptive('auto','learn')
check(heavy['done']==heavy['issued']==heavy['replay'])
# Targeted queue snapshot. Slot 0 exits just before an old reservation.
# Same exit/ask/reserve/put implementation as in the stress loop.
begin=src.index('def loop(')
setup=src[begin:src.index('        for t in range(1536):',begin)].replace('def loop(','def fixture(')
ops=src[src.index('            for i,k in enumerate(slots):',begin):src.index('            for source in range(3):',begin)]
exec(compile(setup+"""
        slots[0]=0
        ends[0]=1032
        stamps={0:7,1:7}
        opts={0:[0,1],1:[0]}
        epoch=7
        cut=False
        queue(1032,1,'reserve',(((0,0,1),(1,None,0)),0))
        log=[]
        for t in range(1032,1040):
            prior=written
"""+ops+"""
            log.append((written-prior,max(locks,default=-1)))
        return log
""",'fixture','exec'))
snap=fixture('auto')
check(snap==[(1,-1)]+[(0,-1)]*5+[(0,0),(1,-1)])
verifyGap([i for _,i in snap[1:-1]])

stressRows=hashlib.sha256(str(rows).encode()).hexdigest()
stress=False
def no_go():
    z=Counter()
    for f in product(range(2),repeat=4):
        for a in product(range(2),repeat=4):
            def works(obs,n):
                return any(all(d[j]==a[i] for i,j in enumerate(obs)) for d in product(range(2),repeat=n))
            conflict=any(f[i]==f[j] and a[i]!=a[j] for i,j in product(range(4),repeat=2))
            check(works(f,2)!=conflict)
            z['conflicts']+=conflict
            if conflict:
                for g in product(range(2),repeat=2):
                    check(not works([g[x] for x in f],2))
                    z['post']+=1
            for e in product(range(2),repeat=4):
                ok=works([2*x+y for x,y in zip(f,e)],4)
                check(ok==all(f[i]!=f[j] or a[i]==a[j] or e[i]!=e[j] for i,j in product(range(4),repeat=2)))
                z['rescued']+=conflict and ok
                z['pairs']+=1
    return z
def split():
    A='1011110000000'
    B='1011101110000000'
    def reach(s,w):
        for b in w:s=move(s,b,exact(s))
        return s
    p=reach((1,1,1,0),'110'*8)
    x=reach(p,A[:-1])
    y=reach(p,B[:-1])
    check(move(x,0,exact(x))==reach(p,A) and move(y,0,exact(y))==reach(p,B))
    layer=[(x,y,'')]
    for d in range(16):
        nxt=[]
        for u,v,w in layer:
            a=exact(u)
            if a!=exact(v):
                check(d==15 and w[0]=='1')
                return w
            for b in range(1+int(a)):nxt.append((move(u,b,a),move(v,b,a),w+str(b)))
        layer=nxt
    raise ValueError
def tailgrid():
    a,b='1011110000000','1011101110000000'
    def run(h):
        s=(1,1,1,0)
        for c in h:s=move(s,c,exact(s))
        return exact(s)
    z=Counter()
    for n,m in product(range(6,13),repeat=2):
        if n==m:continue
        w=('000111000000000110111101011100' if n<8 else
           '0000000110110101110111011101100' if n<10 else '000111110011110111001101101010')
        check(run('110'*n+a+w)!=run('110'*m+b+w))
        z[len(w)]+=1
    return z
keys='done replay wait actualWrites conflicts trace last create reuse retire retune revoked hold maxNanoReplay maxNanoFree'.split()
small=lambda r:{k:r.get(k,0) for k in keys}
print(json.dumps(dict(fixture=snap,base=small(base),fresh=small(fresh),stress=small(heavy),stressRows=stressRows,
    gaps=sorted(traces),noGo=no_go(),predecessor=split(),asymmetric=tailgrid()),sort_keys=True))
