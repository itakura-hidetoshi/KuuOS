import argparse,os,sys,json,subprocess,hashlib,gzip
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
from random import Random
from common import hashobj
from world import World,apply,verify_vendor
from learner import evaluate,variables
HERE=Path(__file__).resolve().parent
MODES=('A','B','C','D','F','G','R')
class Client:
 def __init__(self,manifest,mode):
  self.p=subprocess.Popen([sys.executable,'-I',str(HERE/'worker.py')],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,bufsize=1,env={'PATH':os.defpath,'LC_ALL':'C.UTF-8'},cwd=HERE)
  self.call('init',manifest=manifest,mode=mode)
 def call(self,op,**kw):
  self.p.stdin.write(json.dumps(dict(op=op,**kw),separators=(',',':'))+'\n');self.p.stdin.flush()
  line=self.p.stdout.readline()
  if not line:raise RuntimeError('worker exited '+self.p.stderr.read())
  r=json.loads(line)
  if not r['ok']:raise RuntimeError(r['error'])
  return r['result']
 def __enter__(self):return self
 def __exit__(self,*args):
  if self.p.poll() is None:
   try:self.call('exit')
   except Exception:self.p.kill()
  self.p.wait(timeout=10)
  self.p.stdin.close();self.p.stdout.close();self.p.stderr.close()
def actual_support(formula):
 ids=sorted(variables(formula))
 xs=[sum(((j>>i)&1)<<v for i,v in enumerate(ids)) for j in range(1<<len(ids))]
 return {v for v in ids if any(evaluate(formula,x)!=evaluate(formula,x^(1<<v)) for x in xs)}
def measure(w,c,phase,r,cycle,meta=False):
 samples=[];truth=[];interventions=[];pairs=[];order_items=[];order_truth=[]
 for t in w.targets:
  for _ in range(24):
   x=r.getrandbits(60);samples.append((t,x));truth.append(w.truth(t,x,phase))
  for i in range(60):
   x=r.getrandbits(60);ind=len(interventions);interventions.extend([(t,x),(t,x^(1<<i))])
   pairs.append((ind,w.truth(t,x,phase)!=w.truth(t,x^(1<<i),phase)))
    # independent ordered set/flip pair, balanced actual support and other windows
  for i in (min(w.support(t,phase)),next(j for j in range(60) if j not in w.support(t,phase))):
   x=r.getrandbits(60);a=apply(x,((i,1),(i,2)));b=apply(x,((i,2),(i,1)))
   order_items.extend(((t,a),(t,b)));order_truth.append(w.truth(t,a,phase)!=w.truth(t,b,phase))
 p=c.call('predict',items=samples);iv=c.call('predict',items=interventions)
 ov=c.call('predict',items=order_items);order_brier=sum((abs(ov[2*i]-ov[2*i+1])-z)**2 for i,z in enumerate(order_truth))/len(order_truth)
 n=len(p);loss=sum((a-b)**2 for a,b in zip(p,truth))/n
 right=wrong=hold=0
 for a,b in zip(p,truth):
  if abs(a-.5)<.2:hold+=1
  elif (a>=.5)==bool(b):right+=1
  else:wrong+=1
 rank=sorted(range(n),key=lambda i:(-abs(p[i]-.5),i))[:n//2]
 covwrong=sum((p[i]>=.5)!=bool(truth[i]) for i in rank)/len(rank)
 tp=fp=fn=0;exact=0;leaves=0;concepts={};snap=c.call('snapshot')
 for t in w.targets:
  z=snap[str(t)];pred=actual_support(z['formula']) if z['ensemble'] else set();actual=w.support(t,phase)
  tp+=len(pred&actual);fp+=len(pred-actual);fn+=len(actual-pred);exact+=pred==actual;leaves+=len(pred)
  if len(pred)>=3 and z['error']<.18:concepts[z['shape']]=concepts.get(z['shape'],0)+1
 itp=ifp=ifn=0;ibrier=0
 for i,y in pairs:
  pred=abs(iv[i]-iv[i+1]);ibrier+=(pred-y)**2
  d=pred>.25;itp+=d and y;ifp+=d and not y;ifn+=(not d) and y
 def f(a,b,c):return 2*a/max(1,2*a+b+c)
 m=None
 if meta:
  arr=[]
  for t in w.targets[:3]:
   xs=[r.getrandbits(60) for _ in range(24)];drop=min(24,snap[str(t)]['n']//2)
   arr.append(c.call('meta',t=t,items=xs,drop=drop))
  forecast=[v for a in arr for v in a['forecast']];actual=[v for a in arr for v in a['actual']]
  m={'n':len(actual),'positive':sum(actual),'error':sum(x!=y for x,y in zip(forecast,actual))/len(actual),'no_change':sum(actual)/len(actual),'tp':sum(x and y for x,y in zip(forecast,actual)),'fp':sum(x and not y for x,y in zip(forecast,actual)),'fn':sum(not x and y for x,y in zip(forecast,actual))}
 return {'cycle':cycle,'phase':phase,'brier':loss,'right':right/n,'wrong':wrong/n,'hold':hold/n,'wrong_at_50pct':covwrong,'support_f1':f(tp,fp,fn),'exact_support':exact/len(w.targets),'intervention_f1':f(itp,ifp,ifn),'intervention_brier':ibrier/len(pairs),'order_brier':order_brier,'semantic_leaves':leaves/len(w.targets),'composed_good':sum(concepts.values()),'repeated_templates':sum(v for v in concepts.values() if v>=2),'resets':sum(z['resets'] for z in snap.values()),'archived_rows':sum(z['archive'] for z in snap.values()),'meta':m,'models':snap}
def run(seed,mode,level,length,outdir):
 outdir=Path(outdir);outdir.mkdir(exist_ok=True,parents=True)
 p=outdir/f'{seed}_{mode}_{level}.json';tr=outdir/f'{seed}_{mode}_{level}.trace.gz'
 if p.exists():
  row=json.loads(p.read_text())
  if row['trace_sha256']!=hashlib.sha256(tr.read_bytes()).hexdigest() or row['cycles']!=length:raise ValueError('resume identity')
  return row
 w=World(seed,length);r=Random(seed+540000);rnoise=Random(seed+660000);rt=Random(seed+720000)
 checks={max(1,length*k//100) for k in (20,40,50,80,81,90,100)}
 prior='GENESIS';metrics=[];observations=0;missing=0
 temp=tr.with_suffix('.tmp.gz')
 if temp.exists():temp.unlink() # only incomplete tmp; completed traces never changed.
 with Client(w.manifest(level),mode) as c,open(temp,'wb') as raw,gzip.GzipFile(filename='',mode='wb',fileobj=raw,mtime=0) as gz:
  for i in range(1,length+1):
   phase=w.phase(i)
   if i in (length*4//10+1,length*8//10+1):metrics.append(measure(w,c,phase,rt,i-1))
   initial,ops=w.options(r);t,j=c.call('choose',x=initial,actions=ops);act=ops[j];x=apply(initial,act)
   y=w.observed(t,x,phase,rnoise);observations+=1;missing+=y is None
   rec=dict(id=w.id,seq=i,prior=prior,t=t,initial=initial,ops=act,x=x,value=y)
   rec['digest']=hashobj(rec);prior=rec['digest'];c.call('learn',record=rec)
   gz.write((json.dumps(rec,separators=(',',':'),sort_keys=True)+'\n').encode())
   if i in checks:metrics.append(measure(w,c,phase,rt,i,meta=i==length))
 temp.rename(tr)
 row=dict(seed=seed,mode=mode,level=level,cycles=length,observations=observations,missing=missing,final_digest=prior,trace_sha256=hashlib.sha256(tr.read_bytes()).hexdigest(),metrics=metrics)
 tmp=p.with_suffix('.tmp');tmp.write_text(json.dumps(row,sort_keys=True));tmp.rename(p)
 return row
def task(a):
 r=run(*a);print(a[:4],r['metrics'][-1]['brier'],flush=True)
 return 1
def main():
 verify_vendor()
 ap=argparse.ArgumentParser();ap.add_argument('--stage',choices=['pilot','main','long','replay'],required=True);ap.add_argument('--jobs',type=int,default=6);ap.add_argument('--out',required=True);a=ap.parse_args()
 lengths={'pilot':120,'main':1000,'long':10000,'replay':1000}
 seeds={'pilot':range(9001,9004),'main':range(10001,10031),'long':range(11001,11007),'replay':range(10001,10004)}
 allargs=[(s,m,l,lengths[a.stage],Path(a.out)) for s in seeds[a.stage] for l in range(3) for m in MODES]
 with ProcessPoolExecutor(max_workers=a.jobs) as ex:list(ex.map(task,allargs))
 print('COMPLETE',a.stage,len(allargs),flush=True)
if __name__=='__main__':main()
