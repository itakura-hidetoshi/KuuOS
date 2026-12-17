"""R85AX bounded experiments. External evaluation only."""
import sys,json,hashlib
from pathlib import Path
from itertools import combinations
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aw_reference import world,route,advance,predict,score,canonical,check

def cover():
    panels={}
    for mode in 'PSI':
        for layout in ['full','noMask','tick','noY']:
            for target in ['Y','S','both']:
                log={}
                values={}
                for b in range(1,256,2):
                    t,m,_=route(b,mode)
                    y=(b>>1)&1
                    log[b]=(t,m if layout in ('full','noY') else None,
                            y if layout in ('full','noMask') and 0<t<=4 else None)
                    timeout=int(route(b,'S')[0]==0)
                    values[b]={'Y':y,'S':timeout,'both':(y,timeout)}[target]
                bad,count=solve(log,values)
                good=[k for k in range(128) if k not in bad]
                minimal=[k for k in good if not any(j!=k and j&k==j for j in good)]
                check(127 in good)
                for k,(x,y) in bad.items():
                    check(log[x]==log[y] and values[x]!=values[y] and not ((x^y)&(k<<1)))
                panels[mode+'/'+layout+'/'+target]=dict(ambiguous=count,
                    minimum=min(k.bit_count() for k in minimal),minimal=minimal,
                    failed=bad,successful=good)
    return panels

def solve(log,values):
    pairs=[(a,b) for a,b in combinations(sorted(log),2)
           if log[a]==log[b] and values[a]!=values[b]]
    bad={}
    for a,b in pairs:
        free=127^((a^b)>>1)
        k=free
        while True:
            bad.setdefault(k,(a,b))
            if k==0:break
            k=(k-1)&free
    return bad,len({b for pair in pairs for b in pair})

def run(raw):
    labels=[None if b%2==0 else b//2%2 for b in raw]
    states=[(1,1,1)]
    for y in labels:states.append(advance(states[-1],y,1))
    starts=[(n,j) for n in range(1,81) for j in range(3)
            if states[n][j]*16<sum(states[n])]
    if not starts:return None
    n,j=min(starts)
    alt=list(states[n])
    alt[j]=0
    path=[canonical(alt)]
    for y in labels[n:n+16]:path.append(advance(path[-1],y,1))
    wake=next((h for h in range(1,17) if states[n+h][j]*2>=sum(states[n+h])),0)
    def result(state,controller,idx):
        a='PSI'[(controller[2]>controller[0])*2+(controller[0]>controller[2])]
        t,mask,reads=route(raw[idx],a)
        p=predict(state)
        loss=0 if labels[idx] is None else score(p,labels[idx])
        return [raw[idx]%2,loss,int(not t),bin(mask).count('1'),reads,a,mask,t,str(p)]
    rows=[]
    for h in range(16):
        k=n+h
        u,v=states[k],path[h]
        rows.append([raw[k],[result(u,u,k),result(v,v,k),result(u,v,k)],states[k+1],path[h+1]])
    return n,j,wake,rows

def replay():
    data={}
    for law in ['111','222','333','131','313']:
        cases={}
        for seed in range(64):
            event=run(world(seed,law))
            if event is None:continue
            start,j,wake,rows=event
            totals=[[sum(r[1][arm][k] for r in rows) for k in range(5)] for arm in range(3)]
            check(totals[0][:2]==totals[2][:2] and totals[1][2:]==totals[2][2:])
            cases[seed]=[start,j,wake,totals,hashlib.sha256(json.dumps(rows).encode()).hexdigest()]
        data[law]=cases
    return data

if __name__=='__main__':
    print(json.dumps(dict(cover=cover(),replay=replay()),sort_keys=True))
