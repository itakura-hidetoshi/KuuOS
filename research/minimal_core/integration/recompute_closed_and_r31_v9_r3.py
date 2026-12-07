"""v9 R3: restore R26 finite response data and reconnect R31 to all 920 bindings.

Retained originals are immutable. R26's historical rq.context is missing.
The 131-value output is explicitly partial, not the original 132-value
image or an authenticated R24/R25 checkpoint. R31 uses real native v0.78
kernels and original gate/view algorithms with a new, explicit upstream
adapter. No historical authority is issued or promoted.
"""
import ast,copy,json,sys,tempfile,types
from collections import Counter
from dataclasses import replace
from itertools import combinations,product
from functools import lru_cache
from pathlib import Path
from . import recompute_geometry_v9_r2 as r2
from . import recompute_geometry_v9_r2_independent as r2i
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,h,seal,blob,need,expected
PRE=CORE/'evidence/integration/reassembly-v9-r2-recompute-independent'
REC=CORE/'recovered_local'
R2_RECEIPT='e8c69c4485197cbabeefb1f5589c7290415094fc'
R26_RESULT='9116b9121b5941238faa5690d4d131cd16167178'
R26_SOURCE='c525373917cc7ded7c455787cb8edbb74a02c80d'
R26_PARTIAL='315525aec3b44572507ad4d79f17735b9a38b1862ebff7d52a95563c5b0bbf5b'
R26_ORIGINAL='4f38fd94e889fb45a12b15e86a1bd065800253d1a6a6bea9d5a4303829b20b5e'
R31_SOURCE='402f156e055efb4089c922df8112a07cb49c31fc'
R31_R2_SOURCE='6c8f96e4c01df7e945a61efd8add990124d8e73c'
R31_R2_RESULT='f6bfb289f492ee72a395daf03007cad70d415c19'
R31_ORIGINAL_R1='eccdd4723b7c47be9e3b138bdb2825cff48b7bb5a377484646cc8cc35e814ecc'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):r2.write(p,v)
def raw(x):return seal(x)+b'\n'
def pin(p,oid):
    need(Path(p).is_file() and not Path(p).is_symlink() and blob(p)==oid,'source_pin:'+str(p));return Path(p)
def verify_prior():
    r2i.verify_prior()
    pin(PRE/'receipt.json',R2_RECEIPT);rec=read(PRE/'receipt.json')
    need(rec['status']=='SCOPED_R27_R29_R30_RECOMPUTATION_INDEPENDENT_PASS' and rec['tested_head']=='d375034304c4036b5b0e0a0737e0f0e34c66cbce' and rec['original_outputs']==3,'R2_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==12 and actual['result.json']==r2i.RESULT,'R2_complete_bytes')
    for n,(name,size,digest,oid) in r2.EXPECTED.items():
        p=pin(PRE/name,oid);need(len(p.read_bytes())==size and h(p.read_bytes())==digest,'restored_original_bytes')
    pin(REC/'r26_local/closed_response.py',R26_SOURCE)
    pin(REC/'r26_local/closed_result.json',R26_RESULT)
    pin(REC/'r31_local/r31_self_organizing_memory.py',R31_SOURCE)
    pin(REC/'r31_local/r31_readout_view_r2.py',R31_R2_SOURCE)
    pin(REC/'r31_local/normal_r2/r31_r2_result.json',R31_R2_RESULT)
    return rec
def sliced(path,oid,name,names,env,transform=None):
    path=pin(path,oid);nodes=r2.named(ast.parse(path.read_bytes()).body,names)
    if transform:transform(nodes)
    m=types.ModuleType(name);m.__file__=str(path);m.__dict__.update(env);sys.modules[name]=m
    exec(compile(ast.Module(body=nodes,type_ignores=[]),str(path),'exec'),m.__dict__)
    return m
def restore26(out,records,graph,rq,ct):
    out.mkdir(parents=True,exist_ok=False);prior=read(REC/'r26_local/closed_result.json')
    ctx=read(PRE/'context_image.json')
    class Held(ValueError):pass
    def make_probe(p,tip,last):
        p=copy.deepcopy(p);p.update(parent=tip,at=last+1,expires=last+51);return p
    rq.make_probe=make_probe;rq.Held=Held
    c=r2.extract('r26_local/closed_response.py','recover_r26_original_slice',lambda ns:r2.named(ns,{'CAP','R2_ANCHOR','ClosedDAG','close'}),dict(rq=rq,seal=seal,h=h,need=need,OPS=ct.BASE,json=json))
    E=c.ClosedDAG();D=c.ClosedDAG();roots={};pairs={};count=Counter()
    for label in sorted(records):
        r=records[label]
        for n,f in enumerate(r['frames']):
            e,d=c.close(f[:3],f[:3],r['b'],r['pr'],r['payload'],E,D,count,c.CAP)
            pairs[label,n]=(e,d);b=r2.binding(label,n,r,h(seal(r['payload'])))
            need(b==ctx['root/A/'+label+'/'+str(n)]['binding'],'original_R27_root_binding')
            roots['root/'+label+'/'+str(n)]=dict(binding=b,**{'class':d,'exact_class':e})
    original_counts={k:v for k,v in prior['counts'].items() if k not in ('cache_edge_pairs','r2_regression_words')}
    need(dict(count)==original_counts and len(pairs)==99 and len(E.nodes)==183 and len(D.nodes)==32,'closed_response_counts')
    longest=max(((k,D.longest(d)) for k,(e,d) in pairs.items()),key=lambda x:len(x[1]))
    key,word=longest;need(len(word)==prior['max_evaluated_depth']==6 and list(key)==[prior['longest_example']['history'],prior['longest_example']['seq']] and list(word)==prior['longest_example']['word'],'longest_closed_word')
    witnesses=[];classes={}
    for ix,(name,dag) in enumerate((('exact',E),('decision',D))):
        counts=Counter();ids={k:v[ix] for k,v in pairs.items()}
        for a,b in combinations(sorted(pairs),2):
            x,y=ids[a],ids[b];w=dag.witness(x,y)
            if x==y:need(w is None,'false_witness');counts['same']+=1
            else:
                need(w and dag.trace(x,w)!=dag.trace(y,w),'distinct_witness')
                counts['distinct']+=1;witnesses.append(dict(projection=name,a=list(a),b=list(b),word=list(w)))
        classes[name]=dict(count=len(set(ids.values())),pairs=dict(counts))
    need(classes==prior['classes'] and len(witnesses)==prior['witness_count']==9249,'closed_classes')
    values=dict(roots);values.update({'decision/'+str(i):dict(edges={op:[json.loads(o),child] for op,(o,child) in zip(ct.BASE,edges)}) for i,edges in D.nodes.items()})
    data=raw(values);need(len(values)==131 and len(data)==76265 and h(data)==R26_PARTIAL,'historical_partial_candidate_hash')
    (out/'r26_131_values_candidate.json').write_bytes(data)
    # Full exact response DAG is a new explicitly scoped output, not the
    # historical 132-value decision image.
    write(out/'exact-response-dag.json',{'schema':'r26_reconstructed_exact_response_dag_v1','nodes':{str(i):dict(edges={op:[json.loads(o),child] for op,(o,child) in zip(ct.BASE,edges)}) for i,edges in E.nodes.items()},'root_classes':{label+'/'+str(n):e for (label,n),(e,d) in pairs.items()},'authority':False})
    (out/'closed_witnesses_recomputed.jsonl').write_bytes(b''.join(raw(x) for x in witnesses))
    compared=0;short_words=0
    def compare(e,d,j):
        nonlocal compared
        node=ctx['node/A/'+str(j)]
        for op,(o,a),(v,b) in zip(ct.BASE,E.nodes[e],D.nodes[d]):
            u,k=node['edges'][op]
            need(json.loads(v)==u==rq.project(json.loads(o)) and (a is None)==(b is None)==(k is None),'R27_A_closed_response')
            compared+=1
            if a is not None:compare(a,b,k)
    def bounded(j,w):
        result=[]
        for op in w:
            u,j=ctx['node/A/'+str(j)]['edges'][op];result.append(u)
            if u['status']=='BLOCKED':break
        return result
    for (label,n),(e,d) in pairs.items():
        j=ctx['root/A/'+label+'/'+str(n)]['node'];compare(e,d,j)
        for depth in range(1,4):
            for w in product(ct.BASE,repeat=depth):
                need([json.loads(o) for o in D.trace(d,w)]==bounded(j,w),'R27_A_short_word');short_words+=1
    need(compared==4626 and short_words==81081,'new_R27_comparison_counts')
    checks=[]
    def deny(label,fn,typ,reason):
        try:fn()
        except typ as ex:need(reason in str(ex),'wrong_refusal:'+label);checks.append(label)
        else:raise ValueError('expected_refusal:'+label)
    r=records[key[0]];f=r['frames'][key[1]][:3]
    deny('open_frontier_cap',lambda:c.close(f,f,r['b'],r['pr'],r['payload'],c.ClosedDAG(),c.ClosedDAG(),Counter(),3),Held,'open_frontier_cap')
    d=pairs[key][1];trace=[json.loads(o) for o in D.trace(d,word)]
    need(trace==prior['longest_example']['trace'] and D.trace(d,word+('HARVEST',)*100)==D.trace(d,word),'terminal_stop')
    # Preserve the unknown context rather than creating a guessed original.
    write(out/'missing-context.json',dict(status='NO_DATA',missing='original response_quotient.context(base,cp)',expected_full_sha256=R26_ORIGINAL,expected_full_bytes=prior['decision_image_bytes'],recovered_partial_sha256=h(data),recovered_partial_bytes=len(data),original_context_count=1,original_r24_anchor=ctx['context']['r24_anchor'],original_r25_anchor=ctx['context']['r25_anchor'],known_outer_context=dict(version='r26_closed_symbolic_decision_v1',prior_candidate_anchor=c.R2_ANCHOR,closure_source_sha256=prior['source_sha256'],safety_cap=c.CAP,rule='all candidate edges have a verified continuation; all terminal edges are BLOCKED; fixed history-relative symbolic alphabet only',authority_granted=False),original_context_recovered=False,original_merkle_recovered=False,authority=False))
    result=dict(status='SCOPED_R26_PARTIAL_CLOSED_RESPONSE_RECOMPUTED',values=131,expected_original_values=132,original_bytes_match=False,partial_sha256=h(data),exact_nodes=183,decision_nodes=32,classes=classes,counts=dict(count),witnesses=9249,r27_a_edge_comparisons=compared,r27_a_short_word_comparisons=short_words,original_R2_regression_executed=False,original_fault_suite_executed=False,original_context_recovered=False,original_merkle_recovered=False,checks=checks,terminal_stop=True,authority=False)
    write(out/'result.json',result);print('PASS R26 partial 131 values, 9249 witnesses, 4626 edges and 81081 new R27 comparisons',flush=True)
    return result

def restore31(out,graph,g):
    out.mkdir(parents=True,exist_ok=False)
    from runtime import kuuos_self_organization_cycle_v0_78 as so
    from runtime import kuuos_self_organization_types_v0_78 as st
    from runtime import kuuos_self_organization_supervisor_v0_78 as sup
    from runtime import kuuos_gauge_field_self_organization_types_v0_60 as digest_source
    native_pins={so:'143209ae860586c251a05681093d23886ae9a005',st:'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678',sup:'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b',digest_source:'8d9e200ca7bd646cb994178cf3c222e7e15c02e7'}
    for m,oid in native_pins.items():pin(Path(m.__file__),oid)
    source=Path(digest_source.__file__).read_text()
    frag=source[source.index('def canonical_digest'):source.index('\n\n\ndef _vector')+1]
    def fp(s):
        n=0
        for c in s:n=(n*131+ord(c))&0xffffffff
        return n
    need(len(frag.encode())==261 and [(len(s),fp(s)) for s in frag.split('\n')]==[(40,3814404762),(33,892748082),(31,3681820484),(90,671061770),(62,1180903592),(0,0)],'native_digest_fragment')
    # Original R31 native algorithms are run unchanged except two explicit
    # preflight adaptations: verified actual imported runtime paths, and the
    # verified canonical_digest fragment instead of a fragment-only module.
    def adapt_r1(nodes):
        main=next(n for n in nodes if isinstance(n,ast.FunctionDef) and n.name=='main')
        need(isinstance(main.body[1],ast.For) and 'BLOBS.items()' in ast.unparse(main.body[1]) and ast.unparse(main.body[2]).startswith('frag = Path(digest_source.__file__)') and ast.unparse(main.body[3]).startswith("frag = 'def canonical_digest'"),'original_R1_preflight_shape')
        main.body=main.body[:1]+main.body[4:]
    g.MAIN='1b7cfe8264011fdd6964020caea19437d6ee52c2';g.fp=fp
    r1=sliced(REC/'r31_local/r31_self_organizing_memory.py',R31_SOURCE,'recovered_r31_original',
      {'MAIN','RESEARCH','BLOBS','LEAN','PINS','SENSORS','COARSE','MODES','PROTECTED','Missing','Held','blob','read','canon','support','initial','context','table_for','partition','Evidence','POLICY','cycle','run_stage','main'},
      dict(so=so,st=st,sup=sup,digest_source=digest_source,frag=frag,r30=g,H=h,seal=seal,need=need,Path=Path,json=json,Counter=Counter,combinations=combinations,product=product,replace=replace,sha1=__import__('hashlib').sha1,deepcopy=copy.deepcopy),adapt_r1)
    from research.minimal_core.r23 import memory_image as mi
    original_evidence=r1.Evidence
    class RecoveredEvidence(original_evidence):
        def __init__(self):
            old=REC/'r30_local/normal_r3'
            sources=[old/'r30_result.json',old/'obstruction_evidence.json',PRE/'shared_atlas.json',PRE/'r29_segments.jsonl',MEM/'data/r23/provenance-image.json',REC/'r31_local/r31_self_organizing_memory.py',REC/'r31_local/r31_readout_view_r2.py']
            self.pins={str(p):h(p.read_bytes()) for p in sources}
            self.pins[str(PRE/'shared_atlas.json')]=r2.EXPECTED[30][2]
            self.pins[str(PRE/'r29_segments.jsonl')]=r2.EXPECTED[29][2]
            self.pins[str(MEM/'data/r23/provenance-image.json')]=expected()['provenance-image.json']
            self.stable()
            self.prev=read(old/'r30_result.json');self.obs=read(old/'obstruction_evidence.json')
            self.image=read(PRE/'shared_atlas.json');self.root=self.prev['storage']['atlas_sha256'];self.atlas=self.image['objects'][self.root]
            need(h(seal(self.atlas))==self.root,'atlas_hash')
            self.records=[json.loads(x) for x in (PRE/'r29_segments.jsonl').read_bytes().splitlines()]
            self.graph=copy.deepcopy(graph);self.affected={r:mi.affected(graph,{r}) for r in graph}
            self.ancestors={n:{r for r,a in self.affected.items() if n in a} for n in graph}
            self.bindings=self.image['bindings'];need(len(self.bindings)==len(self.records)==920,'binding_count')
            for i,(b,row) in enumerate(zip(self.bindings,self.records,strict=True)):
                n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
                need(b['index']==i and b['origin']==f"{row['history']}:{n}" and b['origin'] in self.graph and b['atlas_sha256']==self.root and b['record_sha256']==h(seal(row)) and b['effect_sha256']==row['effect_sha256'] and b['route_witness_sha256']==row['route_witness_sha256']==g.witness(row['effect_sha256']) and b['authority_granted'] is False and row['authority_granted'] is False,'source_binding')
            I=(0,1,2);A=(1,0,2);B=(0,2,1)
            def compose(x,y):return tuple(x[y[i]] for i in range(3))
            def inverse(x):return tuple(x.index(i) for i in range(3))
            assignment=[I]*21;i,j=self.atlas['sensor_edge_tags'];assignment[i]=A;assignment[j]=B
            self.rows={}
            for label,sec in self.atlas['sections'].items():
                w=tuple(sec['exact_edge_word']);family=g.family(tuple(sec['anchor']))
                need(g.descend(family)==tuple(sec['anchor']) and all(g.evaluate(root,family[root])==w for root in g.ROOTS),'exact_section')
                p=I
                for x in w:p=compose(p,assignment[abs(x)-1] if x>0 else inverse(assignment[abs(x)-1]))
                self.rows[label]=dict(abelian=g.abel(w),permutation=p,duplicate_permutation=p,trace=sum(i==v for i,v in enumerate(p)),word=w)
            need(len(self.rows)==93 and len(r1.partition(self.rows,r1.COARSE))==74 and len(r1.partition(self.rows,('word',)))==76,'sensor_inventory')
            need(self.rows['pair/0/0']['word']!=self.rows['commutator_cube']['word'] and all(self.rows['pair/0/0'][k]==self.rows['commutator_cube'][k] for k in r1.COARSE),'invisible_obstruction')
            need(list(self.rows['commutator']['permutation'])==self.obs['sensor']['commutator']['permutation'] and list(self.rows['commutator_cube']['permutation'])==self.obs['sensor']['cube']['permutation'],'recorded_sensor')
            self.protected=dict(archive_retained=1.,binding_count=920.,obstruction_count=144.,original_word_count=76.,provenance_nodes=99.,authority_granted=0.)
            need(sum(len(x['mismatches']) for x in self.obs['tamper'])==144 and len(graph)==99,'protected_inventory')
            self.cost={s:len(r1.canon([v[s] for v in self.rows.values()])) for s in r1.SENSORS}
            self.count=Counter()
    r1.Evidence=RecoveredEvidence
    one=out/'r1';r1.main(one)
    path=one/'r31_result.json';one_hash=h(path.read_bytes());one_result=read(path)
    need(one_result['status']=='LOCAL_R31_SCOPED_SELF_ORGANIZATION_PASS' and one_result['domain_sections']==93 and one_result['word_classes']==76 and one_result['coarse_classes']==74,'R31_R1_scope')
    need(one_result['counts']['binding_queries']==1840 and one_result['counts']['revocation_relation_checks']==182160,'R31_R1_bindings')
    need(one_result['rollback']['status']=='ROLLED_BACK' and one_result['rollback']['source_restored'] is True,'R31_R1_rollback')
    # R2 source repeats R1 normal/optimized equality internally. Here that
    # is checked by the external two-process workflow, not by copying bytes
    # to a fake optimized path. Only those two checks are moved outward.
    def adapt_r2(nodes):
        main=next(n for n in nodes if isinstance(n,ast.FunctionDef) and n.name=='main')
        removed=[]
        def is_repeat(n):
            if isinstance(n,ast.Expr) and isinstance(n.value,ast.Call) and len(n.value.args)==2:
                a=n.value.args[1]
                if isinstance(a,ast.Constant) and a.value in ('r1_repeat','r1_unchanged'):
                    removed.append(a.value);return True
            return False
        main.body=[n for n in main.body if not is_repeat(n)]
        need(removed==['r1_repeat','r1_unchanged'],'original_R2_repeat_check_shape')
    two=sliced(REC/'r31_local/r31_readout_view_r2.py',R31_R2_SOURCE,'recovered_r31_readout_original',
      {'R1_SOURCE','put','get','unpack','construct_view','read_view','independent_ancestors','binding_guard','main'},
      dict(r1=r1,H=h,canon=r1.canon,need=need,Missing=r1.Missing,Held=r1.Held,R1=path,HERE=out,Path=Path,json=json,Counter=Counter,combinations=combinations,deepcopy=copy.deepcopy,lru_cache=lru_cache),adapt_r2)
    two.main(out/'r2')
    need(h(path.read_bytes())==one_hash,'R1_retained_bytes')
    new=read(out/'r2/r31_r2_result.json');old=read(REC/'r31_local/normal_r2/r31_r2_result.json')
    need(new['status']==old['status'] and new['counts']==old['counts'] and new['faults']==old['faults'],'R31_R2_counts_faults')
    def without_pin(x):
        if isinstance(x,dict):return {k:without_pin(v) for k,v in x.items() if k not in ('r1_sha256','manifest_sha256')}
        if isinstance(x,list):return [without_pin(v) for v in x]
        return x
    need(without_pin(new)==without_pin(old),'R31_R2_only_predecessor_identity_may_differ')
    exact1=one_hash==R31_ORIGINAL_R1
    exact2=(out/'r2/r31_r2_result.json').read_bytes()==(REC/'r31_local/normal_r2/r31_r2_result.json').read_bytes()
    need(exact1==exact2,'R31_R1_R2_identity_consistency')
    need(new['best']['coarse']['total_bytes']==6955 and new['best']['exact']['total_bytes']==4068 and new['best']['coarse']['active']==['abelian','trace'] and new['best']['exact']['active']==['word'],'scoped_view_targets')
    result=dict(status='SCOPED_R31_RECONNECTED_NATIVE_AND_READOUT_PASS',r1_result_sha256=one_hash,r1_original_sha256=R31_ORIGINAL_R1,r1_exact_original_result=exact1,r2_result_sha256=h((out/'r2/r31_r2_result.json').read_bytes()),r2_original_result_sha256=h((REC/'r31_local/normal_r2/r31_r2_result.json').read_bytes()),r2_exact_original_result=exact2,r1_counts=one_result['counts'],r2_counts=new['counts'],best=new['best'],sequence=new['sequence'],rollback=one_result['rollback'],native_source_blobs={Path(m.__file__).name:oid for m,oid in native_pins.items()},all_920_bindings=True,original_upstream_authentication_restored=False,original_R30_gauge_fragment_replayed=False,original_full_run_certified=False,authority=False)
    write(out/'result.json',result);print('PASS R31 920 bindings, original native and view gate executions, 182160 revocation guards in R2; R1/R2 original result exact',exact1,exact2,flush=True)
    return result

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False);verify_prior()
    repo=CORE.parents[1];b,pin,pins,inv=r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='reassembly-v9-r3-') as tmp:
        r23=r2.v1.make_directory(Path(tmp)/'r23',b,pin,pins,inv)
        records,graph,ev,lc,mi=r2.fixed_records(repo,r23)
        rq,ct,k5,g=r2.modules(lc)
        a=restore26(out/'r26',records,graph,rq,ct)
        z=restore31(out/'r31',graph,g)
    verify_prior()
    write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R3_CLOSED_RESPONSE_AND_R31_PASS',r26=a,r31=z,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r27_merkle=False,original_r29_full_replay=False,original_r30_full_replay=False,original_r31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='R26 partial closed response replay and original R31 native/gate/view computation with independently recovered R29/R30 data, not lost context or original upstream authentication restoration'))
    print('SCOPED_REASSEMBLY_V9_R3_CLOSED_RESPONSE_AND_R31_PASS',flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS retained R2 independent 12 files and R26/R31 original source pins')
    else:run(Path(sys.argv[1]))
