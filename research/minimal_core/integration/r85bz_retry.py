"""Conditional coverage only. No frequency estimates."""
import sys,importlib,json,hashlib
from pathlib import Path
from collections import deque
sys.path.insert(0,str(Path(__file__).resolve().parent))
if sys.argv[1] not in ('candidate','reference'):raise ValueError()
f=importlib.import_module('r85bz_'+sys.argv[1])
def trial(k,pre):
    q=65536
    w=[q//4]*4
    h=[]
    for a in pre:
        w=f.roundgrid(f.advance(w,f.likelihood(k,h,a)),q)
        h=(h+[a])[-8:]
    frontier=deque([((),w,h)])
    found=[]
    count=0
    while frontier and len(found)<32:
        suffix,x,hist=frontier.popleft()
        targets=[hist[-2] if len(hist)>1 else 0,(hist[-1]+1)%k if hist else 0,
                 (hist[-2]+1)%k if len(hist)>1 else 0]
        targets.append(next(i for i in range(k) if i not in targets))
        for a in dict.fromkeys(targets):
            count+=1
            s=suffix+(a,)
            y=f.roundgrid(f.advance(x,f.likelihood(k,hist,a)),q)
            hh=(hist+[a])[-8:]
            if f.guard(y,hh,k,q+32,q-1824) is None:
                full=pre+list(s)
                exact=[1]*4
                for j,u in enumerate(full):
                    exact=f.advance(exact,f.likelihood(k,full[max(0,j-2):j],u))
                goal=f.select(exact,exact,hh,k)
                out,steps=f.refine_window(full[-386:],k)
                if out not in (None,goal) or steps!=min(384,len(full)):raise ValueError('invalid retry')
                f.audit_error(exact,y,k,hh,q)
                found.append([s,goal,f.select(y,y,hh,k),out,steps])
                if len(found)==32:break
            if len(s)<10:frontier.append((s,y,hh))
    return dict(width=k,seed=hashlib.sha256(bytes(pre)).hexdigest(),length=len(pre),examined=count,cases=found)
print(json.dumps([trial(k,pre) for k in [9,13] for pre in [[],[0]*400,[2*j%k for j in range(400)]]],sort_keys=True))
