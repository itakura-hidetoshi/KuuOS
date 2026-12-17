"""Resource acquisition is synthetic. Only a gate bit reaches the predictor."""
import sys,json,gc,tracemalloc,resource,hashlib
from pathlib import Path
from itertools import product
from time import process_time_ns as now
from fractions import Fraction
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ai_prefix import execute,freeze
from r85aj_gate import construct,gate,rss,envs,encode

streams=dict(slack='55555555555',pulse='55515555555',late='55555555511',sustained='11111111111',
             recovery='11111111155',oscillation='51515151515',inflow='55544332211',cpu='11111111111')
modes='JKEBL'

def watch(n,raw,mode,veto=False,drop=10):
    last=5
    reads=bits=0
    if mode=='J':
        buf='55'
        for i,v in enumerate(raw):
            buf=buf[-2:]+v
            if gate(n,'P',tuple(map(int,buf))):bits|=1<<i
        reads=len(raw)
    else:
        inputs=tuple(map(int,raw))
        prior=5
        for t,q in enumerate(inputs,1):
            event=q!=prior
            prior=q
            if mode=='K' or t==1 or t%4==0 or (event and mode!='B' and (mode!='L' or t!=drop)):
                cur=q
                reads+=1
            else:cur=last
            if last<n and cur<n:bits|=1<<(t-1)
            last=cur
    return (0 if veto else bits),reads

def faults():
    counts=[0]*6
    witness=None
    for word in product('15',repeat=11):
        s=''.join(word)
        for n in range(5):
            ref=watch(n,s,'J')[0]
            if watch(n,s,'E')[0]!=ref:raise ValueError('notification')
            counts[0]+=1
            for t in range(1,12):
                diff=watch(n,s,'L',drop=t)[0]^ref
                counts[1]+=1
                counts[2]+=bool(diff)
                counts[3]+=diff.bit_count()
                counts[4]+=diff>>10
                if diff:
                    counts[5]=max(counts[5],diff.bit_length()-t+1)
                    if diff>>10 and witness is None:witness=[s,n,t,ref,ref^diff]
    return counts,witness

def lend(counts,q):
    sent=[min(max(q-x,0),max(counts[(j+1)%4]-q,0)) for j,x in enumerate(counts)]
    caps=[q+sent[j-1]-sent[j] for j in range(4)]
    if sum(caps)!=4*q or any(c<min(x,q) for c,x in zip(caps,counts)):raise ValueError('loan')
    return [sum(sent),sum(max(x-c,0) for c,x in zip(caps,counts)),max(0,sum(counts)-4*q)]

def batch_for(e):
    for seed in range(64):
        raw=hashlib.shake_256(f'R85AK-v1-{seed}'.encode()).digest(512)
        for i in range(4):yield freeze(e,raw,i)

def evaluate(e,batch):
    digest=hashlib.sha256()
    policy=hashlib.sha256()
    rows={name:{a:[0]*6 for a in modes} for name in streams}
    loans={name:[0]*3 for name in streams}
    loss=reads=0
    for idx,s in enumerate(batch_for(e)):
        batch.append(s)
        if idx%4==0:groups={k:[] for k in streams}
        n=len(s[1])
        for a in 'FDCI':
            m,kept,path=execute(s,a,True)
            digest.update(str((m,kept,path)).encode())
            if a=='F':
                base=path
                for (rec,_),stim in zip(path,s[3]):
                    reads+=len(rec[1])
                    loss+=round((Fraction(3,16)+(Fraction(*rec[4])-Fraction(1+2*stim[0],4))**2)*10**12)
            if path!=base:raise ValueError((idx,a,base,path))
            if a=='I':reduced=len(kept)
        for name,raw in streams.items():
            q=int(raw[-1])
            for a in modes:
                bits,r=watch(n,raw,a,name=='cpu')
                if a=='J':ref=bits
                diff=ref^bits
                if a in 'KE' and diff:raise ValueError((idx,name,a,bits,ref))
                k=reduced if bits>>10 else n
                if a=='E':groups[name].append(k)
                v=[r,diff.bit_count(),diff>>10,bits>>10,k,max(0,k-q)]
                policy.update(encode([bits,*v]))
                for j,x in enumerate(v):rows[name][a][j]+=x
            if idx%4==3:
                loan=lend(groups[name],q)
                policy.update(encode(loan))
                for j,x in enumerate(loan):loans[name][j]+=x
    return [digest.hexdigest(),policy.hexdigest(),reads,loss,rows,loans]

def bench(batch):
    raw=streams['sustained']
    groups=[]
    for j in range(0,len(batch),4):
        groups.append([sum(k<=32 for k in construct(s,'P')[0].window) for s in batch[j:j+4]])
    def run(a):
        if a=='loan':
            for g in groups:lend(g,1)
        elif a=='convert':
            for _ in batch:tuple(map(int,raw))
        elif a in modes:
            for s in batch:watch(len(s[1]),raw,a)
        elif a=='loopD':
            for s in batch:execute(s,'D',False)
        else:
            for s in batch:execute(s,'I' if watch(len(s[1]),raw,a[-1])[0]>>10 else 'D',False)
    keys='J K E B L loopJ loopK loopE loopD convert loan'.split()
    data={k:[] for k in keys}
    for t in range(-1,7):
        for k in keys[t:]+keys[:t]:
            start=now()
            run(k)
            elapsed=now()-start
            if t>=0:data[k].append(elapsed)
    return data

def mem(batch,a,trace):
    raw=streams['sustained']
    gc.collect()
    if trace:tracemalloc.start()
    def read():return tracemalloc.get_traced_memory() if trace else (rss(),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss*1024)
    before=read()
    live=[construct(s,'I' if a!='D' and watch(len(s[1]),raw,a)[0]>>10 else 'D') for s in batch]
    used=read()
    del live
    gc.collect()
    return before,used,read()

if __name__=='__main__':
    batch=[]
    if sys.argv[1]=='mem':
        for e in envs:batch.extend(batch_for(e))
        print(json.dumps(mem(batch,sys.argv[2],sys.argv[3]=='trace')))
    else:
        results={e:evaluate(e,batch) for e in envs}
        print(json.dumps(dict(results=results,faults=faults()),sort_keys=True),flush=True)
        Path(sys.argv[1]).write_text(json.dumps(bench(batch)))
