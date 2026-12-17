"""Finite quota experiment. External evaluator owns stimuli and checkpoint receipts."""
import gc, hashlib, json, os, sys, tempfile, tracemalloc, resource
from fractions import Fraction
from pathlib import Path
from time import process_time_ns as clock, perf_counter_ns as wall
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ai_prefix import execute, freeze, tick, Rolling, Port, prefix, score
from r85x_life import exercise

panel=dict(slack=555,pulse=515,onset=551,sustained=111,recovery=112,inflow=321,cpu=555,both=111)
envs='none A AB ABC persistent rotate switch longAB'.split()
sha=hashlib.sha256

def gate(n,kind,profile):
    hot=False
    streak=0
    for q in profile:
        if n>q:
            hot=True
            streak+=1
        else:
            streak=0
            if q>n:hot=False
    return dict(T=n>q,H=hot,P=streak>=2)[kind]

def sample(n,kind,name):
    return name not in ('cpu','both') and gate(n,kind,tuple(map(int,str(panel[name]))))

def snapshots(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AJ-v1-{seed}'.encode()).digest(512)
        for i in range(4):
            yield freeze(e,raw,i)

def encode(x):
    return json.dumps(x,separators=(',',':')).encode()

def restore(buf,digest):
    if sha(buf).digest()!=digest:raise ValueError('corrupt')
    pairs,ports=json.loads(buf)
    w={k:tuple(v) if v else None for k,v in pairs}
    return Rolling(w,score(w)),[Port(s) for s in ports]

class Unit:
    def __init__(self,state):
        self.state=state
    def get(self):
        if self.state is None:raise ValueError('closed')
        return self.state
    def stop(self):
        o,ports=self.get()
        data=encode([sorted(o.window.items()),[p.snapshot() for p in ports]])
        self.state=None
        return data,sha(data).digest()

def construct(s,arm):
    w,old,states,_=s
    d=score(w)
    n=0
    if arm=='I' or (arm=='P' and sample(len(old),'P','sustained')):
        n,d=prefix(w,old,d)
    live={k:w[k] for k in old[n:]}
    for k in range(33,37):live[k]=w[k]
    return Rolling(live,d),[Port(v) for v in states]

def replace(s,log):
    old=Unit(construct(s,'P'))
    buf,digest=old.stop()
    if log:
        for f,reason in [(old.get,'closed'),(lambda:restore(buf+b' ',digest),'corrupt')]:
            try:f()
            except ValueError as err:
                if str(err)!=reason:raise
            else:raise ValueError('accepted')
    o,ports=Unit(restore(buf,digest)).get()
    path=[]
    for t,stim in enumerate(s[3],37):
        rec=tick(o,ports,t,stim,log)
        if log:path.append((rec,sorted(o.window.items()) if t>=41 else None))
    return path,digest

def evaluate(e,batch):
    paths=sha()
    gates=sha()
    transfers=sha()
    rows={a:[0]*6 for a in 'FDCI'}
    metrics={k+name:[0]*5 for name in panel for k in 'THP'}
    errors=[]
    for idx,s in enumerate(snapshots(e)):
        batch.append(s)
        cache={}
        for a,row in rows.items():
            m,kept,path=execute(s,a,True)
            if a=='F':base=path
            if path!=base:errors.append([idx,a,path,base])
            paths.update(str((m,kept,path)).encode())
            cache[a]=(len(kept),len(encode(kept)))
            row[0]+=len(kept)
            row[1]+=len(encode(kept))
            for (rec,_),stim in zip(path,s[3]):
                row[2]+=len(rec[1])
                row[3]+=rec[0][1]!=3
                row[4]+=rec[0][2]
                row[5]+=round((Fraction(3,16)+(Fraction(*rec[4])-Fraction(1+2*stim[0],4))**2)*10**12)
        for key,row in metrics.items():
            name=key[1:]
            on=sample(len(s[1]),key[0],name)
            count,size=cache['I' if on else 'D']
            excess=max(0,count-panel[name]%10)
            vals=[int(on),count,size,excess,int(excess>0)]
            gates.update(encode(vals))
            for j,x in enumerate(vals):row[j]+=x
        actual,digest=replace(s,True)
        transfers.update(digest)
        if actual!=base:errors.append([idx,'successor',actual,base])
    return dict(rows=rows,metrics=metrics,trace=paths.hexdigest(),gates=gates.hexdigest(),
                transfer=transfers.hexdigest(),errors=errors)

def bench(batch):
    def run(a):
        if a=='monitor':
            for s in batch:sample(len(s[1]),'P','sustained')
        elif a=='select':
            for w,old,_,_ in batch:prefix(w,old,score(w))
        elif a=='handoff':
            for s in batch:replace(s,False)
        elif a in ('busy','free'):
            name='sustained' if a=='busy' else 'slack'
            for s in batch:execute(s,'I' if sample(len(s[1]),'P',name) else 'D',False)
        elif a=='ticks':
            for (o,ports),s in zip(live,batch):
                for t,stim in enumerate(s[3],37):tick(o,ports,t,stim,False)
        else:
            for s in batch:execute(s,a,False)
    order='F D C I busy free handoff monitor select ticks'.split()
    result={k:[] for k in order}
    for i in range(-1,7):
        live=[construct(s,'P') for s in batch]
        for a in order[i:]+order[:i]:
            t=clock()
            run(a)
            elapsed=clock()-t
            if i>=0:result[a].append(elapsed)
    return result

def rss():
    return int(Path('/proc/self/smaps_rollup').read_text().split('Rss:')[1].split()[0])*1024

def memory(batch,a,trace):
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    live=[construct(s,a) for s in batch]
    used=read()
    del live
    gc.collect()
    after=read()
    return before,used,after

def phases(batch):
    out={}
    def measure(k,f):
        t,u=wall(),clock()
        x=f()
        out[k]=[clock()-u,wall()-t]
        return x
    live=measure('build',lambda:[Unit(construct(s,'P')) for s in batch])
    pairs=measure('stop_encode',lambda:[u.stop() for u in live])
    blob=measure('pack',lambda:b'\n'.join(x for x,_ in pairs))
    out['bytes']=len(blob)
    with tempfile.TemporaryFile() as f:
        measure('write_sync',lambda:(f.write(blob),f.flush(),os.fsync(f.fileno())))
        f.seek(0)
        data=measure('read',lambda:f.read().splitlines())
        if len(data)!=len(pairs):raise ValueError('short')
        units=measure('restore',lambda:[restore(x,d) for x,(_,d) in zip(data,pairs)])
        measure('release',units.clear)
    measure('rss_100',lambda:[rss() for _ in range(100)])
    measure('grave_fixture',lambda:exercise(sha(blob).hexdigest()))
    return out

if __name__=='__main__':
    batch=[]
    if sys.argv[1]=='mem':
        for e in envs:batch.extend(snapshots(e))
        print(json.dumps(memory(batch,sys.argv[2],sys.argv[3]=='trace')))
    else:
        results={e:evaluate(e,batch) for e in envs}
        lifecycle=exercise(sha(encode([x['transfer'] for x in results.values()])).hexdigest())
        print(json.dumps(dict(results=results,fixture=lifecycle),sort_keys=True),flush=True)
        if any(x['errors'] for x in results.values()):raise ValueError('trace HOLD')
        Path(sys.argv[1]).write_text(json.dumps(bench(batch)))
        Path(sys.argv[2]).write_text(json.dumps(phases(batch)))
