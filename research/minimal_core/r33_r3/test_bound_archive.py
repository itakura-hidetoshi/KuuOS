"""R33 R3 scoped regressions; verify exact R23 artifact members first."""
from dataclasses import replace
from pathlib import Path
import json, sys, shutil, tempfile
from bound_archive import Archive, Point, Gate, Held, Missing, Conflict, need, sha, seal, digest, MEMBERS


def run(directory, codec, evidence=None):
    a=Archive(directory,codec,evidence); graph=a.graph(); inv=a.inventory(); current=[None]; gate=Gate(a,lambda:current[0]); checks=[]; rejects=[]
    def ok(name,condition):
        need(condition,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try: fn()
        except (ValueError,KeyError,TypeError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex));rejects.append(name);return
        raise RuntimeError('missing_rejection:'+name)
    def point(label,**kw):
        tip,successor,memorial=a.terminal(label)
        return replace(Point(label,tip,'GRAVE',successor,memorial,0,'all',()),**kw)
    def ancestors(n):
        seen={n};todo=[n]
        while todo:
            for p in graph[todo.pop()]:
                if p not in seen: seen.add(p);todo.append(p)
        return seen
    total=0; blocked=0; allowed=0
    for key in sorted(inv):
        b=a.binding(key);p=point(key.split('/')[0]);current[0]=p
        e=gate.revalidate(p,key);need(not e.authority and sha(gate.read(p,key,e))==inv[key]['sha256'],'root_recovery')
        for r in sorted(graph):
            q=replace(p,generation=1,revoked=(r,));current[0]=q; expected=r in ancestors(b.origin)
            try: gate.check(q,key); actual=False
            except Held as ex: need('revoked_dependency' in str(ex),'wrong_hold');actual=True
            need(actual==expected,'revocation_disagreement');total+=1;blocked+=actual;allowed+=not actual
    ok('all_scoped_root_revocations',total==25*99)
    k='r18-independent/basis';other='r18-initial/basis';p=point('r18-independent');current[0]=p;e=gate.revalidate(p,k)
    ok('same_bytes_distinct_causal_identity',a.restore(k)==a.restore(other) and a.binding(k).identity!=a.binding(other).identity)
    deny('content_equal_cross_stream',lambda:gate.read(p,other,e),'stream_binding')
    q=replace(p,generation=1,revoked=('r18-independent:0',));current[0]=q
    deny('revoked_origin_cannot_be_relabelled',lambda:gate.revalidate(q,k),'revoked_dependency')
    deny('other_label_is_not_substitute',lambda:gate.revalidate(q,other),'stream_binding')
    deny('stale_point_with_external_latest',lambda:gate.revalidate(p,k),'external_checkpoint_mismatch')
    current[0]=None;deny('missing_external_point',lambda:gate.revalidate(p,k),'NO_DATA')
    current[0]=p;deny('synthetic_comparison_has_no_binding',lambda:gate.revalidate(p,'pair/0/1'),'NO_DATA:unbound_object')
    deny('origin_argument_not_accepted',lambda:gate.revalidate(p,k,'r18-initial:0'),'positional')
    k='r18-independent/memorial';e=gate.revalidate(p,k)
    q=replace(p,generation=1,context='memorial');current[0]=q
    deny('stale_read_evidence_after_configuration',lambda:gate.read(q,k,e),'stale_or_wrong_read_evidence')
    e2=gate.revalidate(q,k);ok('grave_refresh_without_lifecycle_mutation',gate.read(q,k,e2)==a.restore(k) and q.phase==p.phase=='GRAVE' and q.lifecycle_tip==p.lifecycle_tip and q.identity()!=p.identity())
    deny('new_context_excludes_basis',lambda:gate.revalidate(q,'r18-independent/basis'),'read_context')
    for name,bad,reason in [('active_resurrection',replace(q,phase='ACTIVE'),'grave_identity'),('wrong_grave_tip',replace(q,lifecycle_tip='0'*64),'grave_terminal_binding'),('wrong_successor',replace(q,successor='0'*64),'grave_terminal_binding'),('wrong_memorial',replace(q,memorial='0'*64),'grave_terminal_binding'),('wrong_source',replace(q,graph='0'*64),'source_identity'),('unknown_revocation',replace(q,revoked=('unknown',)),'unknown_revocation_subject')]:
        current[0]=bad;deny(name,lambda:gate.revalidate(bad,k),reason)
    current[0]=q; deny('forged_authority',lambda:gate.read(q,k,replace(e2,authority=True)),'stale_or_wrong_read_evidence')
    calls=iter((q,replace(q,generation=2))); changing=Gate(a,lambda:next(calls));deny('checkpoint_changed_during_read',lambda:changing.read(q,k,e2),'checkpoint_changed_during_read')
    with tempfile.TemporaryDirectory() as tmp:
        dst=Path(tmp);shutil.copytree(directory,dst/'copy');d=dst/'copy'; f=d/'provenance-image.json';f.write_bytes(f.read_bytes()+b' ');deny('altered_graph',lambda:Archive(d,codec,evidence),'member_pin:provenance-image.json'); f.write_bytes((directory/'provenance-image.json').read_bytes());(d/'memory-image.json').unlink();deny('missing_member',lambda:Archive(d,codec,evidence),'member_inventory')
    profile='r22-independent-g4/profile';u=point('r22-independent-g4',generation=2,context='profile');current[0]=u
    er=gate.revalidate(u,profile);pr=json.loads(gate.read(u,profile,er))
    ok('post_grave_successor_profile_readonly',digest(pr)==u.successor and not pr['execution_permission'] and not pr['authority_granted'] and not er.authority)
    # External freshness is an explicit assumption. Both the presented and
    # trusted point rolled back together cannot be distinguished here.
    current[0]=p;ok('external_trust_assumption_visible',gate.read(p,k,e)==a.restore(k))
    result=dict(status='LOCAL_SCOPED_PASS',roots=len(inv),causal_nodes=len(graph),revocation_pairs=total,blocked=blocked,allowed=allowed,checks=checks,rejections=rejects,bindings={k:vars(a.binding(k)) for k in sorted(inv)},scope='certified R23 archival root binding and post-GRAVE read-only evidence; not R33 R2 durable integration; trusted external point supplied by fixture; no new lifecycle or host authority',production_authority=False,actual_revocation=False,lean_executed=False)
    return result

if __name__=='__main__':
    directory=Path(sys.argv[1]); codec_dir=Path(sys.argv[2]); sys.path.insert(0,str(codec_dir));import memory_image as codec
    evidence=Path(sys.argv[3]).read_bytes() if len(sys.argv)>3 else None
    print(seal(run(directory,codec,evidence)).decode())
