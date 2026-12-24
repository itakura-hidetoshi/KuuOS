import sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from learner import Agent
import common
def deny(event,args):
 if event=='open' or event.startswith(('socket.','subprocess.')) or event in ('os.system','os.exec','os.fork','os.posix_spawn','os.spawn'):
  raise PermissionError('offline worker: '+event)
sys.addaudithook(deny)
a=None
for line in sys.stdin:
 try:
  r=json.loads(line);op=r.pop('op')
  if op=='init':
   if a is not None or set(r)!={'manifest','mode'}:raise ValueError('init')
   a=Agent(**r);out=True
  elif a is None:raise ValueError('init required')
  elif op=='choose':out=a.choose(**r)
  elif op=='learn':a.learn(r['record']);out=True
  elif op=='predict':out=a.predict(r['items'])
  elif op=='snapshot':out={t:m.snapshot() for t,m in a.models.items()}
  elif op=='meta':out=a.meta(**r)
  elif op=='exit':
   print(json.dumps({'ok':True,'result':True}),flush=True);break
  else:raise ValueError('unsupported request')
  print(json.dumps({'ok':True,'result':out},separators=(',',':')),flush=True)
 except Exception as e:print(json.dumps({'ok':False,'error':str(e)}),flush=True)
