"""R29 read-only K5/MemOS bridge candidate.
The K5 graph and route indices below are ported from fixed Lean sources.
The memory carrier is a separate, runtime-checked typed segment model;
there is NO mapping to the actual dependent F45/F54/F55 terms yet.
No signing, admission, actual revocation, source mutation, or writeback.
"""
from pathlib import Path
from collections import Counter
from dataclasses import dataclass, replace
from itertools import combinations, product
from functools import lru_cache
import sys,json,hashlib,zipfile,copy
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'r27_local'; PREV=HERE.parent/'r28_local'
sys.path[:0]=[str(OLD),str(PREV)]
import response_quotient as rq
import contextual_transport as ct
import c60_memory_descent as geo
H=rq.h; seal=rq.seal
MAIN='37ec1b132a134bc220148e51ad8c8b49e5e6d8b0'; RESEARCH=rq.HEAD
R28={'c60_memory_descent.py':'fd8b0a13d8143731a74fbc2e32198a21190f2838eead403ac822d8d44edf254d','r28_result.json':'0e37a3e5adf62aca8652484ed757a31eadb6277fe793cbbdbcdb83c8174cb389'}
R27={'contextual_transport.py':'85f721c3eded344693a97acc8ef4d6841d3cbc96b8567254d317ac68b072b870','context_image.json':'0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd','response_quotient.py':'2ec3d71ab9fca0ce63efd0ae600bf94f96f9436d61ec5acb57b6f86e14597ffb','checkpoint_relative.py':'88c0af1bf37f9450e4cb4c9bdfdb182d4372dce61b6edb38c87dc423183587a0'}
BLOBS={'formal/Kuu/F112/Physical.lean':'26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39','formal/Kuu/F112/PolygonNativeF55P94DK5FiveStageTypedShell.lean':'8fe81aefb66486a906fee90c53a835eb99b8dccf','formal/Kuu/F112/PolygonNativeF55P94DK5NineFaceAnchoredBoundaries.lean':'cfaa22603de3c76f994647366035cc1575a0c315','formal/Kuu/F112/PolygonNativeF55P94DK5TypedGlobalF54Routes.lean':'41f6b7bdb38e9da2f8fdb8efb9df6e38815841eb','formal/Kuu/F112/PolygonNativeF55P94DK5ReorientedTypedNineCycle.lean':'9d1d85eddb04fd563f4626f7d66d7ee09fc56907','formal/KUOS/Architecture/QiC60SharedEdgeK5V6_12.lean':'fe1669079143c8ca2eb68f45473574bd2d2546a7'}
# Exact indices from FiveStageTypedShell and the two route sources.
TAGS=((1,0),(2,0),(5,0),(3,1),(6,1),(4,2),(7,2),(4,3),(9,3),(10,4),(6,5),(8,5),(11,6),(8,7),(12,7),(13,8),(10,9),(11,9),(12,10),(13,11),(13,12))
FACE=((0,1,6,5),(3,4,10,9),(7,8,13,12),(2,4,3,1,0),(5,8,7,2,0),(1,3,9,11,6),(7,12,10,4,2),(5,6,11,13,8),(9,10,12,13,11))
LONG=((6,5,0),(10,9,3),(13,8,7),(4,3,1,0),(8,7,2,0),(11,9,3,1),(12,10,4,2),(13,11,6,5),(13,12,10,9))
SHORT=((6,1,0),(10,4,3),(13,12,7),(4,2,0),(8,5,0),(11,6,1),(12,7,2),(13,8,5),(13,11,9))
ROUTES=((15,11,2),(15,13,6,1),(19,12,4,0),(19,12,10,2),(19,17,8,3,0),(20,14,6,1),(20,18,9,5,1),(20,18,9,7,3,0),(20,18,16,8,3,0))
REVERSE={2,5,7,8}
class Invalid(ValueError):pass
def need(ok,reason):
    if not ok:raise Invalid(reason)
def jsonval(v):return json.loads(json.dumps(v))
@lru_cache(None)
def shapes(xs):
    if len(xs)==1:return (xs[0],)
    return tuple((l,r) for k in range(1,len(xs)) for l in shapes(xs[:k]) for r in shapes(xs[k:]))
SHAPES=shapes(tuple(range(5)))
def leaves(s):return (s,) if type(s) is int else leaves(s[0])+leaves(s[1])
def rotations(s):
    if type(s) is int:return set()
    a,b=s;out=set()
    if type(a) is tuple:out.add((a[0],(a[1],b)))
    out.update((q,b) for q in rotations(a));out.update((a,q) for q in rotations(b));return out
def legs(p):return tuple(zip(p,p[1:]))
def route_tags(p):return tuple(TAGS.index(e) for e in legs(p))
def route_vertices(tags):
    need(bool(tags) and all(type(i) is int and 0<=i<len(TAGS) for i in tags),'route_tag')
    out=[TAGS[tags[0]][0]]
    for i in tags:
        a,b=TAGS[i];need(out[-1]==a,'route_boundary');out.append(b)
    return tuple(out)
def rotated(a,b):return len(a)==len(b) and any(a[i:]+a[:i]==b for i in range(len(a)))
def geom_check():
    need(len(SHAPES)==len(set(SHAPES))==14 and all(leaves(s)==tuple(range(5)) for s in SHAPES),'shape_order')
    actual={(i,j) for i,s in enumerate(SHAPES) for j,t in enumerate(SHAPES) if t in rotations(s)}
    need(actual==set(TAGS),'exact_rotation_graph')
    es=[]
    for f,(l,r,p) in enumerate(zip(LONG,SHORT,FACE)):
        need(l[0]==r[0] and l[-1]==r[-1] and route_tags(l)!=route_tags(r),'face_boundaries')
        need((len(l)-1,len(r)-1)==((2,2) if f<3 else (3,2)),'face_counts')
        cyc=(r+l[::-1][1:] if f in REVERSE else l+r[::-1][1:])[:-1]
        need(rotated(p,cyc),'face_orientation')
        es.extend(zip(p,p[1:]+p[:1]))
    need(len(es)==len(set(es))==42 and all((b,a) in es for a,b in es) and {tuple(sorted(e)) for e in es}=={tuple(sorted(e)) for e in TAGS},'closed_shell')
    @lru_cache(None)
    def paths(i):
        if i==0:return ((),)
        return tuple((tag,)+p for tag,(a,b) in enumerate(TAGS) if a==i for p in paths(b))
    need(set(paths(13))==set(ROUTES) and len(paths(13))==9 and all(route_vertices(x)[-1]==0 for x in ROUTES),'global_routes')
    return dict(vertices=14,edges=21,faces=9,squares=3,pentagons=6,oriented_boundary_edges=42,global_paths=9)
@dataclass(frozen=True)
class Boundary:
    # Includes the exact origin, context, index, time, tip, state and spent-set.
    scope:str; index:int; tip:str; time:int; state_digest:str; spent_digest:str
@dataclass(frozen=True)
class Segment:
    src:Boundary; dst:Boundary; word:tuple
    def then(self,other):
        need(self.dst==other.src,'typed_boundary_mismatch')
        need(self.src.scope==self.dst.scope==other.dst.scope,'scope_mismatch')
        return Segment(self.src,other.dst,self.word+other.word)
def bd(scope,i,frame,spent):return Boundary(scope,i,frame[1],frame[2],H(seal(frame[0])),H(seal(sorted(spent))))
def segment(s,t,word):
    need(s.scope==t.scope and t.index==s.index+1 and s.time<=t.time,'stage_boundary')
    return Segment(s,t,(word,))
def compile_tree(tree,stages):
    if type(tree) is int:return stages[tree]
    return compile_tree(tree[0],stages).then(compile_tree(tree[1],stages))
def serial(s):return {'src':vars(s.src),'dst':vars(s.dst),'ordered_word':list(s.word)}
def effect_digest(s):return H(seal(serial(s)))
# Reassociation terms carry their actual tree index, as well as the
# effect and its exact support. Equality of effects is not term equality.
@dataclass(frozen=True)
class TreeTerm:
    shape:int; effect:Segment; anchor:str
@dataclass(frozen=True)
class Route:
    src:TreeTerm; dst:TreeTerm; tags:tuple; addresses:tuple
    def then(self,other):
        verify_route(self);verify_route(other)
        need(self.dst==other.src,'typed_route_boundary')
        route=Route(self.src,other.dst,self.tags+other.tags,self.addresses+other.addresses)
        verify_route(route);return route

def rotation_addresses(s,t):
    if type(s) is int or type(t) is int:return ()
    a,b=s;c,d=t;out=[]
    if type(a) is tuple and t==(a[0],(a[1],b)):out.append(())
    if b==d:out.extend((0,)+u for u in rotation_addresses(a,c))
    if a==c:out.extend((1,)+u for u in rotation_addresses(b,d))
    return tuple(out)
ROT_ADDR=tuple(rotation_addresses(SHAPES[a],SHAPES[b]) for a,b in TAGS)
need(all(len(v)==1 for v in ROT_ADDR),'rotation_address_ambiguity')
ROT_ADDR=tuple(v[0] for v in ROT_ADDR)

def verify_route(r):
    need(r.src.anchor==r.dst.anchor and r.src.effect==r.dst.effect,'route_effect_or_anchor')
    vs=route_vertices(r.tags);need(vs[0]==r.src.shape and vs[-1]==r.dst.shape,'route_shape_boundary')
    need(r.addresses==tuple(ROT_ADDR[i] for i in r.tags),'rotation_address_mismatch')
    return r

def typed_route(tags,terms):
    vs=route_vertices(tags);parts=[]
    for tag,(a,b) in zip(tags,legs(vs)):
        need(terms[a].shape==a and terms[b].shape==b,'term_index')
        parts.append(verify_route(Route(terms[a],terms[b],(tag,),(ROT_ADDR[tag],))))
    out=parts[0]
    for part in parts[1:]:out=out.then(part)
    return out

def path_image(r):
    verify_route(r)
    return dict(source=r.src.shape,target=r.dst.shape,anchor=r.src.anchor,effect_sha256=effect_digest(r.src.effect),tags=list(r.tags),rotation_addresses=[list(x) for x in r.addresses])

def test_bundle(stages,counts):
    need(len(stages)==5,'five_stages')
    flat=stages[0]
    for s in stages[1:]:flat=flat.then(s)
    terms=[TreeTerm(i,compile_tree(x,stages),'unplaced') for i,x in enumerate(SHAPES)]
    need(all(t.effect==flat for t in terms) and len(set(t.shape for t in terms))==14,'association_changes_effect');counts['tree_evaluations']+=14
    for tag in range(21):
        r=typed_route((tag,),terms);need(r.src!=r.dst and r.src.effect==r.dst.effect,'rotation_changes_effect');counts['edge_comparisons']+=1
    faces=[]
    for k,(l,r) in enumerate(zip(LONG,SHORT)):
        a,b=typed_route(route_tags(l),terms),typed_route(route_tags(r),terms)
        need(a.src==b.src and a.dst==b.dst and a!=b,'face_route_collapse');counts['face_comparisons']+=1
        faces.append(dict(face=k,long=path_image(a),short=path_image(b)))
    routes=[typed_route(tags,terms) for tags in ROUTES]
    need(len({v.tags for v in routes})==9 and all(v.src==terms[13] and v.dst==terms[0] for v in routes),'global_path_collapse');counts['global_routes']+=9
    return flat,H(seal(dict(faces=faces,routes=[path_image(r) for r in routes])))
def read_inputs():
    before={str(d/k):v for d,mp in [(OLD,R27),(PREV,R28)] for k,v in mp.items()}
    for k,v in before.items():need(H(Path(k).read_bytes())==v,'source_pin:'+k)
    before[str(rq.ZPATH)]=rq.R23;need(H(rq.ZPATH.read_bytes())==rq.R23,'artifact_hash')
    z=zipfile.ZipFile(rq.ZPATH);need(z.testzip() is None and set(z.namelist())==set(rq.MEMBERS) and all(H(z.read(k))==v for k,v in rq.MEMBERS.items()),'artifact_members')
    p=json.loads(z.read('memory-image.json'));inv=json.loads(z.read('root-inventory.json'));ev=json.loads(z.read('response-evidence.json'))['responses'];graph=json.loads(z.read('provenance-image.json'))
    stored=json.loads((OLD/'context_image.json').read_bytes());r=rq.SharedReader(OLD/'context_shared',geo.R27)
    need(len(stored)==geo.R27['count'] and all(r.get(k)==v for k,v in stored.items()),'r27_merkle')
    prev=json.loads((PREV/'r28_result.json').read_bytes());need(prev['r27_anchor']==geo.R27 and prev['canonical_head']==MAIN and prev['research_head']==RESEARCH and prev['source_sha256']==R28['c60_memory_descent.py'],'r28_binding')
    need(stored['context']['research_head']==RESEARCH and stored['context']['source_sha256']==R27['contextual_transport.py'],'r27_binding')
    return before,p,inv,ev,graph,stored

def main(out):
    geo_counts=geom_check();before,p,inv,ev,graph,stored=read_inputs();before_counts=Counter();histcounts=Counter();probecounts=Counter();faults=[];records=[];frames={};allwindows=[];noncommuting=[];active_example=None
    def rejects(name,fn,reason=None):
        try:fn()
        except (ValueError,KeyError,TypeError) as e:
            need(reason is None or reason in str(e),'wrong_error:'+name+':'+str(e));faults.append(name);return
        raise Invalid('not_rejected:'+name)
    def expected_row_state(s):return (s[0],s[1],s[2],set(s[3]))
    for label in sorted(ev):
        b=json.loads(rq.mi.unpack(p,label+'/basis',inv[label+'/basis']['sha256']));raw=rq.mi.unpack(p,label+'/journal',inv[label+'/journal']['sha256']);rr=[json.loads(x) for x in raw.splitlines()]
        r=rq.SharedReader(OLD/'shared',rq.R24_PIN);m=r.get('history/'+label);pr=rq.profile_for(b,m['mode']);ks=rq.keys(m['keyprefix']);rows=rq.tuples(rr)
        need(rq.h(seal(b))==m['basis_sha256'] and len(rr)==m['count'] and H(raw)==m['journal_sha256'],'basis_archive_identity')
        if m['mode']=='new':need(m['policy']==H(seal(['r22-common-research-selector-v1',H(seal(b)),rq.LC_FULL,rq.CODEC_FULL])),'native_policy')
        roots=[rq.replay(b,pr,m['policy'],ks,rows[:n],m['tips'][n]) for n in range(len(rows)+1)]
        need(roots[-1][0]['memorial']==json.loads(rq.mi.unpack(p,label+'/memorial',inv[label+'/memorial']['sha256'])),'memorial')
        payload={op:next(x['body'] for x in rr if x['body']['op']==op) for op in ct.BASE};dig=[]
        hscope=H(seal(dict(kind='archived_read_only',history=label,archive=m['journal_sha256'],basis=m['basis_sha256'],policy=m['policy'],mode=m['mode'])))
        for n,f in enumerate(roots):
            binding=rq.root_binding(label,n,m,payload);need(all(stored[f'root/{c}/{label}/{n}']['binding']==binding for c in ct.ALPH),'r27_root_binding')
            r.ancestors(label+':'+str(n));before_counts['prefixes']+=1
            if n<len(rr):
                a=rr[n];u=rq.response(f[0],a['body'],b,pr,a['accepted_at']);need(u=={'status':'CANDIDATE_TRANSITION','state':roots[n+1][0]},'actual_response');before_counts['actual_next']+=1
            for op in ct.BASE:
                u,_=ct.forward(op,f[:3],b,pr,payload);dig.append([n,op,H(seal(u))]);before_counts['r23_probe']+=1
            frames[label,n]=(f,b,pr,payload,m,rr,ks)
        need(H(seal(dig))==ev[label]['response_digest'],'r23_digest');before_counts['r23_digest']+=1
        # Every contiguous length-five signed historical word, exactly once.
        for n in range(len(rr)-4):
            stages=[];scope=hscope
            for k in range(n,n+5):
                f=roots[k];g=roots[k+1];t=rq.resume(f[0],f[1],f[2],set(f[3]),b,pr,m['policy'],ks,rr[k:k+1],k,m['tips'][k+1]);need(t==expected_row_state(g),'native_segment_replay');histcounts['actual_replay_steps']+=1
                stages.append(segment(bd(scope,k,f,f[3]),bd(scope,k+1,g,g[3]),rr[k]['ref']))
            # Execute each association tree on the actual native read-only
            # transition engine, not merely its cached endpoint labels.
            def exec_tree(tree,current):
                if type(tree) is int:
                    j=n+tree;need(current==expected_row_state(roots[j]),'execution_source')
                    a=rq.resume(current[0],current[1],current[2],current[3],b,pr,m['policy'],ks,rr[j:j+1],j,m['tips'][j+1]);histcounts['tree_native_steps']+=1
                    need(a==expected_row_state(roots[j+1]),'execution_target');return a
                return exec_tree(tree[1],exec_tree(tree[0],current))
            for s in SHAPES:need(exec_tree(s,expected_row_state(roots[n]))==expected_row_state(roots[n+5]),'native_tree_endpoint')
            flat,route_digest=test_bundle(stages,histcounts);histcounts['windows']+=1;allwindows.append((label,n,flat,stages))
            records.append(dict(kind='archived_signed_replay',history=label,start=n,end=n+5,scope=scope,effect=serial(flat),effect_sha256=effect_digest(flat),route_witness_sha256=route_digest,authority_granted=False))
        print('PASS archived',label,'prefixes',len(roots),'windows',len(rr)-4,flush=True)
    need(before_counts=={'prefixes':99,'actual_next':92,'r23_probe':891,'r23_digest':7} and histcounts['windows']==64,'source_coverage')
    # Extend to every successful length-five candidate word in context D.
    # At every reachable prefix up through depth 4 all alphabet choices,
    # INCLUDING rejection reasons, are checked against the original engine.
    for (label,n),(f,b,pr,payload,m,rr,ks) in sorted(frames.items()):
        binding=stored[f'root/D/{label}/{n}']['binding'];scope=H(seal(dict(kind='hypothetical_context_D',binding=binding,anchor=geo.R27['root'])))
        root=stored[f'root/D/{label}/{n}']['node'];spent=tuple(f[3]);success=[]
        def traverse(node,cur,word,stages):
            nonlocal active_example
            d=stored['node/D/'+str(node)];need(d['depth']==ct.HORIZON-len(word) and set(d['edges'])==set(ct.ALPH['D']),'bounded_node')
            for a in ct.ALPH['D']:
                u,v=ct.forward(a,cur,b,pr,payload);o,child=d['edges'][a];need(rq.project(u)==o,'native_cached_response');probecounts['native_edge_checks']+=1
                if v is None:
                    need(child is None and u['status']=='BLOCKED','blocked_child');probecounts['blocked_edges']+=1;continue
                need(child is not None and u['status']=='CANDIDATE_TRANSITION','open_before_horizon');probecounts['candidate_edges']+=1
                k=len(word);w=word+(a,)
                # No historical consumption or signing occurs in a probe.
                x=segment(bd(scope,k,cur,spent),bd(scope,k+1,v,spent),H(seal([list(w),cur[1],v[1]])))
                ss=stages+[x]
                if k==4:
                    flat,route_digest=test_bundle(ss,probecounts);probecounts['five_step_words']+=1
                    need(flat.src.spent_digest==flat.dst.spent_digest,'probe_consumption')
                    records.append(dict(kind='hypothetical',history=label,start=n,word=list(w),effect_sha256=effect_digest(flat),source_tip=flat.src.tip,target_hypothetical_tip=flat.dst.tip,route_witness_sha256=route_digest,authority_granted=False))
                    if active_example is None:active_example=(ss,flat)
                else:traverse(child,v,w,ss)
        traverse(root,f[:3],(),[])
        # Strong noncommutation: both first steps succeed, but second-step
        # decision after swapping the two distinct operations differs.
        node=stored['node/D/'+str(root)];alph=ct.ALPH['D']
        for a,c in combinations(alph,2):
            oa,ia=node['edges'][a];oc,ic=node['edges'][c]
            if ia is None or ic is None:continue
            v1=stored['node/D/'+str(ia)]['edges'][c][0];v2=stored['node/D/'+str(ic)]['edges'][a][0]
            if v1['status']==v2['status']:continue
            ua,fa=ct.forward(a,f[:3],b,pr,payload);uc,fc=ct.forward(c,f[:3],b,pr,payload);need(fa is not None and fc is not None,'first_steps');ua2,_=ct.forward(c,fa,b,pr,payload);uc2,_=ct.forward(a,fc,b,pr,payload);need(rq.project(ua2)==v1 and rq.project(uc2)==v2,'order_witness')
            noncommuting.append(dict(history=label,prefix=n,left=[a,c],right=[c,a],left_second=v1,right_second=v2))
        if n==m['count']:print('PASS context D',label,'five_words_total',probecounts['five_step_words'],'edges_total',probecounts['native_edge_checks'],flush=True)
    need(probecounts['five_step_words']==856 and len(noncommuting)>0 and active_example is not None,'probe_coverage')
    # C60 support coordinates are actual flags from Physical.lean port.
    # The same verified historical window is indexed at each flag, not
    # a claim that its R22 operations instantiate the Lean F45 carrier.
    flags=list(product(geo.edges,range(2),range(2)));need(len(flags)==len(set(flags))==360,'c60_flags')
    flagcount=Counter();anchors={}
    for e,i,j in flags:
        v=geo.edgeEndpoints(e)[i];face=geo.faceAt(e,j);need(geo.inc(('vertex',v),('edge',e)) and geo.inc(('edge',e),('face',face)) and geo.inc(('vertex',v),('face',face)),'c60_support')
        anchors[e,i,j]=H(seal(jsonval([e,i,j,v,face])));flagcount['flags']+=1
    need(len(set(anchors.values()))==360,'flag_identity')
    for label,n,s,stages in allwindows:
        ed=effect_digest(s)
        # Reuse the checked memory effect but bind an individual flag.
        views={}
        for e,i,j in flags:
            a=anchors[e,i,j];ts=[TreeTerm(k,s,a) for k in range(14)]
            route=typed_route(ROUTES[0],ts)
            need(route.src==ts[13] and route.dst==ts[0],'anchored_route')
            views[e,i,j]=route
        need(len({v.src.anchor for v in views.values()})==360,'anchored_identity');flagcount['window_flag_bindings']+=len(views)
        for e,i in product(geo.edges,range(2)):
            a=views[e,i,0];c=views[e,i,1];need(a.src.effect==c.src.effect and a.src.anchor!=c.src.anchor and a!=c,'shared_edge_anchor_collapse');flagcount['shared_edge_pairs']+=1
    # No new global admission; verify dependency/revocation condition from
    # the archived graph, including distinct historical subjects.
    closure={k:rq.SharedReader(OLD/'shared',rq.R24_PIN).ancestors(k) for k in graph}
    for k in graph:
        affected=rq.mi.affected(graph,{k})
        for t in graph:need((k in closure[t])==(t in affected),'revocation');before_counts['revocation_pairs']+=1
    # Fault injections: in-memory only. Never corrupt stored evidence.
    label,n,flat,stages=allwindows[0];label2,n2,flat2,stages2=next(x for x in allwindows if x[0]!=label)
    rejects('swap_adjacent_interventions',lambda:stages[1].then(stages[0]),'typed_boundary_mismatch')
    rejects('substitute_cross_history',lambda:stages[0].then(stages2[1]),'typed_boundary_mismatch')
    rejects('duplicate_consumed_stage',lambda:stages[0].then(stages[0]),'typed_boundary_mismatch')
    rejects('skip_intermediate_stage',lambda:stages[0].then(stages[2]),'typed_boundary_mismatch')
    rejects('tamper_boundary_time',lambda:stages[0].then(replace(stages[1],src=replace(stages[1].src,time=stages[1].src.time+1))),'typed_boundary_mismatch')
    rejects('tamper_boundary_state',lambda:stages[0].then(replace(stages[1],src=replace(stages[1].src,state_digest='0'*64))),'typed_boundary_mismatch')
    rejects('tamper_consumption_set',lambda:stages[0].then(replace(stages[1],src=replace(stages[1].src,spent_digest='0'*64))),'typed_boundary_mismatch')
    rejects('hypothetical_to_signed_boundary',lambda:stages[0].then(active_example[0][1]),'typed_boundary_mismatch')
    rejects('noncomposable_k5_route',lambda:route_vertices((15,0)),'route_boundary')
    rejects('invalid_tag',lambda:route_vertices((21,)),'route_tag')
    f,b,pr,payload,m,rr,ks=frames[label,n];row=rr[n]
    # Signature verification is on archived fixture bytes only.
    bad=dict(row);bad['tag']='0'*64
    rejects('altered_role_authentication',lambda:rq.resume(f[0],f[1],f[2],set(f[3]),b,pr,m['policy'],ks,[bad],n,m['tips'][n+1]),'role_authentication')
    bad=dict(row);bad['acceptance_tag']='0'*64
    rejects('altered_acceptance_authentication',lambda:rq.resume(f[0],f[1],f[2],set(f[3]),b,pr,m['policy'],ks,[bad],n,m['tips'][n+1]),'acceptance_authentication')
    rejects('wrong_target_tip',lambda:rq.resume(f[0],f[1],f[2],set(f[3]),b,pr,m['policy'],ks,[row],n,'0'*64),'external_checkpoint_mismatch')
    # Same effect does not authorize changing a requested exact route.
    def checked_route(actual,expected):need(actual==expected,'exact_route_identity')
    rejects('same_endpoints_different_route',lambda:checked_route(ROUTES[1],ROUTES[0]),'exact_route_identity')
    def checked_anchor(actual,expected):need(actual==expected,'flag_anchor_identity')
    e=geo.edges[0];rejects('same_edge_other_face',lambda:checked_anchor(anchors[e,0,1],anchors[e,0,0]),'flag_anchor_identity')
    t0=[TreeTerm(k,flat,anchors[e,0,0]) for k in range(14)];t1=[TreeTerm(k,flat,anchors[e,0,1]) for k in range(14)]
    a=typed_route((15,),t0);b=typed_route((11,),t0);c=typed_route((11,),t1)
    need(a.then(b)==typed_route((15,11),t0),'typed_path_composition')
    rejects('same_effect_wrong_tree_boundary',lambda:a.then(typed_route((2,),t0)),'typed_route_boundary')
    rejects('same_effect_cross_flag_composition',lambda:a.then(c),'typed_route_boundary')
    rejects('altered_rotation_address',lambda:verify_route(replace(a,addresses=((9,),))),'rotation_address_mismatch')
    rejects('altered_route_target_shape',lambda:verify_route(replace(a,dst=t0[0])),'route_shape_boundary')
    rejects('route_anchor_tamper',lambda:verify_route(replace(a,dst=t1[8])),'route_effect_or_anchor')
    rejects('typed_face_route_substitution',lambda:checked_route(typed_route(ROUTES[1],t0),typed_route(ROUTES[0],t0)),'exact_route_identity')
    target=label+':'+str(n+5);subject=sorted(closure[target])[0]
    rejects('revoked_ancestor',lambda:rq.SharedReader(OLD/'shared',rq.R24_PIN).ancestors(target,[subject]),'revoked_dependency')
    need(all(H(Path(k).read_bytes())==v for k,v in before.items()),'input_changed')
    out.mkdir(parents=True,exist_ok=True)
    receipt_raw=b''.join(seal(x)+b'\n' for x in records);(out/'r29_segments.jsonl').write_bytes(receipt_raw)
    result=dict(status='LOCAL_K5_MEMORY_SEGMENT_MODEL_PASS',canonical_head=MAIN,research_head=RESEARCH,source_blobs=BLOBS,source_sha256=H(Path(__file__).read_bytes()),r23_zip=rq.R23,r27_anchor=geo.R27,r28_pins=R28,geometry=geo_counts,prior=dict(before_counts),historical=dict(histcounts),candidate=dict(probecounts),flag_bindings=dict(flagcount),noncommuting_pairs=len(noncommuting),noncommuting_examples=noncommuting[:10],fault_tests=faults,receipt_count=len(records),receipt_sha256=H(receipt_raw),native_NCount='3 (prior Lean theorem selectedV612N; not recomputed here)',native_shadow='0 (prior Lean theorem selectedV612Shadow; not recomputed here)',scope='K5 combinatorial graph and exact routes ported from fixed Lean sources; explicit tree-indexed route witnesses with elementary rotation addresses and flag-bound endpoints. Actual archived R22 signed fixture replay and R27 hypothetical context D first-five successful words, all candidate/rejected edges up to depth five. Candidate typed segments compose by full checked boundary equality. Flag placement is a synthetic index, not a native F45/F54/F55 adapter. No claim about longer probe words or complete cyclic bisimulation.',authority_granted=False,writeback=False,lean_executed=False,independent_ci=False)
    (out/'r29_result.json').write_bytes(seal(result)+b'\n');print(json.dumps(result,indent=2),flush=True)
if __name__=='__main__':
    main(Path(sys.argv[1]) if len(sys.argv)>1 else HERE/'normal')
