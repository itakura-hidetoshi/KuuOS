"""Local corroboration. Execute alongside the candidate and RESULTS JSON."""
import pathlib,math,json
here=pathlib.Path(__file__).resolve().parent
source=(here/'r85cq_r2_candidate.py').read_text().split('out=dict(deep=deep()')[0]
exec(source)
ref=json.loads((here.parent/'design/R85CQ_RESULTS_20261226.json').read_text())
raw=record
obs={}
def record(mode,seed,t,on,d,w):
    obs[mode,seed,t]=d,w
    return raw(mode,seed,t,on,d,w)
for mode in ['ideal','grid','auto']:
    check(loop(mode)==ref['runs'][mode])
def tv(w,u):
    return sum(abs(x*sum(u)-y*sum(w)) for x,y in zip(w,u))/(2*sum(u)*sum(w))
def audit(mode):
    gaps={}
    maximum=equal=score=shadow=0
    for seed in range(16):
        last=-10000
        bound=0
        replay=(1,1,1)
        for t in range(1024):
            d,w=obs[mode,seed,t]
            e,u=obs['ideal',seed,t]
            y=int(mix(seed,0,t)%4<(3 if t//32%2 else 1))
            replay=normalize(update(replay,y if d else None))
            shadow=max(shadow,tv(w,replay))
            delta=abs(sum(predict(w))-sum(predict(replay)))
            score=max(score,delta)
            if d!=e:last=t
            r=24/sum(w)
            bound=21/22*(bound+(math.log(3) if d!=e else 0))+math.log((1+r)/(1-r))
            ratios=[math.log(x)-math.log(z) for x,z in zip(w,u)]
            check(max(ratios)-min(ratios)<=bound+1e-10)
            x=tv(w,u)
            maximum=max(maximum,x)
            if last<0:equal=max(equal,x)
            for n in [0,1,4,8,16,32,64,128]:
                if last>=0 and t-last>=n:
                    count,peak=gaps.get(n,(0,0))
                    gaps[n]=(count+1,max(x,peak))
    return dict(fullPeak=maximum,preFirst=equal,shadowPeak=shadow,scorePeak=score,after=gaps)

# Exact grid-state reconstruction. A fixed table trained on the first 128 epochs.
def canonical(lengths):
    x=n=0
    a={}
    for i in sorted(range(16),key=lambda i:(lengths[i],i)):
        x<<=lengths[i]-n
        n=lengths[i]
        check(x<2**n)
        a[i]=format(x,'0%db'%n)
        x+=1
    return a
def memory(mode):
    def row(t):
        for seed in range(16):
            w=obs[mode,seed,t][1]
            n=sum(w).bit_length()-1
            check(n in (15,16))
            for v in w[:2]:yield n,v
    counts={i:1 for i in range(16)}
    for t in range(128):
        for n,v in row(t):counts[v>>(n-4)]+=1
    tab=huff(counts)
    lengths=[len(tab[i]) for i in range(16)]
    check(max(lengths)<=15)
    codes=canonical(lengths)
    inverse={v:k for k,v in codes.items()}
    def size(U):
        r=U-3*(U//24)
        return (r+1)*(r+2)//2
    low=size(32768)
    sizeAll=low+size(65536)
    width=(sizeAll-1).bit_length()
    cut=(1<<width)-sizeAll
    def encode(w):
        U=sum(w)
        a,b,c=[x-U//24 for x in w]
        check(min(a,b,c)>=0)
        j=(a+b)*(a+b+1)//2+b+(low if U==65536 else 0)
        check(j<sizeAll)
        return format(j if j<cut else j+cut,'0%db'%(width-(j<cut)))
    def decode(bits):
        j=int(bits[:width-1],2)
        if j>=cut:j=int(bits,2)-cut
        U=65536 if j>=low else 32768
        if U==65536:j-=low
        s=(math.isqrt(8*j+1)-1)//2
        b=j-s*(s+1)//2
        x,y=s-b+U//24,b+U//24
        return x,y,U-x-y
    ranked=0
    for t in range(128,1024):
        for seed in range(16):
            w=obs[mode,seed,t][1]
            bits=encode(w)
            check(decode(bits)==w)
            ranked+=len(bits)
    flat=payload=table=0
    saving=[]
    for t in range(128,1024):
        f=p=16
        for n,v in row(t):
            k=n-4
            bit=codes[v>>k]+format(v%(1<<k),'0%db'%k)
            j=next(j for j in range(1,len(bit)+1) if bit[:j] in inverse)
            check((inverse[bit[:j]]<<k)+int(bit[j:],2)==v)
            f+=n
            p+=len(bit)
        flat+=f
        payload+=p
        table+=64
        saving.append(f-p)
    return dict(low=low,sizeAll=sizeAll,width=width,ranked=ranked,fixedWidthTotal=width*16*896,flat=flat,payload=payload,withTable=payload+table,table=table,
        trainingCounterTicks=128*16*13,lengths=lengths,
        identicalCohortsToAmortize=(table//sum(saving)+1 if sum(saving)>0 else None))
print(json.dumps({m:dict(error=audit(m),memory=memory(m)) for m in ('grid','auto')},sort_keys=True))
