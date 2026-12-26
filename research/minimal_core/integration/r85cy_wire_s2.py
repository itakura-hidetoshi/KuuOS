"""Selected word stream. Synthetic emitter, actual pipe, sequence-gap rejection."""
import os,json,itertools,sys
from pathlib import Path
def check(c):
    if not c:raise ValueError('mismatch')
base=Path('formal/Kuu/F112/PolygonNativeF55P94DK5ThirteenCellNonabelianPasting.lean')
s=' '.join(base.read_text().split())
check('| .squareExchange _ => nativeK5ThirteenExchangeLetter' in s)
b='(nativeK5ThirteenInverseFrame * T.historyWord * nativeK5ThirteenInverseFrame⁻¹)'
check('(nativeK5ThirteenPastingLeftThenRight T).historyWord = T.historyWord * '+b in s)
check('(nativeK5ThirteenPastingRightThenLeft T).historyWord = '+b+' * T.historyWord' in s)
words=['ABAb','BAbA']
def wire(w,drop=None):
    r,t=os.pipe()
    try:
        msg=bytes(v for i,c in enumerate(w) if i!=drop for v in (i,ord(c)))
        check(os.write(t,msg)==len(msg))
        os.close(t)
        t=-1
        packet=os.read(r,512)
        if len(packet)!=2*len(w) or packet[::2]!=bytes(range(len(w))):return None
        return packet[1::2].decode()
    finally:
        os.close(r)
        if t!=-1:os.close(t)
def run(pair,w):
    state=0
    for c in w:
        p=pair[int(c.upper()=='B')]
        state=p.index(state) if c.islower() else p[state]
    return state
def probes(n):
    for pair in itertools.product(itertools.permutations(range(n)),repeat=2):
        if run(pair,words[0])!=run(pair,words[1]):yield pair
counts=[len(list(probes(n))) for n in (1,2,3)]
check(counts[:2]==[0,0] and counts[2]>0)
pair=((1,0,2),(0,2,1))
check(pair in probes(3))
# Independently select a replacement from observed calibration events.
def calibrate():
    sample=list(map(wire,words))
    for p in probes(3):
        if p==pair:continue
        states=[run(p,w) for w in sample]
        if states[0]!=states[1]:return p,states[0]
    raise ValueError()
ok=lost=repaired=0
for j,w in enumerate(words):
    for i in range(5):
        for c in 'ABab':
            v=w[:i]+c+c.swapcase()+w[i:]
            check((run(pair,wire(v))==1)==(j==0))
            ok+=1
            for k in range(len(v)):
                check(wire(v,k) is None)
                lost+=1
                p,label=calibrate()
                check((run(p,wire(v))==label)==(j==0))
                repaired+=1
print(json.dumps(dict(probes=counts,clean=ok,lost=lost,repaired=repaired)))
