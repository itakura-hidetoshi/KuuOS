"""R39 finite stream-wise replay sharing, not new authority.

Retain R38's common scope and bundle format, and R34/R33's existing
authenticated terminal replay and root-specific gate. One terminal
transaction per stream per operation, not one transaction per root.
The equivalence claim is restricted to fixed inputs under the recorded
fixture. No global atomicity or old route retirement is granted.
"""
from pathlib import Path
import sqlite3,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r38'))
from shared_read import SharedRead, Bundle, check_keys, check_bundle, refusal

class StreamRead(SharedRead):
    def _collect(self,q,items,reading):
        # Keep original input ordering, even for interleaved streams.
        # Root preparation is still individual; unknown roots are not
        # guessed from their text or mapped to a known stream.
        groups={};results={}
        for i,(key,evidence) in enumerate(items):
            try:
                point,boundary=self._root(key,q)
                groups.setdefault(point.stream,[]).append((i,key,evidence,point,boundary))
            except (ValueError,sqlite3.DatabaseError) as ex:
                results[i]=(False,refusal(key,ex))
        for entries in groups.values():
            _,key0,_,point0,boundary0=entries[0]
            local={}
            try:
                with boundary0.checked(point0,key0) as gate:
                    for i,key,evidence,point,_ in entries:
                        # Only a common terminal identity may share replay.
                        # Per-root admission and content checks remain in Gate.
                        if point!=point0:raise RuntimeError('stream_point_mismatch')
                        try:
                            value=gate.read(point,key,evidence) if reading else gate.revalidate(point,key)
                            local[i]=(True,(key,value))
                        except (ValueError,sqlite3.DatabaseError) as ex:
                            local[i]=(False,refusal(key,ex))
                results.update(local)
            except (ValueError,sqlite3.DatabaseError) as ex:
                # A failed stream transaction contributes no successful value.
                # Preserve each affected root's own key and common failure.
                for i,key,*_ in entries:results[i]=(False,refusal(key,ex))
        accepted=[];rejected=[]
        for i in range(len(items)):
            ok,value=results[i]
            (accepted if ok else rejected).append(value)
        return tuple(accepted),tuple(rejected)

    def revalidate(self,keys):
        check_keys(keys)
        with self._scope() as (scope,q):
            good,bad=self._collect(q,tuple((key,None) for key in keys),False)
        return Bundle(scope,good),bad

    def read(self,bundle):
        check_bundle(bundle)
        with self._scope(bundle.scope) as (_,q):
            return self._collect(q,bundle.entries,True)
