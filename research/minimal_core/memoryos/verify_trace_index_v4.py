"""Adaptive v4 certification candidate. Test-only instrumentation, never authority."""
import copy,json,sys,tempfile,time
from pathlib import Path
from unittest.mock import patch
from .inputs import HERE,h,blob,need,seal
from . import trace_index as ti, dependency_residency as dep, lazy_history as lh
from . import verify_selective as v1,indexed_worker as cw,verify_indexed_worker as regression

V3=HERE/'evidence/adaptive-v3-independent'
V3_RECEIPT='fd7d088eff3d613ca7b3e0b97f3bad4dee248f04'
V3_RESULT='6731fcb6c57c06672f54cf0cff3ebb7d6aa428e64535d157e1fe3e7695278136'
_original_serve=cw.serve

def raw(x):return seal(x)+b'\n'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):Path(p).write_bytes(raw(x))

def refuse(fn,reason):
    try:fn()
    except (ValueError,TypeError,KeyError,IndexError) as e:
        need(reason in str(e),'unexpected_refusal:'+reason+':'+str(e))
    else:raise ValueError('accepted_fault:'+reason)

def observe(fn):
    """Measure calls at the actual inherited restore entry, not reported counts."""
    count={'history_restores':0,'trace_restores':0}
    original=lh.History.restore
    def counted(self,key):
        count['history_restores']+=1
        count['trace_restores']+=int(isinstance(self,dep.Trace))
        return original(self,key)
    with patch.object(lh.History,'restore',counted):
        start=time.perf_counter_ns()
        value=fn()
        elapsed=time.perf_counter_ns()-start
    return value,count,elapsed

def measured_serve(inputs,raw_log,tip,mode,read_pipe,admin_pipe,representation,diagnostic):
    """Runs inside each real spawn child; retains separate non-deterministic timing."""
    d=Path(diagnostic);original_open=ti.open_index;original_plan=ti.Index.plan
    original_respond=cw.respond;opened={};times={};read_ns=0;read_calls=0
    def open_measured(*a,**kw):
        value,c,ns=observe(lambda:original_open(*a,**kw))
        opened.update(c);times['index_open_ns']=ns
        return value
    def plan_measured(self,keys):
        keys=tuple(keys)
        value,c,ns=observe(lambda:original_plan(self,keys))
        need(opened=={'history_restores':0,'trace_restores':0},'index_open_actual_restores')
        need(c=={'history_restores':0,'trace_restores':0},'index_plan_actual_restores')
        cw.write_once(d/'planning-observed.json',dict(open=opened,plan=c,keys=list(keys),modeled=value['training_requests'],authority=False))
        times['index_plan_ns']=ns
        cw.write_once(d/'timing.json',times)
        return value
    def respond_measured(msg,is_read,kernel,report):
        nonlocal read_ns,read_calls
        start=time.perf_counter_ns()
        value=original_respond(msg,is_read,kernel,report)
        if is_read:read_calls+=1;read_ns+=time.perf_counter_ns()-start
        if value[1]:
            cw.write_once(d/'read-timing.json',dict(read_calls=read_calls,read_dispatch_ns=read_ns))
        return value
    with patch.object(ti,'open_index',open_measured),patch.object(ti.Index,'plan',plan_measured),patch.object(cw,'respond',respond_measured):
        _original_serve(inputs,raw_log,tip,mode,read_pipe,admin_pipe,representation,diagnostic)

def faults(b,pin,inv,index):
    original=ti.INDEX.read_bytes();obj=json.loads(original);done=[]
    def check(name,fn,reason):
        refuse(fn,reason);done.append(name)
    with tempfile.TemporaryDirectory(prefix='v4-index-faults-') as tmp:
        d=Path(tmp)
        check('missing',lambda:ti.open_index(b,pin,inv,d/'missing'),'NO_DATA:trace_index')
        link=d/'link';link.symlink_to(ti.INDEX)
        check('symlink',lambda:ti.open_index(b,pin,inv,link),'NO_DATA:trace_index')
        path=d/'mutated';path.write_bytes(original+b' ')
        check('modified_file',lambda:ti.open_index(b,pin,inv,path),'trace_index_blob')
    check('modified_bytes',lambda:ti.Index(original+b' ',b,pin,inv),'trace_index_pin')
    check('wrong_source_bytes',lambda:ti.Index(original,b+b' ',pin,inv),'trace_source_pin')
    check('wrong_source_pin',lambda:ti.Index(original,b,'0'*64,inv),'trace_source_pin')
    altered=copy.deepcopy(inv);altered.pop(next(iter(altered)))
    check('wrong_inventory',lambda:ti.Index(original,b,pin,altered),'trace_root_inventory_pin')
    check('unknown_root',lambda:index.events(('pair/0/1',)),'NO_DATA:trace_root')
    def mutated(name,change,shape_reason=None):
        z=copy.deepcopy(obj);change(z);payload=raw(z)
        need(payload!=original,'fault_not_changed:'+name)
        check(name,lambda:ti.Index(payload,b,pin,inv),'trace_index_pin')
        if shape_reason:
            # Test structural defense under a deliberately replaced pin;
            # does not grant authority or accept a replacement in production.
            with patch.object(ti,'INDEX_PIN',h(payload)):
                check(name+'_shape',lambda:ti.Index(payload,b,pin,inv),shape_reason)
    def swap(z):
        row=bytearray.fromhex(z['traces'][0]);row[1],row[2]=row[2],row[1];z['traces'][0]=row.hex()
    mutated('reference_order',swap)
    mutated('positive_size_change',lambda z:z['sizes'].__setitem__(0,z['sizes'][0]+1))
    mutated('zero_size',lambda z:z['sizes'].__setitem__(0,0),'trace_size')
    def bad_id(z):
        row=bytearray.fromhex(z['traces'][0]);row[1]=255;z['traces'][0]=row.hex()
    mutated('template_id',bad_id,'trace_object_index')
    mutated('root_id',lambda z:z['traces'].__setitem__(0,'ff'+z['traces'][0][2:]),'trace_order')
    mutated('authority_metadata',lambda z:z.__setitem__('authority',True),'trace_index_identity')
    return done

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    need(blob(V3/'receipt.json')==V3_RECEIPT,'v3_receipt')
    prior=read(V3/'receipt.json')
    need(len(prior['files'])==22 and prior['files']['result.json']==V3_RESULT,'v3_inventory')
    need(all(h((V3/k).read_bytes())==v for k,v in prior['files'].items()),'v3_evidence_bytes')
    b,pin,pins,inv=v1.inputs()
    index,cert=ti.certify(b,pin,inv)
    need(cert['root_restores']==25 and cert['observed_events']==654 and cert['templates']==118 and cert['index_bytes']==2261,'certified_domain')
    denied=faults(b,pin,inv,index)
    with patch.object(cw,'serve',measured_serve):
        regression.run(out/'regression')
    result=out/'regression/result.json'
    need(result.read_bytes()==(V3/'result.json').read_bytes(),'v3_result_byte_mismatch')
    old=read(result);need(len(old['comparisons'])==8 and old['recovery']['exact_prior_observations'],'v3_worker_scope')
    workers=out/'regression/workers'
    plans=sorted(workers.rglob('planning-observed.json'))
    need(len(plans)==10,'actual_spawn_plan_count')
    scopes={};counts=[]
    for p in plans:
        data=read(p);boot=read(p.parent/'boot.json')
        selected=boot['selection'];keys=tuple(data['keys'])
        need(list(keys)==selected['accepted'] and data['modeled']==3*len(keys),'actual_scope')
        need(data['open']==data['plan']=={'history_restores':0,'trace_restores':0},'actual_training_restore_count')
        need(selected['planning']['actual_training_root_restores']==data['plan']['trace_restores'],'planning_receipt_reconcile')
        scopes[keys]=selected['choice']
        counts.append(dict(worker=str(p.parent.relative_to(workers)),roots=len(keys),indexed_training_restores=data['plan']['trace_restores'],modeled_training_requests=data['modeled']))
    timings=[];checks=[]
    expected={k:v['sha256'] for k,v in inv.items()}
    for keys,worker_choice in sorted(scopes.items()):
        fresh,fc,fn=observe(lambda:dep.plan(lambda:dep.Trace(b,pin,inv,budget=0),keys,expected))
        indexed,ic,idx=observe(lambda:index.plan(keys))
        need(fresh==indexed==worker_choice,'observed_index_plan_mismatch')
        need(fc=={'history_restores':3*len(keys),'trace_restores':3*len(keys)} and ic=={'history_restores':0,'trace_restores':0},'measured_training_count')
        checks.append(dict(roots=len(keys),fresh=fc,indexed=ic,exact_choice=True))
        timings.append(dict(roots=len(keys),fresh_plan_ns=fn,indexed_plan_ns=idx))
    need(sorted(x['roots'] for x in checks)==[0,3,15,17,25],'distinct_scopes')
    need(all(h((V3/k).read_bytes())==v for k,v in prior['files'].items()),'prior_mutation')
    write(out/'timing.json',dict(plan=timings,scope='one local measurement per distinct accepted scope; not a general speedup'))
    write(out/'result.json',dict(status='SCOPED_ADAPTIVE_V4_INDEX_PASS',certification=cert,rejected_faults=denied,actual_worker_planning=counts,plan_comparisons=checks,v3_result_byte_equal=True,v3_result_sha256=h(result.read_bytes()),r52_worker_pairs=8,recovery=old['recovery'],full_integration=False,production_authority=False,lean_executed=False,scope='finite R23 ordered trace index, actual R52 planning entry and unchanged R41 read and recovery; no production or general equivalence'))
    print((out/'result.json').read_text())
if __name__=='__main__':run(Path(sys.argv[1]))
