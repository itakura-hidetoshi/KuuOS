"""Online local gates. The environment only supplies signals and later feedback."""
from collections import deque
from hashlib import shake_256,sha256
import json

arms='local frozen lag1 lag4 lag8 central cut own swap replay sham'.split()

class Site:
    def __init__(self):
        self.window=deque(maxlen=8)
        self.history=deque([0]*8,maxlen=8)
    def score(self):
        return sum(self.window)
    def learn(self,ports,y):
        self.window.append(int(ports[0]==y)-int(ports[1]==y))

def gate(s):
    return -1 if s>0 else 1 if s<0 else 0

def run(env):
    totals={a:[[0]*6 for _ in range(6)] for a in arms}
    hashes={a:sha256() for a in arms}
    for seed in range(256):
        raw=shake_256(f'R85V-v1-{seed}'.encode()).digest(384)
        clean=[Site() for _ in range(4)]
        crossed=[Site() for _ in range(4)]
        prev={a:[0]*4 for a in arms}
        traces={a:bytearray() for a in arms}
        for tick in range(48):
            r=raw[8*tick:8*tick+8]
            x=[v%2 for v in r[:4]]
            if env=='common':x=[x[0]]*4
            source=[i if env=='null' else (i+1)%4 if tick>=24 and
                    (env=='switch' or env=='split' and i%2==0) else (i-1)%4 for i in range(4)]
            central=gate(sum(s.score() for s in clean))
            if tick==24:frozen=[gate(s.score()) for s in clean]
            pending=[]
            for i,s in enumerate(clean):
                recorded=(x[i-1],x[(i+1)%4])
                disturbed=32<=tick<40
                wire=recorded[::-1] if disturbed else recorded
                sham=wire[::-1] if disturbed else wire
                local=gate(s.score())
                gates=[local,local if tick<24 else frozen[i],s.history[-1],s.history[-4],
                       s.history[-8],central,0,0,gate(crossed[i].score()),local,local]
                s.history.append(local)
                pred=[]
                for a,g in zip(arms,gates):
                    ports=wire if a=='swap' else sham if a=='sham' else recorded
                    p=1+2*x[i] if a=='own' else 2 if not g else 1+2*ports[int(g>0)]
                    pred.append(p)
                    traces[a].extend((g+1,p))
                pending.append((recorded,wire,gates,pred))
            for i,(recorded,wire,gates,pred) in enumerate(pending):
                y=x[source[i]]^int(r[i+4]%4==0)
                clean[i].learn(recorded,y)
                crossed[i].learn(wire,y)
                for a,g,p in zip(arms,gates,pred):
                    row=totals[a][tick//8]
                    row[0]+=(p-4*y)**2
                    row[g+2]+=1
                    row[4]+=g!=prev[a][i]
                    row[5]+=p!=pred[0]
                    prev[a][i]=g
        if any(a.window!=b.window for a,b in zip(clean,crossed)):raise ValueError('recovery')
        if not traces['local']==traces['replay']==traces['sham']:raise ValueError('controls')
        for a in arms:hashes[a].update(sha256(traces[a]).digest())
    return {a:[totals[a],hashes[a].hexdigest()] for a in arms}

if __name__=='__main__':
    print(json.dumps({e:run(e) for e in ['stable','switch','split','common','null']},sort_keys=True))
