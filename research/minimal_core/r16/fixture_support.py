"""Shared fixture environment, no legacy R9 executable import.
The R9 lifecycle profile is verified as a historical reference only.
"""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r8_r2'))
from run_original_next_cycle import EXTRA_BLOBS as R8_BLOBS,R7_BLOBS,R5_BLOBS,R6_BLOBS
from run_original_integration import copy_runtime,ENTRY_BLOBS,TREE
from next_cycle_replay import PIN,seal,unpack,digest
from historical_lifecycle import verify_repository,assert_active_imports

def assessment(loop,kind,*,favor_hold=False,appeal=False,veto=False):
    from runtime.v02_decision_os_plural_harmony_appeal import _appeal,_veto
    ids=['r10-hold'] if kind=='hold' else ['r10-'+kind,'r10-hold']
    scores={x:([.86,.94,.04,.10] if x==('r10-hold' if favor_hold else 'r10-'+kind) else [.12,.18,.50,.60]) for x in ids}
    spec=dict(scores=scores,weak_dialogue_ids=['r10-repair'] if kind=='repair' else [],
        minimum_override=.95 if favor_hold or kind=='hold' else None,appeals=[],vetoes=[])
    if appeal:
        x=_appeal(appeal_id='r10-appeal',stakeholder_id='patient',target_option_id='r10-'+kind,materiality=.8,protected=True)
        spec['appeals'].append(x)
    if veto:
        p=unpack(loop.upper[1].snapshot,'old_plural')
        x=next(x for x in p['stakeholders'] if x['stakeholder_id']=='patient')
        spec['vetoes'].append(dict(stakeholder_id='patient',claim=_veto('r10-hold',x['protected_constraint_digests'][0],'r10-veto')))
    return spec


# Read only the fixed historical Git blobs for a replay-equivalence witness.
# Never load those Python modules into the successor runtime.
def prior_policy_hash(repo):
    from hashlib import sha256
    import subprocess
    from minimal_core import digest as old_digest
    base='research/minimal_core/'
    ref='4761e67459e8d22451e8d45f42f8a9a479bc2c00'
    paths=('r15/durable_core_mission.py','r3/minimal_core.py','r3/durable_core.py',
        'r13/native_anchor.py','r14/review_cycle.py','r15/typed_mission.py',
        'r14/durable_core_review.py','r13/durable_core_native.py','r3/typed_handoff_adapter.py',
        'r5/store_replay.py','r6/upper_replay.py','r7_r2/closed_loop_replay.py','r8_r2/next_cycle_replay.py',
        'r9/redeliberation.py','r10/generation.py','r11/generation_v11.py','r11/dissent_transport.py',
        'r11/authenticated_admission.py','r11_scope/durable_core_successor.py')
    hs=[sha256(subprocess.check_output(['git','-C',str(repo),'show',ref+':'+base+p])).hexdigest() for p in paths]
    return old_digest(['KuuOS-Minimal-Core-R15-typed-mission-research-v1',*hs])

def historical_policy_probe(repo,path,keys,now):
    """Original R13 open rejection in a distinct historical-test process.
    Test-only fixture keys; not a live migration or old-policy activation."""
    import subprocess,json
    code="""import sys,json
sys.path.insert(0,sys.argv[1])
import durable_core_native as old
keys={k:bytes.fromhex(v) for k,v in json.load(sys.stdin).items()}
try:
    old.DurableCore(sys.argv[2],keys,lambda:int(sys.argv[3]))
except old.IntegrityError as exc:
    print(str(exc))
else:
    raise RuntimeError('old_policy_opened_new_store')
"""
    p=subprocess.run([sys.executable,'-I','-B','-c',code,
        str(Path(repo)/'research/minimal_core/r13'),str(path),str(now)],
        input=json.dumps({k:v.hex() for k,v in keys.items()}),text=True,capture_output=True,check=True,timeout=30)
    if p.stdout.strip()!='policy_mismatch':raise RuntimeError('old_policy_probe:'+p.stdout)
    return p.stdout.strip()
