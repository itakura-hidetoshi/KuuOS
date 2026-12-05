"""R20 exact runtime binding probe and variant isolation counterexamples."""
import argparse,ast,builtins,importlib,json,sys
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parent))
from prepare_shadow import globals_for,ALL,DIRECT,HELPERS,PARAMS,declarations

def need(ok,reason):
    if not ok:raise ValueError(reason)
def run(repo,out):
    shadow=repo/'research/minimal_core/r20_shadow'
    sys.path.insert(0,str(shadow))
    import dependency_guard as guard
    guard.install()
    import generation_base_r16 as a
    import generation_r16 as b
    import generation_common as c
    import durable_core_r16 as core
    rows=[]
    def case(name,fn):
        try:x=dict(name=name,ok=True,detail=fn())
        except Exception as exc:x=dict(name=name,ok=False,error=str(exc))
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def identities():
        need(all(getattr(a,k) is getattr(b,k) is getattr(c,k) for k in DIRECT),'shared_identity')
        need(a.construct is not b.construct and a.validate_assessment is not b.validate_assessment and a.RESTRICTED is not b.RESTRICTED,'variant_identity_collapsed')
        return dict(shared=len(DIRECT),separate_constructs=True,separate_validators=True,separate_restricted_maps=True)
    case('direct_shared_and_variant_identities',identities)
    def deps():
        defs=declarations(ast.parse((shadow/'generation_common.py').read_text()))
        checked=[]
        for n in ALL:
            for k in sorted(globals_for(defs[HELPERS.get(n,n)])):
                if k in c.__dict__:
                    need(k in a.__dict__ and k in b.__dict__ and a.__dict__[k] is c.__dict__[k] is b.__dict__[k],
                        'runtime_global_identity:'+n+':'+k)
                    checked.append([n,k])
                else:need(hasattr(builtins,k),'runtime_missing_builtin')
        return dict(global_identity_occurrences=checked,count=len(checked))
    case('resolved_runtime_globals_identical',deps)
    def audit_dispatch():
        calls=[]
        def ca(loop,spec):calls.append('base');return {'receipt':{'generation':'base'}}
        def cb(loop,spec):calls.append('successor');return {'receipt':{'generation':'successor'}}
        with patch.object(a,'construct',ca),patch.object(b,'construct',cb):
            wa=a.audit_generation(None,{},a.seal({'receipt':{'generation':'base'}}))
            wb=b.audit_generation(None,{},b.seal({'receipt':{'generation':'successor'}}))
            bad=a.audit_generation(None,{},a.seal({'receipt':{'generation':'successor'}}))
            absent=b.audit_generation(None,{},None)
        need(wa['status']==a.PASS and wb['status']==b.PASS and bad['status']==a.BLOCKED and absent['status']==b.NO_DATA and calls==['base','successor','base'],'audit_cross_generation')
        need(all(not x['authority_granted'] and not x['execution_permission'] for x in (wa,wb,bad,absent)),'audit_authority')
        return dict(calls=calls,correct=[wa['status'],wb['status']],cross_generation=bad['status'],missing=absent['status'])
    case('audit_constructor_isolation_and_missing_conflict',audit_dispatch)
    def candidate_dispatch():
        calls=[]
        def capture(m,d,p):
            calls.append(m);return {'map_id':id(m)}
        with patch.object(a,'candidate_field_for',capture),patch.object(b,'candidate_field_for',capture):
            ra=a.candidate_field({},{});rb=b.candidate_field({}, {})
        need(calls[0] is a.RESTRICTED and calls[1] is b.RESTRICTED and ra!=rb,'candidate_field_context_capture')
        return dict(generation_maps_distinct=True)
    case('candidate_field_keeps_local_map',candidate_dispatch)
    def validation():
        spec=dict(scores={'x':[.1,.2,.3,.4]},weak_dialogue_ids=[],minimum_override=None,appeals=[],vetoes=[])
        a.validate_assessment(spec,['x'])
        try:b.validate_assessment(spec,['x'])
        except b.Conflict as exc:return dict(base_accepted=True,successor_refused=str(exc))
        raise ValueError('successor_validator_not_distinct')
    case('generation_specific_assessment_schema_retained',validation)
    def provenance():
        need(all(Path(m.__file__).resolve().parent==shadow.resolve() for m in (a,b,c,core)),'old_active_module')
        need(core.POLICY=='KuuOS-Minimal-Core-R20-recovered-generator-research-v1','policy_generation')
        need(str(repo/'research/minimal_core/r16') not in sys.path,'old_r16_search_path')
        return dict(new_policy=core.POLICY,policy_hash=core.POLICY_HASH,import_boundary=guard.assert_detached())
    case('new_policy_and_active_import_boundary',provenance)
    summary=dict(version='r20_binding_probes_v1',status='RUNTIME_CHECK_PASSED' if all(x['ok'] for x in rows) else 'BLOCKED',cases=len(rows),failed=[x['name'] for x in rows if not x['ok']])
    (out/'binding-probes.json').write_text(json.dumps(dict(cases=rows,summary=summary),sort_keys=True)+'\n')
    print(json.dumps(summary,sort_keys=True),flush=True)
    return 0 if summary['status']=='RUNTIME_CHECK_PASSED' else 1
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    raise SystemExit(run(a.repo.resolve(),a.out.resolve()))
