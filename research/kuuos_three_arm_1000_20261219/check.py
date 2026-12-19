import bench as h
from common import *
def rejects(f,*a):
 try:f(*a)
 except ValueError:return
 raise AssertionError('invalid input accepted')
def smoke():
 limit();ref=verify_pins()
 initial=sha({});state=dict.fromkeys('ABC',initial);counts=dict.fromkeys('ABC',0);peak=0
 # No predictor is installed. These are acknowledgements of delivery only.
 with open('out/transport.jsonl','xb') as out:
  for pub,y,_ in cases():
   acks={}
   for g in h.order(pub['t']):
    counts[g]+=1;acks[g]=dict(public=sha(pub),prior=state[g])
   token=h.seal(pub,acks)
   rejects(h.seal,pub,{g:acks[g] for g in 'AB'})
   rejects(h.seal,pub,dict(acks,B=dict(public='different')))
   for g in 'ABC':
    record=[state[g],pub,token,y];peak=max(peak,bounded(record));state[g]=sha(record)
   check(len(set(state.values()))==1,'unequal delivery')
   out.write(encode(dict(t=pub['t'],commit=token,delivery=state))+b'\n')
 rejects(bounded,'0'*BUDGET['state_bytes'])
 check(all(v==1000 for v in counts.values()),'count')
 print('delivery-only',counts,'predictions=0','negative controls=2001',state['A'])
if __name__=='__main__':smoke()
