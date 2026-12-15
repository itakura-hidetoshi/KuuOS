"""Central Core Native R85I-B. Copyright Hidetoshi Itakura. Apache-2.0."""
from fractions import Fraction as F
from itertools import product
from pathlib import Path
import hashlib
import json
import sys

SIGNS = (1, -1)
MODELS = (1, 0, -1)


def require(ok):
    if not ok:
        raise ValueError("finite model invariant failed")


def likelihood(m, xs, ys, prior=F(1, 2)):
    total = 0
    for h, weight in zip(SIGNS, (prior, 1-prior)):
        for x in xs:
            weight *= F(2+x*m*h, 4)
        for y in ys:
            weight *= F(2+y*h, 4)
        total += weight
    return total


def counts(m, xs, ys):
    a, b = xs.count(1), ys.count(1)
    n, k = len(xs), len(ys)
    if not m:
        return F(3**b+3**(k-b), 2**(n+1)*4**k)
    r = (a if m == 1 else n-a) + b
    return F(3**r+3**(n+k-r), 2*4**(n+k))


def replay(events, cutoff):
    mass = {(m,h): F(1,24) for m in MODELS for h in product(SIGNS, repeat=3)}
    seen = set()
    last = -1
    for key, time, axis, kind, sign in events:
        if key in seen or not last < time <= cutoff:
            raise ValueError("duplicate or unavailable")
        require(kind in ("x","y") and axis in range(3))
        seen.add(key)
        last = time
        if sign is None:
            continue
        require(sign in SIGNS)
        for m,h in mass:
            mass[m,h] *= F(2+sign*h[axis]*(m if kind == "x" else 1),4)
        z = sum(mass.values())
        require(z > 0)
        mass = {s:v/z for s,v in mass.items()}
    return mass


def marginal(mass):
    return tuple(sum(v for (m,h),v in mass.items() if m == j) for j in MODELS)


def predict(mass,i):
    return sum(v*F(2+h[i],4) for (_,h),v in mass.items())


def check():
    digest = hashlib.sha256()
    rows = equal = 0
    for n,k in product(range(6),range(3)):
        sums = [0]*3
        for bits in product(SIGNS,repeat=n+k):
            xs,ys = bits[:n],bits[n:]
            ls = [likelihood(m,xs,ys) for m in MODELS]
            require(ls == [counts(m,xs,ys) for m in MODELS])
            require((ls[0] == ls[2]) == (sum(xs)*sum(ys) == 0))
            sums = [a+b for a,b in zip(sums,ls)]
            events = [(j,j,0,"x" if j<n else "y",s) for j,s in enumerate(bits)]
            mass = replay(events,7)
            require(marginal(mass) == tuple(l/sum(ls) for l in ls))
            if not k:
                require(predict(mass,0) == F(1,2))
            digest.update(str((n,k,bits,list(map(str,ls)))).encode())
            rows += 1
            equal += ls[0] == ls[2]
        require(sums == [1]*3)
    require(rows == 441)
    require([likelihood(m,[1],[],F(3,4)) for m in MODELS] == [F(5,8),F(1,2),F(3,8)])
    agree = [2*counts(m,[1],[1]) for m in MODELS]
    require(agree == [F(5,8), F(1,2), F(3,8)])
    require([2*counts(m,[1,1],[]) for m in MODELS] == [F(5,8),F(1,2),F(5,8)])
    x,b,y = ("A",0,0,"x",1),("B",1,1,"x",1),("C",2,0,"y",1)
    flat = (F(1,3),)*3
    require(marginal(replay([b,y],2)) == flat)
    require(replay([x,("N",1,0,"x",None)],1) == replay([x],0))
    for seq in ([x,("A",1,1,"y",1)],[x,y]):
        try:
            replay(seq,1)
        except ValueError as err:
            require(str(err) == "duplicate or unavailable")
        else:
            raise RuntimeError("invalid prefix accepted")
    require(predict(replay([x,b],1),1) == F(1,2))
    post = replay([x,b,y],2)
    require(marginal(post) == (F(5,12),F(1,3),F(1,4)))
    require(predict(post,1) == F(25,48))
    require(marginal(replay([x,b,y,("D",3,1,"y",-1)],3)) [::2] == (F(15,46),)*2)
    gain = sum(max(counts(m,[1],[s])*2 for m in MODELS) for s in SIGNS)/3-F(1,3)
    require(gain == F(1,12))
    return dict(rows=rows, tied=equal, digest=digest.hexdigest(), agreement=list(map(str,agree)),
                transfer="25/48", guess_gain=str(gain), decision="HOLD", production_activation=False)


if __name__ == "__main__":
    role, folder = sys.argv[1:]
    result = check()
    root = Path(folder)
    if role == "audit":
        for arm in ("sandbox","independent"):
            require(json.loads((root/(arm+".json")).read_text()) == result)
        role = "qualification"
    with (root/(role+".json")).open("x") as out:
        print(json.dumps(result,sort_keys=True),file=out)
    print(result)
