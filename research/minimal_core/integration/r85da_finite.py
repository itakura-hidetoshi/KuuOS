"""Compare reachable finite approximations and exact raw binary responses."""
import sys,json
from pathlib import Path
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
ref=sys.argv[1]=='reference'
decision=exact
def advance(x,b,u):
    if not ref:return step(x,b,u)
    a,c,d,k=move(x,b,exact(x))
    total=a+c+d
    qr=[divmod((u-3)*n,total) for n in (a,c,d)]
    q=[v+1 for v,r in qr]
    extra=u-sum(q)
    for i in sorted(range(3),key=lambda i:(qr[i][1],-i),reverse=True)[:extra]:q[i]+=1
    return (*q,k)
def trial(u):
    root=(u//3,)*3+(0,)
    states=[root];index={root:0};edges=[]
    for x in states:
        line=[]
        for b in [0,1]:
            y=advance(x,b,u)
            if y not in index:
                index[y]=len(states);states.append(y)
            line.append(index[y])
        edges.append(line)
    code=list(map(exact,states))
    levels=[len(set(code))]
    while True:
        patterns=[(code[i],code[l],code[r]) for i,(l,r) in enumerate(edges)]
        tab={k:i for i,k in enumerate(sorted(set(patterns)))} if ref else {}
        code=[tab.setdefault(k,len(tab)) for k in patterns]
        if len(tab)==levels[-1]:break
        levels.append(len(tab))
    Q=[((1,1,1,0),0,'')]
    for x,i,w in Q:
        a=exact(x)
        if a!=exact(states[i]):
            return [u,len(states),levels,w,int(a)]
        check(len(w)<23)
        for b in range(1+int(a)):Q.append((move(x,b,a),edges[i][b],w+str(b)))
    raise ValueError('no divergence')
print(json.dumps(dict(finite=[trial(u) for u in (24,48,96,192,384,768,1536)]),separators=(',',':')))
