"""R28 candidate: genuine Physical.lean incidence, synthetic memory placement.
Ports the combinatorial constructors, not Lean's proof terms. Uses R27's
local candidate Merkle root; no semantic equivalence to native Qi categories.
No authority, no new external observations, no modification of prior files.
"""
from pathlib import Path
from collections import Counter, defaultdict
from itertools import product, combinations
import sys,json,hashlib,zipfile
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'r27_local'
sys.path.insert(0,str(OLD))
import response_quotient as rq
H=lambda x:hashlib.sha256(x).hexdigest()
seal=rq.seal
HEAD='37ec1b132a134bc220148e51ad8c8b49e5e6d8b0'
RESEARCH='362bc0e0ec7534cc4d362719b34bb843a1de85ef'
R27={'count':742,'depth':10,'root':'eb7bc287e0807eb6382e6e2d9d8dd82f6668be28486ca0ae6d5b860985e93ea9'}
R27_SOURCE='85f721c3eded344693a97acc8ef4d6841d3cbc96b8567254d317ac68b072b870'
R27_IMAGE='0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd'
BLOBS={'formal/Kuu/F112/Physical.lean':'26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39','formal/Kuu/F112/Nerve.lean':'6f6f7d0cd925e971025f6fb9999afdba5c3359c4','formal/KUOS/Architecture/QiC60SharedEdgeK5V6_12.lean':'fe1669079143c8ca2eb68f45473574bd2d2546a7','formal/KUOS/Architecture/QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23.lean':'02f8a5e8c1afe4d220a9237f3b44316ad9b52748','formal/KUOS/Architecture/QiC60SharedEdgeStrictIncidenceLimitV6_25.lean':'96622dbe0faa34da82ef99b3ea7cc746bf93f80b','formal/KUOS/Architecture/QiC60SharedEdgeCoherenceDescentV6_35.lean':'9fbbe124da4cb38e59d22b59ce5c1f47054b8026','formal/KUOS/WORLD/KuuOSSelfOrganizingImprovementLoopV0_78.lean':'8473959da721138091ae9734bde580360f939fdc'}
def need(ok,reason):
    if not ok:raise ValueError(reason)
# Original combinatorial constructors. All ring indices are ZMod 5.
def U(i):return ('upper',i%5)
def L(i):return ('lower',i%5)
N=('north',); S=('south',)
def o(k,i):return (k,i%5)
orig=[o(k,i) for k in ('northSpoke','southSpoke','upperRing','lowerRing','crossAligned','crossShifted') for i in range(5)]
vertices=[N,S]+[U(i) for i in range(5)]+[L(i) for i in range(5)]
triangles=[o(k,i) for k in ('top','bottom','beltUpper','beltLower') for i in range(5)]
def endpoints(e):
    k,i=e
    return {'northSpoke':(N,U(i)),'southSpoke':(S,L(i)),'upperRing':(U(i),U(i+1)),'lowerRing':(L(i),L(i+1)),'crossAligned':(U(i),L(i)),'crossShifted':(U(i+1),L(i))}[k]
def triangleEdges(t):
    k,i=t
    return {'top':(o('northSpoke',i),o('upperRing',i),o('northSpoke',i+1)),'bottom':(o('southSpoke',i),o('lowerRing',i),o('southSpoke',i+1)),'beltUpper':(o('upperRing',i),o('crossShifted',i),o('crossAligned',i)),'beltLower':(o('crossShifted',i),o('lowerRing',i),o('crossAligned',i+1))}[k]
def incidentFaces(e):
    k,i=e
    return {'northSpoke':(o('top',i),o('top',i-1)),'southSpoke':(o('bottom',i),o('bottom',i-1)),'upperRing':(o('top',i),o('beltUpper',i)),'lowerRing':(o('bottom',i),o('beltLower',i)),'crossAligned':(o('beltUpper',i),o('beltLower',i-1)),'crossShifted':(o('beltUpper',i),o('beltLower',i))}[k]
def dart(e,j):return (e,j)
def incidentDart(v,s):
    s%=5;k=v[0]
    if k in ('north','south'):return dart(o(k+'Spoke',s),0)
    i=v[1]
    if k=='upper':return [(o('northSpoke',i),1),(o('upperRing',i),0),(o('crossAligned',i),0),(o('crossShifted',i-1),0),(o('upperRing',i-1),1)][s]
    return [(o('southSpoke',i),1),(o('lowerRing',i),0),(o('crossShifted',i),1),(o('crossAligned',i),1),(o('lowerRing',i-1),1)][s]
def cornerTriangle(v,s):
    k=v[0]
    if k=='north':return o('top',s)
    if k=='south':return o('bottom',s)
    i=v[1]
    return ([o('top',i),o('beltUpper',i),o('beltLower',i-1),o('beltUpper',i-1),o('top',i-1)] if k=='upper' else [o('bottom',i),o('beltLower',i),o('beltUpper',i),o('beltLower',i-1),o('bottom',i-1)])[s]
darts=[dart(e,j) for e in orig for j in range(2)]
edges=[('cross',e) for e in orig]+[('around',v,s) for v in vertices for s in range(5)]
faces=[('pentagon',v) for v in vertices]+[('hexagon',t) for t in triangles]
def edgeEndpoints(e):return (dart(e[1],0),dart(e[1],1)) if e[0]=='cross' else (incidentDart(e[1],e[2]),incidentDart(e[1],e[2]+1))
def faceAt(e,j):
    if e[0]=='cross':return ('hexagon',incidentFaces(e[1])[j])
    return ('pentagon',e[1]) if j==0 else ('hexagon',cornerTriangle(e[1],e[2]))
def dartOnFace(d,f):return endpoints(d[0])[d[1]]==f[1] if f[0]=='pentagon' else d[0] in triangleEdges(f[1])
def edgeOnFace(e,f):
    if e[0]=='cross':return f[0]=='hexagon' and e[1] in triangleEdges(f[1])
    if f[0]=='pentagon':return e[1]==f[1]
    return all(d[0] in triangleEdges(f[1]) for d in edgeEndpoints(e))
def inc(s,t):
    if s[0]==t[0]:return s==t
    if s[0]=='vertex' and t[0]=='edge':return s[1] in edgeEndpoints(t[1])
    if s[0]=='vertex' and t[0]=='face':return dartOnFace(s[1],t[1])
    if s[0]=='edge' and t[0]=='face':return edgeOnFace(s[1],t[1])
    return False

def main():
    need(H((OLD/'contextual_transport.py').read_bytes())==R27_SOURCE,'r27_source')
    need(H((OLD/'context_image.json').read_bytes())==R27_IMAGE,'r27_image')
    before={f.name:H(f.read_bytes()) for f in [OLD/'context_image.json',OLD/'contextual_transport.py',rq.ZPATH]}
    z=zipfile.ZipFile(rq.ZPATH);need(H(rq.ZPATH.read_bytes())==rq.R23 and z.testzip() is None and set(z.namelist())==set(rq.MEMBERS) and all(H(z.read(k))==v for k,v in rq.MEMBERS.items()),'r23_artifact')
    saved=json.loads((OLD/'context_image.json').read_bytes());r=rq.SharedReader(OLD/'context_shared',R27)
    for k,v in saved.items():need(r.get(k)==v,'r27_leaf:'+k)
    need(len(saved)==R27['count'] and saved['context']['source_sha256']==R27_SOURCE and saved['context']['research_head']==RESEARCH,'r27_bound')
    ctx=saved['context'];source=rq.SharedReader(OLD/'shared',ctx['r24_anchor'])
    graph=json.loads(z.read('provenance-image.json'));histories={}
    for n in graph:
        label,seq=n.rsplit(':',1);m=source.get('history/'+label);rows={c:saved[f'root/{c}/{label}/{seq}'] for c in 'ABCD'}
        b=rows['D']['binding'];need(all(v['binding']==b for v in rows.values()) and b['history']==label and b['seq']==int(seq) and b['tip']==m['tips'][int(seq)] and b['archive_sha256']==m['journal_sha256'] and b['basis_sha256']==m['basis_sha256'] and b['policy']==m['policy'] and b['authority_granted'] is False,'history_binding')
        histories[n]={'binding':b,'classes':{c:rows[c]['node'] for c in 'ABCD'}}
    need(len(histories)==99,'history_count')
    need(all(set(incidentFaces(e))=={t for t in triangles if e in triangleEdges(t)} for e in orig),'original_triangle_incidence')
    need(all(endpoints(incidentDart(v,s)[0])[incidentDart(v,s)[1]]==v for v,s in product(vertices,range(5))),'incident_dart_endpoint')
    need(all(set(faceAt(e,j) for j in range(2))=={f for f in faces if edgeOnFace(e,f)} for e in edges),'declared_faces')
    sites=[('vertex',d) for d in darts]+[('edge',e) for e in edges]+[('face',f) for f in faces]
    flags=[(e,i,j) for e,i,j in product(edges,range(2),range(2))]
    need((len(set(darts)),len(set(edges)),len(set(faces)),len(set(sites)),len(set(flags)))==(60,90,32,182,360),'geometry_count')
    arrows=[(s,t) for s in sites for t in sites if inc(s,t)];strict=[(s,t) for s,t in arrows if s!=t]
    # v6.23 supports a flag by its entire face, not just its own selected edge.
    supports={s:tuple(i for i,(e,a,b) in enumerate(flags) if inc(s,('face',faceAt(e,b)))) for s in sites}
    maps={(s,t):tuple(supports[s].index(i) for i in supports[t]) for s,t in arrows}
    counts=Counter();tri=[]
    for i,(e,a,b) in enumerate(flags):
        s,t,u=('vertex',edgeEndpoints(e)[a]),('edge',e),('face',faceAt(e,b));need(inc(s,t) and inc(t,u) and inc(s,u),'flag_incidence')
        need(tuple(maps[s,t][j] for j in maps[t,u])==maps[s,u],'restriction_composition');counts['flag_composition']+=1
        # Keep raw paths different even when restrictions agree.
        need((s,t,u)!=(s,u),'raw_path_collapsed');tri.append([i,list(maps[s,u])])
    for s,t in arrows:need(tuple(supports[s][i] for i in maps[s,t])==supports[t],'restriction_inclusion');counts['support_maps']+=1
    # A candidate coordinate assignment is a mapping, not an identity of flags.
    def project(glob,s):return tuple(glob[i] for i in supports[s])
    def glue(local):
        need(set(local)==set(sites),'missing_site')
        for s in sites:need(len(local[s])==len(supports[s]),'wrong_fibre')
        for s,t in arrows:need(tuple(local[s][i] for i in maps[s,t])==local[t],'overlap_conflict')
        out=tuple(local['face',faceAt(e,b)][supports['face',faceAt(e,b)].index(i)] for i,(e,a,b) in enumerate(flags))
        need(all(project(out,s)==local[s] for s in sites),'reconstruction_failure');return out
    def family(g):return {s:project(g,s) for s in sites}
    def diagonal(g):
        # Stronger condition than product descent, necessary for a single-history query.
        labels={v[1] for v in g};need(len(labels)==1,'history_descent_obstruction');return next(iter(labels))
    for k,p in histories.items():
        g=tuple((i,k,tuple(p['classes'][c] for c in 'ABCD')) for i in range(360))
        loc=family(g);need(glue(loc)==g and diagonal(g)==k,'diagonal_recovery');counts['history_global_sections']+=1;counts['flag_recoveries']+=len(g);counts['arrow_checks']+=len(arrows)
        for i,(e,a,b) in enumerate(flags):
            s,t,u=('vertex',edgeEndpoints(e)[a]),('edge',e),('face',faceAt(e,b));need(tuple(loc[t][j] for j in maps[t,u])==tuple(loc[s][j] for j in maps[s,u]),'response_route');counts['response_path_pairs']+=1
    closures={k:source.ancestors(k) for k in graph}
    for k in graph:
        affected=rq.mi.affected(graph,{k})
        for t in graph:need((k in closures[t])==(t in affected),'revocation_closure');counts['revocation_pairs']+=1
    pairs=[(a,b) for a,b in combinations(sorted(histories),2) if histories[a]['classes']==histories[b]['classes']]
    need(len(pairs)==240,'r27_equal_pairs')
    mixed=[]
    # Test each distinct face substitution once, not once per incident edge.
    face_flags={f:frozenset(supports['face',f]) for f in faces}
    for a,b in pairs:
        delta=closures[a]^closures[b];need(bool(delta),'provenance_identity_collapsed')
        revoked=sorted(delta)[0];affected=rq.mi.affected(graph,{revoked})
        need((a in affected)!=(b in affected),'pair_revocation_not_distinguished');counts['same_response_distinct_revocation_pairs']+=1
        ca=tuple(histories[a]['classes'][c] for c in 'ABCD')
        for f in faces:
            g=tuple((i,b if i in face_flags[f] else a,ca) for i in range(360))
            need({v[1] for v in g}=={a,b} and all(v[2]==ca for v in g),'mixed_response_identity');counts['response_equal_mixed_sections']+=1
            need(glue(family(g))==g,'mixed_product_descent');counts['mixed_full_product_checks']+=1
            try:diagonal(g)
            except ValueError as exc:need(str(exc)=='history_descent_obstruction','wrong_obstruction');counts['mixed_diagonal_rejections']+=1
            else:raise ValueError('mixed_history_promoted')
            if len(mixed)<32:mixed.append({'face':json.loads(json.dumps(f)),'history_a':a,'history_b':b,'obstruction':'history_descent_obstruction'})
    faults=[]
    def rejects(name,fn,reason):
        try:fn()
        except ValueError as e:need(str(e)==reason,'wrong_fault:'+str(e));faults.append(name)
        else:raise ValueError('not_rejected:'+name)
    k=next(iter(histories));g=tuple((i,k,tuple(histories[k]['classes'][c] for c in 'ABCD')) for i in range(360));loc=family(g)
    s=next(s for s in sites if s[0]=='edge');bad=dict(loc);bad[s]=bad[s][:-1];rejects('truncated_fibre',lambda:glue(bad),'wrong_fibre')
    bad=dict(loc);del bad[s];rejects('missing_site',lambda:glue(bad),'missing_site')
    bad=dict(loc);bad[s]=((999,k,g[0][2]),)+bad[s][1:];rejects('substituted_flag',lambda:glue(bad),'overlap_conflict')
    a,b=pairs[0];badg=tuple((i,b if i==0 else a,g[i][2]) for i in range(360));rejects('mixed_history_no_diagonal',lambda:diagonal(badg),'history_descent_obstruction')
    sep=next((a,b,sorted(closures[a]-closures[b])[0]) for a,b in pairs if closures[a]-closures[b]);a,b,rev=sep;need(rev in closures[a] and rev not in closures[b],'revocation_not_distinct')
    need(before=={f.name:H(f.read_bytes()) for f in [OLD/'context_image.json',OLD/'contextual_transport.py',rq.ZPATH]},'source_mutation')
    result={'status':'LOCAL_C60_INCIDENCE_MEMORY_FIXTURE_PASS','canonical_head':HEAD,'research_head':RESEARCH,'sources':BLOBS,'r27_anchor':R27,'r27_source_sha256':R27_SOURCE,'r27_image_sha256':R27_IMAGE,'source_zip_sha256':rq.R23,'source_sha256':H(Path(__file__).read_bytes()),'geometry':{'vertices':len(darts),'edges':len(edges),'faces':len(faces),'sites':len(sites),'flags':len(flags),'all_arrows':len(arrows),'strict_arrows':len(strict),'face_fibre_sizes':dict(Counter(str(len(supports['face',f])) for f in faces))},'verified_r27_leaves':len(saved),'counts':dict(counts),'same_response_pairs':len(pairs),'mixed_witness_examples':mixed,'separate_revocation':{'a':a,'b':b,'revoked':rev},'fault_tests':faults,'scope':'synthetic placement of R27 bounded decision packets over manually ported genuine C60 Physical.lean incidence; all distinct face substitutions tested by product gluing and single-history obstruction; no equivalence to Qi native categories, no cyclic bisimulation proof, no Lean execution','execution_authority':False,'canonical_writeback':False,'independent_ci':False}
    out=HERE/'r28_result.json';out.write_bytes(seal(result)+b'\n');print(json.dumps({k:v for k,v in result.items() if k!='mixed_witness_examples'},indent=2))
if __name__=='__main__':main()
