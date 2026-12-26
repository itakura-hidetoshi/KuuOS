"""Follow-up after trial 1. Each method retains at most sixteen queries. Separate held-out seeds."""
from pathlib import Path
from collections import Counter,defaultdict
import json,runpy,sys,hashlib
k6=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
lib=k6['lib'];require=lib['require'];mix=lib['mix']
arms=('frozen','cold','transfer','whole','random','positions')

def put(bank,q):
    if q in bank:return
    if len(bank)==16:del bank[next(iter(bank))]
    bank[q]=1

def update(banks,a,b,z,ref,training):
    if a==b:return
    q=k6['new_test'](a,b,ref)
    if training:put(banks['frozen'],q)
    if not training:put(banks['cold'],q)
    put(banks['transfer'],q)
    put(banks['whole'],(max(len(a),len(b)),a))
    n=1+z%max(len(a),len(b))
    put(banks['random'],(n,a[:n]))

def run(ref):
    g=k6['graph'](ref)
    stats=defaultdict(Counter);by=[];digest=hashlib.sha256()
    for seed in range(8):
        per=Counter()
        for r in range(32):
            paths=lib['k']['circuits'](g,r)
            tri=paths[:len(paths)//2]
            longer=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
            banks={x:{} for x in arms}
            for j in range(16):
                groups=k6['batch'](paths,r,seed,j,False,ref)
                for i,pair in enumerate(k6['pairs'](groups,seed,j)):
                    if pair:update(banks,*pair,mix(seed,j,i),ref,True)
            for j in range(256):
                part=('similar','shift','novel','return')[j//64]
                z=stats[part];use=paths if part!='novel' else paths+longer
                groups=k6['batch'](use,r,2222+seed,j,part in ('shift','novel'),ref)
                for i,pair in enumerate(k6['pairs'](groups,2222+seed,j)):
                    if pair is None:z['noPair']+=1;continue
                    a,b=pair;z['paired']+=1;z['distinct']+=a!=b
                    v=0
                    for h,arm in enumerate(arms):
                        bank=banks[arm]
                        require(len(bank)<=16)
                        if arm=='positions':
                            # One length query and nine padded position queries. Different grammar.
                            f=len(a)!=len(b) or any(x!=y for x,y in zip(a,b))
                        else:f=k6['observe'](bank,a,b,ref)
                        require(not f or a!=b)
                        z[arm]+=f;per[arm]+=f;v|=int(f)<<h
                    digest.update(bytes([v]))
                    if i%8==0:update(banks,a,b,mix(seed+100,j,i),ref,False)
        by.append(dict(per))
    return dict(paired=by,stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
