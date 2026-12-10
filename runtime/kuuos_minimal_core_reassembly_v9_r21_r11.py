"""R21 R11: finite historical-counterevidence-bound native LearnOS fork.
Actual R33 memorial content is a scoped historical challenge, never a
current VerifyOS verdict, resurrected old authority or production policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from unittest.mock import patch
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import (
    current,manifest_bytes,sources,native_descriptor,read_native,CYCLE,ROOT_G)
from runtime.kuuos_minimal_core_reassembly_v9_r21_r10 import qualified,organization
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from bound_archive import Held,Missing,need,seal,sha
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r11-historical-counterevidence-v1'
OLD_KEY='r18-initial/memorial'
VERIFY_KEY='source-inconclusive/VerifyOS/snapshot.json'
OBSTRUCTION='legacy_compiler_route_projection_mismatch'
def raw(x):return seal(x)+b'\n'
def dg(x):return sha(seal(x))
def unique(xs):return list(dict.fromkeys(xs))

def semantic(old,verify,learn):
    """Pure finite projection, tested with explicit non-authoritative ablations."""
    need(old['read_only'] is True and old['non_resurrection'] is True and
         old['old_authority_transferred'] is False and old['old_schema_equivalence']=='NO_DATA',
         'historical_nonpromotion')
    need(verify['route']=='VERIFICATION_INDETERMINATE' and
         learn['source_verify_state_digest']==verify['verify_state_digest'] and
         learn['route']=='LEARNING_REOBSERVATION_CANDIDATE','current_verify_scope')
    matched=[]
    for row in old['legacy_prefix_evidence']:
        if ('compiler:'+OBSTRUCTION) not in row['errors']:continue
        need(row['ok'] is True and row['admission_allowed'] is False and
             row['authority_granted'] is False and row['execution_permission'] is False and
             row['source_status']=='BLOCKED' and row['status'] in ('NO_DATA','BLOCKED'),
             'historical_obstruction_scope')
        matched.append(row)
    if not matched:raise Missing('NO_DATA:matching_historical_obstruction')
    need(len(matched)==2 and len({r['source_checkpoint'] for r in matched})==1,
         'finite_historical_domain')
    return dict(schema=SCHEMA,old_status='historical_counterevidence_only',
        historical_rows=matched,historical_row_digests=[dg(r) for r in matched],
        old_document_sha256=sha(raw(old)),source_verify_sha256=sha(raw(verify)),
        source_learn_sha256=sha(raw(learn)),obstruction=OBSTRUCTION,
        current_verdict=verify['route'],
        proposal=dict(kind='reobservation',target_scope='observation_policy',
            observation_request='recheck_native_compiler_route_compatibility',
            expected_check=OBSTRUCTION,active_from_cycle=2,
            retain_missing_evidence=True,retain_counterevidence=True,
            future_only=True,active_now=False,execution_permission=False),
        authority=False,execution_permission=False)

def inputs(bridge):
    binding,lraw=qualified(bridge)
    m=manifest_bytes(bridge.store,bridge.pin)
    g=m['nodes'][ROOT_G]
    need(g['key']==OLD_KEY,'finite_old_root')
    oldraw=read_native(bridge.port,g)
    inv,archive=sources(bridge.owner)
    vd=native_descriptor(CYCLE,VERIFY_KEY,inv,archive)
    need(binding['cycle']['origin'] in codec.affected(inv['case_parents'],{vd['origin']}),
         'verify_ancestry')
    vraw=read_native(bridge.port,vd)
    old,verify,learn=map(json.loads,(oldraw,vraw,lraw))
    need(raw(old)==oldraw and raw(verify)==vraw and raw(learn)==lraw,'r11_input_canonical')
    sem=semantic(old,verify,learn)
    # No live credential is serialized. R10 binding is a source binding only.
    return dict(source_binding=binding,verify_binding=vd),dict(old_document=old,projection=sem),verify,learn

def fork_native(root,base_loop,verify,prior,sem,baseline):
    """Fork the finite synthetic fixture at Verify; native LearnStore commits
    and actual R7/R10 constructors rebuild all successor links."""
    from runtime import kuuos_learn_os_kernel_v0_1 as k
    from runtime.kuuos_learn_os_store_v0_1 import LearnStore
    from runtime.kuuos_learn_os_fixture_v0_1 import apply
    from run_generation import build_loop,assessment,construct,audit_generation,PASS
    from closed_loop_replay import audit_loop
    from research.minimal_core.integration.probe_learn_next_cycle_v9_r18 import replay,STEMS,surfaces
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_minimal_core_reassembly_v9_r17 as r17
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    p=sem['projection'];pd=dg(p)
    a=prior['abstraction_packet'];ch=prior['learning_challenge_packet'];delta=prior['learning_delta']
    observed=[]
    def prepare(*,root,learn_id,verify_state,learning_kind,target_scope,admissible=True):
        need(verify_state==verify and learning_kind=='reobservation' and
             target_scope=='observation_policy' and admissible,'r11_exact_verify_fork')
        store=LearnStore(root)
        s=store.initialize(k.build_initial_learn_state(learn_id=learn_id,verify_state=verify_state,now_ms=200000))
        ap=k.build_abstraction_packet(state=s,
            supported_pattern_digests=a['supported_pattern_digests'],
            failed_pattern_digests=a['failed_pattern_digests'],
            unresolved_pattern_digests=unique(a['unresolved_pattern_digests']+p['historical_row_digests']),
            counterevidence_digests=list(s['source_counterevidence_digests']),
            uncertainty_digest=a['uncertainty_digest'],
            residual_digest=dg([a['residual_digest'],pd]),scope_digest=a['scope_digest'],
            qi_process_history_digest=a['qi_process_history_digest'],
            abstraction_method_digest=dg(['historical-counterevidence-only',a['abstraction_method_digest'],pd]))
        s=apply(store,s,'abstract',{'abstraction_packet':ap},1)
        cp=k.build_learning_challenge_packet(state=s,
            alternative_explanation_digests=unique(ch['alternative_explanation_digests']+p['historical_row_digests']),
            anti_overgeneralization_test_digests=unique(ch['anti_overgeneralization_test_digests']+
                [dg(['historical_not_current_verification',p['current_verdict'],pd])]),
            distribution_shift_risk_digest=ch['distribution_shift_risk_digest'],
            observer_bias_risk_digest=ch['observer_bias_risk_digest'],
            negative_transfer_risk_digest=dg([ch['negative_transfer_risk_digest'],pd]))
        s=apply(store,s,'challenge',{'learning_challenge_packet':cp},2)
        d=k.build_learning_delta(state=s,learning_delta_id=learn_id+'-r11-delta',
            learning_kind='reobservation',target_scope='observation_policy',
            before_digest=delta['before_digest'],after_candidate_digest=dg(p['proposal']),
            change_rationale_digest=pd,
            applicability_condition_digest=dg([p['source_verify_sha256'],p['old_document_sha256'],'qualified_sources_only']),
            reversal_condition_digest=dg(['hold_on_revocation_or_context_loss',pd]),
            expiration_condition_digest=dg(['future_cycle_2_reobserve_before_any_activation',pd]))
        s=apply(store,s,'delta',{'learning_delta':d},3)
        # Reuse the original finite fixture risk bounds, not empirical risk
        # estimates; the candidate has no effectful step or activation.
        mr=prior['middle_way_report']
        risks={n:mr[n] for n in ('reification_risk','nihilistic_erasure_risk','overgeneralization_risk',
            'negative_transfer_risk','premature_activation_risk','scope_drift_risk')}
        report=k.build_middle_way_report(state=s,**risks,
            gate_method_digest=dg([mr['gate_method_digest'],'finite_reobservation',pd]))
        s=apply(store,s,'middle_way_gate',{'middle_way_report':report},4)
        observed.append(store)
        return store,s
    with patch('runtime.kuuos_learn_os_fixture_v0_1.prepared_gated_state',new=prepare):
        new,_=build_loop(root/'fork','inconclusive','INCONCLUSIVE','INDETERMINATE',
                         'reobservation','observation_policy')
    need(len(observed)==1 and new.upper==base_loop.upper and new.first_cycle==base_loop.first_cycle and
         new.act==base_loop.act and new.lower[:2]==base_loop.lower[:2] and
         new.mission.commits[:4]==base_loop.mission.commits[:4],'r11_unchanged_verify_prefix')
    need(new.lower[-1].initial.source==raw(verify)[:-1],'r11_verify_source_image')
    need(audit_loop(new)['status']==PASS,'r11_native_fork_audit')
    learned=json.loads(new.lower[-1].snapshot)
    need(learned['learning_delta_digest']!=prior['learning_delta_digest'] and
         learned['learning_delta']['change_rationale_digest']==pd and
         learned['learning_delta']['after_candidate_digest']==dg(p['proposal']) and
         learned['source_counterevidence_digests']==prior['source_counterevidence_digests'] and
         set(p['historical_row_digests'])<=set(learned['abstraction_packet']['unresolved_pattern_digests']) and
         learned['route']=='LEARNING_REOBSERVATION_CANDIDATE','r11_native_semantic_delta')
    spec=assessment(new,'reobserve',appeal=True)
    dest=root/'successor'
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r11_no_host')) as forbidden:
        w=construct(new,spec,dest)
        need(audit_generation(new,spec,seal(w))['status']==PASS,'r11_successor_audit')
        ns=r17.NAMES[:4]
        originals={n:core._new_store(n,dest/stem)[0] for n,stem in zip(ns,STEMS)}
        nxt=replay(originals,root/'replay',ns,{'DecisionOSWa->PlanOS':w['wa_activation']},core,path)
        need(all(nxt['states'][n]==w[stem]['snapshot'] for n,stem in zip(ns,STEMS)),'r11_native_replay')
        forbidden.assert_not_called()
    r=w['receipt'];old=json.loads(baseline)
    need(OBSTRUCTION in old['receipt']['old_native_obstructions'] and
         r['old_native_obstructions']==old['receipt']['old_native_obstructions'] and
         w['replan']['genesis']['source_learning_delta']==learned['learning_delta'] and
         w['replan']['genesis']['source_learn_state_digest']==learned['learn_state_digest'] and
         r['replan_basis_digest']!=old['receipt']['replan_basis_digest'] and raw(w)!=baseline and
         r['route']=='OBSERVATION_PLAN' and r['active_from_cycle']==2 and
         not r['authority_granted'] and not r['execution_permission'] and
         all(not step['effectful'] for step in w['plan']['snapshot']['steps']),'r11_changed_native_successor')
    g,ledger,snapshot=surfaces(observed[0])
    learned_doc=dict(genesis=json.loads(g),ledger=[json.loads(l) for l in ledger.splitlines()],
                     snapshot=json.loads(snapshot),assessment=spec)
    need(raw(learned_doc['genesis'])==g and
         b''.join(raw(l) for l in learned_doc['ledger'])==ledger and
         raw(learned_doc['snapshot'])==snapshot and learned_doc['snapshot']==learned,
         'r11_native_store_bytes')
    return learned_doc,w

def build(bridges,base_loop,store,work,baseline):
    bridges=tuple(bridges);a,b=bridges
    need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r11_shared_generation')
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={}
        for i,bridge in enumerate(bridges):
            binding,sem,v,l=inputs(bridge)
            need(raw(v)[:-1]==base_loop.lower[1].snapshot and
                 raw(l)[:-1]==base_loop.lower[2].snapshot,'r11_baseline_native_sources')
            learned,w=fork_native(Path(work)/str(i),base_loop,v,l,sem,baseline)
            need(inputs(bridge)==(binding,sem,v,l),'r11_reobserve_inputs')
            records={'semantic':raw(sem),'learn':raw(learned),'witness':raw(w)}
            entries[bridge.pin]=dict(binding=binding,roots={n:sha(z) for n,z in records.items()})
            docs.update({bridge.pin+'/'+n:('json',z) for n,z in records.items()})
        need(entries[a.pin]['roots']==entries[b.pin]['roots'] and
             entries[a.pin]['binding']!=entries[b.pin]['binding'],'r11_content_not_provenance')
        image=codec.pack(docs);original=raw(image)
        pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins)
        check=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(check,k,v['sha256'])==docs[k][1] for k,v in pins.items()),'r11_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),
            creation_sha256=sha(history),entries=entries,archive=json.loads(compact),
            archive_sha256=sha(compact),original_image_sha256=sha(original),distillation=report,
            source_bytes=sum(len(v[1]) for v in docs.values()),authority=False,execution_permission=False)
        pin=sha(raw(record));need(persist(store,record)==pin,'r11_persist')
        return pin,record

def read_product(bridge,store,pin,expected_witness):
    with current(bridge.owner,bridge.port) as (history,_,__):
        binding,sem,v,l=inputs(bridge)
        record=manifest_bytes(store,pin)
        need(record['schema']==SCHEMA and record['authority'] is False and record['execution_permission'] is False,'r11_schema')
        lines=history.splitlines()
        pos=[i for i,x in enumerate(lines) if sha(x)==record['creation_tip']]
        need(len(pos)==1 and sha(b'\n'.join(lines[:pos[0]+1])+b'\n')==record['creation_sha256'],'r11_creation_lineage')
        if bridge.pin not in record['entries']:raise Missing('NO_DATA:r11_binding')
        entry=record['entries'][bridge.pin]
        need(entry['binding']==binding and set(entry['roots'])=={'semantic','learn','witness'} and
             entry['roots']['witness']==expected_witness,'r11_entry_binding')
        image=distill.restore(raw(record['archive']),record['archive_sha256'],record['original_image_sha256'])
        restored={n:codec.unpack(image,bridge.pin+'/'+n,p) for n,p in entry['roots'].items()}
        need(restored['semantic']==raw(sem),'r11_current_semantics')
        learned=json.loads(restored['learn'])['snapshot'];w=json.loads(restored['witness'])
        need(learned['source_verify_state_digest']==v['verify_state_digest'] and
             learned['learning_delta']['change_rationale_digest']==dg(sem['projection']) and
             w['replan']['genesis']['source_learning_delta']==learned['learning_delta'] and
             not w['receipt']['execution_permission'] and not w['receipt']['authority_granted'],
             'r11_current_native_link')
        return restored
