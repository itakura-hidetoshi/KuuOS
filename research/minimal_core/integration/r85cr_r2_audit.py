"""R85CR supplementary event-level audit of the pinned trial."""
from pathlib import Path
import sys
src=Path(__file__).with_name('r85cr_r1_candidate.py').read_text().split('from itertools import combinations\nQ=')[0]
def patch(key,rep):
    global src
    if src.count(key)!=1:raise ValueError(key)
    src=src.replace(key,rep)
patch('        lastWrite=1032','''        tickets=set()
        def write(k,j):
            nonlocal lastWrite
            check(0<=k<1024 and 0<=stamps[k]<8 and 0<=j<8)
            i=64*k+8*stamps[k]+j
            check(i not in tickets)
            tickets.add(i)
            z['writes']+=1
            z['peakTickets']=max(z['peakTickets'],len(tickets))
            if t>=1032:lastWrite=t
        lastWrite=1032''')
patch('                slots[i]=None','                write(k,7)\n                slots[i]=None')
patch('                    slots[b]=None','                    write(k,2*j-1)\n                    slots[b]=None')
patch('                slots[i]=p','                write(k,2*j)\n                slots[i]=p')
patch('                if before!=tuple(slots):lastWrite=t',"                check(t-lastWrite<32)")
patch('            before=tuple(slots)', '''            before=tuple(slots)
            if t>=1032:
                check(not cut and epoch==7)''')
from itertools import combinations
exec(compile(src,'instrumented','exec'))
loop('ideal')
for arm in ('base','joint'):
    r=loop('auto',arm)
    print(arm,{k:r[k] for k in ('done','writes','peakTickets','gap','trace')})
# Exhaustive classifier of three-seat freezes. If all common bindings are
# forgotten after reboot, two conflicting successor names can be authorized.
for lost in range(6):
    conflicts=holds=0
    for A,B in product(list(combinations(range(5),3)),repeat=2):
        for missing in combinations(range(5),lost):
            conflicts+=not ((set(A)&set(B))-set(missing))
            holds+=bool(set(B)&set(missing))
    print('lost',lost,'unsafe_if_forgotten',conflicts,'held_if_offline',holds)
