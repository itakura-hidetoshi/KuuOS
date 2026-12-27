"""K10 delayed generation tests and paired replay. Standard library only.
Run python -I -B kansho_k10_counterfactual.py candidate > trial.json
then python -I -B kansho_delay.py trial.json
"""
from itertools import product
from pathlib import Path
import hashlib, json, sys

def check(p):
    if not p:
        raise ValueError("replay mismatch")

def exhaustive():
    # Does ANY acceptance table work for this sequence of states?
    # A table entry (receiver state, transmitted birth time) cannot be
    # required true by one delivery and false by another.
    cases = feasible = 0
    for d in range(6):
        for k in range(1,7):
            count = 0
            for states in product(range(k), repeat=d+1):
                cases += 1
                table = set(enumerate(states))
                if all((birth,s) not in table for t,s in enumerate(states)
                       for birth in range(t)):
                    count += 1
            feasible += count
            check((count > 0) == (k > d))
    return cases, feasible

def asynchronous():
    # All packet ages, including expired ones. Check a ring update
    # against an absolute-clock reference. No assumed delivery order.
    valid = expired = aliases = 0
    for d in range(65):
        k = d+1
        ring = 0
        for t in range(512):
            for age in range(min(t,2*k)+1):
                birth = t-age
                accepted = ring == birth % k
                if age <= d:
                    check(accepted == (birth == t))
                    valid += 1
                else:
                    expired += 1
                    aliases += int(accepted)
                    check(accepted == (age in (k,2*k)))
            ring = 0 if ring == d else ring+1
    return valid, expired, aliases

def paired(path):
    raw = Path(path).read_bytes()
    check(hashlib.sha256(raw).hexdigest() ==
          "15bc7525f28d5c77bca422752d2d0894ab6fe7dabca2803306fe59f2ffe8360b")
    a=json.loads(raw)
    check(len(a["by"]) == 12)
    out={}
    for p in [*a["stats"],"total"]:
        ps=list(a["stats"]) if p=="total" else [p]
        def total(k):
            return sum(a["stats"][s][k] for s in ps)
        out[p]={"pairs":total("pairs"),"distinct":total("distinct")}
        for m in ["fifo","protect","local","cold","feedback","blank"]:
            def hits(row,mode):
                return sum(row["hits"][s][mode] for s in ps)
            check(sum(hits(r,m) for r in a["by"]) == total(m))
            delta=[hits(r,m)-hits(r,"fifo") for r in a["by"]]
            out[p][m]=[total(m),sum(x>0 for x in delta),sum(x<0 for x in delta)]
    return out

if __name__=="__main__":
    print(json.dumps(dict(prefix=exhaustive(),delivery=asynchronous(),
                          hits_wins_losses_vs_fifo=paired(sys.argv[1])),sort_keys=True))
