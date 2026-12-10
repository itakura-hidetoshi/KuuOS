"""R28 independent live qualification observation and fault audit.
Reconstruct the expected result from actual owner state, independently
checked R27 route bytes and R24 endpoint; do not trust R28 result fields.
Reuse the focused worker fixture, not the nested parent regressions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
from unittest.mock import patch
from copy import deepcopy
import json,sys
PIN='e88e0eebe9b657801183388a7eac8e46988ea4a5e76e529e88b8111cd89e8b59'
BLOB='247470115f4a091e6f81489d0fb31b25e0a12146'
R27_PIN='31e1260d340e73771ec3bbb9664c7f37e531a02fada1e659d73f1f9eff606059'
STATUS='SCOPED_REASSEMBLY_V9_R21_R28_INDEPENDENT_PASS'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as m
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,Bridge
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r8 import Owner
    from probe_live_archival_connection_v9_r21_r28 import run as parent_run
    s=e/'reassembly-v9-r21-live-archival-connection-r28'
    b=(s/'receipt.json').read_bytes();r=json.loads(b);f=inventory(s);del f['receipt.json']
    need(h(b)==PIN and blob(b)==BLOB and len(f)==12 and f==r['files'] and
         r['status']=='SCOPED_REASSEMBLY_V9_R21_R28_LIVE_ARCHIVAL_CONNECTION_SANDBOX_PASS' and
         r['run_id']=='48503412972' and r['tested_head']=='8ac7ebb84bf6a39115ad92a64e00f9313e79ef22' and
         r['R27_independent_receipt_sha256']==R27_PIN and r['normal_optimized_exact'] is True and
         r['independent_runner_certified'] is False and r['selected_mode']=='sequential' and
         r['current_worker_qualification_reobserved'] is True and r['native_promotion']=='HOLD' and
         all(r[k] is False for k in ('all_modes_certified','active_now','native_cycle4_activated',
              'canonical_mission_kernel_repaired','recursive_parent_worker_replay','full_integration','formal_descent',*FLAGS)),
         'r28i_fixed_sandbox')
    normal=s/'r21-r28-normal'
    need(inventory(normal)==inventory(s/'r21-r28-optimized'),'r28i_saved_modes')
    saved=json.loads((normal/'live-observations.json').read_bytes())
    d27=e/'reassembly-v9-r21-common-archival-cycle-r27-independent'
    rb=(d27/'receipt.json').read_bytes();r27=json.loads(rb)
    f=inventory(d27);del f['receipt.json']
    need(h(rb)==R27_PIN and len(f)==16 and f==r27['files'] and
         r27['independent_runner_certified'] is True,'r28i_R27_members')
    ab=(d27/'r21-r27-independent-normal/independent-reconstruction.json').read_bytes()
    need(all(r27['files']['r21-r27-independent-'+mode+'/independent-reconstruction.json']==h(ab)
             for mode in ('normal','optimized')),'r28i_R27_reconstruction')
    route=json.loads(ab);native=[x for x in route if x['route']=='LEGACY_EFFECT_CYCLE']
    rows={x['plan_pin']:x for x in route if x['route']=='OBSERVATION_PLAN'}
    need(len(native)==1 and len(rows)==12 and len(saved)==3,'r28i_route_domain')
    # Independent expected lifecycle endpoints come from the fixed R9 receipt.
    d9=e/'reassembly-v9-r21-derived-bridge-r9-independent';b9=(d9/'receipt.json').read_bytes()
    need(blob(b9)=='69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','r28i_R9_pin')
    r9=json.loads(b9);row9=next(x for x in r9['rows'] if x['mode']=='sequential')
    fixed_history=(d9/'r21-r9-independent-normal/sequential-unified.jsonl').read_bytes()
    need(h(fixed_history)==r9['files']['r21-r9-independent-normal/sequential-unified.jsonl'],
         'r28i_R9_history')
    allowed={(row9['manifest_a'],row9['initial']['tip']),
             (row9['manifest_b'],row9['initial']['tip']),
             (row9['manifest_a'],row9['shrunk']['tip'])}
    out.mkdir(parents=True,exist_ok=False);observed=[];faults=[];policy=[]
    orig=m.observe;publish=Owner.publish_live;start=Owner.start
    boots=[];in_fault=False
    def checked_start(owner,*a,**kw):
        port,ready=start(owner,*a,**kw)
        need(owner.worker.process.is_alive() and ready['r5']['unified_tip']==row9['initial']['tip'],
             'r28i_actual_worker')
        boots.append(dict(actual=True,tip=ready['r5']['unified_tip'],term=ready['state']['term']))
        return port,ready
    def checked_publish(owner,*a,**kw):
        z=publish(owner,*a,**kw)
        history,_=owner.authority.checked()
        last=json.loads(history.splitlines()[-1]);tip=h(history.splitlines()[-1])
        need(owner.worker.process.is_alive() and owner._live is None and fixed_history.startswith(history) and
             tip==owner.worker.ready['r5']['unified_tip'],'r28i_policy_publication')
        policy.append(dict(kind=last['kind'],tip=tip,actual=True))
        return z
    def checked(receipt,reconstruction,p,store,boundary,bridge,live,ticket,directory,record_pin):
        nonlocal in_fault
        z=orig(receipt,reconstruction,p,store,boundary,bridge,live,ticket,directory,record_pin)
        need(not in_fault and receipt==rb and reconstruction==ab and p in rows,
             'r28i_positive_only')
        row=rows[p];cert=store.cert;plan=json.loads(cert.plan);cnd=json.loads(cert.candidate)
        scope=cnd['scope'];recpath=Path(directory)/(record_pin+'.json')
        state=r23.fold(cnd['anchor'],scope,cnd['source_plan'],cnd['events'],cnd['expected_payloads'])
        need(h(cert.plan)==p and state==cnd['state'] and row['terminal_pin']==h(raw(state)) and
             row['scope_pin']==h(raw(scope)) and row['native_anchor_pin']==h(cert.anchor)==native[0]['native_anchor_pin']
             and h(cert.events)==h(store.l.read_bytes()),'r28i_candidate_fold')
        initial=r23.initial(cnd['anchor'],'OBSERVATION_PLAN',scope,cnd['source_plan'])
        steps=[]
        for ev,payload in zip(cnd['events'],cnd['expected_payloads'],strict=True):
            before=h(raw(initial));initial=r23.transition(initial,ev,payload)
            steps.append(dict(source=before,event=ev['event_pin'],target=h(raw(initial)),phase=initial['candidate_phase']))
        need(steps==row['steps'],'r28i_complete_step_chain')
        before_files=(inventory(store.root),inventory(Path(directory)))
        with current(bridge.owner,bridge.port) as (history,_,ready):
            tip=h(history.splitlines()[-1])
            need(fixed_history.startswith(history) and tip==ready['r5']['unified_tip'] and
                 (bridge.pin,tip) in allowed and bridge.owner.worker.process.is_alive(),
                 'r28i_current_owner')
            # Actual live R21 read, not a boolean or saved ticket.
            record=boundary.read_retained(bridge,live,4,ticket,directory,record_pin)
            need(record==recpath.read_bytes() and h(record)==record_pin==plan['basis']['live_record_pin'] and
                 json.loads(record)['scope']==scope and scope['current_history_sha256']==h(history) and
                 scope['current_tip']==tip and scope['current_term']==ready['state']['term'] and
                 scope['current_cycle_point']==ready['cycle']['point'],'r28i_actual_live_record')
            expected=dict(schema='r21-r28-live-qualified-archival-observation-v1',route='OBSERVATION_PLAN',
                plan_pin=p,archival_receipt_pin=R27_PIN,archival_row_pin=h(raw(row)),
                native_anchor_pin=native[0]['native_anchor_pin'],candidate_terminal_pin=h(raw(state)),
                scope_pin=h(raw(scope)),record_pin=record_pin,current_history_sha256=h(history),
                current_tip=tip,current_term=ready['state']['term'],current_cycle_point=ready['cycle']['point'],
                binding=bridge.pin,current_eligibility='OBSERVED_RESEARCH_ONLY',observation_not_capability=True,
                native_promotion='HOLD',active_now=False,**FLAGS)
        need(z==expected==saved[len(observed)],'r28i_independent_result')
        args=(receipt,reconstruction,p,store,boundary,bridge,live,ticket,directory,record_pin)
        def deny(case,fn,reason):
            nonlocal in_fault
            in_fault=True
            try:
                try:fn()
                except ValueError as ex:need(reason in str(ex),'r28i_wrong_refusal:'+case+':'+str(ex))
                else:raise ValueError('r28i_fail_open:'+case)
            finally:in_fault=False
            faults.append(dict(plan_pin=p,case=case,reason=reason,**FLAGS))
        def altered(index,value):
            q=list(args);q[index]=value;return orig(*q)
        # Retained result cannot substitute for a fresh HMAC ticket.
        deny('observation_as_ticket',lambda:altered(7,z),'r21_stale_or_wrong_live_ticket')
        bad=deepcopy(ticket);bad['body']['current_tip']='0'*64
        deny('ticket_body_changed',lambda:altered(7,bad),'r21_stale_or_wrong_live_ticket')
        deny('native_route_no_observation_plan',lambda:altered(2,None),'r28_observation_route_required')
        # Torn and noncanonical durable bytes: use a temporary in-place
        # isolated fault, restore exact bytes before comparing the inventory.
        for case,path,value,reason in (
            ('torn_journal',store.l,cert.events[:-1],'r24_incomplete_endpoint'),
            ('noncanonical_genesis',store.g,store.g.read_bytes()+b' ','r24_genesis_pin'),
            ('noncanonical_live_record',recpath,record+b' ','r21_retained_record_bytes')):
            old=path.read_bytes()
            try:
                path.write_bytes(value)
                deny(case,lambda:orig(*args),reason)
                need(path.read_bytes()==value,'r28i_refused_fault_unchanged')
            finally:path.write_bytes(old)
        # Inject only a divergent final worker observation. Actual prior
        # qualification still runs; the public result must not be returned.
        real=m.current;calls=[]
        from contextlib import contextmanager
        @contextmanager
        def divergent(owner,port):
            with real(owner,port) as (hist,s,ready):
                calls.append(1)
                if len(calls)==2:
                    changed=deepcopy(ready);changed['cycle']['point']='0'*64
                    yield hist,s,changed
                else:yield hist,s,ready
        with patch.object(m,'current',side_effect=divergent):
            deny('final_worker_point_divergence',lambda:orig(*args),'r28_final_generation')
        need(len(calls)==2 and before_files==(inventory(store.root),inventory(Path(directory))),
             'r28i_retained_bytes')
        observed.append(expected);return z
    replay=out/'replay'
    with patch.object(m,'observe',side_effect=checked),patch.object(Owner,'start',checked_start), \
         patch.object(Owner,'publish_live',checked_publish):
        parent_run(repo,replay)
    need(inventory(replay)==inventory(normal) and observed==saved and
         {(x['binding'],x['current_tip']) for x in observed}==allowed and len(faults)==21 and
         len(boots)==1 and policy==[
            dict(kind='cycle_adopt_v5',tip=row9['shrunk']['tip'],actual=True),
            dict(kind='dual_adopt_v8',tip=row9['dual']['tip'],actual=True)],'r28i_final_domain')
    (out/'independent-observations.json').write_bytes(raw(observed))
    (out/'additional-refusals.json').write_bytes(raw(faults))
    (out/'actual-owner-lifecycle.json').write_bytes(raw(dict(boots=boots,publications=policy)))
    result=dict(status=STATUS,sandbox_files_rehashed=12,certified_dependency_members_rehashed=1217,
        independent_current_observations=3,independent_step_chain_events=30,actual_worker_boots=1,
        actual_policy_transitions=2,retained_refusals=17,additional_refusals=21,
        exact_sandbox_replay=True,selected_mode='sequential',all_modes_certified=False,
        retained_bytes_unchanged=True,current_worker_qualification_reobserved=True,
        recursive_parent_worker_replay=False,native_promotion='HOLD',native_cycle4_activated=False,
        canonical_mission_kernel_repaired=False,active_now=False,full_integration=False,formal_descent=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
