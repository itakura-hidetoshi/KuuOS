"""Existing complete scoped regressions, then mode-local and R23 distillation."""
import json,sys,tempfile
from pathlib import Path
from itertools import product
from dataclasses import replace,asdict
from . import r32,verify,compact_catalog as compact,distill_history
from .inputs import h,seal,read_members,blob,need,CORE

def raw(o):return seal(o)+b'\n'
def check(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp);baseline=tmp/'baseline';verify.verify(baseline)
        mpath=verify.PREV/'restart_manifest.json';need(blob(mpath)==verify.INVENTORY_BLOB,'inventory_pin')
        m=json.loads(mpath.read_bytes());expected={v['path'][len('views/'):]:v['sha256'] for v in m['r32']['files'] if v['path'].startswith('views/')}
        pin='d05602dd78936d175a48c9ab417b032ebe872fd73f621b71d274c88ff8149c87'
        ip='f0858e3e1f4ea916d68bb0983c835064b886f24404aeb3c550c4686a53cfe091'
        old=(baseline/'catalog.json').read_bytes()
        cat=out/'catalog';report=compact.compile_catalog(old,pin,ip,expected,cat)
        e=r32.build();reference=r32.Model(e,tmp/'ref');model=compact.Model(e,cat,report['index_sha256'],expected)
        need(model.io.get('exact.json_reads',0)==model.io.get('coarse.json_reads',0)==0,'cold_index_only')
        # Match the original bytes before exercising the inherited gate.
        restored={}
        for name in expected:
            folder,fn=name.split('/');restored[name]=h(raw(model.fetch(folder,fn[:-5])))
        need(restored==expected,'exact_20_file_reconstruction')
        cold=compact.Model(e,cat,report['index_sha256'],expected)
        for root in range(9):
            need(cold.read(cold.catalog[root,'coarse'])==reference.read(reference.catalog[root,'coarse']),'coarse_read')
        need(cold.io.get('exact.json_reads',0)==0,'coarse_fetch_exact')
        coarse_io=dict(cold.io)
        for root in range(9):
            need(cold.read(cold.catalog[root,'exact'])==reference.read(reference.catalog[root,'exact']),'exact_read')
        need(cold.io['coarse.json_reads']==9,'exact_fetch_coarse')
        read_io=dict(cold.io)
        origin='r18-independent:0'
        start=r32.State(origin,model.catalog[0,'coarse'],0,r32.digest(['r32',origin]))
        def move(a,r,mode,revoked=()):
            p=model.proposal(a,model.catalog[r,mode],mode,revoked)
            q=reference.proposal(a,reference.catalog[r,mode],mode,revoked)
            need(p==q,'proposal_changed')
            v,status=model.commit(a,p,mode,revoked);w,refstatus=reference.commit(a,q,mode,revoked)
            need((v,status)==(w,refstatus) and status in ('ADOPTED_LOCAL_VIEW','NO_CHANGE'),'commit_changed')
            return v
        diamonds=distinct=0
        for r,s,mode,n in product(range(9),range(9),('coarse','exact'),('coarse','exact')):
            a=replace(start,view=model.catalog[r,mode])
            x=move(move(a,s,mode),s,n);y=move(move(a,r,n),s,n)
            need(x.view==y.view and x.origin==y.origin and model.read(x.view)==model.read(y.view),'diamond')
            diamonds+=1
            if r!=s and mode!=n:need(x.lineage!=y.lineage and x.revision==y.revision==2,'lineage');distinct+=1
        revocations=0
        for n,r in product(e.graph,repeat=2):
            def observed(m):
                try:m.guard(n,(r,));return 'PASS'
                except r32.Held:return 'HOLD'
            need(observed(model)==observed(reference),'revocation_changed');revocations+=1
        native=json.loads((baseline/'native_self_organization.json').read_bytes())
        selected=[];s=start
        for root,stage in zip((0,2,5,8),native['stages'],strict=True):
            mode=stage['mode'];need(tuple(stage['support'])==model.targets[mode],'native_support_binding')
            previous=s;s=move(s,root,mode)
            selected.append(dict(mode=mode,root=root,support=stage['support'],native_final=stage['final'],source=r32.digest(asdict(previous)),result=r32.digest(asdict(s)),revision=s.revision,lineage=s.lineage))
        need(native['rollback']['status']=='ROLLED_BACK' and s.revision==3,'native_schedule')
        # Bind native selection as a candidate only; current context/revocation
        # and exact target presence must still pass the existing R32 gate.
        p=model.proposal(start,model.catalog[2,'exact'],'exact',())
        faults=[]
        def roll(name,st,proposal,ctx,rev,why):
            got,status=model.commit(st,proposal,ctx,rev)
            need(got==st and why in status,'rollback:'+name+':'+status);faults.append(name)
        roll('changed_context',start,p,'coarse',(),'context_changed')
        roll('revoked_origin',start,p,'exact',(origin,),'revoked_dependency')
        roll('changed_revocation_epoch',start,p,'exact',('r18-initial:0',),'revocation_epoch_changed')
        roll('stale_source',move(start,1,'coarse'),p,'exact',(),'stale_source')
        exact=cat/'exact.json';coarse=cat/'coarse.json';index=cat/'index.json'
        # Separate dormant exact object from a still-valid coarse context.
        original=exact.read_bytes();exact.unlink()
        roll('missing_exact',start,p,'exact',(),'NO_DATA')
        z=compact.Model(e,cat,report['index_sha256'],expected);z.read(z.catalog[0,'coarse'])
        need(z.io.get('exact.json_reads',0)==0,'missing_exact_affects_coarse')
        exact.write_bytes(original+b' ')
        roll('changed_exact',start,p,'exact',(),'object_hash')
        exact.write_bytes(original)
        orig=coarse.read_bytes();coarse.unlink()
        z=compact.Model(e,cat,report['index_sha256'],expected);z.read(z.catalog[0,'exact'])
        need(z.io.get('coarse.json_reads',0)==0,'missing_coarse_affects_exact')
        coarse.write_bytes(orig)
        orig=index.read_bytes();index.write_bytes(orig+b' ')
        roll('changed_index',start,p,'exact',(),'object_hash');index.write_bytes(orig)
        need(model.read(model.catalog[2,'exact'])==reference.read(reference.catalog[2,'exact']),'recover_exact')
        need({x.name for x in cat.iterdir()}=={'index.json','exact.json','coarse.json'},'ordinary_files_only')
        need(h(index.read_bytes())==report['index_sha256'],'index_unchanged')
        members=read_members()
        b,hist=distill_history.distill(members['memory-image.json'],json.loads(members['root-inventory.json']))
        (out/'history.json').write_bytes(b)
        r32.check_inputs()
        result=dict(status='SCOPED_R23_R32_ADAPTIVE_DISTILLATION_PASS',history=hist,catalog=report,original_view_bytes=19124,original_catalog_files=20,stored_catalog_files=3,restored_catalog_files=len(restored),all_views=18,coarse_only_io=coarse_io,all_views_io=read_io,diamonds=diamonds,distinct_lineages=distinct,revocation_pairs=revocations,native_selection=selected,native_cycles=len(native['receipts']),rollback_faults=faults,all_56_obligations_retained=True,authority=False,full_integration=False,lean_executed=False,scope='finite R23 exact encoding and R32 mode-local readout with R31/v0.78 candidate schedule; not general native F55, full R31 replay or production activation')
        (out/'result.json').write_bytes(raw(result));print(json.dumps(result,indent=2))
if __name__=='__main__':check(Path(sys.argv[1]))
