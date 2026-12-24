"""NIWL final finite experiment. Stage and seeds fixed before measurement."""
import argparse,subprocess,sys,os,json,hashlib,gzip,time
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from random import Random
from evaluator import HiddenWorld
from common import ROOT,CERTIFICATE,verify_certificate,check,apply_ops
MODES=("A","B","C","D","F","R")
HERE=Path(__file__).resolve().parent
class Client:
    def __init__(self,mode,world):
        # The worker receives no hidden seed, rules, evaluator object or labels.
        self.p=subprocess.Popen([sys.executable,"-I",str(HERE/"worker.py")],
            stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,bufsize=1,
            env={"PATH":os.defpath,"LC_ALL":"C.UTF-8"},cwd=HERE)
        try:
            ans=self.call("init",mode=mode,world=world,public_seed=70453)
            check(ans["offline_hook"] is True,"offline hook")
        except BaseException:
            self.p.kill();self.p.wait();raise
    def call(self,op,**kwargs):
        self.p.stdin.write(json.dumps(dict(op=op,**kwargs),separators=(",",":"))+"\n");self.p.stdin.flush()
        line=self.p.stdout.readline()
        if not line:raise RuntimeError("worker terminated: "+self.p.stderr.read())
        r=json.loads(line)
        if not r["ok"]:raise RuntimeError(r["error"])
        return r["result"]
    def close(self):
        if self.p.poll() is None:
            try:self.call("exit")
            except Exception:self.p.kill()
        self.p.wait(timeout=10)
        check(self.p.returncode==0,"worker nonzero")
    def __enter__(self):return self
    def __exit__(self,*args):self.close()

def measure(w,c,cycle):
    items=[(s,p) for s in w.geo.sites for p in range(8)]
    result=c.call("batch",items=items)
    out={}
    for name,subset in (("all",set(w.geo.sites)),("held",set(w.held)),("train",set(w.train))):
        n=right=wrong=hold=0;loss=0;contexts={}
        for (s,p),r in zip(items,result):
            if s not in subset:continue
            y=w.truth(s,p);v=r["decision"];q=r["p"]
            n+=1;loss+=(q-y)**2
            if v is None:hold+=1
            elif v==y:right+=1
            else:wrong+=1
            contexts.setdefault(s,[]).append(v)
        complete=correct_support=0
        for s,vs in contexts.items():
            if None in vs:continue
            complete+=1
            support=tuple(i for i in range(3) if any(vs[p]!=vs[p^(1<<i)] for p in range(8)))
            truth=tuple(i for i in range(3) if any(w.truth(s,p)!=w.truth(s,p^(1<<i)) for p in range(8)))
            correct_support+=support==truth
        out[name]={"n":n,"brier":loss/n,"correct":right,"wrong":wrong,"hold":hold,"full_contexts":complete,"correct_support":correct_support}
    # Ordered counterfactual: compare two operation paths with same start.
    # Truth is not transmitted back to the learner.
    order_items=[]
    for s in w.geo.sites:
        for raw in (0,3):
            a=apply_ops(raw,[[0,"set1"],[0,"flip"]])
            b=apply_ops(raw,[[0,"flip"],[0,"set1"]])
            order_items.extend([(s,a),(s,b)])
    opres=c.call("batch",items=order_items)
    order={"n":0,"true_diff":0,"correct":0,"wrong":0,"hold":0}
    for i in range(0,len(order_items),2):
        s,a=order_items[i];_,b=order_items[i+1]
        y=int(w.truth(s,a)!=w.truth(s,b));va,vb=opres[i]["decision"],opres[i+1]["decision"]
        order["n"]+=1;order["true_diff"]+=y
        if va is None or vb is None:order["hold"]+=1
        elif int(va!=vb)==y:order["correct"]+=1
        else:order["wrong"]+=1
    return {"cycle":cycle,"prediction":out,"order":order,"stats":c.call("stats")}
def meta_batch(w,c,rng,train,count):
    sites=w.train if train else w.held
    items=[]
    for _ in range(count):
        s=rng.choice(sites);p=rng.randrange(8)
        remove=s if rng.random()<.5 else rng.choice(w.geo.peers(s))
        items.append((s,p,remove))
    pr=c.call("meta_predict",items=items)
    truth=c.call("meta_shadow",items=items)
    # Parent controls feedback, and no held-out outcomes are ever fed back.
    if train:c.call("meta_train",items=[(*x,z) for x,z in zip(items,truth)])
    return {"n":count,"positive":sum(truth),"brier":sum((p["p"]-z)**2 for p,z in zip(pr,truth))/count,
            "frequency_brier":sum((p["frequency"]-z)**2 for p,z in zip(pr,truth))/count,
            "no_change_brier":sum(truth)/count,"correct":sum(int((p["p"]>=.5)==bool(z)) for p,z in zip(pr,truth))}
def run_one(seed,mode,length,stage,outdir):
    outdir.mkdir(parents=True,exist_ok=True)
    dst=outdir/f"{seed}_{mode}.json"; trace=outdir/f"{seed}_{mode}.jsonl.gz"
    if dst.exists():
        row=json.loads(dst.read_text());check(row["seed"]==seed and row["mode"]==mode and row["length"]==length and row["stage"]==stage,"resume identity")
        check(hashlib.sha256(trace.read_bytes()).hexdigest()==row["trace_sha256"],"resume trace")
        return row
    # Temporary file with unique name; do not overwrite completed artifacts.
    temp=trace.with_suffix(".tmp.gz");check(not temp.exists(),"unfinished trace exists")
    w=HiddenWorld(seed);rtrain=Random(seed+330000);rtest=Random(seed+440000)
    checkpoints={0,120,250,400,401,425,450,500,650,800,1000}&set(range(length+1))
    series=[];meta=[];start=time.monotonic()
    try:
      with Client(mode,w.world_id) as c, temp.open("xb") as f, gzip.GzipFile(fileobj=f,mode="wb",filename="",mtime=0) as stream:
        series.append(measure(w,c,0));meta.append({"cycle":0,**meta_batch(w,c,rtest,False,40)})
        for cycle in range(1,length+1):
            s=w.target(cycle);ops=w.operations(cycle)
            p=c.call("choose",target=s,ops=ops)
            rec=w.observe(cycle,s,p,ops)
            c.call("learn",record=rec)
            stream.write((json.dumps(rec,sort_keys=True,separators=(",",":"))+"\n").encode())
            if cycle%10==0:meta_batch(w,c,rtrain,True,3)
            if cycle in checkpoints:
                series.append(measure(w,c,cycle))
                meta.append({"cycle":cycle,**meta_batch(w,c,rtest,False,40)})
        check(c.call("stats")["history"]==length,"history count")
      if trace.exists():raise FileExistsError(trace)
      temp.rename(trace)
      row={"stage":stage,"seed":seed,"mode":mode,"length":length,"world":w.world_id,
           "root":ROOT,"receipt":CERTIFICATE,"measurements":series,"meta":meta,
           "missing":w.missing,"corrupt":w.corrupt,"trace_sha256":hashlib.sha256(trace.read_bytes()).hexdigest(),
           "offline_worker":True,"elapsed_wall_s":round(time.monotonic()-start,4)}
      with dst.open("x") as f:json.dump(row,f,sort_keys=True,indent=2)
      return row
    except BaseException:
      raise
def main():
    p=argparse.ArgumentParser();p.add_argument("stage",choices=["pilot","main","replay"]);p.add_argument("--jobs",type=int,default=4);args=p.parse_args()
    verify_certificate(json.loads((HERE/"vendor/R1b_R4_receipt.json").read_text()),(HERE/"vendor/NIWLTypedObservationR1b.lean").read_bytes())
    seeds,length=(range(100,110),120) if args.stage=="pilot" else (range(200,230),1000) if args.stage=="main" else (range(200,203),1000)
    outdir=HERE/"runs"/args.stage
    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        rows=[]
        for row in ex.map(lambda t:run_one(t[0],t[1],length,args.stage,outdir),[(s,m) for s in seeds for m in MODES]):
            rows.append(row);print(f"{args.stage} {row['seed']} {row['mode']} complete {row['length']}",flush=True)
    print("COMPLETE",args.stage,len(rows),sum(r["length"] for r in rows),flush=True)
if __name__=="__main__":main()
