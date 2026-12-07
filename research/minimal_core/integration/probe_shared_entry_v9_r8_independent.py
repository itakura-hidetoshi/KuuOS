"""Independent entry probe on the exact main runtime plus the fixed R8 adapter.

No candidate writes to real stores. All native writes are in a disposable
fixture. Historical members and roots remain observations, not credentials.
"""
from pathlib import Path
from importlib import import_module
from hashlib import sha256,sha1
import json,sys,tempfile
from runtime.kuuos_minimal_core_reassembly_v9 import ReassemblySession,HistoricalMissing

def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def digest(x):return h(seal(x))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def run(repo,manifest,pin,out):
    repo=Path(repo).resolve(strict=True);raw=Path(manifest).read_bytes();m=json.loads(raw)
    need(h(raw)==pin,'fixed_external_catalog_pin')
    session=ReassemblySession(repo,raw,pin,budget=16384)
    native_module='runtime.kuuos_minimal_core_v0_1'
    need(native_module not in sys.modules and not session.memory_status()['active'],'cold_entry')
    rows={};ids=set()
    for path,mode,i in m['files']:
        want,oid,size=m['objects'][i]
        v=session.member(path)
        identity=digest([pin,path,mode,oid,want])
        need(v.kind=='source_member' and v.name==path and v.authority is False and v.source_identity==identity and v.content_sha256==want and len(v.data)==size and h(v.data)==want and sha1(b'blob '+str(size).encode()+b'\0'+v.data).hexdigest()==oid,'actual_member:'+path)
        need(identity not in ids,'distinct_path_identity')
        ids.add(identity);rows[path]=[want,oid,size,identity]
    need(len(rows)==len(ids)==3464 and not session.memory_status()['active'] and native_module not in sys.modules,'all_members_without_native_or_memory_activation')
    checks=[];denied=[]
    for stage in m['stages']:
        n=stage['stage']
        need(session.stage(n)==stage and stage['integration_status']=='HOLD' and stage['authority'] is False,'stage_metadata')
        paths=set(stage['tracked_paths'])|{x['path'] for x in stage['workflows']}
        if stage['primary_source'] is not None:paths.add(stage['primary_source']['path'])
        observed=[]
        for p in sorted(paths):
            v=session.stage_member(n,p);need(v.source_identity==rows[p][3] and v.authority is False,'stage_member')
            observed.append([p,v.source_identity])
        other=next(p for p in sorted(rows) if p not in paths)
        try:session.stage_member(n,other)
        except HistoricalMissing as ex:need(str(ex)=='NO_DATA:stage_member','stage_refusal')
        else:raise ValueError('cross_stage_accepted')
        denied.append([n,other])
        checks.append(dict(stage=n,members=len(paths),members_sha256=digest(observed),integration_status='HOLD',authority=False))
    need(len(checks)==len(denied)==56 and session.obstructions()==m['remaining_obstructions'],'stage_inventory')
    need(session.stage(24)['primary_source'] is None and session.stage(25)['primary_source'] is None,'missing_originals')
    # Independently expand the original R23 image using the preexisting
    # whole-image decoder rather than the candidate's lazy template cache.
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    base='research/minimal_core/'
    receipt=base+'evidence/r23/independent-ci-47580801634-job-145864556067.json'
    distilled=base+'memoryos/evidence/adaptive-v1/run_receipt.json'
    history=base+'memoryos/evidence/adaptive-v1/history.json'
    inventory=base+'memoryos/data/r23/root-inventory.json'
    r23=json.loads((repo/receipt).read_bytes())['artifact']['member_sha256']
    hp=json.loads((repo/distilled).read_bytes())['files']['history.json']
    b=(repo/history).read_bytes();invbytes=(repo/inventory).read_bytes()
    need(h(invbytes)==r23['root-inventory.json'] and h(b)==hp,'original_memory_pins')
    inv=json.loads(invbytes);image=distill_history.restore(b,hp,r23['memory-image.json'])
    need(h(seal(image)+b'\n')==r23['memory-image.json'],'original_whole_image')
    lineage=digest([rows[k][3] for k in (receipt,distilled,history,inventory)])
    expected={}
    for key,v in sorted(inv.items()):
        data=memory_image.unpack(image,key,v['sha256'])
        need(h(data)==v['sha256'],'original_root_digest')
        expected[key]=dict(sha256=h(data),size=len(data),identity=digest([lineage,key,h(data)]))
    need(len(expected)==25 and len({v['identity'] for v in expected.values()})==25,'root_domain')
    root_runs=[]
    for iteration in range(2):
        observed={}
        for key,want in expected.items():
            v=session.historical_root(key)
            obs=dict(sha256=h(v.data),size=len(v.data),identity=v.source_identity)
            need(v.kind=='historical_root' and v.name==key and v.content_sha256==want['sha256'] and v.authority is False and obs==want,'lazy_original_root:'+key)
            observed[key]=obs
        stats=session.memory_status()['stats']
        need(stats['root_requests']==25 and stats['root_decodes']==25 and stats['peak_resident_bytes']<=16384,'selective_budget')
        root_runs.append(dict(roots_sha256=digest(observed),stats=stats))
        session.retire_memory()
        need(session.memory_status()==dict(active=False,stats=None,authority=False),'dormant_after_retire')
    need(root_runs[0]==root_runs[1] and native_module not in sys.modules,'cold_reactivation_exact')
    from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt
    names=('DecisionOS','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS')
    stems=('decision','plan','act','observe','verify','learn')
    native=[]
    with tempfile.TemporaryDirectory(prefix='r8-independent-original-') as t:
        root=Path(t);build_native_full_cycle_receipt(root)
        for name,stem in zip(names,stems,strict=True):
            Store=getattr(import_module(f'runtime.kuuos_{stem}_os_store_v0_1'),stem.capitalize()+'Store')
            src=Store(root/stem if stem in ('decision','plan','act') else root/'downstream'/stem)
            before=[p.read_bytes() for p in (src.genesis_path,src.ledger_path,src.snapshot_path)]
            rows_native=[json.loads(x) for x in before[1].splitlines()]
            state=src.recover()
            observed=session.observe_native(name,src.root)
            need(observed.state==state and observed.tip.commit_count==len(rows_native) and observed.tip.commit_digest==rows_native[-1][stem+'_store_commit_digest'] and observed.tip.state_digest==state[stem+'_state_digest'],'native_observation')
            need(before==[p.read_bytes() for p in (src.genesis_path,src.ledger_path,src.snapshot_path)],'original_observation_no_mutation')
            native.append(dict(os=name,commits=len(rows_native),files=[h(x) for x in before],state=state[stem+'_state_digest'],commit=rows_native[-1][stem+'_store_commit_digest']))
    need([r['commits'] for r in native]==[9,7,6,6,5,5],'native_counts')
    report=dict(status='SCOPED_R8_INDEPENDENT_ENTRY_PROBE_PASS',member_count=len(rows),all_member_identities_distinct=True,member_observations_sha256=digest([[k,*rows[k]] for k in sorted(rows)]),stage_observations=checks,stage_member_checks=sum(x['members'] for x in checks),stage_cross_scope_refusals=denied,roots=expected,root_runs=root_runs,original_native=native,native_commits=sum(x['commits'] for x in native),authority=False,full_integration=False,execution_permission=False)
    Path(out).write_bytes(seal(report)+b'\n')
if __name__=='__main__':run(*sys.argv[1:])
