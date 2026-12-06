"""R54: connect a certified R53 GRAVE to the existing R37 credential fence.

No new issuer, lifecycle engine, credential registry, or durable manager.
This is a retained-owner research boundary, not a Python security sandbox.
"""
from pathlib import Path
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r53'))
from launch_selector import identities,execute_case,MODES,r22,core,need,seal,sha
from coordinator_transfer import state_image
from bound_archive import Held

RECEIPT='research/minimal_core/evidence/r53/independent-ci-47640625301-job-146053945402.json'
PIN='7324355835e8c640d355ca4dc56c6b8cd195760d'
RESULT='d088c0b70b8f4809b761f387f49019e2d1cf53ef4e0cfc4f64f521e2b1b980ac'
TIP='8885848b7500c9f9c7e46afe3e77466778d1bfc463f51915674dc64012adb317'
NAMES=('basis.json','journal.jsonl','memorial.json','comparison.json','archive-identity.json')

def verify_archive(repo,directory,expected_tip):
    if expected_tip!=TIP:raise Held('HOLD:launch_grave_tip_mismatch')
    ev=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
    need(ev['status']=='R53_INDEPENDENT_MATCH_SCOPED_ONLY' and
         ev['independent']['conclusion']=='success' and ev['result']['result_sha256']==RESULT,
         'R53_independent_identity')
    need({p.name for p in Path(directory).iterdir()}==set(NAMES),'R53_inventory')
    raw={n:(Path(directory)/n).read_bytes() for n in NAMES}
    for n,v in raw.items():
        need(sha(v)==ev['independent']['artifact']['members']['normal-replay/'+n],'R53_member:'+n)
    b=json.loads(raw['basis.json']);m=json.loads(raw['memorial.json'])
    meta=json.loads(raw['archive-identity.json']);c=json.loads(raw['comparison.json'])
    need(meta==ev['result']['lifecycle'] and meta['terminal_tip']==expected_tip and
         meta['rows']==16 and sha(core.seal(b))==meta['basis_sha256'],'R53_archive_identity')
    state=r22.restore(dict(mode='new',basis=b,policy=meta['policy'],keyprefix=meta['keyprefix'],
        raw=raw['journal.jsonl'],tip=meta['terminal_tip'],memorial=m,
        archive_sha256=meta['archive_sha256'],rows=meta['rows']))['state']
    old,new,source=identities(repo)
    need(state['phase']=='GRAVE' and state['successor_selected'] and not state['leases'] and
         b['old_targets']==old and b['successor_entries']==[new] and
         m['retired']==old and m['generation']==6 and m['read_only'] and m['non_resurrection'] and
         not m['repository_deleted'] and not m['old_authority_transferred'] and
         not b['authority_granted'] and not b['production_cutover'],'R53_grave_scope')
    need(len(c['baseline'])==8 and c['baseline']==c['post_close'] and c['post_grave']==c['baseline'][4:] and
         [(v['incarnation'],v['mode']) for v in c['baseline']]==[(i,mode) for i in (1,20) for mode in MODES],
         'R53_comparison_identity')
    return old,new,source,c,meta

def transfer_name(new,prior_term,state_hash):
    return 'r54:'+sha(seal([TIP,new['sha256'],prior_term,state_hash]))

def activate(repo,directory,expected_tip,domain,controller,expected_term,expected_state,*,fixture_interrupt=False):
    _,new,_,_,_=verify_archive(repo,directory,expected_tip)
    # Existing retained credential and witness boundary, not a GRAVE-issued token.
    with controller._fence.use(controller._token) as group:
        need(group.domain.identity==domain.identity,'launch_domain')
    name=transfer_name(new,expected_term,expected_state)
    return controller.handover(name,expected_term,expected_state,fixture_interrupt=fixture_interrupt)

def launch(repo,directory,expected_tip,controller,expected_term,entry,mode,inc,
           inputs,a,domain,profile,transcripts,probe):
    _,new,_,comparison,_=verify_archive(repo,directory,expected_tip)
    f=controller._fence
    # The very same R37 credential is checked before any worker is created.
    # Retain its existing lock and the three unanimous witness pins until
    # the isolated R52 worker is confirmed stopped.
    with f.use(controller._token) as group:
        need(f.tip==expected_term,'launch_term_mismatch')
        need(group.domain.identity==domain.identity,'launch_domain')
        rec=json.loads(f.records[-1])
        need(len(f.records)>1 and rec['new']==transfer_name(new,rec['parent'],rec['state']) and
             f.name==rec['new'] and rec['parent']==sha(f.records[-2]),'launch_transfer_missing')
        need(entry==new,'launch_profile_retired_or_unknown')
        need(type(mode) is str and mode in MODES and type(inc) is int and inc in (1,20) and
             inc in transcripts,'launch_scope')
        with group.pin():
            need(sha(state_image(group))==rec['state'],'launch_transfer_state_changed')
            raw,tip=transcripts[inc]
            result=execute_case(inputs,a,domain,profile,raw,tip,mode,False,probe)
            expected=[v for v in comparison['baseline'] if v['incarnation']==inc and v['mode']==mode]
            need(expected==[result],'R53_successor_comparison')
            return result
