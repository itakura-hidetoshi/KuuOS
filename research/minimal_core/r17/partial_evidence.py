"""R17 scoped partial evidence audit for the detached R16 generation.
This is a research inspection boundary, not an admission or signature API.
Missing evidence is distinct from contradicted evidence. Complete valid
candidates are still checked by the original R16 full-image audit.
"""
from pathlib import Path
import sys
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'r16'))
from dependency_guard import install,assert_detached
install()
from generation_base_r16 import construct,audit_generation,seal,unpack,digest,PASS,BLOCKED,NO_DATA,Missing,Conflict
from native_anchor_r16 import wire,source_checkpoint

def inspect_image(expected,supplied,path=()):
    """Compare all present material, retaining missing leaves and conflicts.
    None denotes an unavailable subtree only when the expected value is not
    None. Missing keys and a truncated native event trace are unavailable.
    Other lists are explicit complete claims: a shorter list is contradictory.
    No absent component is filled in the supplied witness."""
    name='/'.join(path) or '$'
    if supplied is None and expected is not None:return [name],[]
    if type(expected) is not type(supplied):return [],[name+':type']
    if type(expected) is dict:
        missing=[];errors=[]
        for k in sorted(set(expected)-set(supplied)):missing.append('/'.join(path+(k,)))
        for k in sorted(set(supplied)-set(expected)):errors.append('/'.join(path+(k,))+':extra')
        for k in sorted(set(expected)&set(supplied)):
            m,e=inspect_image(expected[k],supplied[k],path+(k,));missing+=m;errors+=e
        return missing,errors
    if type(expected) is list:
        missing=[];errors=[]
        for i,(a,b) in enumerate(zip(expected,supplied)):
            m,e=inspect_image(a,b,path+(str(i),));missing+=m;errors+=e
        if len(expected)>len(supplied):
            if len(path)==2 and path[0] in ('decision','plural','wa','replan','plan') and path[1]=='events':
                missing.append(name+':suffix:'+str(len(supplied)))
            else:errors.append(name+':length')
        if len(supplied)>len(expected):errors.append(name+':extra_suffix')
        return missing,errors
    return ([],[]) if seal(expected)==seal(supplied) else ([],[name+':value'])

def audit_partial(loop,spec,raw,pinned_checkpoint):
    missing=[];errors=[];receipt=None
    try:
        if pinned_checkpoint is None:raise Missing('trusted_source_checkpoint_missing')
        if loop is None:raise Missing('native_loop_missing')
        if source_checkpoint(loop)!=pinned_checkpoint:raise Conflict('trusted_source_checkpoint_mismatch')
        if spec is None:raise Missing('assessment_missing')
        expected=construct(loop,spec)
        if raw is None:
            missing.append('generation_witness_missing')
        else:
            supplied=unpack(raw,'partial_generation')
            missing,errors=inspect_image(expected,supplied)
            if not missing and not errors:
                q=audit_generation(loop,spec,raw)
                if q['status']==PASS:receipt=q['receipt']
                else:missing+=q['missing'];errors+=q['errors']
    except Missing as exc:missing.append(str(exc))
    except (Conflict,ValueError,TypeError,KeyError,AttributeError,UnicodeError) as exc:errors.append(str(exc))
    return dict(status=BLOCKED if errors else NO_DATA if missing else PASS,
        errors=errors,missing=missing,receipt=receipt,
        source_checkpoint=pinned_checkpoint,supplied_sha256=None if raw is None else digest(raw),
        authority_granted=False,execution_permission=False,admission_status=NO_DATA,
        scope='R16 generation evidence only; historical R9 receipt schema not translated')
