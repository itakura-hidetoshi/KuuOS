"""R23 selective restoration and actual R41 boundary comparison."""
import copy,json,sys,tempfile,shutil,sqlite3
from pathlib import Path
from itertools import product
from dataclasses import replace
from .inputs import HERE,CORE,DATA,expected,blob,h,seal,need
from . import lazy_history as lh,distill_history,verify_adaptive_retained as prior
from research.minimal_core.r23 import memory_image as codec

def raw(x):return seal(x)+b'\n'
def load(p):return json.loads(p.read_bytes())
def pin_file(p,pin):need(h(p.read_bytes())==pin,'file_pin:'+p.name);return p.read_bytes()
def inputs():
    receipt=prior.receipt();pins=expected()
    b=pin_file(prior.STORE/'history.json',receipt['files']['history.json'])
    inv=json.loads(pin_file(DATA/'root-inventory.json',pins['root-inventory.json']))
    need(len(inv)==25,'root_count')
    return b,receipt['files']['history.json'],pins,inv
def make_directory(out,b,pin,pins,inv):
    # R34/R52 original admission still sees the exact R23 directory. The
    # reconstructed large image is transient, not a new persistent store.
    out.mkdir(parents=True,exist_ok=False)
    for name,sha in pins.items():
        if name=='memory-image.json':
            z=distill_history.restore(b,pin,sha);data=raw(z)
        else:data=pin_file(DATA/name,sha)
        need(h(data)==sha,'directory_binding:'+name)
        (out/name).write_bytes(data)
    return out

def selective(b,pin,pins,inv):
    ex={k:v['sha256'] for k,v in inv.items()}
    factory=lambda budget:lh.History(b,pin,inv,budget=budget)
    model=factory(0)
    # A single real root need not expand all 25 roots or 93 objects.
    key='r18-independent/basis';need(h(model.restore(key))==ex[key],'single_root')
    single=model.report();need(single['root_decodes']==1 and single.get('object_decodes',0)<93,'selective_activation')
    trace=tuple(sorted(inv))*2+tuple(k for k in sorted(inv) if k.endswith('/memorial'))*4+tuple(sorted(inv))
    selected,audit=lh.choose_budget(factory,trace,ex)
    chosen=factory(selected);need(all(h(chosen.restore(k))==ex[k] for k in trace),'chosen_exact')
    chosen_report=chosen.report()
    need(chosen_report['template_decodes']<=audit[0]['stats']['template_decodes'],'candidate_cost')
    # A returned mutable template must not contaminate subsequent restoration.
    first=chosen._image['roots'][key];first['sha256']='0'*64
    need(h(chosen.restore(key))==ex[key],'returned_template_alias')
    chosen.retire();need(chosen.report()['resident_bytes']==0,'dormant')
    need(h(chosen.restore(key))==ex[key],'reactivated')
    faults=[]
    def reject(name,fn,reason):
        try:fn()
        except (ValueError,KeyError,TypeError,IndexError) as exc:
            need(reason in str(exc),'wrong_fault:'+name+':'+str(exc));faults.append(name)
        else:raise ValueError('fault_accepted:'+name)
    reject('wrong_compact_bytes',lambda:lh.History(b+b' ',pin,inv),'distilled_pin')
    reject('unknown_root',lambda:chosen.restore('pair/0/1'),'root_missing')
    bad=copy.deepcopy(inv);bad[key]['sha256']='0'*64
    reject('forged_root_pin',lambda:lh.History(b,pin,bad).restore(key),'trusted_root_mismatch')
    # Same compact bytes must reconstruct the complete original image too.
    need(h(raw(distill_history.restore(b,pin,pins['memory-image.json'])))==pins['memory-image.json'],'image_exact')
    return selected,dict(single_root=single,requests=len(trace),candidate_audit=audit,selected=chosen_report,reactivated=chosen.report(),faults=faults,root_count=25,objects=93)

def native_r41(repo,r21,r23,b,pin,inv,budget):
    sys.path.insert(0,str(CORE/'r41'))
    from read_kernel import ReadKernel
    from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
    from bound_archive import Archive,Held
    from monotone_read import Projection,domain_for,validate_history
    from coordinator_transfer import CoordinatorFence
    old=AuthenticatedArchive(repo,r21,r23)
    legacy=old.archive
    hist=lh.History(b,pin,inv,budget=budget,original_codec=legacy.codec)
    new=copy.copy(old);new.archive=lh.bound_reader(legacy,hist,Archive)
    need(not hasattr(new.archive,'_image_bytes'),'full_image_retained')
    need(domain_for(new.archive)==domain_for(legacy),'domain_identity')
    keys=tuple(sorted(legacy.inventory()));checks=[];stages=[]
    def capture(fn):
        try:return ('value',fn())
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:return ('error',type(ex).__name__,str(ex))
    def equal(name,a,b,reason=None):
        x,y=capture(a),capture(b)
        need(x==y,'differential:'+name)
        if reason is not None:need(x[0]=='error' and reason in x[-1],'refusal:'+name)
        checks.append(name);return x
    with tempfile.TemporaryDirectory(prefix='adaptive-r41-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),old.records[k]) for k in NEW_LABELS}
        source={k:h(v.read_bytes()) for k,v in paths.items()}
        domain=domain_for(legacy);p=Projection.provision(tmp/'projection.sqlite',domain)
        with CoordinatorFence(domain) as fence:
            c=fence.controller()
            def kernels():return ReadKernel(old,paths,p,c),ReadKernel(new,paths,p,c)
            a,z=kernels()
            def stage(name,order=keys):
                vals=[]
                for k in order:
                    v=equal(name+':scalar_validate:'+k,lambda k=k:a.scalar_validate(k),lambda k=k:z.scalar_validate(k))
                    if v[0]=='value':
                        ev=v[1]
                        r=equal(name+':scalar_read:'+k,lambda k=k:a.scalar_read(k,ev),lambda k=k:z.scalar_read(k,ev))
                        if r[0]=='value':vals.append(k)
                v=equal(name+':batch_validate',lambda:a.batch_validate(order),lambda:z.batch_validate(order))
                bundle,refused=v[1]
                br=equal(name+':batch_read',lambda:a.batch_read(bundle),lambda:z.batch_read(bundle))[1]
                now=equal(name+':immediate',lambda:a.immediate(order),lambda:z.immediate(order))[1]
                need(tuple(k for k,_ in br[0])==tuple(vals) and now==(bundle,refused,*br),'ordered_read')
                stages.append(dict(name=name,requested=len(order),read=len(vals),refused=len(refused)))
                return bundle
            first=stage('genesis')
            need(len(first.entries)==25,'genesis')
            # Cache use does not change stale evidence or refusal order.
            known='r22-independent-g3/memorial';safe='r18-initial/memorial'
            ev=equal('initial_evidence',lambda:a.scalar_validate(known),lambda:z.scalar_validate(known))[1]
            equal('unknown_root',lambda:a.scalar_validate('pair/0/1'),lambda:z.scalar_validate('pair/0/1'),'unbound_object')
            equal('duplicate_batch',lambda:a.batch_validate((safe,safe)),lambda:z.batch_validate((safe,safe)),'duplicate_root_key')
            def state():
                with c.reader.pin() as rows:return validate_history(domain,rows)
            q=state();c.submit(c.prepare(q['contexts'],['r22-independent-g3:0']));p.synchronize(c.reader)
            equal('stale_scalar',lambda:a.scalar_read(known,ev),lambda:z.scalar_read(known,ev),'stale_checkpoint_evidence')
            equal('stale_bundle',lambda:a.batch_read(first),lambda:z.batch_read(first),'stale_checkpoint_evidence')
            narrowed1=stage('revoked')
            q=state();c.submit(c.prepare({**q['contexts'],'r18-initial':'memorial'},q['revoked']));p.synchronize(c.reader)
            stage('narrowed')
            # Retire only ephemeral representation; all authentic bytes,
            # domain, lineage, and monotone witness remain.
            before=hist.report();hist.retire();need(hist.report()['resident_bytes']==0,'retire')
            q=state();c.submit(c.prepare({**q['contexts'],'r18-initial':'all'},q['revoked']));p.synchronize(c.reader)
            stage('reactivated')
            equal('aba',lambda:a.batch_read(narrowed1),lambda:z.batch_read(narrowed1),'stale_checkpoint_evidence')
            ev=equal('pre_transfer',lambda:a.scalar_validate(safe),lambda:z.scalar_validate(safe))[1]
            old_a,old_z=a,z;term,scope=c.checkpoint();c=c.handover('coordinator-1',term,scope)
            a,z=kernels()
            equal('retired_port',lambda:old_a.scalar_validate(safe),lambda:old_z.scalar_validate(safe),'inactive_coordinator')
            equal('stale_term',lambda:a.scalar_read(safe,ev),lambda:z.scalar_read(safe,ev),'stale_coordinator_evidence')
            stage('coordinator_transferred')
        need(source=={k:h(v.read_bytes()) for k,v in paths.items()},'terminal_source_changed')
    need([s['read'] for s in stages]==[25,17,15,17,17],'observed_scope')
    return dict(stages=stages,cases=checks,count=len(checks),before_retirement=before,final=hist.report(),source_bytes_unchanged=True,existing_read_kernel=True,production_authority=False)

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    b,pin,pins,inv=inputs();budget,s=selective(b,pin,pins,inv)
    with tempfile.TemporaryDirectory(prefix='adaptive-exact-input-') as t:
        r23=make_directory(Path(t)/'r23',b,pin,pins,inv)
        result=native_r41(HERE.parents[2],HERE/'data/r21',r23,b,pin,inv,budget)
    summary=dict(status='SCOPED_SELECTIVE_R23_R41_PASS',selected_budget=budget,selective=s,r41=result,original_authority=False,full_integration=False,lean_executed=False,scope='finite exact R23 templates and actual R41 read kernel; no full R52 lazy runtime, no new issuer')
    (out/'result.json').write_bytes(raw(summary));print(json.dumps(summary,indent=2))
if __name__=='__main__':
    if sys.argv[1]=='prepare':
        b,pin,pins,inv=inputs();make_directory(Path(sys.argv[2]),b,pin,pins,inv)
    else:run(Path(sys.argv[2]))
