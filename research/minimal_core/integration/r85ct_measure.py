from pathlib import Path
import time,os,sys,json,hashlib
root=Path(__file__).parent
ref=sys.argv[1]
exec((root/'r85cs_trial.py').read_text().split("codes=set()")[0])
table=int((root/'R85CT_c2.lean').read_text().split("def table : Nat := ")[1].splitlines()[0])
# One entry per nonempty row. Low column in 7 bits, cumulative count in 12.
buf=bytearray()
total=0
for i in range(128):
    lo=(table>>(16*i))&255
    hi=(table>>(16*i+8))&255
    if lo<=hi:
        check(i==7+len(buf)//3)
        buf.extend((128*total+lo).to_bytes(3,'little'))
        total+=hi+1-lo
check(total==3168 and len(buf)==300)
def row(i):return int.from_bytes(buf[3*i:3*i+3],'little')
def code(w):
    a,_,c=w
    s=sum(w)//128
    v=row(a//s-7)
    return ((v>>7)+c//s-(v&127))*327680+65536*(s==512)+(a%s)*s+c%s
def recover(k):
    n,j=divmod(k,327680)
    l,h=0,100
    while l+1<h:
        m=(h+l)//2
        if row(m)>>7<=n:l=m
        else:h=m
    v=row(l)
    s=256 if j<65536 else 512
    a,c=divmod(j-65536*(s==512),s)
    a+=(l+7)*s
    c+=(n-(v>>7)+(v&127))*s
    return (a,128*s-a-c,c)
for n in range(3168):
    for off in (0,65535,65536,327679):
        k=n*327680+off
        check(unpack(k)==recover(k) and code(recover(k))==k)
weights=[unpack((i*65537)%1038090240) for i in range(4096)]
del cells,index,table
def rss():
    p=Path('/proc/self/statm')
    return int(p.read_text().split()[1])*os.sysconf('SC_PAGE_SIZE') if p.exists() else None
def rank31(w):
    U=sum(w)
    a,b,_=[x-U//24 for x in w]
    return (411113475 if U==65536 else 0)+(a+b)*(a+b+1)//2+b
check(all(rank31(w)==encode(w) for w in weights))
def profile(b,n):
    before=rss()
    t=time.process_time_ns()
    block=bytearray((b*n+7)//8)
    r=0
    bits=0
    pos=0
    enc,dec=(code,recover) if b==30 else (rank31,decode)
    for i in range(n):
        r|=enc(weights[i%4096])<<bits
        bits+=b
        while bits>=8:
            block[pos]=r&255
            pos+=1
            bits-=8
            r>>=8
    check(bits==0)
    r=bits=pos=0
    for i in range(n):
        while bits<b:
            r|=block[pos]<<bits
            bits+=8
            pos+=1
        check(dec(r&((1<<b)-1))==weights[i%4096])
        r>>=b
        bits-=b
    return dict(states=n,width=b,payload=len(block),shared=len(buf) if b==30 else 0,
        cpu_ns=time.process_time_ns()-t,rssBefore=before,rssAfter=rss(),digest=hashlib.sha256(block).hexdigest())
def meter():
    for file in Path('/sys/class/powercap').glob('intel-rapl:[0-9]/energy_uj'):
        try:return int(file.read_text())
        except (ValueError,OSError):pass
    return None
first=meter()
results=[profile(b,n) for n in (1024,16384,262144) for b in ((30,31) if ref=='candidate' else (31,30))]
last=meter()
print(json.dumps(dict(measurements=results,energyMicroJ=last-first if first is not None and last is not None and last>=first else 'NO_DATA',tableDigest=hashlib.sha256(buf).hexdigest())))
