"""NIWL R1: strictly-scoped, non-effect finite research adapter.
Physical incidence translated from pinned Kuu/F112/Physical.lean; NOT a
Lean/Python refinement certificate or a live Central Core Native interface.
"""
from dataclasses import dataclass
from hashlib import sha256
from types import MappingProxyType
from vendor.typed_handoff_adapter import seal

ROOT="35d99a7f0c4662e150483456cac0b2713e78ebcf"
PHYSICAL_BLOB="26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39"
HANDOFF_BLOB="2bb836f8c4970adc56c27d18b465452046af6093"

def label(name,i): return f"{name}:{i%5}"
def dart(side,edge): return side+":"+edge
def face(kind,cell): return kind+":"+cell

class PhysicalC60:
    """Exactly labelled original darts, cross/around edges, pentagon/hexagon sites.
    Two independent incidence derivations below use the explicit constructor
    formula and triangle membership. The finite implementation is checked,
    but has not been formally refined to the Lean source.
    """
    def __init__(self):
        vs=("north","south")+tuple(label(k,i) for k in ("upper","lower") for i in range(5))
        orig={}; triangles={}; incident={}
        for i in range(5):
            u,l=label("upper",i),label("lower",i)
            n,s,ur,lr,ca,cs=(label(k,i) for k in ("northSpoke","southSpoke","upperRing","lowerRing","crossAligned","crossShifted"))
            orig.update({n:("north",u),s:("south",l),ur:(u,label("upper",i+1)),
                lr:(l,label("lower",i+1)),ca:(u,l),cs:(label("upper",i+1),l)})
            triangles.update({label("top",i):(n,ur,label("northSpoke",i+1)),
                label("bottom",i):(s,lr,label("southSpoke",i+1)),
                label("beltUpper",i):(ur,cs,ca),
                label("beltLower",i):(cs,lr,label("crossAligned",i+1))})
            incident.update({u:(dart("second",n),dart("first",ur),dart("first",ca),
                    dart("first",label("crossShifted",i-1)),dart("second",label("upperRing",i-1))),
                l:(dart("second",s),dart("first",lr),dart("second",cs),dart("second",ca),
                    dart("second",label("lowerRing",i-1)))})
        incident.update({p:tuple(dart("first",label(k,i)) for i in range(5))
                         for p,k in (("north","northSpoke"),("south","southSpoke"))})
        darts={dart(side,e):v[j] for e,v in orig.items() for j,side in enumerate(("first","second"))}
        faces={face("pentagon",v):incident[v] for v in vs}
        faces.update({face("hexagon",t):tuple(dart(side,e) for e in es for side in ("first","second"))
                      for t,es in triangles.items()})
        edges={face("cross",e):(dart("first",e),dart("second",e)) for e in orig}
        ef={}
        for i in range(5):
            for name,ts in (
                ("northSpoke", (label("top",i),label("top",i-1))),
                ("southSpoke", (label("bottom",i),label("bottom",i-1))),
                ("upperRing", (label("top",i),label("beltUpper",i))),
                ("lowerRing", (label("bottom",i),label("beltLower",i))),
                ("crossAligned", (label("beltUpper",i),label("beltLower",i-1))),
                ("crossShifted", (label("beltUpper",i),label("beltLower",i)))):
                ef[face("cross",label(name,i))]=tuple(face("hexagon",t) for t in ts)
        for v,ds in incident.items():
            for s in range(5):
                e=f"around:{v}:{s}"
                edges[e]=(ds[s],ds[(s+1)%5])
                if v in ("north","south"):
                    t=label("top" if v=="north" else "bottom",s)
                else:
                    kind,i=v.split(":");i=int(i)
                    if kind=="upper":
                        t=(label("top",i),label("beltUpper",i),label("beltLower",i-1),
                           label("beltUpper",i-1),label("top",i-1))[s]
                    else:
                        t=(label("bottom",i),label("beltLower",i),label("beltUpper",i),
                           label("beltLower",i-1),label("bottom",i-1))[s]
                ef[e]=(face("pentagon",v),face("hexagon",t))
        # Verify actual memberships, not just cardinalities.
        if any(set(ds)!=set(d for d,vv in darts.items() if vv==v) for v,ds in incident.items()):
            raise ValueError("incidentDart differs from original endpoint")
        for e,ds in edges.items():
            by_membership={f for f,fd in faces.items() if all(d in fd for d in ds)}
            if by_membership!=set(ef[e]) or len(ef[e])!=2:
                raise ValueError("edge incidence mismatch:"+e)
        if (len(darts),len(edges),len(faces))!=(60,90,32):raise ValueError("counts")
        self.darts=MappingProxyType(darts)
        self.edges=MappingProxyType(edges)
        self.faces=MappingProxyType(faces)
        self.edge_faces=MappingProxyType(ef)
        self.flags=tuple((d,e,f) for e,ds in edges.items() for d in ds for f in ef[e])
        self.sites=frozenset(darts)|frozenset(edges)|frozenset(faces)

    def incident(self,s,t):
        if s not in self.sites or t not in self.sites:return False
        if s==t:return True
        if s in self.darts:
            return s in self.edges.get(t,()) or s in self.faces.get(t,())
        return s in self.edges and t in self.edge_faces.get(s,())

@dataclass(frozen=True)
class Observation:
    root:str
    world:str
    origin_id:str
    site:str
    cardinality:int
    value:int

@dataclass(frozen=True)
class Step:
    source:str
    target:str
    table:tuple[int,...]
    evidence_id:str
    def valid(self,n):
        return (type(self.table) is tuple and len(self.table)==n
            and all(type(y) is int and 0<=y<n for y in self.table)
            and type(self.evidence_id) is str and bool(self.evidence_id.strip()))
    def recover_signal(self,y):
        # A signal bijection, NOT a geometric inverse or permission to traverse backward.
        n=len(self.table)
        if not self.valid(n) or type(y) is not int or not 0<=y<n:return None
        if len(set(self.table))!=n:return None
        return self.table.index(y)

@dataclass(frozen=True)
class Candidate:
    origin:Observation
    steps:tuple[Step,...]=()
    @staticmethod
    def start(c,o):
        if type(o) is not Observation or o.root!=ROOT or o.site not in c.sites or not all(
            type(s) is str and s.strip() for s in (o.world,o.origin_id)):
            raise ValueError("origin scope")
        if not(type(o.cardinality) is int and o.cardinality>0 and type(o.value) is int and 0<=o.value<o.cardinality):
            raise ValueError("origin signal")
        return Candidate(o)
    def replay(self,c):
        Candidate.start(c,self.origin)
        if type(self.steps) is not tuple:raise ValueError("immutable steps")
        s=self.origin.site;v=self.origin.value
        for i,step in enumerate(self.steps):
            if type(step) is not Step or step.source!=s or not c.incident(s,step.target) or not step.valid(self.origin.cardinality):
                raise ValueError(f"invalid typed comparison at {i}")
            s=step.target;v=step.table[v]
        return s,v
    @property
    def site(self): return self.replay(PhysicalC60())[0]
    @property
    def value(self): return self.replay(PhysicalC60())[1]
    def advance(self,c,step):
        p=Candidate(self.origin,self.steps+(step,))
        p.replay(c)
        return p
    def trace(self):
        # Canonical original R3 seal accepts JSON only; do not erase provenance.
        return {"schema":"NIWL_R1_finite_trace","origin":dict(self.origin.__dict__),
                "steps":[{"source":s.source,"target":s.target,"table":list(s.table),"evidence_id":s.evidence_id} for s in self.steps]}
    @property
    def digest(self): return sha256(seal(self.trace())).hexdigest()
    def proposal(self):
        s,v=self.replay(PhysicalC60())
        return {"schema":"NIWL_R1_non_effect_observation_proposal","status":"CANDIDATE_ONLY",
                "source_root":ROOT,"physical_blob":PHYSICAL_BLOB,"original_handoff_blob":HANDOFF_BLOB,
                "scope":{"world":self.origin.world,"site":s},"signal":v,
                "candidate_digest":self.digest,"trace":self.trace(),"current_phase":"observe","next_phase":"verify",
                "observation_not_capability":True,"current_native_execution_eligibility":"HOLD",
                "native_promotion":"HOLD","production_resource_policy":"HOLD",
                "authority":False,"execution_permission":False,"production_activation":False,
                "formal_refinement":"NO_DATA","native_handoff_executed":False}

def compare(a,b):
    geo=PhysicalC60()
    x,y=a.replay(geo),b.replay(geo)
    if (a.origin.root,a.origin.world,a.origin.cardinality,x[0])!=(b.origin.root,b.origin.world,b.origin.cardinality,y[0]):
        return "NO_DATA_SCOPE"
    if x[1]!=y[1]:return "DIFFERENT_SHADOW"
    if a.digest==b.digest:return "SAME_TRACE"
    return "SAME_SHADOW_DIFFERENT_TRACE"

def _check_bits(*xs):
    if any(type(x) is not int or not 0<=x<8 for x in xs):raise ValueError("3-bit finite signal/mask")
def split_memory(x,A,B):
    _check_bits(x,A,B)
    return x&A&B, x&(7^A), x&A&(7^B)
def forget_extra(x,A,B):
    y,o,z=split_memory(x,A,B);return y|o
def safe_forget(A,B,watchers):
    _check_bits(A,B)
    # This checks only the explicitly supplied complete finite observers. No actual deletion.
    return all(w(forget_extra(x,A,B))==w(x) for w in watchers for x in range(8))
def overlap_ok(A,B,a,b):
    _check_bits(A,B,a,b)
    if a&A or b&B:raise ValueError("not a Lost record")
    return ((a^b)&(7^A)&(7^B))==0

# Plan is an immutable tagged tree. Relation returns COMPLETE allowed responses
# for the given finite candidate; an absent response is a failure, not a success.
def bounded_plan(states,questions,rel,goal,depth):
    if type(depth) is not int or depth<0:raise ValueError("depth")
    if not states:return None
    target=goal(states[0])
    if all(goal(x)==target for x in states):return ("done",target)
    if depth==0:return None
    for q in questions:
        rs=[tuple(rel(q,x)) for x in states]
        if any(not r for r in rs):continue
        branches=[]
        for r in dict.fromkeys(y for row in rs for y in row):
            child=tuple(x for x,ys in zip(states,rs) if r in ys)
            p=bounded_plan(child,questions,rel,goal,depth-1)
            if p is None:break
            branches.append((r,p))
        else:return ("ask",q,tuple(branches))
    return None

def check_plan(p,x,rel,goal):
    if p is None:return False
    if p[0]=="done":return p[1]==goal(x)
    if p[0]!="ask":return False
    responses=tuple(rel(p[1],x));branches=dict(p[2])
    return bool(responses) and all(r in branches and check_plan(branches[r],x,rel,goal) for r in responses)
