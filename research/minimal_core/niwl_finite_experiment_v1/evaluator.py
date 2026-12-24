"""Evaluator-only hidden world. Never imported by the learner child."""
from random import Random
from common import Geometry,make_record,apply_ops,hashobj,ROOT,check
class HiddenWorld:
    def __init__(self,seed):
        self.geo=Geometry()
        self.world_id=hashobj({"generator":"NIWL-FACT-v1","root":ROOT,"seed":seed})
        rng=Random(seed)
        self.base={g:rng.randrange(256) for g in self.geo.groups}
        self.dev={s:(1<<rng.randrange(8) if rng.random()<.20 else 0) for s in self.geo.sites}
        self.tables={s:self.base[self.geo.group[s]]^self.dev[s] for s in self.geo.sites}
        self.drift_groups=rng.sample(list(self.geo.groups),4)
        self.group_flips={g:rng.randrange(1,256) for g in self.drift_groups}
        self.extra_drift={s:1<<rng.randrange(8) for s in rng.sample(list(self.geo.sites),6)}
        self.rng=Random(seed+900000);self.seq=0;self.prior="GENESIS"
        # Context holdout randomly selected independently of truth.
        sched=Random(seed+100000);self.held=tuple(sched.choice(x) for x in self.geo.groups.values())
        self.train=tuple(s for s in self.geo.sites if s not in self.held)
        self.scheduler=Random(seed+200000)
        self.train_order=list(self.train);self.scheduler.shuffle(self.train_order)
        self.drifted=False;self.missing=0;self.corrupt=0
    def target(self,cycle):
        if cycle>120 and cycle%5==0:return self.held[(cycle//5)%12]
        return self.train_order[(cycle-1)%len(self.train_order)]
    def operations(self,cycle):
        if cycle<=800:return []
        i=(cycle//2)%3
        return [[i,"set1"],[i,"flip"]] if cycle%2==0 else [[i,"flip"],[i,"set1"]]
    def _drift(self):
        for s in self.geo.sites:
            if self.geo.group[s] in self.group_flips:self.tables[s]^=self.group_flips[self.geo.group[s]]
            if s in self.extra_drift:self.tables[s]^=self.extra_drift[s]
        self.drifted=True
    def truth(self,s,p):
        check(s in self.tables and type(p) is int and 0<=p<8,"oracle scope")
        return (self.tables[s]>>p)&1
    def observe(self,cycle,s,p,ops):
        check(cycle==self.seq+1,"cycle")
        if cycle==401:self._drift()
        y=self.truth(s,apply_ops(p,ops))
        u,v=self.rng.random(),self.rng.random()
        if cycle>120 and u<(.1 if cycle>=651 else .05):
            y=None;self.missing+=1
        elif cycle>120 and v<(.05 if cycle>=651 else .02):
            y=1-y;self.corrupt+=1
        rec=make_record(self.geo,self.world_id,cycle,self.prior,s,p,ops,y)
        self.prior=rec["digest"];self.seq=cycle
        return rec
