"""Research-only R65 current-root harness. Historical checks retain original roots.
Copyright Hidetoshi Itakura / 板倉英俊. No production permission.
"""
import os,sys,time
if __name__=='__main__' and sys.argv[1]=='inner':
    # First action in the driver, before loading the historical modules.
    with open('/proc/self/mountinfo') as info:
        row,=[s.split() for s in info if s.split()[4]=='/tmp']
    if row[3]!='/' or row[-3:-1]!=['tmpfs','tmpfs']:raise ValueError('inner tmp')
    with open('/proc/self/stat') as st:
        tick=int(st.read().rsplit(')',1)[1].split()[19])
    record=[os.getpid(),os.getppid(),tick,os.stat('/proc/self/ns/mnt').st_ino,
            int(row[0]),os.stat('/tmp').st_dev,os.stat('/tmp').st_ino,time.monotonic_ns()]
    dst=os.path.join(sys.argv[4],'r51r-'+sys.argv[5]+'.pin')
    fd=os.open(dst,os.O_CREAT|os.O_EXCL|os.O_WRONLY|os.O_NOFOLLOW,0o600)
    try:
        raw=(' '.join(map(str,record))+'\n').encode('ascii')
        if os.write(fd,raw)!=len(raw):raise ValueError('registration')
    finally:os.close(fd)
    print('R51R_REGISTER',*record,flush=True)
import hashlib,importlib.util,os,sys,shutil,json,types
from pathlib import Path
MAIN='ed929d5b89d71dd15e4ee844ca95b9d300fedf63'
TREE='7429e8e81b2845802f92ca0f95b0c7eb8bd85235'
HERE=Path(__file__).resolve()
base=HERE.parent
current=base/'current-root'
old=base/'r64-canonical'
fixed=base/'r64-fixed'
out=base/'r64-evidence'
re=out/'reexecution'
d='research/minimal_core/integration/'
src=current/d/'r65_bounded_whole_cycle_native_r6.py'
b=src.read_bytes()
if hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()!='bb303d47f3c80d37e4bef189d1d7df483e088b41':
    raise ValueError('r6 source')
spec=importlib.util.spec_from_file_location('original_r6',src)
v=importlib.util.module_from_spec(spec);spec.loader.exec_module(v)
v.HERE=HERE
need=v.need

def target(m):
    need(m.MAIN64==v.EXECUTION_MAIN and m.TREE64=='eb12826b3ea259e30d17fd4135be8b514cb11166','historical pins')
    m.MAIN64,m.TREE64=MAIN,TREE
    return m

def validate():
    h=v.load(fixed/d/v.R64_SOURCE,v.R64_BLOB,'historical')
    h.canonical_check(old)
    r=target(v.load(current/d/v.R64_SOURCE,v.R64_BLOB,'current'))
    r.canonical_check(current)
    for p in ('runtime','research/minimal_core'):
        diff=v.git(current,'diff','--no-renames','--name-status',v.EXECUTION_MAIN,MAIN,'--',p).decode().splitlines()
        need(all(row.startswith('A\t') for row in diff),'nonadditive:'+p+str(diff[:3]))
    return r

def bind():
    r=validate()
    historical=v.read(re/'r64-binding.json')
    need(historical['root']==str(old) and historical['canonical_main']==v.EXECUTION_MAIN and historical['verification_head']==os.environ['GITHUB_SHA'],'historical binding')
    inventory=v.read(re/'candidate-fixture-inventory.json')
    r.fixtures(old,re)
    for n in inventory:
        a=old/n; z=current/n
        need(z.resolve().is_relative_to(current) and not z.is_symlink(),'path')
        if not z.exists():
            z.parent.mkdir(parents=True,exist_ok=True)
            with z.open('xb') as f:f.write(a.read_bytes())
            z.chmod(inventory[n]['mode'])
    r.fixtures(current,re)
    r.canonical_check(current)
    (re/'r64-binding.json').rename(re/'historical-r64-binding.json')
    r.put(re,'r64-binding.json',dict(historical,canonical_main=MAIN,canonical_tree=TREE,root=str(current),historical_source=v.EXECUTION_MAIN))
    print('CURRENT_FIXTURES',len(inventory),MAIN,flush=True)

def finish(repo):
    r=validate()
    r.finish(fixed,base/'r64-r62-fixed',current,re)
    # R6/R3 historical parent comparisons still use the actual historical checkout.
    # The separately bound R2 resource audit reads the NEW raw service trace.
    original=v.r2_at
    def r2_at(p):
        m=original(p)
        def load(path,sha,name):
            mod=m.load(path,sha,name)
            if name=='raw_wire_independent':
                need(mod.MAIN==v.EXECUTION_MAIN and sha==m.R64I_BLOB,'raw oracle pin')
                mod.MAIN,mod.TREE=MAIN,TREE
            return mod
        env=dict(m.finish.__globals__,load=load,FIXED_MAIN=MAIN,FIXED_TREE=TREE)
        # canonical_relation uses its own original globals and historical worktree.
        m.finish=types.FunctionType(m.finish.__code__,env)
        return m
    v.r2_at=r2_at
    v.finish(repo,base/'r65-r2-fixed',fixed,old,out)
    row=v.read(out/'r65-r6-result.json')
    need(row['fixed_execution_main']==MAIN and row['fixed_execution_tree']==TREE and row['whole_cycle_budget_certified'] is True,'current result')
    for kind,sub in [('old','crash'),('fresh','fresh')]:
        for mode in ('normal','optimized'):
            folder=re/'replay'/sub
            m=v.read(folder/f'reuse-{kind}-{mode}.json')
            need(m['decoded']['replayed'] is True and m['typed_seal']['checked']>0 and m['driver']==v.blob(HERE.read_bytes()) and m['boot']==v.boot() and m['pid']==v.read(folder/f'r65-r6-history-{mode}.json')['pid'] and m['products']['full_replay'] is True and m['products']['hits']>0 and m['products']['refused']==4,'reuse binding')
    validate().fixtures(current,re)
    result=dict(status='CURRENT_ROOT_BOUNDED_NATIVE_PASS',main=MAIN,tree=TREE,historical_parent=v.EXECUTION_MAIN,
       historical_relation_fields_only=['main_relation','observed_new_main_relation'],harness=os.environ['GITHUB_SHA'],
       historical_artifacts=16,fixtures=17416,raw_result_sha256=v.h((out/'r65-r6-result.json').read_bytes()),
       projection={k:row[k] for k in ('actual_stale_request_refusals','actual_new_completed_operations','old_completion_receipts','actual_whole_cycle_budget_passes','actual_nested_fault_refusals','normal_optimized_semantics_exact')},
       boot_hash=v.h(v.boot().encode()),production_activation=False,execution_permission=False)
    v.put(out/'current.json',result)
    print(json.dumps(result))
import ast,importlib,threading
from contextlib import contextmanager,ExitStack
pins={4:'a54067c4b099fdf31d8326002edad07befa1d548',9:'f408431172fb1a479fe1a533442d57fc65ac8db8',11:'211c09e35a1d7aba4e291ae03a673cef8fc86ca7',12:'557b640368dd8449191c50ba9f50492822442e48',13:'dc8119ad59ea0cebceb6135ccd13fcc3e63e6f40',14:'93bb231dd534d9302264acf775f5b4c219ecc4c4',15:'9027b2760a307deb3fed3d275c17295493e70bf3',16:'a7dde00384758269927166724dc8602bea1c3c93'}
import io
StrictPickler=v.StrictPickler
oracle=v.fast_key
class Scratch:
    def __init__(self):
        self.owner=os.getpid(),threading.get_ident()
        self.busy=False
        self.reset()
    def reset(self):
        self.stream=io.BytesIO()
        self.encoder=StrictPickler(self.stream,protocol=4)
        self.encoder.fast=True
    def __call__(self,x):
        if self.busy or self.owner!=(os.getpid(),threading.get_ident()):
            return oracle(x)
        self.busy=True
        try:
            self.stream.seek(0)
            self.stream.truncate(0)
            self.encoder.clear_memo()
            self.encoder.dump(x)
            end=self.stream.tell()
            # Never expose the unused tail of a prior encoding.
            key=self.stream.getvalue()
            if end>131072:self.reset()
            return key
        except BaseException:
            self.reset()
            raise
        finally:self.busy=False
class Serial:
    """Only pinned checkpoint JSON encoders, ordered typed keys, invocation-local."""
    def __init__(self,fn):
        self.scratch=Scratch()
        self.fn=fn; self.owner=(os.getpid(),threading.get_ident())
        self.table={};self.bytes=self.hits=self.misses=self.checked=0
    def __call__(self,x):
        if type(x) is not dict or self.owner!=(os.getpid(),threading.get_ident()):return self.fn(x)
        try:key=self.scratch(x)
        except (TypeError,ValueError,v.pickle.PicklingError,RecursionError,OverflowError):return self.fn(x)
        cached=self.table.get(key)
        if cached is not None:
            self.hits+=1
            if self.hits%128==1:
                need(key==v.fast_key(x),'key replay')
                need(cached==self.fn(x),'encoder replay');self.checked+=1
            return cached
        need(key==v.fast_key(x),'key insertion')
        b=self.fn(x);self.misses+=1
        if len(self.table)<512 and self.bytes+len(b)+len(key)<=16777216:
            v.verify_encoding(key)
            self.table[key]=b;self.bytes+=len(b)+len(key)
        return b
    def audit(self):
        need(self.checked and self.hits,'encoder coverage')
        for b in self.table.values():
            need(self.fn(json.loads(b))==b,'canonical replay')
        return dict(hits=self.hits,misses=self.misses,checked=self.checked,entries=len(self.table),bytes=self.bytes)
def checkpoint(root,undo,pinned):
    encoders=[]
    for suffix,pin in [('_r16','6b303bd11fc80d44c106da664204677c442d54d4'),('_r21_r2','35e8e39b928e90feea07fa715146895b54ed171d'),('_r21_r5','ba3506b644f1a5b7d805d5a6d5fd2d301649b1ca')]:
        m=importlib.import_module('runtime.kuuos_minimal_core_reassembly_v9'+suffix)
        pinned(m,pin)
        undo.callback(setattr,m,'seal',m.seal)
        m.seal=Serial(m.seal);encoders.append(m.seal)
    return encoders

import marshal
# R51G. Copy only private builtin containers. The first result never
# enters a plan. Plans are built from a second, private reconstruction.
def plan_tree(value,depth=0):
    if depth>32:raise ValueError('plan depth')
    typ=type(value)
    if typ not in (dict,list):
        if typ not in (str,float,int,bool,type(None)):raise ValueError('scalar')
        return None,0,sys.getsizeof(value)
    edges=[];count=1;cost=sys.getsizeof(value)+256
    pairs=value.items() if typ is dict else enumerate(value)
    for k,y in pairs:
        if typ is dict:
            if type(k) is not str:raise ValueError('key')
            cost+=sys.getsizeof(k)
        plan,n,b=plan_tree(y,depth+1)
        count+=n;cost+=b
        if plan is not None:edges.append((k,plan))
    return (value,tuple(edges)),count,cost+128*len(edges)

import _kuu_r51n as native
materialize=native.materialize

def disjoint(x,y):
    if type(x) is not type(y):return False
    if type(x) is dict:
        return x is not y and list(x)==list(y) and all(disjoint(x[k],y[k]) for k in x)
    if type(x) is list:
        return x is not y and len(x)==len(y) and all(disjoint(a,b) for a,b in zip(x,y))
    return type(x) in (str,float,int,bool,type(None))

class Decode:
    """Only JSON trees produced here are marshalled. No external marshal input."""
    def __init__(self):
        self.owner=(os.getpid(),threading.get_ident())
        self.table={}
        self.hits=self.size=self.checks=0
        self.plans={};self.plan_cost=0;self.use={};self.fast=0
    def __getattr__(self,n):return getattr(json,n)
    def loads(self,s,*args,**kw):
        if type(s)!=bytes or args or kw or not 64<=len(s)<=2097152 or self.owner!=(os.getpid(),threading.get_ident()):
            return json.loads(s,*args,**kw)
        packed=self.table.get(s)
        if packed is not None:
            plan=self.plans.get(s)
            if plan is not None:
                x=materialize(plan)
                self.fast+=1
                self.use[s]+=1
            else:x=marshal.loads(packed)
            self.hits+=1
            if self.hits%128==1:
                need(v.fast_key(x)==v.fast_key(json.loads(s)),'typed JSON replay')
                self.checks+=1
            return x
        x=json.loads(s)
        if len(self.table)<128:
            try:b=marshal.dumps(x,2)
            except (ValueError,OverflowError,RecursionError):return x
            cost=len(s)+len(b)
            if self.size+cost<=16777216:
                need(v.fast_key(marshal.loads(b))==v.fast_key(x),'typed JSON roundtrip')
                self.table[s]=b;self.size+=cost
                if len(b)>=512:
                    try:plan,n,estimate=plan_tree(marshal.loads(b))
                    except (RecursionError,ValueError):return x
                    if plan and len(b)>=n*128 and self.plan_cost+estimate<=16777216:
                        a=materialize(plan);z=materialize(plan)
                        need(disjoint(a,z) and disjoint(a,x) and v.fast_key(a)==v.fast_key(z)==v.fast_key(x),'plan isolation')
                        self.plans[s]=plan;self.use[s]=0;self.plan_cost+=estimate
        return x
    def audit(self):
        for s,b in self.table.items():
            need(v.fast_key(marshal.loads(b))==v.fast_key(json.loads(s)),'decoded replay')
        need(self.checks and self.hits,'decoder coverage')
        for s,plan in self.plans.items():
            a=materialize(plan);z=materialize(plan)
            need(disjoint(a,z) and v.fast_key(a)==v.fast_key(z)==v.fast_key(json.loads(s)),'plan replay')
        return dict(entries=len(self.table),hits=self.hits,bytes=self.size,periodic=self.checks,replayed=True)

    def compare(self):
        import time
        # Fixed paired diagnostic, independent of admission. All included in CPU.
        # Time whole blocks. No per-entry ratios or selection by observed speed.
        pairs=[];baseline=[];candidate=[]
        for s,plan in self.plans.items():
            b=self.table[s];n=min(128,max(2,131072//len(b)))
            baseline.append((b,n));candidate.append((plan,n))
            pairs.append([self.use[s],len(b),n])
        def measure(fn,items):
            start=time.process_time_ns()
            for _ in range(6):
                for arg,n in items:
                    for _ in range(n):fn(arg)
            return time.process_time_ns()-start
        abba=[measure(marshal.loads,baseline),measure(materialize,candidate),
              measure(materialize,candidate),measure(marshal.loads,baseline)]
        return dict(entries=len(pairs),fast_hits=self.fast,all_hits=self.hits,abba_ns=abba,
            estimate=self.plan_cost,pairs=pairs,mutable_aliases_allowed=False)

def extend(undo,pinned):
    import lifecycle_common as core
    pinned(core,'2724d61bf605936d6fed48715a5c9215791dc265')
    decoder=Decode()
    for suffix,pin in [('_r16','6b303bd11fc80d44c106da664204677c442d54d4'),('_r21_r5','ba3506b644f1a5b7d805d5a6d5fd2d301649b1ca'),('_r21_r4',pins[4]),('_r21_r9',pins[9])]:
        m=importlib.import_module('runtime.kuuos_minimal_core_reassembly_v9'+suffix)
        pinned(m,pin)
        need(m.json is json,'JSON binding')
        undo.callback(setattr,m,'json',json);m.json=decoder
    undo.callback(setattr,core,'seal',core.seal)
    core.seal=Serial(core.seal)
    import terminal_read as tr,bound_archive as ba
    pinned(tr,'a98d3a45974c503e73422b000c701b77ae1f207c')
    pinned(tr.r22,'35a6230a7609af6a41a752a23166ef67fa2016f9')
    common=Serial(ba.seal)
    for m in [tr,tr.r22]:
        need(m.json is json,'historical JSON binding')
        undo.callback(setattr,m,'json',json);m.json=decoder
    for i,blob in pins.items():
        m=importlib.import_module('runtime.kuuos_minimal_core_reassembly_v9_r21_r'+str(i))
        pinned(m,blob)
        need(m.seal is ba.seal,'shared canonical codec')
        undo.callback(setattr,m,'seal',m.seal);m.seal=common
        if i>=11:
            need(m.json is json,'product JSON binding')
            undo.callback(setattr,m,'json',json);m.json=decoder
    return decoder,core.seal,common

class Products:
    def __init__(self,distill,codec):
        self.d,self.c=distill,codec
        self.restore,self.unpack=distill.restore,codec.unpack
        self.owner=(os.getpid(),threading.get_ident())
        self.table={};self.hits=self.misses=self.size=self.checked=0
    def original(self,b,p,q,bridge,roots):
        image=self.d.restore(b,p,q)
        return {k:self.c.unpack(image,bridge+'/'+k,h) for k,h in roots.items()}
    def __call__(self,b,p,q,bridge,roots):
        if (self.owner!=(os.getpid(),threading.get_ident()) or self.d.restore is not self.restore or self.c.unpack is not self.unpack or
            type(b)!=bytes or type(roots)!=dict or not all(type(x)==str for x in (p,q,bridge,*roots,*roots.values()))):
            return self.original(b,p,q,bridge,roots)
        key=(b,p,q,bridge,tuple(roots.items()))
        if key in self.table:
            self.hits+=1
            result=dict(self.table[key])
            if self.hits%128==1:
                need(result==self.original(b,p,q,bridge,roots),'periodic reconstruction')
                self.checked+=1
            return result
        value=self.original(b,p,q,bridge,roots)
        self.misses+=1
        cost=len(b)+sum(map(len,value.values()))+len(bridge)+len(p)+len(q)+sum(len(k)+len(h) for k,h in roots.items())
        if len(self.table)<64 and self.size+cost<=33554432 and all(type(x)==bytes for x in value.values()):
            self.table[key]=tuple(value.items());self.size+=cost
        return value
    def audit(self):
        need(self.hits and self.checked and self.table,'actual product reuse')
        for (b,p,q,t,items),saved in self.table.items():
            need(tuple(self.original(b,p,q,t,dict(items)).items())==saved,'full original replay')
        before=len(self.table)
        for args in [(b+b' ',p,q,t,dict(items)),(b,p,'bad',t,dict(items)),(b,'bad',q,t,dict(items)),(b,p,q,t,{items[0][0]:'bad'})]:
            try:self(*args)
            except ValueError:pass
            else:raise ValueError('changed input accepted')
        need(before==len(self.table),'cached failure')
        return dict(entries=before,hits=self.hits,misses=self.misses,periodic=self.checked,bytes=self.size,refused=4,full_replay=True)

@contextmanager
def reuse(root,metrics):
    def pinned(m,h):
        p=Path(m.__file__).resolve();b=p.read_bytes()
        need(p.is_relative_to(root) and v.blob(b)==h,'source '+str(p))
        return b
    import bound_archive as ba
    from research.minimal_core.memoryos import distill_history as dist
    from research.minimal_core.r23 import memory_image as codec
    pinned(ba,'d7d6f9d57e137c7df95295cef59a5a909a850bc2')
    pinned(dist,'92e5a0c41d56f3ebe910813ec6c2b3575ba1cb17')
    pinned(codec,'558ea0c5707d87ec90b36b8e6944f6f909f1cfce')
    products=Products(dist,codec);memo=v.ByteDigestMemo(ba.sha)
    with ExitStack() as undo:
        for i,h in pins.items():
            m=importlib.import_module('runtime.kuuos_minimal_core_reassembly_v9_r21_r'+str(i))
            b=pinned(m,h)
            if i in (4,9):
                need(m.sha is ba.sha,'SHA binding')
                undo.callback(setattr,m,'sha',m.sha);m.sha=memo
                continue
            need(m.distill is dist and m.codec is codec and not hasattr(m,'_exact_products'),'module binding')
            fn=m.read_product
            node=next(n for n in ast.parse(b).body if isinstance(n,ast.FunctionDef) and n.name=='read_product')
            block=next(n for n in node.body if isinstance(n,ast.With)).body
            j=next(j for j,n in enumerate(block) if isinstance(n,ast.Assign) and ast.unparse(n.targets[0])=='image')
            first,second=block[j:j+2]
            need(ast.unparse(first.value.func)=='distill.restore' and isinstance(second.value,ast.DictComp) and ast.unparse(second.value.value.func)=='codec.unpack','pure segment')
            roots=second.value.generators[0].iter.func.value
            second.value=ast.Call(ast.Name('_exact_products',ast.Load()),first.value.args+[ast.parse('bridge.pin',mode='eval').body,roots],[])
            del block[j]
            ns={};exec(compile(ast.fix_missing_locations(ast.Module([node],[])),m.__file__,'exec'),m.__dict__,ns)
            undo.callback(delattr,m,'_exact_products');m._exact_products=products
            undo.callback(setattr,fn,'__code__',fn.__code__);fn.__code__=ns['read_product'].__code__
        encoders=checkpoint(root,undo,pinned)
        decoder,extra,common=extend(undo,pinned)
        try:yield products
        finally:
            metrics['r51g']=decoder.compare()
            metrics.update(shared_seal=common.audit(),decoded=decoder.audit(),typed_seal=extra.audit(),encoders=[e.audit() for e in encoders],products=products.audit(),digests=memo.audit())

# Reuse descriptors for the unreaped direct worker only. Every sample
# seeks and rereads all three fields. Descendants use pidfd-guarded descriptors with live rereads.
# No file content, counter value or membership result is cached.
# R51H. Per-PID tick samples are lower bounds, not termination totals.
# Scoped lifetime witnesses. No wait, signal, or change of parent.
import select,time
kept={}
parents={}
costs={'poll':[0,0],'sample':[0,0]}
class WaitMeter:
    # Module-local delegation only. Keep os.waitpid unchanged everywhere else.
    def __init__(self):
        self.owner=os.getpid()
        self.data=[0,0,0,0]
    def __getattr__(self,key):return getattr(os,key)
    def waitpid(self,pid,options,/):
        start=time.thread_time_ns()
        try:result=os.waitpid(pid,options)
        except BaseException:
            self.data[3]+=1
            raise
        self.data[2]+=time.thread_time_ns()-start
        self.data[0]+=1
        self.data[1]+=int(result[0]==0)
        return result
inner_wait=WaitMeter()
costs['waitpid']=inner_wait.data

def timed(name,fn):
    def measured(*a,**kw):
        start=time.thread_time_ns()
        try:return fn(*a,**kw)
        finally:
            ns=time.thread_time_ns()-start
            costs[name][0]+=1
            costs[name][1]+=ns
    return measured
def retain(key,fd,ppid):
    if key not in kept:
        need(len(kept)<64,'lifetime capacity')
        kept[key]=os.dup(fd)
        parents[key]=[]
    if not parents[key] or parents[key][-1]!=ppid:parents[key].append(ppid)
def lifecycle():
    rows=[]
    while kept:
        (pid,start),fd=kept.popitem()
        try:
            p=select.poll()
            p.register(fd,select.POLLIN)
            mask=dict(p.poll(0)).get(fd,0)
            need(not mask & ~(select.POLLIN|select.POLLHUP),'pidfd events')
            rows.append([pid,start,parents.pop((pid,start)),mask])
        finally:os.close(fd)
    return rows
proc_ticks={}
import _kuu_r51n as native
hz=os.sysconf('SC_CLK_TCK')
def parse_counters(raw,msg):
    result=native.counters(raw)
    if result is not None:return result
    result={}
    for line in raw.decode().splitlines():
        k,val=line.split()
        need(k not in result and val.isdecimal(),msg)
        result[k]=int(val)
    return result
# Nested thread CPU observations only. Do not add these to the supervisor.
zrows=[[0,0] for i in range(7)]
def zcall(i,fn,*args):
    a=time.thread_time_ns()
    try:return fn(*args)
    finally:
        elapsed=time.thread_time_ns()-a
        zrows[i][0]+=1
        zrows[i][1]+=elapsed
def cpu_rows():
    return dict(hz=hz,rows=list(proc_ticks.values()),lifetime=lifecycle(),thread_cpu=costs,zparts=zrows)
base_meter=v.optimize_meter
def meter(fn,root):
    base_meter(fn,root)
    g=fn.__globals__
    g['os']=inner_wait
    prior=g['identity']
    channels={}
    import select
    guards={}
    def retire(pid):
        memo.pop(pid,None)
        # Last look via the existing open descriptor only. Never reopen a recycled PID.
        statfd=channels.get(pid,[None])[0]
        if statfd is not None and pid in guards:
            try:
                raw=os.pread(statfd,8192,0)
                if raw:
                    fields=raw.rsplit(b')',1)[1].split(None,20)
                    key=(pid,int(fields[19]))
                    if key in kept:retain(key,guards[pid],int(fields[1]))
            except (FileNotFoundError,ProcessLookupError):pass
        if pid in guards:os.close(guards.pop(pid))
        for fd in channels.pop(pid,()):
            if fd is not None:os.close(fd)
    # Only reuse descriptors within one live R37 cgroup. Seek and read
    # kernel state on each iteration. Original initial/final reads stay fresh.
    active={}
    original_table=g['table']
    original_counters=g['counters']
    cpu_paths={}
    def counters(group):
        path=cpu_paths.get(group)
        if path is None:return original_counters(group)
        rows=parse_counters(read_active(path),'r37_counter_domain')
        keys=g['KEYS']
        need(all(k in rows for k in keys),'r37_missing_cpu_counter')
        return {k:rows[k] for k in keys}
    g['counters']=counters
    def read_active(path):
        if path not in active:
            active[path]=(v.io.FileIO(path,'r'),os.fsencode(path))
        f,name=active[path]
        return native.group(f.fileno(),name)
    def table(path):
        if path.name!='cpu.stat' or path.parent/'cgroup.procs' not in active:
            return original_table(path)
        return parse_counters(read_active(path),'r37_counter_domain')
    g['table']=table
    def close():
        cpu_paths.clear()
        while active:active.popitem()[1][0].close()
        for pid in list(guards):retire(pid)
        while channels:retire(next(iter(channels)))
    owner=os.getpid()
    # Native field reads
    memo={}
    # Per-generation descriptors only. Preserve open order, EOF probes,
    # fresh content and the pidfd retirement boundary, including partial opens.
    take=False
    fields=('stat','cgroup','cmdline')
    flags=os.O_RDONLY|os.O_CLOEXEC
    def read(pid,fds,index):
        fd=fds[index]
        if fd is None:
            fd=fds[index]=os.open('/proc/%d/%s'%(pid,fields[index]),flags)
        if index==0:return zcall(0,native.read_stat,fd) if take else native.read_stat(fd)
        return zcall(index,native.proc,fd) if take else native.proc(fd)
    def direct(pid):
        fds=channels.get(pid)
        if fds is None:fds=channels[pid]=[None,None,None]
        values=read(pid,fds,0)
        if type(values) is bytes:
            raw=values
            end=raw.rfind(b')')
            if end<0:raise IndexError('stat comm')
            stat=raw[end+1:].split(None,20)
            start=int(stat[19]);ppid=int(stat[1])
            if pid!=owner:u,sy=int(stat[11]),int(stat[12])
        else:ppid,u,sy,start=values
        if pid!=owner:
            key=(pid,start)
            # Count observations, including diagnostic re-reads. Retain
            # maxima separately from the first sample and PID birth tick.
            t=proc_ticks.get(key)
            if t is None:proc_ticks[key]=[pid,start,ppid,u,sy,u,sy,1]
            else:
                if u>t[5]:t[5]=u
                if sy>t[6]:t[6]=sy
                t[7]+=1
        # R51T: always read through EOF. Cache one exact pair per live
        # generation, never a PID-only identity or a sampled digest.
        last=memo.get(pid)
        same=last is not None and last[0]==start
        cmd=None
        if same and fds[1] is not None and fds[2] is not None:
            if take:pair=zcall(5,native.pair,fds[1],fds[2],last[1],last[3])
            else:pair=native.pair(fds[1],fds[2],last[1],last[3])
            if pair is None:
                return {'pid':pid,'start_ticks':start,'ppid':ppid,
                        'cgroup':last[2],'argv_sha256':last[4]}
            cg,cmd=pair
        else:cg=read(pid,fds,1)
        group=last[2] if same and last[1]==cg else cg.decode().strip()
        if cmd is None:cmd=read(pid,fds,2)
        if same and last[1]==cg and last[3]==cmd:
            digest=last[4]
        else:
            digest=g['h'](cmd)
            if len(cmd)+len(cg)<=16384 and (pid in memo or len(memo)<65):
                memo[pid]=(start,cg,group,cmd,digest)
            else:memo.pop(pid,None)
        return {'pid':pid,'start_ticks':start,'ppid':ppid,
                'cgroup':group,'argv_sha256':digest}
    try:
        for _ in range(2):need(direct(os.getpid())==prior(os.getpid()),'proc replay')
    finally:close()
    checks=0
    child_checks=0
    def live(pid):
        return zcall(3,native.live,guards[pid]) if take else native.live(guards[pid])
    def descendant(pid):
        nonlocal child_checks

        if pid not in guards:
            if len(guards)>=64:return prior(pid)
            guards[pid]=os.pidfd_open(pid,0)
        try:
            row=direct(pid)
            if not live(pid):
                retire(pid)
                return prior(pid)
            retain((pid,row['start_ticks']),guards[pid],row['ppid'])
            child_checks+=1
            if child_checks==1 or child_checks%128==0:
                fresh=prior(pid)
                if not live(pid):
                    retire(pid)
                    return prior(pid)
                need(row==fresh or direct(pid)==fresh,'descendant live replay')
            return row
        except (FileNotFoundError,ProcessLookupError):
            retire(pid)
            return prior(pid)
    procs_paths={}
    def sample(group,identities,rootpid):
        nonlocal take
        take=costs['sample'][0]%128==37
        if not take:return body(group,identities,rootpid)
        try:return zcall(6,body,group,identities,rootpid)
        finally:take=False
    def body(group,identities,rootpid):
        nonlocal checks
        path=procs_paths.get(group)
        if path is None:path=procs_paths[group]=group/'cgroup.procs'
        pids=list(map(int,(zcall(4,read_active,path) if take else read_active(path)).decode().split()))
        if group not in cpu_paths:cpu_paths[group]=group/'cpu.stat'
        current_pids=set(pids)
        for gone in guards.keys()-current_pids:retire(gone)
        if guards:
            ready=select.select(list(guards.values()),[],[],0)[0]
            if ready:
                for p,fd in list(guards.items()):
                    if fd in ready:retire(p)
        expected='0::/'+group.name
        for pid in pids:
            try:
                if pid==rootpid:
                    row=direct(pid)
                    need((pid,row['start_ticks']) in identities,'direct worker changed')
                    checks+=1
                    if checks%128==0:
                        fresh=prior(pid)
                        need(row==fresh or direct(pid)==fresh,'live proc disagreement')
                else:row=descendant(pid)
            except (FileNotFoundError,ProcessLookupError):continue
            need(row['cgroup']==expected,'r37_membership_mismatch')
            key=(pid,row['start_ticks'])
            if key not in identities or pid!=rootpid:identities[key]=row
    original_populated=g['populated']
    def populated(group):
        value=original_populated(group)
        if not value:close()
        return value
    g['populated']=populated
    g['sample']=timed('sample',sample)
v.optimize_meter=meter

original_adapt=v.adapt_cache
observations={}
def wrap(module,root,records):
    original_adapt(module,root,records)
    installed=module.install
    @contextmanager
    def guarded(p):
        with reuse(root,observations),installed(p) as mm:yield mm
    module.install=guarded
v.adapt_cache=wrap
# R51H. Only the scoped worker intercepts Python os.waitpid. Preserve
# WNOHANG, status bits and exceptions. Unseen waits stay in the residual.
@contextmanager
def collect_waits(summary):
    original=os.waitpid
    owner=os.getpid()
    events=[]
    def measured(pid,options,/):
        if os.getpid()!=owner:return original(pid,options)
        actual,status,usage=os.wait4(pid,options)
        if actual>0 and (os.WIFEXITED(status) or os.WIFSIGNALED(status)):
            events.append([actual,status,round(usage.ru_utime*1e6),round(usage.ru_stime*1e6)])
        return actual,status
    os.waitpid=measured
    try:yield
    finally:
        os.waitpid=original
        summary['wait4']=events

# R51F. Single-worker statistical profile, never used for acceptance.
# Work on the main thread only. No arguments, paths or file data exported.
@contextmanager
def profile_worker(summary):
    import signal,time,resource
    need(threading.current_thread() is threading.main_thread(),'profile thread')
    need(signal.getsignal(signal.SIGPROF)==signal.SIG_DFL and
         signal.getitimer(signal.ITIMER_PROF)==(0.,0.),'existing timer')
    from collections import Counter
    leaves=Counter();parents=Counter()
    child0=resource.getrusage(resource.RUSAGE_CHILDREN)
    start=time.process_time_ns()
    pid=os.getpid()
    def tick(sig,frame):
        if frame is None or os.getpid()!=pid:return
        # A Python signal samples a dispatch boundary, including after C calls.
        key=(frame.f_code,frame.f_lineno)
        leaves[key]+=1
        while frame is not None:
            parents[frame.f_code]+=1
            frame=frame.f_back
    def label(c):
        return [c.co_filename.rsplit('/',1)[-1],c.co_qualname,c.co_firstlineno]
    previous=signal.signal(signal.SIGPROF,tick)
    try:
        signal.setitimer(signal.ITIMER_PROF,.025,.025)
        yield
    finally:
        signal.setitimer(signal.ITIMER_PROF,0)
        signal.signal(signal.SIGPROF,previous)
        child1=resource.getrusage(resource.RUSAGE_CHILDREN)
        summary['waited_children_us']=round(1e6*((child1.ru_utime-child0.ru_utime)+(child1.ru_stime-child0.ru_stime)))
        summary['r51f']=dict(period_us=25000,pid=pid,cpu_ns=time.process_time_ns()-start,
            ticks=sum(leaves.values()),start_cpu_ns=start,
            leaves=[[*label(c),l,n] for (c,l),n in leaves.most_common()],
            frames=[[*label(c),n] for c,n in parents.most_common()],
            scope='dispatch_boundary_only')
if __name__=='__main__':
    op=sys.argv[1]
    if op=='bind':bind()
    elif op=='boundary':validate().boundary(current,re,sys.argv[2])
    elif op=='finish':finish(Path(sys.argv[2]).resolve())
    elif op in ('outer','inner'):
        need(Path(sys.argv[3]).resolve()==current,'target')
        if op=='inner':
            import tempfile,stat,subprocess
            subprocess.Popen.poll=timed('poll',subprocess.Popen.poll)
            original_mkdtemp=tempfile.mkdtemp
            live=[]
            def observe_dir(*args,**kw):
                name=original_mkdtemp(*args,**kw)
                if kw.get('prefix')=='kuuos-r57-':live.append(Path(name))
                return name
            tempfile.mkdtemp=observe_dir
            original_cleanup=tempfile.TemporaryDirectory.cleanup
            def observed_cleanup(td):
                root=Path(td.name)
                if root.parent==Path('/tmp') and root.name.startswith('kuuos-r62-') and root.is_dir():
                    mode=sys.argv[5]
                    packet=[]
                    for kind in ('old','new'):
                        src=root/kind
                        dst=re/'replay'/'crash'/('r62-'+kind+'-service-'+mode)
                        need(src.is_dir() and not src.is_symlink() and dst.is_dir(),'R36 source')
                        need({p.name for p in src.iterdir()}=={p.name for p in dst.iterdir()},'R36 domain')
                        for p in sorted(src.iterdir()):
                            st=p.lstat()
                            need(stat.S_ISREG(st.st_mode) and st.st_uid==0 and st.st_nlink==1,'R36 regular')
                            data=p.read_bytes()
                            need(data==(dst/p.name).read_bytes(),'R36 export')
                            packet.append([kind,p.name,v.h(str(p).encode()),len(data),v.h(data)])
                    need(packet,'R36 empty')
                    v.put(out/('r36-origin-'+mode+'.json'),dict(pid=os.getpid(),mode=mode,files=packet,boot=v.boot(),cpu_ticks=cpu_rows()))
                return original_cleanup(td)
            tempfile.TemporaryDirectory.cleanup=observed_cleanup
        install=v.install_cycle
        def install_current(r,f,root):
            install(target(r),f,root)
            previous=r.measure_fresh
            def checked_fresh(*args,**kwargs):
                result=previous(*args,**kwargs)
                need(len(live)==1,'fresh private directory')
                folder=live[0]
                need(folder.parent==Path('/tmp') and not folder.is_symlink() and folder.stat().st_uid==0,'fresh private identity')
                mode=sys.argv[5]
                dst=re/'replay'/'fresh'/('r57-service-'+mode)
                packet=[]
                for p in sorted(folder.iterdir()):
                    st=p.lstat()
                    need(stat.S_ISREG(st.st_mode) and st.st_uid==0 and st.st_nlink==1,'fresh regular')
                    data=p.read_bytes()
                    need(data==(dst/p.name).read_bytes(),'fresh export')
                    packet.append(['fresh',p.name,v.h(str(p).encode()),len(data),v.h(data)])
                need(len(packet)==7,'fresh count')
                v.put(out/('r37-fresh-'+mode+'.json'),dict(pid=os.getpid(),mode=mode,files=packet,boot=v.boot(),cpu_ticks=cpu_rows()))
                return result
            r.measure_fresh=checked_fresh
        v.install_cycle=install_current
        if op=='outer':
            original_r2_at=v.r2_at
            def efficient_r2(path):
                m=original_r2_at(path)
                outer_wait=WaitMeter()
                m.os=outer_wait
                paths={}
                root_path=Path("/sys/fs/cgroup")
                directory={}
                def sample(g):
                    # Unchanged poll and accounting. Only enumerate actual child
                    # directories. cgroupfs also contains many non-directory files.
                    result={}
                    if not directory:
                        name=os.fsencode(g)
                        directory[g]=(native.open_dir(name),name)
                    cap,path=directory[g]
                    names=native.directories(cap,path)
                    if names is None:
                        with os.scandir(g) as entries:
                            names=sorted(x.name for x in entries if x.is_dir())
                    for name in names:
                        k=(g,name)
                        p=paths.get(k)
                        if p is None:
                            p=g/name
                            if len(paths)<64:paths[k]=p
                        try:result[name]=dict(inode=p.stat().st_ino,cpu=m.counters(p),populated=m.populated(p))
                        except FileNotFoundError:continue
                    return result
                # Retain only the outer CPU counter descriptor. All child groups,
                # initial reading and any fallback use the original live reader.
                prior=m.counters
                # Instrument only the pinned outer function. Preserve all R2 branches.
                source=Path(m.outer.__code__.co_filename).read_bytes()
                need(v.blob(source)==v.R2_BLOB,'AE outer pin')
                source=source.decode()
                body=source[source.index('def outer('):source.index('def finish(')]
                def inject(old,new):
                    nonlocal body
                    need(body.count(old)==1,'AE outer anchor')
                    body=body.replace(old,new)
                inject('if reason is not None:', 'if reason is not None:\n                decision=time.monotonic_ns()')
                inject('if populated(g):(g/"cgroup.kill").write_text("1");kill=True',
                       'if populated(g):\n                    left=time.monotonic_ns()\n                    (g/"cgroup.kill").write_text("1");kill=True\n                    right=time.monotonic_ns()')
                inject('after=counters(g);elapsed=', 'drain=time.monotonic_ns()\n        print("R51AE_EDGE",os.getpid(),pid,inode,t,v["usage_usec"]+monitor,decision if reason else 0,left if kill else 0,right if kill else 0,drain,flush=True)\n        after=counters(g);elapsed=')
                namespace={}
                exec(compile(body,'<r51ae-outer>','exec'),m.__dict__,namespace)
                outer=namespace['outer']
                handles={}
                reads=0
                # Cache immutable path components only for the duration of outer().
                # table is still looked up dynamically and checks every retained fd.
                child_cpu={}
                events={}
                previous_population=m.populated
                def population(group):
                    path=events.get(group)
                    if path is None:
                        if len(events)>=64:return previous_population(group)
                        path=events[group]=group/'cgroup.events'
                    value=m.table(path)['populated']
                    m.need(value in (0,1),'population')
                    return value
                def counter(group):
                    nonlocal reads
                    path=paths.get(group)
                    if path is None:
                        child=child_cpu.get(group)
                        if child is None:
                            if group.parent==root_path and group.name.startswith('kuuos-r65-'):
                                path=paths[group]=group/'cpu.stat'
                            else:
                                if len(child_cpu)>=64:return prior(group)
                                child=child_cpu[group]=group/'cpu.stat'
                        if child is not None:
                            data=m.table(child)
                            return {k:data[k] for k in m.KEYS}
                    if not handles:
                        initial=prior(group)
                        handles[path]=(v.io.FileIO(path,'r'),os.fsencode(path))
                        return initial
                    f,name=handles[path]
                    rows=parse_counters(native.group(f.fileno(),name),'counter_domain')
                    now={k:rows[k] for k in m.KEYS}
                    reads+=1
                    if reads%128==1:
                        fresh=prior(group)
                        need(all(fresh[k]>=now[k] for k in m.KEYS),'counter replay')
                        return fresh
                    return now
                def bounded(*args):
                    # R51H: only descriptors are reused, never values. Restrict
                    # this to the dedicated external observer during its loop.
                    saved=m.table
                    retained={}
                    def current(path):
                        item=retained.get(path)
                        if item is None:
                            parent=path.parent
                            if (path.name not in ('cgroup.events','cpu.stat') or
                                not ((parent.name.startswith('kuuos-r65-') and path.name=='cgroup.events') or
                                (parent.name.startswith('kuuos-r37-') and parent.parent.name.startswith('kuuos-r65-')))):
                                return saved(path)
                            if len(retained)>=8:return saved(path)
                            item=retained[path]=(v.io.FileIO(path,'r'),os.fsencode(path))
                        f,name=item
                        raw=native.group(f.fileno(),name)
                        return parse_counters(raw,'counter_domain')
                    m.table=current
                    m.populated=population
                    try:
                        result=outer(*args)
                        need(reads>1,'outer meter coverage')
                        return result
                    finally:
                        print('R51P_OUTER',outer_wait.owner,*outer_wait.data,flush=True)
                        directory.clear()
                        m.populated=previous_population
                        m.table=saved
                        while retained:retained.popitem()[1][0].close()
                        while handles:handles.popitem()[1][0].close()
                m.outer=bounded
                m.counters=counter
                m.child_samples=sample
                return m
            v.r2_at=efficient_r2
        v.cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=='worker':
        need(Path(sys.argv[4]).resolve()==current,'worker root')
        try:
            with profile_worker(observations),collect_waits(observations):
                v.worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
        finally:
            need(observations.get('products',{}).get('full_replay') is True,'reuse metrics')
            v.put(Path(sys.argv[5])/('reuse-'+sys.argv[2]+'-'+sys.argv[6]+'.json'),dict(observations,pid=os.getpid(),boot=v.boot(),driver=v.blob(HERE.read_bytes())))
    else:raise ValueError(op)
