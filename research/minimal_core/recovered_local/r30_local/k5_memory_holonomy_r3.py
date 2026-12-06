"""R30: read-only nine-root free-word transport and scoped Cech descent.
Reuses R29's checked K5 graph and exact archived/probe receipts. Generalizes the
v0.81 four-root formulas and v0.82 mismatch law to nine route roots in a NEW
runtime model. Inverse letters compare reversible presentation paths, never
undo a lifecycle event. No map into the native F55 free group is claimed.
"""
from pathlib import Path
from collections import Counter
from itertools import product, combinations, permutations
from functools import lru_cache
from hashlib import sha256
from typing import Any
import sys,json,zipfile,copy
HERE=Path(__file__).resolve().parent
PREV=HERE.parent/'r29_local'
sys.path.insert(0,str(PREV))
import k5_memory_composition_r3 as k5
H=k5.H; seal=k5.seal; need=k5.need
MAIN='1b7cfe8264011fdd6964020caea19437d6ee52c2'
PINS={'k5_memory_composition_r3.py':'ffc98bc4cb4692804fe834cdc13b58082f0321067736cd82a31818c43fd33079','normal_r3/r29_result.json':'19ca0c5a69de96ea560286277790235c57b518483dd33de616a9398de969b1b2','normal_r3/r29_segments.jsonl':'15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13'}
LEAN_BLOBS={'MemoryOSGaugeConnectionHolonomyV0_71':'901434fd60197e40e47cedd66fbd9957b45318e2','MemoryOSNonAbelianWilsonLoopV0_72':'a7ba54286ea1f1d0ddf59d6d2631b13e98db5a0d','MemoryOSNormalizedRootWordGroupoidDescentV0_81':'269c5f6a42ab2a6379da835c574a498aad139658','MemoryOSGlobalWordCechDescentV0_82':'d847746cbee236dc7ae576b352d314375f1066aa','MemoryOSGlobalSectionGroupAnchorCoherenceV0_83':'30c20186635653d35f1c6de31f75ceaf51513280','MemoryOSGlobalObservableKernelQuotientV0_84':'506db1d6118e9213e33825a03a19f7ea9bce5e00','MemoryOSObservableSensorCoarseningV0_85':'7ea18493f2b42ec97513c56949ab82662b099243','MemoryOSExactSensorCoreV0_88':'9592794c16b6b86496468abc4c4e4d86973ad77c','MemoryOSSensorKernelPolarityV0_98':'c043f7c78857d72fb5428d4b181004713347bf33','QiC60SharedEdgeBundledBicategoryV6_36':'3b2a0d8a1630cc3cb8c2e8f97bd13fbad0bd0445'}
ROOTS=tuple(range(9)); D=10
# Signed edge letters are a separate free group; 1..21 designate K5 tags.
PATHS=tuple(tuple(t+1 for t in w) for w in k5.ROUTES)
class NoData(ValueError):pass

def reduce_word(w):
    out=[]
    for a in w:
        need(type(a) is int and a!=0,'invalid_letter')
        if out and out[-1]==-a:out.pop()
        else:out.append(a)
    return tuple(out)
def mul(*words):return reduce_word(x for w in words for x in w)
def inv(w):return tuple(-x for x in reversed(w))
def comm(a,b):return mul(a,b,inv(a),inv(b))
def abel(w,n=21):
    c=[0]*n
    for x in w:
        need(1<=abs(x)<=n,'letter_domain');c[abs(x)-1]+=1 if x>0 else -1
    return tuple(c)
def path_end(w,src):
    for x in w:
        need(type(x) is int and 1<=abs(x)<=21,'edge_domain')
        a,b=k5.TAGS[abs(x)-1];a,b=(a,b) if x>0 else (b,a)
        need(a==src,'edge_path_not_composable');src=b
    return src

def gens(r):return tuple(x+1 for x in ROOTS if x!=r)+(D,)
def validate_chart(r,w):
    need(r in ROOTS and all(type(x) is int and abs(x) in gens(r) for x in w),'chart_letter_domain')
    return reduce_word(w)
def coord(r,i):return () if r==i else (i+1,)
@lru_cache(None)
def trans_gen(r,s,g):
    need(g in gens(s),'target_generator_domain')
    p=coord(r,s)
    return mul(inv(p),(D,),p) if g==D else mul(inv(p),coord(r,g-1))
def subst(w,f):
    return mul(*(f(x) if x>0 else inv(f(-x)) for x in w))
@lru_cache(None)
def transport(r,s,w):
    return validate_chart(r,subst(validate_chart(s,w),lambda g:trans_gen(r,s,g)))
# Defect is a genuine nontrivial comparison loop formed from two of the
# actual graph routes. It is NOT the native F55 naturality-count witness.
A=mul(PATHS[0],inv(PATHS[1])); B=mul(PATHS[0],inv(PATHS[2])); DEFECT=comm(A,B)
@lru_cache(None)
def eval_gen(r,g):
    return mul(inv(PATHS[r]),DEFECT,PATHS[r]) if g==D else mul(inv(PATHS[r]),PATHS[g-1])
@lru_cache(None)
def evaluate(r,w):
    result=subst(validate_chart(r,w),lambda g:eval_gen(r,g));need(path_end(result,0)==0,'not_based_loop');return result

def family(w):return tuple(transport(r,0,w) for r in ROOTS)
def mismatch(f,r,s):return mul(inv(f[r]),transport(r,s,f[s]))
def descend(f):
    need(len(f)==9,'family_length')
    need(all(not mismatch(f,r,s) for r,s in product(ROOTS,repeat=2)),'cech_obstruction')
    return f[0]

def face_routes(i):
    long=k5.route_tags(k5.LONG[i]);short=k5.route_tags(k5.SHORT[i]);matches=[]
    for a,ra in enumerate(k5.ROUTES):
        for p in range(len(ra)-len(long)+1):
            if ra[p:p+len(long)]!=long:continue
            rb=ra[:p]+short+ra[p+len(long):]
            if rb in k5.ROUTES:matches.append((a,k5.ROUTES.index(rb),p))
    need(matches,'face_extension_missing');return sorted(matches)[0]

def path_record(tags,effect):
    v=k5.route_vertices(tags)
    return dict(source=v[0],target=v[-1],anchor='unplaced',effect_sha256=effect,tags=list(tags),rotation_addresses=[list(k5.ROT_ADDR[t]) for t in tags])
def witness(effect):
    return H(seal(dict(faces=[dict(face=i,long=path_record(k5.route_tags(l),effect),short=path_record(k5.route_tags(s),effect)) for i,(l,s) in enumerate(zip(k5.LONG,k5.SHORT))],routes=[path_record(t,effect) for t in k5.ROUTES])))

# Exact line-fingerprint reconciliation of a read-only v0.72 fragment.
# The full source is bound by its Git blob above; this is not a full kernel run.
FRAG=HERE/'native_s3_fragment.py'
FRAG_LOCAL_SHA='9f0d6c095b6cbe025c02bf9fc72de1d9d2441f4dafc3912f3caf54d5acb450bf'
LINE_PINS=[3724503653,863522737,2020491275,3734205991,2658253653,2794611253,2068114892,409519519,0,0,423237140,1786098258,0,0,3647482333,1276294626,0,0,822051345,3081665399,3769740239,4035180290,208322074,0,0,224154306,316522391,0,0,1964398989,737875298,0,0,3959468970,1992572612,1647589887,3584238482,2517583930,2523447131,210148550,0,0,1633245245,1964113252,2803356241,3459674891,1395986045,3568778539,2222057540,1122414443,1140947547,2049026642,2154013064,1372194273,496409174,3238255438,0,0,3520379455,206729474,0,0,0]
def fp(s):
    h=0
    for c in s:h=(h*131+ord(c))&0xffffffff
    return h
need(H(FRAG.read_bytes())==FRAG_LOCAL_SHA and [fp(s) for s in FRAG.read_text().split('\n')]==LINE_PINS,'native_fragment_identity')
Perm=tuple[int,int,int]; IDENTITY=(0,1,2); SWAP_01=(1,0,2); SWAP_12=(0,2,1)
exec(compile(FRAG.read_text(),str(FRAG),'exec'))
def s3_eval(w,assignment):
    v=IDENTITY
    for x in w:
        a=assignment[abs(x)-1];v=_compose(v,a if x>0 else _inverse(a))
    return v

def main(out):
    out.mkdir(parents=True,exist_ok=True);before={str(PREV/k):v for k,v in PINS.items()};before[str(FRAG)]=FRAG_LOCAL_SHA
    for k,v in before.items():need(H(Path(k).read_bytes())==v,'prior_input_pin')
    for n in ('r29_result.json','r29_segments.jsonl'):
        need((PREV/'normal_r3'/n).read_bytes()==(HERE/'r29_recheck'/n).read_bytes()==(PREV/'optimized_r3'/n).read_bytes(),'r29_reexecution')
    prev=json.loads((PREV/'normal_r3/r29_result.json').read_bytes());raw=(PREV/'normal_r3/r29_segments.jsonl').read_bytes();records=[json.loads(x) for x in raw.splitlines()]
    need(len(records)==prev['receipt_count']==920 and H(raw)==prev['receipt_sha256'],'r29_inventory');need(k5.geom_check()==prev['geometry'],'k5_geometry')
    need(all(path_end(p,13)==0 for p in PATHS) and len(set(PATHS))==9,'global_route_identity')
    need(path_end(DEFECT,13)==13 and bool(DEFECT) and not any(abel(DEFECT)),'nonabelian_loop')
    counts=Counter();faults=[]
    def rejects(name,fn,reason):
        try:fn()
        except (ValueError,KeyError,TypeError) as e:
            need(reason in str(e),'wrong_fault:'+name+':'+str(e));faults.append(name);return
        raise ValueError('fault_not_rejected:'+name)
    # Exact generator-level pair-groupoid laws, including the defect.
    for r,s,t in product(ROOTS,repeat=3):
        for g in gens(t):
            need(transport(r,s,transport(s,t,(g,)))==transport(r,t,(g,)),'chart_composition');counts['generator_composition']+=1
    for r,s in product(ROOTS,repeat=2):
        for g in gens(s):
            for eps in (1,-1):
                w=(g*eps,);need(evaluate(r,transport(r,s,w))==evaluate(s,w),'evaluation_compatibility');counts['signed_generator_evaluation']+=1
        for g in gens(r):
            need(transport(r,s,transport(s,r,(g,)))==(g,),'root_roundtrip');counts['root_roundtrip']+=1
    words={f'pair/{i}/{j}':mul(inv(coord(0,i)),coord(0,j)) for i,j in product(ROOTS,repeat=2)}
    for i,j in product(ROOTS,repeat=2):
        need((not evaluate(0,words[f'pair/{i}/{j}']))==(i==j),'distinct_route_words');counts['route_pair_identity_checks']+=1
    face_data=[];oriented_sum=[0]*21
    for f in range(9):
        i,j,pos=face_routes(f);w=words[f'pair/{i}/{j}'];need(bool(evaluate(0,w)),'face_comparison_erased');words[f'face/{f}']=w
        long=tuple(t+1 for t in k5.route_tags(k5.LONG[f]));short=tuple(t+1 for t in k5.route_tags(k5.SHORT[f]))
        reversed_face=f in k5.REVERSE;outward=mul(short,inv(long)) if reversed_face else mul(long,inv(short))
        need(path_end(outward,k5.LONG[f][0])==k5.LONG[f][0],'outward_boundary_loop')
        suffix=PATHS[i][pos+len(long):];base=mul(inv(suffix),inv(long if reversed_face else short))
        based=mul(base,outward,inv(base));need(path_end(base,0)==k5.LONG[f][0] and based==(evaluate(0,w) if reversed_face else inv(evaluate(0,w))),'oriented_face_transport')
        for k,x in enumerate(abel(outward)):oriented_sum[k]+=x
        counts['oriented_face_checks']+=1
        face_data.append(dict(face=f,long=list(k5.LONG[f]),short=list(k5.SHORT[f]),global_long=i,global_short=j,position=pos,reversed_outward_orientation=reversed_face,outward_graph_loop=list(outward),based_outward_graph_loop=list(based)))
    need(not any(oriented_sum),'oriented_shell_abelian_boundary')
    # defect in the 0-root, and a commutator with zero abelian image.
    words['defect']=(D,); wcomm=comm(coord(0,1),coord(0,2));need(bool(evaluate(0,wcomm)) and not any(abel(evaluate(0,wcomm))),'commutator_obstruction')
    words['commutator']=wcomm;words['commutator_cube']=mul(wcomm,wcomm,wcomm)
    sections={};exact={}
    for label,w in words.items():
        f=family(w);v=evaluate(0,w);need(descend(f)==w,'descent_recovery');exact[label]=v
        for r in ROOTS:
            need(evaluate(r,f[r])==v,'root_observable');counts['root_evaluations']+=1
            need(tuple(transport(s,r,f[r]) for s in ROOTS)==f,'anchor_reconstruction');counts['anchor_reconstructions']+=1
        for r,s in product(ROOTS,repeat=2):
            need(not mismatch(f,r,s),'section_overlap');counts['compatible_overlaps']+=1
        sections[label]=dict(anchor=list(w),exact_edge_word=list(v))
    # Deliberate one-chart tamper: nonzero free word with zero abelian shadow.
    tamper=[];f0=family(wcomm)
    for bad_root in ROOTS:
        f=list(f0);f[bad_root]=mul(f[bad_root],transport(bad_root,0,wcomm));f=tuple(f)
        bad=[]
        for r,s in product(ROOTS,repeat=2):
            m=mismatch(f,r,s)
            if m:
                need(not any(abel(evaluate(r,m))) and bool(evaluate(r,m)),'coarse_sensor_failure');bad.append([r,s,list(m)]);counts['invisible_nonzero_mismatches']+=1
        need(len(bad)==16,'tamper_overlap_inventory')
        for r,s,t in product(ROOTS,repeat=3):
            need(mul(mismatch(f,r,s),transport(r,s,mismatch(f,s,t)))==mismatch(f,r,t),'mismatch_cocycle');counts['mismatch_cocycle']+=1
        rejects('tampered_root_'+str(bad_root),lambda:descend(f),'cech_obstruction');tamper.append(dict(root=bad_root,mismatches=bad))
    # Choose the first pair of genuine edge tags giving a nontrivial S3
    # image of this commutator. This is a diagnostic sensor, not an ontology.
    selected=None
    for a,b in permutations(range(21),2):
        assignment=[IDENTITY]*21;assignment[a]=SWAP_01;assignment[b]=SWAP_12;assignment=tuple(assignment)
        if s3_eval(exact['commutator'],assignment)!=IDENTITY:selected=(a,b,assignment);break
    need(selected is not None,'nonabelian_sensor_missing');a,b,assignment=selected
    need(s3_eval(exact['commutator_cube'],assignment)==IDENTITY and bool(exact['commutator_cube']) and not any(abel(exact['commutator_cube'])),'finite_sensor_blindness')
    # Gauge changes on each K5 vertex. Edge transport left-to-right uses
    # g(source)^-1 * A(edge) * g(target), hence loop conjugation at 0.
    perms=tuple(permutations(range(3)));gauges=[]
    for offset in range(6):
        frame=tuple(perms[(i+offset)%6] for i in range(14));assign=tuple(_compose(_compose(_inverse(frame[u]),assignment[k]),frame[v]) for k,(u,v) in enumerate(k5.TAGS));gauges.append(frame)
        for key,w in exact.items():
            base=s3_eval(w,assignment);g=s3_eval(w,assign)
            need(g==_conjugate(base,frame[0]) and _fixed_point_trace(g)==_fixed_point_trace(base) and _cycle_type(g)==_cycle_type(base),'gauge_conjugacy');counts['gauge_checks']+=1
    # Finite sensor partition, NOT an assertion of the kernel of all words.
    # The duplicate permutation and fixed-point trace are globally derived;
    # the latter is a class function, not a group homomorphism.
    keys=('abelian','permutation','duplicate_permutation','trace')
    vals={k:(abel(w),s3_eval(w,assignment),s3_eval(w,assignment),_fixed_point_trace(s3_eval(w,assignment))) for k,w in exact.items()}
    def partition(support):
        buckets={}
        for k,v in vals.items():buckets.setdefault(tuple(v[i] for i in support),[]).append(k)
        return tuple(sorted(tuple(sorted(z)) for z in buckets.values()))
    full=partition(range(4));minimal=[]
    for n in range(5):
        minimal=[ss for ss in combinations(range(4),n) if partition(ss)==full]
        if minimal:break
    need(bool(minimal),'sensor_core_missing');core=minimal[0];witnesses={}
    for i in core:
        found=next(((x,y) for x,y in combinations(sorted(vals),2) if vals[x][i]!=vals[y][i] and all(vals[x][j]==vals[y][j] for j in core if j!=i)),None)
        need(found is not None,'sensor_erasure_witness');witnesses[keys[i]]=list(found)
    need(vals['pair/0/0']==vals['commutator_cube'] and exact['pair/0/0']!=exact['commutator_cube'],'coarse_core_not_exact_word')
    # Preserve all source bindings. R29 route witness digest reconstructed
    # from the exact effect and original path indices for every bundle.
    atlas=dict(version='r30_nine_route_atlas_v1',roots=list(ROOTS),routes=[list(p) for p in PATHS],face_data=face_data,sections=sections,defect_at_13=list(DEFECT),sensor_edge_tags=[a,b],source_blob=k5.BLOBS,scope='free comparison edge words, not native F55 words or lifecycle inverses')
    atlas_id=H(seal(atlas));bindings=[]
    with zipfile.ZipFile(k5.rq.ZPATH) as z:
        need(H(k5.rq.ZPATH.read_bytes())==k5.rq.R23 and z.testzip() is None and all(H(z.read(k))==v for k,v in k5.rq.MEMBERS.items()),'r23_artifact')
        graph=json.loads(z.read('provenance-image.json'))
    affected={r:k5.rq.mi.affected(graph,{r}) for r in graph}
    closures={k:k5.rq.SharedReader(k5.OLD/'shared',k5.rq.R24_PIN).ancestors(k) for k in graph}
    for i,row in enumerate(records):
        need(row['authority_granted'] is False and witness(row['effect_sha256'])==row['route_witness_sha256'],'source_route_witness');counts['r29_witness_reconstruction']+=1
        if row['kind']=='archived_signed_replay':need(H(seal(row['effect']))==row['effect_sha256'],'archived_effect');n=row['end']
        else:need(row['kind']=='hypothetical','source_kind');n=row['start']
        node=f"{row['history']}:{n}";need(node in graph,'provenance_node')
        for r in graph:
            need((node in affected[r])==(r in closures[node]),'revocation_relation');counts['revocation_pairs']+=1
        bindings.append(dict(index=i,record_sha256=H(seal(row)),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=node,atlas_sha256=atlas_id,kind=row['kind'],authority_granted=False))
    need(len({b['record_sha256'] for b in bindings})==920,'record_identity')
    def resolve(b,record,table,expected,revoked=()):
        if b is None:raise NoData('binding_missing')
        if record is None:raise NoData('record_missing')
        need(type(b) is dict and type(b.get('index')) is int and 0<=b['index']<len(bindings),'binding_index')
        need(b==bindings[b['index']] and H(seal(record))==b['record_sha256'],'binding_mismatch')
        need(type(revoked) in (tuple,list,set,frozenset) and all(type(x) is str for x in revoked),'revocation_schema')
        if not set(revoked)<=set(graph):raise NoData('revocation_subject_unknown')
        need(b['atlas_sha256']==expected,'trusted_atlas_mismatch')
        if expected not in table:raise NoData('atlas_missing')
        item=table[expected];need(H(seal(item))==expected,'atlas_hash_mismatch');need(b['effect_sha256']==record['effect_sha256'] and witness(b['effect_sha256'])==b['route_witness_sha256'],'route_binding')
        need(not set(revoked).intersection(closures[b['origin']]),'revoked_dependency')
        return dict(binding=b,atlas=item)
    table={atlas_id:atlas};image=dict(version='r30_shared_atlas_v1',bindings=bindings,objects=table);packed=seal(image)+b'\n';(out/'shared_atlas.json').write_bytes(packed);parsed=json.loads((out/'shared_atlas.json').read_bytes());expanded_hash=sha256();recovered_hash=sha256();expanded_bytes=0
    for b,row in zip(bindings,records,strict=True):
        # Expanded representation stores the same complete atlas per binding.
        old=seal(dict(binding=b,atlas=atlas))+b'\n';new=seal(resolve(parsed['bindings'][b['index']],row,parsed['objects'],atlas_id))+b'\n'
        need(old==new,'expanded_bytes_changed');expanded_hash.update(old);recovered_hash.update(new);expanded_bytes+=len(old);counts['expanded_records_recovered']+=1
    need(expanded_hash.digest()==recovered_hash.digest() and len(packed)<expanded_bytes,'shared_atlas_recovery')
    rejects('missing_atlas',lambda:resolve(bindings[0],records[0],{},atlas_id),'atlas_missing')
    rejects('altered_atlas',lambda:resolve(bindings[0],records[0],{atlas_id:dict(atlas,version='altered')},atlas_id),'atlas_hash_mismatch')
    rejects('untrusted_root',lambda:resolve(bindings[0],records[0],table,'0'*64),'trusted_atlas_mismatch')
    rejects('cross_history_record',lambda:resolve(bindings[0],records[-1],table,atlas_id),'binding_mismatch')
    rejects('scope_changed',lambda:resolve(dict(bindings[0],origin=bindings[-1]['origin']),records[0],table,atlas_id),'binding_mismatch')
    rejects('execution_authority_injected',lambda:resolve(dict(bindings[0],authority_granted=True),records[0],table,atlas_id),'binding_mismatch')
    rejects('revoked_source',lambda:resolve(bindings[0],records[0],table,atlas_id,[bindings[0]['origin']]),'revoked_dependency')
    rejects('invalid_path',lambda:path_end((1,21),13),'edge_path_not_composable')
    rejects('deleted_root_generator',lambda:transport(0,0,(1,)),'chart_letter_domain')
    rejects('missing_binding',lambda:resolve(None,records[0],table,atlas_id),'binding_missing')
    rejects('missing_record',lambda:resolve(bindings[0],None,table,atlas_id),'record_missing')
    rejects('unknown_revocation',lambda:resolve(bindings[0],records[0],table,atlas_id,['not_an_observed_node']),'revocation_subject_unknown')
    rejects('negative_binding_index',lambda:resolve(dict(bindings[0],index=-1),records[0],table,atlas_id),'binding_index')
    rejects('boolean_binding_index',lambda:resolve(dict(bindings[0],index=False),records[0],table,atlas_id),'binding_index')
    rejects('revocation_wrong_type',lambda:resolve(bindings[0],records[0],table,atlas_id,'bad'),'revocation_schema')
    # Keep all original inputs unchanged.
    need(all(H(Path(k).read_bytes())==v for k,v in before.items()),'source_changed')
    sensor=dict(domain_sections=len(words),unique_exact_words=len(set(exact.values())),abelian_classes=len(partition((0,))),s3_classes=len(partition((1,))),full_observable_classes=len(full),minimal_supports=[[keys[i] for i in x] for x in minimal],chosen_support=[keys[i] for i in core],erasure_witnesses=witnesses,commutator=dict(edge_word=list(exact['commutator']),permutation=list(s3_eval(exact['commutator'],assignment)),abelian_zero=True),cube=dict(edge_word=list(exact['commutator_cube']),permutation=list(IDENTITY),abelian_zero=True),scope='finite observed word family; duplicate and derived trace elimination exact, no global faithfulness of sensor family')
    (out/'obstruction_evidence.json').write_bytes(seal(dict(tamper=tamper,sensor=sensor,faces=face_data))+b'\n')
    result=dict(status='LOCAL_R30_FREE_WORD_TRANSPORT_PASS',canonical_head=MAIN,research_head=k5.RESEARCH,prior_canonical_head=k5.MAIN,prior_r29_pins=PINS,lean_blobs=LEAN_BLOBS,native_s3_fragment_local_sha256=FRAG_LOCAL_SHA,native_s3_fragment_github_sha256='9f0d6c095b6cbe025c02bf9fc72de1d9d2441f4dafc3912f3caf54d5acb450bf',oriented_graph_boundary_abelian_sum=oriented_sum,native_s3_source_blob='7d2b2fb58ad80313059c9171b77201c25061fdb8',native_s3_fragment_line_fingerprints_checked=len(LINE_PINS),counts=dict(counts),fault_tests=faults,sensor=sensor,storage=dict(atlas_sha256=atlas_id,expanded_bytes=expanded_bytes,shared_bytes=len(packed),expanded_sha256=expanded_hash.hexdigest(),recovered_sha256=recovered_hash.hexdigest(),shared_sha256=H(packed)),scope='nine-root generalization of existing MemoryOS free-word chart formulas using actual K5 graph paths, local finite checks only. Native higher cells, general Lean connection, physical Wilson loops, and cyclic lifecycle bisimulation not certified.',authority_granted=False,original_deleted=False,writeback=False,lean_executed=False,independent_ci=False,source_sha256=H(Path(__file__).read_bytes()))
    (out/'r30_result.json').write_bytes(seal(result)+b'\n');print(json.dumps(result,indent=2),flush=True)
if __name__=='__main__':main(Path(sys.argv[1]))
