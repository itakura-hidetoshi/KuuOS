"""Independent replay via counts and moments. No candidate filter imports."""
import sys,json,math,hashlib
from pathlib import Path
from functools import lru_cache
S='64597d16592b654bd43ed5e57689519c63ee7a8a'
names=['plus','minus','null','mixed','switch']
models=['fair','shared','axis','renewal']

def need(v):
    if not v:raise ValueError('mismatch')
def close(x,y):
    need(math.isfinite(x) and math.isfinite(y) and abs(x-y)<1e-12)

@lru_cache(None)
def static(yes,no):
    plus=5**yes*3**no
    minus=3**yes*5**no
    return plus-minus,plus+minus+4**(yes+no)

def check_block(index,k,raws,record):
    digest=hashlib.sha256()
    agree=[0,0,0]
    # total mass, signed first moment, second moment
    s,d,a=3,0,2
    totals=[[0.]*5 for _ in range(4)]
    for t,raw in enumerate(raws):
        i=t%3
        law=(1,-1,0,1-i,1-2*int(t>=30))[k]
        bit=lambda j,c: int((raw[j]&3)<c)
        x=1 if bit(i,2)==bit(i+3,2+law) else -1
        y=[int(bit(j//2,2)==bit(j+6,3)) for j in range(6)]
        actual=y[2*i]
        s,d,a=96*s,93*d,93*a+2*s
        digest.update(raw)
        digest.update(bytes([t,i,x+1]))
        for j,(num,den) in enumerate([(0,1),static(sum(agree),t-sum(agree)),static(agree[i],t//3-agree[i]),(d,s)]):
            n=4*den+x*num
            m=8*den
            g=math.gcd(n,m)
            digest.update(f'{n//g}/{m//g},'.encode('ascii'))
            p=.5+x*(num/den)/8
            e=((num/den-law)/8)**2
            score=totals[j]
            score[0]+=e
            score[1]+=e*(t>=30)
            for pos,label in enumerate(y):
                prediction=p if pos//2==i else .5
                score[2]+=(prediction-label)**2
                score[3]-=math.log2(prediction if label else 1-prediction)
                score[4]+=prediction-label
        digest.update(bytes([actual]))
        z=x*(2*actual-1)
        agree[i]+=int(z==1)
        s,d,a=4*s+z*d,4*d+z*a,4*a+z*d
    need(digest.hexdigest()==record[0] and len(record[1])==4)
    for row,values in zip(record[1],totals):
        need(len(row)==5)
        for v,x,div in zip(row,values,[60,30,360,360,360]):close(v,x/div)
    return record[1]

def main(folder):
    summary=json.loads((folder/'summary.json').read_bytes())
    need(summary['registration']==S and summary['authority'] is False and summary['organization']=='HOLD' and summary['adoption']=='NO_CHANGE')
    totals=[[[0.]*5 for m in models] for k in names]
    with (folder/'blocks.jsonl').open() as f:
        for b in range(4096):
            rows=json.loads(next(f))
            need(len(rows)==5)
            raw=[hashlib.sha256(('/'.join(['R85K','v1',S,str(b),str(t)])).encode('ascii')).digest() for t in range(60)]
            for k,row in enumerate(rows):
                values=check_block(b,k,raw,row)
                for j,vec in enumerate(values):
                    for l,x in enumerate(vec):totals[k][j][l]+=x/4096
        need(f.read()=='')
    expected={}
    for k,name in enumerate(names):
        for j,model in enumerate(models):
            for l,x in enumerate(totals[k][j]):close(x,summary['means'][name][model][l])
        for x,y,l,span in [(0,1,0,0.0625),(2,1,0,0.125)]+([(1,3,1,0.125)] if name in ('plus','switch') else []):
            key=(name,models[x],models[y],['all','late'][l])
            delta=totals[k][x][l]-totals[k][y][l]
            radius=span*math.sqrt(math.log(480)/8192)
            expected[key]=(delta,delta-radius,delta+radius)
    for row in summary['comparisons']:
        need(len(row)==8)
        diff,lo,hi=expected.pop(tuple(row[:4]))
        for x,y in zip(row[4:7],[diff,lo,hi]):close(x,y)
        label='BETTER' if lo>.001 else 'WORSE' if hi<-.001 else 'EQUIVALENT' if max(abs(lo),abs(hi))<=.001 else 'HOLD'
        need(row[7]==label)
    need(not expected)
    print('20480 block traces, 1228800 periods, 4915200 forecast vectors, 12 comparisons')
if __name__=='__main__':main(Path(sys.argv[1]))
