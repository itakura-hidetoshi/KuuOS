"""R17 independent finite native-cycle reconciliation.

Rebuild original native stores independently of the R17 runtime/probe.
Decode R23 image using a separate reference walker. Compare all original
bytes and typed links, then reconcile saved and fresh normal/optimized
results. No live MemoryOS credential, next-cycle or formal descent claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict
from hashlib import sha256
import json
from pathlib import Path
import sys
import tempfile
from runtime import kuuos_minimal_core_v0_2 as core
from runtime import kuuos_lean_python_os_path_composition_v0_6 as path
from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt,validate_native_full_cycle_receipt
from runtime.kuuos_belief_os_types_v0_1 import sha
from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt

NAMES=('DecisionOS','DecisionOSPlural','DecisionOSWa','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS')
STEMS=('decision','plural','wa','plan','act','observe','verify','learn')
MARK='__r23_exact_ref__'
def need(ok,why):
    if not ok:raise ValueError(why)
def digest(x):return sha256(x).hexdigest()
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def read(p):
    raw=p.read_bytes();v=json.loads(raw);need(seal(v)+b'\n'==raw,'canonical:'+str(p));return v
def inv(p):
    return {x.relative_to(p).as_posix():digest(x.read_bytes()) for x in p.rglob('*') if x.is_file()}

def decode_image(image,docs):
    need(image['version']=='r23_exact_memory_image_v1' and set(image['roots'])==set(docs),'root_domain')
    objects=image['objects'];resolved={};visiting=set()
    def expand(x):
        if type(x) is list:return [expand(y) for y in x]
        if type(x) is not dict:return x
        if MARK not in x:return {k:expand(v) for k,v in x.items()}
        need(set(x)=={MARK},'reference_shape')
        k=x[MARK]
        need(type(k) is str and k in objects and k not in visiting,'reference_identity_or_cycle')
        if k not in resolved:
            visiting.add(k);v=expand(objects[k]);visiting.remove(k)
            need(digest(seal(v))==k,'object_sha256:'+k);resolved[k]=v
        return resolved[k]
    pins={}
    for k,original in docs.items():
        root=image['roots'][k];typ='jsonl' if k.endswith('.jsonl') else 'json'
        need(root['kind']==typ and root['sha256']==digest(original),'root_pin:'+k)
        v=expand(root['template'])
        reconstructed=(b''.join(seal(row)+b'\n' for row in v) if typ=='jsonl' else seal(v)+b'\n')
        need(reconstructed==original,'original_bytes:'+k);pins[k]=digest(reconstructed)
    need(set(resolved)==set(objects),'object_domain')
    return pins,len(resolved)

def run(repo,normal,optimized,out):
    saved=repo/'research/minimal_core/evidence/integration/reassembly-v9-r17-native-cycle-r2'
    receipt=json.loads((saved/'receipt.json').read_bytes());actual=inv(saved);actual.pop('receipt.json')
    need(actual==receipt['files'] and len(actual)==11,'all_11_sandbox_hashes')
    need(receipt['tested_head']=='9edb9e481dd1e9accd5896c34024b7d1af9e4cb6' and receipt['run_id']=='47958141161','sandbox_receipt_identity')
    expected=inv(saved/'normal')
    need(len(expected)==4 and expected==inv(saved/'optimized')==inv(normal)==inv(optimized),'all_four_deterministic_outputs')
    failure=repo/'research/minimal_core/evidence/integration/reassembly-v9-r17-failure-47957822471-1/r17-normal/edges.json'
    need(failure.read_bytes()==(normal/'edges.json').read_bytes(),'retained_R1_edges')
    with tempfile.TemporaryDirectory(prefix='r17-independent-original-') as tmp:
        root=Path(tmp);full=build_native_full_cycle_receipt(root)
        need(not validate_native_full_cycle_receipt(full),'original_receipt')
        states=full['native_artifacts'];docs={};initial={};terminal={};counts={}
        for i,(name,stem) in enumerate(zip(NAMES,STEMS)):
            store=core._new_store(name,root/stem if i<5 else root/'downstream'/stem)[0]
            g,l,s=(store.genesis_path.read_bytes(),store.ledger_path.read_bytes(),store.snapshot_path.read_bytes())
            docs[name+'/genesis.json']=g;docs[name+'/ledger.jsonl']=l;docs[name+'/snapshot.json']=s
            initial[name]=json.loads(g);terminal[name]=json.loads(s)
            need(store.recover()==terminal[name]==states[name],'native_recovery:'+name)
            rows=[json.loads(x) for x in l.splitlines()];counts[name]=len(rows)
            for ix,row in enumerate(rows):
                need(row['commit_index']==ix+1,'commit_index:'+name)
                if ix:need(row['predecessor_commit_digest']==rows[ix-1][stem+'_store_commit_digest'],'commit_chain:'+name)
        docs['BeliefOS/receipt.json']=seal(states['BeliefOSReceipt'])+b'\n'
        docs['native-cycle/receipt.json']=seal(full)+b'\n'
        need((normal/'native-cycle-receipt.json').read_bytes()==docs['native-cycle/receipt.json'],'full_original_receipt')
        wa=terminal['DecisionOSWa'];plan=initial['PlanOS']
        acts={'DecisionOSWa->PlanOS':build_replan_wa_activation_receipt(
                  state=wa,mission_cycle_phase='replan',mission_cycle_state_digest=plan['mission_cycle_state_digest'],
                  replan_receipt_digest=plan['replan_receipt_digest'],next_plan_basis_digest=plan['next_plan_basis_digest'],now_ms=50_000),
              'PlanOS->ActOS':build_plan_phase_activation_receipt(
                  state=terminal['PlanOS'],mission_cycle_phase='plan',
                  mission_cycle_state_digest=sha('native-full-cycle-plan-phase-state'),
                  plan_phase_receipt_digest=sha('native-full-cycle-plan-phase-receipt'),now_ms=80_000)}
        edges=[]
        for a,b in zip(NAMES,NAMES[1:]):
            key=a+'->'+b
            z=path.audit_typed_path({a:terminal[a],b:initial[b]},receipts={key:acts[key]} if key in acts else {},start=a,end=b)
            need(z.status==path.PASS and len(z.edge_audits)==1,'original_typed_edge:'+key)
            edges.append(dict(edge=key,status=z.status,violations=list(z.violations),missing=list(z.missing),audits=[asdict(v) for _,_,v in z.edge_audits]))
        edge_record=read(normal/'edges.json')
        need(edge_record==dict(status='SCOPED_R17_NATIVE_CYCLE_CHECKED',errors=[],missing=[],edges=json.loads(seal(edges))),'all_seven_edge_records')
        need(initial['DecisionOS']['source_belief_receipt_digest']==states['BeliefOSReceipt']['belief_gerbe_receipt_digest'],'belief_link')
        chain=('BeliefOS',)+NAMES
        closure={n:sorted(chain[i:]) for i,n in enumerate(chain)}
        im=read(normal/'memory-image.json');pins,objects=decode_image(im,docs)
        result=read(normal/'result.json')
        need(result['root_sha256']==pins and result['exact_restored_roots']==len(pins)==26,'root_reconciliation')
        need(result['native_event_counts']==counts and result['native_events']==sum(counts.values())==52,'native_event_reconciliation')
        need(result['shared_objects']==objects==99 and result['original_bytes']==sum(map(len,docs.values()))==429661 and result['compact_bytes']==len((normal/'memory-image.json').read_bytes())==269815,'size_reconciliation')
        need(result['explicit_causal_closure']==closure,'causal_reconciliation')
        need(result['controls']==[['missing_tip','NO_DATA','NO_DATA'],['wrong_tip','BLOCKED','BLOCKED'],['missing_activation','NO_DATA','NO_DATA'],['empty_activation','NO_DATA','NO_DATA'],['contradictory_activation','BLOCKED','BLOCKED']],'actual_replayed_controls')
        need(all(receipt[k]==result[k] for k in result),'sandbox_summary_binding')
        need(all(result[k] is False for k in ('authority','execution_permission','full_integration','global_atomicity','global_revocation_certified','formal_descent','source_retirement','learn_next_cycle_connected','memoryos_live_read_authority_connected','self_organization_connected','all_stage_operational_connections_certified')),'no_promotion')
        rec=dict(status='SCOPED_REASSEMBLY_V9_R17_INDEPENDENT_PASS',saved_evidence_files=11,deterministic_files=4,
                 native_stores=8,native_events=52,typed_edges=7,original_bytes=429661,compact_bytes=269815,
                 exact_restored_roots=26,shared_objects=99,root_sha256=pins,native_event_counts=counts,
                 all_original_native_bytes_reconciled=True,independent_decoder=True,causal_closure=closure,
                 R1_failure_retained=True,R16_independent_pending=True,authority=False,execution_permission=False,full_integration=False)
        with out.open('xb') as f:f.write(seal(rec)+b'\n')
        print(rec['status'],flush=True)
if __name__=='__main__':run(*(Path(x) for x in sys.argv[1:]))
