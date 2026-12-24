"""Six fixed finite policies; no access to hidden simulator."""
from random import Random
from math import log2
from copy import deepcopy
from common import Geometry,apply_ops,validate_record,check
MODES=("A","B","C","D","F","R")
def decision(p):return int(p>.5) if abs(p-.5)>=.15 else None
def entropy(p):
    return -sum(x*log2(x) for x in (p,1-p) if x>0)
class Learner:
    def __init__(self,mode,world,public_seed):
        check(mode in MODES,"mode")
        self.mode=mode;self.world=world;self.geo=Geometry()
        self.strict=mode in ("B","D","F","R")
        self.dopool=mode in ("C","D","F","R")
        self.rng=Random(public_seed);self.tables={};self.archives=[];self.history=[]
        self.conflicts=0;self.resets=0;self.meta_counts={};self.meta_total=[0,0]
        # Current direct beliefs, not actual genuine mathematical 2-cells.
    def _entry(self,s,p,exclude):
        if s==exclude:return None
        return self.tables.get(s,{}).get(p)
    def _direct(self,s,p,exclude=None):
        e=self._entry(s,p,exclude)
        if not e:return None
        if self.strict and e["opp"]>0:return .5,"CONFLICT"
        v=e["value"]
        return (.9 if v else .1),"DIRECT"
    def _compatible(self,s,peer,exclude):
        if s==exclude or peer==exclude:return 0,False
        matches=0
        for p in range(8):
            a=self._direct(s,p,exclude);b=self._direct(peer,p,exclude)
            if not a or not b or a[1]!="DIRECT" or b[1]!="DIRECT":continue
            if decision(a[0])!=decision(b[0]):return matches,False
            matches+=1
        return matches,True
    def predict(self,s,p,exclude=None):
        check(s in self.geo.group and type(p) is int and 0<=p<8,"prediction scope")
        d=self._direct(s,p,exclude)
        if d:
            prob,status=d
            return {"p":prob,"status":status,"decision":decision(prob),"donors":[],"direct":True}
        donors=[]
        if self.dopool:
            for peer in self.geo.peers(s):
                v=self._direct(peer,p,exclude)
                if not v or v[1]!="DIRECT":continue
                n,ok=self._compatible(s,peer,exclude)
                if self.strict and not ok:continue
                donors.append((peer,decision(v[0]),n))
        if not donors:prob,status=.5,"NO_DATA"
        elif self.strict and len({d[1] for d in donors})>1:prob,status=.5,"PEER_CONFLICT"
        else:
            if self.strict:
                amp=.25 if any(d[2]>0 for d in donors) else .20
                prob=.5+amp*(2*sum(d[1] for d in donors)/len(donors)-1)
            else:prob=.5+.4*(2*sum(d[1] for d in donors)/len(donors)-1)
            status="PEER_CANDIDATE"
        return {"p":prob,"status":status,"decision":decision(prob),"donors":[d[0] for d in donors],"direct":False}
    def learn(self,rec):
        validate_record(self.geo,self.world,len(self.history)+1,self.history[-1]["digest"] if self.history else "GENESIS",rec)
        self.history.append(deepcopy(rec))
        if self.mode=="F" or rec["value"] is None:return
        s,p,v=rec["target"],rec["pattern"],rec["value"]
        t=self.tables.setdefault(s,{})
        e=t.get(p)
        if e is None:t[p]={"value":v,"opp":0,"n":1};return
        e["n"]+=1
        if v==e["value"]:e["opp"]=0;return
        self.conflicts+=1
        if not self.strict:
            e["value"]=v;return
        e["opp"]+=1
        if e["opp"]>=2:
            # Preserve previous model and its evidence; local scope only.
            self.archives.append((s,len(self.history),deepcopy(t)))
            self.tables[s]={p:{"value":v,"opp":0,"n":1}};self.resets+=1
    def choose(self,s,ops):
        if self.mode=="R":return self.rng.randrange(8)
        scores=[]
        for i in range(8):
            p=apply_ops(i,ops);ans=self.predict(s,p)
            unknown=self._entry(s,p,None) is None
            conflict=ans["status"]=="CONFLICT"
            scores.append((entropy(ans["p"])+.3*unknown+.4*conflict,-i,i))
        return max(scores)[2]
    def meta_features(self,s,p,removed):
        pred=self.predict(s,p)
        # Coarse current observables, not computation of counterfactual response.
        return (pred["status"],len(pred["donors"])>1,removed==s,removed in pred["donors"])
    def meta_predict(self,s,p,removed):
        k=self.meta_features(s,p,removed)
        a,b=self.meta_counts.get(k,[0,0])
        return {"p":(a+1)/(a+b+2),"frequency":(self.meta_total[0]+1)/(sum(self.meta_total)+2)}
    def meta_truth(self,s,p,removed):
        # Counterfactual evaluator using explicit mask, without modifying memory.
        return int(self.predict(s,p)["decision"]!=self.predict(s,p,removed)["decision"])
    def meta_train(self,s,p,removed,z):
        check(type(z) is int and z in (0,1),"meta outcome")
        if self.mode=="F":return
        k=self.meta_features(s,p,removed);a=self.meta_counts.setdefault(k,[0,0])
        a[1-z]+=1;self.meta_total[1-z]+=1
    def stats(self):
        return {"conflicts":self.conflicts,"resets":self.resets,
                "history":len(self.history),"current_entries":sum(len(x) for x in self.tables.values()),
                "archives":len(self.archives),"meta_examples":sum(self.meta_total),
                "last_digest":self.history[-1]["digest"] if self.history else "GENESIS"}
