"""Check a no-regression migration, not just its final resident size."""
from protect_v16 import *
from functools import lru_cache

def plan(temporary=False):
    r=get('protect16')
    seed=set(r['seed'])
    rows=support([x|(y<<363) for x,y in zip(a,b)])
    rows+=[int(v,16)&((1<<111)-1) for _,_,v in get('horizon15')['held'] if int(v,16)&((1<<111)-1)]
    required=mask(range(len(rows)))
    cover=[mask(j for j,x in enumerate(rows) if x>>i&1) for i in range(len(q))]
    words=get('bank12')['Q']
    def suffix(w):
        s=set()
        while w not in words:
            s.add(w)
            w=w[1:]
        return s
    pool=list(map(suffix,q))
    def paid(S):return set().union(*(pool[i] for i in S))
    def seen(S):return union(cover[i] for i in S)
    origin=paid(seed)
    assert len(origin)==180 and all(seen(seed-{i})!=seen(seed) for i in seed)
    trials=[]
    for goal in r['replace']['frontier']+r['locked']['frontier']:
        target=set(goal['ids'])
        final=paid(target)
        keep=origin&final
        slots=len(target)
        # Discover a temporary output among resident suffixes. Require the
        # first deletion to preserve even the newly obtained judgments.
        bridges=[]
        if temporary:
            for j in sorted(set(range(len(q)))-target-seed):
                whole=seed|{j}
                if paid(whole)!=origin:continue
                for i in sorted(seed-target):
                    if seen(whole-{i})==seen(whole):
                        freed=len(origin-(paid(whole-{i})|keep))
                        if freed:bridges.append((-freed,-seen(whole).bit_count(),j,i))
        temp={min(bridges)[2]} if bridges else set()
        assert paid(seed|temp)==origin and len(seed|temp)<=slots
        @lru_cache(None)
        def search(state,cap):
            S=set(bits(state))
            if S==target:return ()
            old=seen(S)
            for i in sorted(S-target):
                if seen(S-{i})==old:
                    path=search(state^(1<<i),cap)
                    if path is not None:return (('drop',i),)+path
            if len(S)==slots:return None
            for i in sorted(target-S):
                if len(paid(S|{i})|keep)<=cap:
                    path=search(state|(1<<i),cap)
                    if path is not None:return (('add',i),)+path
            return None
        for cap in range(max(180,len(final)),len(origin|final)+1):
            path=search(mask(seed|temp),cap)
            if path is not None:break
        else:raise AssertionError('cannot migrate')
        if temp:path=(('add',min(temp)),)+path
        S=seed.copy()
        active=origin.copy()
        schedule=[]
        reloaded=[]
        for op,i in path:
            old=seen(S)
            if op=='drop':S.remove(i)
            else:S.add(i)
            new=paid(S)|keep
            add=sorted(new-active,key=lambda v:(len(v),v))
            for w in add:
                assert w[1:] in active or w[1:] in words
                active.add(w)
                reloaded.append(w)
            assert len(active)<=cap and len(S)<=slots
            active=new
            assert seen(S)&old==old
            schedule.append([op,i,add,len(new),len(S),seen(S).bit_count()])
        assert len(reloaded)==goal['reload'] and set(reloaded)==final-origin
        assert S==target and active==final and seen(S)==required
        stop=max(j for j,u in enumerate(schedule,1) if u[2])
        trials.append(dict(nodes=len(final),slots=slots,peak=cap,reload=len(reloaded),last_reload=stop,
            first_complete=next(j for j,u in enumerate(schedule,1) if u[-1]==len(rows)),path=schedule))
        print('MOVE',len(final),slots,cap,len(reloaded),stop,len(schedule))
    save('temporary16' if temporary else 'switch16',trials)
if __name__=='__main__':
    plan()
    plan(True)
