"""R34: exact archived terminal replay and locked read boundary regressions."""
from dataclasses import replace
from contextlib import closing
from pathlib import Path
import json, shutil, sqlite3, sys, tempfile
from terminal_read import (AuthenticatedArchive, TerminalReadBoundary,
    provision_research_copy, OLD_LABELS, NEW_LABELS, R23_EVIDENCE, codec)
from bound_archive import Point, seal, sha, need, Held, Missing
from test_bound_archive import run as prior_regression

def run(repo,r21_artifact,r23_artifact):
    auth=AuthenticatedArchive(repo,r21_artifact,r23_artifact)
    a=auth.archive; inv=a.inventory(); checks=[]; rejects=[]
    def ok(name,value):
        need(value,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,KeyError,TypeError,sqlite3.DatabaseError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex))
            rejects.append(name);return
        raise RuntimeError('missing_rejection:'+name)

    prior=(Path(repo)/'research/minimal_core'/R23_EVIDENCE).read_bytes()
    previous=prior_regression(Path(r23_artifact),codec,prior)
    ok('r33_r3_exact_regression',
       sha(seal(previous)+b'\n')=='3a3d6a59656ffafd6b98bf75494793d0c687773b5ea84b55eb9233971907162a')
    ok('seven_authenticated_histories',
       len(auth.records)==7 and sum(x['rows'] for x in auth.records.values())==92)
    with tempfile.TemporaryDirectory(prefix='r34-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        before={k:sha(p.read_bytes()) for k,p in paths.items()}
        def make_point(label):
            tip,successor,memorial=a.terminal(label)
            return Point(label,tip,'GRAVE',successor,memorial,0,'all',())
        initial={k:make_point(k) for k in auth.records}
        current=dict(initial)
        boundary=TerminalReadBoundary(auth,paths,current.get)
        recovered=0; durable=0; historical=0
        for key in sorted(inv):
            label=key.split('/')[0];p=initial[label]
            e=boundary.revalidate(p,key);raw=boundary.read(p,key,e)
            need(e.authority is False and sha(raw)==inv[key]['sha256'] and raw==a.restore(key),'read_binding:'+key)
            recovered+=1
            if label in NEW_LABELS:durable+=1
            else:historical+=1
        ok('all_25_bound_roots', (recovered,durable,historical)==(25,16,9))
        label='r22-independent-g3'; p=initial[label]; key=label+'/memorial'
        ev=boundary.revalidate(p,key)
        other='r22-first-g3/basis'
        deny('content_equal_cross_stream',lambda:boundary.read(p,other,ev),'stream_binding')
        deny('synthetic_root',lambda:boundary.revalidate(p,'pair/0/1'),'NO_DATA:unbound_object')
        deny('historical_admission',lambda:provision_research_copy(tmp/'old.sqlite',auth.records['r21']),'fixture_copy_only')
        q=replace(p,generation=1,context='memorial');current[label]=q
        deny('stale_external_point',lambda:boundary.revalidate(p,key),'external_checkpoint_mismatch')
        deny('stale_read_receipt',lambda:boundary.read(q,key,ev),'stale_or_wrong_read_evidence')
        deny('excluded_context',lambda:boundary.revalidate(q,label+'/basis'),'read_context')
        new=boundary.revalidate(q,key)
        ok('post_grave_revalidation',boundary.read(q,key,new)==a.restore(key) and not new.authority)
        revoked=replace(q,generation=2,revoked=(a.binding(key).origin,));current[label]=revoked
        deny('persistent_origin_guard',lambda:boundary.revalidate(revoked,key),'revoked_dependency')
        current[label]=None
        deny('external_point_missing',lambda:boundary.revalidate(q,key),'NO_DATA:external_checkpoint')
        current[label]=p
        # Explicit unresolved obstruction: if the independent point provider
        # itself rolls back, the boundary has no monotonic authority of its own.
        rollback_old_point_accepted=boundary.read(p,key,ev)==a.restore(key)
        need(rollback_old_point_accepted,'external_rollback_counterexample_changed')
        calls=iter((p,q))
        changed=TerminalReadBoundary(auth,paths,lambda _:next(calls))
        deny('external_point_changes_during_read',lambda:changed.read(p,key,ev),'checkpoint_changed_during_read')
        deny('forged_authority',lambda:boundary.read(p,key,replace(ev,authority=True)),'stale_or_wrong_read_evidence')

        # Independently attempted write lock must be excluded during actual
        # read materialization. No timing assumptions or competing threads.
        blocked=[]
        def probe_lock(k):
            with closing(sqlite3.connect(paths[k],isolation_level=None,timeout=0)) as c:
                try:c.execute('BEGIN IMMEDIATE')
                except sqlite3.OperationalError as ex:
                    need('locked' in str(ex),'unexpected_lock_error');blocked.append(k)
                else:
                    c.rollback();raise RuntimeError('competing_writer_admitted')
            return current[k]
        locking=TerminalReadBoundary(auth,paths,probe_lock)
        ok('writer_excluded_inside_read',locking.read(p,key,ev)==a.restore(key) and blocked==[label,label])
        with closing(sqlite3.connect(paths[label],isolation_level=None,timeout=0)) as c:
            c.execute('BEGIN IMMEDIATE');c.rollback()
        ok('lock_released_after_read',True)

        # Copy only disposable fixture bytes. Original authenticated inputs
        # and the four original terminal databases are never modified.
        def variant(name,sql):
            dst=tmp/(name+'.sqlite');shutil.copyfile(paths[label],dst)
            with closing(sqlite3.connect(dst)) as c:
                for stmt in sql:c.execute(stmt)
                c.commit()
            return TerminalReadBoundary(auth,{**paths,label:dst},current.get)
        trunc=variant('truncated',['DROP TRIGGER no_delete_journal','DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)'])
        deny('valid_prefix_rollback',lambda:trunc.revalidate(p,key),'external_checkpoint_mismatch')
        corrupt=variant('corrupt',['DROP TRIGGER no_update_journal',"UPDATE journal SET tag='"+'0'*64+"' WHERE seq=1"])
        deny('forged_signed_receipt',lambda:corrupt.revalidate(p,key),'role_authentication')
        swap=dict(paths)
        swap[label],swap['r22-first-g3']=swap['r22-first-g3'],swap[label]
        swapped=TerminalReadBoundary(auth,swap,current.get)
        deny('distinct_authenticated_race_branch',lambda:swapped.revalidate(p,key),'external_checkpoint_mismatch')
        missing=tmp/'not-created.sqlite'
        absent=TerminalReadBoundary(auth,{**paths,label:missing},current.get)
        deny('missing_database',lambda:absent.revalidate(p,key),'NO_DATA:durable_copy_missing')
        ok('missing_database_not_provisioned',not missing.exists())
        ok('original_durable_bytes_unchanged',before=={k:sha(v.read_bytes()) for k,v in paths.items()})
    return dict(status='R34_SCOPED_AUTHENTICATED_READ_PASS',histories=len(auth.records),
        journal_rows=sum(x['rows'] for x in auth.records.values()),
        durable_rows=sum(auth.records[x]['rows'] for x in NEW_LABELS),
        roots=recovered,durable_roots=durable,historical_roots=historical,
        causal_nodes=len(a.graph()),prior_revocation_pairs=previous['revocation_pairs'],
        prior_r33_checks=len(previous['checks']),prior_r33_rejections=len(previous['rejections']),
        checks=checks,rejections=rejects,external_point_rollback_counterexample=rollback_old_point_accepted,
        external_monotonicity_certified=False,atomic_external_delivery=False,
        r33_r2_reexecuted=False,r33_r2_integrated=False,
        r32_native_semantic_bridge=False,actual_revocation=False,production_authority=False,
        lean_executed=False,scope='R22 authenticated fixture replay and R33 R3 archival reads; four terminal SQLite copies; external point trusted fixture; no old ingress or production authority')

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
