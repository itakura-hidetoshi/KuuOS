"""R32: finite root-chart descent and transactional scoped memory views.
Read only reconstruction from available R29-R31 source and R23 evidence.
No native F55 map, no full R31 rerun, no actual revocation or authority.
"""
import ast, json, hashlib, zipfile, sys, copy, tempfile
from pathlib import Path
from types import SimpleNamespace
from itertools import product, permutations, combinations
from collections import Counter
from functools import lru_cache
from dataclasses import dataclass, replace, asdict

BASE=Path(__file__).resolve().parent.parent
PINS={
 'r29_local/k5_memory_composition_r3.py':'ffc98bc4cb4692804fe834cdc13b58082f0321067736cd82a31818c43fd33079',
 'r30_local/k5_memory_holonomy_r3.py':'46476ca81a5b0e80fbb3eeccf2c5ad737890c0085b756b804069087b5d417767',
 'r30_local/normal_r3/r30_result.json':'8c358d7dbb19af67795df8dc3b586ba80d927298e29f32489b8b11fe1c5e6b48',
 'r30_local/normal_r3/obstruction_evidence.json':'992616cde191b9c24f61305f7ba4ec352190136d7ff1054f0f28a3dc15faaf73',
 'r31_local/r31_self_organizing_memory.py':'a5c94f43fcba78cf5756f1a1c0bde1c45165c04a8e98aa13e5ddb072a73c3f05',
 'r31_local/r31_readout_view_r2.py':'e89cd2555618b6b3ceed0b6167f08cf39724fdd69dc651e12e2c1a1dec8eec0a',
 'r31_local/normal_r2/r31_r2_result.json':'e391e6a1457e916b90d5ef9f7bd44944d4ebb556c9ca3f0f7b3dc3b046ef094f',
 'github-actions-artifact-15957991959.zip':'ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05'}
MAIN='3d4b9492a1703bee003b67a64989811c8dd66e2a'
RESEARCH='362bc0e0ec7534cc4d362719b34bb843a1de85ef'
class Invalid(ValueError):pass
class Missing(ValueError):pass
class Held(ValueError):pass
def need(ok,msg):
 if not ok:raise Invalid(msg)
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def H(b):return hashlib.sha256(b).hexdigest()
def digest(x):return H(seal(x))
def read(p):
 if not p.is_file():raise Missing('NO_DATA:'+p.name)
 return p.read_bytes()
def load(p):return json.loads(read(p))
def put(p,x):
 p.parent.mkdir(parents=True,exist_ok=True);b=seal(x)+b'\n';p.write_bytes(b);return H(b)
def check_inputs():
 for name,pin in PINS.items():need(H(read(BASE/name))==pin,'input_pin:'+name)
def extract(path,names,ns):
 """Execute only named, inspected pure definitions/constant assignments from pinned source."""
 tree=ast.parse(read(BASE/path));picked=[];seen=set()
 for n in tree.body:
  key=n.name if isinstance(n,(ast.FunctionDef,ast.ClassDef)) else (n.targets[0].id if isinstance(n,ast.Assign) and len(n.targets)==1 and isinstance(n.targets[0],ast.Name) else None)
  if key in names:picked.append(n);seen.add(key)
 need(seen==set(names),'source_slice_inventory')
 exec(compile(ast.Module(body=picked,type_ignores=[]),str(BASE/path),'exec'),ns)
 return SimpleNamespace(**{k:ns[k] for k in names})

def build():
 check_inputs()
 k5=extract('r29_local/k5_memory_composition_r3.py',{'TAGS','FACE','LONG','SHORT','ROUTES','REVERSE','BLOBS','shapes','SHAPES','leaves','rotations','legs','route_tags','route_vertices','rotated','geom_check'},dict(lru_cache=lru_cache,need=need))
 k5.geom_check()
 g=extract('r30_local/k5_memory_holonomy_r3.py',{'ROOTS','D','PATHS','reduce_word','mul','inv','comm','abel','path_end','gens','validate_chart','coord','trans_gen','subst','transport','A','B','DEFECT','eval_gen','evaluate','family','mismatch','descend','face_routes'},dict(k5=k5,lru_cache=lru_cache,product=product,need=need))
 r1=extract('r31_local/r31_self_organizing_memory.py',{'SENSORS','COARSE','MODES','table_for','partition'},dict(need=need,Missing=Missing))
 r30=load(BASE/'r30_local/normal_r3/r30_result.json');obs=load(BASE/'r30_local/normal_r3/obstruction_evidence.json');r31=load(BASE/'r31_local/normal_r2/r31_r2_result.json')
 # Exact R30 anchor atlas, including all 93 named comparisons, reconstructed
 # from the actual K5 routes and checked against its separately recorded hash.
 words={f'pair/{i}/{j}':g.mul(g.inv(g.coord(0,i)),g.coord(0,j)) for i,j in product(g.ROOTS,repeat=2)}
 faces=[]
 for f in range(9):
  i,j,pos=g.face_routes(f);w=words[f'pair/{i}/{j}'];words[f'face/{f}']=w
  long=tuple(t+1 for t in k5.route_tags(k5.LONG[f]));short=tuple(t+1 for t in k5.route_tags(k5.SHORT[f]));rev=f in k5.REVERSE
  outward=g.mul(short,g.inv(long)) if rev else g.mul(long,g.inv(short));suffix=g.PATHS[i][pos+len(long):];base=g.mul(g.inv(suffix),g.inv(long if rev else short));based=g.mul(base,outward,g.inv(base))
  need(g.path_end(outward,k5.LONG[f][0])==k5.LONG[f][0] and g.path_end(base,0)==k5.LONG[f][0],'face_boundary')
  faces.append(dict(face=f,long=list(k5.LONG[f]),short=list(k5.SHORT[f]),global_long=i,global_short=j,position=pos,reversed_outward_orientation=rev,outward_graph_loop=list(outward),based_outward_graph_loop=list(based)))
 need(faces==obs['faces'],'face_evidence')
 words['defect']=(g.D,);words['commutator']=g.comm(g.coord(0,1),g.coord(0,2));words['commutator_cube']=g.mul(*(words['commutator'],)*3)
 words=dict(sorted(words.items()));exact={k:g.evaluate(0,w) for k,w in words.items()}
 # Independently implement finite permutation evaluation, not a claim of
 # executing full MemoryOS v0.72 kernel. Check its recorded witnesses.
 I=(0,1,2);A=(1,0,2);B=(0,2,1)
 def comp(x,y):return tuple(x[y[i]] for i in range(3))
 def inv(x):return tuple(x.index(i) for i in range(3))
 def s3(w,a):
  v=I
  for x in w:v=comp(v,a[abs(x)-1] if x>0 else inv(a[abs(x)-1]))
  return v
 for i,j in permutations(range(21),2):
  assignment=[I]*21;assignment[i]=A;assignment[j]=B
  if s3(exact['commutator'],assignment)!=I:break
 else:raise Invalid('no_sensor')
 atlas=dict(version='r30_nine_route_atlas_v1',roots=list(g.ROOTS),routes=[list(p) for p in g.PATHS],face_data=faces,sections={k:dict(anchor=list(w),exact_edge_word=list(exact[k])) for k,w in words.items()},defect_at_13=list(g.DEFECT),sensor_edge_tags=[i,j],source_blob=k5.BLOBS,scope='free comparison edge words, not native F55 words or lifecycle inverses')
 root=digest(atlas);need(root==r30['storage']['atlas_sha256'],'reconstructed_atlas_hash:'+root)
 rows={k:dict(abelian=g.abel(w),permutation=s3(w,assignment),duplicate_permutation=s3(w,assignment),trace=sum(t==v for t,v in enumerate(s3(w,assignment))),word=w) for k,w in exact.items()}
 need(len(r1.partition(rows,r1.COARSE))==74 and len(r1.partition(rows,('word',)))==76,'sensor_partition')
 for k,old in [('commutator',obs['sensor']['commutator']),('commutator_cube',obs['sensor']['cube'])]:
  need(list(exact[k])==old['edge_word'] and list(rows[k]['permutation'])==old['permutation'],'sensor_witness')
 # Real R23 independent artifact is pinned in its entirety, including graph.
 with zipfile.ZipFile(BASE/'github-actions-artifact-15957991959.zip') as z:
  need(z.testzip() is None and len(z.namelist())==12,'artifact_integrity');raw=z.read('provenance-image.json');need(H(raw)=='7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e','graph_pin');graph=json.loads(raw)
 need(len(graph)==99,'provenance_inventory')
 return SimpleNamespace(k5=k5,g=g,r1=r1,root=root,atlas=atlas,words=words,exact=exact,rows=rows,graph=graph,graph_hash=H(raw),r31=r31,obs=obs)

# View data is not authoritative. The catalog binds each generated view to
# externally pinned source bytes, then rechecks its entire finite readout.
def tupleize(x):return tuple(map(tupleize,x)) if isinstance(x,list) else x
@dataclass(frozen=True)
class View:
 root:int;mode:str;pin:str
@dataclass(frozen=True)
class State:
 origin:str;view:View;revision:int;lineage:str
@dataclass(frozen=True)
class Proposal:
 source:str;target:View;context:str;revocation_epoch:str

def ancestors(graph):
 @lru_cache(None)
 def visit(n,stack=()):
  need(n in graph and n not in stack,'graph_invalid')
  return frozenset([n]).union(*(visit(p,stack+(n,)) for p in graph[n]))
 return {n:visit(n) for n in graph}

def forward(graph,r):
 reached={r}
 while True:
  new=reached|{n for n,ps in graph.items() if reached.intersection(ps)}
  if new==reached:return new
  reached=new

class Model:
 def __init__(self,e,directory):
  self.e=e;self.d=directory;self.catalog={};self.anc=ancestors(e.graph);self.fwd={n:forward(e.graph,n) for n in e.graph};self.count=Counter()
  self.targets={m:tuple(v['active']) for m,v in e.r31['best'].items()}
  for m,a in self.targets.items():need(e.r1.table_for(e.rows,a,m)[0] is not None,'inexact_prior_support')
  # R31 exact readout is a projection to physical free words; R32 exact
  # chart also preserves normalized local words, even if evaluation collides.
  for r,m in product(e.g.ROOTS,e.r1.MODES):
   if m=='exact':data={k:list(w) for k,w in e.words.items()} # one shared root-0 anchor
   else:
    active=self.targets[m];table,_=e.r1.table_for(e.rows,active,m);target=e.r1.MODES[m]
    entries={k:[v[s] for s in active] for k,v in e.rows.items()};keys={}
    for v in entries.values():
     q=tupleize(v);keys.setdefault(q,len(keys))
    data=dict(active=list(active),rows=entries,decoder=[list(table[key]) for key in keys])
   # identical coarse data is physically shared among nine roots.
   d_pin=digest(data);p=self.d/'objects'/f'{d_pin}.json';put(p,data)
   manifest=dict(version='r32_view_v1',atlas=e.root,graph=e.graph_hash,prior_r31=PINS['r31_local/normal_r2/r31_r2_result.json'],root=r,mode=m,data=d_pin,authority=False)
   pin=digest(manifest);put(self.d/'manifests'/f'{pin}.json',manifest);self.catalog[r,m]=View(r,m,pin)
  for v in self.catalog.values():self.read(v)
 def fetch(self,folder,pin):
  raw=read(self.d/folder/f'{pin}.json');obj=json.loads(raw);need(digest(obj)==pin and seal(obj)+b'\n'==raw,'object_hash');return obj
 def read(self,v):
  if type(v.root) is not int or v.mode not in self.e.r1.MODES or v.root not in self.e.g.ROOTS:raise Missing('NO_DATA:context')
  need(v==self.catalog[v.root,v.mode],'untrusted_view')
  m=self.fetch('manifests',v.pin);need(m['atlas']==self.e.root and m['graph']==self.e.graph_hash and m['authority'] is False and (m['root'],m['mode'])==(v.root,v.mode),'manifest_scope')
  data=self.fetch('objects',m['data']);e=self.e
  if v.mode=='exact':
   need(set(data)==set(e.words),'word_inventory');local={k:e.g.transport(v.root,0,tuple(w)) for k,w in data.items()};result={k:e.g.evaluate(v.root,w) for k,w in local.items()}
   need(all(e.g.transport(0,v.root,w)==e.words[k] for k,w in local.items()),'anchor_word_changed')
   need(result==e.exact,'exact_response')
  else:
   active=tuple(data['active']);need(active==self.targets[v.mode],'active_support');need(list(data['rows'])==list(e.rows),'label_inventory');keys={};result={}
   for k,vals in data['rows'].items():
    q=tupleize(vals);idx=keys.setdefault(q,len(keys));result[k]=tupleize(data['decoder'][idx])
   need(len(keys)==len(data['decoder']),'decoder_inventory');need(result=={k:tuple(v[s] for s in e.r1.MODES['coarse']) for k,v in e.rows.items()},'coarse_response')
  self.count['readout_rows']+=len(result);return result
 def guard(self,origin,revoked):
  if type(revoked) not in (tuple,list,set,frozenset) or any(type(x) is not str for x in revoked):raise Invalid('revocation_schema')
  if origin not in self.anc or not set(revoked)<=set(self.anc):raise Missing('NO_DATA:provenance')
  if self.anc[origin].intersection(revoked):raise Held('HOLD:revoked_dependency')
 def proposal(self,s,target,context,revoked):
  self.guard(s.origin,revoked);need(s.view==self.catalog.get((s.view.root,s.view.mode)) and type(s.view.root) is int,'untrusted_source_view');need(target.mode==context,'context_mismatch');self.read(target)
  return Proposal(digest(asdict(s)),target,context,digest(sorted(revoked)))
 def commit(self,s,p,context,revoked):
  # Revalidate on reobservation rather than treating a preference as authority.
  try:
   if digest(asdict(s))!=p.source:raise Held('HOLD:stale_source')
   if context!=p.context:raise Held('HOLD:context_changed')
   need(p.target.mode==context,'context_mismatch');need(s.view==self.catalog.get((s.view.root,s.view.mode)) and type(s.view.root) is int,'untrusted_source_view')
   self.guard(s.origin,revoked)
   if digest(sorted(revoked))!=p.revocation_epoch:raise Held('HOLD:revocation_epoch_changed')
   self.read(p.target)
   # No change in representation does not generate a new revision.
   if s.view==p.target:return s,'NO_CHANGE'
   new=State(s.origin,p.target,s.revision+1,digest(dict(parent=s.lineage,source=p.source,target=asdict(p.target),context=context,revocation_epoch=p.revocation_epoch)))
   return new,'ADOPTED_LOCAL_VIEW'
  except (Missing,Held,Invalid) as exc:return s,str(exc)

if __name__=='__main__':
 out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True);e=build();g=e.g;counts=Counter();faults=[];witnesses=[]
 # Both strict inverses at the *chart* level on compatible families.
 for label,w in e.words.items():
  f=g.family(w);need(g.descend(f)==w,'lift_localize')
  for r in g.ROOTS:
   anchor=f[r];need(tuple(g.transport(s,r,anchor) for s in g.ROOTS)==f,'localize_lift');counts['family_roundtrips']+=1
   for s in g.ROOTS:
    need(g.transport(r,s,f[s])==f[r],'overlap');counts['overlaps']+=1
    for t in g.ROOTS:
     need(g.transport(r,s,g.transport(s,t,f[t]))==g.transport(r,t,f[t]),'triple');counts['triple_coherence']+=1
 # All ordered products of the finite named comparison words, at all roots.
 for u,v in product(e.words.values(),repeat=2):
  for r in g.ROOTS:
   need(g.transport(r,0,g.mul(u,v))==g.mul(g.transport(r,0,u),g.transport(r,0,v)),'product_naturality');counts['word_product_naturality']+=1
 # Preserve all recorded tampered overlap witnesses, not just their count.
 for record in e.obs['tamper']:
  r=record['root'];f=list(g.family(e.words['commutator']));f[r]=g.mul(f[r],g.transport(r,0,e.words['commutator']));f=tuple(f);bad=[]
  for s,t in product(g.ROOTS,repeat=2):
   m=g.mismatch(f,s,t)
   if m:bad.append([s,t,list(m)])
  need(bad==record['mismatches'],'obstruction_changed');counts['obstructions_recovered']+=len(bad)
  try:g.descend(f)
  except Invalid as exc:need(str(exc)=='cech_obstruction','wrong_error');counts['tampered_families_rejected']+=1
  else:raise Invalid('bad_family_accepted')
 model=Model(e,out/'views');origin='r18-independent:0';start=State(origin,model.catalog[0,'coarse'],0,digest(['r32',origin]));
 def move(s,root,mode,revoked=()):
  p=model.proposal(s,model.catalog[root,mode],mode,revoked);v,status=model.commit(s,p,mode,revoked);need(status in ('ADOPTED_LOCAL_VIEW','NO_CHANGE'),'move_failed:'+status);return v
 # Context/root-change diamond. Endpoints agree, transition histories do not.
 for r,s,m,n in product(g.ROOTS,g.ROOTS,e.r1.MODES,e.r1.MODES):
  a=replace(start,view=model.catalog[r,m]);left=move(move(a,s,m),s,n);right=move(move(a,r,n),s,n)
  need(left.view==right.view and left.origin==right.origin and model.read(left.view)==model.read(right.view),'view_diamond');counts['view_diamonds']+=1
  if r!=s and m!=n:
   need(left.lineage!=right.lineage and left.revision==right.revision==2,'lineage_collapsed');counts['distinct_diamond_lineages']+=1
 # Each real R23 provenance node is used only as an independent guard
 # fixture, NOT as evidence that R30 comparison words were generated there.
 for n,r in product(e.graph,repeat=2):
  expected=n in model.fwd[r];blocked=False
  try:model.guard(n,(r,))
  except Held:blocked=True
  need(expected==blocked,'revocation_direction');counts['revocation_pairs']+=1
 # Rollback and missing data: compare the entire state digest, not just view.
 def fault(name,fn,reason):
  try:fn()
  except (Invalid,Held,Missing) as exc:need(reason in str(exc),'fault_reason:'+name);faults.append(dict(name=name,reason=str(exc)));return
  raise Invalid('fault_not_rejected:'+name)
 def rollback(name,s,p,context,revoked,reason):
  a,status=model.commit(s,p,context,revoked);need(a==s and digest(asdict(a))==digest(asdict(s)) and reason in status,'rollback:'+name+':'+status);faults.append(dict(name=name,reason=status))
 p=model.proposal(start,model.catalog[2,'exact'],'exact',())
 rollback('context_changed',start,p,'coarse',(),'context_changed')
 rollback('revocation_changed',start,p,'exact',(origin,),'revoked_dependency')
 rollback('unrelated_revocation_epoch_changed',start,p,'exact',('r18-initial:0',),'revocation_epoch_changed')
 rollback('stale_source',move(start,1,'coarse'),p,'exact',(),'stale_source')
 fault('revoked_origin',lambda:model.proposal(start,model.catalog[2,'exact'],'exact',(origin,)),'revoked_dependency')
 fault('unknown_revocation',lambda:model.proposal(start,model.catalog[2,'exact'],'exact',('unknown',)),'NO_DATA')
 fault('forged_view',lambda:model.read(View(2,'exact','0'*64)),'untrusted_view')
 fault('unknown_mode',lambda:model.read(View(2,'other','0'*64)),'NO_DATA')
 fault('wrong_context',lambda:model.proposal(start,model.catalog[2,'exact'],'coarse',()),'context_mismatch')
 fault('boolean_root',lambda:model.read(View(True,'exact',model.catalog[1,'exact'].pin)),'NO_DATA')
 fault('bad_revocation_schema',lambda:model.guard(origin,'bad'),'revocation_schema')
 fault('forged_source_view',lambda:model.proposal(replace(start,view=View(0,'coarse','0'*64)),p.target,'exact',()),'untrusted_source_view')
 rollback('forged_target_mode',start,replace(p,target=start.view),'exact',(),'context_mismatch')
 man=model.fetch('manifests',p.target.pin);path=model.d/'objects'/f"{man['data']}.json";original=read(path)
 path.unlink();rollback('missing_exact',start,p,'exact',(),'NO_DATA')
 # A coarse view remains readable if exact view is dormant/unavailable.
 model.read(start.view);counts['coarse_without_exact']+=1
 path.write_bytes(original);bad=json.loads(original);bad['commutator_cube']=bad['pair/0/0'];path.write_bytes(seal(bad)+b'\n');rollback('changed_exact',start,p,'exact',(),'object_hash');path.write_bytes(original)
 # Manifest integrity is separate from payload integrity.
 mp=model.d/'manifests'/f'{p.target.pin}.json';mraw=read(mp);m=json.loads(mraw);m['authority']=True;mp.write_bytes(seal(m)+b'\n');rollback('authority_manifest_injection',start,p,'exact',(),'object_hash');mp.write_bytes(mraw)
 # Verify all exact views share precisely one anchor object, while coarse
 # views use another object, not a silently reconstructed full word.
 exact_pins={model.fetch('manifests',model.catalog[r,'exact'].pin)['data'] for r in g.ROOTS};coarse_pins={model.fetch('manifests',model.catalog[r,'coarse'].pin)['data'] for r in g.ROOTS};need(len(exact_pins)==len(coarse_pins)==1 and exact_pins.isdisjoint(coarse_pins),'shared_anchor_inventory')
 # Reversible root changes recover view identity but never rewind lineage.
 for r in g.ROOTS:
  a=move(move(start,r,'coarse'),0,'coarse');need(a.view==start.view,'root_roundtrip');counts['view_roundtrips']+=1
  if r:need(a.lineage!=start.lineage and a.revision==2,'history_rewound')
 need(e.exact['commutator_cube']!=e.exact['pair/0/0'] and all(e.rows['commutator_cube'][s]==e.rows['pair/0/0'][s] for s in e.r1.COARSE),'sensor_blindness')
 # Compare full nine-root family vs single anchor on the same 93 labels.
 full={k:[list(w) for w in g.family(v)] for k,v in e.words.items()};anchor={k:list(v) for k,v in e.words.items()}
 full_b=seal(full)+b'\n';anchor_b=seal(anchor)+b'\n';need({k:[list(w) for w in g.family(tuple(v))] for k,v in json.loads(anchor_b).items()}==full,'anchor_restore')
 # Include manifest and unique stored view files in separate measured total.
 storage=dict(full_nine_chart_payload_bytes=len(full_b),anchor_payload_bytes=len(anchor_b),view_catalog_files=len(list((out/'views').rglob('*.json'))),view_catalog_bytes=sum(p.stat().st_size for p in (out/'views').rglob('*.json')))
 check_inputs();summary=dict(status='LOCAL_R32_R2_SHARED_ANCHOR_PASS',main=MAIN,research=RESEARCH,source_sha256=H(Path(__file__).read_bytes()),atlas_sha256=e.root,provenance_sha256=e.graph_hash,counts=dict(counts|model.count),faults=faults,storage=storage,prior_full_r31_reexecution=False,prior_r29_920_records_available=False,original_deleted=False,authority_granted=False,canonical_memoryos_writeback=False,lean_executed=False,independent_ci=False,scope='93 R30 comparison sections, nine roots and two finite readout modes; single shared exact anchor and shared coarse payload; 99 actual R23 provenance nodes used independently as guard fixtures; strict root transport, not native F55 cells or reversible lifecycle events')
 put(out/'r32_result.json',summary);print(json.dumps(summary,indent=2))
