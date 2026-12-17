import sys,gc,tracemalloc
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85aj_gate as a
batch=[s for e in a.envs for s in a.snapshots(e)]
for arm in 'DIP':
 gc.collect()
 tracemalloc.start()
 live=[a.construct(s,arm) for s in batch]
 print(arm,tracemalloc.get_traced_memory()[0])
 for x in tracemalloc.take_snapshot().statistics('lineno')[:7]:
  print(str(x).split('/')[-1])
 gc.collect()
 print('collected with live retained',tracemalloc.get_traced_memory()[0])
 del live
 tracemalloc.stop()
