"""K7 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

def run(ref):
    g=k['graph'](ref);digest=hashlib.sha256();z=Counter()
    for r in range(32):
        paths=k['k']['circuits'](g,r)
        for seed in range(8):
            requests=Counter()
            for j in range(256):
                groups=k['batch'](paths,r,8000+seed,j,j%128>=64,ref)
                for pair in k['pairs'](groups,seed,j):
                    if not pair:continue
                    a,b=pair;q=k['new_test'](a,b,ref)
                    if not q:continue
                    z['demand']+=1
                    requests[q]+=1
                    if not ref:
                        for price in (2,5,12):
                            n=requests[q]
                            z['online'+str(price)]+=(1 if n<price else price if n==price else 0)
                # Epoch expiry is observed after the requests, never given to chargeNow.
                if mix(seed,r,j)%100<8 or j==255:
                    z['episodes']+=len(requests)
                    for price in (2,5,12):
                        for q,n in sorted(requests.items()):
                            if ref:
                                opt=min([n]+[wait+price for wait in range(n)])
                                z['online'+str(price)]+=n if n<price else 2*price-1
                            else:opt=min(price,n)
                            z['offline'+str(price)]+=opt
                            z['alwaysBuy'+str(price)]+=price
                            z['peakPrice'+str(price)]+=int(n==price)
                            digest.update(repr((r,seed,j,q,n,opt)).encode())
                    requests.clear()
    for price in (2,5,12):
        require(price*z['online'+str(price)]<=(2*price-1)*z['offline'+str(price)])
    return dict(stats=z,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
