"""K3 independent oracle. Use --generate to export canonical rows for replay."""
import sys,runpy,json,hashlib
from collections import Counter,defaultdict
from pathlib import Path
old=runpy.run_path(str(Path(__file__).with_name('kansho_k2.py')))
def check(t):
    if not t:raise ValueError('mismatch')

def generate(reference):
    edges=old['triangles' if reference else 'physical']()
    ids={min(x,y)*32+max(x,y) for x,y in edges}
    check(len(ids)==len(edges)==90)
    arcs={(u,v):min(u,v)*32+max(u,v) for x,y in edges for u,v in [(x,y),(y,x)]}
    for r in range(32):
        walks=[(r,a,b,r) for a in range(32) for b in range(32)
               if (r,a) in arcs and (a,b) in arcs and (b,r) in arcs]
        check(len(walks)==(10 if r<12 else 12))
        for m,k in [(0,0),(1,0)]+[(m,k) for m in (2,3,4) for k in sorted(ids)]:
            for g in (0,1):
                head=(r,m,k,g)
                data=[]
                for w in walks:
                    pairs=list(zip(w,w[1:]))
                    ix=[arcs[p] for p in pairs]
                    if m==1 or m==2 and k in ix:continue
                    cal=[int(m==3 and k==j) for j in ix]
                    phase=lambda x:g*(x*x+3*x+1)%5
                    shifts=[phase(v)-phase(u)+(1 if u<v else -1)*int(m==4 and j==k)
                            for (u,v),j in zip(pairs,ix)]
                    value=sum(shifts)%5
                    relation=1 if value else 4 if cal[0]!=cal[-1] else 5
                    data.append(head+(w[1],w[2],value,cal[0],cal[-1],relation,0))
                status=(0 if not data else 1 if any(x[9]==1 for x in data) else
                        2 if len({x[7:9] for x in data})>1 else 3)
                yield head+(len(data),status,len({f for x in data for f in (r,x[4],x[5])}))
                yield from data

def analyze(rows):
    groups=defaultdict(list);size={}
    for row in rows:
        key=row[:4]
        if len(row)==7:
            check(key not in size)
            size[key]=row[4]
        else:groups[key].append(row[4:])
    result=Counter(); patches=Counter(); hidden=0
    for (r,m,k,g),n in size.items():
        group=groups[r,m,k,g]
        check(n==len(group) and len({x[:2] for x in group})==n)
        check(group==groups[r,m,k,0])
        # Every live patch contains the missing input and exactly paths through it.
        cover={f:{x[:2] for x in group if f in (r,x[0],x[1])} for f in range(32)}
        patches[sum(bool(z) for z in cover.values())]+=1
        check(len(cover[r])==n)
        if not n:status='missing'
        elif any(x[5]==1 for x in group):status='obstructed'
        elif len({x[3:5] for x in group})>1:status='readerConflict'
        else:status='settled'
        result[status]+=1
        hidden+=int(status=='readerConflict' and len({x[2] for x in group})==1)
    check(len(size)==32*272*2)
    return dict(cases=len(size),paths=sum(size.values()),patches=patches,status=result,phaseOnlyHidden=hidden)

if __name__=='__main__':
    rows=sorted(generate(sys.argv[1]=='reference'))
    raw=''.join(' '.join(map(str,row))+'\n' for row in rows).encode()
    if len(sys.argv)>2:
        lean=sorted(tuple(map(int,l.split())) for l in Path(sys.argv[2]).read_text().splitlines())
        check(rows==lean)
    print(json.dumps(dict(sha256=hashlib.sha256(raw).hexdigest(),**analyze(rows)),sort_keys=True))
