"""R85C. Exact finite fully observed comparison. Hidetoshi Itakura, Apache-2.0."""
from itertools import product
from collections import Counter
from fractions import Fraction as F
import json

def require(p):
    if not p:
        raise ValueError("finite correspondence audit")

# Each entry counts high-state branches among two equiprobable branches.
def backward(k, reward, h, beta):
    v = [0, 0]
    for _ in range(h):
        q = [[(2-j)*(beta*reward[0]+v[0])/F(2) + j*(beta*reward[1]+v[1])/F(2)
              + int(j==1) for j in k[2*s:2*s+2]] for s in (0,1)]
        v = list(map(max,q))
    return q

# No Bellman recurrence here: enumerate all deterministic time/state policies.
# Track probability mass with integer counts at common denominator 2^h.
def forward(k, reward, h, s, first):
    for tail in product((0,1),repeat=2*(h-1)):
        mass = [1-s,s]
        gain = info = 0
        for t in range(h):
            j = [k[2*x+(first if t==0 else tail[2*t-2+x])] for x in (0,1)]
            info = 2*info + 2*sum(m*(b==1) for m,b in zip(mass,j))
            hi = sum(m*b for m,b in zip(mass,j))
            mass = [2*sum(mass)-hi, hi]
            gain = 2*gain + sum(m*r for m,r in zip(mass,reward))
        yield gain,info

def run():
    counts = Counter()
    for k in product(range(3),repeat=4):
        for reward in product((0,1),repeat=2):
            for h in range(1,5):
                for s in (0,1):
                    groups = [list(forward(k,reward,h,s,a)) for a in (0,1)]
                    counts["instances"] += 1
                    counts["policy_evaluations"] += sum(map(len,groups))
                    vals = [max(g for g,_ in rows) for rows in groups]
                    for b in (1,2,128):
                        z = sum(2**(b*r) for r in reward)
                        require(sum(F(2**(b*r),z) for r in reward)==1)
                        q = backward(k,reward,h,b)[s]
                        require([x*2**h for x in q]==[max(b*g+i for g,i in rows) for rows in groups])
                        counts["action_values_checked"] += 2
                        bad = any(v<max(vals) and x==max(q) for v,x in zip(vals,q))
                        counts["outside_reward_optimum_beta_"+str(b)] += int(bad)
                        strict = all(v<max(vals) for v,x in zip(vals,q) if x==max(q))
                        counts["strict_reversal_beta_"+str(b)] += int(strict)
                        if b==128:
                            require(b>h*2**h and not bad)
    require(counts["instances"]==2592 and counts["outside_reward_optimum_beta_1"]>0)
    # deterministic high versus a fair next state
    example = {str(b):list(map(str,backward((2,1,2,1),(0,1),1,b)[0])) for b in (1,2,128)}
    require(example=={"1":["1","3/2"],"2":["2","2"],"128":["128","65"]})
    return dict(counts=dict(counts), shifted_scores_bits=example, authority=False,
                runtime_equivalence=False, calibration=None, generic_pomdp=False)

if __name__=="__main__":
    print(json.dumps(run(),sort_keys=True))
