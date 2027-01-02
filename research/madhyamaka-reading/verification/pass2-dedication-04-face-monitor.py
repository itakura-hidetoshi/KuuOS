from collections import defaultdict, deque, Counter
from itertools import combinations

def incidence():
    def a(v,i): return ("A",v,i%5)
    def c(e,i): return ("C",e,i%5)
    faces={}
    for v,s in [("N",-1),("S",1)]+[(f"U{i}",1) for i in range(5)]+[(f"L{i}",-1) for i in range(5)]:
        faces[v]=[(a(v,i),s) for i in range(5)]
    for i in range(5):
        j=(i+1)%5; u=f"U{i}"; uj=f"U{j}"; l=f"L{i}"; lj=f"L{j}"
        faces[f"T{i}"]=[(a("N",i),1),(c("n",j),1),(a(uj,4),-1),(c("u",i),-1),(a(u,0),-1),(c("n",i),-1)]
        faces[f"B{i}"]=[(a("S",i),-1),(c("s",j),-1),(a(lj,4),1),(c("l",i),1),(a(l,0),1),(c("s",i),1)]
        faces[f"A{i}"]=[(a(u,1),-1),(c("a",i),-1),(a(l,2),1),(c("x",i),1),(a(uj,3),-1),(c("u",i),1)]
        faces[f"D{i}"]=[(a(uj,2),-1),(c("a",j),1),(a(lj,3),1),(c("l",i),-1),(a(l,1),1),(c("x",i),-1)]
    return faces

def flux(faces,field):
    return {f:sum(s*field.get(e,0) for e,s in row) for f,row in faces.items()}

def recover(readings, face_ids, conservation_verified):
    # Only this exact scalar flux question; never grants authority.
    if not set(readings)<=set(face_ids):
        return "HOLD",None
    if any(v!=0 for v in readings.values()):
        return "NONFLAT",None
    if len(readings)==len(face_ids):
        return "FLAT",dict(readings)
    if not conservation_verified or len(readings)!=len(face_ids)-1:
        return "HOLD",None
    missing=next(iter(set(face_ids)-set(readings)))
    return "FLAT",{**readings,missing:-sum(readings.values())}

def run():
    faces=incidence(); ends=defaultdict(list)
    for f,row in faces.items():
        for edge,s in row: ends[edge].append((f,s))
    assert len(faces)==32 and len(ends)==90
    graph=defaultdict(list)
    for edge,ends2 in ends.items():
        assert len(ends2)==2
        (u,s),(v,t)=ends2
        assert u!=v and s==-t
        graph[u].append((v,edge,s)); graph[v].append((u,edge,t))
    def route(u,v):
        parent={u:None}; queue=deque([u])
        while queue and v not in parent:
            x=queue.popleft()
            for y,e,s in graph[x]:
                if y not in parent:
                    parent[y]=(x,e,s);queue.append(y)
        assert v in parent
        field={}
        while v!=u:
            v,e,s=parent[v];field[e]=s
        return field
    allfaces=set(faces); base=flux(faces,dict.fromkeys(ends,1))
    assert base["N"]==-5 and sum(base.values())==0
    distances=Counter(); hidden=0; checks=0
    for u,v in combinations(faces,2):
        h=route(u,v); distances[len(h)]+=1
        vals=flux(faces,h)
        assert vals[u]==1 and vals[v]==-1
        observed={f:z for f,z in vals.items() if f not in (u,v)}
        assert all(x==0 for x in observed.values())
        assert recover(observed,allfaces,True)[0]=="HOLD"
        assert recover({f:z for f,z in vals.items() if f!=u},allfaces,True)[0]=="NONFLAT"
        assert recover({f:z for f,z in vals.items() if f!=v},allfaces,True)[0]=="NONFLAT"
        hidden+=1;checks+=5
    for f in faces:
        obs={g:0 for g in faces if g!=f}
        assert recover(obs,allfaces,True)==("FLAT",dict.fromkeys(faces,0))
        assert recover(obs,allfaces,False)[0]=="HOLD"
    # Integral surjection onto zero-sum vectors: build a unit basis rooted at N.
    root="N"; basis=[route(f,root) for f in faces if f!=root]
    desired={f:i-15 for i,f in enumerate(faces) if f!=root}
    desired[root]=-sum(desired.values())
    field=Counter()
    for f,h in zip((f for f in faces if f!=root),basis):
        for e,s in h.items():field[e]+=desired[f]*s
    assert flux(faces,field)==desired
    # Find nonzero closed dual cycle using one edge and a different route.
    u=next(iter(graph)); q=deque([u]); seen={u}; tree=set()
    while q:
        x=q.popleft()
        for y,e,s in graph[x]:
            if y not in seen: seen.add(y);tree.add(e);q.append(y)
    assert len(seen)==32 and len(tree)==31
    chord=next(e for e in ends if e not in tree); (u,s),(v,t)=ends[chord]
    parent={u:None};q=deque([u])
    while q and v not in parent:
        x=q.popleft()
        for y,e,sign in graph[x]:
            if e in tree and y not in parent:
                parent[y]=(x,e,sign);q.append(y)
    z=v; cycle={chord:-s}
    while z!=u:
        z,e,sign=parent[z];cycle[e]=sign
    assert cycle and all(x==0 for x in flux(faces,cycle).values())
    print("faces",len(faces),"edges",len(ends),"constant field",dict(Counter(base.values())))
    print("hidden pairs",hidden,"pair checks",checks,"distances",dict(sorted(distances.items())))
    print("31 zero readings",32,"unverified total HOLD",32,"tree edges",len(tree),"independent chord parameters",len(ends)-len(tree),"nonzero cycle support",len(cycle))
    print("scope: exact signed face list reconstruction; integer scalar cochains; not full F55, phase, raw edge identity or authority")
if __name__=="__main__":run()
