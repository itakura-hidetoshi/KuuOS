"""R21 R21 live evidence-bound learning through the existing core owner.
The fixed R20 learning product is a candidate, not live authority. Its
consumption requires the actual R9/R16 live read boundary, same owner
generation and context, and an explicit finite future research-cycle request.
Historical records, native mission graph and production authority remain
unchanged. No exported ticket grants host, tool, or execution permission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from pathlib import Path
from hmac import digest,compare_digest
import json,secrets

from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,Bridge
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

RECEIPT_BLOB='fda6799999f64bd9d32effd470bd5ea0fc2ad9f6'
RECEIPT_SHA256='bae0aac51eef3a2e164242308bb2a5f24b13c0cd52be0bb9963bdeb74ea30af0'
RECEIPT_HEAD='e09da605021b907e0eaccc9e889e629a86a5bdc2'
KEYS=('admission','verification','belief','learning')
SCHEMA='r21-r21-live-evidence-learning-v1'

class LiveLearningHold(ValueError):pass
def need(ok,why):
    if not ok:raise LiveLearningHold(why)

@dataclass(frozen=True)
class Certified:
    source:r20.BoundSource
    receipt:bytes
    admission:bytes
    verification:bytes
    belief:bytes
    learning:bytes

@dataclass(frozen=True)
class LiveR16:
    chain:tuple
    adapter_store:Path
    adapter_pin:str
    adapter_expected:str
    product_store:Path
    product_pin:str
    product_expected:str
    contract:bytes
    mission:bytes

def _fixed(cert):
    need(type(cert) is Certified and type(cert.receipt) is bytes and
         all(type(getattr(cert,k)) is bytes for k in KEYS),'r21_fixed_type')
    need(h(cert.receipt)==RECEIPT_SHA256 and r19.blob(cert.receipt)==RECEIPT_BLOB,'r21_R20_receipt_pin')
    r=json.loads(cert.receipt)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R20_INDEPENDENT_PASS' and
         r['run_id']=='48188071273' and r['tested_head']=='2089178d1fe0f71d7794c9b21efd4e1e50b16877' and
         r['independent_runner_certified'] is True and r['sandbox_outputs_exact'] is True and
         r['independent_retained_refusals']==184 and r['independent_additional_refusals']==112 and
         r['independent_post_admission_fault_tests']==16 and r['no_learning_on_refusal'] is True and
         r['active_from_cycle']==4 and r['future_only'] is True and r['active_now'] is False and
         len(r['files'])==150 and all(r[k] is False for k in FLAGS),'r21_R20_receipt_scope')
    ep=cert.source.endpoint
    rows=[x for x in r['bindings'] if (x['mode'],x['manifest'])==(ep.mode,ep.binding)]
    need(len(rows)==1,'r21_fixed_binding')
    row=rows[0]
    docs={}
    for k in KEYS:
        b=getattr(cert,k);d=h(b);v=json.loads(b)
        need(raw(v)==b and d==row[k+'_pin'] and all(v[f] is False for f in FLAGS) and
             all(r['files'].get(f'r21-r20-independent-{kind}/{ep.mode}/{ep.binding}/{k}.json')==d
                 for kind in ('normal','optimized')),'r21_fixed_member:'+k)
        docs[k]=v
    adm=r20.admit(cert.source,cert.source.observations)
    ctx=r19.context(ep);v=docs['verification'];l=docs['learning'];b=docs['belief']
    need(raw(adm)==cert.admission and row['source_receipt_pin']==h(cert.source.receipt) and
         row['historical_observation_pin']==h(cert.source.observations) and
         l['source_endpoint']==ctx and l['source_parent_learning_pin']==h(cert.source.learning) and
         l['source_admission_pin']==h(cert.admission) and l['source_verification_pin']==h(cert.verification) and
         l['source_belief_pin']==h(cert.belief) and l['condition']=='caller_metadata_is_not_authenticated_observation' and
         l['active_from_cycle']==4 and l['future_only'] is True and l['active_now'] is False and
         l['past_records_changed'] is False and v['admission_pin']==h(cert.admission) and
         v['actual_reobservation_pin']==h(cert.source.observations) and v['new_gate_refused'] is True and
         v['challenged_metadata_not_observed'] is True and b['replay_exact'] is True and
         b['source_belief_pin']==pin(json.loads(cert.source.belief)['snapshot']),
         'r21_R20_evidence_relation')
    return docs

def load_certified(source,receipt,admission,verification,belief,learning):
    cert=Certified(source,receipt,admission,verification,belief,learning);_fixed(cert);return cert

def _scope(cert,bridge,live,cycle,history,ready):
    need(type(bridge) is Bridge and type(live) is LiveR16,'r21_live_type')
    docs=_fixed(cert);ep=cert.source.endpoint;g=json.loads(ep.genesis_bytes)
    need(bridge.pin==ep.binding and live.product_pin==g['context']['parent_product'] and
         live.product_expected==g['source_roots']['learning'] and
         h(live.contract)==r19.CONTRACT_PIN and h(live.mission)==r19.MISSION_PIN,'r21_live_source_binding')
    need(type(cycle) is int and cycle==docs['learning']['active_from_cycle']==4,'r21_future_cycle_scope')
    need(bridge.owner.worker.process.is_alive(),'r21_worker_not_alive')
    tip=ready['r5']['unified_tip']
    need(tip==bridge.owner.authority.tip and tip==h(history.splitlines()[-1]),'r21_current_tip')
    return dict(schema=SCHEMA,mode=ep.mode,binding=bridge.pin,requested_research_cycle=cycle,
        parent_R16_product_pin=live.product_pin,R20_independent_receipt_pin=RECEIPT_SHA256,
        fixed_learning_pin=h(cert.learning),fixed_verification_pin=h(cert.verification),
        fixed_belief_pin=h(cert.belief),current_history_sha256=h(history),current_tip=tip,
        current_term=ready['state']['term'],current_cycle_point=ready['cycle']['point'],
        future_eligibility_only=True,native_cycle4_activated=False,active_now=False,**FLAGS)

def _read_live(cert,bridge,live):
    ep=cert.source.endpoint;g=json.loads(ep.genesis_bytes)
    data=r16.read_product(bridge,live.chain,live.adapter_store,live.adapter_pin,live.adapter_expected,
        json.loads(live.contract),json.loads(live.mission),live.product_store,live.product_pin,live.product_expected)
    need(set(data)==set(g['source_roots']) and all(h(b)==g['source_roots'][k] for k,b in data.items()),
         'r21_live_R16_roots')
    inputs=dict(data,contract=live.contract,mission=live.mission)
    r20._inputs(cert.source,inputs)
    return inputs

class Boundary:
    """Research-only live read capability.
    It cannot mint a mission transition. HMAC tickets are incarnation-local,
    never retained in the content-addressed durable research evidence.
    """
    def __init__(self,cert):
        _fixed(cert);self._cert=cert;self._secret=secrets.token_bytes(32)

    def _ticket(self,body):
        return dict(body=body,mac=digest(self._secret,raw(body),'sha256').hex())

    def _check_ticket(self,ticket,body):
        need(type(ticket) is dict and set(ticket)=={'body','mac'} and type(ticket['mac']) is str and
             type(ticket['body']) is dict and raw(ticket['body'])==raw(body) and
             compare_digest(ticket['mac'],self._ticket(body)['mac']),'r21_stale_or_wrong_live_ticket')

    def issue(self,bridge,live,cycle):
        with current(bridge.owner,bridge.port) as (history,_,ready):
            body=_scope(self._cert,bridge,live,cycle,history,ready)
            _read_live(self._cert,bridge,live)
            return self._ticket(body)

    def _record(self,body,docs):
        return dict(schema='r21-r21-live-research-learning-record-v1',scope=body,
            outputs={k:h(raw(v)) for k,v in docs.items()},
            future_eligible_in_requested_research_cycle=True,live_source_revalidated=True,
            actual_reobservation_required_at_materialization=True,retained_not_authority=True,
            active_now=False,native_cycle4_activated=False,**FLAGS)

    def materialize(self,bridge,live,cycle,ticket,directory):
        with current(bridge.owner,bridge.port) as (history,_,ready):
            body=_scope(self._cert,bridge,live,cycle,history,ready)
            self._check_ticket(ticket,body)
            inputs=_read_live(self._cert,bridge,live)
            docs=r20.learn(self._cert.source,inputs,self._cert.source.observations)
            need(set(docs)==set(KEYS) and all(raw(docs[k])==getattr(self._cert,k) for k in KEYS),
                 'r21_actual_R20_reobservation')
            # No owner policy or history update can interleave with this
            # materialization: the existing owner gate is still held.
            with current(bridge.owner,bridge.port) as (after,_,fresh):
                need(_scope(self._cert,bridge,live,cycle,after,fresh)==body and
                     _read_live(self._cert,bridge,live)==inputs,'r21_post_learning_live_reobservation')
            record=self._record(body,docs);p=pin(record);directory=Path(directory);path=directory/(p+'.json')
            need(directory.is_dir() and not directory.is_symlink(),'r21_record_directory')
            if path.exists() or path.is_symlink():
                need(path.is_file() and not path.is_symlink() and path.read_bytes()==raw(record),'r21_retained_record_bytes')
                status='REPLAYED'
            else:
                need(persist(directory,record)==p,'r21_record_persist')
                status='MATERIALIZED'
            return dict(status=status,record_pin=p,record=record)

    def read_retained(self,bridge,live,cycle,ticket,directory,record_pin):
        with current(bridge.owner,bridge.port) as (history,_,ready):
            body=_scope(self._cert,bridge,live,cycle,history,ready)
            self._check_ticket(ticket,body)
            _read_live(self._cert,bridge,live)
            docs=_fixed(self._cert);record=self._record(body,docs)
            need(record_pin==pin(record),'r21_retained_scope')
            directory=Path(directory);path=directory/(record_pin+'.json')
            need(directory.is_dir() and not directory.is_symlink() and path.is_file() and not path.is_symlink() and
                 path.read_bytes()==raw(record),'r21_retained_record_bytes')
            return raw(record)
