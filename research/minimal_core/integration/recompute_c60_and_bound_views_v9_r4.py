"""v9 R4: original C60 placement computation and R32 bound-view reconnection.

Reuse independently recovered data and original R28 computation, R29
typed-route functions, R32 exact view kernel and mode-local storage.
Do not claim old Merkle authentication, native F55 semantics, live authority
or a fully isolated/minimized process. The new binding facade is a finite,
read-only research view, not a new operational credential.
"""
import ast,copy,json,shutil,sys,tempfile,types
from collections import Counter,defaultdict
from dataclasses import dataclass,replace,asdict
from itertools import combinations,product
from pathlib import Path
from . import recompute_closed_and_r31_v9_r3 as r3
from . import recompute_closed_and_r31_v9_r3_independent as r3i
from research.minimal_core.memoryos import r32,compact_catalog as compact,verify_adaptive_retained as v1
from research.minimal_core.memoryos.inputs import CORE,HERE as MEM,h,seal,blob,need,expected
r2=r3.r2
PRE=CORE/'evidence/integration/reassembly-v9-r3-closed-and-r31-independent'
REC=CORE/'recovered_local'
CAP=CORE/'recovery_capsules/20261207_restart_v1'
R3_RECEIPT='e07939daeb501ea2a7536398269ed29dd6dcfce5'
R28_SOURCE='d5a0c71ba68c612b9f98db1b2e9691c4af2215a8'
R28_RESULT='490177a34b133c6baaf2327304c7b303178a85e7'
MAIN='dce57c3ac431a4d6b27ebcad2e156bc770198515'
HIST='37ec1b132a134bc220148e51ad8c8b49e5e6d8b0'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):r2.write(p,v)
def raw(x):return seal(x)+b'\n'
def verify_prior():
    r3i.verify_prior()
    need(blob(PRE/'receipt.json')==R3_RECEIPT,'R3_independent_receipt')
    rec=read(PRE/'receipt.json')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(rec['status']=='SCOPED_REASSEMBLY_V9_R3_INDEPENDENT_PASS' and rec['tested_head']=='150255ed109ae7ae5985623cbf8308e20360ed1b' and actual==rec['files'] and len(actual)==67 and actual['result.json']==r3i.RESULT,'R3_independent_bytes')
    need(rec['r31']['original_results']==2 and rec['r31']['binding_count']==920 and rec['r26']['missing_original_values']==1,'R3_scope')
    r3.pin(REC/'r28_local/c60_memory_descent.py',R28_SOURCE)
    r3.pin(REC/'r28_local/r28_result.json',R28_RESULT)
    r3.pin(Path(r32.__file__),'ed99a9c8ec3790b9bb864646962f840b8fb14a3a')
    r3.pin(Path(compact.__file__),'c3883cf2518f28d29d13c316956f13fab1215f3f')
    r3.pin(Path(v1.__file__),'6a372b3a5fdaf10a515cafe65b6495173b520365')
    r3.pin(CAP/'restart_manifest.json','4dc49808cccd1003e7abf773203081aa75c15')
    v1.receipt();r32.check_inputs()
    return rec

def geometry_module():
    p=r3.pin(REC/'r28_local/c60_memory_descent.py',R28_SOURCE)
    nodes=ast.parse(p.read_bytes()).body
    # Original constructors only, no import of lost response_quotient.
    selected=r2.interval(nodes,'HEAD','main')
    m=types.ModuleType('recovered_r28_geometry')
    m.__file__=str(p);m.__dict__.update(Counter=Counter,defaultdict=defaultdict,combinations=combinations,product=product,json=json,seal=seal,H=h)
    sys.modules[m.__name__]=m
    exec(compile(ast.Module(body=selected,type_ignores=[]),str(p),'exec'),m.__dict__)
    old=next(n for n in nodes if isinstance(n,ast.FunctionDef) and n.name=='main')
    start=next(i for i,n in enumerate(old.body) if 'original_triangle_incidence' in ast.unparse(n))
    end=next(i for i,n in enumerate(old.body) if 'source_mutation' in ast.unparse(n))
    need(start<end,'R28_computation_boundary')
    fn=ast.parse('''def replay_geometry(histories,graph,source,rq):
        return dict(geometry=dict(vertices=len(darts),edges=len(edges),faces=len(faces),sites=len(sites),flags=len(flags),all_arrows=len(arrows),strict_arrows=len(strict),face_fibre_sizes=dict(Counter(str(len(supports['face',f])) for f in faces))),counts=dict(counts),same_response_pairs=len(pairs),mixed_witness_examples=mixed,separate_revocation=dict(a=a,b=b,revoked=rev),fault_tests=faults)
''').body[0]
    fn.body=old.body[start:end]+fn.body
    exec(compile(ast.fix_missing_locations(ast.Module(body=[fn],type_ignores=[])),str(p),'exec'),m.__dict__)
    return m

def restore28(out,records,graph,mi,k5):
    out.mkdir(parents=True,exist_ok=False);g=geometry_module()
    prior=read(REC/'r28_local/r28_result.json');saved=read(r3.PRE/'context_image.json')
    need(len(saved)==742 and h((r3.PRE/'context_image.json').read_bytes())==g.R27_IMAGE,'restored_R27_image')
    need(h(Path(g.__file__).read_bytes())==prior['source_sha256'] and g.BLOBS==prior['sources'],'original_R28_source')
    from .reassembly_frontier import git
    for path,oid in g.BLOBS.items():
        for ref in (HIST,MAIN):
            need(git('rev-parse',ref+':'+path).decode().strip()==oid,'formal_source_pin:'+path)
    histories={}
    for node in graph:
        label,n=node.rsplit(':',1);n=int(n);rec=records[label]
        want=r2.binding(label,n,rec,h(seal(rec['payload'])))
        rows={c:saved[f'root/{c}/{label}/{n}'] for c in 'ABCD'}
        need(all(x['binding']==want for x in rows.values()),'history_binding')
        histories[node]=dict(binding=want,classes={c:rows[c]['node'] for c in 'ABCD'})
    need(len(histories)==99,'history_inventory')
    closures=r32.ancestors(graph)
    result=g.replay_geometry(histories,graph,types.SimpleNamespace(ancestors=lambda n:closures[n]),types.SimpleNamespace(mi=mi))
    need(result=={k:prior[k] for k in result},'original_R28_geometry_counts_witnesses')
    write(out/'geometry-result.json',result)
    # Restore the R29 original flag-placement checks using the same
    # anchored typed memory terms, not a claim of native F45 realization.
    old29=read(r2.pinned('r29_local/normal_r3/r29_result.json'))
    segments=[json.loads(x) for x in (r3.PRE/'r29_segments.jsonl').read_bytes().splitlines()]
    windows=[x for x in segments if x['kind']=='archived_signed_replay']
    need(len(windows)==64,'historical_window_inventory')
    flags=list(product(g.edges,range(2),range(2)));anchors={};counts=Counter();bindings=[]
    for e,i,j in flags:
        v=g.edgeEndpoints(e)[i];f=g.faceAt(e,j)
        need(g.inc(('vertex',v),('edge',e)) and g.inc(('edge',e),('face',f)) and g.inc(('vertex',v),('face',f)),'flag_support')
        anchors[e,i,j]=h(seal(k5.jsonval([e,i,j,v,f])));counts['flags']+=1
    need(len(set(anchors.values()))==360,'flag_identity')
    for row in windows:
        label=row['history'];n=row['start'];r=records[label];ss=[]
        for j in range(n,n+5):
            a,b=r['frames'][j:j+2]
            ss.append(k5.segment(k5.bd(row['scope'],j,a,a[3]),k5.bd(row['scope'],j+1,b,b[3]),r['rr'][j]['ref']))
        flat,digest=k5.test_bundle(ss,Counter())
        need(k5.serial(flat)==row['effect'] and k5.effect_digest(flat)==row['effect_sha256'] and digest==row['route_witness_sha256'],'window_effect')
        views={}
        for e,i,j in flags:
            a=anchors[e,i,j];ts=[k5.TreeTerm(k,flat,a) for k in range(14)]
            route=k5.typed_route(k5.ROUTES[0],ts)
            need(route.src==ts[13] and route.dst==ts[0],'anchored_route')
            views[e,i,j]=route
        need(len({v.src.anchor for v in views.values()})==360,'anchored_identity');counts['window_flag_bindings']+=len(views)
        for e,i in product(g.edges,range(2)):
            a=views[e,i,0];b=views[e,i,1]
            need(a.src.effect==b.src.effect and a.src.anchor!=b.src.anchor and a!=b,'shared_edge_anchor_collapse');counts['shared_edge_pairs']+=1
        bindings.append(dict(history=label,start=n,record_sha256=h(seal(row)),effect_sha256=row['effect_sha256'],flag_anchor_digest=h(seal([anchors[x] for x in flags])),route_images_sha256=h(seal([k5.path_image(views[x]) for x in flags])),authority=False))
    need(dict(counts)==old29['flag_bindings'],'original_R29_flag_counts')
    write(out/'r29-flag-bindings.json',bindings)
    write(out/'flag-anchors.json',[dict(flag=k5.jsonval(x),anchor=anchors[x]) for x in flags])
    report=dict(status='SCOPED_R28_GEOMETRY_AND_R29_FLAG_REPLAY_PASS',geometry=result['geometry'],counts=result['counts'],same_response_pairs=result['same_response_pairs'],faults=result['fault_tests'],r29_flags=dict(counts),r28_original_geometry_result_equal=True,r28_full_original_run_certified=False,original_R27_merkle_read=False,formal_sources=g.BLOBS,formal_source_historical_head=HIST,formal_source_main_head=MAIN,lean_executed=False,native_F45_F54_F55_semantics_proved=False,authority=False)
    write(out/'result.json',report)
    print('PASS original R28 geometry 360 flags, 7680 mixed descents rejected; R29 23040 flag placements',flush=True)
    return report

class Bindings:
    """Retain original record and binding bytes; never infer origin from view."""
    def __init__(self,e,g):
        atlas=r3.PRE/'shared_atlas.json';segments=r3.PRE/'r29_segments.jsonl'
        need(h(atlas.read_bytes())==r2.EXPECTED[30][2] and h(segments.read_bytes())==r2.EXPECTED[29][2],'bound_source_pins')
        image=read(atlas);rows=[json.loads(x) for x in segments.read_bytes().splitlines()]
        need(image['objects']=={e.root:e.atlas} and len(rows)==len(image['bindings'])==920,'bound_atlas')
        bs=[];rs=[]
        for i,(b,row) in enumerate(zip(image['bindings'],rows,strict=True)):
            n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
            origin=f"{row['history']}:{n}"
            want=dict(index=i,record_sha256=h(seal(row)),effect_sha256=row['effect_sha256'],route_witness_sha256=row['route_witness_sha256'],origin=origin,atlas_sha256=e.root,kind=row['kind'],authority_granted=False)
            need(b==want and origin in e.graph and row['authority_granted'] is False and g.witness(row['effect_sha256'])==row['route_witness_sha256'],'bound_record')
            bs.append(seal(b));rs.append(seal(row))
        need(len(set(bs))==len(set(rs))==920,'bound_identity')
        self._bindings=tuple(bs);self._records=tuple(rs)
    def entry(self,i):
        if type(i) is not int or not 0<=i<len(self._bindings):raise r32.Missing('NO_DATA:binding_index')
        return json.loads(self._bindings[i]),json.loads(self._records[i])
    def match(self,i,b,row):
        want,old=self.entry(i)
        if b is None or row is None:raise r32.Missing('NO_DATA:binding_or_record')
        r32.need(seal(b)==self._bindings[i] and seal(row)==self._records[i] and h(seal(row))==want['record_sha256'],'binding_mismatch')
        return dict(index=i,binding_sha256=h(self._bindings[i]),record_sha256=want['record_sha256'],origin=want['origin'])

@dataclass(frozen=True)
class BoundState:
    index:int
    binding_sha256:str
    record_sha256:str
    inner:r32.State
@dataclass(frozen=True)
class BoundProposal:
    source:str
    index:int
    binding_sha256:str
    record_sha256:str
    inner:r32.Proposal

class BoundViews:
    """Read-only, retained-fixture view transactions; no action admission."""
    def __init__(self,model,bindings):
        self.model=model;self.bindings=bindings
    def view(self,root,mode):
        if type(root) is not int or type(mode) is not str or (root,mode) not in self.model.catalog:raise r32.Missing('NO_DATA:context')
        return self.model.catalog[root,mode]
    def revoked(self,subjects):
        if type(subjects) not in (tuple,list,set,frozenset) or any(type(x) is not str for x in subjects):raise r32.Invalid('revocation_schema')
        if not set(subjects)<=set(self.model.anc):raise r32.Missing('NO_DATA:provenance')
        return tuple(sorted(set(subjects)))
    def guard(self,i,b,row,revoked):
        ref=self.bindings.match(i,b,row)
        self.model.guard(ref['origin'],self.revoked(revoked))
        return ref
    def batch(self,root,mode,requests,revoked=()):
        view=self.view(root,mode);rev=self.revoked(revoked)
        r32.need(type(requests) in (tuple,list),'request_schema')
        accepted=[];held=[];seen=set()
        for i,b,row in requests:
            ref=self.bindings.match(i,b,row)
            r32.need(i not in seen,'duplicate_binding');seen.add(i)
            try:self.model.guard(ref['origin'],rev)
            except r32.Held:held.append(dict(ref,reason='HOLD:revoked_dependency'))
            else:accepted.append(ref)
        # No view payload read when nothing is eligible.
        value=self.model.read(view) if accepted else None
        return dict(root=root,mode=mode,view_pin=view.pin,accepted=accepted,held=held,payload=value,payload_sha256=h(seal(value)) if value is not None else None,authority=False,writeback=False)
    def start(self,i,b,row,root=0,mode='coarse'):
        ref=self.guard(i,b,row,())
        s=r32.State(ref['origin'],self.view(root,mode),0,r32.digest(['r32',ref['origin']]))
        return BoundState(i,ref['binding_sha256'],ref['record_sha256'],s)
    def check_state(self,s,b,row):
        r32.need(type(s) is BoundState and type(s.inner) is r32.State,'bound_state_type')
        ref=self.bindings.match(s.index,b,row)
        r32.need((s.binding_sha256,s.record_sha256,s.inner.origin)==(ref['binding_sha256'],ref['record_sha256'],ref['origin']),'bound_state_origin')
        r32.need(s.inner.view==self.view(s.inner.view.root,s.inner.view.mode),'untrusted_source_view')
        return ref
    def proposal(self,s,b,row,root,mode,revoked=()):
        ref=self.check_state(s,b,row);rev=self.revoked(revoked)
        self.model.guard(ref['origin'],rev)
        p=self.model.proposal(s.inner,self.view(root,mode),mode,rev)
        return BoundProposal(r32.digest(asdict(s)),s.index,s.binding_sha256,s.record_sha256,p)
    def commit(self,s,b,row,p,mode,revoked=()):
        try:
            ref=self.check_state(s,b,row);rev=self.revoked(revoked)
            r32.need(type(p) is BoundProposal and type(p.inner) is r32.Proposal,'bound_proposal_type')
            if (p.index,p.binding_sha256,p.record_sha256)!=(s.index,s.binding_sha256,s.record_sha256):raise r32.Held('HOLD:cross_binding_proposal')
            if p.source!=r32.digest(asdict(s)):raise r32.Held('HOLD:stale_bound_source')
            new,status=self.model.commit(s.inner,p.inner,mode,rev)
            return replace(s,inner=new),status
        except (r32.Missing,r32.Held,r32.Invalid) as exc:return s,str(exc)

def restore32(out,graph,g):
    out.mkdir(parents=True,exist_ok=False);e=r32.build()
    need(e.graph==graph and e.r31==read(PRE/'r31/r2/r31_r2_result.json') and e.root=='66e4c8ba5cc27fb30b231ee67cb5e472c341c7333c7f59e88229f9dd1b0262a7','recovered_R31_R32_inputs')
    manifest=read(CAP/'restart_manifest.json')
    pins={x['path'][len('views/'):]:x['sha256'] for x in manifest['r32']['files'] if x['path'].startswith('views/')}
    need(len(pins)==20,'prior_catalog_inventory')
    receipt=v1.receipt();source=v1.STORE/'catalog';index_pin=receipt['files']['catalog/index.json']
    binding=Bindings(e,g);requests=[(i,*binding.entry(i)) for i in range(920)]
    faults=[]
    def deny(name,fn,why):
        try:fn()
        except (ValueError,KeyError,TypeError) as exc:need(why in str(exc),'wrong_fault:'+name+':'+str(exc));faults.append(name)
        else:raise ValueError('fault_not_rejected:'+name)
    with tempfile.TemporaryDirectory(prefix='r32-bound-views-') as t:
        t=Path(t);ref=r32.Model(e,t/'reference');cat=t/'compact';shutil.copytree(source,cat)
        need({str(p.relative_to(t/'reference')):h(p.read_bytes()) for p in (t/'reference').rglob('*.json')}==pins,'original_20_files')
        model=compact.Model(e,cat,index_pin,pins)
        need(not model.io.get('coarse.json_reads') and not model.io.get('exact.json_reads'),'cold_index_only')
        a=BoundViews(ref,binding);b=BoundViews(model,binding)
        views=[];counts=Counter()
        for mode in ('coarse','exact'):
            before=dict(model.io)
            for root in range(9):
                x=a.batch(root,mode,requests);y=b.batch(root,mode,requests)
                need(x==y and len(y['accepted'])==920 and not y['held'] and y['authority'] is False,'all_binding_view_readouts')
                need(len(y['payload'])==93,'view_rows')
                counts['view_binding_pairs']+=920;counts['view_readouts']+=1
                views.append(dict(root=root,mode=mode,view_pin=y['view_pin'],payload_sha256=y['payload_sha256'],binding_refs_sha256=h(seal(y['accepted'])),accepted=len(y['accepted']),authority=False))
            other='exact' if mode=='coarse' else 'coarse'
            need(model.io.get(other+'.json_reads',0)==before.get(other+'.json_reads',0),'inactive_mode_read')
        restored={}
        for p in pins:
            folder,fn=p.split('/');restored[p]=h(raw(model.fetch(folder,fn[:-5])))
        need(restored==pins,'compact_original_20_files')
        write(out/'catalog-inventory.json',restored)
        # Actual binding guard in both view contexts, compared to the
        # separate forward reachability computation. No repeated view
        # loading for a refused request.
        for mode in ('coarse','exact'):
            before=dict(model.io)
            for i,bd,row in requests:
                for revoked in e.graph:
                    want=bd['origin'] in ref.fwd[revoked]
                    outcomes=[]
                    for m in (a,b):
                        try:m.guard(i,bd,row,(revoked,));outcomes.append(False)
                        except r32.Held:outcomes.append(True)
                    need(outcomes==[want,want],'binding_revocation')
                    counts['revocation_guard_pairs']+=1;counts['hypothetical_holds']+=int(want)
            need(dict(model.io)==before,'guard_loaded_payload')
        need(counts['revocation_guard_pairs']==182160 and counts['hypothetical_holds']==87404,'historical_revocation_counts')
        # A native R31 result selects a candidate view only. All 920
        # subjects re-enter the existing R32 proposal/commit checks.
        r31=e.r31;cycles=[json.loads(x) for x in (PRE/'r31/r2/r31_r2_cycles.jsonl').read_bytes().splitlines()]
        schedule=[]
        for root,stage in zip((0,2,5,8),r31['sequence'],strict=True):
            rs=[x for x in cycles if x['cycle_id'].split('/')[0]==stage['name']]
            need(len(rs)==stage['cycles'] and rs[-1]['status']=='NO_CHANGE' and rs[-1]['final_support']==stage['final_support'] and all(h(seal({k:v for k,v in x.items() if k!='receipt_sha256'}))==x['receipt_sha256'] for x in rs),'native_candidate_stage')
            schedule.append(dict(root=root,mode=stage['mode'],support=stage['final_support'],native_final=rs[-1]['final_digest'],native_receipt=rs[-1]['receipt_sha256']))
        receipts=[];finals=set()
        def move(s,bd,row,root,mode):
            p=a.proposal(s,bd,row,root,mode);q=b.proposal(s,bd,row,root,mode)
            need(p==q,'bound_proposal_changed')
            x,status=a.commit(s,bd,row,p,mode);y,actual=b.commit(s,bd,row,q,mode)
            need((x,status)==(y,actual) and status in ('ADOPTED_LOCAL_VIEW','NO_CHANGE'),'bound_commit_changed')
            need((x.index,x.binding_sha256,x.record_sha256,x.inner.origin)==(s.index,s.binding_sha256,s.record_sha256,s.inner.origin),'binding_lineage')
            return x,status
        for i,bd,row in requests:
            s=a.start(i,bd,row);need(s==b.start(i,bd,row),'bound_genesis')
            stages=[]
            for stage in schedule:
                prior=r32.digest(asdict(s));s,status=move(s,bd,row,stage['root'],stage['mode'])
                need(s.inner.view==b.view(stage['root'],stage['mode']) and b.model.targets[stage['mode']]==tuple(stage['support']),'native_support_binding')
                counts['bound_transitions']+=1;counts[status]+=1
                stages.append(dict(**stage,status=status,source=prior,result=r32.digest(asdict(s)),lineage=s.inner.lineage,revision=s.inner.revision))
            need(s.inner.revision==3,'bound_revision')
            finals.add(r32.digest(asdict(s)));receipts.append(dict(index=i,binding_sha256=s.binding_sha256,record_sha256=s.record_sha256,origin=s.inner.origin,stages=stages,authority=False))
        need(len(finals)==920 and counts['bound_transitions']==3680 and counts['ADOPTED_LOCAL_VIEW']==2760 and counts['NO_CHANGE']==920,'distinct_bound_transitions')
        write(out/'bound-transition-receipts.json',receipts)
        # Distinct records can share an origin; the outer bound proposal
        # must not cross even when the old R32 state is byte-identical.
        i,bd,row=requests[0];j,bd2,row2=next(x for x in requests[1:] if x[1]['origin']==bd['origin'])
        s=b.start(i,bd,row);z=b.start(j,bd2,row2);need(s.inner==z.inner and s!=z,'same_origin_distinct_record')
        p=b.proposal(s,bd,row,2,'exact')
        def roll(name,state,bb,rr,proposal,ctx,rev,why):
            got,status=b.commit(state,bb,rr,proposal,ctx,rev)
            need(got==state and r32.digest(asdict(got))==r32.digest(asdict(state)) and why in status,'rollback:'+name+':'+status);faults.append(name)
        roll('cross_binding_same_origin',z,bd2,row2,p,'exact',(),'cross_binding_proposal')
        roll('changed_context',s,bd,row,p,'coarse',(),'context_changed')
        roll('revoked_origin',s,bd,row,p,'exact',(bd['origin'],),'revoked_dependency')
        unrelated=next(x for x in e.graph if x not in model.anc[bd['origin']])
        roll('changed_revocation_epoch',s,bd,row,p,'exact',(unrelated,),'revocation_epoch_changed')
        moved,_=move(s,bd,row,1,'coarse')
        roll('stale_bound_state',moved,bd,row,p,'exact',(),'stale_bound_source')
        deny('cross_record',lambda:b.proposal(s,bd,row2,2,'exact'),'binding_mismatch')
        deny('cross_binding',lambda:b.proposal(s,bd2,row,2,'exact'),'binding_mismatch')
        deny('authority_injection',lambda:b.proposal(s,dict(bd,authority_granted=True),row,2,'exact'),'binding_mismatch')
        deny('missing_binding',lambda:b.batch(0,'coarse',[(i,None,row)]),'binding_or_record')
        deny('missing_record',lambda:b.batch(0,'coarse',[(i,bd,None)]),'binding_or_record')
        deny('boolean_binding_index',lambda:b.batch(0,'coarse',[(True,bd,row)]),'binding_index')
        deny('duplicate_binding',lambda:b.batch(0,'coarse',[requests[0],requests[0]]),'duplicate_binding')
        deny('unknown_revocation',lambda:b.batch(0,'coarse',[],('unknown',)),'NO_DATA:provenance')
        deny('boolean_root',lambda:b.batch(True,'coarse',[]),'NO_DATA:context')
        deny('invalid_context',lambda:b.batch(0,'unknown',[]),'NO_DATA:context')
        deny('revocation_schema',lambda:b.batch(0,'coarse',[],'bad'),'revocation_schema')
        before=dict(model.io);allheld=b.batch(0,'exact',requests,tuple(e.graph));empty=b.batch(0,'exact',[])
        need(len(allheld['held'])==920 and not allheld['accepted'] and allheld['payload'] is None and empty['payload'] is None and dict(model.io)==before,'all_held_no_payload')
        mixed_rev=next(n for n in e.graph if 0<sum(x[1]['origin'] in ref.fwd[n] for x in requests)<920)
        mix=[]
        for mode in ('coarse','exact'):
            x=a.batch(0,mode,requests,(mixed_rev,));y=b.batch(0,mode,requests,(mixed_rev,))
            need(x==y and x['held'] and x['accepted'],'mixed_batch')
            mix.append(dict(mode=mode,revoked=mixed_rev,accepted=len(x['accepted']),held=len(x['held']),payload_sha256=x['payload_sha256'],authority=False))
        # A physically absent inactive mode remains dormant.
        path=cat/'exact.json';original=path.read_bytes();path.unlink()
        roll('missing_exact',s,bd,row,p,'exact',(),'NO_DATA')
        cold=compact.Model(e,cat,index_pin,pins);z=BoundViews(cold,binding);z.batch(0,'coarse',requests)
        need(not cold.io.get('exact.json_reads'),'coarse_without_exact')
        path.write_bytes(original+b' ')
        roll('corrupt_exact',s,bd,row,p,'exact',(),'object_hash')
        path.write_bytes(original)
        path=cat/'coarse.json';original=path.read_bytes();path.unlink()
        cold=compact.Model(e,cat,index_pin,pins);z=BoundViews(cold,binding);z.batch(0,'exact',requests)
        need(not cold.io.get('coarse.json_reads'),'exact_without_coarse')
        path.write_bytes(original)
        need({x.name:h(x.read_bytes()) for x in cat.iterdir()}=={x.name:h(x.read_bytes()) for x in source.iterdir()},'compact_source_unchanged')
        write(out/'view-bindings.json',views);write(out/'mixed-revocation-batches.json',mix)
    need(counts['view_binding_pairs']==16560 and counts['view_readouts']==18,'all_bound_views')
    result=dict(status='SCOPED_R32_FULL_BINDING_VIEW_RECONNECTION_PASS',bindings=920,views=18,restored_original_catalog_files=20,counts=dict(counts),distinct_final_bound_states=len(finals),faults=faults,mixed_batches=mix,all_held_no_payload=True,empty_no_payload=True,coarse_without_exact=True,exact_without_coarse=True,native_R31_candidate_schedule=schedule,native_schedule_replayed_not_reexecuted=True,original_R32_geometry_model_reused=True,mode_local_file_io_only=True,oracle_preloads_both_modes=True,production_authority=False,authority=False,full_integration=False)
    write(out/'result.json',result)
    print('PASS R32 all 920 bindings, 18 views, 16560 view-binding pairs, 182160 guards, 3680 transitions',flush=True)
    return result

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False);verify_prior()
    repo=CORE.parents[1];b,pin,pins,inv=r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='reassembly-v9-r4-') as t:
        r23=r2.v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
        records,graph,ev,lc,mi=r2.fixed_records(repo,r23)
        rq,ct,k5,g=r2.modules(lc)
        a=restore28(out/'r28',records,graph,mi,k5)
        z=restore32(out/'r32',graph,g)
    verify_prior()
    write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R4_C60_AND_BOUND_VIEWS_PASS',r28=a,r32=z,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r27_merkle=False,original_r28_full_replay=False,original_r29_full_replay=False,original_r30_full_replay=False,original_r31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='original finite R28 placement and R29 flag computations on restored R27 image, full 920-binding read-only R32 view facade over unchanged R32 and compact kernels; no lost authentication, native semantic refinement or production activation'))
    print('SCOPED_REASSEMBLY_V9_R4_C60_AND_BOUND_VIEWS_PASS',flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS retained R3 independent 67 files and source pins')
    else:run(Path(sys.argv[1]))
