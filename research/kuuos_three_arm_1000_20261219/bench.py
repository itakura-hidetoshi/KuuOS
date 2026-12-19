"""Lockstep controller for trusted isolated workers. No model fallback."""
from common import *
import copy,subprocess
GROUPS='ABC'
def order(t):return ('ABC','BCA','CAB','CBA','BAC','ACB')[(t-1)%6]
def exchange(cmd,payload):
 # Each invocation has no conversation. Workers must be stateless outside supplied state.
 start=resource.getrusage(resource.RUSAGE_CHILDREN)
 result=subprocess.run([str(cmd)],input=encode(payload),capture_output=True,check=True,timeout=120)
 end=resource.getrusage(resource.RUSAGE_CHILDREN)
 cost=end.ru_utime+end.ru_stime-start.ru_utime-start.ru_stime
 check(len(result.stdout)<2*BUDGET['state_bytes'],'oversize')
 return json.loads(result.stdout),cost
def accounting(reply,model):
 check(reply['model']==model,'model revision')
 for k in ('input_tokens','output_tokens'):
  check(type(reply[k])==int and 0<reply[k]<=BUDGET[k],k)
 check(type(reply['prediction'])==int and reply['prediction'] in (0,1),'prediction')
 check(reply['fresh_context'] is True and reply['calls']==1,'context/calls')
def seal(pub,pending):
 check(set(pending)==set(GROUPS),'missing arm')
 check(all(v['public']==sha(pub) for v in pending.values()),'input mismatch')
 return sha([pub,pending])
def native_check(g,post,old,public,observed,commit):
 check(post['prior']==sha(old) and post['commit']==commit,'state binding')
 check(post['transition']==sha([post['prior'],public,observed,commit,post['state']]),'transition')
 if g=='A':
  check(not post.get('native'),'unexpected native path')
  return
 evidence=post['native']
 check(evidence['base']==verify_ref and evidence['arm']==g,'version')
 check(evidence['core_input']==sha([public,observed,commit,post['prior']]),'core input')
 check(evidence['core_output']==sha(post['state']['core']),'core not retained')
 if g=='C':
  from runtime.kuuos_qi_world_native_full_cycle_v1_3 import validate_native_full_cycle_receipt
  receipt=evidence['full']
  check(not validate_native_full_cycle_receipt(receipt),'invalid full receipt')
  check(receipt['native_full_cycle_receipt_digest']==post['state']['full_tip'],'full not retained')
  check(receipt['cycle_id']==evidence['core_input'],'fixture or unrelated receipt')
def protocol(model,cmd,root):
 global verify_ref
 verify_ref=verify_pins()
 check(cmd.is_file() and cmd.is_absolute() and bool(model),'missing isolated worker or model')
 # Require actual source bindings, not the stock fixed scenario.
 init,_=exchange(cmd,dict(phase='capabilities',base=verify_ref,budget=BUDGET))
 check(init['model']==model and init['groups']==list(GROUPS) and init['base']==verify_ref,'worker')
 check(all(init[k] is True for k in ['fresh_call','no_hidden_memory','live_native_binding','live_full_binding','common_limits']),'unqualified worker')
 root.mkdir(exist_ok=False)
 states={g:{} for g in GROUPS};cpu=dict.fromkeys(GROUPS,0.0)
 def call(g,request):
  response,cost=exchange(cmd,dict(request,base=verify_ref,group=g,budget=BUDGET,model=model))
  cpu[g]+=cost;check(cpu[g]<=BUDGET['cpu_seconds'],'cpu')
  return response
 with (root/'events.jsonl').open('xb') as log:
  for pub,y,latent in cases():
   pending={};new={}
   for g in order(pub['t']):
    a=call(g,dict(phase='predict',public=pub,state=states[g]))
    accounting(a,model)
    bounded([states[g],a.get('memo')]);pending[g]=a
   token=seal(pub,pending)
   log.write(encode(dict(public=pub,commit=token,pending=pending))+b'\n');log.flush()
   for g in order(pub['t']):
    b=call(g,dict(phase='update',public=pub,state=states[g],label=y,commit=token,own=pending[g]))
    check(b['calls']==0,'second model call')
    native_check(g,b,states[g],pub,y,token);bounded(b['state']);new[g]=b['state']
    (root/f"{pub['t']:04}-{g}.json").write_bytes(encode(b))
   states=new
   log.write(encode(dict(commit=token,outcome=y,latent=latent,states={g:sha(s) for g,s in states.items()},cpu=cpu))+b'\n')
if __name__=='__main__':
 limit()
 if len(sys.argv)!=4:sys.exit('HOLD: supply pinned model, isolated worker executable and new results directory')
 protocol(sys.argv[1],Path(sys.argv[2]),Path(sys.argv[3]))
