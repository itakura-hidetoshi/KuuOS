"""Exploratory check after R85BA primary outputs. Run beside both BA engines."""
import json,itertools,sys,hashlib
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85ba_candidate as A
import r85ba_reference as B

def enumerate_four(m):
    hist=hashlib.sha256()
    mismatch=different=n=0
    for t,need,pref,fail in itertools.product(range(4),itertools.product((False,True),repeat=4),
                                               itertools.product((-1,1),repeat=4),range(-1,4)):
        g,msg=m.assign('L',t,need,pref,fail)
        r,_=m.second(t,msg,g,fail)
        central,_=m.assign('M',t,need,pref,fail)
        n+=1
        mismatch+=r.count(4)!=central.count(4)
        different+=any((x==4)!=(y==4) for x,y in zip(r,central))
        hist.update(str((t,need,pref,fail,r,central)).encode())
    return dict(n=n,cardinality_gap=mismatch,served_set_diff=different,digest=hist.hexdigest())
a=enumerate_four(A)
if a!=enumerate_four(B):raise ValueError('algorithm mismatch')
print(json.dumps(a,sort_keys=True))
