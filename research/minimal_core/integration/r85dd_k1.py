"""R85DD K14 replay. Observer only. No executor."""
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
    chosen=[]
    for size in range(len(H)+1):
        u=H[len(H)-size:]
        if ref:
            outcomes=[H[i] for i in range(size,len(H)) if H[i-size:i]==u]
        elif size==0:outcomes=H
        else:
            outcomes=[]
            i=H.find(u)
            while 0<=i<len(H)-size:
                outcomes.append(H[i+size])
                i=H.find(u,i+1)
        if len(outcomes)<2:break
        chosen=outcomes
    return (sum(chosen)//len(chosen) if chosen else 8),len(chosen),size
def grammar(H,stats):
    # Generate bin widths, suffix lengths, support and weights from past innovations.
    if len(H)<9:return evolve(H,stats)
    seq=list(H[-64:])
    jumps=sorted(set(abs(a-b) for a,b in zip(seq,seq[1:]) if a!=b))
    gap=int(median(jumps)) if jumps else 1
    def predict(s,rule):
        width,length,need,weight=rule
        code=[x//width for x in s]
        tail=code[-length:]
        if ref: ix=[i for i in range(length,len(s)) if code[i-length:i]==tail]
        else: ix=[i+length for i in range(len(s)-length) if code[i:i+length]==tail]
        if len(ix)<need:return s[-1],0
        return (sum(s[i] for i in ix)+weight*s[-1])//(len(ix)+weight),len(ix)
    candidates={(1,1,1,0)}
    for w in {1,gap,1+max(jumps or [0])}:
        for length in {1,1+len(jumps)%5}:
            candidates.add((w,length,1+gap%3,len(jumps)//2))
    def score(rule):
        return sum(abs(predict(seq[:i],rule)[0]-seq[i]) for i in range(len(seq)-6,len(seq))),rule
    rule=min(candidates,key=score)
    stats['used'].add(rule)
    stats['births']+=len(candidates-stats['prev'])
    stats['drops']+=len(stats['prev']-candidates)
    stats['prev']=candidates
    pred,s=predict(seq,rule)
    return pred,s,rule[1]+1
def main():
    base=lib['k']['graph'](ref)
    rows=[]
    budgets=[]
    peak=depth=active=0
    rebuild=0
    audit=[]
    repairs=0
    by=Counter()
    digest=hashlib.sha256()
    for seed in range(9271,9274):
        bank=M['Bank']('lag')
        z=Counter()
        # reserve or spend from identical four-window blocks; no phase input
        credit=0
        last=32
        history=bytearray()
        stats=dict(prev=set(),used=set(),births=0,drops=0)
        for j in range(1024):
            p=('return','grid','irregular','tree','chords','return','branch','return')[(j//32)%8]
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
            if j%256 in (60,124,188) and arm in ('cold','select','rebuild'):
                tic=time.process_time_ns()
                assert credit==0
                stats['prev']=set()
                history=history[-16:] if arm=='select' else bytearray()
                target=None
                last=32
                if arm=='cold':
                    bank=M['Bank']('lag')
                    z=Counter()
                repairs+=1
                rebuild+=time.process_time_ns()-tic
            if j%4==0:
                target=128 if arm=='fixed' else 64+min(128,4*last)

                budgets.append(target)
                credit=target
            left=3-j%4
            guess,support,n=(evolve if arm=='generated' else grammar)(history,stats)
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
                history.append(last)
                peak=max(peak,len(history))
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
        audit.append([len(stats['used']),stats['births'],stats['drops']])
    assert sum(budgets)==sum(r[2] for r in rows)
    if arm!='generated':assert all(u>1 and b>d>0 for u,b,d in audit)
    Path(arm+'.json').write_text(json.dumps(rows))
    print(json.dumps(dict(grammar=audit,arm=arm,peak=peak,depth=depth,active=active,rebuild_ns=rebuild,repairs=repairs,range=[min(budgets),max(budgets)],summary=[sum(x[i] for x in rows) for i in range(2,9)],phase=by,sha=digest.hexdigest(),rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,energy=None,packed=188,learn_ns=sum(x[11] for x in rows),rules=sum(x[10] for x in rows if x[1]==1023),switches=sum(x[9] for x in rows if x[1]==1023)),sort_keys=True))
main()
