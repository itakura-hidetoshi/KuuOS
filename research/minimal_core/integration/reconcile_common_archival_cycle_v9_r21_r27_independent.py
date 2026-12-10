"""Independent R27 archival relay: reconstruct complete step chains directly
from the retained Native and candidate kernels, not R27-produced pins.
Do not restore or mint a live owner ticket from archival evidence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
from collections import Counter
from unittest.mock import patch
import json,sys

PIN='6bbe133f7270c2e38364fd2e420036331da9e29676f49f8f355afa7aa0e6bd60'
BLOB='e9b81c475f79b90c8c123636ef2637fda97d6e06'
R26_PIN='bc41ba65ce7be46348dba0ae5e8413df0ade6f876cc0b92900e0d60178129f7e'
R25_PIN='b3aead0629064f62ac62536c67b23d0e1fc6c7a55d0eaf81a186efe9fdb830f8'
STATUS='SCOPED_REASSEMBLY_V9_R21_R27_INDEPENDENT_PASS'
SANDBOX='SCOPED_REASSEMBLY_V9_R21_R27_COMMON_ARCHIVAL_CYCLE_SANDBOX_PASS'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pretty(v):
    return (json.dumps(v,sort_keys=True,ensure_ascii=False,indent=2,allow_nan=False)+'\n').encode()
def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def record(route,p,source,terminal,steps,scope,native):
    return dict(schema='r21-r27-common-archival-cycle-v1',route=route,plan_pin=p,
        source_pin=source,terminal_pin=terminal,steps=steps,scope_pin=scope,native_anchor_pin=native,
        archival_only=True,current_eligibility='HOLD',native_promotion='HOLD',active_now=False,**FLAGS)

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r27 as m
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import store_commit_digest
    from probe_common_archival_cycle_v9_r21_r27 import run as parent_run
    s=e/'reassembly-v9-r21-common-archival-cycle-r27'
    b=(s/'receipt.json').read_bytes();r=json.loads(b);f=inventory(s);del f['receipt.json']
    need(h(b)==PIN and blob(b)==BLOB and r['status']==SANDBOX and len(f)==10 and f==r['files'] and
         r['tested_head']=='7959398fa92c96dd7125db3471d7ccfc6c43e708' and r['run_id']=='48501562299' and
         r['R26_independent_receipt_sha256']==R26_PIN and r['independent_runner_certified'] is False and
         r['normal_optimized_exact'] is True and r['current_eligibility']=='HOLD' and
         r['native_promotion']=='HOLD' and all(r[k] is False for k in (
             'current_worker_qualification_reobserved','recursive_parent_worker_replay',
             'canonical_mission_kernel_repaired','native_cycle4_activated','full_integration',
             'formal_descent','active_now',*FLAGS)),'r27i_fixed_sandbox')
    normal=s/'r21-r27-normal'
    need(inventory(normal)==inventory(s/'r21-r27-optimized'),'r27i_fixed_modes')
    saved=json.loads((normal/'route-replay.json').read_bytes())
    out.mkdir(parents=True,exist_ok=False);observed=[];faults=[]
    orig=m.replay
    def checked(requests,**args):
        result=orig(requests,**args)
        if len(requests)!=13:return result
        need(not observed and len(result)==13,'r27i_positive_domain')
        # Inputs were loaded through the fixed-member checks in the parent
        # probe; independently check their ancestry and reconstruct outputs.
        rb25=args['rb25'];rb26=args['rb26'];rec25=json.loads(rb25);rec26=json.loads(rb26)
        need(h(rb25)==R25_PIN and h(rb26)==R26_PIN,'r27i_receipt_chain')
        for field,rec,stem,path in (
            ('ab25',rec25,'r21-r25-independent-','/reconstruction-audit.json'),
            ('cb25',rec25,'r21-r25-independent-','/replay/connection-audit.json'),
            ('ab26',rec26,'r21-r26-independent-','/independent-reconstruction.json')):
            need(all(rec['files'][stem+mode+path]==h(args[field]) for mode in ('normal','optimized')),
                 'r27i_member:'+field)
        a={x['plan_pin']:x for x in json.loads(args['ab25'])}
        c={x['plan_pin']:x['connection'] for x in json.loads(args['cb25'])}
        b26={x['plan_pin']:x for x in json.loads(args['ab26'])}
        packets=args['packets'];need(len(a)==len(c)==len(b26)==12 and set(a)==set(c)==set(b26)==set(packets),
                                   'r27i_plan_domain')
        contract=json.loads(args['contract']);mission=json.loads(args['mission'])
        initial=json.loads(args['initial']);w=json.loads(args['witness'])
        need(h(args['contract'])=='2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54' and
             h(args['mission'])=='fa2d64712cde56ed80d20eb5f840e15512618b19d9e7397b6f91a21c265ff0fb' and
             h(args['witness'])=='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87',
             'r27i_native_source')
        need(not nk.validate_mission_cycle_state(initial,contract,mission),'r27i_initial')
        state=initial;steps=[];commits=w['mission_commits']
        for row in commits:
            ev=row['event']
            need(row['source_state_digest']==state['mission_cycle_state_digest'] and
                 row['mission_cycle_store_commit_digest']==store_commit_digest(row) and
                 row['event_digest']==ev['mission_cycle_event_digest'],'r27i_native_commit')
            z=nk.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],cycle_state=state,event=ev)
            need(z['status']=='APPLIED' and z['result_state_digest']==row['result_state_digest'] and
                 raw(z['mission_usage_delta'])==raw(row['mission_usage_delta']),'r27i_native_kernel')
            state=z['result_state']
            steps.append(dict(source=row['source_state_digest'],event=row['event_digest'],
                              target=state['mission_cycle_state_digest'],phase=state['current_phase']))
        need(len(steps)==13 and state==w['mission_snapshot'] and state['cycle_index']==2 and
             state['current_phase']=='plan','r27i_native_endpoint')
        native=h(raw(state))
        native_pins={'genesis.json':h(pretty(dict(contract_digest=contract['mission_contract_digest'],
                         mission_id=contract['mission_id'],mission_state=mission,initial_cycle_state=initial))),
                     'cycle-ledger.jsonl':h(b''.join(raw(x) for x in commits)),'snapshot.json':h(pretty(state))}
        expected=[record('LEGACY_EFFECT_CYCLE',None,steps[0]['source'],state['mission_cycle_state_digest'],
                         steps,None,native)]
        r23r=json.loads(args['rb23'])
        need(h(args['rb23'])=='05ebc19871237bef8b02a1efad74e552ec859a98b0d19c2a984f471612df137d',
             'r27i_R23_receipt')
        for p in sorted(packets):
            pb,cb,ab,eb=packets[p]
            tails={'replay/replay/plans/'+p+'.json':pb,'replay/candidates/'+p+'/candidate.json':cb,
                   'replay/candidates/'+p+'/native-anchor.json':ab,'replay/candidates/'+p+'/events.jsonl':eb}
            need(h(pb)==p and all(r23r['files']['r21-r23-r2-independent-'+mode+'/'+k]==h(v)
                 for mode in ('normal','optimized') for k,v in tails.items()),'r27i_candidate_member')
            candidate=json.loads(cb);anchor=json.loads(ab);plan=json.loads(pb);con=c[p]
            need(anchor==state and candidate['anchor']==state and candidate['scope']==plan['basis']['current_scope'] and
                 h(raw(con))==a[p]['connection_pin'] and h(eb)==con['candidate_ledger_pin'] and
                 h(raw(candidate['scope']))==con['scope_pin'],'r27i_gluing')
            need(all(b26[p]['surface_pins'][k]==v for k,v in native_pins.items()),'r27i_native_bytes')
            evs=candidate['events'];payloads=candidate['expected_payloads']
            need(len(evs)==len(payloads)==10 and eb==b''.join(raw(x) for x in evs),'r27i_candidate_domain')
            # Reconstruct every prefix through the certified fold, rather
            # than using R27's dispatch or result state as the expectation.
            states=[r23.fold(anchor,candidate['scope'],candidate['source_plan'],evs[:i],payloads[:i])
                    for i in range(11)]
            ss=[dict(source=h(raw(states[i])),event=ev['event_pin'],target=h(raw(states[i+1])),
                     phase=states[i+1]['candidate_phase']) for i,ev in enumerate(evs)]
            terminal=h(raw(states[-1]))
            need(states[-1]==candidate['state'] and states[-1]['active_learning_pin'] is None and
                 states[-1]['candidate_cycle_index']==4 and states[-1]['candidate_phase']=='plan' and
                 terminal==a[p]['candidate_terminal_pin']==con['candidate_terminal_pin'] and
                 all(x['phase']!='act' for x in ss),'r27i_candidate_endpoint')
            expected.append(record('OBSERVATION_PLAN',p,h(raw(states[0])),terminal,ss,
                                   h(raw(candidate['scope'])),native))
        need(result==expected==saved and raw(expected)==(normal/'route-replay.json').read_bytes(),
             'r27i_independent_full_chain')
        observed.extend(expected)
        def deny(case,fn,reason,p=None):
            try:fn()
            except ValueError as ex:need(reason in str(ex),'r27i_wrong_refusal:'+case+':'+str(ex))
            else:raise ValueError('r27i_fail_open:'+case)
            faults.append(dict(case=case,plan_pin=p,reason=reason,**FLAGS))
        first=requests[0]
        deny('receipt_R23',lambda:orig(requests,**dict(args,rb23=args['rb23']+b' ')),'r24_R23_independent_receipt')
        deny('initial_noncanonical',lambda:orig([first],**dict(args,initial=args['initial']+b' ',packets={})),
             'r27_canonical_bytes')
        deny('mission_changed',lambda:orig([first],**dict(args,mission=args['mission']+b' ',packets={})),
             'r27_native_source_pin')
        deny('unrequested_packets',lambda:orig([first],**args),'r27_packet_domain')
        for p,packet in sorted(packets.items()):
            req=[dict(route='OBSERVATION_PLAN',plan_pin=p)]
            def one(z):return orig(req,**dict(args,packets={p:z}))
            deny('candidate_noncanonical',lambda:one((packet[0],packet[1]+b' ',*packet[2:])),
                 'r24_independent_member',p)
            deny('anchor_noncanonical',lambda:one((packet[0],packet[1],packet[2]+b' ',packet[3])),
                 'r24_independent_member',p)
            obj=json.loads(packet[1]);s0=r23.initial(obj['anchor'],'OBSERVATION_PLAN',obj['scope'],obj['source_plan'])
            s1=r23.transition(s0,obj['events'][0],obj['expected_payloads'][0])
            false=dict(obj['expected_payloads'][1],verdict='passed')
            ev=r23.event_for(s1,false);s2=r23.transition(s1,ev,false)
            es=[obj['events'][0],ev];ps=[obj['expected_payloads'][0],false]
            forged=raw(dict(obj,events=es,expected_payloads=ps,state=s2))
            deny('paired_false_verdict',lambda:one((packet[0],forged,packet[2],b''.join(raw(x) for x in es))),
                 'r24_independent_member',p)
            q=next(k for k in sorted(packets) if k!=p)
            deny('foreign_event_chain',lambda:one((*packet[:3],packets[q][3])),
                 'r24_independent_member',p)
        return result
    replay=out/'replay'
    with patch.object(m,'replay',side_effect=checked):
        parent_run(repo,replay)
    need(inventory(replay)==inventory(normal) and len(observed)==13 and len(faults)==52 and
         Counter(x['case'] for x in faults)['paired_false_verdict']==12,'r27i_replay_domain')
    (out/'independent-reconstruction.json').write_bytes(raw(observed))
    (out/'additional-refusals.json').write_bytes(raw(faults))
    result=dict(status=STATUS,sandbox_files_rehashed=10,certified_dependency_members_rehashed=981,
         independent_native_events=13,independent_candidate_events=120,independent_route_results=13,
         retained_R27_refusals=80,additional_refusals=52,exact_sandbox_replay=True,
         recursive_parent_worker_replay=False,current_worker_qualification_reobserved=False,
         archival_only=True,current_eligibility='HOLD',native_promotion='HOLD',active_now=False,
         native_cycle4_activated=False,canonical_mission_kernel_repaired=False,full_integration=False,
         formal_descent=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
