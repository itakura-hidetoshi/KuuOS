"""Fresh-process agent, receives only root-bound observed packets."""
import sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from learner import Learner
from common import check

def deny(event,args):
    if event=="open" or event.startswith("socket.") or event.startswith("subprocess.") or event in ("os.system","os.exec","os.fork","os.posix_spawn","os.spawn"):
        raise PermissionError("NIWL offline worker: "+event)
sys.addaudithook(deny)
agent=None
for line in sys.stdin:
    try:
        req=json.loads(line);op=req["op"]
        if op=="init":
            check(agent is None,"already initialized")
            check(set(req)=={"op","mode","world","public_seed"},"unapproved initialization field")
            agent=Learner(req["mode"],req["world"],req["public_seed"])
            ans={"offline_hook":True,"world":agent.world}
        elif agent is None:raise ValueError("not initialized")
        elif op=="choose":ans=agent.choose(req["target"],req["ops"])
        elif op=="learn":agent.learn(req["record"]);ans=True
        elif op=="batch":
            ans=[agent.predict(s,p) for s,p in req["items"]]
        elif op=="meta_predict":
            ans=[agent.meta_predict(s,p,x) for s,p,x in req["items"]]
        elif op=="meta_shadow":
            ans=[agent.meta_truth(s,p,x) for s,p,x in req["items"]]
        elif op=="meta_train":
            for s,p,x,z in req["items"]:agent.meta_train(s,p,x,z)
            ans=True
        elif op=="stats":ans=agent.stats()
        elif op=="exit":
            print(json.dumps({"ok":True,"result":True}),flush=True);break
        else:raise ValueError("unsupported request")
        print(json.dumps({"ok":True,"result":ans},sort_keys=True,separators=(",",":")),flush=True)
    except Exception as e:
        print(json.dumps({"ok":False,"error":str(e)}),flush=True)
