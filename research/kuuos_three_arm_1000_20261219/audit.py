from common import *
from collections import Counter
def audit():
 verify_pins()
 from runtime.kuuos_observation_belief_state_kernel_v0_21 import validate_belief_state
 from runtime.kuuos_qi_world_cross_cycle_reentry_v1_4 import validate_cross_cycle_reentry_receipt
 check(not validate_cross_cycle_reentry_receipt(json.loads(Path('out/full_reentry.json').read_bytes())),'reentry')
 c,m,b,s=json.loads(Path('out/final.json').read_bytes())
 check(not validate_belief_state(b,c,m),'state invalid')
 data=Path('out/intake.jsonl').read_bytes().splitlines()
 transport=Path('out/transport.jsonl').read_bytes().splitlines()
 check(len(data)==len(transport)==len(b['observation_history'])==N,'length')
 counts=Counter();max_bytes=0
 for idx,((pub,y,_),line,delivery,ob) in enumerate(zip(cases(),data,transport,b['observation_history'],strict=True)):
  a=json.loads(line);r=a['receipt'];u=a['supervisor']
  check(a['public']==sha(pub) and a['label']==y and a['t']==pub['t']==json.loads(delivery)['t'],'stimulus')
  check(a['obs']==ob['observation_digest'] and ob['raw_artifact_digest']==sha([pub,y]),'observation')
  check(r['receipt_digest']==sha({k:v for k,v in r.items() if k!='receipt_digest'}),'receipt')
  check(u['receipt_digest']==sha({k:v for k,v in u.items() if k!='receipt_digest'}),'sup')
  check(u['cycle_receipt_digests']==[r['receipt_digest']],'receipt link')
  if idx:check(a['old']==belief_tip and r['source_state_digest']==tip,'continuity')
  tip=r['final_state_digest'];belief_tip=a['belief']
  counts[r['status']]+=1;max_bytes=max(max_bytes,a['state_bytes'])
 check(sha(s)==tip and s["revision"]==len(s["lineage"])==counts["SELF_ORGANIZATION_ADOPTED"],"final structure")
 check(belief_tip==b['observation_belief_state_digest'] and b['revision']==N,'tip')
 print(json.dumps(dict(base=verify_pins(),scored_predictions=0,revision=b['revision'],contradiction_residues=len(b['contradiction_residues']),state_peak=max_bytes,statuses=dict(counts),tip=tip,belief_tip=belief_tip,artifacts={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(Path('out').glob('*')) if p.suffix in ['.json','.jsonl']}),indent=2))
if __name__=='__main__':audit()
