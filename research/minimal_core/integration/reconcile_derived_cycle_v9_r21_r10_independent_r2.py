"""R21 R10 independent reconciliation of retained native successors.
Use an independent representation decoder and the R9 independently checked
live eligibility oracle. Re-run the actual R10 candidate, not its probe.
No old-domain semantic learning, host authority or full integration.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
from copy import deepcopy
import json,sys,tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def raw(x):return seal(x)+b'\n'
def inventory(d,exclude=()):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*')
            if p.is_file() and p.relative_to(d).as_posix() not in exclude}
def receipt(d,pin,status,n):
    b=(d/'receipt.json').read_bytes();r=json.loads(b)
    need(blob(b)==pin and r['status']==status,'receipt:'+d.name)
    x=inventory(d,('receipt.json',))
    need(x==r['files'] and len(x)==n,'saved_members:'+d.name)
    return r
def at(xs,i):
    need(type(i) is int and 0<=i<len(xs),'independent_index')
    return xs[i]

# Separate eager decoder: no call to candidate, memory_image.unpack,
# distill_history.restore or their internal reference traversal.
def substitute(x,key,table,wrap=None):
    if type(x) is dict:
        if key in x:
            need(set(x)=={key},'independent_marker')
            v=at(table,x[key])
            return v if wrap is None else {wrap:v}
        return {k:substitute(v,key,table,wrap) for k,v in x.items()}
    if type(x) is list:return [substitute(v,key,table,wrap) for v in x]
    return x
def expand_archive(record):
    z=record['archive']
    need(h(raw(z))==record['archive_sha256'],'independent_archive_pin')
    if z['schema']=='r23_ref_string_v1':
        table=z['strings']
        need(table==sorted(set(table)),'independent_dictionary')
        z=substitute(z['body'],'@s',table)
    if z['schema']=='r23_original_v1':
        image=z['image']
    else:
        need(z['schema']=='r23_ref_index_v1','independent_index_schema')
        hashes=z['hashes']
        need(hashes==sorted(set(hashes)) and len(hashes)==len(z['objects']),'independent_hash_index')
        image=dict(version='r23_exact_memory_image_v1',
            roots=substitute(z['roots'],'@r',hashes,'__r23_exact_ref__'),
            objects={k:substitute(v,'@r',hashes,'__r23_exact_ref__')
                     for k,v in zip(hashes,z['objects'],strict=True)})
    need(h(raw(image))==record['original_image_sha256'],'independent_image_pin')
    return image
def decode_image(image,pins):
    need(set(image)=={'version','roots','objects'} and
         image['version']=='r23_exact_memory_image_v1' and
         set(image['roots'])==set(pins),'independent_image_domain')
    objects=image['objects'];done={};visiting=set()
    def obj(key):
        if key in done:return done[key]
        need(key in objects and key not in visiting,'independent_object_dependency')
        visiting.add(key);v=walk(objects[key]);visiting.remove(key)
        need(h(seal(v))==key,'independent_object_pin')
        done[key]=v;return v
    def walk(x):
        if type(x) is dict:
            if '__r23_exact_ref__' in x:
                need(set(x)=={'__r23_exact_ref__'},'independent_reference')
                return obj(x['__r23_exact_ref__'])
            return {k:walk(v) for k,v in x.items()}
        if type(x) is list:return [walk(v) for v in x]
        return x
    for k in sorted(objects):obj(k)
    out={}
    for k,pin in pins.items():
        r=image['roots'][k];v=walk(r['template'])
        need(r['sha256']==pin,'independent_root_pin')
        if r['kind']=='json':b=raw(v)
        elif r['kind']=='jsonl':b=b''.join(raw(i) for i in v)
        else:raise ValueError('independent_root_kind')
        need(h(b)==pin,'independent_root_bytes');out[k]=b
    return out,len(done)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'))
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r10 import build,read_product,organization
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop
    saved=e/'reassembly-v9-r21-derived-cycle-r10'
    rec=receipt(saved,'ffd0adb3629769be86057a17966223dd580b19a8',
        'SCOPED_REASSEMBLY_V9_R21_R10_DERIVED_CYCLE_PASS',22)
    need(rec['run_id']=='48047206165' and rec['tested_head']=='fc87042c72e190a5fb31c81157a9f18983627a03','R10_identity')
    failure=e/'reassembly-v9-r21-r10-independent-failure-48049257951-1'
    failed_log=(failure/'r21-r10-independent-normal.log').read_bytes()
    need(blob(failed_log)=='832ca26b444b72f3d3d0139b58c67287517dac80' and
         b'ValueError: independent_organization' in failed_log,'R1_failure_log')
    need((failure/'tested-head.txt').read_text().strip()=='3aca173814fe17af27f8fc1508c8f0ff5c44d527','R1_failure_head')
    failed_name='sequential/f12afc7f7394c13257e249ad8018d8545b404ded41653ec736b5bd40ba774119.json'
    failed_product=(failure/'r21-r10-independent-normal'/failed_name).read_bytes()
    need(blob(failed_product)=='bb1f2002d8cd5668ae25607e63f126f8c5226a46' and
         failed_product==(saved/'r21-r10-normal'/failed_name).read_bytes(),'R1_failed_product_matches_sandbox')
    sd=saved/'r21-r10-normal'
    need(inventory(sd)==inventory(saved/'r21-r10-optimized'),'R10_saved_normal_optimized')
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',
                'SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca',
                 'SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    sources={r['name']:r for r in rr18['source_cases']}
    successors={r['name']:r for r in rr18['successors']}
    src,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),
                        sources['inconclusive']['memory']['pins'])
    nxt,_=decode_image(json.loads((r18/'normal/next-inconclusive-reobserve.json').read_bytes()),
                        successors['inconclusive-reobserve']['memory']['pins'])
    learn=src['LearnOS/snapshot.json'];witness=nxt['successor/witness.json']
    assess=nxt['successor/assessment.json']
    need(learn==nxt['source/learn.json'],'R18_same_bytes')
    w=json.loads(witness);l=json.loads(learn)
    p=w['replan']['genesis'];r=w['receipt']
    need(p['source_learn_state_digest']==l['learn_state_digest'] and
         p['source_learning_delta_digest']==l['learning_delta_digest'] and
         p['source_learning_delta']==l['learning_delta'] and
         r['route']=='OBSERVATION_PLAN' and r['active_from_cycle']==2 and
         not r['authority_granted'] and not r['execution_permission'],'R18_exact_semantic_link')
    expected={'learn':learn,'witness':witness,'assessment':assess}
    rows={x['mode']:x for x in rec['rows']};r9rows={x['mode']:x for x in rr9['rows']}
    need(set(rows)==set(r9rows)=={'sequential','batch','seed','direct'},'mode_domain')
    out.mkdir(parents=True,exist_ok=False)
    checks=[];state={};neg=[];results=[];representation_regressions=[];object_count=0
    for mode,row in rows.items():
        pin=row['product_pin'];b=(sd/mode/(pin+'.json')).read_bytes();v=json.loads(b)
        need(h(b)==pin and raw(v)==b and v['schema']=='r21-r10-derived-learning-v1','saved_product')
        need(v['authority'] is False and v['execution_permission'] is False,'saved_nonpromotion')
        mrow=r9rows[mode]
        ids=[mrow['manifest_a'],mrow['manifest_b']]
        need(set(v['entries'])==set(ids) and len(set(ids))==2,'manifest_binding_domain')
        keys=('source-inconclusive/LearnOS/snapshot.json','next-inconclusive-reobserve/source/learn.json')
        for side,mp,k,vr in zip(('a','b'),ids,keys,('views_a','views_b'),strict=True):
            mb=(r9/'r21-r9-independent-normal'/(mode+'-manifest-'+side+'.json')).read_bytes()
            need(h(mb)==mp,'manifest_pin')
            m=json.loads(mb);entry=v['entries'][mp]
            need(entry['binding']==dict(manifest=mp,view='view/cycle-combined',
                view_sha256=mrow[vr][0]['content_sha256']['view/cycle-combined'],
                cycle=m['nodes']['root/cycle'],grave=m['nodes']['root/grave'],
                old_semantic_input=False),'independent_binding')
            need(entry['binding']['cycle']['key']==k and entry['roots']=={n:h(z) for n,z in expected.items()},'source_pins')
        need(v['entries'][ids[0]]['binding']['cycle']['identity']!=
             v['entries'][ids[1]]['binding']['cycle']['identity'],'distinct_identity')
        image=expand_archive(v)
        pins={mp+'/'+n:p for mp,x in v['entries'].items() for n,p in x['roots'].items()}
        docs,count=decode_image(image,pins);object_count+=count
        need(all(docs[mp+'/'+n]==z for mp in ids for n,z in expected.items()),'independent_R18_root_bytes')
        need(v['source_bytes']==sum(map(len,docs.values()))==row['source_bytes'] and
             len(raw(v['archive']))==row['stored_archive_bytes'] and len(b)==row['persisted_record_bytes'],
             'measured_storage')
        report=v['distillation']
        need(report['root_count']==6 and report['objects']==count and
             report['stored_bytes']==len(raw(v['archive'])) and
             report['source_bytes']==len(raw(image)) and report['original_sha256']==h(raw(image)) and
             report['sha256']==h(raw(v['archive'])) and report['authority'] is False,'independent_distillation_report')
        need(report['stored_bytes']==min(x['bytes'] for x in report['candidate_audit'].values()),'reported_selected_minimum')
        checks.append(dict(mode=mode,product_pin=pin,root_count=6,objects=count,
                           root_pins=pins,source_bytes=len(learn+witness+assess)*2,
                           archive_bytes=len(raw(v['archive'])),record_bytes=len(b)))
        state[mode]=dict(pin=pin,record=v,bytes=b,org=None,stages=[])
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(bridge,d,pin,expected_pin=None):
        return read_product(bridge,d,pin,h(witness) if expected_pin is None else expected_pin)
    def hook(phase,mode,a,b,reference,oracle):
        x=state[mode];pin=x['pin'];v=x['record']
        need(reference['next-inconclusive-reobserve/successor/witness.json']==witness and
             reference['source-inconclusive/LearnOS/snapshot.json']==learn and
             reference['next-inconclusive-reobserve/source/learn.json']==learn,'independent_native_archive')
        if phase=='initial':
            d=out/mode;d.mkdir();x['store']=d
            with tempfile.TemporaryDirectory(prefix='r10-ind-native-') as tmp:
                t=Path(tmp);loop,_=build_loop(t/'historical','inconclusive','INCONCLUSIVE',
                              'INDETERMINATE','reobservation','observation_policy')
                pp,record=build((a,b),loop,d,t,witness)
            need(pp==pin and raw(record)==x['bytes'] and (d/(pin+'.json')).read_bytes()==x['bytes'],'independent_native_regeneration')
            with tempfile.TemporaryDirectory(prefix='r10-ind-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,d,pin,'0'*64),'r10_root_pins',mode+':wrong_expected_witness')
                deny(lambda:call(a,bad,pin),'bridge_manifest_object',mode+':missing_record')
                (bad/(pin+'.json')).write_bytes(x['bytes']+b' ')
                deny(lambda:call(a,bad,pin),'bridge_manifest_bytes',mode+':corrupt_record')
                for label,reason,mut in [
                    ('wrong_prefix','r10_creation_prefix',dict(creation_sha256='0'*64)),
                    ('wrong_tip','r10_creation_lineage',dict(creation_tip='0'*64)),
                    ('wrong_archive_pin','capsule_hash',dict(archive_sha256='0'*64)),
                    ('swapped_binding','r10_entry_binding',dict(entries={**v['entries'],a.pin:v['entries'][b.pin]}))]:
                    altered={**v,**mut};q=persist(bad,altered)
                    deny(lambda:call(a,bad,q),reason,mode+':'+label)
        d=x['store']
        # On recovery use a fresh file-only copy and fresh R9 Bridge handles.
        # No stored MAC, old live owner, or credential is reused.
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads(x['bytes']))==pin,'cold_record_restore')
        eligibility={};decisions=[]
        for bridge,observed in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in observed['allowed']:
                need(call(bridge,d,pin)==witness,'independent_qualified_read')
                decision='OBSERVED_R18_NEXT_CYCLE';eligibility[bridge.pin]=True
            else:
                decision=dict(observed['denied'])[view]
                try:call(bridge,d,pin)
                except ValueError as ex:need(str(ex)==decision,'independent_refusal_reason:'+str(ex))
                else:raise ValueError('unexpected_qualified_read')
                eligibility[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        i=len(x['stages']);fixed=rows[mode]['stages'][i]
        need(fixed['phase']==phase and decisions==fixed['decisions'],'independent_oracle')
        org,evidence=organization(x['org'],eligibility,'r21-r10/'+mode+'/'+phase)
        wanted=dict(archive_retained=1,authority_granted=0,root_count=6,
                    **{'binding/'+k:int(v) for k,v in eligibility.items()})
        need(org.values==wanted,'independent_organization_values')
        # R1 compared Python objects across a JSON boundary. ObservationContext
        # uses tuple coordinates; the same persisted JSON loads them as lists.
        # Prove the discrepancy and retain full canonical byte equality.
        f=fixed['organization']
        old_equal=evidence==f
        same_bytes=raw(evidence)==raw(f)
        if not same_bytes:
            diagnostic=dict(mode=mode,phase=phase,actual=evidence,expected=f)
            (out/'organization-mismatch.json').write_bytes(raw(diagnostic))
        need(type(evidence['context']['targets']) is tuple and
             type(f['context']['targets']) is list and
             type(evidence['context']['weights']) is tuple and
             type(f['context']['weights']) is list and not old_equal,
             'R1_representation_obstruction_not_reproduced')
        need(same_bytes,'independent_organization_canonical_bytes')
        representation_regressions.append(dict(mode=mode,phase=phase,
            runtime_targets='tuple',saved_targets='list',R1_object_equal=old_equal,
            canonical_bytes_equal=same_bytes,sha256=h(raw(evidence))))
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=evidence))
        need((d/(pin+'.json')).read_bytes()==x['bytes'],'immutable_after_phase')
        if phase=='recovered':
            results.append(dict(mode=mode,product_pin=pin,stages=x['stages'],cold_copy_exact=True))
        print('PASS independent R10 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x['pin']),'live_policy_frozen',
                 mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=state[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x['pin']),'inactive_generation',mode+':dead:'+bridge.pin)
    source=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py'
    before=source.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,callcode in [
        ("                deny(mode+':cross_manifest_ticket'","                r10_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r10_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r10_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r10_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r10_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r10_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'independent_hook_anchor')
        code=code.replace(anchor,callcode+'\n'+anchor)
    scope=dict(__name__='r10_independent_oracle',__file__=str(source),
               r10_hook=hook,r10_fenced=fenced,r10_dead=dead)
    exec(compile(code,str(source),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r10-ind-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_actual_independent_oracle_exact')
    need(source.read_bytes()==before and len(results)==4,'scope_preserved')
    decisions=[x for r in results for s in r['stages'] for x in s['decisions']]
    reads=sum(x[1]=='OBSERVED_R18_NEXT_CYCLE' for x in decisions)
    need((len(decisions),reads,len(neg))==(32,12,52),'independent_scope_counts')
    need(len(representation_regressions)==16,'R1_representation_regression_count')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',
        repaired_R1_representation_boundary=True,
        representation_regressions=representation_regressions,
        sandbox_members=22,R9_members=52,R18_members=29,independent_decoded_roots=24,
        independent_decoded_objects=object_count,actual_native_generations=8,
        lifecycle_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        additional_refusals=neg,actual_R9_worker_deaths=4,cold_record_copies=4,
        checks=checks,rows=results,R9_oracle_exact=True,sandbox_product_bytes_exact=True,
        old_domain_semantic_learning=False,external_supervisor_loss_recovered=False,
        execution_permission=False,production_authority=False,formal_descent=False,
        full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result))
    print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
