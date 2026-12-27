"""R85DG K14 replay. Observer only. No executor."""
import sys,json,time,resource,hashlib,runpy
from pathlib import Path
from collections import Counter
from statistics import median
M=runpy.run_path(str(Path(__file__).with_name('kansho_k14_recall.py')))
lib=M['base']['lib']
mix=lib['mix']
ref=sys.argv[1]=='independent'
arm=sys.argv[2]
def codebook(seq):
    # Rewrite the interpretation of a table-read instruction. Each input symbol
    # selects a data-dependent memory offset and a median/last selector.
    prev={}
    table=[(0,0)]*33
    for i,x in enumerate(seq):
        if x in prev:
            gap=i-prev[x]
            table[x]=(gap, int(gap>1 and abs(seq[prev[x]+1]-x)<abs(seq[i-1]-x)))
        prev[x]=i
    return tuple(table)
def dispatch(tab,x,seq):
    gap,mode=tab[x]
    if not gap:return seq[-1]
    i=len(seq)-gap
    if ref:
        return sorted([seq[i],x,seq[-1]])[1] if mode else seq[i]
    return int(median([seq[i],x,seq[-1]])) if mode else seq[i]
def appendMoment(M,H,x):
    k=len(H)%16
    if not k:M.append([0,0])
    M[-1][0]+=x
    M[-1][1]+=(k+1)*x
    H.append(x)
def repair(H,M):
    if len(M)!=(len(H)+15)//16:return None
    out=[]
    for j,(s,t) in enumerate(M):
        block=H[16*j:16*j+16]
        gone=[k for k,a in enumerate(block,1) if a is None]
        if len(gone)>2:return None
        for k,a in enumerate(block,1):
            if a is not None:s-=a;t-=k*a
        if len(gone)==2:
            i,k=gone
            if ref:
                sol=[u for u in range(33) if i*u+k*(s-u)==t]
                if len(sol)!=1:return None
                u=sol[0]
            else:
                u,r=divmod(k*s-t,k-i)
                if r:return None
            block[i-1],block[k-1]=u,s-u
        elif gone:block[gone[0]-1]=s
        if any(x<0 or x>32 for x in block):return None
        if [sum(block),sum(k*a for k,a in enumerate(block,1))]!=M[j]:return None
        out.extend(block)
    return bytearray(out)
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
    # Meta-rules are tuples (bin statistic, context statistic, support, shrinkage).
    # Keep or replace productions by out-of-sample loss on prior windows.
    incumbent=set(candidates)
    if arm not in ('prior','fixed'):
        pool=stats['pool']
        ops={'min':min,'max':max,'med':lambda s:int(median(s)),'size':len}
        values=jumps or [1]
        dynamic=arm in ('adapt','repair')
        if dynamic:
            dispatch_table=codebook(seq)
            if 'versions' in stats:stats['versions'].add(dispatch_table)
        def apply(op):
            if op in ops:return ops[op](values)
            if op.startswith('@'):
                table=bytes.fromhex(op[1:])
                if dynamic:
                    y=dispatch(dispatch_table,table[seq[-1]],seq)
                    if 'changed' in stats:stats['changed']+=int(y!=table[seq[-1]])
                    return y
                return table[seq[-1]]

            a,b=op[1:].split('|',1)
            x,y=ops[a](values),apply(b)
            return {'+':x+y,'-':abs(x-y),'~':(x+y)//2}[op[0]]
        def expand(code):
            w,l,n,g=code
            return (max(1,apply(w)),1+apply(l)%6,1+apply(n)%3,apply(g)%7)
        if not pool:pool.add(('med','size','min','min'))
        if len(seq)>12 and stats['tick']%4==0:
            def loss(code):
                rule=expand(code)
                return sum(abs(predict(seq[:j],rule)[0]-seq[j]) for j in range(len(seq)-9,len(seq))),code
            old=set(pool)
            learned=arm in ('mutate','restart','adapt','repair')
            if learned:
                # Compile an empirical transition primitive and infer its production sites.
                trans=[[] for _ in range(33)]
                for a,b in zip(seq,seq[1:]):trans[a].append(b)
                tab=bytes(int(median(t)) if t else i for i,t in enumerate(trans))
                prim='@'+tab.hex()
                slots={abs(b-a)%4 for a,b in zip(seq[-9:],seq[-8:]) if b!=a}
                for base in sorted(old):
                    pool.add(tuple(prim if k in slots else x for k,x in enumerate(base)))
            for base in sorted(old):
                j=(sum(seq[-5:])+loss(base)[0])%4
                for op in ops:pool.add(base[:j]+(op,)+base[j+1:])
                if arm not in ('switch','prior'):
                    # Compose previously selected generators with data-selected leaves.
                    tail=base[j] if base[j].count('|')<3 else 'med'
                    atom=sorted(ops)[(sum(values)+j)%4]
                    for sym in ('+','-','~'):
                        expr=sym+atom+'|'+tail
                        pool.add(base[:j]+(expr,)+base[j+1:])
            stats['born']+=len(pool-old)
            pool.intersection_update(sorted(pool,key=loss)[:3])
            stats['retired']+=len(old-pool)
            stats['seen'].update(pool)
        candidates.update(expand(c) for c in pool)
        stats['tick']+=1
    def score(rule):
        return sum(abs(predict(seq[:i],rule)[0]-seq[i]) for i in range(len(seq)-6,len(seq))),rule
    rule=min(candidates,key=score)
    old=min(incumbent,key=score)
    if arm in ('switch','synth','replay','mutate','restart','adapt','repair'):
        losses=stats['loss']
        a=sum(v[0] for v in losses)
        b=sum(v[1] for v in losses)
        if len(losses)<12 or a+2>=b:
            rule=old
        else:stats['switch']+=int(rule!=old)
        stats['pending']=(predict(seq,min(candidates,key=score))[0],predict(seq,old)[0])
    stats['used'].add(rule)
    stats['births']+=len(candidates-stats['prev'])
    stats['drops']+=len(stats['prev']-candidates)
    stats['prev']=candidates
    pred,s=predict(seq,rule)
    return pred,s,rule[1]+1
def replay(checkpoint, observations, windows):
    if checkpoint is None:return None
    hist,loss,tick,pool=checkpoint
    H=bytearray(hist)
    st=dict(loss=list(loss),tick=tick,pool=set(pool),pending=None,switch=0,seen=set(),born=0,retired=0,prev=set(),used=set(),births=0,drops=0)
    balance=128
    symbols=iter(observations)
    charges=[]
    for j in range(windows):
        guess,_,_=grammar(H,st)
        goal=min(64,4+4*guess)
        q=max(balance-64*(3-j),min(balance,goal))
        charges.append(q)
        balance-=q
        if q:
            last=next(symbols,None)
            if last is None:return None
            if st['pending'] is not None:
                a,b=st['pending']
                st['loss']=(st['loss']+[(abs(a-last),abs(b-last))])[-64:]
            H.append(last)
        st['pending']=None
    if next(symbols,None) is not None:return None
    return balance,charges
def genesis(observations,windows):
    H=bytearray()
    st=dict(loss=[],pending=None,switch=0,tick=0,pool=set(),seen=set(),born=0,retired=0,prev=set(),used=set(),births=0,drops=0)
    it=iter(observations)
    for t in range(windows):
        if t%4==0:balance,charges=128,[]
        guess,_,_=grammar(H,st)
        goal=min(64,4+4*guess)
        q=max(balance-64*(3-t%4),min(balance,goal))
        balance-=q
        charges.append(q)
        if q:
            last=next(it,None)
            if last is None:return None
            if st['pending'] is not None:
                a,b=st['pending']
                st['loss']=(st['loss']+[(abs(a-last),abs(b-last))])[-64:]
            H.append(last)
        st['pending']=None
    if next(it,None) is not None:return None
    return balance,charges,st
def main():
    base=lib['k']['graph'](ref)
    rows=[]
    budgets=[]
    peak=depth=active=0
    rebuild=0
    audit=[]
    meta=[]
    primitives=[]
    retained=0
    erased=0
    redundancy=0
    changes=[]
    holds=0
    saved=0
    checkpoint_bytes=0
    policy_digest=hashlib.sha256()
    repairs=0
    by=Counter()
    digest=hashlib.sha256()
    for seed in range(int(sys.argv[3]),int(sys.argv[3])+3):
        bank=M['Bank']('lag')
        z=Counter()
        # reserve or spend from identical four-window blocks; no phase input
        credit=0
        last=32
        history=bytearray()
        stats=dict(loss=[],pending=None,switch=0,tick=0,pool=set(),seen=set(),born=0,retired=0,prev=set(),used=set(),births=0,drops=0)
        moments=[]
        stats.update(versions=set(),changed=0)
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
            if j%256 in (61,126,191) and arm in ('restart','repair'):
                tic=time.process_time_ns()
                # Erase all current-block receipts, credit, cumulative and start clocks.
                spent.clear()
                credit=startClock=q=None
                del z['clock']
                if arm in ('restart','repair'):
                    # Lose the policy state and two neighbouring samples per stripe.
                    masked=list(history)
                    history=None
                    for off in range(0,len(masked),16):
                        length=min(16,len(masked)-off)
                        for i in range(min(2,length)):
                            masked[off+(j+i)%length]=None
                            erased+=1
                    assert repair([None]*3+masked[3:],moments) is None
                    history=repair(masked,moments)
                    assert history is not None
                    redundancy=max(redundancy,4*len(moments))
                    stats=snapshot=None
                    retained=max(retained,len(history))
                    assert genesis([],j) is None
                    restored=genesis(bytes(history),j)
                    assert restored is not None
                    credit,spent,stats=restored
                else:
                    assert replay(None,history[offset:],j%4) is None
                    restored=replay(snapshot,history[offset:],j%4)
                    assert restored is not None
                    credit,spent=restored
                holds+=1
                startClock=128*(j//4)
                z['clock']=startClock+128-credit
                # External audit rows are unavailable to replay.
                assert spent==[r[2] for r in rows[-(j%4):]]
                saved+=credit
                repairs+=1
                rebuild+=time.process_time_ns()-tic
            if j%4==0:
                if arm=='replay':
                    offset=len(history)
                    snapshot=(list(history[-64:]),list(stats['loss']),stats['tick'],sorted(stats['pool']))
                    checkpoint_bytes=max(checkpoint_bytes,len(json.dumps(snapshot).encode()))
                startClock=z['clock']
                spent=[]
                target=128

                budgets.append(target)
                credit=target
            left=3-j%4
            guess,support,n=(evolve if arm=='generated' else grammar)(history,stats)
            want=target//4 if arm=='fixed' else min(64,4+4*guess)
            depth=max(depth,max(0,n-1))
            active+=int(support>=2 and n>1)
            if ref:
                legal=[v for v in range(65) if 0<=credit-v<=64*left]
                q=min(legal,key=lambda x:abs(want-x))
            else:q=min(credit,max(credit-64*left,min(64,want)))
            policy_digest.update(bytes([q]))
            spent.append(q)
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
                if stats['pending'] is not None:
                    a,b=stats['pending']
                    stats['loss']=(stats['loss']+[(abs(a-last),abs(b-last))])[-64:]
                appendMoment(moments,history,last)
            stats['pending']=None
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
        levels=[max(op.count('|') for op in prod) for prod in stats['seen']]
        meta.append([len(stats['seen']),stats['born'],stats['retired'],stats['switch'],sum(d>0 for d in levels),max(levels or [0])])
        primitives.append(len({op for prod in stats['seen'] for op in prod if op.startswith('@')}))
        changes.append([len(stats.get('versions',())),stats.get('changed',0)])
        audit.append([len(stats['used']),stats['births'],stats['drops']])
    assert sum(budgets)==sum(r[2] for r in rows)
    assert sum(budgets)==98304
    if arm not in ('prior','fixed'):assert all(u>3 and b>d>0 for u,b,d,t,composed,deep in meta)
    Path(arm+'.json').write_text(json.dumps(rows))
    print(json.dumps(dict(erased=erased,redundancy=redundancy,changes=changes,retained=retained,primitives=primitives,checkpoint_bytes=checkpoint_bytes,schedule=policy_digest.hexdigest(),meta=meta,holds=holds,recovered_credit=saved,grammar=audit,arm=arm,peak=peak,depth=depth,active=active,rebuild_ns=rebuild,repairs=repairs,range=[min(budgets),max(budgets)],summary=[sum(x[i] for x in rows) for i in range(2,9)],phase=by,sha=digest.hexdigest(),rss=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,energy=None,packed=188,learn_ns=sum(x[11] for x in rows),rules=sum(x[10] for x in rows if x[1]==1023),switches=sum(x[9] for x in rows if x[1]==1023)),sort_keys=True))
main()
