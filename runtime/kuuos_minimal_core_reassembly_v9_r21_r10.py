"""R21 R10 candidate: qualified derived learning, working set and distillation.
Finite R18 fixture only. The old-domain root is an explicit eligibility
dependency, NOT a demonstrated semantic learning input. No policy adoption,
historical authority restoration, host invocation or source retirement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import replace
import json
from pathlib import Path
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import (
    current, manifest_bytes, read_native, ROOT_C, ROOT_G)
from bound_archive import Held, Missing, need, seal, sha
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r10-derived-learning-v1'
VIEW='view/cycle-combined'
KEYS=('source-inconclusive/LearnOS/snapshot.json',
      'next-inconclusive-reobserve/source/learn.json')
def raw(x):
    return seal(x)+b'\n'

def qualified(bridge):
    """Caller retains current() gate; real read of both explicit parents."""
    view=bridge.read(VIEW,bridge.validate(VIEW))
    m=manifest_bytes(bridge.store,bridge.pin)
    c=m['nodes'][ROOT_C];g=m['nodes'][ROOT_G]
    if c['key'] not in KEYS:
        raise Held('HOLD:unsupported_native_learning_binding')
    learn=read_native(bridge.port,c)
    need(raw(json.loads(learn))==learn,'r10_canonical_learn')
    # Bridge already actually read the old-domain parent. Keep its binding,
    # not a fabricated conversion of old-domain bytes into LearnOS evidence.
    return dict(manifest=bridge.pin,view=VIEW,view_sha256=sha(view),
                cycle=c,grave=g,old_semantic_input=False),learn

def build(bridges,loop,store,work,expected):
    """Re-use native R10 generator (R18 path) under the R9 transition gate."""
    from run_generation import assessment,construct,audit_generation,PASS
    from closed_loop_replay import audit_loop
    from research.minimal_core.integration.probe_learn_next_cycle_v9_r18 import replay,STEMS
    from runtime import kuuos_minimal_core_v0_2 as core
    from runtime import kuuos_minimal_core_reassembly_v9_r17 as r17
    from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
    from unittest.mock import patch
    bridges=tuple(bridges)
    need(len(bridges)==2 and len({b.pin for b in bridges})==2,'r10_binding_domain')
    first=bridges[0];owner=first.owner;port=first.port
    need(all(b.owner is owner and b.port is port for b in bridges),'r10_single_generation')
    with current(owner,port) as (history,_,ready):
        entries={};docs={};witnesses=[]
        for i,b in enumerate(bridges):
            binding,learn=qualified(b)
            # Reconstruct the existing typed historical witness with the actual
            # qualified bytes, not with the manifest's descriptor JSON.
            if learn!=loop.lower[-1].snapshot+b'\n':
                raise Held('HOLD:native_learn_witness_mismatch')
            bound=replace(loop,lower=loop.lower[:-1]+(
                replace(loop.lower[-1],snapshot=learn[:-1]),))
            need(audit_loop(bound)['status']==PASS,'r10_source_loop')
            spec=assessment(bound,'reobserve',appeal=True)
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',
                       side_effect=AssertionError('R21_R10_no_host')) as forbidden:
                dest=Path(work)/('next-'+str(i))
                w=construct(bound,spec,dest)
                checked=audit_generation(bound,spec,seal(w))
                # R18's actual common native writer and typed-edge replay.
                ns=r17.NAMES[:4]
                originals={n:core._new_store(n,dest/stem)[0]
                           for n,stem in zip(ns,STEMS)}
                nxt=replay(originals,Path(work)/('replay-'+str(i)),ns,
                           {'DecisionOSWa->PlanOS':w['wa_activation']},core,path)
                need(all(nxt['states'][n]==w[stem]['snapshot']
                         for n,stem in zip(ns,STEMS)),'r10_successor_store_binding')
                need(all(not v['effectful'] for v in nxt['states']['PlanOS']['steps']),
                     'r10_no_effectful_successor')
                forbidden.assert_not_called()
            state=json.loads(learn);r=w['receipt'];p=w['replan']['genesis']
            need(checked['status']==PASS and checked['receipt']==r,'r10_native_generation')
            need(p['source_learn_state_digest']==state['learn_state_digest'] and
                 p['source_learning_delta_digest']==state['learning_delta_digest'] and
                 p['source_learning_delta']==state['learning_delta'],'r10_native_learning_link')
            need(r['route']=='OBSERVATION_PLAN' and r['active_from_cycle']==2 and
                 not r['authority_granted'] and not r['execution_permission'],'r10_future_only')
            need(raw(w)==expected,'r10_fixed_R18_witness_bytes')
            need(qualified(b)==(binding,learn),'r10_reobserved_binding')
            pins={}
            for label,data in (('learn',learn),('witness',raw(w)),('assessment',raw(spec))):
                k=b.pin+'/'+label
                docs[k]=('json',data);pins[label]=sha(data)
            entries[b.pin]=dict(binding=binding,roots=pins)
            witnesses.append(raw(w))
        need(witnesses[0]==witnesses[1] and
             entries[bridges[0].pin]['binding']['cycle']['identity']!=
             entries[bridges[1].pin]['binding']['cycle']['identity'],'r10_distinct_provenance')
        # Existing exact codec + dictionary distiller. Aliases keep their own
        # addresses and source bindings even when every content byte agrees.
        image=codec.pack(docs);original=raw(image)
        inventory={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,inventory)
        restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,v['sha256'])==docs[k][1]
                 for k,v in inventory.items()),'r10_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),
                    creation_sha256=sha(history),entries=entries,
                    archive=json.loads(compact),archive_sha256=sha(compact),
                    original_image_sha256=sha(original),distillation=report,
                    source_bytes=sum(len(v[1]) for v in docs.values()),
                    authority=False,execution_permission=False)
        pin=sha(raw(record))
        try:
            need(persist(store,record)==pin,'r10_persist')
        except FileExistsError:
            need(manifest_bytes(store,pin)==record,'r10_existing')
        return pin,record

def read_product(bridge,store,pin,expected_pin):
    """No stored credential: every use rechecks live lineage and parents."""
    with current(bridge.owner,bridge.port) as (history,_,__):
        binding,learn=qualified(bridge)
        r=manifest_bytes(store,pin)
        need(r.get('schema')==SCHEMA and r.get('authority') is False and
             r.get('execution_permission') is False,'r10_record_schema')
        lines=history.splitlines()
        matches=[i for i,l in enumerate(lines) if sha(l)==r.get('creation_tip')]
        need(len(matches)==1,'r10_creation_lineage')
        prefix=b'\n'.join(lines[:matches[0]+1])+b'\n'
        need(sha(prefix)==r['creation_sha256'],'r10_creation_prefix')
        e=r['entries'].get(bridge.pin)
        if e is None:raise Missing('NO_DATA:derived_learning_binding')
        need(e['binding']==binding,'r10_entry_binding')
        need(set(e['roots'])=={'learn','witness','assessment'} and
             e['roots']['learn']==sha(learn) and e['roots']['witness']==expected_pin,
             'r10_root_pins')
        compact=raw(r['archive'])
        image=distill.restore(compact,r['archive_sha256'],r['original_image_sha256'])
        root=lambda k:codec.unpack(image,bridge.pin+'/'+k,e['roots'][k])
        need(root('learn')==learn,'r10_live_learn_exact')
        return root('witness')

def organization(previous,eligibility,label):
    """Actual bounded R19 supervisor; eligibility is observed, not granted."""
    from runtime.kuuos_self_organization_types_v0_78 import (
        StructureState,ObservationContext,SelfOrganizationPolicy,NO_CHANGE,cycle_receipt_digest)
    from runtime.kuuos_self_organization_supervisor_v0_78 import (
        run_bounded_self_organization,bounded_supervisor_receipt_digest)
    protected={'authority_granted':0.,'archive_retained':1.,'root_count':6.}
    names=sorted(eligibility)
    target=dict(protected,**{'binding/'+k:float(eligibility[k]) for k in names})
    if previous is None:
        start=dict(protected,**{'binding/'+k:1. for k in names})
        previous=StructureState(0,tuple(sorted(start.items())),tuple(sorted(protected)))
    ctx=ObservationContext(label,tuple(sorted(target.items())),
                           tuple((k,1.) for k in sorted(target)))
    policy=SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,))
    final,cycles,sup=run_bounded_self_organization(label,previous,ctx,(ctx,),ctx,policy,16)
    need(final.values==target and cycles[-1].status==NO_CHANGE,'r10_context_convergence')
    need(sup.receipt_digest==bounded_supervisor_receipt_digest(sup) and
         sup.initial_state_digest==previous.digest and sup.final_state_digest==final.digest and
         not sup.external_approval_required and not sup.unbounded_execution_allowed and
         not sup.host_state_write_performed,
         'r10_supervisor_scope')
    tip=previous.digest
    for c in cycles:
        need(c.receipt_digest==cycle_receipt_digest(c) and c.source_state_digest==tip and
             not c.authority_widening_performed and not c.host_state_write_performed,
             'r10_cycle_receipt')
        tip=c.final_state_digest
    need(tip==final.digest,'r10_cycle_chain')
    return final,dict(context=ctx.to_dict(),source=previous.to_dict(),final=final.to_dict(),
                      cycles=[c.to_dict() for c in cycles],supervisor=sup.to_dict())
