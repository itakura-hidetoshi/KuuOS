"""Guard the R16 active research import graph, not a hostile-process sandbox."""
from pathlib import Path
from importlib.machinery import PathFinder
import sys
ROOT=Path(__file__).resolve().parent.parent
OLD=tuple((ROOT/x).resolve() for x in ('r9','r10','r11','r13','r14','r15'))
def forbidden(path):
    try:p=Path(path).resolve()
    except (TypeError,ValueError,OSError):return False
    return any(p.is_relative_to(x) for x in OLD)
class Boundary:
    def __init__(self):self.denied=[]
    def find_spec(self,fullname,path=None,target=None):
        q=PathFinder.find_spec(fullname,path,target)
        if q is not None and ((q.origin and forbidden(q.origin)) or
            any(forbidden(p) for p in (q.submodule_search_locations or ()))):
            self.denied.append(fullname)
            raise ImportError('retired_candidate_import_forbidden:'+fullname)
        return None
BOUNDARY=Boundary()
def assert_detached():
    loaded=sorted(n for n,m in tuple(sys.modules.items()) if forbidden(getattr(m,'__file__',None)))
    paths=[x for x in sys.path if forbidden(x)]
    if loaded or paths or BOUNDARY.denied:raise RuntimeError('old_active_dependencies:'+repr((loaded,paths,BOUNDARY.denied)))
    return {'old_module_imports':0,'old_search_paths':0,'forbidden_import_attempts':0}
def install():
    assert_detached()
    if BOUNDARY not in sys.meta_path:sys.meta_path.insert(0,BOUNDARY)
