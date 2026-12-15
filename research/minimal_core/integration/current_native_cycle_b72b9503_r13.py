"""Research-only R65 current-root harness. Historical checks retain original roots.
Copyright Hidetoshi Itakura / 板倉英俊. No production permission.
"""
import hashlib,importlib.util,os,sys,shutil,json,types
from pathlib import Path
MAIN='b72b95038a97f2769fe0214f7b9d63581b7313f4'
TREE='e0c1675b5c98f92458b93646f82b5d6c6a882427'
HERE=Path(__file__).resolve()
base=HERE.parent
current=base/'current-root'
old=base/'r64-canonical'
fixed=base/'r64-fixed'
out=base/'r64-evidence'
re=out/'reexecution'
d='research/minimal_core/integration/'
src=current/d/'r65_bounded_whole_cycle_native_r6.py'
b=src.read_bytes()
if hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()!='bb303d47f3c80d37e4bef189d1d7df483e088b41':
    raise ValueError('r6 source')
spec=importlib.util.spec_from_file_location('original_r6',src)
v=importlib.util.module_from_spec(spec);spec.loader.exec_module(v)
v.HERE=HERE
need=v.need

def target(m):
    need(m.MAIN64==v.EXECUTION_MAIN and m.TREE64=='eb12826b3ea259e30d17fd4135be8b514cb11166','historical pins')
    m.MAIN64,m.TREE64=MAIN,TREE
    return m

def validate():
    h=v.load(fixed/d/v.R64_SOURCE,v.R64_BLOB,'historical')
    h.canonical_check(old)
    r=target(v.load(current/d/v.R64_SOURCE,v.R64_BLOB,'current'))
    r.canonical_check(current)
    for p in ('runtime','research/minimal_core'):
        diff=v.git(current,'diff','--no-renames','--name-status',v.EXECUTION_MAIN,MAIN,'--',p).decode().splitlines()
        need(all(row.startswith('A\t') for row in diff),'nonadditive:'+p+str(diff[:3]))
    return r

def bind():
    r=validate()
    historical=v.read(re/'r64-binding.json')
    need(historical['root']==str(old) and historical['canonical_main']==v.EXECUTION_MAIN and historical['verification_head']==os.environ['GITHUB_SHA'],'historical binding')
    inventory=v.read(re/'candidate-fixture-inventory.json')
    r.fixtures(old,re)
    for n in inventory:
        a=old/n; z=current/n
        need(z.resolve().is_relative_to(current) and not z.is_symlink(),'path')
        if not z.exists():
            z.parent.mkdir(parents=True,exist_ok=True)
            with z.open('xb') as f:f.write(a.read_bytes())
            z.chmod(inventory[n]['mode'])
    r.fixtures(current,re)
    r.canonical_check(current)
    (re/'r64-binding.json').rename(re/'historical-r64-binding.json')
    r.put(re,'r64-binding.json',dict(historical,canonical_main=MAIN,canonical_tree=TREE,root=str(current),historical_source=v.EXECUTION_MAIN))
    print('CURRENT_FIXTURES',len(inventory),MAIN,flush=True)

def finish(repo):
    r=validate()
    r.finish(fixed,base/'r64-r62-fixed',current,re)
    # R6/R3 historical parent comparisons still use the actual historical checkout.
    # The separately bound R2 resource audit reads the NEW raw service trace.
    original=v.r2_at
    def r2_at(p):
        m=original(p)
        def load(path,sha,name):
            mod=m.load(path,sha,name)
            if name=='raw_wire_independent':
                need(mod.MAIN==v.EXECUTION_MAIN and sha==m.R64I_BLOB,'raw oracle pin')
                mod.MAIN,mod.TREE=MAIN,TREE
            return mod
        env=dict(m.finish.__globals__,load=load,FIXED_MAIN=MAIN,FIXED_TREE=TREE)
        # canonical_relation uses its own original globals and historical worktree.
        m.finish=types.FunctionType(m.finish.__code__,env)
        return m
    v.r2_at=r2_at
    v.finish(repo,base/'r65-r2-fixed',fixed,old,out)
    row=v.read(out/'r65-r6-result.json')
    need(row['fixed_execution_main']==MAIN and row['fixed_execution_tree']==TREE and row['whole_cycle_budget_certified'] is True,'current result')
    validate().fixtures(current,re)
    result=dict(status='CURRENT_ROOT_BOUNDED_NATIVE_PASS',main=MAIN,tree=TREE,historical_parent=v.EXECUTION_MAIN,
       historical_relation_fields_only=['main_relation','observed_new_main_relation'],harness=os.environ['GITHUB_SHA'],
       historical_artifacts=16,fixtures=17416,raw_result_sha256=v.h((out/'r65-r6-result.json').read_bytes()),
       projection={k:row[k] for k in ('actual_stale_request_refusals','actual_new_completed_operations','old_completion_receipts','actual_whole_cycle_budget_passes','actual_nested_fault_refusals','normal_optimized_semantics_exact')},
       boot_hash=v.h(v.boot().encode()),production_activation=False,execution_permission=False)
    v.put(out/'current.json',result)
    print(json.dumps(result))
if __name__=='__main__':
    op=sys.argv[1]
    if op=='bind':bind()
    elif op=='boundary':validate().boundary(current,re,sys.argv[2])
    elif op=='finish':finish(Path(sys.argv[2]).resolve())
    elif op in ('outer','inner'):
        need(Path(sys.argv[3]).resolve()==current,'target')
        install=v.install_cycle
        def install_current(r,f,root):
            install(target(r),f,root)
        v.install_cycle=install_current
        v.cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=='worker':
        need(Path(sys.argv[4]).resolve()==current,'worker root')
        import signal,collections
        frames=collections.Counter()
        def tick(sig,f):
            stack=[]
            while f and len(stack)<24:
                stack.append(f.f_code.co_filename.split('/')[-1]+':'+f.f_code.co_name+':'+str(f.f_lineno))
                f=f.f_back
            frames[tuple(stack)]+=1
        signal.signal(signal.SIGPROF,tick)
        signal.setitimer(signal.ITIMER_PROF,.011,.011)
        try:v.worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
        finally:
            signal.setitimer(signal.ITIMER_PROF,0)
            v.put(Path(sys.argv[5])/('profile-'+sys.argv[2]+'.json'),frames.most_common(2500))
    else:raise ValueError(op)
