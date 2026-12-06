"""R38 exact finite shadow comparison on R37's actual authenticated roots."""
from contextlib import contextmanager
from dataclasses import asdict,replace
from pathlib import Path
import json,sqlite3,sys,tempfile,shutil

from shared_read import SharedRead, Bundle, Scope, pack_legacy, expand, encode, decode, refusal, Held, need, seal, sha
from coordinator_transfer import CoordinatorFence, CoordinatorRead
from monotone_read import Projection, domain_for, validate_history
from terminal_read import AuthenticatedArchive, provision_research_copy, NEW_LABELS
from test_coordinator_transfer import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='5c39ae01f69873be2307182eeb0d74871cc5dd80b09d7d81300254b84b9830cd','prior_R37_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));checks=[];rejections=[];observations=[]
    def ok(name,value):
        need(value,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex));rejections.append(name);return
        raise RuntimeError('missing_rejection:'+name)
    def collect(items,fn):
        accepted=[];rejected=[]
        for key,value in items:
            try:accepted.append((key,fn(key,value)))
            except (ValueError,sqlite3.DatabaseError) as ex:rejected.append(refusal(key,ex))
        return tuple(accepted),tuple(rejected)
    def config(c):
        with c.reader.pin() as rows:return validate_history(domain,rows)
    ok('R37_exact_replay',prior['coordinator_transfers']==3 and prior['total_trust_reset_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r38-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        original={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0';safe='r18-initial/memorial'
        with CoordinatorFence(domain) as f:
            c=f.controller()
            old=CoordinatorRead(auth,paths,p,c);new=SharedRead(auth,paths,p,c)
            def compare(name,requested=keys):
                # Instrument only the number of common scope acquisitions,
                # not wall clock time. No source or implementation edits.
                group=f._group;pin=group.pin;exact=p.exact
                count={'pin':0,'projection':0}
                @contextmanager
                def counted_pin():
                    count['pin']+=1
                    with pin() as rows:yield rows
                def counted_exact(db,rows):
                    count['projection']+=1;return exact(db,rows)
                group.pin=counted_pin;p.exact=counted_exact
                try:
                    legacy,lr=collect(tuple((k,None) for k in requested),lambda k,_:old.revalidate(k))
                    raw,rr=collect(legacy,old.read)
                    old_counts=dict(count)
                    count.update(pin=0,projection=0)
                    bundle,nr=new.revalidate(requested)
                    restored=decode(encode(bundle))
                    readout,br=new.read(restored)
                    new_counts=dict(count)
                finally:
                    group.pin=pin;p.exact=exact
                need(legacy==expand(bundle) and bundle==restored and lr==nr and raw==readout and rr==br,
                    'shadow_comparison:'+name)
                need(all(v==a.restore(k) for k,v in raw) and
                    all(not e.authority for _,e in bundle.entries),'root_or_authority')
                need(old_counts=={'pin':len(requested)+len(legacy),'projection':len(requested)+len(legacy)}
                    and new_counts=={'pin':2,'projection':2},'scope_counts')
                if legacy:need(pack_legacy(legacy)==bundle,'legacy_roundtrip')
                # Compare canonical JSON encodings of identical evidence fields,
                # not object heap size or the original archival payload.
                before=len(seal([dict(key=k,evidence=asdict(e)) for k,e in legacy]))
                after=len(encode(bundle))
                observations.append(dict(stage=name,roots=len(requested),allowed=len(raw),held=len(lr),
                    legacy_bytes=before,shared_bytes=after,legacy_scope=old_counts,shared_scope=new_counts))
                return bundle
            initial=compare('genesis')
            ok('genesis_exact_25_roots',len(initial.entries)==25)
            ok('genesis_shared_bytes_smaller',observations[-1]['shared_bytes']<observations[-1]['legacy_bytes'])
            deny('duplicate_requested_key',lambda:new.revalidate((key,key)),'duplicate_root_key')
            deny('duplicate_bundle_key',lambda:new.read(replace(initial,entries=(initial.entries[0],initial.entries[0]))),'duplicate_root_key')
            deny('noncanonical_wire',lambda:decode(encode(initial)+b'\n'),'noncanonical_wire')
            deny('invalid_scope',lambda:new.read(replace(initial,scope=replace(initial.scope,term='bad'))),'scope_schema')
            # All malformed inner fields still traverse the genuine Gate
            # at a current, compatible scope. One valid neighbor remains.
            k,e=initial.entries[0];other=initial.entries[1]
            for field,value in [('point','0'*64),('binding','0'*64),('content','0'*64),('authority',True)]:
                bad=Bundle(initial.scope,((k,replace(e,**{field:value})),other))
                legacy_raw,legacy_bad=collect(expand(bad),old.read)
                actual_raw,actual_bad=new.read(bad)
                need((legacy_raw,legacy_bad)==(actual_raw,actual_bad)
                     and len(actual_raw)==len(actual_bad)==1,'tamper:'+field)
            ok('four_tampered_fields_preserve_local_refusal',True)
            # Unknown roots are preserved, not conflated with revoked roots.
            _,lr=collect((('pair/0/1',None),),lambda k,_:old.revalidate(k))
            empty,nr=new.revalidate(('pair/0/1',))
            ok('unbound_root_refusal_preserved',not empty.entries and lr==nr and lr[0][1]=='Missing')
            q=config(c);req=c.prepare(q['contexts'],[target])
            deny('partial_update',lambda:c.submit(req,fixture_interrupt_after=1),'injected_partial_update')
            deny('pending_scope_read',lambda:new.read(initial),'pending_witness_update')
            ok('exact_pending_recovery',c.recover()==2)
            deny('projection_behind',lambda:new.revalidate(keys),'projection_witness_mismatch')
            ok('projection_reconciled',p.synchronize(c.reader)==1)
            deny('stale_epoch_bundle',lambda:new.read(initial),'stale_checkpoint_evidence')
            first=compare('revoked')
            ok('revocation_exact_partition',len(first.entries)==17)
            q=config(c);ctx={**q['contexts'],'r18-initial':'memorial'}
            c.submit(c.prepare(ctx,q['revoked']));p.synchronize(c.reader)
            narrow=compare('context_narrowed')
            ok('context_narrowing_preserved',len(narrow.entries)==15)
            q=config(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'all'},q['revoked']));p.synchronize(c.reader)
            restored=compare('context_restored')
            deny('context_aba_old_bundle',lambda:new.read(first),'stale_checkpoint_evidence')
            deny('mixed_legacy_scope',lambda:pack_legacy((expand(initial)[0],expand(restored)[1])),'mixed_scope')
            ok('context_restored_partition',len(restored.entries)==17)
            roster=f._group.membership_tip;c.rotate_member('a','d',roster)
            deny('stale_membership_bundle',lambda:new.read(restored),'stale_membership_evidence')
            rotated=compare('member_rotated')
            term,state=c.checkpoint();former=c;former_read=new
            c=c.handover('coordinator-1',term,state)
            old=CoordinatorRead(auth,paths,p,c);new=SharedRead(auth,paths,p,c)
            deny('retired_compact_port',lambda:former_read.revalidate(keys),'inactive_coordinator')
            deny('stale_coordinator_bundle',lambda:new.read(rotated),'stale_coordinator_evidence')
            transferred=compare('coordinator_transferred')
            ok('membership_and_term_independent',rotated.scope.checkpoint==transferred.scope.checkpoint and
                rotated.scope.membership==transferred.scope.membership and rotated.scope.term!=transferred.scope.term)
            q=config(c);c.submit(c.prepare(q['contexts'],sorted([target,'r18-initial:0'])));p.synchronize(c.reader)
            final=compare('second_revocation')
            ok('final_exact_partition',len(final.entries)==3)
            # A full batch is not a global proof. Projection/terminal corruption
            # has different scopes. A missing one of the four terminal DBs
            # must not hide its local NO_DATA or change unrelated roots.
            missing=tmp/'missing.sqlite'
            broken={**paths,label:missing}
            legacy_bad=CoordinatorRead(auth,broken,p,c);batch_bad=SharedRead(auth,broken,p,c)
            # On a revoked stream the terminal DB check runs before R33 guard.
            old_results,old_fail=collect(tuple((k,None) for k in keys),lambda k,_:legacy_bad.revalidate(k))
            bb,bf=batch_bad.revalidate(keys)
            ok('missing_terminal_local_obstruction',expand(bb)==old_results and bf==old_fail and
                any(t=='Missing' and 'durable_copy_missing' in msg for _,t,msg in bf) and not missing.exists())
            rollback=tmp/'rollback.sqlite';shutil.copyfile(genesis,rollback)
            deny('rolled_back_projection',lambda:SharedRead(auth,paths,Projection(rollback,domain),c).read(final),'projection_witness_mismatch')
            # Re-read after all shadow operations; original terminal bytes
            # unchanged. No retirement or permission is manufactured.
            reobs=compare('reobservation')
            ok('reobservation_nonworsening',reobs==final and observations[-1]['allowed']==3)
            ok('terminal_bytes_preserved',original=={k:sha(v.read_bytes()) for k,v in paths.items()})
        deny('closed_port',lambda:new.revalidate(keys),'inactive_coordinator')
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            reset_read=SharedRead(auth,paths,Projection(reset,domain),replacement.controller())
            raw,rejected=reset_read.read(initial)
            obstruction=len(raw)==25 and not rejected
            ok('total_trust_reset_obstruction_retained',obstruction)
    return dict(status='R38_SCOPED_SHARED_READ_PASS',prior_r37_exact=True,
        roots=25,causal_nodes=99,histories=7,journal_rows=92,
        observations=observations,checks=checks,rejections=rejections,
        total_trust_reset_counterexample=obstruction,prior_routes_preserved=True,
        no_new_authority_layer=True,formal_python_refinement=False,
        global_atomic_delivery=False,production_authority=False,
        actual_revocation=False,old_routes_graved=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
