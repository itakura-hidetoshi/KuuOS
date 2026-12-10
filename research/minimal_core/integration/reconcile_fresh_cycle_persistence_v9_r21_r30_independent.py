"""R30 independent pinned journal reconstruction and process-death matrix.
The R29 independently certified events are the source, not R30 output.
Real public repair is interrupted after a partial durable append; cold
repair/reopen use distinct processes. No historical recursive worker replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch
from hashlib import sha256,sha1
import json,os,signal,shutil,subprocess,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_INDEPENDENT_PASS'
R29='1c0e879e2d94d574e2e718a076e81748c7f6e743e6e622b2da66f642a97aec2d'
R30='11e812c62bfb505ce7e07def9795f66196e68191a824a8f844f7944ac8468c75'
AUDIT='cf95529bae626415a1b946d8835fb90549963cb2ae28887d14ef39b1785d3ec3'
SCHEMA='r21-r30-fresh-cycle-persistence-v1'
CYCLE='r21-r29-fresh-non-effect-cycle-v1'
ORDER=('genesis.json','events.jsonl','state.json')
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)

def need(v,why):
    if not v:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pin(x):return h(raw(x))
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def flags(x):return all(x.get(k) is False for k in FLAGS)
def setup(repo):
    c=repo/'research/minimal_core';sys.path.append(str(repo))
    for n in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/n))
    return c
def paths(repo):
    e=repo/'research/minimal_core/evidence/integration'
    return (e/'reassembly-v9-r21-fresh-cycle-r29-independent',
            e/'reassembly-v9-r21-fresh-cycle-persistence-r30')
def fixed(d,sp,bp,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(h(b)==sp and blob(b)==bp and r['status']==status and len(f)==count and f==r['files'],
         'r30i_fixed:'+d.name)
    return b,r
def parent_bytes(repo):
    d,_=paths(repo)
    return (d/'receipt.json').read_bytes(),(d/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()

def expected(row):
    """Independent chain and serialization; never call R29.fold or R30.validate."""
    g=row['genesis'];p=g['source_plan_pin'];ev=row['events']
    need(g['route']=='OBSERVATION_PLAN' and g['source_candidate_cycle']==4 and
         g['native_cycle_index']==2 and g['R28_receipt_pin']=='d9b71372268e23fc05b4c915003863647aafd2d438f2119ee8b63366e2bb67af'
         and len(ev)==5 and row['native_promotion']=='HOLD' and flags(row) and flags(g),'r30i_genesis')
    s=dict(schema=CYCLE,genesis_pin=pin(g),route='OBSERVATION_PLAN',cycle_index=4,
        phase='plan',event_count=0,last_event_pin=None,artifacts={},active_learning_pin=None,**FLAGS)
    phases=('observe','verify','learn','replan','plan')
    for i,(e,phase) in enumerate(zip(ev,phases,strict=True),1):
        payload=e['payload']
        rebuilt=dict(schema=CYCLE,route='OBSERVATION_PLAN',source_state_pin=pin(s),
            previous=s['last_event_pin'],cycle_index=4,from_phase=s['phase'],to_phase=phase,payload=payload,**FLAGS)
        rebuilt['event_pin']=pin(rebuilt)
        need(e==rebuilt,'r30i_event:'+p+':'+str(i))
        s=dict(s,phase=phase,event_count=i,last_event_pin=rebuilt['event_pin'],
            cycle_index=5 if i==5 else 4,artifacts=dict(s['artifacts'],**{phase:pin(payload)}))
    need(s==row['state'] and s['active_learning_pin'] is None,'r30i_terminal')
    samples=ev[0]['payload']['samples'];v=ev[1]['payload'];l=ev[2]['payload']['learning'];b=ev[2]['payload']['belief']
    rp=ev[3]['payload'];plan=ev[4]['payload']
    checks=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence']
    need(len(samples)==5 and len(b['events'])==3 and b['snapshot']['revision']==13 and
         v['observations_pin']==pin(samples) and v['prefix_counterevidence']==pin(samples[0]) and
         v['divergent_same_length_counterevidence']==pin(samples[3]) and
         samples[0]['accepted'] is False and samples[3]['accepted'] is False and
         l['source_verification_pin']==pin(v) and l['source_belief_pin']==pin(b) and
         l['previous_learning_pin']==g['learning_source_pin'] and l['required_checks']==checks and
         l['active_from_cycle']==5 and l['future_only'] is True and l['active_now'] is False and
         rp['source_learning_pin']==pin(l) and plan['source_replan_pin']==pin(rp) and
         plan['requested_research_cycle']==5 and plan['requires_fresh_qualification'] is True and
         plan['active_learning_pin'] is None and plan['active_now'] is False and
         plan['steps']==[dict(step='reobserve',effectful=False,checks=checks),
                         dict(step='verify',effectful=False,depends_on=['reobserve'])] and
         all(flags(x) for x in (v,l,b,rp,plan)),'r30i_learning')
    ledger=b''.join(raw(x) for x in ev)
    marker=dict(schema=SCHEMA,receipt_pin=R29,audit_pin=AUDIT,source_plan_pin=p,
         R29_genesis=g,scope_pin=g['scope_pin'],R29_product_pin=pin(row),ledger_sha256=h(ledger),
         ledger_bytes=len(ledger),state_pin=pin(s),plan_pin=pin(plan),learning_pin=pin(l),
         native_cycle_index=2,research_cycle_index=5,historical_only=True,active_now=False,**FLAGS)
    return dict(zip(ORDER,(raw(marker),ledger,raw(s)),strict=True))

def read_surfaces(root):
    return {n:(root/n).read_bytes() if (root/n).is_file() else None for n in ORDER}
def surface_pins(data):return {k:h(b) if b is not None else None for k,b in data.items()}
def child(repo,root,p,action):
    setup(repo)
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as m
    rb,ab=parent_bytes(repo);st=m.Store(root,m.load(rb,ab,p))
    if action in ORDER:
        append=m.r26._append
        def interrupted(target,name,old,extra):
            if name!=action:return append(target,name,old,extra)
            need(old is None and len(extra)>3,'r30i_cut_domain')
            append(target,name,old,extra[:len(extra)//3])
            os.kill(os.getpid(),signal.SIGKILL)
            raise ValueError('r30i_writer_survived')
        with patch.object(m.r26,'_append',side_effect=interrupted):
            st.recover(repair=True)
        raise ValueError('r30i_write_fault_not_reached')
    need(action in ('repair','recover'),'r30i_child_action')
    print(raw(st.recover(repair=action=='repair')).decode().rstrip('\n'),flush=True)

def run(repo,out):
    c=setup(repo)
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as m
    need(m.FLAGS==FLAGS,'r30i_flags')
    d,s=paths(repo)
    rb,pr=fixed(d,R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    sb,sr=fixed(s,R30,'9803af65583058b1cdf5a0cc121c864e9e3426d9',
        'SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_SANDBOX_PASS',44)
    need(pr['independent_runner_certified'] is True and pr['run_id']=='48508807213' and
         sr['run_id']=='48510567882' and sr['tested_head']=='679d4c7af0004dce27ef8b8dc3846890bac6e9de' and
         sr['R29_independent_receipt_sha256']==R29 and sr['independent_runner_certified'] is False and
         sr['normal_optimized_exact'] is True and sr['cycle5_execution_eligibility']=='HOLD' and
         sr['native_promotion']=='HOLD' and flags(sr),'r30i_receipt_relation')
    ab=(d/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    need(h(ab)==AUDIT and ab==(d/'r21-r29-independent-optimized/independent-fresh-cycles.json').read_bytes(),
         'r30i_parent_audit')
    data=json.loads(ab);need(raw(data)==ab and len(data)==3,'r30i_domain')
    rows={x['genesis']['source_plan_pin']:x for x in data}
    expected_by={p:expected(x) for p,x in rows.items()}
    need(len(rows)==3,'r30i_distinct')
    out.mkdir(parents=True,exist_ok=False);journals=out/'journals';journals.mkdir()
    rt=Path(m.__file__).resolve().parents[1];script=Path(__file__).resolve()
    recovery=[];qualification=[];faults=[];saved={}
    def cold(p,root,action):
        return subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',
            'import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.argv=sys.argv[2:];runpy.run_path(sys.argv[0],run_name="__main__")',
            str(rt),str(script),'--child',str(repo),str(root),p,action],capture_output=True,timeout=90,check=False)
    def response(proc,why):
        need(proc.returncode==0,why+':'+proc.stderr.decode());return json.loads(proc.stdout)
    def record(p,case,reason):
        faults.append(dict(plan_pin=p,case=case,reason=reason,**FLAGS))
    def deny(p,case,fn,why,roots=()):
        before=[inventory(r) for r in roots]
        try:fn()
        except ValueError as exc:
            reason=str(exc);need(why in reason,'r30i_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r30i_fail_open:'+case)
        need(before==[inventory(r) for r in roots],'r30i_denial_mutation:'+case)
        record(p,case,reason)
    for p,row in rows.items():
        cert=m.load(rb,ab,p);full=expected_by[p]
        for stage in ORDER:
            with TemporaryDirectory(prefix='r30i-recovery-') as td:
                root=Path(td)/'journal';st=m.Store(root,cert);st.initialize()
                killed=cold(p,root,stage)
                need(killed.returncode==-signal.SIGKILL,'r30i_writer_not_killed:'+killed.stderr.decode())
                before=read_surfaces(root);i=ORDER.index(stage)
                want={k:full[k] if j<i else full[k][:len(full[k])//3] if j==i else None
                      for j,k in enumerate(ORDER)}
                need(before==want,'r30i_exact_torn_prefix:'+stage)
                old_inode={k:(root/k).stat().st_ino for k,b in before.items() if b is not None}
                old_lock=(root/'journal.lock').stat().st_ino
                rejected=cold(p,root,'recover')
                need(rejected.returncode!=0 and b'r30_incomplete_endpoint' in rejected.stderr and
                     read_surfaces(root)==before,'r30i_cold_refusal')
                record(p,'cold_incomplete:'+stage,'r30_incomplete_endpoint')
                repaired=response(cold(p,root,'repair'),'r30i_cold_repair')
                reopened=response(cold(p,root,'recover'),'r30i_cold_reopen')
                again=response(cold(p,root,'repair'),'r30i_idempotent_repair')
                expected_receipt=dict(schema=SCHEMA,status='APPENDED',source_plan_pin=p,
                    surface_pins=surface_pins(full),appended_bytes={k:len(full[k])-len(before[k] or b'') for k in ORDER},
                    terminal_pin=pin(row['state']),research_cycle_index=5,research_event_count=5,native_cycle_index=2,
                    exact_endpoint=True,retained_prefix=True,historical_only=True,current_eligibility='HOLD',
                    native_promotion='HOLD',active_now=False,**FLAGS)
                expected_reopen=dict(expected_receipt,status='RECOVERED',appended_bytes={k:0 for k in ORDER})
                need(repaired==expected_receipt and reopened==again==expected_reopen and
                     read_surfaces(root)==full and all((root/k).stat().st_ino==v for k,v in old_inode.items()) and
                     (root/'journal.lock').stat().st_ino==old_lock and (root/'journal.lock').read_bytes()==b'',
                     'r30i_cold_exact')
                recovery.append(dict(plan_pin=p,torn_surface=stage,real_repair_interrupted=True,
                    cut_bytes=len(want[stage]),prefix_pins=surface_pins(before),repair=repaired,reopen=reopened,
                    idempotent_repair=again,existing_inodes_preserved=True,**FLAGS))
                if stage=='state.json':shutil.copytree(root,journals/p)
        root=journals/p
        for mode in ('normal','optimized'):
            target=s/('r21-r30-'+mode)/'journals'/p
            need(read_surfaces(target)==full and (target/'journal.lock').read_bytes()==b'','r30i_sandbox_comparison')
        need(read_surfaces(root)==full,'r30i_persisted')
        with TemporaryDirectory(prefix='r30i-static-') as td:
            for case,why in [('same_length_genesis','r30_nonprefix:genesis.json'),
                 ('oversized_ledger','r26_file_identity:events.jsonl'),
                 ('missing_predecessor','r30_surface_order:events.jsonl'),
                 ('nonempty_lock','r30_lock_identity')]:
                target=Path(td)/case;shutil.copytree(root,target)
                if case=='same_length_genesis':
                    b=full['genesis.json'];(target/'genesis.json').write_bytes(bytes([b[0]^1])+b[1:])
                elif case=='oversized_ledger':(target/'events.jsonl').write_bytes(full['events.jsonl']+b' ')
                elif case=='missing_predecessor':(target/'genesis.json').unlink()
                else:(target/'journal.lock').write_bytes(b'x')
                deny(p,case,lambda:m.Store(target,cert).recover(repair=True),why,(target,root))
    def hook(r27,a27,p,source_store,boundary,bridge,live,old_ticket,directory,q,z):
        row=rows[p];g=row['genesis'];full=expected_by[p]
        need(pin(z)==g['R28_observation_pin'] and z['scope_pin']==g['scope_pin'] and
             z['candidate_terminal_pin']==g['source_candidate_terminal_pin'],'r30i_live_parent')
        st=m.Store(journals/p,m.load(rb,ab,p));args=(st,r27,a27,source_store,boundary,bridge,live,directory,q)
        roots=(st.root,source_store.root,Path(directory));baseline=[inventory(r) for r in roots]
        expected_live=dict(schema=SCHEMA,source_plan_pin=p,source_observation_pin=pin(z),
            journal_terminal_pin=pin(row['state']),next_plan_pin=pin(row['events'][4]['payload']),
            source_scope_pin=g['scope_pin'],research_cycle_index=5,native_cycle_index=2,
            fresh_source_boundary=True,source_cycle_qualification=4,cycle5_plan_source_requalified=True,
            current_source_eligibility='OBSERVED_RESEARCH_ONLY',cycle5_execution_eligibility='HOLD',
            observation_not_capability=True,requires_fresh_qualification_at_use=True,
            native_promotion='HOLD',native_cycle5_activated=False,active_now=False,**FLAGS)
        issued=[];original=m.r21.Boundary.issue
        def track(self,b,l,cycle):
            ticket=original(self,b,l,cycle);issued.append((self,cycle,ticket));return ticket
        with patch.object(m.r21.Boundary,'issue',new=track):
            actual=m.qualify(*args)
        need(actual==expected_live and [inventory(r) for r in roots]==baseline and len(issued)==1 and
             issued[0][0] is not boundary and issued[0][0]._cert is boundary._cert and issued[0][1]==4,
             'r30i_live_reference')
        # Tickets remain local to a Boundary incarnation; the returned observation is no ticket.
        deny(p,'new_ticket_old_boundary',lambda:boundary.read_retained(bridge,live,4,issued[0][2],directory,q),
             'r21_stale_or_wrong_live_ticket',roots)
        deny(p,'returned_observation_as_ticket',lambda:boundary.read_retained(bridge,live,4,actual,directory,q),
             'r21_stale_or_wrong_live_ticket',roots)
        with TemporaryDirectory(prefix='r30i-live-fault-') as td:
            target=Path(td)/'partial';shutil.copytree(st.root,target)
            (target/'state.json').write_bytes(full['state.json'][:-1])
            partial=m.Store(target,st.cert)
            deny(p,'partial_cold_endpoint_live_use',lambda:m.qualify(partial,*args[1:]),
                 'r30_incomplete_endpoint',(target,*roots))
            if not qualification:
                target=Path(td)/'final-fault';shutil.copytree(st.root,target)
                test=m.Store(target,st.cert);real=m.r28.observe;calls=[]
                bad=bytes([full['state.json'][0]^1])+full['state.json'][1:]
                def inject(*a,**kw):
                    result=real(*a,**kw);calls.append(1)
                    if len(calls)==2:(target/'state.json').write_bytes(bad)
                    return result
                with patch.object(m.r28,'observe',side_effect=inject):
                    try:m.qualify(test,*args[1:])
                    except ValueError as ex:need('r30_nonprefix:state.json' in str(ex),'r30i_final_fault:'+str(ex))
                    else:raise ValueError('r30i_final_fault_open')
                need(calls==[1,1] and (target/'state.json').read_bytes()==bad and
                     [inventory(r) for r in roots]==baseline,'r30i_final_fault_reached')
                record(p,'final_state_divergence','r30_nonprefix:state.json')
        qualification.append(actual);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p]
        deny(p,case,lambda:m.qualify(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r30i_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r30i_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r30i_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r30i_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r30i_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,extra in anchors:
        need(code.count(anchor)==1,'r30i_hook_anchor');code=code.replace(anchor,extra+anchor)
    env=dict(__name__='r30i_parent',__file__=str(source),r30i_hook=hook,r30i_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r30i_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r29-independent-normal/replay'),
         'r30i_parent_replay')
    for mode in ('normal','optimized'):
        need(raw(qualification)==(s/('r21-r30-'+mode)/'live-qualification.json').read_bytes(),
             'r30i_live_comparison')
    need(len(recovery)==9 and {(x['plan_pin'],x['torn_surface']) for x in recovery}==
         {(p,stage) for p in rows for stage in ORDER} and len(qualification)==3 and len(faults)==35,
         'r30i_counts')
    for name,v in [('independent-cold-recovery',recovery),('independent-live-qualification',qualification),
                   ('additional-refusals',faults)]:(out/(name+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,sandbox_files_rehashed=44,R29_independent_members_rehashed=18,
        independent_journals=3,independent_research_events=15,actual_worker_boots=1,
        killed_writers=9,cold_incomplete_refusals=9,cold_repairs=9,cold_reopens=9,idempotent_repairs=9,
        renewed_source_qualifications=3,additional_refusals=35,
        exact_sandbox_journals=True,exact_sandbox_qualification=True,exact_parent_replay=True,
        independent_process_recovery=True,actual_repair_interrupted=True,exact_prefix_and_inode_preserved=True,
        final_live_fault_refused=True,historical_only_cold_recovery=True,
        source_cycle_qualification=4,research_cycle_index=5,cycle5_execution_eligibility='HOLD',
        selected_mode='sequential',all_modes_certified=False,recursive_parent_worker_replay=False,
        native_promotion='HOLD',native_cycle5_activated=False,canonical_mission_kernel_repaired=False,
        active_now=False,full_integration=False,formal_descent=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':
    if sys.argv[1]=='--child':child(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],sys.argv[5])
    else:run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
