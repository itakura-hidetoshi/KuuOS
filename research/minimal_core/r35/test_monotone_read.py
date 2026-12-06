"""R35 finite tests using the actual R22/R23/R34 fixture inputs."""
from contextlib import closing
from dataclasses import replace
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import json, shutil, sqlite3, sys, tempfile

from monotone_read import (ProcessWitness, Projection, ReadBoundary, EpochEvidence,
    domain_for, validate_history, successor, Point, Held, Missing, need, seal, sha)
from terminal_read import AuthenticatedArchive, provision_research_copy, NEW_LABELS
from bound_archive import Gate
from test_terminal_read import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='8171dd61edb1a78b6fd3c05c0524fd51a2401d0a69c5a324a678bff8d3327b6c',
         'r34_prior_regression')
    auth=AuthenticatedArchive(repo,r21,r23);archive=auth.archive
    domain=domain_for(archive); graph=archive.graph();keys=sorted(archive.inventory())
    checks=[];rejections=[]
    def ok(name,condition):
        need(condition,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex))
            rejections.append(name);return
        raise RuntimeError('missing_rejection:'+name)
    def snapshot(w):
        with w.reader.pin() as rows:
            return rows,validate_history(domain,rows)
    def evolve(w,p,contexts=None,revoked=None,sync=True):
        rows,q=snapshot(w)
        tip=w.writer.advance(sha(rows[-1]),q['contexts'] if contexts is None else contexts,
                             q['revoked'] if revoked is None else revoked)
        if sync:need(p.synchronize(w.reader)==1,'single_projection_append')
        return tip
    def copy(src,dst):
        shutil.copyfile(src,dst);return Projection(dst,domain)
    def independently_affected(origin,revoked):
        todo=[origin];seen=set()
        while todo:
            node=todo.pop()
            if node in revoked:return True
            if node not in seen:
                seen.add(node);todo.extend(graph[node])
        return False
    ok('r34_exact_replay',prior['journal_rows']==92 and prior['external_point_rollback_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r35-fixture-') as tmp:
        tmp=Path(tmp)
        paths={label:provision_research_copy(tmp/(label+'.sqlite'),auth.records[label])
               for label in NEW_LABELS}
        terminal_bytes={k:sha(p.read_bytes()) for k,p in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis_copy=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis_copy)
        label='r22-independent-g3';key=label+'/memorial'
        with ProcessWitness(domain) as w:
            ok('separate_witness_process',w.process.is_alive() and w.process.pid!=__import__('os').getpid())
            boundary=ReadBoundary(auth,paths,p,w.reader)
            old={k:boundary.revalidate(k) for k in keys}
            ok('all_25_genesis_roots',all(boundary.read(k,old[k])==archive.restore(k) and
                  not old[k].inner.authority for k in keys))
            deny('read_channel_cannot_advance',lambda:w.reader._rpc.call('advance','',{},[]),'read_channel_operation')
            deny('write_channel_cannot_pin',lambda:w.writer._rpc.call('pin'),'write_channel_operation')
            deny('unbound_comparison',lambda:boundary.revalidate('pair/0/1'),'NO_DATA:unbound_object')
            rows,q=snapshot(w)
            deny('invalid_context',lambda:w.writer.advance(sha(rows[-1]),{**q['contexts'],label:'ACTIVE'},[]),'checkpoint_context')
            deny('unknown_revocation',lambda:w.writer.advance(sha(rows[-1]),q['contexts'],['unknown']),'unknown_revocation')
            deny('no_change',lambda:w.writer.advance(sha(rows[-1]),q['contexts'],[]),'configuration_no_change')

            c={**q['contexts'],label:'memorial'}
            # Witness advances before SQLite. Interrupted projection may not serve.
            evolve(w,p,contexts=c,sync=False)
            deny('witness_ahead_read',lambda:boundary.read(key,old[key]),'projection_witness_mismatch')
            deny('stale_writer_tip',lambda:w.writer.advance(sha(rows[-1]),c,[]),'stale_witness_tip')
            ok('recover_interrupted_append',p.synchronize(w.reader)==1 and p.synchronize(w.reader)==0)
            deny('stale_read_epoch',lambda:boundary.read(key,old[key]),'stale_checkpoint_evidence')
            deny('scope_excludes_basis',lambda:boundary.revalidate(label+'/basis'),'read_context')
            ev=boundary.revalidate(key)
            ok('grave_fresh_read',boundary.read(key,ev)==archive.restore(key) and not ev.inner.authority)
            evolve(w,p,contexts=q['contexts'])
            restored=boundary.revalidate(key)
            deny('context_aba_receipt',lambda:boundary.read(key,old[key]),'stale_checkpoint_evidence')
            deny('prior_epoch_receipt',lambda:boundary.read(key,ev),'stale_checkpoint_evidence')
            ok('context_aba_new_evidence',boundary.read(key,restored)==archive.restore(key))
            # Same final Point, distinct ordered history. EpochEvidence binds
            # the chain, not just generation/context/revocation fields.
            with ProcessWitness(domain) as alternate:
                alt=copy(genesis_copy,tmp/'alternate.sqlite')
                evolve(alternate,alt,contexts={**q['contexts'],label:'profile'})
                evolve(alternate,alt,contexts=q['contexts'])
                ab=ReadBoundary(auth,paths,alt,alternate.reader)
                ae=ab.revalidate(key)
                ok('same_point_distinct_chain',ae.inner==restored.inner and ae.checkpoint!=restored.checkpoint)
                deny('foreign_history_receipt',lambda:ab.read(key,restored),'stale_checkpoint_evidence')
                deny('forked_projection_recovery',lambda:alt.synchronize(w.reader),'projection_not_witness_prefix')

            rollback=copy(genesis_copy,tmp/'rollback.sqlite')
            rb=ReadBoundary(auth,paths,rollback,w.reader)
            deny('local_valid_prefix_rollback',lambda:rb.read(key,old[key]),'projection_witness_mismatch')
            ok('append_only_prefix_repair',rollback.synchronize(w.reader)==2 and rb.read(key,restored)==archive.restore(key))
            rows,q=snapshot(w)
            ahead=copy(p.path,tmp/'ahead.sqlite')
            next_raw=successor(domain,rows[-1],{**q['contexts'],label:'memorial'},q['revoked'])
            with closing(sqlite3.connect(ahead.path)) as db:
                db.execute('INSERT INTO epochs VALUES(?,?,?)',(len(rows),next_raw,sha(next_raw)));db.commit()
            deny('projection_ahead',lambda:ahead.synchronize(w.reader),'projection_not_witness_prefix')
            missing=Projection(tmp/'missing.sqlite',domain)
            mb=ReadBoundary(auth,paths,missing,w.reader)
            deny('missing_projection',lambda:mb.revalidate(key),'NO_DATA:projection_missing')
            ok('missing_projection_not_created',not missing.path.exists())
            deny('projection_terminal_alias',lambda:ReadBoundary(auth,paths,Projection(paths[label],domain),w.reader),'projection_terminal_alias')

            # Pin excludes configuration updates throughout the R34 materialization;
            # an independent SQLite writer is also excluded.
            with boundary._current(key) as (epoch,point,b):
                deny('writer_during_read_pin',lambda:w.writer.advance(sha(rows[-1]),{**q['contexts'],label:'memorial'},q['revoked']),'read_pin_active')
                with closing(sqlite3.connect(p.path,isolation_level=None,timeout=0)) as db:
                    deny('projection_writer_during_read',lambda:db.execute('BEGIN IMMEDIATE'),'locked')
                ok('pinned_materialization',b.read(point,key,restored.inner)==archive.restore(key) and epoch==restored.checkpoint)
            # Deterministic two-contender CAS: both ask for the same change.
            def contender(_):
                try:w.writer.advance(sha(rows[-1]),{**q['contexts'],label:'memorial'},q['revoked']);return 'committed'
                except Held as ex:return str(ex)
            with ThreadPoolExecutor(max_workers=2) as pool:out=sorted(pool.map(contender,range(2)))
            ok('one_of_two_cas_contenders',out==['HOLD:stale_witness_tip','committed'] and p.synchronize(w.reader)==1)
            evolve(w,p,contexts=q['contexts'])
            # Four durable journals and three historical streams share one global
            # revocation configuration. Root selection is checked against R33's
            # genuine origin binding, not a caller-supplied label.
            target=label+':0';evolve(w,p,revoked=[target])
            rows,q=snapshot(w)
            deny('revocation_relaxation',lambda:w.writer.advance(sha(rows[-1]),q['contexts'],[]),'revocation_relaxation')
            deny('revoked_old_receipt',lambda:boundary.read(key,old[key]),'stale_checkpoint_evidence')
            deny('revoked_new_evidence',lambda:boundary.revalidate(key),'revoked_dependency')
            allowed=blocked=0
            for k in keys:
                expected=independently_affected(archive.binding(k).origin,{target})
                try:
                    fresh=boundary.revalidate(k);raw=boundary.read(k,fresh);actual=False
                    need(raw==archive.restore(k),'materialized_root')
                except Held as ex:
                    need('revoked_dependency' in str(ex),'unexpected_hold');actual=True
                need(expected==actual,'cross_stream_revocation_disagreement')
                blocked+=actual;allowed+=not actual
            ok('all_25_global_revocation_reads',allowed+blocked==25 and allowed>0 and blocked>0)
            # Local checkpoint and durable lifecycle can both be rolled back.
            # Retained witness rejects the first; exact R34 replay rejects the second.
            trunc=tmp/'terminal-prefix.sqlite';shutil.copyfile(paths[label],trunc)
            with closing(sqlite3.connect(trunc)) as db:
                db.execute('DROP TRIGGER no_delete_journal')
                db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
            local=copy(genesis_copy,tmp/'joint-rollback.sqlite')
            joint=ReadBoundary(auth,{**paths,label:trunc},local,w.reader)
            deny('joint_local_rollback',lambda:joint.revalidate(key),'projection_witness_mismatch')
            need(local.synchronize(w.reader)==len(rows)-1,'joint_prefix_recovery')
            deny('terminal_prefix_after_projection_recovery',lambda:joint.revalidate(key),'external_checkpoint_mismatch')
            # Test cumulative revocations on all 99 genuine nodes. Gate.check
            # is tested on all 25 roots per configuration; R34 durable reads
            # were exercised separately for the 25-root cross-stream case.
            cumulative_pairs=cumulative_held=cumulative_allowed=0
            prev_blocked=set()
            order=[target]+[n for n in domain.nodes if n!=target]
            for i,n in enumerate(order,1):
                if i>1:
                    r0,s0=snapshot(w)
                    evolve(w,p,revoked=sorted(set(s0['revoked'])|{n}))
                hist,s=snapshot(w)
                need(set(s['revoked'])==set(order[:i]),'cumulative_revocation_inventory')
                affected_now=set()
                for k in keys:
                    stream=k.split('/')[0];tip,succ,mem=archive.terminal(stream)
                    pt=Point(stream,tip,'GRAVE',succ,mem,s['generation'],s['contexts'][stream],tuple(s['revoked']))
                    expect=independently_affected(archive.binding(k).origin,set(s['revoked']))
                    try:Gate(archive,lambda:pt).check(pt,k);actual=False
                    except Held as ex:
                        need('revoked_dependency' in str(ex),'cumulative_hold_reason');actual=True
                    need(actual==expect,'cumulative_closure_disagreement')
                    cumulative_pairs+=1;cumulative_held+=actual;cumulative_allowed+=not actual
                    if actual:affected_now.add(k)
                need(prev_blocked<=affected_now,'revocation_resurrection')
                prev_blocked=affected_now
            final_rows,final=snapshot(w)
            ok('all_99_cumulative_witness_updates',len(final['revoked'])==99 and len(prev_blocked)==25 and cumulative_pairs==2475)
            with p.tx() as db:p.exact(db,final_rows)
            ok('all_final_projection_rows_exact',final['generation']==103 and len(final_rows)==104)
            deny('final_revoked_root',lambda:boundary.revalidate(key),'revoked_dependency')
            # Retain the boundary counterexample: replacing the whole trust
            # domain by a fresh genesis witness destroys revocation history.
            reset=copy(genesis_copy,tmp/'all-trust-reset.sqlite')
            with ProcessWitness(domain) as replacement:
                resurrect=ReadBoundary(auth,paths,reset,replacement.reader)
                total_trust_loss_counterexample=resurrect.read(key,old[key])==archive.restore(key)
            ok('total_trust_loss_obstruction_retained',total_trust_loss_counterexample)
            ok('terminal_fixture_bytes_unchanged',terminal_bytes=={k:sha(v.read_bytes()) for k,v in paths.items()})
            final_tip=sha(final_rows[-1])
        deny('dead_witness_no_reinitialization',lambda:boundary.revalidate(key),'NO_DATA:external_witness')

    return dict(status='R35_SCOPED_MONOTONE_WITNESS_PASS',prior_r34_exact=True,
        histories=7,journal_rows=92,roots=25,causal_nodes=99,
        global_read_allowed=allowed,global_read_held=blocked,
        cumulative_pairs=cumulative_pairs,cumulative_held=cumulative_held,cumulative_allowed=cumulative_allowed,
        witness_generations=final['generation'],projection_rows=len(final_rows),final_tip=final_tip,
        checks=checks,rejections=rejections,total_trust_loss_counterexample=total_trust_loss_counterexample,
        separate_process_fixture=True,retained_witness_required=True,
        durable_external_authority=False,physical_host_independence='NO_DATA',
        atomic_external_delivery=False,actual_revocation=False,production_authority=False,
        r33_r2_integrated=False,r32_native_semantic_bridge=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
