"""R16 content-addressed, externally pinned paired-state checkpoints.

Research fixture: the retained pin is supplied by a separate trusted
supervisor. A stored object never confers authority or identifies the
latest accepted state by itself. No directory scan, implicit fallback,
or automatic adoption. The recovered transaction remains host-local.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,os,re
from dataclasses import asdict
from pathlib import Path
from runtime.kuuos_minimal_core_reassembly_v9 import h,seal,need,HistoricalMissing
from runtime.kuuos_minimal_core_reassembly_v9_r13 import ScopedViewTransaction

SCHEMA='r16_paired_checkpoint_v1'

def snapshot_image(native,views):
    return dict(native=native.to_dict(),views=[asdict(s) for s in views])

def make_record(sequence,parent,scope,transcript_sha256,state,receipts,rows):
    need(type(sequence) is int and sequence in (0,1),'checkpoint_sequence')
    need((parent is None)==(sequence==0),'checkpoint_parent')
    return dict(schema=SCHEMA,sequence=sequence,parent=parent,scope=scope,transcript_sha256=transcript_sha256,state=state,receipts=receipts,rows=rows,authority=False,execution_permission=False)

def persist(directory,record):
    directory=Path(directory)
    need(directory.is_dir() and not directory.is_symlink(),'checkpoint_directory')
    raw=seal(record)+b'\n';pin=h(raw)
    path=directory/(pin+'.json')
    with path.open('xb') as z:
        z.write(raw);z.flush();os.fsync(z.fileno())
    fd=os.open(directory,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
    return pin

def load(directory,pin,sequence,parent):
    if pin is None:raise HistoricalMissing('NO_DATA:external_checkpoint_pin')
    need(type(pin) is str and re.fullmatch('[0-9a-f]{64}',pin) is not None,'checkpoint_pin_schema')
    directory=Path(directory)
    need(directory.is_dir() and not directory.is_symlink(),'checkpoint_directory')
    path=directory/(pin+'.json')
    if not path.is_file():raise HistoricalMissing('NO_DATA:checkpoint_object')
    need(not path.is_symlink(),'checkpoint_symlink')
    raw=path.read_bytes();need(h(raw)==pin,'checkpoint_byte_pin')
    v=json.loads(raw);need(seal(v)+b'\n'==raw,'checkpoint_canonical')
    need(set(v)=={'schema','sequence','parent','scope','transcript_sha256','state','receipts','rows','authority','execution_permission'},'checkpoint_field_domain')
    need(v['schema']==SCHEMA and type(v['sequence']) is int and v['sequence']==sequence and v['parent']==parent,'checkpoint_lineage')
    need(v['authority'] is False and v['execution_permission'] is False,'checkpoint_nonpromotion')
    return v

class RecoveredViewTransaction(ScopedViewTransaction):
    """Only externally validated records may supply retained local states.

    The caller supplies a newly observed port and the original typed
    bindings. No ticket, pending candidate or read credential is restored.
    """
    def __init__(self,session,view,requests,port,ready,states):
        super().__init__(session,view,requests,port,ready)
        need(type(states) is tuple and len(states)==len(requests)==920,'recovered_domain')
        for s,(i,b,row),initial in zip(states,requests,self._states,strict=True):
            view.check_state(s,b,row)
            need((s.index,s.binding_sha256,s.record_sha256,s.inner.origin)==(i,initial.binding_sha256,initial.record_sha256,initial.inner.origin),'recovered_binding_identity')
        self._states=states
