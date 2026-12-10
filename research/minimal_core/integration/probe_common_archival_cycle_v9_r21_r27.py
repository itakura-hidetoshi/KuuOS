"""R27 lightweight isolated-process archive relay and common cycle tests.
No recursive R25/R26 live-worker replay. Old qualification is not current.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from hashlib import sha256,sha1
from collections import Counter
from unittest.mock import patch
import json,sys

STATUS='SCOPED_REASSEMBLY_V9_R21_R27_COMMON_ARCHIVAL_CYCLE_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def fixed(d,pin,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(blob(b)==pin and r['status']==status and len(f)==count and f==r['files'],
         'r27_fixed:'+d.name)
    return b,r
def member(d,r,path):
    b=(d/path).read_bytes();need(r['files'].get(path)==h(b),'r27_member:'+path)
    return b
def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r27 as m
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import expand_archive,decode_image
    from run_generation import build_loop
    d26=e/'reassembly-v9-r21-strict-native-recovery-r26-independent'
    d26s=e/'reassembly-v9-r21-strict-native-recovery-r26'
    d25=e/'reassembly-v9-r21-native-store-connection-r25-independent'
    d23=e/'reassembly-v9-r21-native-non-effect-cycle-r23-r2-independent'
    d12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    d18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rb26,r26=fixed(d26,m.R26_BLOB,'SCOPED_REASSEMBLY_V9_R21_R26_INDEPENDENT_PASS',266)
    _,r26s=fixed(d26s,'426ddca01700b519622a426bd61544e037d63a5b',
                    'SCOPED_REASSEMBLY_V9_R21_R26_STRICT_NATIVE_RECOVERY_SANDBOX_PASS',252)
    rb25,r25=fixed(d25,'ab8afdd00d93aac5ece5a9ae2a9cfdf2be5bdf34',
                    'SCOPED_REASSEMBLY_V9_R21_R25_INDEPENDENT_PASS',242)
    rb23,r23r=fixed(d23,'0bb141e0f9b476a88db12666c4a26964673a0929',
                    'SCOPED_REASSEMBLY_V9_R21_R23_R2_INDEPENDENT_PASS',154)
    _,r12=fixed(d12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992',
                    'SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    _,r18=fixed(d18,'0c05f3d562713f1ec0df6a431592dc7a495557ca',
                    'SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    ab26=member(d26,r26,'r21-r26-independent-normal/independent-reconstruction.json')
    ab25=member(d25,r25,'r21-r25-independent-normal/reconstruction-audit.json')
    cb25=member(d25,r25,'r21-r25-independent-normal/replay/connection-audit.json')
    rows,connections,_=m.bindings(rb25,ab25,cb25,rb26,ab26)
    need(r26['sandbox_receipt_sha256']==h((d26s/'receipt.json').read_bytes()) and
         r26s['run_id']=='48438188651' and r26['retained_refusals']==480 and
         r26['additional_public_refusals']==144 and r26['post_write_qualification_refusals']==12,
         'r27_retained_certificate_chain')
    # Decode actual retained source roots. No live ticket is restored.
    rr=next(x for x in r12['rows'] if x['mode']=='sequential')
    need(len(r12['rows'])==4 and all(x['witness_pin']==m.R12_WITNESS for x in r12['rows']),
         'r27_R12_witness_domain')
    name='r21-r12-independent-normal/sequential/'+rr['product_pin']+'.json'
    b=member(d12,r12,name);need(h(b)==rr['product_pin'],'r27_R12_product_pin')
    rec=json.loads(b)
    docs,_=decode_image(expand_archive(rec),{mp+'/'+k:v for mp,x in rec['entries'].items()
                                                for k,v in x['roots'].items()})
    ws=[v for k,v in docs.items() if k.endswith('/witness')]
    need(len(ws)>0 and all(h(v)==m.R12_WITNESS and v==ws[0] for v in ws),'r27_R12_decoded_witness')
    src=next(x for x in r18['source_cases'] if x['name']=='inconclusive')
    docs,_=decode_image(json.loads(member(d18,r18,'normal/source-inconclusive.json')),src['memory']['pins'])
    contract=docs['mission/contract.json'];mission=docs['mission/state.json']
    # One historical genesis construction per execution mode, not a parent replay.
    with TemporaryDirectory(prefix='r27-genesis-') as tmp:
        loop,_=build_loop(Path(tmp)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                         'reobservation','observation_policy')
        initial=raw(json.loads(loop.first_cycle.initial))
    packets={}
    for p in sorted(rows):
        base='r21-r23-r2-independent-normal/replay/'
        path=base+'candidates/'+p+'/'
        packets[p]=(member(d23,r23r,base+'replay/plans/'+p+'.json'),
                    member(d23,r23r,path+'candidate.json'),member(d23,r23r,path+'native-anchor.json'),
                    member(d23,r23r,path+'events.jsonl'))
    args=dict(rb25=rb25,ab25=ab25,cb25=cb25,rb26=rb26,ab26=ab26,rb23=rb23,
              contract=contract,mission=mission,initial=initial,witness=ws[0],packets=packets)
    requests=[dict(route=m.NATIVE,plan_pin=None)]+[dict(route=m.OBS,plan_pin=p) for p in sorted(rows)]
    out.mkdir(parents=True,exist_ok=False);faults=[]
    def deny(case,fn,why,p=None):
        try:fn()
        except ValueError as ex:need(why in str(ex),'r27_wrong_refusal:'+case+':'+str(ex))
        else:raise ValueError('r27_fail_open:'+case)
        faults.append(dict(case=case,plan_pin=p,reason=why,**m.FLAGS))
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r27_no_host')) as host:
        results=m.replay(requests,**args)
        need(len(results)==13 and len(results[0]['steps'])==13 and
             sum(len(x['steps']) for x in results[1:])==120 and
             all(x['current_eligibility']=='HOLD' and x['native_promotion']=='HOLD' and
                 all(x[k] is False for k in m.FLAGS) for x in results),'r27_common_results')
        # Independently compare each returned fold against retained endpoint pins.
        need(results[0]['terminal_pin']==json.loads(ws[0])['mission_snapshot']['mission_cycle_state_digest'] and
             all(x['terminal_pin']==rows[x['plan_pin']]['candidate_terminal_pin'] for x in results[1:]),
             'r27_fixed_terminals')
        deny('R26_receipt',lambda:m.replay(requests,**dict(args,rb26=rb26+b' ')),'r27_R26_receipt')
        deny('R26_audit',lambda:m.replay(requests,**dict(args,ab26=ab26+b' ')),'r27_R26_audit')
        deny('R25_connection',lambda:m.replay(requests,**dict(args,cb25=cb25+b' ')),'r27_R25_connection_bytes')
        deny('native_witness',lambda:m.replay(requests,**dict(args,witness=ws[0]+b' ')),'r27_native_source_pin')
        deny('native_contract',lambda:m.replay(requests,**dict(args,contract=contract+b' ')),'r27_native_source_pin')
        deny('extra_authority',lambda:m.replay([dict(requests[0],authority=True)],**dict(args,packets={})),
             'r27_request_shape')
        deny('live_request',lambda:m.replay([dict(route='LIVE',plan_pin=None)],**dict(args,packets={})),
             'r27_route_or_scope')
        deny('duplicate_route',lambda:m.replay([requests[0],requests[0]],**dict(args,packets={})),
             'r27_duplicate_request')
        native=json.loads(ws[0])['mission_snapshot'];legacy=json.loads(ws[0])['mission_commits'][-1]['event']
        for p,packet in sorted(packets.items()):
            req=[dict(route=m.OBS,plan_pin=p)]
            def one(v):return m.replay(req,**dict(args,packets={p:v}))
            # Exact endpoint, cross-context and route schema rejection.
            deny('torn_candidate',lambda:one((*packet[:3],packet[3][:-1])),'r24_independent_member',p)
            q=next(k for k in sorted(packets) if k!=p)
            deny('swapped_context',lambda:one(packets[q]),'r27_plan_pin',p)
            deny('native_route_with_candidate',lambda:m.replay([dict(route=m.NATIVE,plan_pin=p)],
                 **dict(args,packets={p:packet})),'r27_route_or_scope',p)
            deny('candidate_route_without_scope',lambda:m.replay([dict(route=m.OBS,plan_pin=None)],
                 **dict(args,packets={})),'r27_route_or_scope',p)
            c=json.loads(packet[1]);st=r23.initial(c['anchor'],m.OBS,c['scope'],c['source_plan'])
            deny('legacy_event_as_observation',lambda:r23.transition(st,legacy,c['expected_payloads'][0]),
                 'r23_event_binding',p)
            deny('observation_event_as_legacy',lambda:nk.apply_mission_cycle_event(contract=json.loads(contract),
                 mission_state=json.loads(mission),cycle_state=native,event=c['events'][0]),
                 'cycle_event_phase_order_invalid',p)
        host.assert_not_called()
    need(len(faults)==80 and Counter(x['case'] for x in faults)['swapped_context']==12,'r27_fault_domain')
    (out/'route-replay.json').write_bytes(raw(results));(out/'refusals.json').write_bytes(raw(faults))
    result=dict(status=STATUS,certified_dependency_members_rehashed=981,
        native_history_replayed_once=13,candidate_histories=12,candidate_events=120,
        common_route_results=13,additional_refusals=80,retained_R26_public_refusals=144,
        retained_R26_post_write_refusals=12,retained_R26_prequalification_lock_limits=12,
        retained_R26_total_refusals_before_post_write=624,recursive_parent_worker_replay=False,
        current_worker_qualification_reobserved=False,archival_only=True,current_eligibility='HOLD',
        native_promotion='HOLD',native_cycle4_activated=False,canonical_mission_kernel_repaired=False,
        full_integration=False,formal_descent=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
