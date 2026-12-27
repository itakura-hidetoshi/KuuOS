"""Synthesize finite witnesses for K9's infinite-horizon inequalities; emit kernel-checkable Lean."""
import sys,json,itertools
def fee(x,r,p):
    return 1+(1 if r else 10)*int(x and p)+int(x and not p)+(3 if r else 10)*int(p and not x)+(4 if r and not x else 0)+1
def find(ref):
    bit=(0,1)
    if ref:
        # Smallest fixed point after normalizing the minimum potential.
        h=[0,0]
        for n in range(40):
            z=[max(min(fee(x,r,p)+h[p] for p in bit) for r in bit) for x in bit]
            g=min(z);v=[t-g for t in z]
            if v==h:break
            h=[(i+j+1)//2 for i,j in zip(h,v)]
        else:raise ValueError('no convergence')
    else:
        g,h=next((d,[a,b]) for d in range(13) for a,b in itertools.product(range(16),repeat=2)
                 if min(a,b)==0 and all(d+(a,b)[x]==max(min(fee(x,r,p)+(a,b)[p] for p in bit) for r in bit) for x in bit))
    act=[min(bit,key=lambda p:(fee(x,r,p)+h[p],p!=r)) for x in bit for r in bit]
    for x in bit:
        assert all(fee(x,r,act[2*x+r])+h[act[2*x+r]]<=g+h[x] for r in bit)
        assert any(all(fee(x,r,p)+h[p]>=g+h[x] for p in bit) for r in bit)
    return dict(gain=g,bias=h,action=act)
def emit(c):
    a,b=c['bias']
    p,q,r,t=['true' if x else 'false' for x in c['action']]
    return f"""def gain10 : Nat := {c['gain']}
def bound10 : Nat := {max(a,b)}
def bias10 (x : Bool) : Nat := if x then {b} else {a}
def policy10 (x y : Bool) : Bool :=
  if x then (if y then {t} else {r}) else (if y then {q} else {p})"""
if __name__=='__main__':
    c=find(sys.argv[1]=='reference')
    print(json.dumps(c,sort_keys=True))
    if len(sys.argv)>2:
        assert emit(c) in open(sys.argv[2]).read()
    else:print(emit(c))
