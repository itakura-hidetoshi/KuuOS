"""R54 fixed-scope experiment; no production or global revocation."""
from pathlib import Path
import json,sys,tempfile,shutil
from launch_admission import activate,launch,verify_archive,transfer_name,TIP as GRAVE_TIP
from launch_selector import (certified_inputs,identities,execute_case,MODES,TIP,
    GraveArchive,need,seal,sha,common)
from terminal_read import AuthenticatedArchive
from monotone_read import domain_for
from coordinator_transfer import CoordinatorFence
from test_scoped_selector import capture

def run(repo,r21,r23,r42,r52,r53,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last,_=certified_inputs(repo,r52,domain,profile)
    lines=data['continuation.jsonl'].splitlines()
    transcripts={1:(b'\n'.join(lines[:2])+b'\n',sha(lines[1])),20:(data['continuation.jsonl'],last['transcript_tip'])}
    inputs=(repo,r21,r23,r42);checks=[];rejections=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn)
        need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]))
        rejections.append(n)
    old,new,source,comparison,meta=verify_archive(repo,r53,GRAVE_TIP)
    ok('R53_actual_GRAVE_replay',meta['rows']==16 and len(old)==4 and len(comparison['baseline'])==8)
    def invoke(c,term,entry,mode='direct',inc=20,grave_tip=GRAVE_TIP,directory=r53):
        return launch(repo,directory,grave_tip,c,term,entry,mode,inc,
            inputs,a,domain,profile,transcripts,probe)
    methods=[(common.batch.BatchWorker,'__init__'),(common.seed.SeedWorker,'__init__'),
             (common.direct.DirectWorker,'__init__')]
    saved=[getattr(cls,n) for cls,n in methods];attempts=[]
    def forbidden(*args,**kwargs):
        attempts.append('old_entry');raise RuntimeError('old_entry')
    try:
        for cls,n in methods:setattr(cls,n,forbidden)
        # This is a fresh fixture instance of the existing R37 fence, NOT
        # recovery of a live R53 worker or a new kind of trust registry.
        with CoordinatorFence(domain,name='r54-legacy-launch-owner') as f:
            former=f.controller();term,image=former.checkpoint();old_port=former.reader
            deny('before_transfer',lambda:invoke(former,term,new),'launch_transfer_missing')
            deny('bad_grave_tip',lambda:activate(repo,r53,'0'*64,domain,former,term,image),'launch_grave_tip_mismatch')
            with tempfile.TemporaryDirectory(prefix='r54-tamper-') as tmp:
                bad=Path(tmp)/'bad';shutil.copytree(r53,bad)
                p=bad/'memorial.json';p.write_bytes(p.read_bytes()+b' ')
                deny('tampered_GRAVE',lambda:activate(repo,bad,GRAVE_TIP,domain,former,term,image),'R53_member:memorial.json')
            deny('wrong_transfer_term',lambda:activate(repo,r53,GRAVE_TIP,domain,former,'0'*64,image),'stale_coordinator_tip')
            deny('wrong_transfer_state',lambda:activate(repo,r53,GRAVE_TIP,domain,former,term,'0'*64),'stale_transfer_state')
            deny('interrupted_transfer',lambda:activate(repo,r53,GRAVE_TIP,domain,former,term,image,fixture_interrupt=True),'injected_transfer_interruption')
            ok('failed_transfers_preserve_old_credential',former.checkpoint()==(term,image) and len(f.records)==1)
            current=activate(repo,r53,GRAVE_TIP,domain,former,term,image)
            tip,now_image=current.checkpoint()
            ok('actual_R37_transfer',tip!=term and now_image==image and f.name==transfer_name(new,term,image) and
               f.retired=={'r54-legacy-launch-owner'} and len(f.records)==2)
            deny('old_checkpoint',former.checkpoint,'inactive_coordinator')
            def pin_old():
                with old_port.pin():return True
            deny('old_read_port',pin_old,'inactive_coordinator')
            deny('old_transfer_replay',lambda:activate(repo,r53,GRAVE_TIP,domain,former,term,image),'inactive_coordinator')
            for p in old:
                mode=p['mode']
                deny('old_credential_'+mode,lambda p=p,mode=mode:invoke(former,tip,p,mode),'inactive_coordinator')
                deny('old_credential_successor_'+mode,lambda mode=mode:invoke(former,tip,new,mode),'inactive_coordinator')
                deny('new_credential_old_profile_'+mode,lambda p=p,mode=mode:invoke(current,tip,p,mode),'launch_profile_retired_or_unknown')
            deny('stale_launch_term',lambda:invoke(current,term,new),'launch_term_mismatch')
            deny('unknown_mode',lambda:invoke(current,tip,new,'unknown'),'launch_scope')
            deny('unbound_incarnation',lambda:invoke(current,tip,new,'direct',8),'launch_scope')
            deny('retired_owner_identity',lambda:current.handover('r54-legacy-launch-owner',tip,now_image),'coordinator_identity')
            # Re-obtaining the CURRENT controller is permitted for the trusted
            # fixture owner; it does not reopen an old logical launch profile.
            reacquired=f.controller()
            deny('reacquired_credential_old_profile',lambda:invoke(reacquired,tip,old[-1]),'launch_profile_retired_or_unknown')
            ok('reacquired_current_checkpoint',reacquired.checkpoint()==(tip,image))
            actual=[invoke(current,tip,new,mode,inc) for inc in (1,20) for mode in MODES]
            ok('eight_actual_common_launches',actual==comparison['baseline'] and not attempts)
            ok('fence_and_witness_state_retained',current.checkpoint()==(tip,image) and len(f.records)==2)
            records=[json.loads(v) for v in f.records]
        deny('closed_retained_fence',lambda:invoke(current,tip,new),'inactive_coordinator')
    finally:
        for (cls,n),v in zip(methods,saved):setattr(cls,n,v)
    ok('no_retired_entry_inside_gate',not attempts and identities(repo)[2]==source)
    # The owner of all Python source and process state can still invoke the
    # archived raw constructor outside the controlled boundary. Do NOT claim
    # to have solved arbitrary trusted-owner or total-trust-reset attacks.
    raw=execute_case(inputs,a,domain,profile,*transcripts[20],'direct',True,probe)
    ok('raw_owner_outside_gate_obstruction',raw==comparison['baseline'][-1])
    ok('R53_archive_unchanged',verify_archive(repo,r53,GRAVE_TIP)[4]==meta)
    out.mkdir(parents=True,exist_ok=True)
    for n,v in [('transfer.json',records),('comparisons.json',actual),
                ('boundary.json',dict(grave_tip=GRAVE_TIP,transfer_tip=tip,prior_term=term,
                                      state_sha256=image,raw_owner_obstruction=raw))]:
        (out/n).write_bytes(seal(v)+b'\n')
    return dict(status='R54_SCOPED_LAUNCH_CREDENTIAL_PASS',checks=checks,rejections=rejections,
        roots=25,retired_profiles=4,retired_modules=0,common_launches=len(actual),
        retired_entry_calls_inside_gate=len(attempts),successor_modes=list(MODES),
        R53_terminal_tip=GRAVE_TIP,transfer_tip=tip,fixture_new_fence_instance=True,
        old_coordinator_credential_revoked=True,scoped_launch_admission=True,
        raw_owner_outside_gate_obstruction=True,total_trust_reset_counterexample_retained=True,
        new_credential_registry=False,global_old_route_revocation=False,production_authority=False,
        execution_permission=False,source_retirement=False,prior_nested_runtime_replayed=False,
        formal_python_refinement=False,lean_executed=False,
        replay_sha256={p.name:sha(p.read_bytes()) for p in sorted(out.iterdir())})
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:8]))).decode())
