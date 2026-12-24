"""NIWL-S: finite C60 typed path presentation and learning study.
No external services, model calls, native activation, or canonical changes.
"""
from geometry import PhysicalC60
from random import Random
from collections import defaultdict
from hashlib import sha256
import json, math
G=PhysicalC60()
NODES=tuple(sorted(G.darts))
EDGES=tuple(sorted((x,y) for a,b in G.edges.values() for x,y in ((a,b),(b,a))))
EDGESET=frozenset(EDGES)
NEIGH={a:tuple(b for x,b in EDGES if x==a) for a in NODES}
KINDS=('benign','collision','dynamic')
ARMS=tuple('ABCDEF')
POLICIES=('fixed','active','dependent')
U=(.25,)*4
# Public declarations concern parallel generators, never a measured outcome.
class Normalizer:
 def __init__(self,epoch,kind):
  self.epoch=epoch;self.kind=kind
  self.pairs=((0,2),(1,3),(4,5)) if kind=='dynamic' and epoch==1 else ((0,1),(2,3),(4,5))
  self.n={i:min(p) for p in self.pairs for i in p}
  self.alt={i:i for i in range(6)}
  def root(i):
   while self.alt[i]!=i:i=self.alt[i]
   return i
  for a,b in self.pairs:
   a,b=root(a),root(b);self.alt[max(a,b)]=min(a,b)
  self.alt={i:root(i) for i in range(6)}
 def key(self,t):return t[:2]+(self.n[t[2]],)
 def other(self,t):return t[:2]+(self.alt[t[2]],)
 def display(self,t,obs=0):
  k=t[2]
  return k//2 if self.kind=='benign' else ((k//4) if obs==0 else k%2)
def validate(path):
 if not path:raise ValueError('empty path requires explicit boundary')
 for i,t in enumerate(path):
  if len(t)!=3 or t[:2] not in EDGESET or not 0<=t[2]<6:raise ValueError('not a physical typed generator')
  if i and path[i-1][1]!=t[0]:raise ValueError('boundary mismatch')
 return path
def pathkey(n,path):
 return tuple(n.key(t) for t in validate(path))
def digest(x):return sha256(json.dumps(x,separators=(',',':'),sort_keys=True).encode()).hexdigest()
def addhash(h,x):h.update(json.dumps(x,separators=(',',':'),sort_keys=True).encode()+b'\n')
def structural_audit():
 # Independent equivalence closure by graph reachability, not using normalize.
 errors=0; pairs=0; path_pairs=0; collisions=0; allowed=0
 for kind in KINDS:
  for epoch in range(3):
   n=Normalizer(epoch,kind)
   reach={i:{i} for i in range(6)}
   for i,j in n.pairs:reach[i].add(j);reach[j].add(i)
   for k in range(6):
    for i in range(6):
     if k in reach[i]:reach[i]|=reach[k]
   for a,b in EDGES:
    for i in range(6):
     for j in range(6):
      t=(a,b,i);u=(a,b,j); truth=j in reach[i]
      pairs+=1;allowed+=truth
      errors+=((n.key(t)==n.key(u))!=truth or (n.other(t)==n.other(u))!=truth)
      collisions+=n.display(t)==n.display(u) and not truth
    for c in NEIGH[b]:
     # all two-generator paths: equality is componentwise reachable.
     for i in range(6):
      for j in range(6):
       p=((a,b,i),(b,c,j))
       for k in range(6):
        for l in range(6):
         q=((a,b,k),(b,c,l));truth=(k in reach[i] and l in reach[j])
         path_pairs+=1
         errors+=((pathkey(n,p)==pathkey(n,q))!=truth)
   # all nonmatching endpoint pairs must stay distinct (checked via tuple keys)
 return dict(errors=errors,single_pairs=pairs,two_path_pairs=path_pairs,declared_equivalent=allowed,observer_collisions=collisions)
class Learner:
 def __init__(self,arm,kind):
  self.arm=arm;self.kind=kind;self.epoch=0;self.norms=[Normalizer(e,kind) for e in range(3)];self.n=self.norms[0];self.obs=0;self.rows={};self.archive=[];self.peak=0
 def setepoch(self,epoch):
  self.epoch=epoch;self.n=self.norms[epoch];self.obs=int(self.kind=='dynamic' and epoch==2)
 def key(self,t,x):
  if self.arm in 'AB':
   # Only local observation role, not complete typed endpoints.
   role=int(G.darts[t[0]]==G.darts[t[1]])
   k=(role,self.n.display(t,self.obs))
  elif self.arm=='C':k=t
  elif self.arm=='D':k=t[:2]+(self.n.display(t,self.obs),)
  elif self.arm=='E':k=self.n.key(t)
  else:k=self.n.other(t)
  return ((0 if self.arm=='A' else self.epoch),k,x)
 def row(self,t,x):
  c=self.rows.get(self.key(t,x))
  if c is None:return U
  z=sum(c)+.5
  return tuple((a+.125)/z for a in c)
 def count(self,t,x):return sum(self.rows.get(self.key(t,x),(0,0,0,0)))
 def update(self,t,x,y,record=True):
  if y is None:return
  k=self.key(t,x);c=self.rows.setdefault(k,[0,0,0,0]);c[y]+=1
  if record:self.archive.append((self.epoch,t,x,y))
  self.peak=max(self.peak,len(self.rows))
 def remove(self,t,x,y):
  k=self.key(t,x);c=self.rows[k];c[y]-=1
  if not sum(c):del self.rows[k]
def stepdist(l,t,p):
 if sum(v!=0 for v in p)==1:return l.row(t,p.index(1))
 rs=[l.row(t,i) for i in range(4)]
 return tuple(sum(p[i]*rs[i][j] for i in range(4)) for j in range(4))
def distribution(l,path,x):
 p=tuple(float(i==x) for i in range(4))
 for t in path:p=stepdist(l,t,p)
 return p
def arg(p):return max(range(4),key=p.__getitem__)
def confident(p):return max(p)>=.70
def policy(l,opts,path,x,mode):
 if mode=='fixed':return 0
 reach={}
 p=tuple(float(i==x) for i in range(4))
 for t in path:
  for i in range(4):
   k=l.key(t,i);reach[k]=reach.get(k,0)+p[i]
  p=stepdist(l,t,p)
 def score(o):
  t,i=o;p=l.row(t,i);v=(1-sum(z*z for z in p))/(l.count(t,i)+1.5)**2
  return v if mode=='active' else v*reach.get(l.key(t,i),0)
 return max(range(len(opts)),key=lambda i:score(opts[i]))
def make_map(r):
 if r.random()<.40:return tuple(r.randrange(4) for _ in range(4))
 a=list(range(4));r.shuffle(a);return tuple(a)
class World:
 def __init__(self,seed,kind,n):
  self.kind=kind;self.n=n;self.r=Random(seed+717191);self.maps=[]
  # maps are independent across physical locations and declared classes;
  # benign observation quotient is complete within exact boundary.
  rng=Random(seed+9182)
  for ep in range(3):
   norm=Normalizer(ep,kind);m={}
   for e in EDGES:
    for k in sorted(set(norm.n.values())):
     m[e+(k,)]=make_map(rng)
   if ep and kind!='dynamic':
    # stable environments: no time forced reset; epoch always 0.
    m=self.maps[0]
   self.maps.append(m)
 def epoch(self,t):return (int(t>=self.n*4//10)+int(t>=self.n*8//10)) if self.kind=='dynamic' else 0
 def step(self,ep,t,x):
  # Independent from Python Normalizer: physical law indexed by explicit pairs.
  a,b,k=t
  if self.kind=='dynamic' and ep==1:kk=(0,1,0,1,4,4)[k]
  else:kk=(0,0,2,2,4,4)[k]
  return self.maps[ep][a,b,kk][x]
 def truth(self,ep,path,x):
  for t in path:x=self.step(ep,t,x)
  return x
 def route(self,r,n):
  a=r.choice(NODES);out=[]
  for _ in range(n):
   b=r.choice(NEIGH[a]);out.append((a,b,r.randrange(6)));a=b
  return tuple(out)
 def packet(self,cycle):
  # Independent per cycle RNG: counterfactual action does not change future world.
  r=Random(self.seed*10000019+cycle*7919+491)
  p=self.route(r,r.choice((1,2,2,3)));x=r.randrange(4)
  opts=[(r.choice(p),r.randrange(4)) for _ in range(3)]
  # One unrelated contrast, two targeted opportunities; all arms see same choices.
  opts.append((r.choice(EDGES)+(r.randrange(6),),r.randrange(4)));r.shuffle(opts)
  noise=[(r.random(),r.randrange(4)) for _ in opts]
  return p,x,opts,noise
def face_routes(r):
 # On actual pentagon: direct boundary edge vs complementary 4-edge walk.
 face=r.choice(PENT);i=r.randrange(5);ds=G.faces[face]
 a,b=ds[i],ds[(i+1)%5]
 p=((a,b,r.randrange(6)),)
 q=tuple((ds[(i-j)%5],ds[(i-j-1)%5],r.randrange(6)) for j in range(4))
 return p,q
PENT=tuple(sorted(f for f in G.faces if f.startswith('pentagon:')))
def run(seed,kind,arm,mode,n,trace=None):
 w=World(seed,kind,n);w.seed=seed;l=Learner(arm,kind);h=sha256();oh=sha256()
 sums=defaultdict(float);bins=defaultdict(lambda:[0.,0]);last=None
 def metric(k,v):sums[k]+=v
 for i in range(n):
  ep=w.epoch(i);l.setepoch(ep);p,x,opts,noise=w.packet(i)
  pred=distribution(l,p,x);y=w.truth(ep,p,x)
  b=sum((pred[j]-(j==y))**2 for j in range(4))/2
  metric('brier',b);metric('right',arg(pred)==y);metric('confident_wrong',confident(pred) and arg(pred)!=y);metric('hold',not confident(pred) if arm!='A' else False)
  for k,inc in [('all',True),('last20',i>=n*8//10),('early',i<n*2//10),('after_shift',kind=='dynamic' and n*4//10<=i<n*5//10),('before_shift',kind=='dynamic' and n*3//10<=i<n*4//10)]:
   if inc:bins[k][0]+=b;bins[k][1]+=1
  choice=policy(l,opts,p,x,mode);t,z=opts[choice];v=w.step(ep,t,z);u,j=noise[choice]
  obs=None if u<.05 else j if u<.09 else v
  meta=None;glue=None;iv=None
  if i%25==0:
   # Deliberately evaluate known-vs-unknown semantics, never presented to learner.
   r=Random(seed*8123+i+9271);a,bp=face_routes(r)
   pp=[distribution(l,a,z0) for z0 in range(4)];qq=[distribution(l,bp,z0) for z0 in range(4)]
   truth=any(w.truth(ep,a,z0)!=w.truth(ep,bp,z0) for z0 in range(4))
   # balanced equal and unequal comparisons: alternate certified aliases on same path.
   if i%50==0:
    old=a[0]; pair=next(pr for pr in Normalizer(ep,kind).pairs if old[2] in pr); bp=(old[:2]+(pair[1] if old[2]==pair[0] else pair[0],),)
    qq=[distribution(l,bp,z0) for z0 in range(4)];truth=any(w.truth(ep,a,z0)!=w.truth(ep,bp,z0) for z0 in range(4))
   decision=any(arg(pa)!=arg(pb) for pa,pb in zip(pp,qq));ready=all(confident(vv) for vv in pp+qq)
   metric('glue_n',1);metric('glue_hold',not ready);metric('glue_right',decision==truth);metric('glue_wrong_ready',ready and decision!=truth)
   metric('glue_pos',truth);metric('glue_tp',truth and decision);metric('glue_neg',not truth);metric('glue_tn',not truth and not decision)
   truiv=len({w.truth(ep,a,z0) for z0 in range(4)})==4
   piv=len({arg(vv) for vv in pp})==4
   metric('iv_n',1);metric('iv_right',truiv==piv);metric('iv_hold',not all(confident(vv) for vv in pp));glue=(truth,decision,ready);iv=(truiv,piv)
  if i%100==0 and obs is not None:
   # Before adding the actual observation, forecast decision change under adding it
   # by a single row update; then compare with independent reconstruction from raw archive.
   # Reverse interpretation: effect of withdrawing just-added evidence.
   old=arg(l.row(t,z));l.update(t,z,obs,record=False);new=arg(l.row(t,z));l.remove(t,z,obs)
   # recompute the affected sufficient statistic by scanning original records;
   # no reliance on stored rows or on removal operation.
   key=l.key(t,z);c=[0]*4
   for ee,tt,xx,yy in l.archive:
    if arm!='A' and ee!=ep:continue
    if l.key(tt,xx)==key:c[yy]+=1
   # A ignores epoch but display context can change: reconstruct historical key.
   if arm=='A' and kind=='dynamic' and ep==2:
    c=[0]*4
    for ee,tt,xx,yy in l.archive:
     nn=l.norms[ee];kk=(0,(int(G.darts[tt[0]]==G.darts[tt[1]]),nn.display(tt,int(ee==2))),xx)
     if kk==key:c[yy]+=1
   a0=arg(c);c[obs]+=1;a1=arg(c);real=a0!=a1;forecast=old!=new
   metric('meta_n',1);metric('meta_wrong',real!=forecast);metric('meta_nochange_wrong',real);meta=(forecast,real)
  l.update(t,z,obs);last=(ep,t,z,obs)
  rec=(i,ep,p,x,tuple(round(vv,12) for vv in pred),y,choice,t,z,obs,glue,iv,meta)
  addhash(h,rec);addhash(oh,(i,ep,t,z,obs))
  if trace is not None:trace.write(json.dumps(rec,separators=(',',':'))+'\n')
 sums['observations']=n;sums['valid_observations']=len(l.archive);sums['rows']=len(l.rows);sums['peak_rows']=l.peak
 return dict(seed=seed,kind=kind,arm=arm,policy=mode,cycles=n,trace_digest=h.hexdigest(),observation_digest=oh.hexdigest(),metrics=dict(sums),bins=dict(bins))
