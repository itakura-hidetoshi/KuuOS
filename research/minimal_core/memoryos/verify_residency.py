"""Actual R41-driven residency selection with cold retirement, R2."""
import gc,sys,json,tempfile,weakref
from pathlib import Path
from .inputs import HERE,CORE,h,seal,need
from . import verify_selective as v1,adaptive_residency as ar

def raw(o):return seal(o)+b'\n'
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    b,pin,pins,inv=v1.inputs()
    ex={k:v['sha256'] for k,v in inv.items()}
    sys.path.insert(0,str(CORE/'r41'))
    from read_kernel import ReadKernel
    from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
    from bound_archive import Held,Archive
    from monotone_read import Projection,domain_for,validate_history
    from coordinator_transfer import CoordinatorFence
    repo=HERE.parents[2];r21=HERE/'data/r21'
    with tempfile.TemporaryDirectory(prefix='adaptive-residency-r2-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,pin,pins,inv)
        ref=AuthenticatedArchive(repo,r21,r23)
        auth=AuthenticatedArchive(repo,r21,r23)
        previous=weakref.ref(auth.archive)
        hist=ar.adopt_authenticated(auth,b,pin,inv,pins['memory-image.json'])
        gc.collect()
        need(previous() is None and not hasattr(auth.archive,'_image_bytes'),'legacy_object_not_released')
        need(domain_for(auth.archive)==domain_for(ref.archive),'domain_identity')
        # Negative control: old R1 constructor really did retain legacy.
        from . import lazy_history
        victim=AuthenticatedArchive(repo,r21,r23)
        w=weakref.ref(victim.archive)
        r1=lazy_history.bound_reader(victim.archive,lazy_history.History(b,pin,inv),Archive)
        del victim;gc.collect()
        need(w() is not None,'R1_closure_obstruction_not_observed')
        del r1;gc.collect();need(w() is None,'negative_control_cleanup')
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        frozen={k:h(v.read_bytes()) for k,v in paths.items()};domain=domain_for(ref.archive)
        projection=Projection.provision(tmp/'projection.sqlite',domain)
        keys=tuple(sorted(inv));stages=[];faults=[];changes=[]
        factory=lambda budget:ar.ResidentHistory(b,pin,inv,budget=budget)
        with CoordinatorFence(domain) as fence:
            c=fence.controller();teacher=ReadKernel(ref,paths,projection,c);student=ReadKernel(auth,paths,projection,c)
            def observe():
                a,z=teacher.immediate(keys),student.immediate(keys)
                need(a==z,'immediate_differential')
                need(all(not e.authority for _,e in z[0].entries),'authority')
                return z
            def proposal(now):
                accepted=tuple(k for k,_ in now[2])
                budget,candidates=ar.propose_budget(factory,accepted,ex)
                return dict(scope=now[0].scope,keys=accepted,budget=budget,candidates=candidates)
            def activate(now,p):
                # Reuse the native R41 read gate on the old evidence. A
                # stale scope does not grant a cache transition.
                need(now[0].scope==p['scope'] and tuple(k for k,_ in now[2])==p['keys'],'proposal_binding')
                need(student.batch_read(now[0])==(now[2],now[3]),'fresh_read_scope')
                hist.reconfigure(p['budget'])
            def state():
                with c.reader.pin() as rows:return validate_history(domain,rows)
            def advance(contexts,revoked):
                c.submit(c.prepare(contexts,revoked));projection.synchronize(c.reader)
            def stage(name,now=None):
                now=observe() if now is None else now
                p=proposal(now);old=hist.budget
                activate(now,p)
                before=hist.report()
                for _ in range(3):need(observe()==now,'stable_reobservation')
                after=hist.report()
                stages.append(dict(name=name,accepted=len(now[2]),refused=len(now[1]),prior_budget=old,selected_budget=p['budget'],candidate_audit=p['candidates'],read_requests=after.get('root_requests',0)-before.get('root_requests',0),template_decodes=after.get('template_decodes',0)-before.get('template_decodes',0),template_hits=after.get('template_hits',0)-before.get('template_hits',0),resident_bytes=after['resident_bytes'],scope=vars(p['scope'])))
                changes.append(p['budget'])
                return now,p
            old,stale=stage('genesis')
            q=state();advance(q['contexts'],['r22-independent-g3:0'])
            old_budget=hist.budget
            try:activate(old,stale)
            except Held as exc:need('stale_checkpoint_evidence' in str(exc),'wrong_stale_failure');faults.append('stale_budget_candidate')
            else:raise ValueError('stale_candidate_adopted')
            need(hist.budget==old_budget,'stale_changed_residency')
            stage('revoked')
            q=state();advance({**q['contexts'],'r18-initial':'memorial'},q['revoked'])
            stage('narrowed')
            q=state();advance({**q['contexts'],'r18-initial':'all'},q['revoked'])
            hist.retire();need(hist.report()['resident_bytes']==0,'retirement')
            stage('reactivated')
            q=state();advance(q['contexts'],sorted([*q['revoked'],'r18-initial:0']))
            stage('second_revocation')
            q=state();advance(q['contexts'],list(domain.nodes))
            stage('all_revoked')
            need(hist.budget==0 and hist.report()['resident_bytes']==0,'all_revoked_residency')
        need([s['accepted'] for s in stages]==[25,17,15,17,3,0],'actual_scope_sequence')
        need(frozen=={k:h(v.read_bytes()) for k,v in paths.items()},'terminal_bytes_changed')
        need(all(s['resident_bytes']<=s['selected_budget'] for s in stages),'resident_budget_violation')
    result=dict(status='SCOPED_R41_OBSERVED_RESIDENCY_R2_PASS',legacy_archive_collected=True,r1_closure_obstruction_reproduced=True,stages=stages,budgets=changes,faults=faults,archive_preserved=True,cache_authority=False,full_integration=False,lean_executed=False,scope='actual R41 fixture, resident template bytes only, not total RSS or R52 lazy-worker integration')
    (out/'result.json').write_bytes(raw(result))
    print(json.dumps({**result,'stages':[{k:v for k,v in s.items() if k!='candidate_audit'} for s in stages]},indent=2))
if __name__=='__main__':run(Path(sys.argv[1]))
