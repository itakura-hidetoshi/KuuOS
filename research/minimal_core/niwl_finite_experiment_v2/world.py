"""Private evaluator world; never imported by learner worker."""
from random import Random
from hashlib import sha256
from pathlib import Path
from common import Geometry,ROOT,PHYSICAL_BLOB,CERTIFICATE,verify_certificate,hashobj
import json
def apply(x,ops):
 for i,o in ops:
  if not 0<=i<60 or o not in (0,1,2):raise ValueError("action")
  if o==0:x&=~(1<<i)
  elif o==1:x|=1<<i
  else:x^=1<<i
 return x
def calc(e,x):
 o=e[0]
 if o==0:return (x>>e[1])&1
 a=calc(e[1],x);b=calc(e[2],x)
 return a^b if o==2 else a&b if o==3 else a|b
def leaves(e):
 return {e[1]} if e[0]==0 else leaves(e[1])|leaves(e[2])
def truth_support(e):
 ids=sorted(leaves(e));rows=[sum(((i>>j)&1)<<k for j,k in enumerate(ids)) for i in range(1<<len(ids))]
 return {j for j in ids if any(calc(e,x)!=calc(e,x^(1<<j)) for x in rows)}
class World:
 def __init__(self,seed,length):
  self.seed=seed;self.length=length
  g=Geometry();r=Random(seed);self.sites=list(g.sites);r.shuffle(self.sites)
  idx={s:i for i,s in enumerate(self.sites)}
  self.roles={idx[s]:[idx[z[0]] for z in g.roles[s]] for s in self.sites}
  self.faces={idx[s]:[z[2] for z in g.roles[s]] for s in self.sites}
  self.targets=sorted(idx[r.choice(list(gr))] for gr in g.groups.values())
  self.id=sha256(f"niwl-v2:{seed}:{length}:{ROOT}".encode()).hexdigest()
  self.rules=[{}, {}, {}]
  for j,t in enumerate(self.targets):
   a,b,c=self.roles[t];u=r.choice([i for i in range(60) if i not in (t,a,b,c)])
   v=lambda i:(0,i)
   def rule(j,a,b,c,u,phase):
    if phase==2:
     # Novel depth-four shapes; actual dependencies may include nonlocal windows.
     return (3 if j%2 else 4,(2,v(a),v(u)),(4 if j%2 else 3,v(b),v(c)))
    return ((3 if j%2 else 4),(2,v(a),v(b)),v(c if j%3 else u))
   self.rules[0][t]=rule(j,a,b,c,u,0)
   self.rules[1][t]=rule(j+1,a,u,c,b,1) if j%2==0 else self.rules[0][t]
   remote=r.sample([i for i in range(60) if i not in (t,a,b,c,u)],2)
   self.rules[2][t]=rule(j,a,b,remote[0],remote[1],2)
  self.supports=[{t:truth_support(e) for t,e in p.items()} for p in self.rules]
 def manifest(self,level):
  if level==0:meta={}
  elif level==1:meta={str(k):sorted(v) for k,v in self.roles.items()}
  elif level==2:meta={str(k):[{'peer':v,'role':j,'face_sizes':[5 if str(f).startswith('pent') else 6 for f in self.faces[k][j]]} for j,v in enumerate(vs)] for k,vs in self.roles.items()}
  else:raise ValueError("disclosure")
  return dict(id=self.id,root=ROOT,physical_blob=PHYSICAL_BLOB,receipt=CERTIFICATE,n=60,targets=self.targets,meta=meta)
 def phase(self,cycle):return 0 if cycle<=self.length*4//10 else 1 if cycle<=self.length*8//10 else 2
 def support(self,t,phase):return self.supports[phase][t]
 def truth(self,t,x,phase):return calc(self.rules[phase][t],x)
 def options(self,r):
  x=r.getrandbits(60);i=r.randrange(60);j=r.randrange(60)
  return x,[[],[[i,1],[i,2]],[[i,2],[i,1]],[[j,2]]]
 def observed(self,t,x,phase,r):
  value=self.truth(t,x,phase)
  if r.random()<.05:return None
  return value^int(r.random()<.04)
def verify_vendor():
 p=Path(__file__).parent/'vendor'
 return verify_certificate(json.loads((p/'R1b_R4_receipt.json').read_text()),(p/'NIWLTypedObservationR1b.lean').read_bytes())
