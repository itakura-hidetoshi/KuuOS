"""K7 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

# Explicit accounting model. 1 slot per bit, reference, depth or declaration.
# One shared prefix length chosen from the current grammar. Atomic fallback.
def build(keys,ref,mode):
    raw=sum(1+len(w) for _,w in keys)
    best=(raw,0,())
    for d in range(2,10) if mode=='learn' else ([3] if mode=='fixed' else []):
        chunks=Counter(w[:d] for _,w in keys if len(w)>d)
        defs=tuple(sorted(p for p,c in chunks.items() if (d-1)*c>d+1))
        if ref:cost=raw-sum((d-1)*chunks[p]-d-1 for p in defs)
        else:cost=sum(1+len(w)-(d-1 if len(w)>d and w[:d] in defs else 0) for _,w in keys)+len(defs)*(d+1)
        best=min(best,(cost,d,defs))
    return best

def evaluate(keys,spec,a,b,ref):
    if ref:return k['observe'](keys,a,b,True)
    _,d,defs=spec
    for n,w in keys:
        if len(w)>d and w[:d] in defs:
            token=defs.index(w[:d])
            def matches(s):
                v=s[:n]
                return v[:d]==defs[token] and v[d:]==w[d:]
        else:
            def matches(s):return s[:n]==w
        if matches(a)!=matches(b):return True
    return False

def run(ref):
    g=k['graph'](ref);out=defaultdict(Counter);digest=hashlib.sha256()
    for r in range(32):
        paths=k['k']['circuits'](g,r)
        tri=paths[:len(paths)//2]
        ext=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
        for seed in range(4):
            banks={m:{} for m in ('raw','fixed','learn')}
            specs={m:(0,0,()) for m in banks}
            for j in range(-16,128):
                v=seed if j<0 else seed+9700
                groups=k['batch'](paths if j<32 else paths+ext,r,v,abs(j),j>=0,ref)
                z=out['shift' if j<32 else 'novel'] if j>=0 else Counter()
                for i,pair in enumerate(k['pairs'](groups,v,abs(j))):
                    if not pair:z['noPair']+=1;continue
                    a,b=pair;z['distinct']+=a!=b;z['pairs']+=1
                    if j>=0:
                        for mode,keys in banks.items():
                            hit=evaluate(keys,specs[mode],a,b,ref)
                            require(not hit or a!=b)
                            z[mode]+=hit;z[mode+'Stock']+=len(keys)
                            digest.update(bytes((hit,*specs[mode][:2])))
                    if j<0 or i%8==0:
                        q=k['new_test'](a,b,ref)
                        if not q:continue
                        for mode,keys in banks.items():
                            if q in keys:continue
                            keys[q]=1
                            while (spec:=build(keys,ref,mode))[0]>64:del keys[next(iter(keys))]
                            z[mode+'Changes']+=spec[1:]!=specs[mode][1:]
                            specs[mode]=spec
    return dict(stats=out,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
