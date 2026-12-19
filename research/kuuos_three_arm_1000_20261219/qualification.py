from common import *
from tempfile import TemporaryDirectory
def qualify():
 limit();ref=verify_pins()
 from runtime import kuuos_qi_world_cross_cycle_reentry_v1_4 as re
 from runtime import kuuos_qi_world_native_full_cycle_v1_3 as full
 from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as kernel
 from runtime import kuuos_minimal_core_reassembly_v9_r21_r14 as organizer
 from inspect import signature
 import tempfile
 with TemporaryDirectory() as d:
  q=re.build_cross_cycle_reentry_receipt(Path(d))
  a=q['previous_cycle_receipt']
  check(not re.validate_cross_cycle_reentry_receipt(q) and not full.validate_native_full_cycle_receipt(a),'validation')
  check(q['next_act_not_started'] and not any(q['cross_cycle_non_authority'].values()) and not any(a['full_cycle_non_authority'].values()),'scope')
  Path('out/full_reentry.json').write_bytes(encode(q))
 phase='plan';route=[phase]
 for _ in range(5):
  phase=kernel.next_phase(kernel.OBSERVATION,phase);route.append(phase)
 check(route==['plan','observe','verify','learn','replan','plan'],'order')
 result=organizer.organize_candidates({'qualification':'two test flags'},[{'candidate_id':'a','eligible':True},{'candidate_id':'b','eligible':False}])
 Path('out/organization_smoke.json').write_bytes(encode(result))
 report=dict(commit=ref,route=route,construct_parameters=list(signature(kernel.construct).parameters),full_parameters=list(signature(full.build_native_full_cycle_receipt).parameters),artifacts=list(a['native_artifacts']),reentry=list(q['next_cycle_artifacts']),next_act_not_started=q['next_act_not_started'],scored_predictions=0)
 print(report);Path('out/preflight.json').write_bytes(encode(report))
if __name__=='__main__':qualify()
