"""R21 R10 sandbox, using fixed R9 independent lifecycle as test fixture.
Instrumentation only adds observations; original R9 source and output are
checked unchanged. Research prefixes are separate temporary histories.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
import json,sys,tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()+b'\n'

def run(repo,out):
    c=repo/'research/minimal_core'
    sys.path.append(str(repo))
    sys.path.insert(0,str(c/'r52'))
    sys.path.insert(0,str(c/'r10'))
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r10 import build,read_product,organization
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop
    source=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py'
    original=source.read_bytes()
    need(blob(original)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_harness_pin')
    fixed=c/'evidence/integration/reassembly-v9-r21-derived-bridge-r9-independent'
    receipt=(fixed/'receipt.json').read_bytes();rec=json.loads(receipt)
    need(blob(receipt)=='69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','R9_receipt_pin')
    actual={p.relative_to(fixed).as_posix():h(p.read_bytes()) for p in fixed.rglob('*')
            if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==52,'all_R9_independent_members')
    out.mkdir(parents=True,exist_ok=False)
    contexts={};rows=[];refusals=[]
    def check_denied(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));refusals.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def hook(phase,mode,a,b,reference):
        expected=reference['next-inconclusive-reobserve/successor/witness.json']
        if phase=='initial':
            store=out/mode;store.mkdir()
            with tempfile.TemporaryDirectory(prefix='r21-r10-native-') as tmp:
                t=Path(tmp)
                # The original R7 synthetic fixture registry is restricted to
                # fixture.success; no external host action is authorized.
                loop,_=build_loop(t/'historical','inconclusive','INCONCLUSIVE',
                                  'INDETERMINATE','reobservation','observation_policy')
                pin,r=build((a,b),loop,store,t,expected)
            need(len(r['entries'])==2 and r['distillation']['root_count']==6,'retained_distinct_roots')
            contexts[mode]=dict(store=store,pin=pin,record=r,state=None,rows=[])
            # A rehashed binding swap is still not a valid product.
            entries=dict(r['entries'])
            entries[a.pin]=entries[b.pin]
            altered=dict(r,entries=entries)
            bad=persist(store,altered)
            check_denied(lambda:read_product(a,store,bad,h(expected)),
                         'r10_entry_binding',mode+':swapped_binding')
            check_denied(lambda:read_product(a,store,'0'*64,h(expected)),
                         'bridge_manifest_object',mode+':missing_product')
        x=contexts[mode];store=x['store'];pin=x['pin'];r=x['record']
        need(h((store/(pin+'.json')).read_bytes())==pin,'product_persisted')
        wants={'initial':(None,None),'shrunk':(None,'HOLD:inactive_context'),
               'revoked':('HOLD:bridge_revoked_dependency',)*2,
               'recovered':('HOLD:bridge_revoked_dependency',)*2}[phase]
        eligibility={};decisions=[]
        for bridge,want in zip((a,b),wants,strict=True):
            f=lambda:read_product(bridge,store,pin,h(expected))
            if want:
                check_denied(f,want,mode+':'+phase+':'+bridge.pin)
                decisions.append([bridge.pin,want]);eligibility[bridge.pin]=False
            else:
                need(f()==expected,'qualified_successor_bytes')
                decisions.append([bridge.pin,'OBSERVED_R18_NEXT_CYCLE']);eligibility[bridge.pin]=True
        x['state'],e=organization(x['state'],eligibility,'r21-r10/'+mode+'/'+phase)
        x['rows'].append(dict(phase=phase,decisions=decisions,organization=e))
        need(h((store/(pin+'.json')).read_bytes())==pin,'immutable_product_after_transition')
        if phase=='recovered':
            rows.append(dict(mode=mode,product_pin=pin,source_bytes=r['source_bytes'],
                             stored_archive_bytes=len(raw(r['archive'])),
                             persisted_record_bytes=len((store/(pin+'.json')).read_bytes()),
                             distinct_bindings=2,stages=x['rows']))
        print('PASS R21 R10 '+mode+' '+phase,flush=True)

    # Keep the R9 program fixed on disk. Add only four explicit calls at
    # unique structural anchors, in an isolated sandbox test namespace.
    code=original.decode()
    for anchor,phase in [
        ("                deny(mode+':cross_manifest_ticket'",'initial'),
        ("                deny(mode+':a_stale'",'shrunk'),
        ("                deny(mode+':revoked_generation'",'revoked'),
        ("                need(a3==a2 and b3==b2",'recovered')]:
        need(code.count(anchor)==1,'R9_hook_anchor:'+phase)
        code=code.replace(anchor,"                r10_hook('"+phase+"',mode,ba,bb,ref)\n"+anchor)
    scope={'__name__':'r21_r10_instrumented_R9','__file__':str(source),'r10_hook':hook}
    exec(compile(code,str(source),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r21-r10-R9-') as tmp:
        dest=Path(tmp)/'r9'
        scope['run'](repo,dest)
        saved=fixed/'r21-r9-independent-normal'
        def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
        need(inventory(dest)==inventory(saved),'R9_instrumented_output_exact')
    need(source.read_bytes()==original,'R9_source_unchanged')
    need(len(rows)==4 and len(refusals)==28,'R10_scope_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R10_DERIVED_CYCLE_PASS',
        R9_fixed_members=52,R9_instrumented_output_exact=True,
        modes=4,distinct_bound_products=8,actual_native_generations=8,
        lifecycle_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        explicit_refusals=refusals,rows=rows,retained_R9_worker_deaths=4,
        old_domain_semantic_learning=False,execution_permission=False,
        production_authority=False,formal_descent=False,full_integration=False,
        source_retirement=False,external_supervisor_loss_recovered=False)
    (out/'result.json').write_bytes(raw(result))
    print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
