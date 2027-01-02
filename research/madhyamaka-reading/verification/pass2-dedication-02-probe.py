"""Isolated proposal. It never changes PhaseBank, C60 or execution authority.
Run with the exact pinned phase_axes.py file as its single CLI argument.
The target is a histogram, NOT order, raw rotations or action permission.
"""
from itertools import combinations_with_replacement
from importlib.util import spec_from_file_location, module_from_spec
from collections import Counter
import sys, json, subprocess

PIN_BLOB = "7d07676234149605b909a6c66492c538c2c8ede6"
M = tuple(tuple(pow(4, j*i, 11) for i in range(5)) for j in range(5))

def residues(n, readings):
    if type(n) is not int or n < 0 or len(readings) != 4 or any(type(i) is not int or not 0 <= i < 11 for i in readings):
        raise ValueError("invalid count scope")
    v = (n % 11, *readings)
    r = tuple(9 * sum(pow(4, (-i*j) % 5, 11)*v[j] for j in range(5)) % 11 for i in range(5))
    k, rem = divmod(n - sum(r), 11)
    if k < 0 or rem:
        raise ValueError("inconsistent length and observations")
    return r, k

def moment(row, degree):
    if degree not in (1,2):
        raise ValueError("unknown axis")
    row = tuple(row)
    if any(type(i) is not int or not 0 <= i < 5 for i in row):
        raise ValueError("phase outside Fin 5")
    return sum(i**degree for i in row) % 5

def decode(n, old, s1=None, s2=None):
    """Only fresh, independently acquired, same-scope readings are admissible.
    Return a candidate count vector, not a declaration of physical equality.
    Unknown/fabricated/stale readings cannot be authenticated by this function.
    """
    if old is None or n is None:
        return ("NO_DATA", None)
    try:
        r, k = residues(n, old)
    except (ValueError, TypeError):
        return ("INCONSISTENT", None)
    if k > 2:
        return ("HOLD_NEW_FAMILY", None)
    if any(s is not None and (type(s) is not int or not 0 <= s < 5) for s in (s1,s2)):
        return ("INCONSISTENT", None)
    if k > 0 and s1 is None:
        return ("REQUEST_MOMENT_1", None)
    if k > 1 and s2 is None:
        return ("REQUEST_MOMENT_2", None)
    selected = []
    for ks in combinations_with_replacement(range(5), k):
        c = tuple(r[i]+11*ks.count(i) for i in range(5))
        if s1 is not None and sum(i*c[i] for i in range(5)) % 5 != s1:
            continue
        if s2 is not None and sum(i*i*c[i] for i in range(5)) % 5 != s2:
            continue
        selected.append(c)
    if len(selected) != 1:
        return ("INCONSISTENT" if not selected else "HOLD_AMBIGUOUS", None)
    return ("HISTOGRAM_CANDIDATE", selected[0])

def hist(n, d=5):
    if d == 1:
        yield (n,)
    else:
        for i in range(n+1):
            for rest in hist(n-i,d-1):
                yield (i,*rest)

def read_counts(c):
    return tuple(sum(x*y for x,y in zip(a,c)) % 11 for a in M[1:])

def verify(path):
    actual = subprocess.check_output(["git","hash-object",path], text=True).strip()
    assert actual == PIN_BLOB, (actual, PIN_BLOB)
    spec=spec_from_file_location("phase_axes",path)
    phase=module_from_spec(spec); sys.modules[spec.name]=phase; spec.loader.exec_module(phase)
    bank=phase.PhaseBank()
    stats=Counter()
    for n in range(33):
        old_keys=set(); full_keys=set()
        for c in hist(n):
            old=read_counts(c)
            r,k=residues(n,old)
            assert r == tuple(i%11 for i in c)
            s1=sum(i*c[i] for i in range(5))%5
            s2=sum(i*i*c[i] for i in range(5))%5
            assert decode(n,old,s1,s2)==("HISTOGRAM_CANDIDATE", c)
            if n<=21:
                assert decode(n,old,s1)==("HISTOGRAM_CANDIDATE",c)
            if k==0:
                assert decode(n,old)==("HISTOGRAM_CANDIDATE",c)
            elif k==1:
                assert decode(n,old)[0]=="REQUEST_MOMENT_1"
            else:
                assert decode(n,old,s1)[0]=="REQUEST_MOMENT_2"
            if old in old_keys: stats["old_duplicate_keys"]+=1
            old_keys.add(old)
            key=(old,s1,s2)
            assert key not in full_keys
            full_keys.add(key)
            stats["histograms"]+=1
            stats[f"K{k}"]+=1
            # Check actual PhaseBank._read on deterministic sparse sample and all pure rows.
            if stats["histograms"]%257==0 or max(c)==n:
                row=tuple(i for i,v in enumerate(c) for _ in range(v))
                assert tuple(bank._read(row,j) for j in range(1,5))==old
                assert (moment(row,1),moment(row,2))==(s1,s2)
                stats["actual_read_samples"]+=1
    examples = [([0]*11,[1]*11),([0]*11+[4]*11,[1]*11+[3]*11),
                ([0]*22+[4]*11,[1]*22+[2]*11),([0,1],[1,0])]
    for i,(x,y) in enumerate(examples):
        r=phase.PhaseBank().compare(x,y)
        assert r.status=="HOLD" and r.request=="seek a different test family"
        assert phase.PhaseBank(ordered=True).compare(x,y).status=="SEPARATED"
        m=[(moment(x,j),moment(y,j)) for j in (1,2)]
        if i==0: assert m[0][0]!=m[0][1]
        if i==1: assert m[0][0]==m[0][1] and m[1][0]!=m[1][1]
        if i>=2: assert all(a==b for a,b in m)
        print("boundary",len(x),r.status,m)
    assert decode(33,(0,0,0,0),4,1)[0]=="HOLD_NEW_FAMILY"
    assert decode(0,(0,0,0,0),1)[0]=="INCONSISTENT"
    assert decode(None,None)[0]=="NO_DATA"
    print(json.dumps(stats,sort_keys=True))

if __name__ == "__main__":
    verify(sys.argv[1])
