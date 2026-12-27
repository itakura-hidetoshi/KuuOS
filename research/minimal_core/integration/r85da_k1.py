"""R85DA K14 replay. Observer only. No executor."""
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
def main():
    base=lib['k']['graph'](ref)
    rows=[]
    by=Counter()
    digest=hashlib.sha256()
    for seed in (9271,9272,9273):
        bank=M['Bank']('lag')
        z=Counter()
        # reserve or spend from identical four-window blocks; no phase input
        credit=0
        last=32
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
            if j%4==0:credit=128
            lower=max(0,credit-64*(3-j%4))
            want=32 if arm=='fixed' else (48 if last>=16 else 16)
            q=64 if arm=='full' else min(credit,max(lower,want))
            if arm!='full':
                credit-=q
                assert credit>=0 and (j%4!=3 or credit==0)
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
            if q:last=32*miss//q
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
    Path(arm+'.json').write_text(json.dumps(rows))
    print(json.dumps(dict(arm=arm,summary=[sum(x[i] for x in rows) for i in range(2,9)],phase=by,sha=digest.hexdigest(),rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,energy=None,packed=188,learn_ns=sum(x[11] for x in rows),rules=sum(x[10] for x in rows if x[1]==255),switches=sum(x[9] for x in rows if x[1]==255)),sort_keys=True))
main()
