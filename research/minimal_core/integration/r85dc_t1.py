from pathlib import Path
import sys
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
sys.setrecursionlimit(4000)
lines=Path(sys.argv[2]).read_text().splitlines()
check(lines)
def replay(q,s,bit):
    for c in q:
        s=move(s,c,exact(s))
    check(exact(s)==bit)
def visit(i,path):
    line=lines[i]
    if line.startswith('? '):
        word=line[2:]
        check(len(word)<=38 and set(word)<=set("01"))
        j,n,u=visit(i+1,path+[(word,False)])
        k,m,v=visit(j,path+[(word,True)])
        return k,n+m,max(u,v)
    check(line.startswith('= '))
    history=line[2:]
    check(len(history)==44 and set(history)<=set("01"))
    if i%12!=part:return i+1,1,len(path)
    s=reach(history)
    for q,b in path:replay(q,s,b)
    return i+1,1,len(path)
def task(idx):
    global part
    part=idx
    return visit(0,[])
from multiprocessing import get_context
idx=int(sys.argv[3])
with get_context('fork').Pool(2) as pool:
    x,y=pool.map(task,[idx,idx+6])
check(x==y)
last,n,depth=x
check(last==len(lines)==2*n-1)
check(n>1048576)
print(json.dumps(dict(leaves=n,minBits=(n-1).bit_length(),queries=max(len(q)-2 for q in lines if q[0]=='?'),treeDepth=depth),sort_keys=True))
