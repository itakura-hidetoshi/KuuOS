"""Replay old probes only. No claim of minimal depth."""
import sys,csv,json
from pathlib import Path
from functools import lru_cache
d=Path(sys.argv[2])
src=(d/'r85cx_37.py').read_text().split('left=')[0]
env={'__file__':str(d/'r85cx_37.py')}
exec(src,env)
move,exact,reach=[env[k] for k in ('move','exact','reach')]
@lru_cache(None)
def out(s): return exact(s)
def obs(x,w):
    for b in w:x=move(x,b,out(x))
    return out(x)
words=[]
def checkrow(a,b,w):
    x,y=reach(a),reach(b)
    return obs(x,w)!=obs(y,w) and all(obs(x,q)==obs(y,q) for q in words)
for row in csv.DictReader(open(sys.argv[3])):
    a,b,w=[row[k] for k in ('left','right','query')]
    assert len(words)==int(row['depth']) and checkrow(a,b,w)
    words.append(w)
print('BASE',len(words),flush=True)
while a and b:
    ok=False
    for t in '01':
        if checkrow(a[:-1],b[:-1],t+w):
            a,b,w=a[:-1],b[:-1],t+w
            words.append(w)
            print('ROW',len(words)-1,a,b,w,flush=True)
            ok=True
            break
    if not ok:break
print('STOP',len(words),len(words)*(len(words)-1)//2)
