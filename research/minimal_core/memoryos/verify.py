"""Regression against immutable R23/R32 inputs, no ZIP read in this path."""
import json,sys,tempfile,shutil
from pathlib import Path
from .inputs import HERE,CORE,DATA,read_members,expected,need,h,seal,blob
from . import r32,distill_grid,self_organization
from research.minimal_core.r23 import memory_image

PREV=CORE/'recovery_capsules/20261207_restart_v1'
SOURCE_PIN='056fe3e5906b9a5483f7054e251d2638ad668ecb3ed40e21e11d594eb55d890e'
INVENTORY_BLOB='4dc49808cccd1003e7abf773203283081aa75c15'

def files(p):return {str(x.relative_to(p)):x.read_bytes() for x in sorted(p.rglob('*.json'))}
def negative_inputs():
    faults=[]
    def refuse(name,fn,reason):
        try:fn()
        except ValueError as exc:need(reason in str(exc),'wrong_rejection:'+name);faults.append(name)
        else:raise ValueError('accepted_fault:'+name)
    with tempfile.TemporaryDirectory() as tmp:
        q=Path(tmp)/'data';shutil.copytree(DATA,q)
        p=q/'provenance-image.json';b=p.read_bytes();p.unlink()
        refuse('missing_member',lambda:read_members(q),'NO_DATA')
        p.write_bytes(b+b' ');refuse('changed_member',lambda:read_members(q),'member_hash')
        p.write_bytes(b);x=q/'extra.json';x.write_text('{}')
        refuse('extra_member',lambda:read_members(q),'unexpected_member');x.unlink()
        p.unlink();p.symlink_to(DATA/'provenance-image.json')
        refuse('symlink_member',lambda:read_members(q),'unsafe_member')
    return faults

def verify(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    mpath=PREV/'restart_manifest.json';need(blob(mpath)==INVENTORY_BLOB,'inventory_pin');m=json.loads(mpath.read_bytes())
    need([s['stage'] for s in m['stage_obligations']]==list(range(1,57)) and all(s['allow_omit'] is False for s in m['stage_obligations']),'stage_obligations')
    need(blob(Path(memory_image.__file__))=='558ea0c5707d87ec90b36b8e6944f6f909f1cfce','R23_codec_pin')
    members=read_members();image=json.loads(members['memory-image.json']);inv=json.loads(members['root-inventory.json'])
    need(len(inv)==25 and set(inv)==set(image['roots']),'R23_root_inventory')
    restored={k:h(memory_image.unpack(image,k,v['sha256'])) for k,v in inv.items()}
    need(restored=={k:v['sha256'] for k,v in inv.items()},'R23_root_roundtrip')
    before={k:h(v) for k,v in members.items()}
    r32.run(out/'r32');got=files(out/'r32')
    want={x['path']:x['sha256'] for x in m['r32']['files']}
    need(set(got)==set(want) and len(got)==21,'R32_output_members')
    # All 20 catalog files must be identical. The report has a new source
    # hash; only that identity field may differ from the original R32 report.
    report=json.loads(got['r32_result.json'])
    need(report['source_sha256']==h(Path(r32.__file__).read_bytes()),'new_source_identity')
    prior=dict(report,source_sha256=SOURCE_PIN)
    need(h(seal(prior)+b'\n')==want['r32_result.json'],'R32_report_semantics')
    need(all(h(got[k])==want[k] for k in want if k!='r32_result.json'),'R32_catalog_exact')
    b,d=distill_grid.distill(out/'r32'/'views')
    need(b==(PREV/'distilled/catalog.json').read_bytes() and seal(d)+b'\n'==(PREV/'distilled/report.json').read_bytes(),'distill_regression')
    e=r32.build();sa=self_organization.support_audit(r32,e);native=self_organization.native_self_organization(r32,e)
    for name,data in [('support_audit.json',sa),('native_self_organization.json',native)]:
        raw=seal(data)+b'\n'
        need(raw==(PREV/'evidence/r32'/name).read_bytes(),'selforg_regression:'+name)
        (out/name).write_bytes(raw)
    faults=negative_inputs();need({k:h(v) for k,v in read_members().items()}==before,'source_mutation')
    (out/'catalog.json').write_bytes(b)
    (out/'distill_report.json').write_bytes(seal(d)+b'\n')
    result=dict(status='PASS_DIRECTORY_NATIVE_SCOPED_R23_R32',input_members=len(before),input_pins=before,restored_r23_roots=restored,r32_catalog_exact=20,r32_report_except_source_identity=True,r32_source_sha256=report['source_sha256'],distillation_bytes=len(b),distillation_sha256=h(b),native_receipts=len(native['receipts']),native_stages=native['stages'],rollback=native['rollback']['status'],directory_faults=faults,obligations=56,full_integration=False,authority=False,lean_executed=False)
    (out/'verification.json').write_bytes(seal(result)+b'\n')
    print(json.dumps({k:v for k,v in result.items() if k not in ('input_pins','restored_r23_roots','native_stages')},indent=2))

if __name__=='__main__':verify(Path(sys.argv[1]))
