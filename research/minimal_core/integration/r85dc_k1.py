"""R85DC K14 replay. Observer only. No executor."""
import sys,json,time,resource,hashlib,runpy
from pathlib import Path
from collections import Counter
from statistics import median
M=runpy.run_path(str(Path(__file__).with_name('kansho_k14_recall.py')))
lib=M['base']['lib']
mix=lib['mix']
ref=sys.argv[1]=='independent'
arm=sys.argv[2]
def clock():
    return time.process_time_ns(),time.monotonic_ns()
def evolve(H,stats):
    # Every suffix with two past outcomes qualifies, including the empty word.
    # The longest qualifying context is used; no externally supplied list of rules.
    chosen=[]
    for size in range(len(H)+1):
        u=tuple(H[-size:]) if size else ()
        if ref:
            outcomes=[H[i] for i in range(size,len(H)) if tuple(H[i-size:i])==u]
        else:
            outcomes=stats.get(u,[])
        if len(outcomes)<2:break
        chosen=outcomes
    return (sum(chosen)//len(chosen) if chosen else 8),len(chosen),len(u)
def archive(H,stats,label):
    for i in range(len(H),-1,-1):
        u=tuple(H[i:])
        stats.setdefault(u,[]).append(label)
    H.append(label)
def main():
    base=lib['k']['graph'](ref)
    rows=[]
    budgets=[]
    peak=depth=active=0
    rebuild=0
    control=json.loads(Path('schedule.json').read_text()) if arm=='matched' else []
    repairs=0
    by=Counter()
    digest=hashlib.sha256()
    for seed in range(9271,9283):
        bank=M['Bank']('lag')
        z=Counter()
        # reserve or spend from identical four-window blocks; no phase input
        credit=0
        last=32
        history=[]
        stats={}
        for j in range(256):
            p=('return','grid','irregular','tree','chords','return','branch','return')[j//32]
            g=M['base']['old']['new_graph'](base,seed,p) if p in ('chords','branch','return') else lib['skeleton'](base,seed,p)
            groups=lib['world'](g,seed+911000,j,p,ref)
            assert groups
            data=[]
            for i in range(64):
                h=mix(seed+317,i,j*97)
                a=groups[h%len(groups)]
                u=(h>>4)%len(a)
                x,y=a[u],a[(u+1+(h>>12)%(len(a)-1))%len(a)]
                data.append((x,y,x^y))
            if j in (60,124,188) and arm in ('cold','lost','cache'):
                tic=time.process_time_ns()
                stats={}
                if arm=='cache':
                    old=history
                    history=[]
                    for label in old:archive(history,stats,label)
                else:
                    history=[]
                    last=32
                    if arm=='cold':
                        bank=M['Bank']('lag')
                        z=Counter()
                repairs+=1
                rebuild+=time.process_time_ns()-tic
            if j%4==0:
                target=128 if arm=='fixed' else 64+min(128,4*last)
                if arm=='matched':target=control[len(budgets)]
                budgets.append(target)
                credit=target
            left=3-j%4
            guess,support,n=evolve(history,stats)
            want=target//4 if arm in ('fixed','matched') else min(64,4+4*guess)
            depth=max(depth,max(0,n-1))
            active+=int(support>=2 and n>1)
            if ref:
                legal=[v for v in range(65) if 0<=credit-v<=64*left]
                q=min(legal,key=lambda x:abs(want-x))
            else:q=min(credit,max(credit-64*left,min(64,want)))
            credit-=q
            assert 0<=q<=64 and 0<=credit<=64*left
            start=clock()
            # count pre-update hits; reserve labels of skipped queries for audit only
            hitCount=miss=update=0
            log=[]
            for i in range(q):
                x,y,diff=data[i]
                hit={k for k in bank.words if (k in x)!=(k in y)} if ref else diff.intersection(bank.words)
                hitCount+=bool(hit)
                miss+=bool(diff) and not hit
                log.append(bool(hit))
                tic=time.process_time_ns()
                bank.learn(diff,hit,z['clock'],z,ref)
                update+=time.process_time_ns()-tic
                z['clock']+=1
            end=clock()
            if q:
                last=32*miss//q
                # Adaptive finite alphabet of observed integer miss rates.
                archive(history,stats,last)
                peak=max(peak,len(stats))
            packed=bank.pack()
            assert len(packed)==188
            bank.load(packed)
            assert packed==bank.pack()
            digest.update(bytes(log)+packed)
            n=sum(bool(d) for _,_,d in data)
            lost=sum(bool(d) for _,_,d in data[q:])
            assert hitCount+miss+lost==n
            by[p]+=hitCount
            rows.append([seed,j,q,n,hitCount,miss,lost,end[0]-start[0],end[1]-start[1],z['switches'],z['rules'],update])
    if arm=='generated':assert active>0
    assert sum(budgets)==sum(r[2] for r in rows)
    if arm=='generated':Path('schedule.json').write_text(json.dumps(budgets))
    if arm=='matched':assert budgets==control
    Path(arm+'.json').write_text(json.dumps(rows))
    print(json.dumps(dict(arm=arm,peak=peak,depth=depth,active=active,rebuild_ns=rebuild,repairs=repairs,range=[min(budgets),max(budgets)],summary=[sum(x[i] for x in rows) for i in range(2,9)],phase=by,sha=digest.hexdigest(),rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,energy=None,packed=188,learn_ns=sum(x[11] for x in rows),rules=sum(x[10] for x in rows if x[1]==255),switches=sum(x[9] for x in rows if x[1]==255)),sort_keys=True))
main()
