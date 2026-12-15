"""KuuOS Central Core Native, current-root bounded cold start and restart.
Copyright Hidetoshi Itakura / 板倉英俊. Research fixtures only. No production grant.
"""
import hashlib, importlib, json, os, subprocess, sys, tempfile
from pathlib import Path
from unittest.mock import patch

MAIN = '14dd07719ec61e30b3207f0438999bfd8fa624d8'
MANIFESTS = {
  "docs/KUUOS_CENTRAL_CORE_NATIVE_R64_R65_CANDIDATE.json": "5b353dedea054d75cd20815ee9439622e2da4b1f",
  "docs/KUUOS_CENTRAL_CORE_NATIVE_R37_R60_CANDIDATE.json": "fc693c912d165c9b6f142afbf4dd59eea7dca331",
  "docs/KUUOS_CENTRAL_CORE_NATIVE_R61_R63_CANDIDATE.json": "84a9e4fc6f698887747a588270c00fc7e2b7385c",
  "docs/KUUOS_MINIMAL_CORE_NATIVE_V0_22_R36_CANDIDATE.json": "b7a58912858de5defc2ea70c95abb360ed9d39d0"
}
EXTRA = {
  "runtime/kuuos_act_os_fixture_v0_1.py": "dbb1bc7426172f98d41ebc38186be16ef6199808",
  "runtime/kuuos_act_os_kernel_v0_1.py": "db91d45cefd8982309f4a8d58e792f0df0c2c5d4",
  "runtime/kuuos_act_os_store_v0_1.py": "24ebc89667c493498926e8d03bb21f952f448cce",
  "runtime/kuuos_act_os_types_v0_1.py": "6894f380cfbeee008610cf93d5357daac38e93cc",
  "runtime/kuuos_autonomous_mission_cycle_kernel_v0_21.py": "3fb7f458be375fda91550d75a75de59c560ef9b7",
  "runtime/kuuos_autonomous_mission_cycle_store_v0_21.py": "57409a4e21ca82bfe9323fec82c161ad7ebc92c0",
  "runtime/kuuos_autonomous_mission_cycle_types_v0_21.py": "7fd09e5bcee73965397477f94fadba469ee63c25",
  "runtime/kuuos_belief_os_types_v0_1.py": "32eac0fa0b1cb52a999f0a17e67015905a541ba7",
  "runtime/kuuos_context_gauge_atlas_types_v0_13.py": "938906e86613b290818c1715b531b312bfb4fcfa",
  "runtime/kuuos_cooperative_execution_supervisor_bundle_v0_16.py": "722f50451943b33d4bdd4865bed3d5eca3276629",
  "runtime/kuuos_cooperative_execution_supervisor_command_apply_v0_16.py": "d39c98c2d9c8f694b02c16634a425aefb571c40d",
  "runtime/kuuos_cooperative_execution_supervisor_command_revision_v0_16.py": "5a29f30b83ce1151706285c9a16d202add683bf4",
  "runtime/kuuos_cooperative_execution_supervisor_command_store_v0_16.py": "0355e212aef67515fd07d59dfe5cb8250de26b28",
  "runtime/kuuos_cooperative_execution_supervisor_command_v0_16.py": "1b452bdcb88ef0e63ceb3557e62835d71ed2d726",
  "runtime/kuuos_cooperative_execution_supervisor_handoff_v0_16.py": "115f1a6972ce5a4663e9b03b6c3cf193c02bdfb6",
  "runtime/kuuos_cooperative_execution_supervisor_job_v0_16.py": "84460b7cdde00044a58eef7f085ad56f7e6d7ed5",
  "runtime/kuuos_cooperative_execution_supervisor_receipts_v0_16.py": "048c25b2a9af18c8668fa898e3715d78e0047e6c",
  "runtime/kuuos_cooperative_execution_supervisor_registry_v0_16.py": "9270f3870aad0a3fafca4d18de12dfa1b384137f",
  "runtime/kuuos_cooperative_execution_supervisor_slice_result_v0_16.py": "2df8e8ba2d7f01444defdc615308f7b36b4ca187",
  "runtime/kuuos_cooperative_execution_supervisor_slice_v0_16.py": "9eb3191e58ef6bfcdde646d35fdff100b50041fe",
  "runtime/kuuos_cooperative_execution_supervisor_step_execute_v0_16.py": "914728582abba06631cc0157db7784841ca157c0",
  "runtime/kuuos_cooperative_execution_supervisor_step_precheck_v0_16.py": "2fb286c549790917aa29296dbbc7c41a69bb8fd1",
  "runtime/kuuos_cooperative_execution_supervisor_types_v0_16.py": "0d5db8bd890d768466d768dd5d4a2a01badf978b",
  "runtime/kuuos_cooperative_execution_supervisor_v0_16.py": "8023d3d7400f379aa4f3d6175a68fed95d209064",
  "runtime/kuuos_cooperative_execution_supervisor_worker_v0_16.py": "41bb925716c4a8a4da01b85eaceec51facd7778d",
  "runtime/kuuos_cooperative_host_adapter_idempotent_tick_v0_17.py": "d0b10d202c24d256aa893b5778fc844e71e3c8da",
  "runtime/kuuos_cooperative_host_adapter_io_v0_17.py": "41ac7c50d8cd4913d41988dae6cc1d563cad0bfc",
  "runtime/kuuos_cooperative_host_adapter_license_v0_17.py": "1701fc1a802ed1fa3c630e71f735ddbf3e343d33",
  "runtime/kuuos_cooperative_host_adapter_projection_v0_17.py": "94ebae36cda5d0d4c4598a68fed0409e638b0288",
  "runtime/kuuos_cooperative_host_adapter_tick_v0_17.py": "ce97b8ba695c877fb8851dc2526892c994865f1c",
  "runtime/kuuos_cooperative_host_adapter_types_v0_17.py": "cd8706c47f1fe63c2347e7faf9669e2eecfb01b9",
  "runtime/kuuos_cooperative_host_adapter_v0_17.py": "189a3a88c26337feb74522331df99ed9501fec19",
  "runtime/kuuos_decision_os_kernel_v0_1.py": "7fbe347c0ae22f7efea0cb0147f1e1934ee743d4",
  "runtime/kuuos_decision_os_phase_v0_1.py": "5d596f0362d032d4ca4c08608cd2546744564159",
  "runtime/kuuos_decision_os_plural_kernel_v0_2.py": "fd7a336640c5f25e6596be5ec29ec36ff7fce03d",
  "runtime/kuuos_decision_os_plural_store_v0_2.py": "45fb12e558c5ee6c442e4806022f2677c8ce777e",
  "runtime/kuuos_decision_os_plural_types_v0_2.py": "2fa6dced94e4cf296ff8243c6101e343807385da",
  "runtime/kuuos_decision_os_state_v0_1.py": "80ea719c2a77fb30cef488fe5f9f1f9ae597991a",
  "runtime/kuuos_decision_os_store_v0_1.py": "7ddcc08cc7f3d4a6e274ff0406805ef632457931",
  "runtime/kuuos_decision_os_types_v0_1.py": "7a8432fad3eca3d04ac14e17cc4178833fd3c9aa",
  "runtime/kuuos_decision_os_wa_kernel_v0_3.py": "0ebc222ac5c73da86fea8c4e09f03782f84314b3",
  "runtime/kuuos_decision_os_wa_state_v0_3.py": "b0e6ea237d14f3b41e7cd2caf9cc1813d0918734",
  "runtime/kuuos_decision_os_wa_store_v0_3.py": "7cd55ee49358df4e1b4e048195b258fd7bdd612b",
  "runtime/kuuos_decision_os_wa_types_v0_3.py": "9c1a67003adf61b340c3ff5a8266706fd3ea19d7",
  "runtime/kuuos_delayed_credit_multihorizon_types_v0_11.py": "8b110f050ddab942d9b2d3045f27d1cac6f601a2",
  "runtime/kuuos_gauge_field_self_organization_types_v0_60.py": "8d9e200ca7bd646cb994178cf3c222e7e15c02e7",
  "runtime/kuuos_horizon_gauge_arbitration_types_v0_12.py": "a93adee51ea601ab0fa8b02d3a2f0a394a602994",
  "runtime/kuuos_lean_python_checked_transition_v0_10.py": "5559bd9ca0e22ebc7809522e886188d9f61bc51b",
  "runtime/kuuos_lean_python_contract_bridge_v0_1.py": "f6c3f570a996f9fc6c65f026b2fb001ae03c0097",
  "runtime/kuuos_lean_python_decision_plan_handoff_v0_3.py": "139afc7671c6c2b15a1f8bb7fc76569a616af7e9",
  "runtime/kuuos_lean_python_lineage_handoff_v0_2.py": "7cfa1037b4316fa7c646da0b2e678ac3231a0d4c",
  "runtime/kuuos_lean_python_mediator_transition_v0_12.py": "e096451961294dc5b42b3fe4b96dfcc4104ece7b",
  "runtime/kuuos_lean_python_os_path_composition_v0_6.py": "068158c2e4f90f5040f83504218e60752a5472ed",
  "runtime/kuuos_lean_python_os_registry_v0_5.py": "7bb5e7cf2e0fea1a14029a00301708604510b371",
  "runtime/kuuos_lean_python_plan_act_admission_v0_4.py": "8461d905eb22a45958a3cfe459b4e995eacf1585",
  "runtime/kuuos_learn_os_fixture_v0_1.py": "b1e97bda4c4d27a01cbe882c2aafc1bae9bbe0b0",
  "runtime/kuuos_learn_os_kernel_v0_1.py": "8eeaf80af8522df2dc99a1df546b3145aafa2612",
  "runtime/kuuos_learn_os_store_v0_1.py": "1a462212f9488c2b3dc2ca2ec96efcd7a20e0713",
  "runtime/kuuos_learn_os_types_v0_1.py": "3e74b2e672064c435ff785e03ea85b8c6ab5f5eb",
  "runtime/kuuos_minimal_core_v0_1.py": "0fa39454998d055c64fcc9c661933f90fa850f48",
  "runtime/kuuos_mission_contract_types_v0_20.py": "08546c89faf223abc0d21f0504c02ab2fc481a47",
  "runtime/kuuos_mission_io_v0_20.py": "55b76cf306258ef11a0ed0830202229e130bebbf",
  "runtime/kuuos_mission_lifecycle_v0_20.py": "0f6c2da1fca670a12c6e675fa8ac16f238a92bf6",
  "runtime/kuuos_mission_state_v0_20.py": "36eef4bbdd71a2d29e90cfc75f1a9bf914e962a5",
  "runtime/kuuos_observation_belief_state_kernel_v0_21.py": "bd28f7f98ef0bafc767603b96ce2a893a09268bc",
  "runtime/kuuos_observe_os_fixture_v0_1.py": "ad0609912425eee789bf7cbf40440566069d7856",
  "runtime/kuuos_observe_os_kernel_v0_1.py": "670b205f975149cacc3d6a82c3f27edcded8c4ca",
  "runtime/kuuos_observe_os_store_v0_1.py": "7c6433b04fe83da4ac669a93d85f447591117897",
  "runtime/kuuos_observe_os_types_v0_1.py": "2bed5ca44ad3de69daa0ac0d2cc3c462ea30c0c9",
  "runtime/kuuos_plan_os_kernel_v0_1.py": "6942b32353b476fe8848d39c548d3cd2fe93ccff",
  "runtime/kuuos_plan_os_next_cycle_kernel_v0_3.py": "298b51bd691ed29abec083d418f5844804f2ea7b",
  "runtime/kuuos_plan_os_next_cycle_store_v0_3.py": "471977d4308688a9068b713450bd5abe0c2a8811",
  "runtime/kuuos_plan_os_next_cycle_types_v0_3.py": "dd2baa516d2465136aa646a7d87e46c5a66a5d2a",
  "runtime/kuuos_plan_os_replan_fixture_v0_2.py": "6ad60729f47196b6134d71264df1824c0b269c83",
  "runtime/kuuos_plan_os_replan_kernel_v0_2.py": "bfdebd36e3c847034904faa6d1be0c1c93a72230",
  "runtime/kuuos_plan_os_replan_store_v0_2.py": "643a05ca672b2deea3b5af494e3b1ea3b3d349ff",
  "runtime/kuuos_plan_os_replan_types_v0_2.py": "565931d46c8c4a17608fc6c95fef998f4b7884e2",
  "runtime/kuuos_plan_os_state_v0_1.py": "20ebe52c2d8696281968fb4870f1904c976dac37",
  "runtime/kuuos_plan_os_store_v0_1.py": "106a4adae2750bc543786c1ff36cd746a4d838d4",
  "runtime/kuuos_plan_os_types_v0_1.py": "fa3945092610c38d748342e0c7aba1c7cebf08dc",
  "runtime/kuuos_resumable_execution_handoff_bundle_v0_15.py": "2cc6c8993ebbc7b6203c5d2c440e05116f13339f",
  "runtime/kuuos_resumable_execution_handoff_checkpoint_v0_15.py": "7c1939961cb6a1367661e0f07ab5d6bf028d8f48",
  "runtime/kuuos_resumable_execution_handoff_core_v0_15.py": "420d3630c78f2eb901bf22c27c6a7d2055c5fb39",
  "runtime/kuuos_resumable_execution_handoff_feedback_v0_15.py": "1e84f6e2b24ebabfe5b1389c9706fe8d6da92cf3",
  "runtime/kuuos_resumable_execution_handoff_model_v0_15.py": "bf26ced75f7c17c065822d35ac16804c76c96f2c",
  "runtime/kuuos_resumable_execution_handoff_queue_v0_15.py": "fab3a81b3f9ea75698140601311c2d2219c709c6",
  "runtime/kuuos_resumable_execution_handoff_ticket_v0_15.py": "f53d5e37f2660fe333606d95af855e6b04d87c82",
  "runtime/kuuos_resumable_execution_handoff_types_v0_15.py": "f83a58221d0fcd349faf90284b75c2a4a87527d3",
  "runtime/kuuos_resumable_execution_handoff_v0_15.py": "798a466391279da97fd0c1e8adbdcf71394513d9",
  "runtime/kuuos_runtime_daemon_active_inference_kernel_v0_1.py": "0a4fb49089f6a0ff74a88abb4e8a1242214510a1",
  "runtime/kuuos_self_organization_cycle_v0_78.py": "143209ae860586c251a05681093d23886ae9a005",
  "runtime/kuuos_self_organization_supervisor_v0_78.py": "23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b",
  "runtime/kuuos_self_organization_types_v0_78.py": "2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678",
  "runtime/kuuos_verify_os_fixture_v0_1.py": "3b7c326f913e212cab6450921f7834213eb265f7",
  "runtime/kuuos_verify_os_kernel_v0_1.py": "81a415d4eac83d0e828dca2a9e23a0dcfaedf4f0",
  "runtime/kuuos_verify_os_store_v0_1.py": "6f08033b55fdde4d36cf2cb491da48cc4c40d00d",
  "runtime/kuuos_verify_os_types_v0_1.py": "2889e0963f2171842e49ec477eec23e3a705eb6c",
  "runtime/v017_host_adapter_fixtures.py": "0c2b20c5079783d1ff26c0a61a930d6e5c6d3405",
  "runtime/v01_act_os_authority_bound_invocation.py": "971949dd22fae9f029b153ec6ebe68ab4d91c9f8",
  "runtime/v01_decision_os_relational_deliberation.py": "1c3afe01401bff1758575377ab24aa66b8ca2eee",
  "runtime/v01_learn_os_future_only_evidence_learning.py": "7598baf82572c5d59b6ee915f07265904db9a895",
  "runtime/v01_observe_os_effect_grounded_observation.py": "a0a48a8b03049f23f727abf2c768ee18dd1f3bf8",
  "runtime/v01_plan_os_replan_bound_synthesis.py": "6b089b7c20b523b735a0644e86103fc0e15ee53a",
  "runtime/v01_verify_os_evidence_bound_verification.py": "9788b37afb4ee452aefdecb83d74774ac68c96b2",
  "runtime/v021_autonomous_mission_cycle_kernel.py": "30a8474d590125f86e2d8cf96ccd5cded4dfb267",
  "runtime/v02_decision_os_plural_harmony_appeal.py": "43d8819f32d5290f72bfb753656dbbcb4f2ab214",
  "runtime/v03_decision_os_wa_relational_harmony.py": "2ae49fbf54e4cb77c53a2e82371c35669d5863eb"
}

def check(ok, reason):
    if not ok:
        raise ValueError(reason)

def digest(b):
    return hashlib.sha256(b).hexdigest()

def raw(x):
    return json.dumps(x,sort_keys=True,separators=(',',':'),allow_nan=False).encode()

def read_pin(name, pin):
    b=(root/name).read_bytes()
    check(hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()==pin,name)
    return b

root=Path(sys.argv[1]).resolve()
members={}
for name,pin in MANIFESTS.items():
    m=json.loads(read_pin(name,pin))
    for path,record in m['source_members'].items():
        check(path not in members and path not in EXTRA,path)
        members[path]=record
check(len(members)==185 and len(EXTRA)==107,'inventory')
sources={}
for path,pin in {**EXTRA,**{p:v['git_blob'] for p,v in members.items()}}.items():
    data=read_pin(path,pin)
    sources[path]=digest(data)
    if path in members:
        check(sources[path]==members[path]['sha256'],path)
    compile(data,path,'exec')
c=root/'research/minimal_core'
sys.path[:0]=[str(root),str(c/'r10'),str(c/'integration')]
from run_generation import build_loop,PASS
from closed_loop_replay import audit_loop
from probe_learn_next_cycle_v9_r18 import replay,STEMS,need,load_codec,pack
from runtime import kuuos_minimal_core_v0_2 as core,kuuos_minimal_core_reassembly_v9_r17 as r17,kuuos_lean_python_os_path_composition_v0_6 as path

if sys.argv[2]=='restart':
    d=Path(sys.argv[3])
    states={n:core.observe_native(n,d/stem).state for n,stem in zip(r17.NAMES,STEMS)}
    print(digest(raw(states)))
    sys.exit(0)

sys.path.extend(str(p) for p in sorted(c.iterdir()) if p.is_dir())
modules=[]
for name in sorted(sources):
    if name.startswith('runtime/'):
        module=importlib.import_module('runtime.'+Path(name).stem)
        check(Path(module.__file__).resolve()==root/name,name)
        modules.append(name)
from runtime import kuuos_runtime_daemon_active_inference_kernel_v0_1 as ai
from runtime import kuuos_self_organization_types_v0_78 as T
from runtime import kuuos_self_organization_supervisor_v0_78 as S
from research.minimal_core.integration import r65_bounded_whole_cycle_native_r2 as monitor
if sys.argv[2]=='runner':
    check(monitor.mount_entry()['fs_type']=='cgroup2' and os.geteuid()!=0,'cgroup')
    check('kuuos-boot-' in Path('/proc/self/cgroup').read_text(),'scope')
policies=[]
for inputs in ({},{'qi_policy_mode':'QUARANTINE_REVIEW'}):
    a=ai.run_active_inference_kernel(inputs).to_dict()
    check(all(v is False for k,v in a.items() if k.startswith('grants_')),'authority')
    policies.append(a['selected_policy'])
check(policies[-1]=='QUARANTINE_WITH_RETURN_PATH','policy')
s=T.StructureState(0,(('authority',0.),('effort',.8)),('authority',))
def ctx(x):
    return T.ObservationContext('boot',(('authority',0.),('effort',x)),(('authority',1.),('effort',1.)))
cycles=[]
for desired,hold,expected in ((.2,.25,T.ADOPTED),(.8,.8,T.NO_CHANGE),(.2,.8,T.ROLLED_BACK)):
    after,rows,receipt=S.run_bounded_self_organization('boot',s,ctx(desired),(ctx(desired),),ctx(hold),T.SelfOrganizationPolicy(),1)
    check(len(rows)==1 and rows[0].status==expected and after.values['authority']==0,'cycle')
    check(receipt.receipt_digest==S.bounded_supervisor_receipt_digest(receipt) and rows[0].receipt_digest==T.cycle_receipt_digest(rows[0]),'receipt')
    check(not rows[0].authority_widening_performed and not receipt.host_state_write_performed and (after==s)==(expected!=T.ADOPTED),'restore')
    cycles.append(expected)
report=dict(source=MAIN,source_digest=digest(raw(sources)),manifest_sources=len(members),extra=len(EXTRA),imports=len(modules),policies=policies,cycles=cycles,cases=[],scope='offline synthetic Native cold start and restart only',production=False,full_live_closure=False)
for values in [('matched','MATCHED','PASSED','hold','no_change'),('divergent','DIVERGENT','FAILED','repair','plan_assumption'),('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy'),('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy')]:
 with tempfile.TemporaryDirectory() as d:
  t=Path(d);original_root=t/'original'
  loop,info=build_loop(original_root,*values)
  with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('no reinvocation')) as forbidden:
   prior=audit_loop(loop);need(prior['status']==PASS,'original_R7')
   original={n:core._new_store(n,(original_root/'upper'/stem if i<4 else original_root/stem))[0] for i,(n,stem) in enumerate(zip(r17.NAMES,STEMS))}
   rc={'DecisionOSWa->PlanOS':json.loads(loop.wa_activation),'PlanOS->ActOS':json.loads(loop.plan_activation)}
   x=replay(original,t/'replay',r17.NAMES,rc,core,path)
   audit=r17.audit_cycle(x['roots'],x['tips'],rc)
   need(audit['status']==r17.STATUS and len(audit['edges'])==7,'R17')
   forbidden.assert_not_called()
   mem=pack(load_codec(root),x['docs'],t/'memory.json')
   check(mem['roots']==24 and len(x['tips'])==8,'stores')
   args=[sys.executable,'-I','-B','-S']+(['-O'] if sys.flags.optimize else [])
   recovered=subprocess.check_output(args+[str(Path(__file__).resolve()),str(root),'restart',str(t/'replay')],timeout=45).decode().strip()
   check(recovered==digest(raw(x['states'])),'restart')
   report['cases'].append(dict(case=values[0],events=x['counts'],edges=x['edges'],status=audit['status'],memory_roots=mem['roots'],restart=recovered))
   print(values[0],audit['status'],recovered,flush=True)
check(len(report['cases'])==4,'cases')
Path(sys.argv[3]).write_bytes(raw(report)+b'\n')
