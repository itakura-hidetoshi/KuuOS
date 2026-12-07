"""R4B append-only repair of R4 preflight and two static input defects.

Load the fixed R4 source, replace only the original verify_prior function
and one same-origin fixture assignment, then run the original computation.
The AST edits are explicitly checked; retained R4 is never changed.
"""
import ast,json,sys,types,tempfile,stat
from collections import Counter
from contextlib import contextmanager
from hashlib import sha1
from pathlib import Path
from unittest.mock import patch
from . import recompute_c60_and_bound_views_v9_r4 as original
from .reassembly_frontier import git,REPO,blob_bytes
from research.minimal_core.memoryos.inputs import CORE,blob,h,need,read_members,expected

OLD='4739807a423a88308d82bd991a8d51cb89a83763'
OLD_SOURCE='7ea0a957a7e3fa51008f00446ce3bc367c079451'
MANIFEST='4dc49808cccd1003e7abf773203283081aa75c15'

def observe_manifest():
    p=original.CAP/'restart_manifest.json'
    rel=p.relative_to(REPO).as_posix()
    old=git('ls-tree',OLD,'--',rel).decode().strip()
    new=git('ls-tree','HEAD','--',rel).decode().strip()
    want='100644 blob '+MANIFEST+'\t'+rel
    info=dict(relative_path=rel,old_tree=old,current_tree=new,exists=p.exists(),is_file=p.is_file(),is_symlink=p.is_symlink())
    if not p.is_file() or p.is_symlink():
        print('MANIFEST_OBSERVATION '+json.dumps(info,sort_keys=True),flush=True)
        raise ValueError('manifest_not_regular')
    b=p.read_bytes();o=git('cat-file','blob',MANIFEST)
    info.update(regular=stat.S_ISREG(p.lstat().st_mode),worktree_bytes=len(b),object_bytes=len(o),worktree_blob=sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest(),object_blob=blob_bytes(o),worktree_sha256=h(b),object_sha256=h(o),byte_equal=b==o,expected_blob=MANIFEST)
    print('MANIFEST_OBSERVATION '+json.dumps(info,sort_keys=True),flush=True)
    need(old==new==want and info['regular'] and not info['is_symlink'] and info['worktree_blob']==info['object_blob']==MANIFEST and b==o,'manifest_fixed_byte_identity')
    return info

@contextmanager
def restored_member_scope(directory):
    directory=Path(directory);pins=expected()
    def checked():
        members=read_members(directory)
        need(len(members)==12 and {k:h(v) for k,v in members.items()}==pins,'R23_exact_member_pins')
        return members
    checked()
    with patch.object(original.r32,'read_members',checked):
        yield

def load_repaired():
    path=Path(original.__file__);need(blob(path)==OLD_SOURCE,'failed_candidate_source')
    fail=CORE/'evidence/integration/reassembly-v9-r4-c60-and-bound-views-failure-47799957615-1/tested-head.txt'
    need(fail.read_text().strip()==OLD,'failed_candidate_record')
    tree=ast.parse(path.read_bytes())
    # The original duplicate manifest check is replaced with the stronger
    # explicit worktree AND Git object test, not omitted. The existing
    # predecessor chain still verifies the same manifest pin.
    verify=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='verify_prior')
    found=[n for n in verify.body if isinstance(n,ast.Expr) and isinstance(n.value,ast.Call) and isinstance(n.value.func,ast.Attribute) and n.value.func.attr=='pin' and any(isinstance(x,ast.Constant) and x.value==MANIFEST for x in n.value.args)]
    need(len(found)==1,'original_manifest_pin_site')
    site=verify.body.index(found[0])
    verify.body[site]=ast.parse('observe_manifest()').body[0]
    # Keep the original reader and all member checks, but provide the
    # exact transient R23 directory via restored_member_scope.
    target=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='restore32')
    matches=[n for n in ast.walk(target) if isinstance(n,ast.Assign) and ast.unparse(n)=="i, bd, row = requests[0]"]
    need(len(matches)==1,'original_fixture_site')
    first=matches[0]
    parents=[n for n in ast.walk(target) if hasattr(n,'body') and isinstance(n.body,list) and first in n.body]
    need(len(parents)==1,'original_fixture_parent')
    body=parents[0].body;index=body.index(first);second=body[index+1]
    need(isinstance(second,ast.Assign) and ast.unparse(second).startswith('j, bd2, row2 = next(') and 'requests[1:]' in ast.unparse(second),'original_fixture_second')
    body[index:index+2]=ast.parse("""
origin_counts=Counter(x[1]['origin'] for x in requests)
need(sum(n>1 for n in origin_counts.values())==49 and origin_counts[requests[0][1]['origin']]==1,'observed_origin_multiplicity')
i,bd,row=next(x for x in requests if origin_counts[x[1]['origin']]>1)
j,bd2,row2=next(x for x in requests if x[0]!=i and x[1]['origin']==bd['origin'])
write(out/'cross-binding-fixture.json',dict(origin=bd['origin'],first_index=i,second_index=j,distinct_record_sha256=bd['record_sha256']!=bd2['record_sha256'],shared_origin_groups=sum(n>1 for n in origin_counts.values()),authority=False))
""").body
    # Execute only the two modified functions against the original
    # module environment. All other original functions and classes
    # are called unchanged. No mutation of their source files.
    env=dict(original.__dict__,observe_manifest=observe_manifest)
    exec(compile(ast.fix_missing_locations(ast.Module(body=[verify,target],type_ignores=[])),str(path),'exec'),env)
    return env['verify_prior'],env['restore32']

def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    observation=observe_manifest()
    original.write(out/'fixed-manifest-observation.json',observation)
    verify,restore32=load_repaired()
    b,pin,pins,inv=original.r2.v1.inputs()
    with tempfile.TemporaryDirectory(prefix='r4b-exact-R23-') as t:
        directory=original.r2.v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
        with restored_member_scope(directory):
            verify()
            records,graph,ev,lc,mi=original.r2.fixed_records(CORE.parents[1],directory)
            rq,ct,k5,g=original.r2.modules(lc)
            a=original.restore28(out/'r28',records,graph,mi,k5)
            z=restore32(out/'r32',graph,g)
            verify()
    need(observe_manifest()==observation,'manifest_observation_stability')
    original.write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R4B_C60_AND_BOUND_VIEWS_PASS',r28=a,r32=z,failed_head=OLD,manifest_observation=observation,original_r24_r25_authentication=False,original_r26_full_replay=False,original_r27_merkle=False,original_r28_full_replay=False,original_r29_full_replay=False,original_r30_full_replay=False,original_r31_full_replay=False,original_R33_R1_recovered=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='R4 computations with exact preflight repair, recovered R23 ordinary input and real same-origin counterexample; no native semantic refinement or operational authority'))
    print('SCOPED_REASSEMBLY_V9_R4B_C60_AND_BOUND_VIEWS_PASS',flush=True)

if __name__=='__main__':
    if sys.argv[1]=='verify':
        observe_manifest();verify,_=load_repaired()
        b,pin,pins,inv=original.r2.v1.inputs()
        with tempfile.TemporaryDirectory(prefix='r4b-preflight-') as t:
            directory=original.r2.v1.make_directory(Path(t)/'r23',b,pin,pins,inv)
            with restored_member_scope(directory):verify()
        print('PASS repaired manifest and exact R23 member preflight',flush=True)
    else:run(Path(sys.argv[1]))
