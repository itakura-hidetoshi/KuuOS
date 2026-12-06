"""R47 actual R45/R46 historical archive compression and selective reconstruction."""
from pathlib import Path
import json,sys,tempfile,copy
from historical_image import documents,build,Image,derive,TIP,need,seal,sha
from monotone_read import domain_for
from terminal_read import AuthenticatedArchive
from grave_transfer import GraveArchive
from recovery_service import RecoveryLog,RecoveryOwner
from test_scoped_selector import capture
from test_recovery_service import run as prior_run

R46_RESULT='483ba5b0b44cd42065d1a73ed1aefe285113263c3b42971d16a132c3123c25e6'
R46_TIP='52a563eb45ef3a1497f7096902b098188b246791a211c1f8276dcf00a5942c4c'

def run(repo,r21,r23,r42,r45,r46,out):
    data,pins=documents(repo,r45,r46)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    grave=GraveArchive.load(r42);profile,_=grave.verify(repo,TIP);profile=profile['sha256']
    keys=tuple(sorted(a.inventory()))
    checks=[];rejections=[];view_stats=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    with tempfile.TemporaryDirectory(prefix='r47-fixture-') as tmp:
        tmp=Path(tmp)
        prior=prior_run(repo,r21,r23,r42,r45,tmp/'prior')
        ok('R46_exact_replay_and_four_outputs',sha(seal(prior)+b'\n')==R46_RESULT and
           all((tmp/'prior'/n).read_bytes()==b for k,b in data.items() if k.startswith('r46/') for n in (k.split('/')[1],)))
        packed,pin=build(a,domain,profile,data,pins)
        image=Image(a,domain,profile,packed,pin)
        session=image.session()
        all_docs=session.audit_all()
        ok('six_original_documents_exact',all_docs==data and len(data)==6)
        original=sum(len(v) for v in data.values());compact=len(packed)
        ok('complete_image_smaller_than_source_bytes',compact<original)
        m=session.m
        ok('fixed_roster_eight_observations',m['observed_incarnations']==[1,2,3,4,5,6,7,9] and len(m['views'])==8)
        ok('reservation_only_not_observation',m['reservation_only']==[8])
        deny('reservation_8_not_observed',lambda:image.session().observation(8),'observed_incarnation')
        deny('unknown_incarnation',lambda:image.session().observation(10),'observed_incarnation')
        deny('missing_manifest_pin',lambda:Image(a,domain,profile,packed,None),'historical_manifest_pin')
        deny('wrong_manifest_pin',lambda:Image(a,domain,profile,packed,'0'*64),'manifest_pin')
        deny('wrong_profile',lambda:Image(a,domain,'0'*64,packed,pin),'image_scope')
        # Each view is independently reconstructed from the minimal ordered
        # transcript prefix; no prior worker launch or unrelated suffix fetch.
        observed={}
        for k in ('r45/restart-observations.json','r46/crash-observations.json'):
            for v in json.loads(data[k]):observed[v['incarnation']]=v
        for inc in m['observed_incarnations']:
            s=image.session();v=s.observation(inc)
            need(v==observed[inc],'selective_view')
            vid=m['by_incarnation'][str(inc)];spec=m['views'][vid]
            need(s.decoded==[x['key'] for x in m['anchors'][:spec['prefix']]],'selective_root_inventory')
            view_stats.append(dict(incarnation=inc,view_id=vid,source=spec['source'],index=spec['index'],
                observation_sha256=spec['sha256'],prefix_rows=len(s.decoded),policy_rows=len(v['policy_history']),
                term_rows=len(v['term_records']),allowed=v['allowed'],held=v['held']))
        ok('all_eight_selective_views_exact',len(view_stats)==8)
        ok('same_policy_distinct_lineage',observed[1]['checkpoint']==observed[2]['checkpoint'] and
            observed[1]['term']!=observed[2]['term'] and
            observed[7]['state']['checkpoint']==observed[9]['state']['checkpoint'] and
            observed[7]['state']['term']!=observed[9]['state']['term'] and
            len(set(v['view_id'] for v in view_stats))==8)
        ok('early_view_excludes_unrelated_suffix',view_stats[0]['prefix_rows']==2 and
           view_stats[-1]['prefix_rows']==14 and len(m['anchors'])==14)
        # A missing last anchor is local: an early view still reconstructs,
        # later view and global audit cannot certify. No fallback summary.
        x=json.loads(packed);last=m['anchors'][-1]['key'];first=m['anchors'][0]['key']
        del x['codec']['roots'][last]
        broken=Image(a,domain,profile,seal(x)+b'\n',pin)
        ok('unrelated_missing_anchor_preserves_early_view',broken.session().observation(1)==observed[1])
        deny('required_anchor_missing',lambda:broken.session().observation(9),'root_missing')
        deny('incomplete_global_audit',lambda:broken.session().audit_all(),'codec_root_inventory')
        x=json.loads(packed);x['codec']['roots'][first]=copy.deepcopy(x['codec']['roots'][last])
        swapped=Image(a,domain,profile,seal(x)+b'\n',pin)
        deny('content_address_cross_root',lambda:swapped.session().observation(1),'trusted_root_mismatch')
        x=json.loads(packed);x['codec']['roots'][last]['template']['seq']=999
        corrupt=Image(a,domain,profile,seal(x)+b'\n',pin)
        deny('tampered_anchor_content',lambda:corrupt.session().observation(9),'reconstructed_root_mismatch')
        x=json.loads(packed);x['manifest']['reservation_only']=[]
        deny('tampered_manifest',lambda:Image(a,domain,profile,seal(x)+b'\n',pin),'manifest_pin')
        x=json.loads(packed);x['manifest']['authority_granted']=True
        deny('authority_promotion',lambda:Image(a,domain,profile,seal(x)+b'\n',sha(seal(x['manifest']))),'image_scope')
        deny('unknown_source',lambda:image.session().document('unbound'),'historical_source')
        ok('source_identity_and_death_bindings_retained',json.loads(all_docs['r46/death-observations.json'])==
           json.loads(data['r46/death-observations.json']) and m['sources']['r45/transcript.jsonl']['artifact']==15976723645 and
           m['sources']['r46/transcript.jsonl']['artifact']==15977437425)
        # Actual new worker is reconstructed from the exact recovered R46
        # transcript, not a synthetic latest state or a manufactured receipt.
        # Full R46 live replay remains mandatory.
        raw=image.session().document('r46/transcript.jsonl')
        log=RecoveryLog(tmp/'continuation.jsonl',domain,profile,raw,R46_TIP)
        owner=RecoveryOwner((repo,r21,r23,r42),log)
        last_obs=image.session().observation(9)
        owner.last=dict(term_records=last_obs['term_records'],state=dict(term=last_obs['state']['term']))
        read,ready=owner.start()
        try:
            continuation=log.path.read_bytes()
            v=derive(domain,profile,continuation,log.tip)
            ok('new_worker_pure_history_matches_live',ready['incarnations']==10 and
               ready['policy_history']==v['policy_history'] and ready['term_records']==v['term_records'] and ready['state']==v['state'])
            ok('original_history_exact_prefix',continuation.startswith(raw) and
               ready['term_records'][:len(last_obs['term_records'])]==last_obs['term_records'] and
               ready['policy_history']==last_obs['policy_history'])
            now=read.call('immediate',keys)
            ok('all_25_revocations_preserved_on_live_restart',not now[2] and len(now[1])==25 and not now[3]
               and ready['state']['revoked']==last_obs['state']['revoked'] and
               ready['state']['term']!=last_obs['state']['term'])
            deny('historical_view_not_live_evidence',lambda:read.call('batch_read',last_obs),'bundle_schema')
        finally:
            need(owner.stop()==ready,'continuation_stop')
        ok('source_documents_unchanged',documents(repo,r45,r46)==(data,pins) and
           grave.verify(repo,TIP)[0]['sha256']==profile)
        report=dict(manifest_sha256=pin,source_bytes=original,image_bytes=compact,anchor_rows=len(m['anchors']),
                    codec_roots=len(session.p['roots']),codec_objects=len(session.p['objects']),
                    views=view_stats,original_documents=sorted(data),full_audit_root_decodes=len(session.decoded),
                    authority_granted=False,execution_permission=False)
        payloads={'image.json':packed,'restore-report.json':seal(report)+b'\n',
                  'continuation.jsonl':continuation,'continuation-observation.json':seal(ready)+b'\n'}
        out.mkdir(parents=True,exist_ok=True)
        for n,b in payloads.items():(out/n).write_bytes(b)
    return dict(status='R47_SCOPED_HISTORICAL_IMAGE_PASS',prior_r46_exact=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,
        original_documents=6,source_bytes=original,image_bytes=compact,manifest_sha256=pin,
        anchor_rows=14,observed_incarnations=m['observed_incarnations'],reservation_only=[8],
        selective_prefix_rows=[v['prefix_rows'] for v in view_stats],
        selective_policy_rows=[v['policy_rows'] for v in view_stats],
        selective_term_rows=[v['term_rows'] for v in view_stats],
        full_audit_root_decodes=len(session.decoded),codec_roots=len(session.p['roots']),codec_objects=len(session.p['objects']),
        actual_new_worker_incarnation=10,live_restart_allowed=0,live_restart_held=25,
        output_member_sha256={n:sha(b) for n,b in payloads.items()},checks=checks,rejections=rejections,
        original_bytes_preserved=True,existing_codec_reused=True,historical_derivation_not_observation=True,
        prior_obstructions_preserved=True,retained_manifest_pin_required=True,
        live_boot_replay_omitted=False,source_retirement=False,production_authority=False,
        execution_permission=False,all_input_refinement=False,formal_python_refinement=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:8]))).decode())
