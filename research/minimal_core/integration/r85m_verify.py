"""Reconstruct from sufficient counts and integer bit planes without candidate imports."""
import math,json,sys
from itertools import product

def check(ok):
    if not ok:
        raise ValueError("intervention mismatch")

def scores(n):
    if n is None:
        a=b=c=1
    else:
        a,b,c=5**n*3**(3-n),64,3**n*5**(3-n)
    def h(p):
        return -sum(q*math.log2(q) for q in [p,1-p])
    s=a+b+c
    p=(4*s+a-c)/(8*s)
    return (round(h(p)-(a+c)/s*h(3/8)-b/s,12),round(1-h(2*p-.5),12))

def memory(src):
    count=[0,0]
    for ns in product(range(4),repeat=3):
        weight=math.prod(math.comb(3,n) for n in ns)
        for k in range(2):
            def winners(reset):
                z=[scores(None if reset and j==src else n)[k] for j,n in enumerate(ns)]
                return {j for j,v in enumerate(z) if v==max(z)}
            count[k]+=weight*(winners(True)!=winners(False))
    # Odd exposure count excludes a=c. Every subsequent update is injective.
    return [[m*int(j==src) for j in range(5)] for m in (1024,3072)]+[count]

def vote(a,b,flip=0):
    left=((b<<1)&31 | b>>4)^flip
    right=(b>>1) | ((b&1)<<4)
    return (left&right) | (a&(left|right))

def path(a,b,arm):
    if arm=='command':
        return [31*int(a.bit_count()>2),31*int(b.bit_count()>2)]
    if arm=='freeze':
        return [a,b]
    if arm=='cross':
        return [vote(a,b),vote(b,a)]
    return [vote(a,a),vote(b,b)]

def verify(arm,shock):
    result=[[0,0] for _ in range(12)]
    delays=[0]*6
    for a,b in product(range(32),repeat=2):
        goal=31*int(a.bit_count()>2)
        seq=[[a,b]]
        for _ in range(5):
            seq.append(path(*seq[-1],arm))
        seq.append([n^shock for n in seq[-1]])
        for _ in range(5):
            seq.append(path(*seq[-2 if arm=='replay' and len(seq)==7 else -1],arm))
        for t,(u,_) in enumerate(seq):
            result[t][0]+=2*(u==goal)
            result[t][1]+=2*(u in (0,31))
        if seq[5][0]==goal:
            bits=''.join(str(int(u==goal)) for u,_ in seq[6:])
            delays[bits.find('11')]+=2 # -1 indexes censor bin
    return [result,delays]

data=json.load(open(sys.argv[1]))
check(data['memory']==[memory(i) for i in range(3)])
check(data['edge_changed_of_32']==sum(vote(i,i,2)!=vote(i,i) for i in range(32))==16)
check(data['arms']=={k:[verify(k,b) for b in (0,1)] for k in
      ('command','freeze','cross','intact','sham','replay')})
check((data['direct_cut'],data['organization'],data['adoption'])==('NO_DATA','HOLD','NO_CHANGE'))
print('degree counts, bit votes, 12 trajectories, censoring and scope verified')
