"""Observed dependency-weighted template residency (no cached authority).

All lookup hits still pass the original R23 unpacker's object/root hashes.
Training observes template accesses, not causal edges or read permissions.
The selected static set is an exact finite 0/1 knapsack under payload-byte
budget. We retain the LRU and empty candidates; no source is retired.
"""
import copy
from collections import Counter,OrderedDict
from . import lazy_history as lh,adaptive_residency as ar
from .inputs import h,seal,need

CAP=ar.CAP
BUDGETS=(0,2048,4096,8192,16384)

class Trace(lh.History):
    def __init__(self,*a,**kw):
        super().__init__(*a,**kw)
        self.events=[];self.sizes={}
    def template(self,kind,key,value):
        obj=super().template(kind,key,value);k=(kind,key);size=len(seal(obj))
        if k in self.sizes:need(self.sizes[k]==size,'template_size_changed')
        self.sizes[k]=size;self.events.append(k)
        return obj

def observe(factory,keys,expected):
    model=factory()
    for k in keys:need(h(model.restore(k))==expected[k],'training_root')
    return model.events,model.sizes

def optimal(events,sizes,budget):
    # Cold trace: first use costs one decode even for a retained template.
    # Benefit is exact saved decode calls on this finite observed trace.
    counts=Counter(events);items=[k for k in sorted(counts) if counts[k]>1 and sizes[k]<=budget]
    dp={0:(0,())}
    for k in items:
        n=sizes[k];v=counts[k]-1
        for used,(benefit,keys) in list(dp.items()):
            w=used+n
            if w>budget:continue
            new=(benefit+v,keys+(k,))
            if w not in dp or new[0]>dp[w][0] or (new[0]==dp[w][0] and new[1]<dp[w][1]):dp[w]=new
        # Dominated costs cannot improve any future 0/1 extension.
        best=-1;front={}
        for w,p in sorted(dp.items()):
            if p[0]>best:front[w]=p;best=p[0]
        dp=front
    w,(v,keys)=min(dp.items(),key=lambda x:(-x[1][0],x[0],x[1][1]))
    return keys,w,v

def simulate(events,sizes,policy,budget,selected=()):
    resident=OrderedDict();used=peak=hits=decodes=decoded_bytes=0;selected=set(selected)
    for k in events:
        if k in resident:
            hits+=1;resident.move_to_end(k);continue
        decodes+=1;size=sizes[k];decoded_bytes+=size
        if size>budget or (policy=='static' and k not in selected):continue
        while resident and used+size>budget:
            _,n=resident.popitem(last=False);used-=n
        resident[k]=size;used+=size;peak=max(peak,used)
    return dict(template_decodes=decodes,template_hits=hits,decoded_template_bytes=decoded_bytes,peak_resident_bytes=peak,resident_bytes=used)

def plan(factory,keys,expected):
    keys=tuple(keys)
    if not keys:
        return dict(policy='static',budget=0,selected=[],training_requests=0,training_events=0,training_decode_bytes=0,audit=[])
    events,sizes=observe(factory,keys*3,expected)
    audit=[]
    for budget in BUDGETS:
        ks,w,benefit=optimal(events,sizes,budget)
        score=simulate(events,sizes,'static',budget,ks)
        need(score['template_hits']==benefit and score['peak_resident_bytes']==w,'knapsack_reconcile')
        audit.append(dict(policy='static',budget=budget,selected=[list(k) for k in ks],**score))
        audit.append(dict(policy='lru',budget=budget,selected=[],**simulate(events,sizes,'lru',budget)))
    # A measurable preference; scope remains in the existing read gate.
    choice=min(audit,key=lambda p:(p['template_decodes'],p['peak_resident_bytes'],p['decoded_template_bytes'],p['budget'],p['policy']))
    return dict(policy=choice['policy'],budget=choice['budget'],selected=choice['selected'],training_requests=3*len(keys),training_events=len(events),training_decode_bytes=sum(sizes[k] for k in events),audit=audit)

class History(ar.ResidentHistory):
    def __init__(self,*a,**kw):
        super().__init__(*a,**kw)
        self.policy='static';self.selected=frozenset()
    def configure(self,choice):
        policy=choice['policy'];budget=choice['budget'];ks=tuple(tuple(k) for k in choice['selected'])
        need(policy in ('static','lru') and type(budget) is int and 0<=budget<=CAP,'plan_schema')
        need(len(ks)==len(set(ks)) and all(len(k)==2 and k[0] in ('root','object') and k[1] in self._image[k[0]+'s'] for k in ks),'plan_templates')
        need(policy!='lru' or not ks,'lru_plan')
        total=0
        for kind,key in ks:
            v=self._decode(self._image[kind+'s'].source[key]);total+=len(seal(v))
        need(total<=budget,'plan_capacity')
        self.retire();self.reconfigure(budget);self.policy=policy;self.selected=frozenset(ks)
        self.stats['planning_size_checks']+=len(ks)
    def template(self,kind,key,value):
        if self.policy=='lru' or (kind,key) in self.selected:
            return super().template(kind,key,value)
        self.stats['template_decodes']+=1;self.stats[kind+'_decodes']+=1
        result=self._decode(value)
        self.stats['decoded_template_bytes']+=len(seal(result))
        return result

def adopt(auth,b,pin,inv,original_pin):
    from terminal_read import AuthenticatedArchive
    from bound_archive import Archive
    need(type(auth) is AuthenticatedArchive and type(auth.archive) is Archive,'actual_authenticated_archive')
    legacy=auth.archive
    need(h(legacy._image_bytes)==original_pin,'authenticated_original_pin')
    hist=History(b,pin,inv,budget=0,original_codec=legacy.codec)
    need(all(hist.restore(k)==legacy.restore(k) for k in sorted(inv)),'all_roots_before_adoption')
    hist.retire()
    auth.archive=ar.bind_nonretaining(legacy,hist,Archive)
    return hist

def metrics(before,after):
    return {k:after.get(k,0)-before.get(k,0) for k in ('root_requests','template_decodes','template_hits','decoded_template_bytes')}

def evaluate(b,pin,inv,keys):
    ex={k:v['sha256'] for k,v in inv.items()}
    factory=lambda:Trace(b,pin,inv,budget=0)
    choice=plan(factory,keys,ex)
    # Only the first three repetitions were used to plan. Measure new
    # sequences, including reverse and interleaved root order.
    trace=tuple(reversed(keys))+tuple(keys[::2])+tuple(keys[1::2])+tuple(reversed(keys))*2
    events,sizes=observe(factory,trace,ex)
    results={}
    for name,c in [('empty',dict(policy='static',budget=0,selected=[])),('lru16',dict(policy='lru',budget=CAP,selected=[])),('selected',choice)]:
        model=History(b,pin,inv,budget=0);model.configure(c);before=model.report()
        for k in trace:need(h(model.restore(k))==ex[k],'heldout_root')
        after=model.report();m=metrics(before,after)
        predicted=simulate(events,sizes,c['policy'],c['budget'],[tuple(k) for k in c['selected']])
        need(all(m[k]==predicted[k] for k in ('template_decodes','template_hits','decoded_template_bytes')),'simulation_exact')
        need(after['resident_bytes']==predicted['resident_bytes'] and after['peak_resident_bytes']==predicted['peak_resident_bytes'],'resident_exact')
        results[name]=dict(**m,resident_bytes=after['resident_bytes'],peak_resident_bytes=after['peak_resident_bytes'])
        model.retire();need(model.report()['resident_bytes']==0,'retirement')
    # No claim that training guarantees every future workload.
    return dict(choice=choice,heldout_requests=len(trace),heldout=results,exact=True,authority=False)
