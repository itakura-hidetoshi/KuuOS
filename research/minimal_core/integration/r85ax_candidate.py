"""R85AX bounded experiments. External evaluation only."""
import sys,json,hashlib
from pathlib import Path
from itertools import combinations
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85aw_candidate import world,route,advance,predict,score,canonical,check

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
    bad={}
    for k in range(128):
        groups={}
        for b in log:
            groups.setdefault((log[b],b&(2*k)),[]).append(b)
        if not k:count=0
        for group in groups.values():
            x=group[0]
            y=next((v for v in group if values[v]!=values[x]),None)
            if y is not None:
                if not k:count+=len(group)
                bad[k]=min(bad.get(k,(257,257)),(x,y))
    return bad,count

def run(raw):
    w=(1,1,1)
    for i,b in enumerate(raw[:80]):
        w=advance(w,(b>>1)&1 if b&1 else None,1)
        ids=[j for j,v in enumerate(w) if v*16<sum(w)]
        if ids:break
    else:return None
    j=ids[0]
    cut=canonical([0 if k==j else x for k,x in enumerate(w)])
    rows=[]
    wake=0
    for h,b in enumerate(raw[i+1:i+17],1):
        keep_p,cut_p=predict(w),predict(cut)
        def action(p):
            return 'I' if p*2>1 else 'S' if p*2<1 else 'P'
        a,c=action(keep_p),action(cut_p)
        y=(b>>1)&1 if b&1 else None
        row=[]
        for p,mode in ((keep_p,a),(cut_p,c),(keep_p,c)):
            t,m,r=route(b,mode)
            row.append([int(y is not None),score(p,y) if y is not None else 0,
                        int(t==0),m.bit_count(),r,mode,m,t,str(p)])
        w=advance(w,y,1)
        cut=advance(cut,y,1)
        if not wake and 2*w[j]>=sum(w):wake=h
        rows.append([b,row,w,cut])
    return i+1,j,wake,rows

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
