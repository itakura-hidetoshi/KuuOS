"""R49. Replay order only. Read outcomes in the experiment are injected.
Run beside both R48B ZIPs. Costs are unit observations, never CPU seconds.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
from collections import Counter,defaultdict
from fractions import Fraction
import hashlib,json,zipfile,os,tempfile,itertools,time,sys
from pathlib import Path
PINS={'16973701232':'5989a49d3d86a0b8f25ebd77da0e6435905ba95d3a0609ba38b9f92ec660d09f',
      '16973266658':'2a04d354c4ff4c7d361341874ecbd1fe60e9f353c1f1ea15287fcf8d4b1ed3c4'}
def check(b,s):
    if not b: raise ValueError(s)
def sha(b):return hashlib.sha256(b).hexdigest()
def schedule(z,row):
    check(row['r48b']['read_status']==row['r48b']['contents']=='HOLD','scope')
    raw=z.read('lineage-'+row['mode']+'.json')
    check(sha(raw)==row['lineage_sha256'],'digest')
    d=json.loads(raw)
    known=set(d['terminal'])|{f[2] for group in ['origin','fresh'] for f in row[group]['files']}
    live={};seq=Counter();events=[];slots=[]
    for t,p,op,k in d['events']:
        if op=='remove':del live[k]
        elif op=='mkdir':live[k]=None
        elif op in ('create','exclusive'):
            if k not in live:
                seq[k]+=1
                live[k]=p
            else:check(op=='create' and live[k]==p,'reuse')
        else:
            check(op=='open' and k in live,'open')
            if live[k] not in (None,p) and d['domain'][k] not in known:
                events.append([k,p,t]);slots.append((k,seq[k]))
    check(events==row['r48b']['events'] and len(events)==55 and len(set(slots))==13,'identity')
    check(all(seq[k]==1 for k,n in slots),'unique')
    return slots

def decide(slots,observed,target):
    groups=defaultdict(list)
    for i,s in enumerate(slots):
        groups[i if target=='all' else s].append(observed.get(i))
    if any(all(v is False for v in g) for g in groups.values()):return 'REFUTED'
    if groups and all(any(v is True for v in g) for g in groups.values()):return 'PASS'
    return 'HOLD'

def stream(slots,bits,target,limit=55):
    seen=set();obs={}
    for i,s in enumerate(slots):
        if len(obs)>=limit:break
        if target=='slots' and s in seen:continue
        obs[i]=bits[i]
        if bits[i] is True:seen.add(s)
        if target=='all' and bits[i] is False:break
    return obs

def test(slots):
    n=len(slots);pos=[True]*n
    check(decide(slots,{},'slots')==decide(slots,{},'all')=='HOLD','missing')
    picked=stream(slots,pos,'slots')
    check(len(picked)==13 and decide(slots,picked,'slots')=='PASS' and decide(slots,picked,'all')=='HOLD','separate')
    check(decide(slots,stream(slots,pos,'slots',12),'slots')=='HOLD','budget')
    for j in range(n):
        changed=pos.copy();changed[j]=False
        check(decide(slots,stream(slots,changed,'all'),'all')=='REFUTED','counterexample')
        check(decide(slots,{i:True for i in range(n) if i!=j},'all')=='HOLD','omission')
        obs=stream(slots,changed,'slots')
        check(decide(slots,obs,'slots')==('REFUTED' if slots.count(slots[j])==1 else 'PASS'),'slot')
    for s in set(slots):
        bits=[t!=s for t in slots]
        check(decide(slots,stream(slots,bits,'slots'),'slots')=='REFUTED','slot omission')
    return dict(positive_picks=sorted(picked),prefix13=len(set(slots[:13])),omissions=n,slot_refutations=13,
                all_positive_requires=n,skipped_only_for_slot_goal=n-len(picked),witnesses_complete_at=max(picked)+1)

def expected(sizes,p):
    # IID Bernoulli toy prior. No model fitting to failed traces.
    cost=sum(sum((1-p)**i for i in range(n)) for n in sizes)
    independent=0
    for n in sizes:
        for seq in itertools.product((0,1),repeat=n):
            mass=p**sum(seq)*(1-p)**(n-sum(seq))
            independent+=mass*(seq.index(1)+1 if 1 in seq else n)
    check(cost==independent,'expectation')
    return str(cost)

def linux(slots):
    # All opens and reads still occur. Only observation selection varies.
    # A child performs a positive read, or gets EOF at the end of a synthetic file.
    with tempfile.TemporaryDirectory() as tmp:
        for s in set(slots):
            (Path(tmp)/str(s[0])).write_bytes(b'X')
        rd,wr=os.pipe();pid=os.fork()
        if pid==0:
            try:
                os.close(rd)
                for i,s in enumerate(slots):
                    fd=os.open(Path(tmp)/str(s[0]),os.O_RDONLY)
                    if i%5==0:os.lseek(fd,0,os.SEEK_END)
                    b=os.read(fd,1);os.close(fd)
                    os.write(wr,bytes([len(b)]))
                os._exit(0)
            except BaseException:os._exit(2)
        os.close(wr)
        with os.fdopen(rd,'rb') as f:bits=list(map(bool,f.read()))
        check(os.waitpid(pid,0)[1]==0 and bits==[i%5!=0 for i in range(55)],'fixture')
        out={}
        for target in ('slots','all'):
            obs=stream(slots,bits,target)
            verdict=decide(slots,obs,target)
            check(verdict==decide(slots,dict(enumerate(bits)),target),'replay')
            out[target]=[len(obs),verdict]
        return out

def main():
    runs=[];boots=set()
    for ident,pin in PINS.items():
        path=Path(ident+'.zip')
        check(sha(path.read_bytes())==pin,'zip')
        with zipfile.ZipFile(path) as z:
            check(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'crc')
            a=json.loads(z.read('resident.json'))
            check(a['stopped'] is True and a['production'] is False and a['main']=='822a15228b8fb6923aa01009ea72b4b68e381abb' and a['head']=='0042ba619a2c3d371b8dd835d3aed098b3ff40d0','root')
            boots.add(a['boot'])
            check([r['mode'] for r in a['cycles']]==['normal','optimized'],'modes')
            for r in a['cycles']:
                slots=schedule(z,r)
                sizes=sorted(Counter(slots).values())
                check(sizes==[1,1,2,2,2,3,3,4,4,6,7,8,12],'counts')
                runs.append(dict(artifact=ident,mode=r['mode'],sizes=sizes,fixture=linux(slots),**test(slots)))
    check(len(boots)==2,'boot')
    print(json.dumps(dict(runs=runs,slot_probe_expectation={str(p):expected(sizes,p) for p in [Fraction(0),Fraction(1,2),Fraction(9,10),Fraction(1)]},native_read='HOLD',native_cpu_savings='NO_DATA',full_closure='HOLD'),indent=2))
if __name__=='__main__':main()
