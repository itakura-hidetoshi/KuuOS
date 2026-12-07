"""R11: join actual read scope to finite provenance-bound representation views.

This is an additive trusted-host research boundary, not a new credential
issuer. A view binding never becomes an archive-root admission. All actual
reads use the existing port. Neither the view nor the returned observation
grants execution permission. No original runtime or archive is changed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict
import json,sys
from pathlib import Path
from runtime.kuuos_minimal_core_reassembly_v9_r10 import AdaptiveFunctionalSession
from runtime.kuuos_minimal_core_reassembly_v9 import HistoricalMissing,need,h,blob,seal,INVENTORY

MODULE='research.minimal_core.integration.recompute_c60_and_bound_views_v9_r4'
SOURCE='research/minimal_core/integration/recompute_c60_and_bound_views_v9_r4.py'
SOURCE_PIN='7ea0a957a7e3fa51008f00446ce3bc367c079451'
def digest(x):return h(seal(x))

class BoundFunctionalSession(AdaptiveFunctionalSession):
    def _views(self,view):
        module=sys.modules.get(MODULE)
        if module is None:raise HistoricalMissing('NO_DATA:inactive_bound_view_service')
        need(Path(module.__file__).resolve(strict=True)==self._repo/SOURCE and blob(self.member(SOURCE).data)==SOURCE_PIN,'bound_view_source_pin')
        need(type(view) is module.BoundViews and type(view.bindings) is module.Bindings and type(view.model) is module.compact.Model,'original_bound_view_required')
        return module
    def observe_bound(self,port,ready,view,requests,root,mode):
        """Fresh observation, finite bound view, fresh live revalidation.

        The ready report is supplied by the trusted original worker owner.
        Its policy digest must coincide with the actual live scope returned
        by the read port. This is not a general concurrent atomic operation.
        """
        self._views(view)
        need(type(requests) is tuple and len(requests)==920 and tuple(i for i,_,_ in requests)==tuple(range(920)),'bound_request_domain')
        refs=[view.bindings.match(i,b,r) for i,b,r in requests]
        need(len({x['record_sha256'] for x in refs})==920,'bound_record_domain')
        real=tuple(sorted(json.loads(self.member(INVENTORY).data)))
        synthetic=tuple('r32-binding/'+x['record_sha256'] for x in refs)
        need(len(real)==25 and not set(real)&set(synthetic),'separate_read_domains')
        q=ready['policy_history'][-1];s=ready['state']
        scope={k:s[k] for k in ('term','membership','checkpoint')}
        need(digest(q)==s['checkpoint'] and q['contexts']==s['contexts'] and q['revoked']==s['revoked'] and ready['execution_permission'] is False,'bound_policy_checkpoint')
        bundle,refused,reads,readbad=self.read_current(port,'immediate',real+synthetic)
        need(asdict(bundle.scope)==scope,'bound_scope_changed')
        need(not readbad and tuple(k for k,_ in bundle.entries)==tuple(k for k,_ in reads) and all(not e.authority for _,e in bundle.entries),'bound_original_read_partition')
        bad={k:(t,r) for k,t,r in refused}
        need(len(bad)==len(refused) and set(bad)==set(real+synthetic)-{k for k,_ in reads} and all(bad[k]==('Missing','NO_DATA:unbound_object') for k in synthetic),'synthetic_not_admitted')
        batch=view.batch(root,mode,requests,tuple(q['revoked']))
        need(batch['authority'] is False and batch['writeback'] is False and len(batch['accepted'])+len(batch['held'])==920,'bound_view_nonpromotion')
        need(self.read_current(port,'batch_read',bundle)==(reads,readbad),'bound_reobservation')
        archive_image=[dict(scope=scope,entries=[[k,asdict(e)] for k,e in bundle.entries]),[list(x) for x in refused],[[k,dict(sha256=h(v),size=len(v))] for k,v in reads],[]]
        return dict(scope=scope,contexts=q['contexts'],revoked=q['revoked'],root=root,mode=mode,archive_readout_sha256=digest(archive_image),archive_accepted=[k for k,_ in reads],synthetic_refusal_digest=digest([list(x) for x in refused if x[0] in synthetic]),synthetic_refusals=920,view_pin=batch['view_pin'],view_accepted_indices=[x['index'] for x in batch['accepted']],view_held_indices=[x['index'] for x in batch['held']],view_accepted_digest=digest(batch['accepted']),view_held_digest=digest(batch['held']),payload_sha256=batch['payload_sha256'],payload_rows=0 if batch['payload'] is None else len(batch['payload']),reobserved=True,authority=False,execution_permission=False)
