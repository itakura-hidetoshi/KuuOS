from hashlib import shake_256
checks=0
for seed in range(256):
 raw=shake_256(f'R85V-v1-{seed}'.encode()).digest(384)
 for i in range(4):
  history=[[],[]]
  for t in range(24,48):
   l,r=[raw[t*8+j]%2 for j in ((i-1)%4,(i+1)%4)]
   noise=int(raw[t*8+i+4]%4==0)
   losses=[]
   for h,b in zip(history,(l,r)):
    y=b^noise
    s=sum(h[-8:])
    p=2 if s==0 else 1+2*(l if s>0 else r)
    losses.append((4*y-p)**2)
    h.append(int(l==y)-int(r==y))
   if history[0][-1]!=-history[1][-1] or losses[0]!=losses[1]:raise ValueError('asymmetry')
   checks+=t>=32
print(checks)
