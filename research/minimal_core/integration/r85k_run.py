"""R85K common-history prequential audit. Research only."""
from pathlib import Path
import sys,hashlib,json,math
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85k_model import Filters

S='64597d16592b654bd43ed5e57689519c63ee7a8a'
LAYERS=('plus','minus','null','mixed','switch')
ARMS=('fair','shared','axis','renewal')
N=4096

def need(ok):
    if not ok:raise ValueError('R85K invariant')

def world(raw,law,t):
    sign=lambda j,c:1 if raw[j]%4<c else -1
    i=t%3
    h=[sign(k,2) for k in range(3)]
    x=h[i]*sign(3+i,2+law[i])
    labels=[int(h[k//2]==sign(6+k,3)) for k in range(6)]
    return i,x,labels

def block(layer,raws):
    digest=hashlib.sha256()
    model=Filters()
    sums=[[0.0]*5 for _ in ARMS]
    for t,raw in enumerate(raws):
        law=((1,)*3,(-1,)*3,(0,)*3,(1,0,-1),((1 if t<30 else -1),)*3)[layer]
        i,x,labels=world(raw,law,t)
        probs=model.forecast(i,x)
        digest.update(raw+bytes((t,i,x+1)))
        digest.update(''.join('%d/%d,' % p for p in probs).encode())
        z=labels[2*i]
        y=z+labels[2*i+1]
        truth=.5+x*law[i]/8
        for acc,(a,b) in zip(sums,probs):
            p=a/b
            need(.375<=p<=.625)
            excess=(p-truth)**2
            acc[0]+=excess
            if t>=30:acc[1]+=excess
            acc[2]+=1+y*(1-p)**2+(2-y)*p**2
            acc[3]+=4-y*math.log2(p)-(2-y)*math.log2(1-p)
            acc[4]+=2+2*p-sum(labels)
        digest.update(bytes((z,)))
        model.observe(2*z-1)
    return [digest.hexdigest(),[[v/n for v,n in zip(row,(60,30,360,360,360))] for row in sums]]

def summarize(rows):
    results={}
    for k,name in enumerate(LAYERS):
        group=[r[k][1] for r in rows]
        out={arm:[math.fsum(row[j][i] for row in group)/N for i in range(5)] for j,arm in enumerate(ARMS)}
        results[name]=out
    tests=[]
    for k,name in enumerate(LAYERS):
        for a,b,j,width in [(0,1,0,1/16),(2,1,0,1/8)]+([(1,3,1,1/8)] if k in (0,4) else []):
            diff=math.fsum(r[k][1][a][j]-r[k][1][b][j] for r in rows)/N
            eps=width*math.sqrt(math.log(24/.05)/(2*N))
            l,u=diff-eps,diff+eps
            label='BETTER' if l>.001 else 'WORSE' if u<-.001 else 'EQUIVALENT' if l>=-.001 and u<=.001 else 'HOLD'
            tests.append([name,ARMS[a],ARMS[b],('all','late')[j],diff,l,u,label])
    need(len(tests)==12 and len(rows)==N)
    return dict(registration=S,fields=['excess_axis','excess_axis_late','brier_six','log2_loss_six','mean_bias_six'],
                means=results,comparisons=tests,adoption='NO_CHANGE',organization='HOLD',authority=False)

if __name__=='__main__':
    dest=Path(sys.argv[1])
    dest.mkdir()
    rows=[]
    with (dest/'blocks.jsonl').open('x') as f:
        for b in range(N):
            raws=[hashlib.sha256(f'R85K/v1/{S}/{b}/{t}'.encode()).digest() for t in range(60)]
            row=[block(k,raws) for k in range(5)]
            rows.append(row)
            print(json.dumps(row,allow_nan=False,separators=(',',':')),file=f)
    (dest/'summary.json').write_text(json.dumps(summarize(rows),sort_keys=True,allow_nan=False)+'\n')
