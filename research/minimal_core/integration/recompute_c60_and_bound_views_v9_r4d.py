"""R4D append-only repair: exact observed malformed manifest literal and strict original pin.

Retain every original predecessor check. Substitute only the direct R4
manifest pin with the stronger R4B raw object/worktree/SHA-256 observation.
The original R4, R4B and R4C sources and failed evidence remain unchanged.
"""
import ast,json,sys,tempfile
from pathlib import Path
from unittest.mock import patch
from . import recompute_c60_and_bound_views_v9_r4 as original
from . import recompute_c60_and_bound_views_v9_r4b as previous
from research.minimal_core.memoryos.inputs import CORE,blob,need

OLD='aa189f38ba316f07a6e47c47e643038823dad4b0'
OLD_SOURCE='7ea0a957a7e3fa51008f00446ce3bc367c079451'
PREVIOUS_SOURCE='4cf37467973b2abf8e03b5dde9c16bec903bdb0b'
MANIFEST='4dc49808cccd1003e7abf773203283081aa75c15'
BAD_MANIFEST='4dc49808cccd1003e7abf773203081aa75c15'
R4C='3ed36396b5970936e4e4510fcfe10a7aad5e5bca'
R4C_SOURCE='1191c047cc3597ccb5f9283049b394f99dc66dc3'
R4C_FAIL=CORE/'evidence/integration/reassembly-v9-r4c-c60-and-bound-views-failure-47808502318-1'
MANIFEST_SHA256='c93c2a1e7ae01a553e26d94f3ab5c521e4a06587a1e4f0d0274100af6e77e076'
FAIL=CORE/'evidence/integration/reassembly-v9-r4b-c60-and-bound-views-failure-47801461877-1'

def checked_r4c_failure():
    path=Path(original.__file__).with_name('recompute_c60_and_bound_views_v9_r4c.py')
    need(blob(path)==R4C_SOURCE,'R4C_original_source')
    log=R4C_FAIL/'preflight.log';tested=R4C_FAIL/'tested-head.txt'
    need(blob(log)=='90e9cab17d8391f383cc98b0c8eb3c0a8b7238b7' and blob(tested)=='865c65928f1cce163fa35ce928acaaa3a4ff5777' and tested.read_text().strip()==R4C,'R4C_failed_receipt')
    text=log.read_text()
    need('ValueError: manifest_requested_pin' in text and 'R32_FIXTURE_SITE_COUNT 1' in text,'R4C_failure_class')
    entries=[json.loads(x.removeprefix('MANIFEST_PIN_DISPATCH ')) for x in text.splitlines() if x.startswith('MANIFEST_PIN_DISPATCH ')]
    need(entries==[dict(path=(original.CAP/'restart_manifest.json').relative_to(previous.REPO).as_posix(),requested=BAD_MANIFEST,expected=MANIFEST,original_blob=MANIFEST)],'R4C_exact_dispatch')
    observations=[json.loads(x.removeprefix('MANIFEST_OBSERVATION ')) for x in text.splitlines() if x.startswith('MANIFEST_OBSERVATION ')]
    need(len(observations)==2 and observations[0]==observations[1] and all(x['byte_equal'] is True and x['object_blob']==x['worktree_blob']==MANIFEST and x['object_sha256']==x['worktree_sha256']==MANIFEST_SHA256 and x['object_bytes']==x['worktree_bytes']==36699 for x in observations),'R4C_fixed_observations')
    need(len(BAD_MANIFEST)==37 and len(MANIFEST)==40 and MANIFEST[:27]+MANIFEST[30:]==BAD_MANIFEST,'observed_malformed_literal')
    tree=ast.parse(Path(original.__file__).read_bytes())
    f=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='verify_prior']
    need(len(f)==1,'R4_verifier_inventory')
    expected=ast.dump(ast.parse("r3.pin(CAP/'restart_manifest.json',"+repr(BAD_MANIFEST)+")").body[0],include_attributes=False)
    need(sum(ast.dump(n,include_attributes=False)==expected for n in f[0].body)==1,'R4_exact_malformed_site')

def checked_sources():
    checked_r4c_failure()
    need(blob(Path(original.__file__))==OLD_SOURCE,'R4_original_source')
    need(blob(Path(previous.__file__))==PREVIOUS_SOURCE,'R4B_original_source')
    need(blob(FAIL/'preflight.log')=='dd2c59b91ecad1c12ea785f01e77217460ef234d','R4B_failure_log')
    need(blob(FAIL/'tested-head.txt')=='ed3a5b1be6ad8f08bf9427ad243a36e7f33c2a75' and (FAIL/'tested-head.txt').read_text().strip()==OLD,'R4B_failure_head')
    need((previous.CORE/'evidence/integration/reassembly-v9-r4-c60-and-bound-views-failure-47799957615-1/tested-head.txt').read_text().strip()==previous.OLD,'R4_failure_head')
    log=(FAIL/'preflight.log').read_text()
    need('ValueError: original_manifest_pin_site' in log,'R4B_failure_class')
    entries=[json.loads(s.removeprefix('MANIFEST_OBSERVATION ')) for s in log.splitlines() if s.startswith('MANIFEST_OBSERVATION ')]
    need(len(entries)==1 and entries[0]['byte_equal'] is True and entries[0]['object_blob']==entries[0]['worktree_blob']==MANIFEST and entries[0]['object_sha256']==entries[0]['worktree_sha256']==MANIFEST_SHA256,'R4B_saved_manifest_observation')
    return entries[0]

def manifest_observation():
    observation=previous.observe_manifest()
    need(observation['object_sha256']==observation['worktree_sha256']==MANIFEST_SHA256 and observation['object_bytes']==observation['worktree_bytes']==36699,'manifest_fixed_sha256_and_size')
    return observation

def verify_prior():
    expected=checked_sources()
    before=manifest_observation()
    need(before==expected,'R4B_R4D_manifest_observation_changed')
    target=original.CAP/'restart_manifest.json'
    retained=original.r3.pin
    seen=[]
    def route(p,oid):
        # Only the direct R4 call at this exact path is redirected.
        # Ancestor and every other call use the original implementation.
        if Path(p)!=target or sys._getframe(1).f_code is not original.verify_prior.__code__:
            return retained(p,oid)
        print('MANIFEST_PIN_DISPATCH '+json.dumps(dict(path=str(Path(p).relative_to(previous.REPO)),requested=oid,expected=MANIFEST,original_blob=blob(Path(p))),sort_keys=True),flush=True)
        need(oid==BAD_MANIFEST,'manifest_exact_observed_bad_literal')
        need(manifest_observation()==before,'manifest_direct_observation')
        # Re-run the retained strict pin with the independently fixed full oid.
        result=retained(p,MANIFEST)
        seen.append((oid,MANIFEST))
        print('MANIFEST_PIN_CORRECTION '+json.dumps(dict(requested=oid,verified=MANIFEST,sha256=MANIFEST_SHA256),sort_keys=True),flush=True)
        return result
    with patch.object(original.r3,'pin',route):
        rec=original.verify_prior()
    need(seen==[(BAD_MANIFEST,MANIFEST)],'manifest_direct_call_inventory')
    need(manifest_observation()==before,'manifest_post_verification')
    return rec

def load_restore32():
    # No manifest AST rewriting. Only replace the adjacent R32 fixture
    # assignments in the pinned original source, not the kernel or checks.
    checked_sources()
    path=Path(original.__file__)
    tree=ast.parse(path.read_bytes())
    funcs=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='restore32']
    need(len(funcs)==1,'R32_function_inventory')
    target=funcs[0]
    before=ast.parse("i,bd,row=requests[0];j,bd2,row2=next(x for x in requests[1:] if x[1]['origin']==bd['origin'])").body
    wanted=[ast.dump(n,include_attributes=False) for n in before]
    matches=[]
    for n in ast.walk(target):
        body=getattr(n,'body',None)
        if not isinstance(body,list):continue
        for i in range(len(body)-1):
            if [ast.dump(x,include_attributes=False) for x in body[i:i+2]]==wanted:matches.append((body,i))
    print('R32_FIXTURE_SITE_COUNT '+str(len(matches)),flush=True)
    need(len(matches)==1,'R32_original_fixture_pair')
    body,i=matches[0]
    body[i:i+2]=ast.parse("""
origin_counts=Counter(x[1]['origin'] for x in requests)
need(sum(n>1 for n in origin_counts.values())==49 and origin_counts[requests[0][1]['origin']]==1,'observed_origin_multiplicity')
i,bd,row=next(x for x in requests if origin_counts[x[1]['origin']]>1)
j,bd2,row2=next(x for x in requests if x[0]!=i and x[1]['origin']==bd['origin'])
need(i!=j and bd['origin']==bd2['origin'] and bd['record_sha256']!=bd2['record_sha256'],'distinct_same_origin_fixture')
write(out/'cross-binding-fixture.json',dict(origin=bd['origin'],first_index=i,second_index=j,distinct_record_sha256=True,shared_origin_groups=sum(n>1 for n in origin_counts.values()),authority=False))
""").body
    env=dict(original.__dict__)
    exec(compile(ast.fix_missing_locations(ast.Module(body=[target],type_ignores=[])),str(path),'exec'),env)
    return env['restore32']

def run(out=None):
    checked_sources()
    observation=manifest_observation()
    restore32=load_restore32()
    b,pin,pins,inv=original.r2.v1.inputs()
    if out is not None:
        out=Path(out);out.mkdir(parents=True,exist_ok=False)
        original.write(out/'fixed-manifest-observation.json',observation)
    with tempfile.TemporaryDirectory(prefix='r4d-exact-R23-') as t:
        directory=original.r2.v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
        with previous.restored_member_scope(directory):
            verify_prior()
            if out is not None:
                records,graph,ev,lc,mi=original.r2.fixed_records(CORE.parents[1],directory)
                rq,ct,k5,g=original.r2.modules(lc)
                a=original.restore28(out/'r28',records,graph,mi,k5)
                z=restore32(out/'r32',graph,g)
                verify_prior()
    need(manifest_observation()==observation,'manifest_observation_stability')
    if out is None:
        print('PASS R4D exact malformed pin corrected, original strict pin, fixture compile and R23 preflight',flush=True)
        return
    scope='R4 original finite geometry and full bound view computations with exact observed malformed-literal correction and original strict pin, restored R23 and real same-origin fixture; no lost authentication, native semantic refinement or production authority'
    original.write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R4D_C60_AND_BOUND_VIEWS_PASS',r28=a,r32=z,failed_head=OLD,failed_r4c_head=R4C,manifest_observation=observation,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r27_merkle=False,original_r28_full_replay=False,original_r29_full_replay=False,original_r30_full_replay=False,original_r31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope=scope))
    print('SCOPED_REASSEMBLY_V9_R4D_C60_AND_BOUND_VIEWS_PASS',flush=True)

if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    run(None if sys.argv[1]=='verify' else Path(sys.argv[1]))
