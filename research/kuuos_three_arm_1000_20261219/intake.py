from common import *
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as core
from runtime import kuuos_minimal_core_reassembly_v9_r21_r14 as r14
from runtime.kuuos_observation_belief_state_scenarios_v0_21 import _fixture
from runtime.kuuos_observation_belief_state_kernel_v0_21 import build_initial_belief_state
from runtime.kuuos_self_organization_types_v0_78 import StructureState,ObservationContext,SelfOrganizationPolicy,cycle_receipt_digest
from runtime.kuuos_self_organization_supervisor_v0_78 import run_bounded_self_organization,bounded_supervisor_receipt_digest
def main():
 limit();ref=verify_pins();contract,m=_fixture()
 kw=dict(contract=contract,mission_state=m)
 b=build_initial_belief_state(**kw,chart_id='bench',now_ms=2)
 protected=('audit','authority')
 s=StructureState(0,(('audit',1.),('authority',0.),('coupling',0.),('memory',0.)),protected)
 from tests.kuuos_self_organization_fixture_v0_78 import make_policy
 policy=make_policy()
 peak=0
 with Path('out/intake.jsonl').open('xb') as out:
  for pub,y,_ in cases():
   i,x=pub.values();tag='e%04d'%i;cid='x-'+x
   prior=b['observation_belief_state_digest']
   o=core.build_observation(**kw,chart_id='bench',observation_id=tag,claim_id=cid,proposition='label=1 given input '+x,relation='supports' if y else 'opposes',source_id='local-sequence',source_kind='isolated_runtime',raw_artifact_digest=sha([pub,y]),provenance_digests=[sha(pub),sha(ref)],observed_at_ms=i+2,valid_until_ms=99999,confidence=1.0,inference_rule_digest=sha('direct observation of revealed label'))
   z=core.apply_observation(**kw,belief_state=b,observation=o)
   check(z['status']=='APPLIED','intake')
   b=z['result_state'];check(b['revision']==i and len(b['observation_history'])==i,'history')
   # Synthetic targets are an input adapter, not a predictor.
   claim=b['claims'][cid];pos=len(claim['support_evidence_digests']);neg=len(claim['oppose_evidence_digests'])
   ctx=ObservationContext(tag,(('audit',1.),('authority',0.),('coupling',float(pos>0 and neg>0)),('memory',pos/(pos+neg))),tuple((a,1.) for a,_ in s.coordinates))
   prev=s
   s,(r,),sup=run_bounded_self_organization(tag,s,ctx,(ctx,),ctx,policy,1)
   check(r.source_state_digest==prev.digest and r.final_state_digest==s.digest and r.receipt_digest==cycle_receipt_digest(r) and sup.receipt_digest==bounded_supervisor_receipt_digest(sup),'receipts')
   check(not (r.authority_widening_performed or r.host_state_write_performed) and s.values['authority']==0. and s.values['audit']==1.,'boundary')
   size=bounded([contract,m,b,s.to_dict()]);peak=max(size,peak)
   out.write(encode(dict(t=i,public=sha(pub),label=y,old=prior,belief=b['observation_belief_state_digest'],obs=o['observation_digest'],residues=len(b['contradiction_residues']),state_bytes=size,supervisor=sup.to_dict(),receipt=r.to_dict()))+b'\n')
   if i%50==0:out.flush();print(i,size,time.process_time(),flush=True)
 check(not core.validate_belief_state(b,contract,m),'final state')
 Path('out/final.json').write_bytes(encode([contract,m,b,s.to_dict()]))
 print('peak',peak)
if __name__=='__main__':main()
