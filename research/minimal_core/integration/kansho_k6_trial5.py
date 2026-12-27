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
    return [[(reading,w) for w in g] for reading,g in groups.items() if len(g)>1]

def pairs(groups,seed,j):
    for i in range(16):
        if not groups:yield None;continue
        z=mix(seed,i,j*331)
        g=groups[z%len(groups)]
        k0=(z>>7)%len(g)
        yield g[k0],g[(k0+1+(z>>15)%(len(g)-1))%len(g)]


def differences(a,b,ref):
    if ref:
        from itertools import zip_longest
        return {j for j,(x,y) in enumerate(zip_longest(a,b)) if x!=y}
    return {j for j in range(max(len(a),len(b))) if a[j:j+1]!=b[j:j+1]}

def run(ref):
    g=graph(ref)
    stats=defaultdict(Counter)
    digest=hashlib.sha256()
    for r in range(32):
        paths=k['circuits'](g,r)
        tri=paths[:len(paths)//2]
        longer=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
        for seed in range(8):
            local=defaultdict(set);globalSet=set();cold=defaultdict(set)
            for j in range(-16,256):
                training=j<0
                part=('similar','shift','novel','return')[max(0,j)//64]
                v=seed if training else 3333+seed
                groups=batch(paths+longer if part=='novel' else paths,r,v,abs(j),part in ('shift','novel'),ref)
                for i,pair in enumerate(pairs(groups,v,abs(j))):
                    if pair is None:
                        if not training:stats[part]['noPair']+=1
                        continue
                    (base,a),(same,b)=pair
                    require(base==same)
                    # No dependence on a current hidden label to select the probes.
                    if not training:
                        z=stats[part];z['pairs']+=1;z['distinct']+=a!=b
                        packet=0
                        for l,(arm,bank) in enumerate([('local',local[base]),('shared',globalSet),('cold',cold[base])]):
                            # Compare current answers, with an explicit end marker.
                            if ref:hit=bool(bank & differences(a,b,True))
                            else:hit=any(a[h:h+1]!=b[h:h+1] for h in bank)
                            require(not hit or a!=b)
                            z[arm]+=hit;z[arm+'Calls']+=len(bank);packet|=int(hit)<<l
                        digest.update(bytes([packet]))
                    if training or i%8==0:
                        d=differences(a,b,ref)
                        if not training:
                            z['newLocal']+=len(d-local[base]);z['newShared']+=len(d-globalSet)
                            cold[base].update(d)
                        local[base].update(d);globalSet.update(d)
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
