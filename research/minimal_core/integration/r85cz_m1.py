from pathlib import Path
import json,sys
base=Path('research/minimal_core/evidence/kansho/k14-continuity-52078474439/offer-4192')
source=json.loads((base/'pressure.json').read_text())
exec((base/'pressure.py').read_text().split('if __name__')[0])
answer={}
for name,rows,expected in zip(source['order'],source['rows'],source['results']):
    assert study(rows)==expected
    out=[]
    for pad,cpu,wall,miss,total,short,full in expected:
        hist={}
        lower=upper=exact=partial=0
        for seed,stride,i,n,pc,pw,ac,aw in sorted(rows):
            k=(seed,stride)
            m=hist.get(k,0) if pad=='prior_max' else pad
            u=(pc//n*(100+m)+99)//100
            v=(pw//n*(100+m)+99)//100
            if sys.argv[1]=='sandbox':
                q=min(n,cpu//u,wall//v)
                bad=ac>cpu or aw>wall
                lo=bad and q==n
                hi=bad and q>0
            else:
                q=max(j for j in range(n+1) if u*j<=cpu and v*j<=wall)
                # Extremal nonnegative decompositions of both observed totals.
                outcomes=[]
                for loc in [0,n-1]:
                    c=[0]*n;w=[0]*n
                    c[loc]=ac;w[loc]=aw
                    outcomes.append(sum(c[:q])>cpu or sum(w[:q])>wall)
                lo=min(outcomes);hi=max(outcomes)
            lower+=lo;upper+=hi;exact+=q;partial+=q<n
            hist[k]=max(m,(100*ac+pc-1)//pc-100,(100*aw+pw-1)//pw-100)
        assert (exact,partial,lower)==(total,short,full)
        out.append([pad,cpu,wall,miss,total,lower,upper])
    answer[name]=out
print(json.dumps(answer,separators=(',',':'),sort_keys=True))
