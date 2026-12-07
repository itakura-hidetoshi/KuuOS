"""Restart R32 from Git-retained bytes. Reuse original R31/R32 code."""
import json,hashlib,zipfile,sys,shutil,subprocess,tempfile,importlib.util,itertools
from pathlib import Path
from dataclasses import replace
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
SOURCE=ROOT/'research/minimal_core/recovered_local'
sys.path.insert(0,str(ROOT))
def h(b):return hashlib.sha256(b).hexdigest()
def need(ok,m):
    if not ok:raise ValueError(m)
def load(p):return json.loads(p.read_bytes())
def files(p):return {str(x.relative_to(p)):x.read_bytes() for x in sorted(p.rglob('*.json'))}
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def blob(p):
    b=p.read_bytes()
    return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def prepare(work):
    m=load(HERE/'restart_manifest.json')
    need([s['stage'] for s in m['stage_obligations']]==list(range(1,57)) and all(s['allow_omit'] is False for s in m['stage_obligations']),'all_stage_obligations')
    for item in m['input_archives']:
        p=HERE/'inputs'/item['name'];raw=p.read_bytes()
        need(len(raw)==item['bytes'] and h(raw)==item['sha256'],'archive_pin')
        with zipfile.ZipFile(p) as z:need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive_crc')
    p=SOURCE/'r32_local/r32_shared_anchor_r2.py'
    need(h(p.read_bytes())=='056fe3e5906b9a5483f7054e251d2638ad668ecb3ed40e21e11d594eb55d890e','r32_source_pin')
    spec=importlib.util.spec_from_file_location('r32_replay',p);module=importlib.util.module_from_spec(spec);sys.modules[spec.name]=module;spec.loader.exec_module(module)
    for path,pin in module.PINS.items():
        q=HERE/'inputs/r23-fixed-input.zip' if path.endswith('.zip') else SOURCE/path
        need(h(q.read_bytes())==pin,'source_pin:'+path)
        dst=work/path;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(q,dst)
    dst=work/'r32_local/r32_shared_anchor_r2.py';dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(p,dst)
    module.BASE=work;module.check_inputs()
    return m,module,dst
def support_audit(r32,e):
    audit={};selected={}
    for mode,domain in e.r1.MODES.items():
        candidates=[]
        for n in range(len(domain)+1):
            for active in itertools.combinations(domain,n):
                table,witness=e.r1.table_for(e.rows,active,mode)
                if table is None:
                    candidates.append(dict(active=list(active),status='REJECTED',witness=witness));continue
                keys=[];ids={};indices=[]
                for row in e.rows.values():
                    key=tuple(row[s] for s in active)
                    if key not in ids:ids[key]=len(keys);keys.append(key)
                    indices.append(ids[key])
                payload=dict(active=list(active),labels=list(e.rows),keys=keys,indices=indices,decoder=[table[k] for k in keys])
                need(all(tuple(table[keys[i]])==tuple(row[s] for s in domain) for i,row in zip(indices,e.rows.values(),strict=True)),'decoder_exact')
                candidates.append(dict(active=list(active),status='EXACT',bytes=len(seal(payload))+1,classes=len(keys),payload=payload))
        accepted=[v for v in candidates if v['status']=='EXACT'];need(bool(accepted),'no_exact_support')
        selected[mode]=min(accepted,key=lambda v:(v['bytes'],len(v['active']),v['active']))['active'];audit[mode]=candidates
    need(e.r1.table_for(e.rows,tuple(selected['coarse']),'exact')[0] is None,'coarse_promoted_to_exact')
    need(selected['exact']==['word'],'exact_word_lost')
    need(e.exact['pair/0/0']!=e.exact['commutator_cube'],'obstruction_lost')
    return dict(schema='R31_GATE_R32_SUPPORT_DISTILLATION_V1',selected=selected,audit=audit,authority=False,scope='finite 93 rows; original R31 table gate; not full R31 replay')
def native_self_organization(r32,e):
    from runtime import kuuos_self_organization_cycle_v0_78 as so
    from runtime import kuuos_self_organization_types_v0_78 as st
    from runtime import kuuos_self_organization_supervisor_v0_78 as sup
    for module,pin in [(so,'143209ae860586c251a05681093d23886ae9a005'),(st,'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678'),(sup,'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b')]:
        need(blob(Path(module.__file__))==pin,'native_selforg_blob')
    from collections import Counter
    names={'SENSORS','COARSE','MODES','PROTECTED','support','initial','context','POLICY','cycle','run_stage'}
    ns=dict(st=st,so=so,sup=sup,H=h,canon=seal,need=need,replace=replace,Counter=Counter)
    r=r32.extract('r31_local/r31_self_organizing_memory.py',names,ns)
    e.protected=dict(archive_retained=1.,binding_count=0.,obstruction_count=float(sum(len(x['mismatches']) for x in e.obs['tamper'])),original_word_count=float(len(e.r1.partition(e.rows,('word',)))),provenance_nodes=float(len(e.graph)),authority_granted=0.)
    e.cost={s:len(seal([v[s] for v in e.rows.values()])) for s in r.SENSORS}
    e.stable=r32.check_inputs
    def gate(state,mode):
        need(all(state.values[k]==v for k,v in e.protected.items()),'protected_value')
        tab,w=e.r1.table_for(e.rows,r.support(state),mode)
        return dict(ok=False,witness=w) if tab is None else dict(ok=True,readout_count=len(e.rows),classes=len(tab),support=list(r.support(state)),mode=mode)
    e.gate=gate
    targets={}
    for mode,domain in r.MODES.items():
        feasible=[a for n in range(len(domain)+1) for a in itertools.combinations(domain,n) if e.r1.table_for(e.rows,a,mode)[0] is not None]
        targets[mode]=min(feasible,key=lambda a:(sum(e.cost[s] for s in a),len(a),a))
    state=r.initial(r.COARSE,e.protected);receipts=[];stages=[]
    for name,mode in [('coarse','coarse'),('activate_exact','exact'),('return_coarse','coarse'),('reactivate_exact','exact')]:
        state,rs=r.run_stage(e,state,mode,targets[mode],name)
        need(r.support(state)==targets[mode] and rs[-1]['status']=='NO_CHANGE','native_convergence:'+name)
        receipts+=rs;stages.append(dict(name=name,mode=mode,support=list(r.support(state)),cycles=len(rs),final=state.digest))
    mixed=r.initial((*targets['coarse'],'word'),e.protected)
    back,rb=r.cycle(e,mixed,'coarse',targets['coarse'],'changed_context',reobserve_mode='exact')
    need(rb['status']=='ROLLED_BACK' and back.digest==mixed.digest and rb['source_restored'],'native_context_rollback')
    return dict(schema='NATIVE_V078_SCOPED_R32_SELF_ORGANIZATION',targets=targets,stages=stages,receipts=receipts,rollback=rb,protected=e.protected,authority=False,scope='R32 93 sections and 99-node graph; no R29 920 bindings claimed; no full original R31 run')
def replay(out):
    out.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory() as tmp:
        m,r32,script=prepare(Path(tmp))
        for name,flags in [('normal',[]),('optimized',['-O'])]:
            target=out/name
            subprocess.run([sys.executable,*flags,str(script),str(target)],check=True)
            subprocess.run([sys.executable,*flags,str(HERE/'distill_grid.py'),str(target/'views'),str(out/(name+'_distilled'))],check=True)
        a=files(out/'normal');b=files(out/'optimized')
        expected={x['path']:x['sha256'] for x in m['r32']['files']}
        need(a==b and {k:h(v) for k,v in a.items()}==expected and len(a)==21,'r32_exact_inventory')
        x=files(out/'normal_distilled');y=files(out/'optimized_distilled');z=files(HERE/'distilled')
        need(x==y==z,'distillation_exact_inventory')
        e=r32.build()
        support=support_audit(r32,e)
        (out/'support_audit.json').write_bytes(seal(support)+b'\n')
        native=native_self_organization(r32,e)
        (out/'native_self_organization.json').write_bytes(seal(native)+b'\n')
        r32.check_inputs()
        result=dict(status='SCOPED_EXACT_R32_RESTART_PASS',r32_files=21,distilled_files=20,normal_optimized_equal=True,distillation_sha256=h(x['catalog.json']),r32_result_sha256=h(a['r32_result.json']),all_stage_obligations_retained=56,native_self_organization_stages=len(native['stages']),native_self_organization_receipts=len(native['receipts']),full_integration=False,authority=False,lean_executed=False,scope='R32 fixed fixture, original R31 finite gate, native v0.78 scoped self organization, reversible catalog')
        (out/'receipt.json').write_bytes(seal(result)+b'\n');print(json.dumps(result,indent=2))
if __name__=='__main__':replay(Path(sys.argv[1]))
