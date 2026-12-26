from pathlib import Path
import sys
from math import log
ref=sys.argv[1]
src=Path(__file__).with_name('r85cr_r1_'+ref+'.py').read_text().split('from itertools import combinations\nQ=')[0]
def patch(k,v):
    global src
    if src.count(k)!=1:raise ValueError(k)
    src=src.replace(k,v)
patch('        lastWrite=1032','''        lastWrite=1032
        written=0
        gap=[]
        shadow=(1,1,1)
        prevFree=0.
        prevReplay=0.
        rules={}
        def write():
            nonlocal written
            written+=1''')
patch('                slots[i]=None','                write()\n                slots[i]=None')
patch('                    slots[b]=None','                    write()\n                    slots[b]=None')
patch('                slots[i]=p','                write()\n                slots[i]=p')
patch('            before=tuple(slots)','''            before=tuple(slots)
            prior=written
            if arm=='learn':
                for key,(_,when) in list(rules.items()):
                    if t-when>=32:
                        del rules[key]
                        z['retire']+=1''')
patch("                if arm in ('inference','joint') and skip and not feedback:",'''                if arm=='learn' and skip and not feedback:
                    if skip in rules:
                        on=rules[skip][0]
                        z['reuse']+=1
                    else:
                        on=decide('joint',w,skip)
                        z['create']+=1
                    check(on==(skip==3))
                    rules[skip]=(on,t)
                    z['peakRules']=max(z['peakRules'],len(rules))
                elif arm in ('inference','joint') and skip and not feedback:''')
patch("arm in ('supervision','joint')","arm in ('supervision','joint','learn')")
patch("                a,b,c=record(mode,seed,t,on,d,w)",'''                a,b,c=record(mode,seed,t,on,d,w)
                if mode=='auto' and audit:
                    shadow=update(shadow,y if d else None)
                    free=baseline[seed,t][2]
                    rr=osc(w,shadow)
                    ff=osc(w,free)
                    rnd=log((wUnits+24)/(wUnits-24))
                    check(rr<=21/22*prevReplay+rnd+1e-11)
                    check(ff<=21/22*prevFree+rnd+int(b)*log(3)+1e-11)
                    prevFree,prevReplay=ff,rr
                    for tag,other in (('Replay',shadow),('Free',free)):
                        err=abs(sum(predict(w))-sum(predict(other)))
                        z['maxNano'+tag]=max(z['maxNano'+tag],round(err*1e9))
                    codes.add(pack(w))
                    check(unpack(pack(w))==w)
                if arm=='learn':
                    w=pack(w)''')
patch('            if packed and 0<t<1024:w=decode(w)',"""            if arm=='learn' and 0<t<1024:w=unpack(w)
            if packed and 0<t<1024:w=decode(w)""")
patch("                if mode!='raw' and max(w).bit_length()>96:","                if arm!='learn' and mode!='raw' and max(w).bit_length()>96:")
patch('                if packed:\n                    w=encode(w)',"""                if arm=='learn':
                    z['bits']+=30
                elif packed:
                    w=encode(w)""")
patch("            if t>=1032 and len(done)<z['issued']-z['done']:",'''            if audit and mode=='auto' and t>=1032:
                if written!=prior:gap=[]
                elif len(done)<z['issued']-z['done']:
                    gap.append(max(locks,default=-1))
                    verifyGap(gap)
                    traces.add(tuple(gap))
                rows.append([seed,t,written,max(locks,default=-1),z['issued']-z['done']-len(done)])
            if t>=1032 and len(done)<z['issued']-z['done']:''')
patch("        z['done']+=len(done)","        z['actualWrites']+=written\n        z['done']+=len(done)")
patch("    timed=arm in (\"communication\",\"joint\")","    timed=arm in (\"communication\",\"joint\") or (arm=='learn' and compactMode)")
exec(compile(src,"R85CR-instrumented","exec"))
def mesh(M):
    # a,c cell inclusive conservative upper ends. b=1-a-c.
    # posterior monotone: each coordinate increases with itself;
    # opposite coordinate changes denominator according to its likelihood.
    cells={(M//3,M//3)}
    todo=list(cells)
    for i,j in todo:
        for l,r in [(1,3),(3,1),(2,2)]:
            def box(x,y,t,s):
                def val(a,c):
                    d=2*M+(t-2)*a+(s-2)*c
                    return (21*t*a+d)*M,24*d
                n,d=val(x,y+(s>2))
                u,v=val(x+1,y+(s<2))
                return range(max(0,(32768*n-M*d)//(32768*d)),min(M,(32768*u+M*v)//(32768*v)+1))
            for a in box(i,j,l,r):
                for c in box(j,i,r,l):
                    if a+c<=M and (a,c) not in cells:
                        cells.add((a,c))
                        todo.append((a,c))
    check(len(cells)==3168 and all(i+j+2<=M for i,j in cells))
    return sorted(cells)
cells=mesh(128)
index={v:i for i,v in enumerate(cells)}
def pack(w):
    U=sum(w)
    check(U in (32768,65536))
    s=U//128
    a,_,c=w
    k=index[a//s,c//s]*327680+(0 if s==256 else 65536)+(a%s)*s+c%s
    check(0<=k<2**30)
    return k
def unpack(k):
    i,j=divmod(k,327680)
    s=256 if j<65536 else 512
    a,c=divmod(j-(65536 if s==512 else 0),s)
    x,y=cells[i]
    a+=x*s
    c+=y*s
    return a,128*s-a-c,c

def finite(U):
    xs=[(1,1,1)]
    seen=set()
    for w in xs:
        for y in (0,1,None):
            for s in (U,2*U):
                v=grid(update(w,y),s)
                if v not in seen:seen.add(v);xs.append(v)
    return [len(seen),(len(seen)-1).bit_length()]

def osc(w,v):
    from math import log
    a=[log((x*sum(v))/(y*sum(w))) for x,y in zip(w,v)]
    return max(a)-min(a)
def verifyGap(g):
    remain=5
    for j in g:
        if remain>=0:remain-=1;continue
        if remain>=-7 and j<0:remain-=1;continue
        check(j>=0 and (remain>=-8 or j> -remain-9))
        remain=-9-j
    check(len(g)<=16)
from fractions import Fraction as F
def prefix_bound(N):
    # Original rule. A common matrix maps normalized convex combinations
    # into the hull of its normalized images, with positive reweighting.
    A='1011110000000'
    B='1011101110000000'
    words=['0001110110111101110010','000110111111001111101101100',
        '000100001110101110101101101010','000111000000000110111101011100',
        '0000000110110101110111011101100','000111110011110111001101101010']
    def run(s,w):
        for b in w:s=move(s,b,exact(s))
        return s
    init=(1,1,1,0)
    V=[(1,0,0,0),(0,1,0,0),(0,0,1,0)]
    counts=Counter()
    for i in range(N):
        w=words[0 if i==0 else 1 if i==1 else 2 if i<6 else 3 if i<8 else 4 if i<10 else 5]
        check(exact(run(init,A+w))!=exact(run(init,B+w)))
        counts[len(w)]+=1
        for bit in '110':
            check(exact(init))
            init=move(init,bit,True)
            V=[move(s,bit,True) for s in V]
    def sign(v):
        if v[0][3]:
            check(len(set(s[3] for s in v))==1)
            return v[0][3]==3
        # score = p + H(p) - H(1/4) - (1-H(1/4))*b/m
        # slope in p bounded by 3, in b/m by 1.
        a,b,c,_=v[0]
        m=a+b+c
        n=a+2*b+3*c
        d=4*m
        lo,hi=ent(n,d)
        t=5*n-3*d-20*b
        l=min(t*z for z in LN)+5*lo-5*(a+c)*HQ[1]
        h=max(t*z for z in LN)+5*hi-5*(a+c)*HQ[0]
        for i,j,k,_ in v:
            r=i+j+k
            margin=5*LN[1]*(3*abs((i+2*j+3*k)*m-n*r)+4*abs(j*m-b*r))
            check(l*r>margin or h*r< -margin)
        return l>0
    def hull(w,force=False):
        v=V
        for b in w:
            a=sign(v)
            if force:check(a)
            v=[move(s,b,a) for s in v]
        return sign(v)
    hull('110',True)
    check(hull(A+words[-1])!=hull(B+words[-1]))
    return dict(tail=N,finite=dict(counts),tailWord=words[-1],bound=31)
def independentCover():
    # Direct four-corner bounds, no derivative signs used.
    seen={(42,42)}
    todo=list(seen)
    while todo:
        a,c=todo.pop()
        for y in (0,1,None):
            corners=[update((i,128-i-j,j),y) for i in (a,a+1) for j in (c,c+1)]
            def axis(k):
                v=[F(128*w[k],sum(w)) for w in corners]
                return range(int(min(v)-F(1,256)),int(max(v)+F(1,256))+1)
            for i in axis(0):
                for j in axis(2):
                    if (i,j) not in seen:
                        seen.add((i,j))
                        todo.append((i,j))
    check(sorted(seen)==cells)
independentCover()
codes=set()
traces=set()
rows=[]
audit=True
compactMode=False
loop('ideal')
base=loop('auto','base')
old=rows[:]
rows.clear()
learn=loop('auto','learn')
check(rows==old)
for k in ('trace','wait','done','search','wire','actualWrites','obsDiff','high'):
    check(base[k]==learn[k])
check(base['trace']=='530bf53f8702077bc6ceb3c6e4719c13bea8562bc83f14ffaf8f3206754debde')
report=dict(base=base,learn=learn,codes=len(codes),levels=[finite(U) for U in (24,48,96)],gaps=sorted(traces),
            cells=len(cells),table=hashlib.sha256(str(cells).encode()).hexdigest(),
            rows=hashlib.sha256(str(rows).encode()).hexdigest(),recursion=prefix_bound(100))
compactMode=True
audit=False
compact=loop('auto','learn')
prior=loop('auto','joint')
for k in ('trace','wait','done','search','wire','actualWrites','obsDiff','high','controlBits'):
    check(compact[k]==prior[k])
report['compact']={k:compact[k] for k in ('bits','controlBits','authMsgs','trace')}
print(json.dumps(report,sort_keys=True))
if len(sys.argv)>2:
    audit=False
    cost={'joint':[],'learn':[]}
    for i in range(4):
        for arm in (list(cost) if i%2==0 else list(reversed(cost))):
            t0=time.process_time_ns()
            v=loop('auto',arm)
            cost[arm].append(time.process_time_ns()-t0)
            check(v['trace']==base['trace'])
    Path(sys.argv[2]).write_text(json.dumps(cost))
