# Unchanged geometry constructor excerpt from NIWL v2 niwl_r1.py blob 823854a997e182afbd547514151e3a748b5b52d7
from types import MappingProxyType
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


