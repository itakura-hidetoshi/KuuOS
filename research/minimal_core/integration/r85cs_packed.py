"""Run beside r85cs_trial.py. Independent comparison of storage layouts."""
from pathlib import Path
import sys
sys.argv=['r85cs_trial.py',sys.argv[1]]
source=Path(__file__).with_name('r85cs_trial.py').read_text()
exec(source[:source.index('codes=set()')])
import statistics
# Compare emitted event sequences to the finite Lean replay input.
audit=True
compactMode=False
codes=set()
traces=set()
rows=[]
loop('ideal')
loop('auto','learn')
from ast import literal_eval
literal=Path(__file__).with_name('R85CS_r3.lean').read_text().split('def samples :')[1].split(':=')[1].split('theorem sampled')[0].strip()
check(sorted(traces)==[tuple(a) for a in literal_eval(literal.replace('none','-1').replace('some ',''))])
audit=False
compactMode=True
loop('ideal')
start=time.process_time_ns()
buf=bytearray(5544)
def cell(i):
    pos,off=divmod(14*i,8)
    return (int.from_bytes(buf[pos:pos+3],'little')>>off)&16383
for i,(a,c) in enumerate(cells):
    pos,off=divmod(14*i,8)
    value=((a<<7)|c)<<off
    for j in range(3):
        if pos+j<len(buf):buf[pos+j]|=(value>>(8*j))&255
    check(cell(i)==128*a+c)
init=time.process_time_ns()-start
def pack(w):
    s=sum(w)//128
    x,_,z=w
    key=128*(x//s)+(z//s)
    lo,hi=0,3168
    while lo<hi:
        mid=(lo+hi)//2
        if cell(mid)<key:lo=mid+1
        else:hi=mid
    check(lo<3168 and cell(lo)==key)
    return 327680*lo+65536*(s==512)+s*(x%s)+z%s
def unpack(k):
    i,r=divmod(k,327680)
    s=256 if r<65536 else 512
    a,c=divmod(r-65536*(s==512),s)
    x,z=divmod(cell(i),128)
    x=x*s+a
    z=z*s+c
    return x,128*s-x-z,z
del cells,index
for i in range(3168):
    for j in (0,65535,65536,327679):
        k=i*327680+j
        check(pack(unpack(k))==k)
cost={'joint':[],'learn':[]}
for i in range(4):
    for arm in (list(cost) if i%2==0 else list(reversed(cost))):
        t0=time.process_time_ns()
        r=loop('auto',arm)
        cost[arm].append(time.process_time_ns()-t0)
        check(r['trace']=='530bf53f8702077bc6ceb3c6e4719c13bea8562bc83f14ffaf8f3206754debde')
print(json.dumps(dict(tableBytes=len(buf),sha256=hashlib.sha256(buf).hexdigest(),packTableNs=init,
    cost=cost,median={k:statistics.median(v) for k,v in cost.items()})))
