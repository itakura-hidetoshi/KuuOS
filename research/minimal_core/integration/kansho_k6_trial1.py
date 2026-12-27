"""K6 ordered tag prefix probes induced by same-reading conflicts. Research only."""
from pathlib import Path
from collections import Counter,defaultdict
import json,hashlib,runpy,sys
lib=runpy.run_path(str(Path(__file__).with_name('kansho_k5_trial1.py')))
k,mix,require=(lib[n] for n in ('k','mix','require'))
def graph(ref):
    g=[set() for i in range(32)]
    for a,b in k['k']['triangles' if ref else 'physical']():
        g[a].add(b);g[b].add(a)
    require(sum(map(len,g))==180)
    return g

def batch(paths,r,seed,j,shift,ref):
    # K5 environment with longer histories and no externally assigned concept labels.
    data=lib['scene'](paths,r,seed,j,shift,ref)
    groups=defaultdict(list)
    for w,reading in data.items():
        def tag(a,b):
            z=mix(seed,min(a,b)*32+max(a,b),j*7919)
            rate=(61 if (a+b)%3==0 else 6) if not shift else (48 if (a+b)%3==1 else 12)
            return int((z>>8)%100<rate)
        bits=''.join(str(tag(a,b)) for a,b in zip(w,w[1:]))
        require((int(bits[0]),int(bits[-1]))==reading[1:])
        groups[reading].append(bits)
    return [g for g in groups.values() if len(g)>1]

# Trailing position is separate from the observed prefix; take n may truncate.
def new_test(a,b,ref):
    if ref:
        for n in range(1,max(len(a),len(b))+1):
            if a[:n]!=b[:n]:return (n,a[:n])
        return None
    n=0
    while n<min(len(a),len(b)) and a[n]==b[n]:n+=1
    return None if a==b else (n+1,a[:n+1])

def observe(bank,a,b,ref):
    if ref:
        return any((a[:n]==p)!=(b[:n]==p) for n,p in bank)
    for n,p in bank:
        if len(p)==n and n<=len(a) and n<=len(b):
            if a.startswith(p)!=b.startswith(p):return True
        elif (a[:n]==p)!=(b[:n]==p):return True
    return False

def pairs(groups,seed,j):
    for i in range(16):
        if not groups:yield None;continue
        z=mix(seed,i,j*331)
        g=groups[z%len(groups)]
        k0=(z>>7)%len(g)
        yield g[k0],g[(k0+1+(z>>15)%(len(g)-1))%len(g)]

arms=['endpoint','frozen','cold','warm','fifo16','reset']
def run(ref):
    g=graph(ref)
    score={part:{a:Counter() for a in arms} for part in ('similar','shift','novel','return')}
    totals=Counter();lengths=Counter();paired=[];digest=hashlib.sha256()
    for seed in range(8):
        per=Counter()
        for r in range(32):
            paths=k['circuits'](g,r)
            tri=paths[:len(paths)//2]
            longer=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
            prior={}
            for j in range(16):
                for pair in pairs(batch(paths,r,seed,j,False,ref),seed,j):
                    if pair and (q:=new_test(*pair,ref)):prior[q]=1
            banks={a:dict(prior) if a in ('frozen','warm','reset') else {} for a in arms}
            banks['fifo16']=dict(list(prior.items())[-16:])
            seen={a:set(banks[a]) for a in arms}
            totals['prior']+=len(prior)
            for j in range(256):
                part=('similar','shift','novel','return')[j//64]
                use=paths if part!='novel' else paths+longer
                groups=batch(use,r,1111+seed,j,part in ('shift','novel'),ref)
                for i,pair in enumerate(pairs(groups,seed,j)):
                    t=j*16+i
                    if t%256==0 and t: banks['reset'].clear()
                    if pair is None:
                        totals['noPair']+=1;continue
                    a,b=pair;distinct=a!=b
                    # Evaluate before observing full audit. No implicit equality from silence.
                    audit=t%8==0
                    q=new_test(a,b,ref) if audit else None
                    if q:
                        require((a[:q[0]]==q[1])!=(b[:q[0]]==q[1]))
                        lengths[q[0]]+=1
                    packet=0
                    for idx,arm in enumerate(arms):
                        z=score[part][arm];bank=banks[arm]
                        found=observe(bank,a,b,ref)
                        require(not found or distinct)
                        packet|=int(found)<<idx
                        z['paired']+=1;z['distinct']+=distinct;z['separated']+=found
                        z['hold']+=not found;z['stock']+=len(bank);z['peak']=max(z['peak'],len(bank))
                        per[arm]+=found
                        if q and arm not in ('endpoint','frozen') and q not in bank:
                            if arm=='fifo16' and len(bank)>=16:del bank[next(iter(bank))]
                            z['reacquired' if q in seen[arm] else 'born']+=1
                            bank[q]=1;seen[arm].add(q)
                    digest.update(bytes([packet,distinct,audit]))
        paired.append(dict(per))
    return dict(stats=score,events=totals,byDepth=lengths,paired=paired,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
