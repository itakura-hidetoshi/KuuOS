import argparse, json, pathlib, gzip, io, os
from concurrent.futures import ProcessPoolExecutor
from strictcore import run, KINDS, ARMS, POLICIES
def task(args):
 seed,kind,arm,policy,n,out=args
 p=out/f'{seed}_{kind}_{arm}_{policy}'
 if p.with_suffix('.json').exists():
  r=json.loads(p.with_suffix('.json').read_text());assert (r['seed'],r['kind'],r['arm'],r['policy'],r['cycles'])==(seed,kind,arm,policy,n);return 1
 # deterministic complete trace, atomic output. A gzip member's mtime and filename are fixed.
 tmp=p.with_suffix('.tmp')
 with tmp.open('wb') as f:
  with gzip.GzipFile(filename='',mode='wb',fileobj=f,mtime=0,compresslevel=3) as gz:
   with io.TextIOWrapper(gz,encoding='utf-8',newline='\n') as stream:
    r=run(seed,kind,arm,policy,n,stream)
 tmp.replace(p.with_suffix('.trace.gz'))
 q=p.with_suffix('.json.tmp');q.write_text(json.dumps(r,sort_keys=True,separators=(',',':'))+'\n');q.replace(p.with_suffix('.json'));return 1
def main():
 p=argparse.ArgumentParser();p.add_argument('stage');p.add_argument('first',type=int);p.add_argument('last',type=int);p.add_argument('n',type=int);p.add_argument('--workers',type=int,default=4);p.add_argument('--dir',default='runs');a=p.parse_args()
 out=pathlib.Path(a.dir)/a.stage;out.mkdir(parents=True,exist_ok=True)
 jobs=[(s,k,m,p,a.n,out) for s in range(a.first,a.last+1) for k in KINDS for m in ARMS for p in POLICIES]
 with ProcessPoolExecutor(max_workers=a.workers) as ex:
  for i,_ in enumerate(ex.map(task,jobs),1):
   if i%54==0 or i==len(jobs):print('COMPLETE',a.stage,i,len(jobs),flush=True)
if __name__=='__main__':main()
