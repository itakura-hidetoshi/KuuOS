"""Root-bound finite C60 experiment wire. No actual higher cell manufactured."""
import hashlib,json
from niwl_r1 import PhysicalC60,ROOT,PHYSICAL_BLOB
from vendor.typed_handoff_adapter import seal
CERTIFICATE="963a4736b4a2ff178cd4c278a850c7298d2e45b3a50539bf3ec0d010e1aff977"
LEAN_BLOB="f63f26eef03b0da6f7d58111f64cbce5c7c3dea4"
LEAN_SHA="e66fcb88132fad842f162ad8d9ecee612211121e5505a31e64c50529c19a2dcf"
def hashobj(x):return hashlib.sha256(seal(x)).hexdigest()
def check(ok,why):
    if not ok:raise ValueError(why)

class Geometry:
    def __init__(self):
        c=PhysicalC60();self.physical=c
        self.sites=tuple(sorted(c.darts))
        self.group=dict(c.darts)
        self.groups={v:tuple(s for s in self.sites if c.darts[s]==v) for v in sorted(set(c.darts.values()))}
        self.roles={}
        for s in self.sites:
            r={}
            for e,(a,b) in c.edges.items():
                if s not in (a,b):continue
                k=0 if e.startswith("cross:") else (1 if b==s else 2)
                check(k not in r,"ambiguous local role")
                r[k]=(b if a==s else a,e,list(c.edge_faces[e]))
            check(set(r)=={0,1,2},"missing C60 role")
            self.roles[s]=[list(r[k]) for k in range(3)]
    def peers(self,s):return tuple(x for x in self.groups[self.group[s]] if x!=s)
    def support(self,s):return self.roles[s]

def apply_ops(pattern,ops):
    check(type(pattern) is int and 0<=pattern<8,"pattern")
    check(type(ops) is list,"ops")
    for x in ops:
        check(type(x) is list and len(x)==2 and type(x[0]) is int and 0<=x[0]<3,"non-local op")
        i,op=x
        if op=="set1":pattern|=1<<i
        elif op=="set0":pattern&=~(1<<i)
        elif op=="flip":pattern^=1<<i
        else:raise ValueError("unknown operation")
    return pattern

def verify_certificate(receipt,source):
    r=dict(receipt);d=r.pop("receipt_digest",None)
    check(d==CERTIFICATE and hashlib.sha256(json.dumps(r,sort_keys=True,separators=(",",":")).encode()).hexdigest()==d,"certificate digest")
    blob=hashlib.sha1(b"blob "+str(len(source)).encode()+b"\0"+source).hexdigest()
    check(blob==r["candidate_blob"]==LEAN_BLOB and hashlib.sha256(source).hexdigest()==r["source_sha256"]==LEAN_SHA,"Lean source identity")
    check(r["base"]==ROOT and r["status"]=="NIWL_R1B_INDEPENDENT_GREEN" and r["actual_mcp_evaluation"] and r["independent_ci"] and not r["native_activation"] and not r["runtime_refinement"],"scope")
    return True

def make_record(g,world,seq,prior,s,initial,ops,value):
    check(s in g.group,"target")
    check(value is None or type(value) is int and value in (0,1),"value")
    d={"root":ROOT,"physical_blob":PHYSICAL_BLOB,"receipt":CERTIFICATE,"lean_blob":LEAN_BLOB,
       "world":world,"sequence":seq,"prior":prior,"target":s,"initial":initial,"ops":ops,
       "pattern":apply_ops(initial,ops),"value":value,"support":g.support(s),
       "physical_support_status":"CHECKED_FINITE","genuine_cell_status":"UNINSTANTIATED",
       "authority":False,"production_activation":False}
    d["digest"]=hashobj(d);return d

def validate_record(g,world,seq,prior,rec):
    check(type(rec) is dict,"record type")
    expected=make_record(g,world,seq,prior,rec.get("target"),rec.get("initial"),rec.get("ops"),rec.get("value"))
    check(expected==rec,"typed packet or ordered digest mismatch")
    return True
