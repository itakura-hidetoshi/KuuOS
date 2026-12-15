"""R72: dependence-robust sequential obstruction-directed observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research only: fixed hidden response model, two distinct edge observations,
common nonanticipating decision trees. All arithmetic exact. Mixed policies
are private ex ante randomization over deterministic trees, independent of
the hidden model and hypothesis. No global physical law or action authority.
"""
from fractions import Fraction as Q
from itertools import combinations, product
from math import lcm
from collections import Counter

MODES=("FRESH_PRODUCT","SHARED_QUANTILE")
PAIRS=tuple(combinations(range(4),2))
PEN=(Q(0),Q(1,2),Q(1))
FEES=(Q(0),Q(1,64),Q(1,16))
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
def need(x,label):
    if not x:raise ValueError("R72:"+label)
def vec(x):return tuple(map(Q,x))
def ints(v,d):
    a=tuple(x*d for x in v);need(all(x.denominator==1 for x in a),"integer scale")
    return tuple(int(x) for x in a)
def plus(a,b):return (a[0]+b[0],a[1]+b[1])
def addfee(a,f):return (a[0]+f,a[1]+f)
def total(v):
    a=b=0
    for x,y in v:a+=x;b+=y
    return a,b
def slope(v):return v[0]-v[1]
def dot(v,q):return v[0]*q.numerator+v[1]*(q.denominator-q.numerator)
def best(opts,q,sign):
    need(bool(opts),"empty options")
    return min(opts,key=lambda z:(dot(z[0],q),sign*slope(z[0])))
def risk_options(m0,m1,L):
    return tuple((sum(x*y for x,y in zip(m0,row,strict=True)),sum(x*y for x,y in zip(m1,row,strict=True))) for row in L)

class Data:
    """Fixed union-of-support mass arrays derived from certified R71 rows."""
    def __init__(self,c,pr,pp):
        self.ids=c["hypothesis_ids"];self.n=len(self.ids)
        self.w=vec(pr["prior"]);n=self.n
        need(len(self.w)==n and sum(self.w)==1 and min(self.w)>=0 and pp["prior"]==pr["prior"],"prior scope")
        raw=[c["original_scenario"]["tables"]]+[a["tables"] for a in c["alternative_sources"]]
        H=[tuple(vec(t) for t in v) for v in raw]
        lens=self.lens=tuple(map(len,H[0]));self.d=Q(c["distance"])
        need(len(H)==n and len(lens)==4 and all(tuple(map(len,T))==lens for T in H),"table scope")
        self.C=tuple(tuple(sum(abs(x-y) for u,v in zip(a,b,strict=True) for x,y in zip(u,v,strict=True))/2 for b in H) for a in H)
        need(self.C==tuple(vec(t) for t in c["pairwise_tv"]),"loss geometry")
        first=[[tuple(w*T[e][j] for w,T in zip(self.w,H,strict=True)) for j in range(lens[e])] for e in range(4)]
        for e in range(4):
            a=pr["actions"][e];need(a["edge"]==e and len(a["branches"])==lens[e],"first domain")
            for j,m in enumerate(first[e]):
                b=a["branches"][j];z=sum(m)
                need(b["cell"]==j and Q(b["probability"])==z,"first marginal")
                if z:need(vec(b["posterior"])==tuple(x/z for x in m),"first posterior")
                else:need(b["posterior"]==b["mixture"]=="NO_DATA","first zero")
        need([m["model"] for m in pp["models"]]==list(MODES),"models")
        zero=(Q(0),)*n; pair={}
        for i,(e,f) in enumerate(PAIRS):
            maps=[]
            for model in pp["models"]:
                p=model["pairs"][i]
                need(p["edges"]==[e,f] and p["shape"]==[lens[e],lens[f]],"pair domain")
                d={}
                for z in p["positive_histories"]:
                    j,k=z["cells"];m=vec(z["mass"])
                    need(0<=j<lens[e] and 0<=k<lens[f] and (j,k) not in d and len(m)==n and min(m)>=0 and sum(m)==Q(z["probability"])>0,"leaf mass")
                    need(vec(z["posterior"])==tuple(x/sum(m) for x in m),"leaf posterior")
                    d[j,k]=m
                need(len(d)+p["zero_histories"]==lens[e]*lens[f],"zero history coverage")
                for j in range(lens[e]):
                    need(tuple(sum(d.get((j,k),zero)[i] for k in range(lens[f])) for i in range(n))==first[e][j],"first pair marginal")
                for k in range(lens[f]):
                    need(tuple(sum(d.get((j,k),zero)[i] for j in range(lens[e])) for i in range(n))==first[f][k],"second pair marginal")
                maps.append(d)
            pair[e,f]={jk:tuple(d.get(jk,zero) for d in maps) for jk in sorted(set(maps[0])|set(maps[1]))}
        M=lcm(*(x.denominator for x in self.w),*(x.denominator for a in first for b in a for x in b),*(x.denominator for a in pair.values() for b in a.values() for m in b for x in m))
        self.M=M;self.wi=ints(self.w,M)
        self.first=[{j:ints(m,M) for j,m in enumerate(a) if sum(m)} for a in first]
        self.pair={ef:{jk:(ints(a,M),ints(b,M)) for jk,(a,b) in d.items()} for ef,d in pair.items()}
        self.union_count=sum(map(len,self.pair.values()))
        self.zero_both=sum(lens[e]*lens[f]-len(self.pair[e,f]) for e,f in PAIRS)
        self.exclusive=sum(sum(a)==0 or sum(b)==0 for d in self.pair.values() for a,b in d.values())

class Game:
    def __init__(self,D,penalty,fee):
        self.D=D
        L=tuple(tuple(x+(penalty*D.d if i==0 else 0) for x in row) for i,row in enumerate(D.C))
        self.scale=lcm(fee.denominator,*(x.denominator for row in L for x in row))
        L=tuple(ints(row,self.scale) for row in L)
        self.den=D.M*self.scale;self.fee=int(fee*self.scale)
        self.stop=risk_options(D.wi,D.wi,L)
        self.first=[{j:(sum(m),risk_options(m,m,L)) for j,m in a.items()} for a in D.first]
        self.second={(e,j,f):{} for e in range(4) for j in self.first[e] for f in range(4) if e!=f}
        for (e,f),d in D.pair.items():
            for (j,k),(a,b) in d.items():
                z=risk_options(a,b,L);self.second[e,j,f][k]=z;self.second[f,k,e][j]=z
        self.calls=0
    def label(self,options,q,sign):return best([(v,i) for i,v in enumerate(options)],q,sign)
    def oracle(self,q,sign,scope):
        need(0<=q<=1 and sign in (-1,0,1) and scope in ("ADAPTIVE","FIXED"),"oracle input")
        self.calls+=1
        stop,review=self.label(self.stop,q,sign)
        roots=[(stop,dict(edge=-1,label=review),"STOP")]
        for e in range(4):
            br={}
            for j,(mass,options) in self.first[e].items():
                v,a=self.label(options,q,sign)
                choices=[(v,[j,-1,a])]
                for f in range(4):
                    if e==f:continue
                    leaves=[(k,*self.label(o,q,sign)) for k,o in self.second[e,j,f].items()]
                    z=addfee(total(v for _,v,_ in leaves),mass*self.fee)
                    choices.append((z,[j,f,[[k,a] for k,_,a in leaves]]))
                br[j]=choices
            if scope=="ADAPTIVE":
                opts=[best(v,q,sign) for v in br.values()]
                z=addfee(total(v for v,_ in opts),self.fee*self.D.M)
                roots.append((z,dict(edge=e,branches=[b for _,b in opts]),"EDGE_"+str(e)))
            else:
                opts=[v[0] for v in br.values()]
                z=addfee(total(v for v,_ in opts),self.fee*self.D.M)
                roots.append((z,dict(edge=e,branches=[b for _,b in opts]),"EDGE_"+str(e)))
                for f in range(e+1,4):
                    opts=[next(o for o in v if o[1][1]==f) for v in br.values()]
                    z=addfee(total(v for v,_ in opts),self.fee*self.D.M)
                    roots.append((z,dict(edge=e,branches=[b for _,b in opts]),"PAIR_%d_%d"%(e,f)))
        ans=best([(v,(p,a)) for v,p,a in roots],q,sign)
        rootlabels=[a for v,_,a in roots if dot(v,q)==dot(ans[0],q)]
        if scope=="FIXED":
            order=["STOP"]+["EDGE_"+str(e) for e in range(4)]+["PAIR_%d_%d"%(e,f) for e,f in PAIRS]
            rootlabels=sorted(rootlabels,key=order.index)
        return ans[0],ans[1][0],rootlabels
    def eval_policy(self,p,scope):
        e=p["edge"]
        if e==-1:
            need(set(p)=={"edge","label"} and type(p["label"]) is int and 0<=p["label"]<len(self.stop),"stop policy")
            return self.stop[p["label"]]
        need(set(p)=={"edge","branches"} and type(e) is int and 0<=e<4,"root policy")
        bs=p["branches"]
        need([b[0] for b in bs]==list(self.first[e]),"first history policy domain")
        if scope=="FIXED":need(len(set(b[1] for b in bs))==1,"fixed sequence")
        v=(self.fee*self.D.M,)*2
        for j,f,a in bs:
            mass,opts=self.first[e][j]
            if f==-1:
                need(type(a) is int and 0<=a<len(opts),"first decision")
                v=plus(v,opts[a]);continue
            need(type(f) is int and 0<=f<4 and f!=e,"second observation")
            dd=self.second[e,j,f]
            need([z[0] for z in a]==list(dd),"second history policy domain")
            for k,i in a:
                need(type(i) is int and 0<=i<len(dd[k]),"terminal decision")
                v=plus(v,dd[k][i])
            v=addfee(v,mass*self.fee)
        return v
    def make_cert(self,q,a,b=None):
        # Opposite slopes at an interior saddle; at endpoints a pure optimum suffices.
        if b is None:
            policies=[a];weights=[Q(1)]
        else:
            da=slope(a[0]);db=slope(b[0])
            need(da<0<db,"opposite slopes")
            weights=[Q(db,db-da),Q(-da,db-da)];policies=[a,b]
        v=tuple(sum(w*t[0][i] for w,t in zip(weights,policies,strict=True)) for i in range(2))
        val=Q(dot(a[0],q),q.denominator)
        return dict(q=str(q),value=str(val/self.den),risk=[str(x/self.den) for x in v],components=[dict(weight=str(w),policy=t[1],risk=[str(Q(x,self.den)) for x in t[0]]) for w,t in zip(weights,policies,strict=True)])
    def verify(self,cert,scope):
        q=Q(cert["q"]);v=Q(cert["value"]);need(0<=q<=1,"dual simplex")
        comp=cert["components"];need(1<=len(comp)<=2,"support bound")
        weights=vec([c["weight"] for c in comp]);need(min(weights)>0 and sum(weights)==1,"primal simplex")
        rr=[]
        for c in comp:
            z=self.eval_policy(c["policy"],scope);r=tuple(Q(x,self.den) for x in z)
            need(r==vec(c["risk"]) and q*r[0]+(1-q)*r[1]==v,"complementary slackness")
            rr.append(r)
        risk=tuple(sum(w*r[i] for w,r in zip(weights,rr,strict=True)) for i in range(2))
        need(risk==vec(cert["risk"]) and max(risk)==v,"primal upper bound")
        lower=self.oracle(q,0,scope)[0]
        need(Q(dot(lower,q),q.denominator*self.den)==v,"Bellman dual lower bound")
        return v
    def robust(self,scope):
        a=self.oracle(Q(0),1,scope)
        b=self.oracle(Q(1),-1,scope)
        if slope(a[0])<=0:
            cert=self.make_cert(Q(0),a)
        elif slope(b[0])>=0:
            cert=self.make_cert(Q(1),b)
        else:
            lo,hi=Q(0),Q(1);cert=None
            # Supporting lines of a finite concave lower envelope. Every
            # nonterminal query inserts a new line and shrinks the bracket.
            # Resource exhaustion is a failure, never a numerical answer.
            for _ in range(4096):
                sa,sb=slope(a[0]),slope(b[0])
                q=Q(b[0][1]-a[0][1],sa-sb)
                need(lo<q<hi,"strict intersection bracket")
                u=self.oracle(q,1,scope);v=self.oracle(q,-1,scope)
                need(dot(u[0],q)==dot(v[0],q),"tie extreme values")
                su,sv=slope(u[0]),slope(v[0]);need(su<=sv,"slope order")
                if su==0:cert=self.make_cert(q,u);break
                if sv==0:cert=self.make_cert(q,v);break
                if su<0<sv:cert=self.make_cert(q,u,v);break
                if su>0:a=u;lo=q
                elif sv<0:b=v;hi=q
                else:raise ValueError("slope classification")
            need(cert is not None,"exact envelope resource limit")
        self.verify(cert,scope)
        return cert

def case(c,old):
    need(c["scenario_id"]==old["scenario_id"] and c["hypothesis_ids"]==old["hypothesis_ids"] and c["distance"]==old["distance"],"case alignment")
    rows=[];coverage=[]
    for pr,pp in zip(c["priors"],old["priors"],strict=True):
        D=Data(c,pr,pp)
        coverage.append(dict(original_prior=pr["original_prior"],union_positive_histories=D.union_count,zero_both_histories=D.zero_both,one_model_zero_histories=D.exclusive))
        for pen,fee in product(PEN,FEES):
            g=Game(D,pen,fee)
            endpoints=[]
            for k,q in enumerate((Q(1),Q(0))):
                r,_,labels=g.oracle(q,0,"ADAPTIVE")
                value=Q(dot(r,q),q.denominator*g.den)
                p=next(p for p in pp["models"][k]["policies"] if Q(p["penalty"])==pen and Q(p["fee"])==fee)
                need(value==Q(p["adaptive_minimum"]) and labels==p["adaptive_minimizers"],"R71 adaptive endpoint")
                r,_,labs=g.oracle(q,0,"FIXED")
                need(Q(dot(r,q),q.denominator*g.den)==Q(p["fixed_minimum"]) and labs==p["fixed_minimizers"],"R71 fixed endpoint")
                endpoints.append(value)
            q=Q(1,2);r,_,labels=g.oracle(q,0,"ADAPTIVE");mid=Q(dot(r,q),q.denominator*g.den)
            r,_,_=g.oracle(q,0,"FIXED");midfix=Q(dot(r,q),q.denominator*g.den)
            one=next(Q(p["minimum"]) for p in pr["policies"] if Q(p["penalty"])==pen and Q(p["fee"])==fee)
            base=Q(min(v[0] for v in g.stop),g.den)
            a=g.robust("ADAPTIVE");f=g.robust("FIXED");v=Q(a["value"]);vf=Q(f["value"])
            need(max(endpoints)<=v<=vf<=one<=base and sum(endpoints)/2<=mid<=midfix<=one and mid<=v and midfix<=vf,"risk bounds")
            # A malformed primal certificate must not pass.
            tampered=dict(a,risk=[str(v+1),str(v+1)])
            try:g.verify(tampered,"ADAPTIVE")
            except ValueError:pass
            else:raise ValueError("tampered risk accepted")
            rows.append(dict(original_prior=pr["original_prior"],penalty=str(pen),fee=str(fee),known_values=list(map(str,endpoints)),one_value=str(one),stop_value=str(base),equal_prior_value=str(mid),equal_prior_fixed=str(midfix),equal_prior_root_minimizers=labels,adaptive=a,fixed=f,oracle_calls=g.calls,tamper_rejected=True))
    return dict(scenario_id=c["scenario_id"],coverage=coverage,conditions=rows,**FLAGS)

def summarize(rows):
    C=Counter();gap=Q(0);maxrow=None
    for row in rows:
        for p in row["coverage"]:
            for k in ("union_positive_histories","zero_both_histories","one_model_zero_histories"):C[k]+=p[k]
        for t in row["conditions"]:
            C["conditions"]+=1
            a=t["adaptive"];f=t["fixed"];v=Q(a["value"]);vf=Q(f["value"])
            one=Q(t["one_value"]);mid=Q(t["equal_prior_value"]);known=vec(t["known_values"])
            C["robust_strict_two_vs_one"]+=int(v<one)
            C["robust_strict_adaptive_vs_fixed"]+=int(v<vf)
            C["robust_above_known_worst"]+=int(v>max(known))
            C["robust_above_equal_prior"]+=int(v>mid)
            C["adaptive_two_policy_certificates"]+=int(len(a["components"])==2)
            C["fixed_two_policy_certificates"]+=int(len(f["components"])==2)
            C["adaptive_interior_dual"]+=int(0<Q(a["q"])<1)
            C["equal_prior_strict_two_vs_one"]+=int(mid<one)
            C["equal_prior_strict_adaptive_vs_fixed"]+=int(mid<Q(t["equal_prior_fixed"]))
            C["equal_prior_model_information_value"]+=int(mid>sum(known)/2)
            C["certificates_verified"]+=2;C["tamper_rejected"]+=int(t["tamper_rejected"])
            C["oracle_calls"]+=t["oracle_calls"]
            if v-mid>gap:
                gap=v-mid;maxrow=dict(scenario_id=row["scenario_id"],original_prior=t["original_prior"],penalty=t["penalty"],fee=t["fee"],robust_value=str(v),equal_prior_value=str(mid),gap=str(gap))
    need(len(rows)==24 and C["conditions"]==648 and C["certificates_verified"]==1296 and C["tamper_rejected"]==648,"coverage")
    need((C["equal_prior_strict_two_vs_one"],C["equal_prior_strict_adaptive_vs_fixed"],C["equal_prior_model_information_value"])==(341,237,258),"R72 equal prior preflight")
    return dict(cases=len(rows),**C,maximum_robust_equal_prior_gap=str(gap),maximum_gap_case=maxrow)
