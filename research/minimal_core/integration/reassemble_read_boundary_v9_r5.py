"""v9 R5: rejoin the finite R32 view lane to real R33-R41 read boundaries.

Do not infer a genuine archive root, read evidence or authority from a view,
record hash, shared causal origin or a selected representation. All writes
and revocations below are confined to disposable research fixtures.
"""
import copy,json,sys,tempfile,sqlite3
from pathlib import Path
from collections import defaultdict
from . import recompute_c60_and_bound_views_v9_r4d_independent as prior
from research.minimal_core.memoryos import lazy_history as lh
from research.minimal_core.memoryos.inputs import CORE,blob,h,seal,need,read_members
from .reassembly_frontier import git

R4=prior.r4
PRE=CORE/'evidence/integration/reassembly-v9-r4d-c60-and-bound-views-independent'
SAVED='f0a86f61b79143bbdf99aa5c6fc22d41b95c4a69'
TESTED='1a9de1837e6123f22579964600f8610181278f1f'
RECEIPT='71c61bd7136e66fdee9224f0624b673050523bc5'
RESULT='ff14940f72c0ec770651fe6f445f4ba8a0d679902f46b7b69d01068c1af9d3f9'
STATUS='SCOPED_REASSEMBLY_V9_R5_READ_BOUNDARY_PASS'
PINS={
 'integration/recompute_c60_and_bound_views_v9_r4d_independent.py':'c925d8da11780dde0c6f9426bf331b05716b146a',
 'r33_r3/bound_archive.py':'d7d6f9d57e137c7df95295cef59a5a909a850bc2',
 'r33_r3/test_bound_archive.py':'c99a8725ddcb7f749cfbce530dda041a572d6dcd',
 'r33_r2/anchored_lifecycle_r2.py':'78e93f0ce3656aea9a892e2d2f3133fe67fcd83c',
 'r34/terminal_read.py':'a98d3a45974c503e73422b000c701b77ae1f207c',
 'r35/monotone_read.py':'c54738ecbd8490dd2c77a9e8419da982fe65f20c',
 'r37/coordinator_transfer.py':'a0eabf3d2d567d083b966a2c26db32f4af99f806',
 'r38/shared_read.py':'15a0748bf2625b2668a4675cadfe61bff7971632',
 'r39/stream_read.py':'650a02f2bdbfa6fe22c9da49f6a7f4c5dabb6cee',
 'r41/read_kernel.py':'b26175cac21935887e04f1aacb13a91d722fb365',
 'memoryos/lazy_history.py':'a73a88d9d6f903c9b5265b49eaa284440d904eb0',
 'memoryos/verify_selective.py':'af07537c521de755c653f030060ccb61ae0f742b',
 'integration/r1-r56-reassembly-inventory-20261206.json':'4adcc9f10d172f940ffd0740ce0a79804b4bfe18',
 'integration/r1-r56-workflow-index-20261206.json':'b1e422526afda8cd93563cb16c72e913716548d8',
}
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):R4.write(p,v)
def digest(v):return h(seal(v))

def verify_prior():
    for rel,oid in PINS.items():
        p=CORE/rel
        need(p.is_file() and not p.is_symlink() and blob(p)==oid,'fixed_source:'+rel)
    need(git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R4D_independent_saved_parent')
    need(blob(PRE/'receipt.json')==RECEIPT,'R4D_independent_receipt')
    r=read(PRE/'receipt.json');actual=prior.inventory(PRE);actual.pop('receipt.json')
    need(actual==r['files'] and len(actual)==16 and actual['result.json']==RESULT,'all_16_independent_bytes')
    need(r['tested_head']==TESTED and r['run_id']=='47810223750' and r['status']==prior.STATUS and r['deterministic_files']==12 and r['normal_optimized_sandbox_equal'] is True,'R4D_independent_scope')
    need(all(v is False for k,v in r.items() if k.startswith('original_') or k in ('full_integration','production_authority','execution_permission','lean_executed')),'R4D_limits')
    s=prior.verify_prior()
    need(all(actual[k]==v for k,v in s['files'].items() if k!='preflight.log') and len(s['files'])==13,'R4D_twelve_shared_bytes')
    rel=prior.reconcile(PRE,prior.graph_input())
    need(rel==r['relation']==read(PRE/'structural-reconciliation.json'),'R4D_independent_relation')
    inv=read(CORE/'integration/r1-r56-reassembly-inventory-20261206.json')
    need([x['stage'] for x in inv['stages']]==list(range(1,57)) and all(x['allow_omit'] is False and x['integrated'] is False for x in inv['stages']) and len(inv['original_inventory'])==344 and len(inv['historical_workflows'])==82 and len(inv['remaining_obstructions'])==11,'retained_frontier')
    print('PASS R4D 13 sandbox and 16 independent files, 12 deterministic common files, 56 stage obligations',flush=True)
    return r

def run(out):
    verify_prior()
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r41'))
    from read_kernel import ReadKernel
    from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS
    from bound_archive import Archive,Held
    from monotone_read import Projection,domain_for,validate_history
    from coordinator_transfer import CoordinatorFence
    sys.path.insert(0,str(CORE/'r33_r3'))
    import test_bound_archive
    b,pin,pins,inv=R4.r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r5-exact-') as t:
        t=Path(t);directory=R4.r2.v1.make_directory(t/'r23',b,pin,pins,inv)
        members=read_members(directory)
        need(len(members)==12 and {k:h(v) for k,v in members.items()}==pins,'R23_exact_members')
        old=AuthenticatedArchive(CORE.parents[1],R4.MEM/'data/r21',directory)
        legacy=old.archive;graph=legacy.graph();roots=legacy.inventory()
        need(len(roots)==25 and len(graph)==99,'original_archive_domain')
        evidence=(CORE/'evidence/r23/independent-ci-47580801634-job-145864556067.json').read_bytes()
        r33=test_bound_archive.run(directory,legacy.codec,evidence)
        need(r33['roots']==25 and r33['revocation_pairs']==2475 and r33['production_authority'] is False and r33['actual_revocation'] is False,'R33_original_regressions')
        write(out/'r33-original-regressions.json',r33)
        budget,selection=R4.r2.v1.selective(b,pin,pins,inv)
        hist=lh.History(b,pin,inv,budget=budget,original_codec=legacy.codec)
        new=copy.copy(old);new.archive=lh.bound_reader(legacy,hist,Archive)
        need(not hasattr(new.archive,'_image_bytes') and domain_for(new.archive)==domain_for(legacy),'exact_lazy_domain')
        with prior.candidate.previous.restored_member_scope(directory):
            e=R4.r32.build()
        need(e.graph==graph,'shared_provenance_graph')
        _,gct,k5,g=R4.r2.modules(__import__('lifecycle_common'))
        bindings=R4.Bindings(e,g)
        requests=[(i,*bindings.entry(i)) for i in range(920)]
        refs=[bindings.match(i,bd,row) for i,bd,row in requests]
        expected_refs=read(PRE/'r32/bound-transition-receipts.json')
        need(len(expected_refs)==920 and all(all(rec[k]==v for k,v in ref.items()) for ref,rec in zip(refs,expected_refs,strict=True)),'R4D_exact_binding_identity')
        cat=R4.v1.STORE/'catalog'
        catpins=read(PRE/'r32/catalog-inventory.json')
        model=R4.compact.Model(e,cat,R4.v1.receipt()['files']['catalog/index.json'],catpins)
        view=R4.BoundViews(model,bindings)
        cat_before={p.name:h(p.read_bytes()) for p in cat.iterdir() if p.is_file()}
        anc=prior.closures(graph)
        by_origin=defaultdict(list)
        for k in sorted(roots):by_origin[legacy.binding(k).origin].append(k)
        # Association by origin is diagnostic only. It is not a root resolver.
        relations=[dict(ref,archive_roots_same_origin=by_origin.get(ref['origin'],[]),candidate_is_read_evidence=False,authority=False) for ref in refs]
        write(out/'binding-root-relations.json',relations)
        real=tuple(sorted(roots))
        synthetic=tuple('r32-binding/'+r['record_sha256'] for r in refs)
        need(len(set(synthetic))==920 and not set(real)&set(synthetic),'separate_request_domains')
        allkeys=real+synthetic
        paths={k:provision_research_copy(t/(k+'.sqlite'),old.records[k]) for k in NEW_LABELS}
        source={k:h(p.read_bytes()) for k,p in paths.items()}
        domain=domain_for(legacy);projection=Projection.provision(t/'projection.sqlite',domain)
        stages=[];faults=[]
        def capture(fn):
            try:return ('value',fn())
            except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as exc:return ('error',type(exc).__name__,str(exc))
        def reject(name,x,y,why):
            a,z=capture(x),capture(y)
            need(a==z and a[0]=='error' and why in a[-1],'boundary_refusal:'+name)
            faults.append(dict(name=name,exception=a[1],reason=a[2]))
        with CoordinatorFence(domain) as fence:
            c=fence.controller()
            def kernels():return ReadKernel(old,paths,projection,c),ReadKernel(new,paths,projection,c)
            a,z=kernels()
            def state():
                with c.reader.pin() as rows:return validate_history(domain,rows)
            def advance(contexts,revoked):
                c.submit(c.prepare(contexts,revoked));projection.synchronize(c.reader)
            def stage(name):
                q=state();rev=set(q['revoked'])
                want=tuple(k for k in real if not anc[legacy.binding(k).origin]&rev and (q['contexts'][k.split('/')[0]]=='all' or k.endswith('/'+q['contexts'][k.split('/')[0]])))
                x=a.batch_validate(allkeys);y=z.batch_validate(allkeys)
                need(x==y,'batch_validate:'+name)
                bundle,refused=x
                need(tuple(k for k,_ in bundle.entries)==want and all(not ev.authority for _,ev in bundle.entries),'genuine_root_scope:'+name)
                bad={k:(typ,reason) for k,typ,reason in refused}
                need(set(bad)==set(allkeys)-set(want) and all(bad[k]==('Missing','NO_DATA:unbound_object') for k in synthetic),'synthetic_not_root:'+name)
                ar=a.batch_read(bundle);zr=z.batch_read(bundle)
                need(ar==zr and ar[1]==() and tuple(k for k,_ in ar[0])==want and all(h(raw)==roots[k]['sha256'] for k,raw in ar[0]),'authenticated_root_bytes:'+name)
                need(a.immediate(allkeys)==z.immediate(allkeys)==(bundle,refused,*ar),'immediate_contract:'+name)
                for k in real:
                    av,zv=capture(lambda:a.scalar_validate(k)),capture(lambda:z.scalar_validate(k))
                    need(av==zv and (av[0]=='value')==(k in want),'scalar_validate:'+name)
                    if av[0]=='value':
                        need(a.scalar_read(k,av[1])==z.scalar_read(k,av[1])==legacy.restore(k),'scalar_bytes:'+name)
                eligible=[ref for ref in refs if not anc[ref['origin']]&rev]
                held=[ref for ref in refs if anc[ref['origin']]&rev]
                for mode in ('coarse','exact'):
                    result=view.batch(0,mode,requests,tuple(sorted(rev)))
                    need(result['accepted']==eligible and [dict(ref,reason='HOLD:revoked_dependency') for ref in held]==result['held'] and result['authority'] is False and result['writeback'] is False,'R32_scope:'+name+mode)
                stages.append(dict(name=name,contexts=q['contexts'],revoked=sorted(rev),archive_accepted=list(want),archive_read=len(want),archive_refused=len(real)-len(want),synthetic_refused=len(synthetic),synthetic_refusal_digest=digest([x for x in refused if x[0] in synthetic]),view_eligible=len(eligible),view_held=len(held),view_eligible_digest=digest(eligible),authority=False))
                return bundle
            first=stage('genesis')
            safe='r18-initial/memorial';known='r22-independent-g3/memorial'
            first_ev=a.scalar_validate(known)
            i,bd,row=requests[0];p=view.proposal(view.start(i,bd,row),bd,row,2,'exact')
            reject('bound_view_proposal_not_read_evidence',lambda:a.scalar_read(safe,p),lambda:z.scalar_read(safe,p),'stale_coordinator_evidence')
            reject('synthetic_scalar',lambda:a.scalar_validate(synthetic[0]),lambda:z.scalar_validate(synthetic[0]),'unbound_object')
            q=state();advance(q['contexts'],['r22-independent-g3:0'])
            reject('stale_scalar',lambda:a.scalar_read(known,first_ev),lambda:z.scalar_read(known,first_ev),'stale_checkpoint_evidence')
            reject('stale_bundle',lambda:a.batch_read(first),lambda:z.batch_read(first),'stale_checkpoint_evidence')
            old_bundle=stage('revoked')
            q=state();advance({**q['contexts'],'r18-initial':'memorial'},q['revoked'])
            stage('narrowed')
            hist.retire();need(hist.report()['resident_bytes']==0,'lazy_retirement')
            q=state();advance({**q['contexts'],'r18-initial':'all'},q['revoked'])
            stage('reactivated')
            reject('ABA_bundle',lambda:a.batch_read(old_bundle),lambda:z.batch_read(old_bundle),'stale_checkpoint_evidence')
            ev=a.scalar_validate(safe);old_a,old_z=a,z
            term,scope=c.checkpoint();c=c.handover('coordinator-1',term,scope);a,z=kernels()
            reject('retired_coordinator',lambda:old_a.scalar_validate(safe),lambda:old_z.scalar_validate(safe),'inactive_coordinator')
            reject('stale_term',lambda:a.scalar_read(safe,ev),lambda:z.scalar_read(safe,ev),'stale_coordinator_evidence')
            stage('coordinator_transferred')
        need([s['archive_read'] for s in stages]==[25,17,15,17,17],'original_R41_scope_counts')
        need(stages[1]['view_eligible']==stages[2]['view_eligible']==stages[3]['view_eligible']==stages[4]['view_eligible'] and stages[1]['view_eligible_digest']==stages[2]['view_eligible_digest']==stages[3]['view_eligible_digest']==stages[4]['view_eligible_digest'],'context_not_view_mode')
        need(source=={k:h(p.read_bytes()) for k,p in paths.items()} and cat_before=={p.name:h(p.read_bytes()) for p in cat.iterdir() if p.is_file()},'source_bytes_unchanged')
        write(out/'read-boundary-stages.json',stages);write(out/'boundary-refusals.json',faults)
        report=dict(status=STATUS,bindings=920,stages=len(stages),synthetic_refusals=sum(s['synthetic_refused'] for s in stages),view_guard_pairs=920*2*len(stages),genuine_roots=25,archive_reads=[s['archive_read'] for s in stages],r33_revocation_pairs=r33['revocation_pairs'],boundary_faults=len(faults),same_origin_associations=sum(bool(r['archive_roots_same_origin']) for r in relations),lazy_budget=budget,history_final=hist.report(),full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,scope='finite original R33 R3/R34-R41 read boundary on authenticated full versus selectively restored R23 roots; R32 candidate views share causal graph but do not resolve roots or authorize reads; no live authority')
        need(report['synthetic_refusals']==4600 and report['view_guard_pairs']==9200,'stage_domain')
        write(out/'result.json',report)
        print(STATUS,flush=True)
    verify_prior()

if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
