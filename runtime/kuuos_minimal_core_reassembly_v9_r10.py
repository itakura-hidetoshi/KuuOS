"""R10 adaptive research entry; actual admitted reads precede preference.

Use the original R41/R44 read port, R23 exact memory, V7 hierarchy and
R31 finite self-organization gates. No new read/launch credential, automatic
policy update, alias collapse, or production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict
from pathlib import Path
from unittest.mock import patch
import json,sys
from runtime.kuuos_minimal_core_reassembly_v9_r9 import FunctionalSession
from runtime.kuuos_minimal_core_reassembly_v9 import (
    HistoricalMissing,need,h,blob,seal,HISTORY,INVENTORY,R23_RECEIPT,
    DISTILL_RECEIPT,R23_RECEIPT_BLOB,DISTILL_RECEIPT_BLOB,
)
PREFIX='research/minimal_core/'
MODULES={
    'research.minimal_core.memoryos.hierarchical_planner':('memoryos/hierarchical_planner.py','d0905cc087f5abcda78122ba375bf2381f9e6777'),
    'research.minimal_core.memoryos.r32':('memoryos/r32.py','ed99a9c8ec3790b9bb864646962f840b8fb14a3a'),
    'research.minimal_core.memoryos.self_organization':('memoryos/self_organization.py','721c7414a9f303674212ef0de65edcc2ecc55dee'),
    'research.minimal_core.memoryos.inputs':('memoryos/inputs.py','aca97f457aeccb2146d19eecbfed83e73f67b1d2'),
}
def digest(v):return h(seal(v))

class AdaptiveFunctionalSession(FunctionalSession):
    """One facade for original finite operations in a trusted local host."""
    def __init__(self,*args,**kwargs):
        super().__init__(*args,**kwargs)
        self._planner=None
    def _pinned(self,name):
        rel,oid=MODULES[name];path=PREFIX+rel
        module=sys.modules.get(name)
        if module is None:raise HistoricalMissing('NO_DATA:inactive_service:'+name)
        actual=getattr(module,'__file__',None)
        need(type(actual) is str and Path(actual).resolve(strict=True)==self._repo/path,'adaptive_module_path')
        need(blob(self.member(path).data)==oid,'adaptive_module_pin')
        return module
    def _planner_input(self):
        r23=self.member(R23_RECEIPT);distill=self.member(DISTILL_RECEIPT)
        need(blob(r23.data)==R23_RECEIPT_BLOB and blob(distill.data)==DISTILL_RECEIPT_BLOB,'planner_original_receipts')
        p=json.loads(r23.data)['artifact']['member_sha256']
        d=json.loads(distill.data)['files'];b=self.member(HISTORY);inv=self.member(INVENTORY)
        need(b.content_sha256==d['history.json'] and inv.content_sha256==p['root-inventory.json'],'planner_original_sources')
        return b.data,b.content_sha256,json.loads(inv.data)
    def planning_status(self):
        if self._planner is None:return dict(active=False,trace_payload_bytes=0,atlas_payload_bytes=0,authority=False)
        return dict(active=True,**self._planner.active(),authority=False)
    def retire_planning(self):
        if self._planner is not None:
            need(self._planner.retire()==dict(trace_payload_bytes=0,atlas_payload_bytes=0),'planning_retirement')
            self._planner=None
        return self.planning_status()
    def plan_current(self,port,keys,*,profile=None,expected_plans=1):
        """A fresh actual read and original revalidation surround a plan.

        Only successfully read roots enter the preference calculation.
        Never cache an admission, reuse a stale scope, or change the live
        worker's policy. The result is a representation candidate only.
        """
        need(type(keys) is tuple,'planning_key_tuple')
        try:
            bundle,refused,reads,readbad=self.read_current(port,'immediate',keys)
            if readbad:raise HistoricalMissing('NO_DATA:incomplete_current_read')
            accepted=tuple(k for k,_ in reads)
            need(tuple(k for k,_ in bundle.entries)==accepted and all(not e.authority for _,e in bundle.entries),'actual_read_partition')
            need(set(accepted).isdisjoint(k for k,_,_ in refused) and len(accepted)+len(refused)==len(keys),'actual_request_partition')
            hp=self._pinned('research.minimal_core.memoryos.hierarchical_planner')
            if self._planner is None:self._planner=hp.Session(*self._planner_input())
            choice,route=self._planner.choose(accepted,profile,expected_plans=expected_plans)
            # A second actual read enforces the original live bundle checks.
            need(self.read_current(port,'batch_read',bundle)==(reads,readbad),'planning_reobservation')
            need(route['authority'] is False and choice['cost']['authority'] is False,'planning_nonpromotion')
            return dict(scope=asdict(bundle.scope),requested=list(keys),accepted=list(accepted),
                        refused=[list(x) for x in refused],root_digests={k:h(v) for k,v in reads},
                        choice=choice,route=route,reobserved=True,authority=False,execution_permission=False,
                        live_policy_changed=False)
        except Exception:
            self.retire_planning()
            raise
    def organize_views(self,r23_directory):
        """Re-exercise the existing scoped R31 exact-support gate.

        The original R32 code receives its exact 12-member directory
        through a disposable fixture scope. No old ingress is activated.
        This sequential trusted-host bridge is not a concurrent service.
        """
        r32=self._pinned('research.minimal_core.memoryos.r32')
        so=self._pinned('research.minimal_core.memoryos.self_organization')
        inputs=self._pinned('research.minimal_core.memoryos.inputs')
        pins=inputs.expected()
        def checked():
            members=inputs.read_members(r23_directory)
            need({k:h(v) for k,v in members.items()}==pins,'organization_exact_members')
            return members
        checked()
        with patch.object(r32,'read_members',checked):
            e=r32.build()
            audit=so.support_audit(r32,e)
            native=so.native_self_organization(r32,e)
            checked()
        need(audit['authority'] is False and native['authority'] is False,'organization_nonpromotion')
        return dict(support=audit,native=native,authority=False,execution_permission=False)
