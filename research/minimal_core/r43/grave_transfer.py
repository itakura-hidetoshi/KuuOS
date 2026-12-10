"""R43: bind a certified GRAVE profile to an existing R37 fence transfer.

No new issuer, no new lifecycle transition, no persistent new fence.
The owner is trusted, owns the R37 capability, and explicitly chooses
the transfer. The archived GRAVE record is evidence, not authority.
"""
from pathlib import Path
from dataclasses import dataclass
import json,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r42'))
from scoped_selector import profile_identities,OPS,ReadKernel,core
from terminal_read import r22
from monotone_read import ReadBoundary
from bound_archive import Held,need,sha,seal

RECEIPT='research/minimal_core/evidence/r42/independent-ci-47620844678-job-145991338734.json'
PIN='067b460d3d764646f5a47d1967b9244fc4a64d0c'
TIP='74e2c97a8896b0eab10a6cb50dd1ce3ec171c19a7936bae9761f64f5c9a144b9'
RESULT='eb4043b103d2de97fe56b0f5cb2c5ba1c01020ab58dc2643f5b104f4b66bf54f'

@dataclass(frozen=True)
class GraveArchive:
    basis: bytes
    journal: bytes
    memorial: bytes
    probe: bytes
    identity: bytes

    @classmethod
    def load(cls,path):
        p=Path(path)
        names=('basis.json','journal.jsonl','memorial.json','probe.json','archive-identity.json')
        need({f.name for f in p.iterdir()}==set(names),'archive_inventory')
        return cls(*( (p/n).read_bytes() for n in names))

    def verify(self,repo,expected_tip):
        if expected_tip!=TIP:raise Held('HOLD:grave_tip_mismatch')
        receipt=json.loads(r22.fixed(Path(repo)/RECEIPT,PIN))
        need(receipt['status']=='R42_INDEPENDENT_MATCH_SCOPED_ONLY' and
             receipt['independent']['conclusion']=='success' and
             receipt['result']['result_sha256']==RESULT,'independent_grave_evidence')
        members=receipt['independent']['artifact']['members']
        names=('basis.json','journal.jsonl','memorial.json','probe.json','archive-identity.json')
        for n,raw in zip(names,(self.basis,self.journal,self.memorial,self.probe,self.identity)):
            need(type(raw) is bytes and sha(raw)==members['normal-archive/'+n],'grave_member:'+n)
        b=json.loads(self.basis);mem=json.loads(self.memorial);meta=json.loads(self.identity)
        need(meta==receipt['result']['lifecycle'] and meta['terminal_tip']==expected_tip,'grave_identity')
        rec=dict(mode='new',basis=b,policy=meta['policy'],keyprefix=meta['keyprefix'],
                 raw=self.journal,tip=meta['terminal_tip'],memorial=mem,
                 archive_sha256=meta['archive_sha256'],rows=meta['rows'])
        need(sha(core.seal(b))==meta['basis_sha256'],'grave_basis')
        state=r22.restore(rec)['state']
        old,new,source=profile_identities(repo)
        need(state['phase']=='GRAVE' and state['successor_selected'] and not state['leases'] and
             b['old_targets']==old and b['successor_entries']==[new] and
             mem['retired']==old and mem['read_only'] and mem['non_resurrection'] and
             not mem['repository_deleted'] and not mem['old_authority_transferred'] and
             not b['authority_granted'] and not b['production_cutover'],'grave_scope')
        probe=json.loads(self.probe)
        need(len(probe)==58 and b['diagnostic_image']=={'successor_probe':
             dict(cases=58,sha256=sha(seal(probe)))},'grave_probe')
        return new,probe

class SuccessorPort:
    """Controlled read-only facade; not a sandbox against Python introspection."""
    def __init__(self,kernel,archive_tip,profile_sha,transfer_term):
        self._kernel=kernel
        self.archive_tip=archive_tip;self.profile_sha=profile_sha;self.transfer_term=transfer_term
    def call(self,op,*args):
        need(type(op) is str and op in OPS,'successor_operation')
        return getattr(self._kernel,op)(*args)

def activate(repo,archive,expected_tip,auth,paths,projection,controller,
             expected_term,expected_state,*,fixture_interrupt=False):
    """Owner-only operation; fail before changing R37 when evidence fails.

    Bind the new coordinator name to the exact terminal archive and
    successor profile. R37 itself binds the previous term and full state.
    Neither the name nor the archive replaces the owner's capability.
    """
    need(type(archive) is GraveArchive,'grave_archive_type')
    new,_=archive.verify(repo,expected_tip)
    # Verify projection and path shape before transfer. This preflight is
    # not a delivery guarantee; every later read rechecks the live scope.
    ReadBoundary(auth,paths,projection,controller.reader)
    from terminal_read import TerminalReadBoundary
    TerminalReadBoundary(auth,paths,lambda _:None)
    with controller.reader.pin() as rows:
        with projection.tx() as db:projection.exact(db,rows)
    name='r43:'+sha(seal([expected_tip,new['sha256'],expected_term,expected_state]))
    successor=controller.handover(name,expected_term,expected_state,fixture_interrupt=fixture_interrupt)
    # The owner retains the new controller; consumer receives only a read port.
    port=SuccessorPort(ReadKernel(auth,paths,projection,successor),expected_tip,new['sha256'],successor._fence.tip)
    return successor,port
