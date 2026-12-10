"""R15 scoped native compiler receipt and single-use adapter consumption.
Historical materialization and successor transport are both retained.
The native activation constructor is used only with a research phase binding;
no new mission event, ActOS permission or production authority is issued.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,manifest_bytes
from bound_archive import need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import inputs
from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import read_product as read_r13,R12_WITNESS
from runtime.kuuos_minimal_core_reassembly_v9_r21_r14 import read_product as read_r14
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
from runtime.kuuos_plan_os_next_cycle_types_v0_3 import (materialization_packet_digest,
    next_cycle_compiler_receipt_digest,NON_AUTHORITY_FLAGS)
from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (NextCycleAdapterStore,
    build_initial_adapter_store_state)
from runtime.kuuos_plan_os_store_v0_1 import PlanStore
from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
from runtime.kuuos_plan_os_types_v0_1 import plan_activation_receipt_digest
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r15-native-consumption-v1'
def raw(x):return seal(x)+b'\n'
def dg(x):return sha(seal(x))
def roots(d):return {k:sha(v) for k,v in d.items()}

def prepare(parent,prior,search,previous,oldwa,plan_root):
    w=json.loads(parent['witness']);rp=w['replan']['snapshot'];wa=w['wa']['snapshot']
    m=w['mission_snapshot'];event=w['mission_commits'][-1]['event']
    r=json.loads(prior['compiler']);z=r['result'];trace=z['plan_trace'];plan=trace['snapshot']
    decision=json.loads(search['selection']);candidates=json.loads(search['search'])
    chosen=[q for q in candidates['candidates'] if q['candidate_id']==decision['selected_candidate']]
    need(len(chosen)==1 and chosen[0]['historical_wa']==oldwa['wa_state_digest'] and
         chosen[0]['successor_wa']==wa['wa_state_digest'] and decision['reobserved_roots']==roots(prior) and
         not decision['authority'] and not decision['execution_permission'],'r15_qualified_selection')
    need(previous['plan_state_digest']==z['previous_plan_digest'] and
         oldwa['wa_state_digest']==z['old_wa_digest'] and wa['wa_state_digest']==z['new_wa_digest'] and
         rp['replan_state_digest']==z['replan_digest'] and
         m['current_phase']=='plan' and m['cycle_index']==rp['active_from_cycle']==2 and
         event['to_phase']=='plan' and event['artifact_digest']==rp['next_plan_basis_digest'],
         'r15_source_binding')
    before=raw([previous,oldwa,w,z])
    a=ck.build_next_plan_activation_receipt(current_plan_state=previous,source_wa_state=oldwa,
        replan_state=rp,replan_phase_receipt=w['phase_receipt'],mission_cycle_phase='plan',
        mission_cycle_cycle_index=m['cycle_index'],mission_cycle_state_digest=m['mission_cycle_state_digest'],
        mission_plan_phase_event_digest=event['mission_cycle_event_digest'],now_ms=340001)
    b=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=w['phase_receipt'],
        next_plan_activation_receipt=a,now_ms=340002)
    need(a==z['historical_activation'] and b==z['successor_wa_activation'],'r15_native_activation_sources')
    historical=ck.build_materialization_packet(current_plan_state=previous,replan_state=rp,
        next_plan_activation_receipt=a,steps=z['materialization'])
    selected=[q for q in w['constrained']['candidates'] if q['candidate_id']==rp['selected_candidate_id']]
    need(len(selected)==1 and selected[0]['candidate_digest']==rp['selected_candidate_digest'] and
        selected[0]['candidate_type']=='reobserve' and selected[0]['candidate_id'] in wa['review_option_ids'],
        'r15_selected_candidate')
    sid=selected[0]['candidate_id'];scopes=selected[0]['stakeholder_scope_digests']
    packet=deepcopy(historical)
    changes=[]
    for index,(x,y) in enumerate(zip(packet['materialized_steps'],packet['v01_steps'],strict=True)):
        need(x['source_replan_candidate_id']==sid and not x['effectful'] and x['step_class'] in ('observe','verify'),
            'r15_materialization_scope')
        changes.append(dict(index=index,template_digest=x['template_digest'],
            historical_option=x['source_option_id'],historical_scopes=deepcopy(x['stakeholder_scope_digests']),
            successor_option=sid,successor_scopes=deepcopy(scopes)))
        for step in (x,y):
            step['source_option_id']=sid;step['stakeholder_scope_digests']=deepcopy(scopes)
    packet['materialization_packet_digest']=materialization_packet_digest(packet)
    expected=[{k:v for k,v in q.items() if k!='step_digest'} for q in plan['steps']]
    need(historical['v01_steps']!=expected and packet['v01_steps']==expected and
         sum(q['estimated_cost'] for q in expected)<=selected[0]['estimated_cost'] and
         max(q['estimated_risk'] for q in expected)<=selected[0]['estimated_risk'] and
         packet['materialization_packet_digest']!=historical['materialization_packet_digest'],
         'r15_materialization_transport')
    # Verify the exact inverse transport, including both native digests.
    inverse=deepcopy(packet)
    for ch in changes:
        for key in ('materialized_steps','v01_steps'):
            q=inverse[key][ch['index']]
            q['source_option_id']=ch['historical_option'];q['stakeholder_scope_digests']=ch['historical_scopes']
    inverse['materialization_packet_digest']=materialization_packet_digest(inverse)
    need(inverse==historical,'r15_inverse_transport')
    store=PlanStore(plan_root);store.initialize(trace['genesis'])
    need(len(trace['events'])==len(r['ledger'])==7,'r15_plan_commit_domain')
    for i,(ev,row) in enumerate(zip(trace['events'],r['ledger'],strict=True),1):
        need(row['event']==ev and store.apply(ev)['status']=='APPLIED' and store.ledger_commit_count()==i and
            store.ledger_path.read_bytes()==b''.join(raw(q) for q in r['ledger'][:i]),'r15_plan_replay')
    need(store.recover(require_snapshot_match=True)==plan and store.snapshot_path.read_bytes()==raw(plan) and
        store.genesis_path.read_bytes()==raw(trace['genesis']) and plan['pending_plan_phase_activation'] is True,
        'r15_committed_native_plan')
    receipt=ck.build_next_cycle_compiler_receipt(previous_plan_state=previous,replan_state=rp,
        next_plan_activation_receipt=a,materialization_packet=packet,compiled_plan_state=plan,now_ms=370000)
    need(receipt['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(receipt) and
        receipt['materialization_packet_digest']==packet['materialization_packet_digest'] and
        receipt['compiled_plan_state_digest']==plan['plan_state_digest'] and
        receipt['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
        receipt['single_use_activation'] and receipt['plan_not_execution'] and
        receipt['non_authority']==NON_AUTHORITY_FLAGS and not receipt['host_license_granted'] and
        not receipt['memory_overwrite'] and raw([previous,oldwa,w,z])==before,'r15_native_compiler_receipt')
    transport=dict(schema='r15-dual-wa-materialization-transport-v1',historical_packet=historical,
        successor_packet=packet,changes=changes,historical_wa=oldwa['wa_state_digest'],
        successor_wa=wa['wa_state_digest'],qualified_selection_pin=sha(search['selection']),
        previous_plan_digest=previous['plan_state_digest'],inverse_exact=True,
        authority=False,execution_permission=False)
    return transport,receipt,plan,m,event

def consume_exact(store,expected,supplied):
    # Native store's idempotent fast path alone does not revalidate supplied bytes.
    # This qualified entry requires equality with the reconstructed native receipt
    # before both first consumption and replay.
    need(raw(expected)==raw(supplied) and
         supplied['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(supplied),
         'r15_receipt_exact_binding')
    result=store.commit(supplied)
    need(result['status'] in ('COMMITTED','REPLAYED') and store.ledger_commit_count()==1 and
         result['state']==store.recover(),'r15_single_use_state')
    return result

def adapter_image(store):
    return dict(genesis=json.loads(store.genesis_path.read_bytes()),
        ledger=[json.loads(x) for x in store.ledger_path.read_bytes().splitlines()],
        snapshot=json.loads(store.snapshot_path.read_bytes()))

def activate(plan,m,event,receipt,adapter):
    # The retained mission plan event is not a newly issued mission receipt.
    # A separate scoped phase binding connects it to the consumed compiler receipt.
    need(m['current_phase']=='plan' and m['cycle_index']==receipt['active_from_cycle'] and
         event['to_phase']=='plan' and event['artifact_digest']==receipt['next_plan_basis_digest'] and
         adapter['committed_records']==1 and adapter['compiler_receipt_digests']==[
             receipt['next_cycle_compiler_receipt_digest']] and
         adapter['consumed_next_plan_basis_digests']==[receipt['next_plan_basis_digest']],
         'r15_consumed_phase_binding')
    binding=dict(schema='r15-scoped-plan-phase-binding-v1',mission_state_digest=m['mission_cycle_state_digest'],
        mission_event_digest=event['mission_cycle_event_digest'],mission_cycle=m['cycle_index'],
        compiler_receipt_digest=receipt['next_cycle_compiler_receipt_digest'],
        adapter_state_digest=adapter['adapter_store_state_digest'],compiled_plan_digest=plan['plan_state_digest'],
        authority=False,execution_permission=False,new_mission_event=False)
    native=build_plan_phase_activation_receipt(state=plan,mission_cycle_phase='plan',
        mission_cycle_state_digest=m['mission_cycle_state_digest'],plan_phase_receipt_digest=dg(binding),now_ms=370001)
    need(native['plan_activation_receipt_digest']==plan_activation_receipt_digest(native) and
         native['plan_state_digest']==receipt['compiled_plan_state_digest'] and
         native['next_plan_basis_digest']==receipt['next_plan_basis_digest'] and
         native['plan_phase_receipt_digest']==dg(binding) and native['future_only'] and
         native['plan_not_execution'] and not native['host_license_granted'] and
         not native['memory_overwrite'] and not any(native['non_authority'].values()),'r15_native_plan_activation')
    return dict(binding=binding,receipt=native,production_activation=False,
        new_mission_cycle_completed=False,authority=False,execution_permission=False)

def build(bridges,previous,oldwa,chain,store,work,adapter):
    a,b=bridges
    need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r15_shared_generation')
    s11,p11,s12,p12,s13,p13,expected13,s14,p14,expected14=chain
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={};statuses=[];prepared=None
        for i,bridge in enumerate(bridges):
            search=read_r14(bridge,*chain);prior=read_r13(bridge,s11,p11,s12,p12,s13,p13,expected13)
            parent=read_r12(bridge,s11,p11,s12,p12,R12_WITNESS)
            binding,_,_,_=inputs(bridge)
            tr,rc,plan,m,event=prepare(parent,prior,search,previous,oldwa,Path(work)/str(i))
            if prepared is None:prepared=rc
            need(rc==prepared,'r15_distinct_binding_same_receipt')
            x=consume_exact(adapter,prepared,rc);statuses.append(x['status'])
            act=activate(plan,m,event,rc,x['state'])
            data=dict(transport=raw(tr),compiler_receipt=raw(rc),
                adapter_image=raw(adapter_image(adapter)),activation=raw(act))
            entries[bridge.pin]=dict(binding=binding,parent_product=p14,ancestor_product=p13,
                parent_roots=roots(search),roots=roots(data))
            docs.update({bridge.pin+'/'+k:('json',v) for k,v in data.items()})
        need(statuses==['COMMITTED','REPLAYED'] and entries[a.pin]['roots']==entries[b.pin]['roots'] and
             entries[a.pin]['binding']!=entries[b.pin]['binding'],'r15_shared_single_use')
        original=raw(codec.pack(docs));pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins)
        restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,p['sha256'])==docs[k][1] for k,p in pins.items()),'r15_exact_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),creation_sha256=sha(history),
            entries=entries,archive=json.loads(compact),archive_sha256=sha(compact),
            original_image_sha256=sha(original),distillation=report,source_bytes=sum(len(v[1]) for v in docs.values()),
            authority=False,execution_permission=False)
        pin=sha(raw(record));need(persist(store,record)==pin,'r15_persist')
        return pin,record,statuses

def read_product(bridge,chain,store,pin,expected):
    with current(bridge.owner,bridge.port) as (history,_,__):
        parent=read_r14(bridge,*chain);binding,_,_,_=inputs(bridge)
        r=manifest_bytes(store,pin);need(r['schema']==SCHEMA and not r['authority'] and not r['execution_permission'],'r15_schema')
        lines=history.splitlines();pos=[i for i,x in enumerate(lines) if sha(x)==r['creation_tip']]
        need(len(pos)==1 and sha(b'\n'.join(lines[:pos[0]+1])+b'\n')==r['creation_sha256'],'r15_creation_lineage')
        need(bridge.pin in r['entries'],'r15_binding_missing')
        e=r['entries'][bridge.pin]
        need(e['binding']==binding and e['parent_product']==chain[8] and e['ancestor_product']==chain[5] and
            e['parent_roots']==roots(parent) and set(e['roots'])=={'transport','compiler_receipt','adapter_image','activation'} and
            e['roots']['compiler_receipt']==expected,'r15_entry_binding')
        image=distill.restore(raw(r['archive']),r['archive_sha256'],r['original_image_sha256'])
        data={k:codec.unpack(image,bridge.pin+'/'+k,p) for k,p in e['roots'].items()}
        tr,rc,ad,act=(json.loads(data[k]) for k in ('transport','compiler_receipt','adapter_image','activation'))
        need(tr['qualified_selection_pin']==sha(parent['selection']) and tr['inverse_exact'] and
            rc['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(rc) and
            rc['materialization_packet_digest']==tr['successor_packet']['materialization_packet_digest'] and
            ad['snapshot']['committed_records']==1 and len(ad['ledger'])==1 and ad['ledger'][0]['compiler_receipt']==rc and
            act['binding']['adapter_state_digest']==ad['snapshot']['adapter_store_state_digest'] and
            act['binding']['compiler_receipt_digest']==rc['next_cycle_compiler_receipt_digest'] and
            act['receipt']['plan_phase_receipt_digest']==dg(act['binding']) and
            act['receipt']['plan_activation_receipt_digest']==plan_activation_receipt_digest(act['receipt']) and
            not act['production_activation'] and not act['authority'] and not act['execution_permission'],'r15_evidence_link')
        return data
