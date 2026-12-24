"""Generic bounded structure induction. No evaluator imports or hidden labels."""
from collections import Counter
from random import Random
from heapq import nsmallest
import math
def evaluate(e,x):
 o=e[0]
 if o==0:return (x>>e[1])&1
 if o==1:return e[1]
 if o==5:return 1-evaluate(e[1],x)
 a=evaluate(e[1],x);b=evaluate(e[2],x)
 return a^b if o==2 else a&b if o==3 else a|b
def variables(e):
 if e[0]==0:return {e[1]}
 if e[0]==1:return set()
 if e[0]==5:return variables(e[1])
 return variables(e[1])|variables(e[2])
def shape(e):
 if e[0]==0:return 'x'
 if e[0]==1:return 'c'
 if e[0]==5:return 'N'+shape(e[1])
 a,b=sorted((shape(e[1]),shape(e[2])))
 return str(e[0])+'('+a+','+b+')'
def vals(e,bits,mask):
 o=e[0]
 if o==0:return bits[e[1]]
 if o==1:return mask if e[1] else 0
 if o==5:return mask^vals(e[1],bits,mask)
 a=vals(e[1],bits,mask);b=vals(e[2],bits,mask)
 return a^b if o==2 else a&b if o==3 else a|b
class Model:
 def __init__(self,n,mode,neighbors,role):
  self.n=n;self.mode=mode;self.strict=mode in ('B','D','R');self.do=mode in ('C','D','R')
  self.neighbors=set(neighbors) if mode!='G' else set()
  self.role_map={z['peer']:z['role'] for z in (role or []) if isinstance(z,dict)} if mode!='G' else {}
  self.rows=[];self.archive=[];self.recent=[];self.best=(1,0);self.ensemble=[];self.error=.5;self.total=0;self.resets=0;self.last_fit=0
 def add(self,x,y):
  if y is None:return
  p=self.prob(x)
  self.recent.append(int((p>.5)!=bool(y)) if abs(p-.5)>.2 else 0);self.recent=self.recent[-16:]
  if self.strict and self.total>=48 and len(self.rows)>=32 and sum(self.recent)>=10:
   self.archive.append(tuple(self.rows[:-12]));self.rows=self.rows[-12:];self.resets+=1;self.recent=[];self.ensemble=[];self.last_fit=0
  self.rows.append((x,y));self.total+=1
  if len(self.rows)>128:
   if self.strict:self.archive.append((self.rows[0],))
   self.rows=self.rows[-128:]
 def due(self):
  return len(self.rows)>=6 and (not self.ensemble or self.total-self.last_fit>=24)
 def fit(self,templates):
  if not self.rows:return
  N=len(self.rows);mask=(1<<N)-1
  bits=[0]*self.n;y=0
  for j,(x,z) in enumerate(self.rows):
   y|=z<<j
   for i in range(self.n):bits[i]|=((x>>i)&1)<<j
  # Cost in errors + fixed description-length penalty. Metadata is weak prior, never hard truth.
  near=self.neighbors;prior=[0 if not near or i in near else .30 for i in range(self.n)]
  bonus=templates if self.do else {}
  for i,k in self.role_map.items():prior[i]-=min(.45,.15*bonus.get('role:'+str(k),0))
  pool=[];i_d=0
  def add(e,b,complexity,pen,sh):
   nonlocal i_d
   err=(b^y).bit_count();inv=err>N//2
   if inv:e=(5,e);err=N-err;b=mask^b;sh='N'+sh
   cost=err+complexity*(.7 if self.mode!='G' else 1.0)+pen-min(1.5,.5*bonus.get(sh,0))
   i_d+=1;pool.append((cost,i_d,e,b,err,complexity,pen,sh))
  add((1,0),0,0,0,'c')
  for i,b in enumerate(bits):add((0,i),b,1,prior[i],'x')
  if self.mode!='F':
   for i,a in enumerate(bits):
    for j in range(i+1,self.n):
     b=bits[j];p=prior[i]+prior[j]
     for o,z in ((2,a^b),(3,a&b),(4,a|b)):add((o,(0,i),(0,j)),z,2,p,str(o)+'(x,x)')
   for depth in (3,4):
    beam=nsmallest(8,[z for z in pool if z[5]==depth-1])
    for _,_,e,a,_,_,p,sh in beam:
     used=variables(e)
     for j,b in enumerate(bits):
      if j in used:continue
      for o,z in ((2,a^b),(3,a&b),(4,a|b)):add((o,e,(0,j)),z,depth,p+prior[j],str(o)+'('+','.join(sorted((sh,'x')))+')')
    # balanced 4-leaf compositions drawn from inferred pair beam, not a given formula list
    if depth==4:
     pair=nsmallest(12,[z for z in pool if z[5]==2])
     for i,(_,_,e,a,_,_,p,s) in enumerate(pair):
      used=variables(e)
      for _,_,f,b,_,_,q,t in pair[i+1:]:
       if used&variables(f):continue
       for o,z in ((2,a^b),(3,a&b),(4,a|b)):add((o,e,f),z,4,p+q,str(o)+'('+','.join(sorted((s,t)))+')')
  ranked=nsmallest(16,pool)
  self.best=ranked[0][2];self.error=(ranked[0][4]+1)/(N+2)
  self.ensemble=[(v[2],(v[4]+1)/(N+2)) for v in ranked if v[0]<=ranked[0][0]+(1.5 if self.strict else 0)]
  if not self.strict:self.ensemble=self.ensemble[:1]
  self.last_fit=self.total
 def prob(self,x):
  if not self.ensemble:return .5
  return sum((1-q if evaluate(e,x) else q) for e,q in self.ensemble)/len(self.ensemble)
 def snapshot(self):
  return {'formula':self.best,'support':sorted(variables(self.best)),'shape':shape(self.best),'n':len(self.rows),'total':self.total,'error':self.error,'resets':self.resets,'archive':sum(map(len,self.archive)),'ensemble':len(self.ensemble)}
class Agent:
 def __init__(self,manifest,mode):
  if set(manifest)!={'id','root','physical_blob','receipt','n','targets','meta'}:raise ValueError('manifest')
  from common import ROOT,PHYSICAL_BLOB,CERTIFICATE
  if (manifest['root'],manifest['physical_blob'],manifest['receipt'])!=(ROOT,PHYSICAL_BLOB,CERTIFICATE):raise ValueError('root')
  self.mode=mode;self.id=manifest['id'];self.targets=manifest['targets'];self.r=Random(90481);self.models={};self.last={};self.seq=0;self.prior='GENESIS'
  for t in self.targets:
   meta=manifest['meta'].get(str(t),[])
   neighbors=[z['peer'] if isinstance(z,dict) else z for z in meta]
   self.models[t]=Model(manifest['n'],mode,neighbors,meta);self.last[t]=0
 def templates(self,exclude):
  # Count only learned, sufficiently supported and locally low-error templates from other contexts.
  out=Counter()
  for t,m in self.models.items():
   if t!=exclude and m.do and m.total>=24 and m.error<.18:
    out[shape(m.best)]+=1
    for i in variables(m.best):
     if i in m.role_map:out['role:'+str(m.role_map[i])]+=1
  return out
 def choose(self,x,actions):
  def transform(x,ops):
   for i,o in ops:x=(x&~(1<<i)) if o==0 else (x|(1<<i)) if o==1 else (x^(1<<i))
   return x
  if self.mode=='R':return [self.r.choice(self.targets),self.r.randrange(len(actions))]
  opts=[transform(x,o) for o in actions]
  # Round-robin fair coverage with bounded uncertainty priority, same options and budget.
  scores=[]
  for t,m in self.models.items():
   for i,z in enumerate(opts):
    p=m.prob(z);score=(self.seq-self.last[t])/len(self.targets)+(.5-abs(p-.5))
    if m.do and actions[i] and actions[i][0][0] in variables(m.best):score+=.1
    scores.append((score,self.r.random(),t,i))
  _,_,t,i=max(scores);return [t,i]
 def learn(self,r):
  from common import hashobj
  d=dict(r);sig=d.pop('digest')
  if sig!=hashobj(d) or d['id']!=self.id or d['seq']!=self.seq+1 or d['prior']!=self.prior:raise ValueError('lineage')
  x=d['initial']
  for i,o in d['ops']:x=(x&~(1<<i)) if o==0 else (x|(1<<i)) if o==1 else (x^(1<<i))
  if x!=d['x'] or d['value'] not in (None,0,1):raise ValueError('witness')
  self.seq+=1;self.prior=sig;t=d['t'];self.last[t]=self.seq
  m=self.models[t];m.add(x,d['value'])
  if m.due():m.fit(self.templates(t))
 def predict(self,items):return [self.models[t].prob(x) for t,x in items]
 def meta(self,t,items,drop):
  # Forecast using the existing candidate ensemble reweighted on retained rows; actual scratch re-search only after forecast is frozen.
  m=self.models[t];keep=m.rows[:-drop] if drop else m.rows[:]
  cand=m.ensemble
  if cand and keep:
   ranked=sorted(((sum(evaluate(e,x)!=y for x,y in keep),i,e) for i,(e,q) in enumerate(cand)))
   err,_,e=ranked[0];q=(err+1)/(len(keep)+2)
   forecast=[abs((1-q if evaluate(e,x) else q)-m.prob(x))>=.2 for x in items]
  else:forecast=[False]*len(items)
  shadow=Model(m.n,m.mode,m.neighbors,[{'peer':i,'role':k} for i,k in m.role_map.items()]);shadow.rows=keep[:];shadow.total=len(keep);shadow.fit(self.templates(t))
  actual=[abs(shadow.prob(x)-m.prob(x))>=.2 for x in items]
  return {'forecast':forecast,'actual':actual,'drop':drop}
