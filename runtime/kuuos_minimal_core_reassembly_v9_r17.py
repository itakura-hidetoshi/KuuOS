"""R17: observed native cycle using v0.2 and original typed edge audits.

A retained tip is a caller-held identity, not an issuer or new capability.
A source terminal state is linked to the next genesis, and each genesis to
its own terminal state by the existing native store replay. Never substitute
one terminal snapshot for a successor's genesis. No global atomicity,
host dispatch, formal descent, or production authority is claimed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import asdict
import json
from pathlib import Path
from runtime import kuuos_minimal_core_v0_2 as core
from runtime import kuuos_lean_python_os_path_composition_v0_6 as path

NAMES=core.NATIVE_OS
EDGES=tuple(zip(NAMES,NAMES[1:]))
STATUS='SCOPED_R17_NATIVE_CYCLE_CHECKED'

def need(ok,reason):
    if not ok:raise ValueError(reason)

def capture(name,root,expected):
    core._check_tip(expected)
    store,stem,_,_,serialize=core._binding(name,root)
    with store._locked():
        observed,rows,ledger=core._observe_locked(name,store,stem,serialize)
        if observed.tip!=expected:core._fail('retained_tip_mismatch')
        genesis=store.genesis_path.read_bytes()
        snapshot=store.snapshot_path.read_bytes()
        return dict(tip=observed.tip,state=observed.state,genesis=json.loads(genesis),
                    documents={'genesis.json':genesis,'ledger.jsonl':ledger,'snapshot.json':snapshot})

def audit_cycle(roots,tips,receipts):
    """Observe the eight retained local stores and all available adjacent links.
    Reobserve each retained tip after audit. This is not a global snapshot
    protocol and no external action or implicit retry is performed.
    """
    errors=[];missing=[];nodes={};edges=[]
    if type(roots) is not dict or type(tips) is not dict or type(receipts) is not dict:
        return dict(status='BLOCKED',errors=['input_domain'],missing=[],edges=[],nodes={},authority=False)
    if set(roots)-set(NAMES) or set(tips)-set(NAMES) or set(receipts)-set(path.RECEIPT_EDGE_NAMES):
        errors.append('unknown_input')
    resolved={}
    for name in NAMES:
        if name not in roots or tips.get(name) is None:
            missing.append(name+':retained_input_missing');continue
        try:
            resolved[name]=Path(roots[name]).resolve(strict=True)
            nodes[name]=capture(name,roots[name],tips[name])
        except core.CheckedTransitionError as e:
            (missing if e.status=='NO_DATA' else errors).append(name+':'+str(e))
        except FileNotFoundError:
            missing.append(name+':root_missing')
        except (ValueError,TypeError,RuntimeError,OSError,KeyError) as e:
            errors.append(name+':'+type(e).__name__+':'+str(e))
    for i,a in enumerate(resolved):
        for b in tuple(resolved)[i+1:]:
            x,y=resolved[a],resolved[b]
            if x==y or x in y.parents or y in x.parents:errors.append(a+'->'+b+':root_overlap')
    for a,b in EDGES:
        key=a+'->'+b
        if a not in nodes or b not in nodes:
            missing.append(key+':endpoint_missing');continue
        r={key:receipts[key]} if key in receipts else {}
        result=path.audit_typed_path({a:nodes[a]['state'],b:nodes[b]['genesis']},receipts=r,start=a,end=b)
        edges.append(dict(edge=key,status=result.status,violations=list(result.violations),
                          missing=list(result.missing),audits=[asdict(v) for _,_,v in result.edge_audits]))
        errors.extend(key+':'+x for x in result.violations)
        missing.extend(key+':'+x for x in result.missing)
        if result.status=='BLOCKED' and not result.violations:errors.append(key+':blocked')
        if result.status!='BLOCKED' and result.status!=path.PASS and not result.missing:missing.append(key+':unconfirmed')
    for name,node in nodes.items():
        if node['state'].get('current_phase')!='commit':missing.append(name+':terminal_not_committed')
        try:
            if core.observe_native(name,roots[name]).tip!=node['tip']:errors.append(name+':reobservation_changed')
        except core.CheckedTransitionError as e:
            (missing if e.status=='NO_DATA' else errors).append(name+':reobserve:'+str(e))
    status='BLOCKED' if errors else 'NO_DATA' if missing or len(edges)!=7 or len(nodes)!=8 else STATUS
    return dict(status=status,errors=errors,missing=missing,edges=edges,nodes=nodes,
                authority=False,execution_permission=False,global_atomicity=False,formal_descent=False)
