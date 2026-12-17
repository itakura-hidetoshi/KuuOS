"""Independent offline window reconstruction, signed forecasts and error counts."""
import hashlib,json,sys

def direction(n):
    return (n>0)-(n<0)

def verify(env,observed):
    names='local frozen lag1 lag4 lag8 central cut own swap replay sham'.split()
    sums={a:[[0]*6 for _ in range(6)] for a in names}
    dig={a:hashlib.sha256() for a in names}
    for seed in range(256):
        data=hashlib.shake_256(b'R85V-v1-%d'%seed).digest(48*8)
        signals=[[2*(data[t*8+(0 if env=='common' else i)]&1)-1 for i in range(4)] for t in range(48)]
        paths={a:bytearray(384) for a in names}
        pool=[0]*48
        cells=[]
        for i in range(4):
            y=[]
            ports=[]
            for t,x in enumerate(signals):
                right=env=='switch' or (env=='split' and i in (0,2))
                v=x[i] if env=='null' else x[(i+(1 if right and t>23 else 3))%4]
                y.append(-v if data[8*t+4+i]&3==0 else v)
                ports.append({-1:x[(i+3)%4],1:x[(i+1)%4],0:0})
            scores=[]
            for swap in (False,True):
                diffs=[y[t]*(p[1]-p[-1])*(-1 if swap and 32<=t<40 else 1)
                       for t,p in enumerate(ports)]
                scores.append([sum(diffs[max(0,t-8):t]) for t in range(49)])
                if not swap:reference=diffs[-8:]
                elif diffs[-8:]!=reference:raise ValueError('history')
            if scores[0][48]!=scores[1][48]:raise ValueError('end')
            pool=[a+b for a,b in zip(pool,scores[0])]
            cells.append((y,ports,scores))
        for i,(ys,ports,(base,alt)) in enumerate(cells):
            for a in names:
                last=0
                for t,y in enumerate(ys):
                    j=t
                    if a.startswith('lag'):j=max(0,t-int(a[-1]))
                    if a=='frozen':j=min(t,24)
                    s=pool[t] if a=='central' else alt[t] if a=='swap' else base[j]
                    g=0 if a in ('own','cut') else direction(s)
                    x=signals[t][i] if a=='own' else ports[t][-g if a=='swap' and 32<=t<40 else g]
                    row=sums[a][t//8]
                    row[0]+=4 if x==0 else 1 if x==y else 9
                    row[2+g]+=1
                    row[4]+=int(last!=g)
                    row[5]+=int(x!=ports[t][direction(base[t])])
                    last=g
                    k=8*t+2*i
                    paths[a][k]=g+1
                    paths[a][k+1]=x+2
        for a in names:dig[a].update(hashlib.sha256(paths[a]).digest())
    for a in names:
        if observed.pop(a)!=[sums[a],dig[a].hexdigest()]:raise ValueError((env,a))
    if observed:raise ValueError('extra')
    print(env,'11 arms, 256 tables, 1024 final windows verified')

data=json.load(open(sys.argv[1]))
for env in ('stable','switch','split','common','null'):verify(env,data.pop(env))
if data:raise ValueError('extra')
