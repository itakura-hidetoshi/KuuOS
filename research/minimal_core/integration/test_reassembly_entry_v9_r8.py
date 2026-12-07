"""Run the shared entry against fixed main's actual six native stores."""
from pathlib import Path
from importlib import import_module
import json,sys,tempfile
from runtime.kuuos_minimal_core_reassembly_v9 import ReassemblySession,HistoricalMissing,HistoricalConflict,seal,h,blob
from runtime.kuuos_minimal_core_v0_1 import observe_native,commit_native,CheckedTransitionError
from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt

NAMES=('DecisionOS','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS')
STEMS=('decision','plan','act','observe','verify','learn')
def need(v,msg):
    if not v:raise ValueError(msg)
def files(s):return tuple(p.read_bytes() for p in (s.genesis_path,s.ledger_path,s.snapshot_path))
def run(repo,manifest,pin,out):
    raw=Path(manifest).read_bytes();session=ReassemblySession(repo,raw,pin,budget=16384)
    need(session.memory_status()==dict(active=False,stats=None,authority=False),'cold_memory')
    faults=[]
    def refuse(name,fn,typ,why):
        try:fn()
        except typ as ex:need(why in str(ex),'wrong_refusal:'+name+':'+str(ex));faults.append(name)
        else:raise ValueError('accepted:'+name)
    refuse('missing_catalog_pin',lambda:ReassemblySession(repo,raw,None),HistoricalMissing,'retained_catalog_pin')
    refuse('changed_catalog',lambda:ReassemblySession(repo,raw+b' ',pin),HistoricalConflict,'catalog_pin')
    refuse('unknown_stage',lambda:session.stage(57),HistoricalConflict,'stage_range')
    refuse('boolean_stage',lambda:session.stage(True),HistoricalConflict,'stage_range')
    refuse('unknown_member',lambda:session.member('../runtime'),HistoricalMissing,'unindexed_member')
    refuse('cross_stage',lambda:session.stage_member(24,'runtime/kuuos_minimal_core_v0_1.py'),HistoricalMissing,'stage_member')
    need(session.stage(24)['primary_source'] is None and session.stage(25)['primary_source'] is None,'missing_originals_not_fabricated')
    stages=[session.stage(i) for i in range(1,57)];obstructions=session.obstructions()
    need(len(stages)==56 and len(obstructions)==11,'full_obligations')
    stages[0]['integration_status']='FORGED';need(session.stage(1)['integration_status']=='HOLD','stage_alias_not_mutable')
    original=session.member(session.stage(1)['primary_source']['path'])
    first=session.historical_root('r18-independent/basis')
    single=session.memory_status()['stats']
    need(single['root_requests']==1 and single['root_decodes']==1 and single.get('object_decodes',0)<93,'selective_first_root')
    other=session.historical_root('r18-initial/basis')
    need(first.data==other.data and first.source_identity!=other.source_identity,'equal_content_distinct_lineage')
    inv=json.loads(session.member('research/minimal_core/memoryos/data/r23/root-inventory.json').data)
    recovered={k:session.historical_root(k).content_sha256 for k in sorted(inv)}
    need(recovered=={k:v['sha256'] for k,v in inv.items()} and len(recovered)==25,'all_25_roots')
    refuse('synthetic_not_root',lambda:session.historical_root('r32-binding/'+('0'*64)),HistoricalMissing,'historical_root')
    resident=session.memory_status()['stats'];need(resident['peak_resident_bytes']<=16384,'bounded_payload')
    session.retire_memory();need(session.memory_status()['active'] is False,'retired')
    revived=session.historical_root(first.name);need(revived==first,'exact_reactivation')
    session.retire_memory()
    native=[]
    with tempfile.TemporaryDirectory(prefix='r8-native-fixture-') as t:
        t=Path(t);base=t/'native';build_native_full_cycle_receipt(base)
        for name,stem in zip(NAMES,STEMS,strict=True):
            Store=getattr(import_module(f'runtime.kuuos_{stem}_os_store_v0_1'),stem.capitalize()+'Store')
            src=Store(base/stem if stem in ('decision','plan','act') else base/'downstream'/stem)
            dst=Store(t/('shared-'+stem));dst.initialize(json.loads(src.genesis_path.read_bytes()))
            obs=session.observe_native(name,dst.root);need(obs==observe_native(name,dst.root),'original_observe')
            rows=[json.loads(x) for x in src.ledger_path.read_bytes().splitlines()]
            before=files(dst)
            for label,evidence in [('missing',None),('history',first),('source',original)]:
                refuse(name+'_'+label+'_tip',lambda evidence=evidence:session.commit_native(name,dst.root,rows[0]['event'],expected_tip=evidence),CheckedTransitionError,'retained_tip')
            need(files(dst)==before,'historical_nonpromotion')
            initial=obs.tip
            for row in rows:
                result=session.commit_native(name,dst.root,row['event'],expected_tip=obs.tip)
                need(result.result['status']=='APPLIED' and result.tip.commit_digest==row[stem+'_store_commit_digest'],'native_commit_exact')
                obs=session.observe_native(name,dst.root)
                need(obs.tip==result.tip,'native_reobserve')
            need(files(dst)==files(src) and dst.recover()==src.recover(),'all_native_bytes_exact')
            before=files(dst)
            refuse(name+'_stale_tip',lambda:session.commit_native(name,dst.root,rows[0]['event'],expected_tip=initial),CheckedTransitionError,'retained_tip_mismatch')
            replay=session.commit_native(name,dst.root,rows[0]['event'],expected_tip=obs.tip)
            refused=session.commit_native(name,dst.root,{},expected_tip=obs.tip)
            need(replay.result['status']=='REPLAYED' and refused.result['status']=='REJECTED' and replay.tip==refused.tip==obs.tip and files(dst)==before,'original_nonmutation')
            native.append(dict(os=name,commits=len(rows),files=[h(x) for x in files(dst)],state=obs.tip.state_digest,commit=obs.tip.commit_digest))
    need([x['commits'] for x in native]==[9,7,6,6,5,5],'six_native_counts')
    # Missing selected alias remains NO_DATA even with equal bytes elsewhere.
    m=json.loads(raw);p0,p1=next((a[0],b[0]) for a in m['files'] for b in m['files'] if a[0]!=b[0] and a[2]==b[2])
    a,b=session.member(p0),session.member(p1)
    need(a.data==b.data and a.source_identity!=b.source_identity,'same_content_distinct_paths')
    with tempfile.TemporaryDirectory(prefix='r8-alias-fixture-') as t:
        t=Path(t)
        q=t/p1;q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(b.data)
        local=ReassemblySession(t,raw,pin)
        need(local.member(p1)==b,'existing_alias')
        refuse('missing_distinct_alias',lambda:local.member(p0),HistoricalMissing,'NO_DATA:member')
        q=t/p0;q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(a.data+b'!')
        refuse('corrupt_distinct_alias',lambda:local.member(p0),HistoricalConflict,'member_pin')
        q.unlink();q.symlink_to(t/p1)
        refuse('symlink_alias',lambda:local.member(p0),HistoricalConflict,'unsafe_member')
    result=dict(status='SCOPED_R8_NATIVE_AND_MEMORY_ENTRY_PASS',native=native,commits=sum(x['commits'] for x in native),roots=recovered,selective_single_root=single,history_before_retirement=resident,exact_reactivation=True,stage_obligations=56,original_obstructions=11,refusals=faults,authority=False,full_integration=False,execution_permission=False)
    Path(out).write_bytes(seal(result)+b'\n')
if __name__=='__main__':run(*sys.argv[1:])
