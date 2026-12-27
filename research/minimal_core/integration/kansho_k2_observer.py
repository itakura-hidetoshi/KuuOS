"""Situated observation. Synthetic conditional evidence, not authority."""
from pathlib import Path
from collections import Counter
from itertools import product
import json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k2.py")))
check,mix,gate=k['check'],k['mix'],k['gate']

# Row = (root, observer version, time, local reader mode, reading).
# Return evidence with witnesses. No persistent 'known' flag.
def arise(rows,root,version,now,mode,ref):
    if ref:
        support=[r for r in rows if r[0]==root and r[1]==version and now-512<r[2]<=now]
        if not support:return 'missing',()
        a=support[0]
        differing=[r for r in support if r[3:]!=a[3:]]
        reasons=(len({r[3] for r in support})>1,len({r[4] for r in support})>1)
        if any(reasons):return ('both' if all(reasons) else 'reader' if reasons[0] else 'claim'),tuple(support)
        return ('held' if mode!=a[3] else 'known'),tuple(support)
    a=b=c=None
    for r in rows:
        if r[:2]!=(root,version) or not 0<=now-r[2]<512:continue
        if a is None:a=r
        if r[3]!=a[3] and b is None:b=r
        if r[4]!=a[4] and c is None:c=r
    if a is None:return 'missing',()
    evidence=tuple(dict.fromkeys(t for t in (a,b,c) if t is not None))
    return ('both' if b and c else 'reader' if b else 'claim' if c else
            'held' if a[3]!=mode else 'known'),evidence

def test(ref):
    count=Counter()
    rows=[(1,2,t,t//2,t%2) for t in range(4)]
    for mask,root,version,now,m in product(range(16),[0,1],[1,2],[3,512,513,514,515],[0,1]):
        xs=[r for i,r in enumerate(rows) if mask>>i&1]
        state,ev=arise(xs,root,version,now,m,ref)
        count[state]+=1
        check(state==arise(xs,root,version,now,m,not ref)[0])
        check(all(r in xs and r[:2]==(root,version) and now-r[2]<512 for r in ev))
        check(ref or len(ev)<=3)
    # Same root and bit, incompatible readers, then loss and re-entry.
    def s(xs,v):return arise(xs,1,v,3,0,ref)[0]
    check([s([rows[0]],2),s(rows[::2],2),s(rows,3),s([rows[0]],2)]==
          ['known','reader','missing','known'])
    return count

def run(seed,arm,adj,ref):
    w=[(1,1,1)]*32; skips=[0]*32; rows=[[] for _ in w]
    pos=seed%32; stats=[Counter(),Counter()]
    for t in range(4096):
        phase=t//2048; s=stats[phase]
        pos=adj[pos][mix(seed,11,t)%len(adj[pos])][0]
        y=mix(seed,12,t)%100 < (80 if ((pos%2)^phase) else 20)
        grant=mix(seed,13,t)%10!=0; veto=mix(seed,14,t)%16==0
        live=t//32; issued=live-(mix(seed,15,t)%16==0)
        permitProbe=mix(seed,16,t)%4!=0
        wt=w[pos]; p,_=k['predict'](wt)
        want=k['decide']('active',wt,skips[pos])
        valid=gate(True,grant,veto,issued,live)
        # Reader mode changes with the local belief. No target label or phase as input.
        mode=int(p>=.5); epoch=t//1024
        status,ev=arise(rows[pos],pos,epoch,t,mode,ref)
        s[status]+=1
        # Separate reobservation from execution. Conflicting readings are
        # disagreements across times, not structural filling obstructions.
        need=(status!='known' if arm=='joint' else status in ('missing','claim','both'))
        probe=need and valid and want and permitProbe
        signal=(y != (mix(seed,17,t)%10==0)) if probe else None
        # Only the independent policy can act. No grant from the report.
        act=bool(want and valid and signal is not False)
        check(not act or (issued==live and grant and not veto))
        check(not probe or permitProbe and valid)
        if status=='known':check(ev and all(r[3:]==(mode,ev[0][4]) for r in ev))
        s.update(dict(n=1,actions=int(act),wrong=int(act and not y),right=int(act and y),
                      abstentions=int(not act),miss=int(not act and y),probes=int(probe),
                      brierMicro=round(1000000*(p-y)**2)))
        if act:rows[pos].append((pos,epoch,t,mode,y))
        w[pos]=k['normalize'](k['update'](wt,y if act else signal))
        skips[pos]=0 if want else skips[pos]+1
    return stats

def main(ref):
    adj=k['graph'](ref)
    trials={arm:[run(seed,arm,adj,ref) for seed in range(16)] for arm in ['claim','joint']}
    return dict(test=test(ref),aggregate={arm:sum((s for pair in tr for s in pair),Counter())
        for arm,tr in trials.items()},trials=trials)
if __name__=='__main__':
    print(json.dumps(main(sys.argv[1]=='reference'),sort_keys=True,separators=(',',':')))
