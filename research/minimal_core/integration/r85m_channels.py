"""Fixed-action intervention on R85K/L. Separate finite calibration system."""
from itertools import product
import json, sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85l_disclosure import Filters, signal, decision

def audit():
    rows=[]
    for src in range(3):
        read=[0]*5
        write=[0]*5
        central=[0]*2
        for hist in product((-1,1),repeat=9):
            for i,y in product(range(3),(-1,1)):
                pair=[]
                for reset in (False,True):
                    f=Filters()
                    for t,z in enumerate(hist):
                        f.forecast(t%3,1)
                        f.observe(z)
                    if reset:
                        f.axes[src]=(1,1,1)
                    info=list(map(signal,f.axes))
                    choice=[decision(info,k) for k in (0,1)]
                    _,s,a,r=f.forecast(i,1)
                    outputs=[a if j==i else None for j in range(3)]+[s,r]
                    f.observe(y)
                    pair.append((outputs,f.axes+[f.shared,f.renewal],choice))
                for idx,c in enumerate([read,write,central]):
                    if idx==2 and (i,y)!=(0,1):
                        continue
                    for j in range(len(c)):
                        c[j]+=pair[0][idx][j]!=pair[1][idx][j]
        rows.append([read,write,central])
    return rows

def majority(x):
    return int(sum(x)*2>len(x))

def step(x,m,flip=False):
    return tuple(majority((x[i],m[i-1]^int(flip and i==1),m[(i+1)%5])) for i in range(5))

def simulate(arm,shock):
    counts=[[0,0] for _ in range(12)]
    recovery=[0]*6
    worlds=list(product(range(2),repeat=5))
    for init in product(worlds,repeat=2):
        x=tape=init
        goals=[(majority(a),)*5 for a in init]
        hits=[[],[]]
        for t in range(12):
            if t==6:
                if shock:
                    x=tuple((1-a[0],)+a[1:] for a in x)
            elif t:
                tape=tuple(step(a,a) for a in tape)
                if arm=='replay':
                    x=tape
                elif arm=='command':
                    x=goals
                elif arm!='freeze':
                    messages=x[::-1] if arm=='cross' else tuple(tuple(list(a)) for a in x) if arm=='sham' else x
                    x=tuple(step(a,m) for a,m in zip(x,messages))
            for j,a in enumerate(x):
                hits[j].append(a==goals[j])
                counts[t][0]+=hits[j][-1]
                counts[t][1]+=len(set(a))==1
        for h in hits:
            if h[5]:
                recovery[next((t-7 for t in range(7,12) if h[t-1] and h[t]),5)]+=1
    return [counts,recovery]

if __name__=='__main__':
    arms={a:[simulate(a,b) for b in (False,True)] for a in ('intact','sham','cross','freeze','command','replay')}
    edge=sum(step(x,x)!=step(x,x,True) for x in product(range(2),repeat=5))
    print(json.dumps(dict(memory=audit(),arms=arms,edge_changed_of_32=edge,
        direct_cut='NO_DATA',organization='HOLD',adoption='NO_CHANGE'),sort_keys=True))
