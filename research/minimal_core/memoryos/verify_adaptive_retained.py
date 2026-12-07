"""Independent cold restore from the persisted ordinary adaptive v1 files."""
import sys,json
from pathlib import Path
from itertools import product
from .inputs import HERE,CORE,DATA,expected,blob,h,seal,need
from . import compact_catalog as compact,distill_history,r32,verify
from research.minimal_core.r23 import memory_image as mi
from dataclasses import replace
STORE=HERE/'evidence/adaptive-v1'
RECEIPT_BLOB='f6a8c80d002eeb70ae80277b01ad44a8a8cab334'
def raw(x):return seal(x)+b'\n'
def load(p):return json.loads(p.read_bytes())
def receipt():
    p=STORE/'run_receipt.json';need(blob(p)==RECEIPT_BLOB,'prior_receipt_pin');r=load(p)
    need(r['tested_head']=='1c9a882959006668bf555e0dc6a45041b3f092e2' and r['normal_optimized_equal'] is True,'prior_head')
    got={str(x.relative_to(STORE)):h(x.read_bytes()) for x in STORE.rglob('*') if x.is_file() and x!=p}
    need(got==r['files'] and len(got)==5,'retained_data_pin')
    return r
def history():
    r=receipt();pins=expected()
    need(not (DATA/'memory-image.json').exists(),'legacy_image_present')
    inv=(DATA/'root-inventory.json').read_bytes();need(h(inv)==pins['root-inventory.json'],'root_inventory_pin');roots=json.loads(inv)
    b=(STORE/'history.json').read_bytes();image=distill_history.restore(b,r['files']['history.json'],pins['memory-image.json'])
    decoded={k:h(mi.unpack(image,k,v['sha256'])) for k,v in roots.items()}
    need(len(decoded)==25 and decoded=={k:v['sha256'] for k,v in roots.items()},'root_exact')
    return dict(image=h(raw(image)),roots=decoded,objects=len(image['objects']),original_absent=True)
def catalog():
    r=receipt();m=verify.PREV/'restart_manifest.json';need(blob(m)==verify.INVENTORY_BLOB,'inventory_pin')
    pins={v['path'][len('views/'):]:v['sha256'] for v in load(m)['r32']['files'] if v['path'].startswith('views/')}
    e=r32.build();model=compact.Model(e,STORE/'catalog',r['files']['catalog/index.json'],pins)
    need(not model.io.get('exact.json_reads') and not model.io.get('coarse.json_reads'),'cold_index_only')
    for i in range(9):
        view=model.catalog[i,'coarse']
        need(model.read(view)=={k:tuple(v[s] for s in e.r1.MODES['coarse']) for k,v in e.rows.items()},'coarse_read')
    need(not model.io.get('exact.json_reads'),'coarse_read_exact')
    for i in range(9):need(model.read(model.catalog[i,'exact'])==e.exact,'exact_read')
    reconstructed={}
    for p in pins:
        folder,name=p.split('/');reconstructed[p]=h(raw(model.fetch(folder,name[:-5])))
    need(reconstructed==pins and len(pins)==20,'catalog_exact')
    need(e.exact['commutator_cube']!=e.exact['pair/0/0'] and all(e.rows['commutator_cube'][s]==e.rows['pair/0/0'][s] for s in e.r1.COARSE),'noncommutative_witness')
    old=load(STORE/'result.json');s=r32.State('r18-independent:0',model.catalog[0,'coarse'],0,r32.digest(['r32','r18-independent:0']))
    for rec in old['native_selection']:
        need(r32.digest(r32.asdict(s))==rec['source'],'selection_source')
        target=model.catalog[rec['root'],rec['mode']]
        p=model.proposal(s,target,rec['mode'],())
        s,status=model.commit(s,p,rec['mode'],())
        need(status in ('ADOPTED_LOCAL_VIEW','NO_CHANGE') and r32.digest(r32.asdict(s))==rec['result'] and s.lineage==rec['lineage'],'selection_result')
    for n,r in product(e.graph,repeat=2):
        try:model.guard(n,(r,));blocked=False
        except r32.Held:blocked=True
        need(blocked==(n in model.fwd[r]),'revocation')
    receipt();r32.check_inputs()
    return dict(reconstructed=reconstructed,views=18,revocations=len(e.graph)**2,selection_final=r32.digest(r32.asdict(s)),selection_steps=4,source_files_written=False)
if __name__=='__main__':
    f=history if sys.argv[1]=='history' else catalog
    Path(sys.argv[2]).write_bytes(raw(f()))
