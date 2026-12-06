"""R31: source-bound v0.78 proposals with exact, context-scoped memory gates.
The existing numerical self-organization functions generate and rank binary
sensor-support candidates. A separate finite relation and provenance gate, not
score improvement, determines admissibility. All adoption is a local research
view; no source deletion, actual revocation, authority, or MemoryOS writeback.
"""
from pathlib import Path
from itertools import combinations,product
from collections import Counter
from hashlib import sha256,sha1
from copy import deepcopy
from dataclasses import replace
import sys,json,zipfile
HERE=Path(__file__).resolve().parent
PREV=HERE.parent/'r30_local';sys.path.insert(0,str(PREV))
import k5_memory_holonomy_r3 as r30
from runtime import kuuos_self_organization_cycle_v0_78 as so
from runtime import kuuos_self_organization_types_v0_78 as st
from runtime import kuuos_self_organization_supervisor_v0_78 as sup
from runtime import kuuos_gauge_field_self_organization_types_v0_60 as digest_source
H=r30.H;seal=r30.seal;need=r30.need
MAIN='c5a3f34a8161f192ca7ad0e8fcbee8dacd2c4b6c'
RESEARCH='362bc0e0ec7534cc4d362719b34bb843a1de85ef'
BLOBS={'kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
LEAN={'KuuOSSelfOrganizingImprovementLoopV0_78':'8473959da721138091ae9734bde580360f939fdc','KuuOSBoundedSelfOrganizationSupervisorV0_78':'1eeded52204a7e903247220eb7487888d5daa7c9','MemoryOSExactSensorCoreV0_88':'9592794c16b6b86496468abc4c4e4d86973ad77c'}
PINS={'k5_memory_holonomy_r3.py':'46476ca81a5b0e80fbb3eeccf2c5ad737890c0085b756b804069087b5d417767','normal_r3/r30_result.json':'8c358d7dbb19af67795df8dc3b586ba80d927298e29f32489b8b11fe1c5e6b48','normal_r3/obstruction_evidence.json':'992616cde191b9c24f61305f7ba4ec352190136d7ff1054f0f28a3dc15faaf73','normal_r3/shared_atlas.json':'5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae'}
SENSORS=('abelian','duplicate_permutation','permutation','trace','word')
COARSE=SENSORS[:-1]; MODES={'coarse':COARSE,'exact':('word',)}
# These numerical coordinates are an activity view only, not representations of
# memory contents. The immutable objects and graph are checked separately.
PROTECTED=('archive_retained','binding_count','obstruction_count','original_word_count','provenance_nodes','authority_granted')
class Missing(ValueError):pass
class Held(ValueError):pass

def blob(raw):return sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def read(path):
    if not path.is_file():raise Missing('NO_DATA:'+str(path.name))
    return path.read_bytes()
def canon(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def support(state):
    v=state.values
    need(set(v)==set(SENSORS)|set(PROTECTED),'state_domain')
    need(all(v[k] in (0.,1.) for k in SENSORS),'binary_support')
    return tuple(k for k in SENSORS if v[k]==1.)

def initial(active,protected):
    return st.StructureState(0,tuple(sorted({**{k:float(k in active) for k in SENSORS},**protected}.items())),tuple(sorted(PROTECTED)))

def context(name, state, target, weights=None):
    v={**{k:float(k in target) for k in SENSORS},**{k:state.values[k] for k in PROTECTED}}
    w={k:float((weights or {}).get(k,1)) for k in v}
    return st.ObservationContext(name,tuple(sorted(v.items())),tuple(sorted(w.items())))

def table_for(rows,active,mode):
    """Exact finite functional dependency, including actual outputs, not just a
    class count. Coarse callers cannot use the full-word sensor for this test.
    Extra active sensors may remain temporarily during a view change; do not
    read their values in this mode. This is not general group faithfulness.
    """
    if mode not in MODES:raise Missing('NO_DATA:unknown_context')
    used=tuple(k for k in active if k in MODES[mode])
    table={};labels={}
    for label,v in rows.items():
        key=tuple(v[k] for k in used);target=tuple(v[k] for k in MODES[mode])
        if key in table and table[key]!=target:
            return None,dict(left=labels[key],right=label,active=list(active),used=list(used),mode=mode)
        table[key]=target;labels[key]=label
    for v in rows.values():
        need(table[tuple(v[k] for k in used)]==tuple(v[k] for k in MODES[mode]),'readout_mismatch')
    return table,None

def partition(rows,active):
    d={}
    for k,v in rows.items():d.setdefault(tuple(v[s] for s in active),[]).append(k)
    return sorted(sorted(x) for x in d.values())

class Evidence:
    def __init__(self):
        self.pins={str(PREV/k):v for k,v in PINS.items()}
        for path,expected in self.pins.items():need(H(read(Path(path)))==expected,'trusted_r30_input')
        for n in ('r30_result.json','shared_atlas.json','obstruction_evidence.json'):
            need(read(PREV/'normal_r3'/n)==read(PREV/'optimized_r3'/n)==read(HERE/'r30_recheck'/n),'r30_reproduction')
        self.prev=json.loads(read(PREV/'normal_r3/r30_result.json'))
        self.image=json.loads(read(PREV/'normal_r3/shared_atlas.json'));self.obs=json.loads(read(PREV/'normal_r3/obstruction_evidence.json'))
        self.root=self.prev['storage']['atlas_sha256'];self.atlas=self.image['objects'][self.root]
        need(H(seal(self.atlas))==self.root,'atlas_hash')
        rr=r30.PREV/'normal_r3/r29_segments.jsonl'; self.pins[str(rr)]=r30.PINS['normal_r3/r29_segments.jsonl'];raw=read(rr)
        need(H(raw)==self.pins[str(rr)],'r29_records_pin');self.records=[json.loads(x) for x in raw.splitlines()]
        zpath=r30.k5.rq.ZPATH;self.pins[str(zpath)]=r30.k5.rq.R23
        need(H(read(zpath))==r30.k5.rq.R23,'r23_zip')
        with zipfile.ZipFile(zpath) as z:
            need(z.testzip() is None and all(H(z.read(k))==v for k,v in r30.k5.rq.MEMBERS.items()),'r23_members');self.graph=json.loads(z.read('provenance-image.json'))
        self.affected={r:r30.k5.rq.mi.affected(self.graph,{r}) for r in self.graph}
        self.ancestors={n:{r for r,a in self.affected.items() if n in a} for n in self.graph}
        self.bindings=self.image['bindings'];need(len(self.bindings)==len(self.records)==920,'binding_count')
        for i,(b,row) in enumerate(zip(self.bindings,self.records,strict=True)):
            n=row['end'] if row['kind']=='archived_signed_replay' else row['start']
            need(b['index']==i and b['origin']==f"{row['history']}:{n}" and b['origin'] in self.graph and b['atlas_sha256']==self.root and b['record_sha256']==H(seal(row)) and b['effect_sha256']==row['effect_sha256'] and b['route_witness_sha256']==row['route_witness_sha256']==r30.witness(row['effect_sha256']) and b['authority_granted'] is False and row['authority_granted'] is False,'source_binding')
        self.rows={};g=[r30.IDENTITY]*21;i,j=self.atlas['sensor_edge_tags'];g[i]=r30.SWAP_01;g[j]=r30.SWAP_12
        for label,sec in self.atlas['sections'].items():
            w=tuple(sec['exact_edge_word']);family=r30.family(tuple(sec['anchor']))
            need(r30.descend(family)==tuple(sec['anchor']) and all(r30.evaluate(root,family[root])==w for root in r30.ROOTS),'exact_section')
            p=r30.s3_eval(w,g);self.rows[label]=dict(abelian=r30.abel(w),permutation=p,duplicate_permutation=p,trace=r30._fixed_point_trace(p),word=w)
        need(len(self.rows)==93 and len(partition(self.rows,COARSE))==74 and len(partition(self.rows,('word',)))==76,'r30_sensor_inventory')
        need(self.rows['pair/0/0']['word']!=self.rows['commutator_cube']['word'] and all(self.rows['pair/0/0'][k]==self.rows['commutator_cube'][k] for k in COARSE),'invisible_obstruction')
        self.protected={'archive_retained':1.,'binding_count':920.,'obstruction_count':144.,'original_word_count':76.,'provenance_nodes':99.,'authority_granted':0.}
        need(sum(len(x['mismatches']) for x in self.obs['tamper'])==144 and len(self.graph)==99,'protected_inventory')
        self.cost={s:len(canon([v[s] for v in self.rows.values()])) for s in SENSORS}
        self.count=Counter()
    def stable(self):
        for path,expected in self.pins.items():need(H(read(Path(path)))==expected,'source_changed')
    def gate(self,state,mode):
        self.count['gate_calls']+=1
        need(all(state.values[k]==v for k,v in self.protected.items()),'protected_value')
        table,witness=table_for(self.rows,support(state),mode)
        if table is None:return dict(ok=False,witness=witness)
        self.count['readout_checks']+=len(self.rows)
        return dict(ok=True,readout_count=len(self.rows),classes=len(table),support=list(support(state)),mode=mode)
    def best(self,mode):
        opts=[];reject=[]
        for n in range(len(MODES[mode])+1):
            for active in combinations(MODES[mode],n):
                tab,witness=table_for(self.rows,active,mode);self.count['exhaustive_supports']+=1
                if tab is None:reject.append(witness);continue
                opts.append((sum(self.cost[x] for x in active),len(active),active))
        need(opts,'no_valid_support')
        return min(opts)[2],dict(feasible=len(opts),infeasible=len(reject),minimum_cost=min(opts)[0],counterexamples=reject)
    def query(self,state,mode,index,revoked=(), *,binding=None,record=None):
        # Return only a scoped view; no actual admission or new signature.
        if type(index) is not int or not 0<=index<len(self.bindings):raise Missing('NO_DATA:binding_index')
        if type(revoked) not in (tuple,list,set,frozenset) or any(type(x) is not str for x in revoked):raise ValueError('revocation_schema')
        if not set(revoked)<=set(self.graph):raise Missing('NO_DATA:unknown_revocation')
        b=self.bindings[index] if binding is None else binding;row=self.records[index] if record is None else record
        need(b==self.bindings[index] and H(seal(row))==b['record_sha256'],'binding_mismatch')
        if set(revoked)&self.ancestors[b['origin']]:raise Held('HOLD:revoked_ancestor')
        if not self.gate(state,mode)['ok']:raise Held('HOLD:unpreserved_context')
        return dict(origin=b['origin'],binding_sha256=H(seal(b)),support=list(support(state)),mode=mode,authority_granted=False,writeback=False)

POLICY=st.SelfOrganizationPolicy(max_candidates=20,max_changed_coordinates=2,step_fractions=(1.0,),tolerance=0.0)

def cycle(e,state,mode,target,cycle_id,*,reobserve_mode=None):
    """Native observation/diagnosis/generation/shadow comparison/selection;
    additional exact gate before selection and again before local adoption.
    No monkeypatch of the native score or native receipt. Adapter receipt is
    distinct from the v0.78 full-cycle receipt.
    """
    e.stable();source=state.digest;obs_context=context(cycle_id+'/obs',state,target)
    shadow=context(cycle_id+'/shadow',state,target,e.cost)
    observation=so.observe_structure(state,obs_context)
    diagnosis=so.diagnose_structure(state,observation,obs_context)
    proposed=so.generate_finite_candidates(state,diagnosis,POLICY)
    evaluated=so.evaluate_finite_candidates(state,proposed,(shadow,),POLICY)
    admitted=[];audit=[]
    for candidate_state,candidate,assessment in evaluated:
        g=e.gate(candidate_state,mode)
        audit.append(dict(candidate=candidate.to_dict(),assessment=assessment.to_dict(),state_digest=candidate_state.digest,gate=g))
        if g['ok'] and assessment.admissible:admitted.append((candidate_state,candidate,assessment))
    need(state.digest==source,'shadow_source_changed')
    selected=so.select_internal_candidate(tuple(admitted));after=state;status='NO_CHANGE';reobservation=None
    if selected is not None:
        provisional,_,_=selected
        # New context may be supplied only after shadow comparison. Hard gate
        # must be recomputed, not copied from the prior candidate assessment.
        actual_mode=reobserve_mode or mode
        obs_after=so.observe_structure(provisional,shadow);obs_before=so.observe_structure(state,shadow)
        g=e.gate(provisional,actual_mode)
        reobservation=dict(mode=actual_mode,source_score=obs_before.score,candidate_score=obs_after.score,gate=g,provisional_digest=provisional.digest)
        if g['ok'] and obs_after.score<=obs_before.score:
            after=provisional;status='ADOPTED'
        else:status='ROLLED_BACK'
    elif not e.gate(state,mode)['ok']:status='HOLD'
    need(after.digest==source if status!='ADOPTED' else after.lineage[-1]==source,'cycle_lineage')
    e.stable()
    payload=dict(cycle_id=cycle_id,mode=mode,source_digest=source,source_support=list(support(state)),final_digest=after.digest,final_support=list(support(after)),source_revision=state.revision,final_revision=after.revision,initial_observation=observation.to_dict(),diagnosis=diagnosis.to_dict(),candidate_count=len(proposed),admissible_count=len(admitted),candidates=audit,selected_candidate_digest=selected[1].digest if selected else None,reobservation=reobservation,status=status,source_restored=(status=='ROLLED_BACK' and after.digest==source),authority_granted=False,host_state_write=False,writeback=False)
    payload['receipt_sha256']=H(canon(payload));return after,payload

def run_stage(e,state,mode,target,name,limit=8):
    need(type(limit) is int and limit>0,'cycle_bound')
    receipts=[]
    for i in range(limit):
        state,receipt=cycle(e,state,mode,target,f'{name}/{i}');receipts.append(receipt)
        if receipt['status']!='ADOPTED':break
    need(len(receipts)<=limit,'bounded_cycle');need(all(a['final_digest']==b['source_digest'] for a,b in zip(receipts,receipts[1:])),'receipt_chain')
    return state,receipts

def main(out):
    out.mkdir(parents=True,exist_ok=True)
    for f,v in BLOBS.items():need(blob(read(HERE/'runtime'/f))==v,'native_blob')
    frag=Path(digest_source.__file__).read_text().split('def canonical_digest',1)[1];frag='def canonical_digest'+frag
    need(len(frag.encode())==261 and [(len(s),r30.fp(s)) for s in frag.split('\n')]==[(40,3814404762),(33,892748082),(31,3681820484),(90,671061770),(62,1180903592),(0,0)],'native_digest_fragment')
    e=Evidence();faults=[];cases=[]
    targets={};optima={}
    for mode in MODES:targets[mode],optima[mode]=e.best(mode)
    need(targets['coarse']==('abelian','trace') and targets['exact']==('word',),'target_mismatch')
    # First use the original, unchanged bounded supervisor on the same binary
    # coordinates as a calibration: actual native receipts, not R31 receipts.
    s0=initial(COARSE,e.protected);ctx=context('native_calibration',s0,targets['coarse']);native_state,native_receipts,native_supervisor=sup.run_bounded_self_organization('r31-native-calibration',s0,ctx,(ctx,),ctx,POLICY,8)
    need(support(native_state)==targets['coarse'] and native_supervisor.stop_reason==sup.STOP_NO_CHANGE and all(st.cycle_receipt_digest(r)==r.receipt_digest for r in native_receipts) and sup.bounded_supervisor_receipt_digest(native_supervisor)==native_supervisor.receipt_digest,'native_supervisor_calibration')
    # Dynamic exact gates under three changes of context, with the prior full
    # words still retained in the immutable backing even when dormant.
    state=s0;all_receipts=[];stage_states={}
    for name,mode in [('coarse_initial','coarse'),('exact_expansion','exact'),('coarse_return','coarse'),('exact_reexpansion','exact')]:
        before=state;state,rs=run_stage(e,state,mode,targets[mode],name)
        need(support(state)==targets[mode] and e.gate(state,mode)['ok'] and rs[-1]['status']=='NO_CHANGE','stage_not_converged:'+name)
        all_receipts+=rs;stage_states[name]=state
        cases.append(dict(name=name,mode=mode,source_support=list(support(before)),final_support=list(support(state)),cycles=len(rs),adopted=sum(r['status']=='ADOPTED' for r in rs),stop=rs[-1]['status'],active_column_bytes=sum(e.cost[x] for x in support(state)),source_digest=before.digest,final_digest=state.digest))
    # Test that a coarse-only score improvement is not a proof of exact descent.
    mixed=initial((*targets['coarse'],'word'),e.protected)
    returned,rb=cycle(e,mixed,'coarse',targets['coarse'],'changed_reobservation',reobserve_mode='exact')
    need(rb['status']=='ROLLED_BACK' and returned.digest==mixed.digest and rb['source_restored'] and rb['reobservation']['gate']['witness'],'reobservation_rollback')
    all_receipts.append(rb)
    def fault(name,fn,reason):
        try:fn()
        except (ValueError,KeyError,TypeError) as exc:
            need(reason in str(exc),'wrong_rejection:'+name+':'+str(exc));faults.append(dict(name=name,reason=str(exc)));return
        raise ValueError('expected_rejection:'+name)
    coarse=stage_states['coarse_initial'];exact=stage_states['exact_expansion']
    fault('coarse_readout_cannot_answer_exact',lambda:e.query(coarse,'exact',0),'HOLD:unpreserved_context')
    fault('unknown_context',lambda:e.query(exact,'unknown',0),'NO_DATA:unknown_context')
    fault('unknown_revocation',lambda:e.query(exact,'exact',0,['unknown-node']),'NO_DATA:unknown_revocation')
    fault('revocation_type',lambda:e.query(exact,'exact',0,'bad'),'revocation_schema')
    fault('negative_binding',lambda:e.query(exact,'exact',-1),'NO_DATA:binding_index')
    fault('bool_binding',lambda:e.query(exact,'exact',False),'NO_DATA:binding_index')
    fault('source_revoked',lambda:e.query(exact,'exact',0,[e.bindings[0]['origin']]),'HOLD:revoked_ancestor')
    fault('cross_history_binding',lambda:e.query(exact,'exact',0,binding=e.bindings[-1]),'binding_mismatch')
    fault('cross_history_record',lambda:e.query(exact,'exact',0,record=e.records[-1]),'binding_mismatch')
    fault('authority_injection',lambda:e.query(exact,'exact',0,binding=dict(e.bindings[0],authority_granted=True)),'binding_mismatch')
    fault('missing_backing',lambda:read(out/'no_such_input.json'),'NO_DATA:')
    bad=replace(exact,coordinates=tuple((k,0.5 if k=='word' else v) for k,v in exact.coordinates))
    fault('fractional_support',lambda:e.gate(bad,'exact'),'binary_support')
    bad2=replace(exact,coordinates=tuple((k,1. if k=='authority_granted' else v) for k,v in exact.coordinates))
    fault('protected_authority',lambda:e.gate(bad2,'exact'),'protected_value')
    d=so.diagnose_structure(exact,so.observe_structure(exact,ctx),ctx)
    c=st.FiniteStructureCandidate('forged',exact.digest,(('authority_granted',1.),),d.digest)
    fault('native_protected_coordinate',lambda:so.materialize_candidate_state(exact,c,POLICY),'candidate_protected_coordinate_change')
    c=replace(c,source_state_digest='0'*64,changes=(('word',-1.),))
    fault('native_wrong_source',lambda:so.materialize_candidate_state(exact,c,POLICY),'candidate_source_binding_mismatch')
    fault('zero_cycle_bound',lambda:run_stage(e,exact,'exact',targets['exact'],'invalid',0),'cycle_bound')
    # Distinguish two histories even after sensor core adoption. Test all
    # binding/revocation combinations in both modes, exact ancestry comparison.
    # The test counts hypothetical responses, not actual revocations.
    queries=Counter()
    for mode,view in [('coarse',coarse),('exact',exact)]:
        gate=e.gate(view,mode);need(gate['ok'],'view_gate')
        for i,b in enumerate(e.bindings):
            q=e.query(view,mode,i);need(q['authority_granted'] is False and q['origin']==b['origin'],'query_scope');queries['binding_queries']+=1
            for rev,a in e.affected.items():
                # Check the exact same provenance decision used by query, with
                # an independently computed forward affected set. Avoid doing
                # the readout-table evaluation 182k times for unchanged view.
                need((rev in e.ancestors[b['origin']])==(b['origin'] in a),'revocation_partition')
                queries['revocation_relation_checks']+=1
                queries['hypothetical_holds']+=int(rev in e.ancestors[b['origin']])
    # Source invariant and byte-deterministic receipts.
    e.stable();need(all(a['final_digest']==b['source_digest'] for a,b in zip(all_receipts[:-2],all_receipts[1:-1])),'global_stage_lineage')
    summary=dict(status='LOCAL_R31_SCOPED_SELF_ORGANIZATION_PASS',canonical_head=MAIN,research_head=RESEARCH,prior_canonical_head=r30.MAIN,source_blobs=BLOBS,formal_source_blobs=LEAN,source_sha256=H(Path(__file__).read_bytes()),r30_input_pins=PINS,native_digest_fragment_sha256=H(frag.encode()),native_calibration=dict(status=native_supervisor.stop_reason,cycles=native_supervisor.cycle_count,final_support=list(support(native_state)),receipt=native_supervisor.to_dict()),domain_sections=len(e.rows),word_classes=76,coarse_classes=74,sensor_column_bytes=e.cost,targets={k:list(v) for k,v in targets.items()},optima=optima,stages=cases,rollback=dict(status=rb['status'],source_restored=rb['source_restored'],witness=rb['reobservation']['gate']['witness']),counts=dict(e.count)|dict(queries)|dict(cycles=len(all_receipts),candidates=sum(x['candidate_count'] for x in all_receipts),admitted_candidates=sum(x['admissible_count'] for x in all_receipts),faults=len(faults)),faults=faults,scope='finite 93-section R30 sensor family; v0.78 proposal and shadow ranking only, exact discrete gates; numerical score is not authority; no native F55 bridge or general kernel theorem',authority_granted=False,host_state_write=False,canonical_memoryos_writeback=False,lean_executed=False,independent_ci=False,original_deleted=False)
    (out/'cycle_receipts.jsonl').write_bytes(b''.join(canon(x)+b'\n' for x in all_receipts))
    (out/'native_receipts.json').write_bytes(canon([r.to_dict() for r in native_receipts])+b'\n')
    (out/'r31_result.json').write_bytes(canon(summary)+b'\n');print(json.dumps(summary,indent=2),flush=True)
if __name__=='__main__':main(Path(sys.argv[1]))
