"""R9 additive functional entry: original R17 audit and R44 read port.

Host chooses and activates the original, pinned modules in their own
research process. This entry never imports a candidate-specified module,
creates a reader credential, promotes historical bytes, or starts a
worker. Missing active service remains NO_DATA. The original service
alone checks the live term, context, and read evidence. No new authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
import sys
from runtime.kuuos_minimal_core_reassembly_v9 import (
    ReassemblySession,HistoricalMissing,HistoricalConflict,need,blob,
)
PREFIX='research/minimal_core/'
R17=PREFIX+'r17/partial_evidence.py'
R44=PREFIX+'r44/bounded_service.py'
PINS={R17:'0a8dd9f0a9d1f6bccdfd79e0e81117bb431706a8',
      R44:'f9056422c9439f8e79f5badb2916118698f1f38c'}
READ_OPS=frozenset(('scalar_validate','scalar_read','batch_validate','batch_read','immediate'))

class FunctionalSession(ReassemblySession):
    """Use the existing native/history entry and explicit service boundaries.

    A trusted local host must retain the actual original service and its
    state. This is an opt-in research facade, not Python security isolation.
    Import observation and the historical catalog do not mint capabilities.
    """
    def __init__(self,*args,**kwargs):
        super().__init__(*args,**kwargs)
        self._calls={'partial_audit':0,'bounded_read':0}
    def _active(self,module_name,path):
        module=sys.modules.get(module_name)
        if module is None:raise HistoricalMissing('NO_DATA:inactive_service:'+module_name)
        expected=self._repo/path
        actual=getattr(module,'__file__',None)
        need(type(actual) is str and Path(actual).resolve(strict=True)==expected,'active_service_path:'+module_name)
        v=self.member(path)
        need(blob(v.data)==PINS[path] and expected.read_bytes()==v.data,'active_service_source:'+module_name)
        return module
    def audit_partial(self,loop,spec,raw,pinned_checkpoint):
        service=self._active('partial_evidence',R17)
        self._calls['partial_audit']+=1
        result=service.audit_partial(loop,spec,raw,pinned_checkpoint)
        need(result['authority_granted'] is False and result['execution_permission'] is False and result['admission_status']=='NO_DATA','partial_audit_scope')
        return result
    def read_current(self,port,op,*args):
        need(type(op) is str and op in READ_OPS,'read_operation_not_allowed')
        service=self._active('bounded_service',R44)
        need(type(port) is service.ReadPort,'original_read_port_required')
        self._calls['bounded_read']+=1
        # No retry, invented term, or replacement of original errors.
        return port.call(op,*args)
    def functional_status(self):
        return dict(calls=dict(self._calls),memory=self.memory_status(),authority=False)
